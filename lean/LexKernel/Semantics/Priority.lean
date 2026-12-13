import LexKernel.Semantics.Reachability

namespace LexKernel.Priority
variable {α : Type} [DecidableEq α]

open Reachability in
def stronger (r : Relation (α × α)) (x y : α) :=
  reachable r x y == .tTrue && reachable r y x == .tFalse

open Reachability in
theorem stronger_iff (r : Relation (α × α)) (x y : α) :
    stronger r x y = true ↔ Reachability.Path (edges r false) [x] y ∧ r.openWorld = false ∧
      ¬ Reachability.Path (edges r true) [y] x := by
  simp only [stronger,Bool.and_eq_true,beq_iff_eq,Reachability.true_iff,Reachability.false_iff]

theorem irreflexive (r : Relation (α × α)) (x : α) :
    stronger r x x = false := by
  unfold stronger
  cases Reachability.reachable r x x <;> rfl

open Reachability in
omit [DecidableEq α] in
private theorem appendPath {es : List (α × α)} {x y z : α}
    (xy : Reachability.Path es [x] y) (yz : Reachability.Path es [y] z) :
    Reachability.Path es [x] z := by
  induction yz with
  | first h he => simp only [List.mem_singleton] at h; subst h; exact .step xy he
  | step _ he ih => exact .step ih he

open Reachability in
theorem transitive (r : Relation (α × α)) (x y z : α)
    (xy : stronger r x y = true) (yz : stronger r y z = true) : stronger r x z = true := by
  obtain ⟨p,closed,n⟩ := (stronger_iff ..).mp xy
  obtain ⟨q,_,no⟩ := (stronger_iff ..).mp yz
  refine (stronger_iff ..).mpr ⟨appendPath p q,closed,fun back => no (appendPath back ?_)⟩
  have sub : ∀ e ∈ edges r false, e ∈ edges r true := by
    simp [edges]
    exact fun _ _ h h' => ⟨h,Or.inl h'⟩
  clear q no yz xy back n
  induction p with
  | first h he => exact .first h (sub _ he)
  | step _ he ih => exact .step ih (sub _ he)

/-- A nonempty list always has a maximal member. Incomparability
    is allowed, including when a reverse path is only possible. -/
theorem maximal {β : Type} (r : Relation (α × α)) (key : β → α)
    (xs : List β) (nonempty : xs ≠ []) :
    ∃ x ∈ xs, ∀ y ∈ xs, stronger r (key y) (key x) = false := by
  induction xs with
  | nil => contradiction
  | cons a tail ih =>
    by_cases e : tail = []
    · subst tail
      exact ⟨a,by simp,by simp [irreflexive]⟩
    obtain ⟨b,hb,no⟩ := ih e
    cases edge : stronger r (key a) (key b) with
    | false =>
      refine ⟨b, List.mem_cons_of_mem _ hb, ?_⟩
      intro y hy
      rcases List.mem_cons.mp hy with h | h
      · subst y; exact edge
      · exact no y h
    | true =>
      refine ⟨a, List.mem_cons_self .., ?_⟩
      intro y hy
      rcases List.mem_cons.mp hy with h | h
      · subst y; exact irreflexive _ _
      · cases strongerYA : stronger r (key y) (key a) with
        | false => rfl
        | true =>
          have wrong := transitive _ _ _ _ strongerYA edge
          rw [no y h] at wrong
          contradiction

theorem open_order (r : Relation (α × α)) (h : r.openWorld = true) (x y : α) :
    stronger r x y = false := by
  cases e : stronger r x y with
  | false => rfl
  | true =>
    have closed := ((stronger_iff ..).mp e).2.1
    rw [h] at closed
    contradiction

end LexKernel.Priority
