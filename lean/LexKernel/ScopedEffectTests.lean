import LexKernel.Application.Evaluate

namespace LexKernel.ScopedEffectTests
open Application Lean Ports

private def spec : ScopedEffectSpec := ⟨["A","B"],"record","J","start","receipt"⟩
private def jan : Date := ⟨2026,1,1⟩
private def feb : Date := ⟨2026,2,1⟩
private def mar : Date := ⟨2026,3,1⟩
private def view : EffectQuery := ⟨feb,"A","record","J"⟩
private def record (cutoff : Date) : EventTimeline :=
  ⟨cutoff,fun k => if k == "start" then some jan else if k == "receipt" then some mar else none⟩

example :
    spec.applies (record feb) .tTrue view = .tFalse ∧
    spec.applies (record mar) .tTrue view = .tTrue ∧
    spec.applies (record mar) .tTrue {view with legalDate := jan, person := "B"} = .tTrue ∧
    spec.applies (record mar) .tTrue {view with person := "C"} = .tFalse ∧
    spec.applies (record mar) .tTrue {view with objectId := "other"} = .tFalse ∧
    spec.applies (record mar) .tTrue {view with jurisdiction := "K"} = .tFalse ∧
    spec.applies (record mar) .tUnknown view = .tUnknown ∧
    spec.applies ⟨mar,fun _ => none⟩ .tTrue view = .tUnknown := by decide

theorem unsupported_path_never_applies (s : ScopedEffectSpec) (t : EventTimeline) (q : EffectQuery) :
    s.applies t .tFalse q = .tFalse := by
  have stop (x : Truth3) : k3And2 .tFalse x = .tFalse := by cases x <;> rfl
  simp [ScopedEffectSpec.applies, k3And, stop]

private def base : StatutoryRule where
  id := "base"
  title := "sample"
  source := ⟨"src","sample",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .fact "ready" "ready"
  primary := .validity "record" .void
  additional := [.institution "other" []]
  scopedEffect := some spec

private def rebut := {base with
  id := "attack", scopedEffect := none
  primary := .institution "attack" [], additional := [], rebuts := [base.primary]}

private def suite (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "test", title := "sample", statuteId := "sample", rules}]

private def input : Case :=
  {timeline := record mar, fact := fun _ => some (.flag true), slot := fun _ => none}

private def projection (rules : List StatutoryRule) : Except String (String × String × String) := do
  let result ← evaluate (suite rules) input [] none (some view)
  let r ← (← result.getObjVal? "rules").getObjVal? "base"
  let effect ← r.getObjVal? "scopedEffect"
  return (← string r "pleadingClosure", ← string effect "support", ← string effect "applies")

#guard (projection [base]).toOption == some ("true","true","true")
#guard (projection [base,rebut]).toOption == some ("true","false","false")
#guard (checkedRules (suite [{base with scopedEffect := some {spec with persons := []}}])).toOption.isNone
#guard (checkedRules (suite [{base with scopedEffect := some {spec with beginsEvent := "asOf"}}])).toOption.isNone
#guard (evaluate (suite [base]) input [] none (some {view with legalDate := ⟨2027,1,1⟩})).toOption.isNone

end LexKernel.ScopedEffectTests
