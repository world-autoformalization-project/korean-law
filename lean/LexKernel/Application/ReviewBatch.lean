import LexKernel.Application.NormReview
import LexKernel.Ports.ReviewBatch
import LexKernel.Ports.Export

namespace LexKernel.Application.ReviewBatch
open Lean Ports Cessation

structure Row where
  id : String
  disclosed : Date
  scope : String
  decision : String
  decided : Date
  edition : Edition
  laws : List StatutePackage
  input : Case

/-- Read the decision event and its action role from the registered policy,
    even when the supported boundary itself is retroactive. -/
private def identity (policy : Policy) (rules : List StatutoryRule) :
    Except String (String × String) := do
  let [(producer,event)] := policy.paths.filterMap (fun p =>
      match p.boundary with | .event k => some (p.producer,k) | _ => none)
    | throw "expected one decision event in policy"
  let some r := rules.find? (·.id == producer) | throw "unregistered decision event"
  let .institution _ roles := r.primary | throw "expected institutional decision"
  let [action] := roles.filter (· != policy.targetRole) | throw "ambiguous decision action"
  unless roles.contains policy.targetRole do throw "missing reviewed norm role"
  return (action,event)

abbrev Prepared := List StatutePackage × Case × Option (String × List Grounding.Argument)

def prepare (registry : List StatutePackage) (policy : Policy)
    (readCase : Json → Except String Prepared) (request : Ports.ReviewBatch.Request) :
    Except String (List Row) := do
  let asOf := request.asOf
  let ids := (registry.filter fun m => m.rules.any (fun r =>
    policy.paths.any (·.producer == r.id))).flatMap StatutePackage.declaredRuleIds
  let rules := (← checkedRules registry).filter (fun r => ids.contains r.id)
  let (role,event) ← identity policy rules
  let mut rows : List Row := []
  for ⟨id,disclosed,record⟩ in request.entries do
    let (laws,input,binding) ← readCase record
    let edition ← reviewTarget record policy binding
    edition.validate registry
    let some (scope,args) := binding | throw "ungrounded review"
    let [act] := args.filter (fun a => a.role == role && a.kind == .action)
      | throw "ambiguous decision action"
    unless input.timeline.asOf.le disclosed && disclosed.le asOf do
      throw ("unavailable review record: " ++ id)
    Ports.ReviewBatch.checkObservations rules record input.timeline.asOf
    let some decided := input.timeline.event event | throw ("missing decision event: " ++ id)
    for other in rows do
      if scope == other.scope && act.id == other.decision then
        unless decided == other.decided do throw "inconsistent decision dates"
        if registry.any (fun m => m.rules.any (fun r =>
            edition.matches m r && other.edition.matches m r)) then
          throw "overlapping effects of one decision"
    rows := ⟨id,disclosed,scope,act.id,decided,edition,laws,input⟩ :: rows
  return rows.mergeSort (fun a b => a.id ≤ b.id)

private def audit (policy : Policy) (revised : List StatutePackage) (row : Row)
    (f : Finding) : Except String Json := do
  let o := f.outcome
  let some r := (row.laws.flatMap (·.rules)).find? (·.id == o.producer)
    | throw "missing decision source"
  let authority := Json.mkObj [("rule",.str r.id),("groundedJudgment",judgment r.primary),
    ("sourceId",.str r.source.id),("sha256",.str r.source.sha256),("fromInclusive",.str r.source.startDate.iso)]
  return .mkObj [("id",.str row.id),("profile",.str policy.profile),("scope",.str row.scope),
    ("decision",.str row.decision),("decisionDate",.str row.decided.iso),
    ("recordDate",.str f.recorded.iso),("disclosed",.str row.disclosed.iso),
    ("statuteId",.str f.edition.target.statute),("sourceId",toJson f.edition.target.source),
    ("authority",authority),("boundary",toJson (o.endDate.map Date.iso)),
    ("original",toJson (reviewedEditions row.laws f.edition)),
    ("projected",toJson (reviewedEditions revised f.edition))]

/-- First check each decision in its own grounded program. Project only the
    resulting temporal limits onto the ungrounded registry. Neither evidence
    nor the review instances are passed into the dispute. -/
def execute (registry : List StatutePackage) (policy : Policy) (asOf : Date)
    (rows : List Row) : Except String (List StatutePackage × List Json) := do
  let findings ← rows.mapM fun row => do
    match reviewFinding row.laws policy.paths asOf ⟨row.id,row.edition,row.input⟩ with
    | .error msg => throw ("review " ++ row.id ++ ": " ++ msg)
    | .ok f => return f.finding
  let revised ← Hypothetical.projectMany registry findings
  let records ← (rows.zip findings).mapM fun (row,f) => audit policy revised row f
  return (revised,records)

end LexKernel.Application.ReviewBatch
