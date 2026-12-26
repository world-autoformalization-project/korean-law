import LexKernel.Semantics.CyclicComposition
import LexKernel.Semantics.Justification
import LexKernel.Application.Evaluate

namespace LexKernel.ExternalPremiseTests

private def jan : Date := ⟨2026,1,1⟩
private def feb : Date := ⟨2026,2,1⟩
private def mar : Date := ⟨2026,3,1⟩
private def issue := Judgment.institution "assessment" ["party","act"]
private def grant : StatutoryRule where
  id := "power"
  title := "sample"
  source := ⟨"source","test",jan,none,"fixture"⟩
  proponent := "A"
  pre := .neg (.judgment issue)
  primary := .position (.power "A" "B" {id := "change"})

private def act : StatutoryRule := {grant with
  id := "exercise"
  anchor := "receipt"
  exerciseAt := some "receipt"
  pre := .supportedBy grant.id grant.primary
  primary := .institution "result" ["A","B"]}

private def exampleCase (answer : Option Truth3) : Case where
  timeline := ⟨mar,fun k => if k == "receipt" then some feb else none⟩
  fact := fun _ => none
  slot := fun _ => none
  stipulations := answer.toList.map fun t => (issue,t)

private def pkg (rules : List StatutoryRule) : StatutePackage where
  lawPath := "test"
  title := "test"
  statuteId := "sample"
  stipulable := [issue]
  rules := rules

private def exercise (answer : Option Truth3) (slice := false) := do
  let c := exampleCase answer
  -- The only reference to the open question expired after exercise.
  let old := {grant with source := {grant.source with endDate := some mar}}
  let rs : List StatutoryRule := [if slice then grant else old,act]
  let p ← (buildProgram [pkg rs] c (if slice then [grant.id,act.id] else [])).toOption
  let d := p.historyDecision c
  let (core,prior) := p.historyTrace c .pleadingClosure
  let i := p.rules.length - 1
  let deps := Semantics.Justification.stipulationDependencies p c d core core.graph prior i
  return (p.supportTruth d.closure act act.primary, !(p.uncovered.any (·.1 == issue)), deps)

#guard exercise none == some (.tUnknown,true,[])
#guard exercise (some .tUnknown) == some (.tUnknown,true,[issue])
#guard exercise (some .tFalse) == some (.tTrue,true,[issue])
#guard exercise (some .tTrue) == some (.tFalse,true,[issue])
#guard exercise none true == some (.tUnknown,true,[])

private def ordinary (extra : List StatutoryRule) (slice := false) := do
  let c := exampleCase none
  let p ← (buildProgram [pkg (grant :: extra)] c (if slice then [grant.id] else [])).toOption
  return (p.supportTruth (p.decideCase c).closure grant grant.primary, p.externalPremises,
    p.uncovered.map Prod.fst)

private def expired := {grant with
  id := "producer"
  source := {grant.source with endDate := some mar}
  primary := issue
  pre := .fact "condition" "sample"}

#guard ordinary [] == some (.tUnknown,[issue],[])
#guard ordinary [expired] == some (.tUnknown,[],[issue])
#guard ordinary [{expired with closedHistory := true}] == some (.tTrue,[],[])
#guard ordinary [expired] true == some (.tTrue,[],[])

private def linked (c : Case) (q : StatutePackage) := do
  let j ← (CyclicComposition.link [q] c).toOption
  return j.program.supportTruth j.decision.closure grant grant.primary
#guard linked (exampleCase none) (pkg [grant]) == some .tUnknown
#guard linked (exampleCase none) {pkg [grant] with stipulable := []} == none
#guard linked (exampleCase (some .tTrue)) (pkg [grant]) == none

private def yes := ConditionExpr.cmp (u := .scalar) .eq (.const 1) (.const 1)

-- Without a producer or an external declaration the former evaluator
-- established the power solely because its negated premise had no rows.
private def detached (rules : List StatutoryRule) := {pkg rules with stipulable := []}
private def missing (x : Except String α) : Bool :=
  match x with
  | .error msg => msg == "missing judgment producer: " ++ grant.id
  | .ok _ => false

