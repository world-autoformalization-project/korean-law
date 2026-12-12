import LexKernel.Application.RosterAnalysis

namespace LexKernel.RosterAnalysisTests
open Application.RosterAnalysis

private def observed := rosterOf [
  ⟨"fixed","x",.tTrue⟩, ⟨"uncertain","x",.tUnknown⟩, ⟨"excluded","x",.tFalse⟩] false

private def c : Case where
  timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩
  fact := fun _ => none
  slot := fun _ => none
  rosters := [("group",observed)]

private def enough : ConditionExpr := .cmp .gt (.count "group" ["x"]) (.const 1)
private def key := Judgment.institution "enough" []

private def admission : StatutoryRule where
  id := "admission"
  title := "admission"
  source := ⟨"source","1",⟨2020,1,1⟩,none,"test"⟩
  proponent := "applicant"
  roster := some {id := "group", classes := ["x"]}
  pre := enough
  primary := key

private def laws : List StatutePackage := [
  {lawPath := "synthetic", statuteId := "test", title := "test", stipulable := [key],
   rules := [admission,
    {admission with
      id := "impossible", pre := .both (.judgment key) (.neg enough),
      primary := .institution "impossible" []},
    {admission with
      id := "indirect", roster := none, pre := .judgment key,
      exc := some (.fact "objection" "objection"), primary := .institution "derived" []}]}]

private def results (rule : String) (input := c) :=
  (samples laws input [] "group" rule).toOption.map fun (_,rows) =>
    rows.map fun (s : Sample) => (s.choices,s.epistemic,s.adjudicative,s.pleadingClosure)

-- The gate and its consumer must see the very same completion of the count.
#guard (do
  let p ← (buildProgram laws c).toOption
  return (p.decideCase c).epistemic.ruleTruth 1) == some Truth3.tUnknown
#guard results "impossible" == some [
  ([("uncertain",false)],.tFalse,.tFalse,.tFalse),
  ([("uncertain",true)],.tFalse,.tFalse,.tFalse)]

-- The target need not read the roster directly. Only the chosen procedure
-- may discharge a still-open exception.
#guard results "indirect" == some [
  ([("uncertain",false)],.tFalse,.tFalse,.tFalse),
  ([("uncertain",true)],.tUnknown,.tUnknown,.tTrue)]
#guard results "indirect" {c with procedure := .openRecord} == some [
  ([("uncertain",false)],.tFalse,.tFalse,.tFalse),
  ([("uncertain",true)],.tUnknown,.tUnknown,.tUnknown)]

-- A stipulated judgment survives recompilation. An incompatible completion
-- fails the whole query instead of silently disappearing from the denominator.
#guard results "indirect" {c with stipulations := [(key,.tTrue)]} == some [
  ([("uncertain",false)],.tUnknown,.tUnknown,.tTrue),
  ([("uncertain",true)],.tUnknown,.tUnknown,.tTrue)]
#guard (results "indirect" {c with stipulations := [(key,.tFalse)]}).isNone
#guard (results "inactive").isNone
#guard (results "admission" {c with rosters := []}).isNone
#guard (results "admission" {c with rosters := [("group",{observed with openWorld := true})]}).isNone
#guard results "admission" {c with rosters := [("group",rosterOf [] false)]} ==
  some [([],.tFalse,.tFalse,.tFalse)]

end LexKernel.RosterAnalysisTests
