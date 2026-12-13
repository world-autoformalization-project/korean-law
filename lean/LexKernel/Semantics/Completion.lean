import LexKernel.Semantics.SharedSupport

namespace LexKernel.Completion

abbrev Assignment := List (String × Bool)

def assignments : List String → List Assignment
  | [] => [[]]
  | id :: rest =>
    let tail := assignments rest
    tail.map ((id,false) :: ·) ++ tail.map ((id,true) :: ·)

theorem assignments_length (ids : List String) :
    (assignments ids).length = 2 ^ ids.length := by
  induction ids with
  | nil => rfl
  | cons id ids ih =>
    simp only [assignments, List.length_append, List.length_map, List.length_cons,
      ih, Nat.pow_succ, Nat.mul_two]

/-- Coverage in input order, including the empty assignment. -/
theorem mem_assignments (ids : List String) (a : Assignment) :
    a ∈ assignments ids ↔ a.map Prod.fst = ids := by
  induction ids generalizing a with
  | nil => simp [assignments]
  | cons id ids ih =>
    cases a with
    | nil => simp [assignments]
    | cons pair rest =>
      rcases pair with ⟨k,b⟩
      cases b <;> simp [assignments, ih, eq_comm] <;> exact and_comm

theorem assignments_unique (ids : List String) : (assignments ids).Nodup := by
  induction ids with
  | nil => simp [assignments]
  | cons id ids ih =>
    unfold List.Nodup at *
    rw [assignments, List.pairwise_append, List.pairwise_map, List.pairwise_map]
    refine ⟨ih.imp ?_, ih.imp ?_, ?_⟩
    · intro a b h; simp [h]
    · intro a b h; simp [h]
    · intro a ha b hb
      obtain ⟨_,_,rfl⟩ := List.mem_map.mp ha
      obtain ⟨_,_,rfl⟩ := List.mem_map.mp hb
      simp

/-- No common information is reported for an empty domain. In particular,
    absence of accepted cases is distinct from an unknown evaluation. -/
def agreed : List Truth3 → Option Truth3
  | [] => none
  | x :: xs => some (xs.foldl Truth3.common x)

theorem agreed_pair (x y : Truth3) : agreed [x,y] = some (x.common y) := rfl

theorem agreed_append (xs : List Truth3) (x y : Truth3)
    (h : agreed xs = some x) : agreed (xs ++ [y]) = some (x.common y) := by
  cases xs with
  | nil => contradiction
  | cons z zs =>
    simp only [agreed, Option.some.injEq] at h
    simp [agreed, List.foldl_append,h]

private theorem fold_spec (xs : List Truth3) (x v : Truth3) :
    v.infoLe (xs.foldl Truth3.common x) = true ↔
    v.infoLe x = true ∧ ∀ y ∈ xs, v.infoLe y = true := by
  induction xs generalizing x with
  | nil => simp
  | cons y ys ih => simp [ih, Truth3.common_spec, and_assoc]

/-- The strongest information shared by all readings. A residual unknown
    counts as a reading even if other rows are conclusive. -/
theorem agreed_spec (xs : List Truth3) (v : Truth3) :
    (∃ w, agreed xs = some w ∧ v.infoLe w = true) ↔
    xs ≠ [] ∧ ∀ x ∈ xs, v.infoLe x = true := by
  cases xs <;> simp [agreed, fold_spec]

private theorem known (v w : Truth3) (h : v ≠ .tUnknown) :
    v.infoLe w = true ↔ w = v := by
  cases v <;> cases w <;> first | contradiction | decide

/-- A definite finding holds on every nonempty restriction exactly when
    the original, nonempty family agrees on it. No independence assumption. -/
theorem invariant_iff (xs : List Truth3) (v : Truth3) (h : v ≠ .tUnknown) :
    agreed xs = some v ↔
    xs ≠ [] ∧ ∀ ys : List Truth3, ys ⊆ xs → ys ≠ [] → agreed ys = some v := by
  have spec (zs : List Truth3) :
      agreed zs = some v ↔ zs ≠ [] ∧ ∀ z ∈ zs, z = v := by
    simpa [fun w => known v w h] using agreed_spec zs v
  constructor
  · intro ok
    obtain ⟨ne, all⟩ := (spec xs).mp ok
    exact ⟨ne, fun ys sub nonempty => (spec ys).mpr
      ⟨nonempty, fun z hz => all z (sub hz)⟩⟩
  · exact fun ⟨ne, all⟩ => all xs (fun _ h => h) ne

/-- Only successful trials enter the agreement. An error is not a negative
    observation. Its cause must be reported by the caller. -/
theorem checked_iff {α : Type} (xs : List α) (trial : α → Option Truth3)
    (v : Truth3) (h : v ≠ .tUnknown) :
    agreed (xs.filterMap trial) = some v ↔
    (∃ x ∈ xs, trial x = some v) ∧
    ∀ x ∈ xs, ∀ y, trial x = some y → y = v := by
  have spec := agreed_spec (xs.filterMap trial) v
  simp only [fun w => known v w h, exists_eq_right] at spec
  rw [spec]
  constructor
  · rintro ⟨ne, all⟩
    obtain ⟨y, hy⟩ := List.exists_mem_of_ne_nil _ ne
    exact ⟨List.mem_filterMap.mp ((all y hy) ▸ hy : v ∈ xs.filterMap trial),
      fun x hx y eq => all y (List.mem_filterMap.mpr ⟨x,hx,eq⟩)⟩
  · rintro ⟨existsV, all⟩
    refine ⟨List.ne_nil_of_mem (List.mem_filterMap.mpr existsV), fun y hy => ?_⟩
    obtain ⟨x,hx,eq⟩ := List.mem_filterMap.mp hy
    exact all x hx y eq

def profiles : (n : Nat) → List (Fin n → Truth3)
  | 0 => [fun _ => .tUnknown]
  | n+1 => (profiles n).flatMap fun rest =>
    [Truth3.tUnknown,.tTrue,.tFalse].map fun a => Fin.cases a rest

theorem mem_profiles {n : Nat} (x : Fin n → Truth3) : x ∈ profiles n := by
  induction n with
  | zero =>
    have eq : x = fun _ => .tUnknown := funext fun i => Fin.elim0 i
    simp [profiles,eq]
  | succ n ih =>
    rw [profiles]
    refine List.mem_flatMap.mpr ⟨fun i => x i.succ,ih _,List.mem_map.mpr ⟨x 0,?_,?_⟩⟩
    · cases x 0 <;> simp
    · funext i
      cases i using Fin.cases <;> rfl

end LexKernel.Completion
