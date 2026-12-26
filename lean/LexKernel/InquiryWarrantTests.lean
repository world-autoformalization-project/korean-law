import LexKernel.Semantics.StatutoryArguments

/-! An additional argument may supply a ground for an open question.
    It cannot request the hearing itself. -/
namespace LexKernel.InquiryWarrantTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def yes : ConditionExpr := .cmp (u := .scalar) .eq (.const 0) (.const 0)
private def basis : StatutoryRule where
  id := "basis"
  title := "fixture"
  source := ⟨"src","1",⟨2025,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := yes
  primary := .institution "basis" []

private def review := {basis with
  id := "review", primary := .institution "record" []
  pre := .both (.fact "hearing" "requested") (.fact "detail" "detail entered") }
private def question := ConditionExpr.slot (Slot.legal "scope" "applies")
private def target := {basis with id := "target", pre := question, primary := .institution "answer" []}
private def extra := {target with id := "alternative", pre := .neg yes}

private def sample (requested : Option Bool := none) (detail := false) : Case where
  timeline := ⟨⟨2026,4,2⟩,fun _ => none⟩
  fact k := if k == "hearing" then requested.map Fact.flag
    else if k == "detail" && detail then some (.flag true) else none
  slot _ := none

private def result (c : Case) (r := target) (others : List StatutoryRule := []) :
    Except String Truth3 := do
  let law : StatutePackage := {
    lawPath := "fixture", title := "fixture", statuteId := "fixture"
    inputs := [.assessmentContext "scope" "hearing"]
    rules := [basis,review,r] ++ others }
  let claim : Argument := {id := "offer", inference := "test", conclusion := r.primary}
  let ws : List Warrant := [⟨claim.id,basis.id,basis.primary,.supply r.primary .literal .advantageous⟩]
  let resolution ← resolveCase [law] c ⟨"question","review"⟩ {arguments := [claim], attacks := []} ws
  resolution.lookup .epistemic r.primary

private def blocked (e : Except String Truth3) := match e with
  | .error msg => msg == "statutory supply requires an active inquiry"
  | _ => false

#guard blocked (result (sample none))
#guard blocked (result (sample (some false)))
#guard blocked (result { sample (some true) with disclosed := fun k => if k == "hearing" then some ⟨2026,4,3⟩ else none })
#guard (result (sample (some true))).toOption == some .tTrue
#guard (result (sample none) target [extra]).toOption == some .tTrue
#guard blocked (result (sample none) target [{extra with pre := .neg question}])
#guard blocked (result (sample none) {target with pre := .neg (.neg question)})
#guard blocked (result (sample none) {target with pre := yes, exc := some question})
#guard (result (sample none) {target with pre := .either question (.neg yes)}).toOption == some .tTrue
#guard blocked (result (sample none) {target with pre := .clause "required" (.both yes question)})

private def detail := {target with pre := .guarded ["detail"] question (.neg yes)}
#guard (result (sample none) detail).toOption == some .tTrue
#guard blocked (result (sample none true) detail)
#guard (result (sample (some true) true) detail).toOption == some .tTrue

end LexKernel.InquiryWarrantTests