#guard missing (buildProgram [detached [grant]] (exampleCase none))
#guard missing (Application.evaluate [detached [grant]] (exampleCase none))
#guard missing (buildProgram [detached [grant]] (exampleCase (some .tFalse)) [grant.id])
#guard missing (checkedRules [detached [{grant with pre := yes, exc := some (.judgment issue)}]])
#guard missing (buildProgram [detached [{grant with
    source := {grant.source with endDate := some feb},
    pre := .guarded [] (.judgment issue) yes}]] (exampleCase none))
#guard missing (checkedRules [detached [{grant with rebuts := [issue]}]])
#guard missing (checkedRules [detached [grant,{expired with
    primary := .institution "assessment" ["act","party"]}]])
#guard (checkedRules [detached [grant],detached [{expired with
    primary := act.primary,additional := [issue]}]]).isOk

private def checked (body : ConditionExpr) (v : Truth3) (rebut := false) :
    Except String Truth3 := do
  let c := exampleCase (some v)
  let producer := {grant with pre := body, primary := issue}
  let blocker := {grant with id := "block", pre := yes, rebuts := [issue]}
  let laws := [pkg (producer :: (if rebut then [blocker] else []))]
  let selected ← selectProgram laws c
  let p := selected.program
  let d ← Application.checkedDecision selected
  return p.supportTruth d.closure producer issue

private def guarded := ConditionExpr.guarded [] (.either yes (.judgment issue)) (.neg yes)
private def contradiction (x : Except String α) :=
  match x with
  | .error s => s == "stipulation contradicts established support"
  | .ok _ => false

#guard contradiction (checked guarded .tFalse)
#guard contradiction (checked guarded .tUnknown)
#guard contradiction (checked (.neg (.judgment issue)) .tFalse)
#guard contradiction (Application.evaluate [pkg [{grant with pre := guarded,primary := issue}]]
  (exampleCase (some .tFalse)))
#guard (checked guarded .tFalse true).toOption == some .tFalse
#guard (checked guarded .tTrue).toOption == some .tTrue
-- Removing the assertion here would incorrectly switch to a true fallback.
#guard (checked (.guarded [] (.judgment issue) yes) .tFalse).toOption == some .tFalse

private def claim := Judgment.position (.claim "A" "B" {id := "pay"})
private def duty := Judgment.position (.duty "B" "A" {id := "pay"})
#guard (checkedRules [detached [{grant with pre := .judgment claim},
    {expired with primary := duty}]]).isOk
#guard (checkedRules [{pkg [{grant with pre := .judgment claim}] with stipulable := [duty]}]).isOk
private def correlated (keys : List Judgment) : Except String Truth3 := do
  let c := {exampleCase none with stipulations := keys.map (·,Truth3.tTrue)}
  let r := {grant with pre := .guarded [] (.judgment claim) (.neg yes)}
  let selected ← selectProgram [{pkg [r] with stipulable := [claim]}] c
  let d ← Application.checkedDecision selected
  return d.closure.ruleTruth 0

#guard (correlated [claim]).toOption == some .tTrue
#guard (correlated [duty]).toOption == some .tTrue
#guard (correlated [claim,duty]).toOption.isNone

-- The February source expires in March. Its support must still agree
-- with the assertion read by the consumer on the date of receipt.
private def stored (v : Truth3) (rebut := false) : Except String Truth3 := do
  let producer := {grant with
    id := "p", primary := issue, pre := yes,
    source := {grant.source with endDate := some mar}}
  let consumer := {grant with
    id := "consumer", primary := .institution "stored" [],
    establishedAt := some "receipt", pre := .both (.supportedBy "p" issue) (.neg (.judgment issue))}
  let blocker := {producer with id := "block", primary := grant.primary, rebuts := [issue]}
  let c := exampleCase (some v)
  let selected ← selectProgram [pkg ([producer,consumer] ++ (if rebut then [blocker] else []))] c
  let p := selected.program
  let d ← Application.checkedDecision selected
  return p.supportTruth d.closure consumer consumer.primary

#guard contradiction (stored .tFalse)
#guard contradiction (stored .tUnknown)
#guard (stored .tTrue).toOption == some .tFalse
#guard (stored .tFalse true).toOption == some .tFalse

end LexKernel.ExternalPremiseTests
