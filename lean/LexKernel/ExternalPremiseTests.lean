import LexKernel.Semantics.CyclicComposition
import LexKernel.Semantics.Justification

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

end LexKernel.ExternalPremiseTests
