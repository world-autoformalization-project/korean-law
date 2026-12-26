import LexKernel.Application.Evaluate

namespace LexKernel.AssessmentTests
open Application

-- Neither a new result nor a new record with the same date can be
-- substituted after preparation. The result is indexed by all three inputs.
example {laws _other : List StatutePackage} {raw changed : Case} {slice _ids : List String}
    (a : Assessment laws raw slice) (_run : CheckedEffects a.program)
    (_choice : Selection laws changed slice) : Assessment laws raw slice := by
  fail_if_success exact {a with execution := _run}
  fail_if_success exact {a with input := changed}
  fail_if_success exact {a with toSelection := _choice}
  fail_if_success exact (show Assessment _other raw slice from a)
  fail_if_success exact (show Assessment laws changed slice from a)
  fail_if_success exact (show Assessment laws raw _ids from a)
  exact a

-- An unverified decision cannot be supplied to a public projector.
example {laws raw slice} (x : Assessment laws raw slice)
    (_d : Decision) (q : Ports.SlotAnalysis.Query) : Except String Lean.Json := by
  fail_if_success exact analysis x.program raw q.rule _d
  fail_if_success exact SlotAnalysis.analyze laws x.program raw _d q
  exact SlotAnalysis.analyze x q

example {laws raw slice} (a : Assessment laws raw slice) :
    buildProgram laws raw slice = .ok a.program ∧
    checkedDecision a.program raw.atRecord = .ok a.decision ∧
    a.execution.layers = a.program.effectLayers raw.atRecord := by
  refine ⟨a.toSelection.built,?_,?_⟩
  · rw [← a.visible]
    exact a.validated
  · rw [← a.visible]
    exact a.replay

private def day : Date := ⟨2026,2,1⟩
private def r : StatutoryRule where
  id := "reason"
  title := "recorded ground"
  source := ⟨"source","1",day,none,"sample"⟩
  proponent := "actor"
  regime := .civilFlexible
  pre := .fact "paid" "paid"
  primary := .institution "effect" []
private def laws : List StatutePackage := [{
  lawPath := "example",statuteId := "example",title := "example",rules := [r]
  inputs := [.redundant "duplicate" ["paid"] ["other"]]}]
private def raw : Case where
  timeline := ⟨day,fun _ => none⟩
  fact := fun k => if ["paid","other"].contains k then some (.flag true) else none
  slot := fun _ => none
  disclosed := fun k => if k == "paid" then some day.next else none

private def result (input : Case) : Except String (Truth3 × List String) := do
  let a ← Application.assess laws input
  return (a.decision.epistemic.ruleTruth 0, a.diagnostics)

#guard (result raw).toOption == some (.tUnknown,[])
#guard (result {raw with disclosed := fun _ => none}).toOption == some (.tTrue,["duplicate"])
#guard (result {raw with fact := fun _ => none,disclosed := fun _ => none}).toOption ==
  some (.tUnknown,[])

end LexKernel.AssessmentTests
