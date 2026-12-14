import LexKernel.Core

/-! Discrete claim portions (lower, upper]. A cut never enumerates the won
    in the claim. Each amount belongs to exactly one resulting portion. -/
namespace LexKernel

structure WonRange where
  lower : Nat
  upper : Nat
  positive : lower < upper := by decide
  deriving DecidableEq, Repr

namespace WonRange

def contains (r : WonRange) (n : Nat) := r.lower < n && n ≤ r.upper

def split (r : WonRange) : List Nat → List WonRange
  | [] => [r]
  | x :: xs =>
    if h : r.lower < x ∧ x < r.upper then
      split ⟨r.lower,x,h.1⟩ xs ++ split ⟨x,r.upper,h.2⟩ xs
    else split r xs

theorem exact_cover (r : WonRange) (cuts : List Nat) (n : Nat) :
    ((r.split cuts).filter (·.contains n)).length = if r.contains n then 1 else 0 := by
  induction cuts generalizing r with
  | nil => simp [split,List.filter]; split <;> simp_all
  | cons x xs ih =>
    rw [split]
    split
    · rw [List.filter_append,List.length_append,ih,ih]
      simp only [contains,Bool.and_eq_true,decide_eq_true_eq]
      split <;> split <;> split <;> omega
    · exact ih r

/-- Every cut has the same comparison result anywhere in a part as it
    does at the right endpoint used by the scope evaluator. -/
theorem uniform (r : WonRange) (cuts : List Nat) (s : WonRange)
    (mem : s ∈ r.split cuts) (n : Nat) (inside : s.contains n)
    (x : Nat) (cut : x ∈ cuts) : n ≤ x ↔ s.upper ≤ x := by
  have bounds (a : WonRange) (cs : List Nat) (h : s ∈ a.split cs) :
      a.lower ≤ s.lower ∧ s.upper ≤ a.upper := by
    induction cs generalizing a with
    | nil => simp [split] at h; subst s; simp
    | cons p ps ih =>
      rw [split] at h
      split at h
      · rcases List.mem_append.mp h with l | u
        · have := ih _ l; dsimp at this; omega
        · have := ih _ u; dsimp at this; omega
      · exact ih a h
  simp only [contains,Bool.and_eq_true,decide_eq_true_eq] at inside
  induction cuts generalizing r with
  | nil => contradiction
  | cons p ps ih =>
    rcases List.mem_cons.mp cut with eq | tail
    · subst x
      rw [split] at mem
      split at mem
      · rcases List.mem_append.mp mem with l | u
        · have := bounds _ _ l; dsimp at this; omega
        · have := bounds _ _ u; dsimp at this; omega
      · have := bounds _ _ mem; omega
    · rw [split] at mem
      split at mem
      · rcases List.mem_append.mp mem with l | u
        · exact ih _ l tail
        · exact ih _ u tail
      · exact ih _ mem tail

end WonRange
end LexKernel
