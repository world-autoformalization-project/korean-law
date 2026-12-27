import LexKernel.Application.Evaluate

namespace LexKernel.AssessmentTests
open Application

-- Neither a new result nor a new record with the same date can be
-- substituted after preparation. The result is indexed by all three inputs.
example {laws _other : List StatutePackage} {raw changed : Case} {slice _ids : List String}
    (a : Assessment laws raw slice) (_run : CheckedEffects a.program)
    (_choice : Selection laws changed slice) : Assessment laws raw slice := by
  fail_if_success exact (show Except String Decision from checkedDecision a.program changed)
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
    checkedDecision a.toSelection = .ok a.decision ∧
    a.execution.layers = a.program.effectLayers raw.atRecord := by
  refine ⟨a.toSelection.built,?_,?_⟩
  · exact a.validated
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

private def result (input : Case) : Except String (Truth3 × List InputDiagnostic) := do
  let a ← Application.assess laws input
  return (a.decision.epistemic.ruleTruth 0, a.diagnostics)

#guard (result raw).toOption == some (.tUnknown,[])
#guard (result {raw with disclosed := fun _ => none}).toOption == some (.tTrue,[.redundant "duplicate"])
#guard (result {raw with fact := fun _ => none,disclosed := fun _ => none}).toOption ==
  some (.tUnknown,[])

-- A declaration about another issue or a different party is insufficient.
private def witness := {r with
  id := "witness",pre := .judgment r.primary,primary := .institution "later" []}
private def suite (allowed : List Judgment := []) : List StatutePackage := [{
  lawPath := "example",statuteId := "example",title := "example"
  rules := [r,witness],stipulable := allowed}]
private def record (value : Option Truth3) := {raw with
  fact := fun k => if k == "paid" then some (.flag false) else none
  disclosed := fun _ => none
  stipulations := value.toList.map (r.primary,·)}

private def trial (packages : List StatutePackage) (input : Case) : Except String Truth3 := do
  return (← checkedDecision (← selectProgram packages input)).closure.ruleTruth 1

private def denied (packages : List StatutePackage) (input : Case) : Bool :=
  (selectProgram packages input).toOption.isNone &&
    ((prepareCatalog packages).bind (·.select input)).toOption.isNone &&
    (assess packages input).toOption.isNone

#guard (trial (suite []) (record none)).toOption == some .tFalse
#guard [Truth3.tTrue,.tFalse,.tUnknown].all fun v =>
  denied (suite []) (record (some v)) &&
  denied (suite [.institution "effect" ["other"]]) (record (some v))
#guard (trial (suite [r.primary]) (record (some .tTrue))).toOption == some .tTrue
#guard (trial (suite [r.primary]) (record (some .tUnknown))).toOption == some .tUnknown
#guard (trial (suite [r.primary]) (record (some .tFalse))).toOption == some .tFalse

private def claimed := record (some .tTrue)
#guard (trial (fixtureLaws (suite []) claimed) claimed).toOption == some .tTrue
#guard denied (suite []) claimed

example {packages input ids} (_a : Assessment (fixtureLaws packages input) input ids) : True := by
  fail_if_success exact (show Assessment packages input ids from _a)
  trivial

-- A bare marker must not make a missing factual exception survive
-- pleading closure. The mathematical evaluator also models actual
-- internal deliveries, so the check belongs at admission.
private def stopped : List StatutePackage := [{
  lawPath := "example",statuteId := "example",title := "example"
  rules := [{r with exc := some (.fact "stop" "stop")}]}]
private def ready := {raw with disclosed := fun _ => none}
private def fake := {ready with derivedKeys := ["stop"]}
private def math (c : Case) : Except String Truth3 := do
  return ((← buildProgram stopped c).historyDecision c).closure.ruleTruth 0

#guard (math ready).toOption == some .tTrue
#guard (math fake).toOption == some .tUnknown
#guard (assess stopped ready).isOk
#guard denied stopped fake
#guard denied (fixtureLaws stopped fake) fake

end LexKernel.AssessmentTests
