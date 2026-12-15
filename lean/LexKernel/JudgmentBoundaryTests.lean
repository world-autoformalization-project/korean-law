import LexKernel.JudgmentBoundary

namespace LexKernel.JudgmentBoundary.Tests
open Semantics ExpressiveBoundary Truth3

private def one : List JudgmentKeyIR := [(Judgment.institution "status" []).ir]

-- One fact suffices to specify this test, which violates monotonicity.
private def missing : Target one.length :=
  fun s _ => if s "notice" = tUnknown then tTrue else tFalse

example : Supports ["notice"] missing ∧
    ¬∃ p : CoreProgram, p.wf ∧ Realizes p one missing := by
  constructor
  · intro s t h
    funext i
    simp only [missing, h "notice" (by simp)]
  · intro rep
    have mono := ((realizable_iff one missing).mp rep).2
    have bad := mono (fun _ => tUnknown) (fun _ => tTrue) (fun _ => rfl) ⟨0, by decide⟩
    contradiction

-- Conversely, this infinitary specification preserves definite information.
-- This comparison function uses classical logic to quantify over all names.
private noncomputable def allPositive : Target one.length := by
  classical
  exact fun s _ => if ∀ k, s k = tTrue then tTrue else tUnknown

example : Monotone allPositive ∧
    ¬∃ p : CoreProgram, p.wf ∧ Realizes p one allPositive := by
  constructor
  · intro s t h i
    by_cases hs : ∀ k, s k = tTrue
    · have ht : ∀ k, t k = tTrue := by
        intro k
        have le := h k
        rw [hs k] at le
        cases e : t k <;> rw [e] at le <;> first | rfl | contradiction
      simp only [allPositive, if_pos hs, if_pos ht]
      rfl
    · simp only [allPositive, if_neg hs]
      rfl
  · rintro ⟨p, _, ix, _, eq⟩
    let j : Fin one.length := ⟨0, by decide⟩
    apply no_unbounded_forall p .epistemic (fun r => r.judgmentTruth p (ix j).val == tTrue)
    intro s
    change (read p (fun k => if s k then tTrue else tFalse) (ix j) == tTrue) = true ↔ _
    rw [eq]
    simp [allPositive]

-- Three public outputs. The second rule both excludes the first and derives
-- its own judgment. A third rule has a negative dependency on itself.
private def original : CoreProgram :=
  ⟨[⟨"primary", 0, "", .atom (.fact "notice"), none, [0], [], [], []⟩,
    ⟨"blocker", 0, "", .atom (.fact "bar"), none, [1], [0], [], []⟩,
    ⟨"loop", 0, "", (CoreCond.atom (.judgment 2)).cNot, none, [2], [], [], []⟩],
    [(Judgment.institution "effective" []).ir, (Judgment.institution "barred" []).ir,
      (Judgment.institution "pending" []).ir]⟩

private def results (bar : Truth3) :=
  let s : Record := fun k => if k == "notice" then tTrue else if k == "bar" then bar else tUnknown
  let p := flatten original
  (Array.ofFn (read p s)).toList

#guard results tTrue == [tFalse, tTrue, tUnknown]
#guard results tFalse == [tTrue, tFalse, tUnknown]
#guard results tUnknown == [tUnknown, tUnknown, tUnknown]
#guard (flatten ⟨[], []⟩).rules == []
#guard (Array.ofFn (read (compile [] one (fun _ _ => tUnknown)) (fun _ => tFalse))).toList ==
  [tUnknown]

end LexKernel.JudgmentBoundary.Tests
