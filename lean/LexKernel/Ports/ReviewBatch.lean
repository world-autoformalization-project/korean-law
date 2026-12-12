import LexKernel.Ports.NormReview
import LexKernel.Semantics.Cessation

/-! A decision record is disclosed to the dispute independently of when the
    underlying decision occurred or the loss of force began. -/
namespace LexKernel.Ports.ReviewBatch
open Lean Grounding Cessation

structure Row where
  id : String
  disclosed : Date
  scope : String
  decision : String
  decided : Date
  edition : Edition
  laws : List StatutePackage
  input : Case

private def exact (j : Json) (keys : List String) : Except String Unit := do
  for (k,_) in ← fields j do
    unless keys.contains k do throw ("misplaced review field: " ++ k)

private def timeline (j : Json) : Except String Json := do
  let t ← j.getObjVal? "timeline"
  exact t ["asOf","events","recorded","evidenceFrom","disclosed","requiredEvents"]
  return t

/-- Only observations declared by the reviewing package belong in a record.
    Inspect every submitted name, including invisible and undecided inputs. -/
private def observations (rules : List StatutoryRule) (j : Json) (day : Date) : Except String Unit := do
  exact j ["timeline","grounding","normReview","facts","slotInputs","procedure"]
  let t ← timeline j
  let leaves := rules.flatMap StatutoryRule.leaves
  let events := (rules.flatMap fun r => r.anchor :: r.premiseDate.toList) ++
    leaves.flatMap (fun | .temporal e => e.eventKeys | _ => [])
  exact (optional t "events" (.mkObj [])) events
  for field in ["events","recorded","disclosed","evidenceFrom"] do
    for (key,v) in ← fields (optional t field (.mkObj [])) do
      unless (← parseDate (← v.getStr?)).le day do throw ("unavailable review observation: " ++ key)
  let facts := leaves.filterMap fun | .fact k .. | .absent k => some k | _ => none
  exact (← j.getObjVal? "facts") facts
  let slots := leaves.filterMap fun | .slot s => some s.id | _ => none
  exact (optional j "slotInputs" (.mkObj [])) slots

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

abbrev Prepared := List StatutePackage × Case × Option (String × List Argument)

def parse (registry : List StatutePackage) (policy : Policy)
    (prepare : Json → Except String Prepared) (j : Json) :
    Except String (List Row × Json × Date) := do
  exact j ["normReviews","dispute"]
  let dispute ← j.getObjVal? "dispute"
  exact dispute ["timeline","grounding","facts","slotInputs","procedure","units","rosters",
    "effectQuery","stipulatedJudgments"]
  let asOf ← parseDate (← string (← timeline dispute) "asOf")
  let declared := (registry.filter fun m => m.rules.any (fun r =>
    policy.paths.any (·.producer == r.id))).flatMap (·.rules)
  let ids := declared.flatMap fun r => r.id :: (r.mutatis.map (·.derivedRuleId)).toList
  let rules := (← checkedRules registry).filter (fun r => ids.contains r.id)
  let (role,event) ← identity policy rules
  let raw ← (← j.getObjVal? "normReviews").getArr?
  if raw.isEmpty then throw "expected at least one decision record"
  let mut seen : List (String × String) := []
  let mut rows : List Row := []
  for entry in raw do
    exact entry ["id","disclosed","record"]
    let id ← string entry "id"
    if isBlankString id then throw "empty review record ID"
    if let some prior := seen.lookup id then
      unless prior == entry.compress do throw ("conflicting review record: " ++ id)
      continue
    seen := (id,entry.compress) :: seen
    let disclosed ← parseDate (← string entry "disclosed")
    let record ← entry.getObjVal? "record"
    let (laws,input,binding) ← prepare record
    let edition ← reviewTarget record policy binding
    edition.validate registry
    let some (scope,args) := binding | throw "ungrounded review"
    let [act] := args.filter (fun a => a.role == role && a.kind == .action)
      | throw "ambiguous decision action"
    unless input.timeline.asOf.le disclosed && disclosed.le asOf do
      throw ("unavailable review record: " ++ id)
    observations rules record input.timeline.asOf
    let some decided := input.timeline.event event | throw ("missing decision event: " ++ id)
    for other in rows do
      if scope == other.scope && act.id == other.decision then
        unless decided == other.decided do throw "inconsistent decision dates"
        if registry.any (fun m => m.rules.any (fun r =>
            edition.matches m r && other.edition.matches m r)) then
          throw "overlapping effects of one decision"
    rows := ⟨id,disclosed,scope,act.id,decided,edition,laws,input⟩ :: rows
  return (rows.mergeSort (fun a b => a.id ≤ b.id),dispute,asOf)

end LexKernel.Ports.ReviewBatch
