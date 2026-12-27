import LexKernel.Semantics.Selection
import LexKernel.Semantics.Compile

/-! The same key may have multiple producers. A local attack cannot prove
    that the underlying criterion failed. -/
namespace LexKernel.UnmetRequirementTests
open Semantics

private def standard : StatutoryRule where
  id := "standard"
  title := "standard"
  proponent := "claimant"
  source := ⟨"standard","1",⟨2020,1,1⟩,none,"hash"⟩
  pre := .fact "criterion" "criterion" (some .highProbability) (some "claimant")
  primary := .institution "met" []

private def form : Judgment := .institution "form" []
private def coupled := {standard with additional := [form]}

-- A defect in form and an absence of competence are different questions.
-- The criterion can concern the second output of one statutory path.
example : coupled.unmetRequirementFor standard.pre form (.tail _ (.head _)) =
    .both (.normValid standard.id) (.both (.neg standard.pre) (.neg (.judgment form))) := rfl

example : ConditionExpr := by
  fail_if_success exact coupled.unmetRequirementFor standard.pre (.institution "other" []) (.tail _ (.head _))
  exact coupled.unmetRequirementFor standard.pre form (.tail _ (.head _))

private def consequence := {standard with
  id := "consequence", proponent := "respondent", primary := .institution "failed" []
  pre := standard.unmetRequirement standard.pre, references := [standard.id]}

private def alternate := {standard with
  id := "alternative", pre := .fact "alternate" "alternate"}
private def challenge := {standard with
  id := "challenge", pre := .fact "attack" "attack", primary := .institution "different" []}
private def defeat (kind : Defeat) :=
  {challenge with overrides := [⟨standard.id,kind,.lexSpecialis⟩]}

private def test (v : Option Fact) (others : List StatutoryRule := [])
    (layer := EvalLayer.epistemic) (includeStandard := true) : Option Truth3 := do
  let c : Case := {
    timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩
    fact := fun
      | "criterion" => v
      | "alternate" | "attack" => some (.flag true)
      | _ => none
    slot := fun _ => none }
  let law : StatutePackage := {
    lawPath := "test", statuteId := "test", title := "test"
    rules := [standard,consequence] ++ others }
  let p ← (buildProgram [law] c (if includeStandard then [] else [consequence.id])).toOption
  let result := refEvalProgram (p.compile c layer) (p.environment c) layer
  return p.primarySupport result consequence

private def yes : Option Fact := some (.flag true)
private def no : Option Fact := some (.flag false)
private def insufficient : Option Fact := some (.evidence (.unproven "claimant" .highProbability))
#guard test no == some .tTrue
#guard test yes == some .tFalse
#guard test none == some .tUnknown
#guard test none [defeat .exclude] == some .tUnknown
#guard test no [defeat .exclude] == some .tTrue
#guard test no [defeat .invalidate] == some .tFalse
#guard test yes [defeat .exclude] == some .tFalse
#guard test yes [{challenge with rebuts := [standard.primary]}] == some .tFalse
#guard test no [alternate] == some .tFalse
#guard test no [{alternate with pre := .fact "doubt" "doubt"}] == some .tUnknown
#guard test no (includeStandard := false) == some .tFalse
#guard test insufficient == some .tUnknown
#guard test insufficient [] .adjudicative == some .tTrue
#guard test none [] .adjudicative == some .tUnknown

end LexKernel.UnmetRequirementTests
