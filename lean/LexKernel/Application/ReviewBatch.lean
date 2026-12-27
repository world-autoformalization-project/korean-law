import LexKernel.Ports.NormReview
import LexKernel.Application.Binding
import LexKernel.Application.NormReview
import LexKernel.Application.Evaluate
import LexKernel.Ports.ReviewBatch
import LexKernel.Application.RecordSchema
import LexKernel.Semantics.Specialize

namespace LexKernel.Application.ReviewBatch
open Lean Ports Cessation

private structure Row where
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

private def ground (registry : List StatutePackage) (profiles : List Grounding.Profile)
    (constraints : List Grounding.PartyConstraint) (j : Json) (raw : Case) :
    Except String (List StatutePackage × Case × Option (Grounding.Binding profiles)) := do
  let binding ← requestBinding profiles j
  let (laws,c) ← Grounding.specialize binding registry raw constraints
  return (laws,c,binding)

private def prepare {registry} (catalog : Catalog registry) (profiles : List Grounding.Profile)
    (constraints : List Grounding.PartyConstraint) (policy : Policy)
    (request : Ports.ReviewBatch.Request) : Except String (List Row) := do
  let asOf := request.asOf
  let ids := (registry.filter fun m => m.rules.any (fun r =>
    policy.paths.any (·.producer == r.id))).flatMap StatutePackage.declaredRuleIds
  let rules := catalog.rules.filter (fun r => ids.contains r.id)
  let permitted := ObservationKeys.ofRules rules
  let schema := catalog.recordSchema
  let (role,event) ← identity policy rules
  let mut rows : List Row := []
  for ⟨id,disclosed,record⟩ in request.entries do
    let (laws,input,binding) ← ground registry profiles constraints record (← checkedCase schema false record)
    let edition ← requestedEdition record
    let row ← reviewBinding laws edition policy binding
    edition.validate registry
    let scope := row.scope
    let args := row.bindings
    let [act] := args.filter (fun a => a.role == role && a.kind == .action)
      | throw "ambiguous decision action"
    unless input.timeline.asOf.le disclosed && disclosed.le asOf do
      throw ("unavailable review record: " ++ id)
    Ports.ReviewBatch.checkObservations permitted record input.timeline.asOf
    let some decided := input.timeline.event event | throw ("missing decision event: " ++ id)
    for other in rows do
      if scope == other.scope && act.id == other.decision then
        unless decided == other.decided do throw "inconsistent decision dates"
        if registry.any (fun m => m.rules.any (fun r =>
            edition.matches m r && other.edition.matches m r)) then
          throw "overlapping effects of one decision"
    rows := ⟨id,disclosed,scope,act.id,decided,edition,laws,input⟩ :: rows
  return rows.mergeSort (fun a b => a.id ≤ b.id)

private def audit {laws c} (policy : Policy) (selected : Selection laws c []) (row : Row)
    {asOf : Date} (result : ReviewedFinding row.laws policy.paths asOf) : Json :=
  let f := result.finding
  let o := f.outcome
  let r := result.authority
  let authority := Json.mkObj [("rule",.str r.id),("groundedJudgment",judgment r.primary),
    ("sourceId",.str r.source.id),("sha256",.str r.source.sha256),("fromInclusive",.str r.source.startDate.iso)]
  .mkObj [("id",.str row.id),("profile",.str policy.profile),("scope",.str row.scope),
    ("decision",.str row.decision),("decisionDate",.str row.decided.iso),
    ("recordDate",.str f.recorded.iso),("disclosed",.str row.disclosed.iso),
    ("statuteId",.str f.edition.target.statute),("sourceId",toJson f.edition.target.source),
    ("authority",authority),("boundary",toJson (o.endDate.map Date.iso)),
    ("original",toJson (reviewedEditions row.laws f.edition)),
    ("projected",toJson (reviewedEditions laws f.edition)),
    ("evaluationPaths",evaluationPaths selected f.edition)]

/-- A batch has one registry. Each record is checked and grounded from that
    registry, never from an injected row or preparation function. Apply only
    its verified limits to the original registry, then ground the dispute
    independently. The public result contains no reusable execution inputs. -/
def execute {registry} (catalog : Catalog registry) (profiles : List Grounding.Profile)
    (constraints : List Grounding.PartyConstraint) (policy : Policy)
    (j : Json) : Except String Json := do
  let request ← Ports.ReviewBatch.parse j
  let rows ← prepare catalog profiles constraints policy request
  let dispute := request.dispute
  let raw ← checkedCase catalog.recordSchema false dispute
  let asOf := request.asOf
  let judgments : List (Σ row : Row, ReviewedFinding row.laws policy.paths asOf) ←
    rows.mapM fun row => do
      match reviewFinding row.laws policy.paths asOf ⟨row.id,row.edition,row.input⟩ with
      | .error msg => throw ("review " ++ row.id ++ ": " ++ msg)
      | .ok f => return ⟨row,f⟩
  let revised ← Hypothetical.projectMany registry (judgments.map (·.2.finding))
  let (laws,c,_) ← ground revised profiles constraints dispute raw
  let selected ← selectProgram laws c
  let result ← evaluateSelected selected none (← parseEffectQuery dispute) (audience := .publicResult)
  let records := judgments.map fun ⟨row,f⟩ => audit policy selected row f
  return .mkObj [("asOf",.str asOf.iso),("normReviews",toJson records),
    ("dispute",result)]

end LexKernel.Application.ReviewBatch
