import LexKernel.Core

/-! Equality of answers is relative to a chosen observation and the permitted
    changes to a record. This module neither chooses those changes nor
    postulates that agreement on a sample is agreement for every change. -/
namespace LexKernel.Observation

variable {X U O : Type} (read : X → O) (step : X → U → Option X)

/-- A rejected change is observable. An admitted but unresolved legal
    question should have its own value in O. -/
def after : List U → X → Option O
  | [], x => some (read x)
  | u :: us, x => (step x u).bind (after us)

def Equivalent (x y : X) : Prop :=
  ∀ us, after read step us x = after read step us y

/-- Related records must admit the same changes and preserve the relation
    on the successors of each admitted change. -/
def Closed (R : X → X → Prop) : Prop :=
  ∀ x y, R x y → ∀ u, match step x u, step y u with
    | none, none => True
    | some a, some b => R a b
    | _, _ => False

theorem present {x y : X} (h : Equivalent read step x y) : read x = read y :=
  Option.some.inj (h [])

theorem closed : Closed step (Equivalent read step) := by
  intro x y h u
  have now := h [u]
  cases hx : step x u <;> cases hy : step y u <;>
    simp [after,hx,hy] at now ⊢
  intro us
  simpa only [after,hx,hy,Option.bind_some] using h (u :: us)

/-- A summary that preserves the answer and is closed under updates
    cannot identify more records than equivalence after all finite traces. -/
theorem coarsest {R : X → X → Prop}
    (reads : ∀ x y, R x y → read x = read y) (stable : Closed step R)
    {x y : X} (h : R x y) : Equivalent read step x y := by
  intro us
  induction us generalizing x y with
  | nil => exact congrArg some (reads x y h)
  | cons u us ih =>
    have next := stable x y h u
    cases hx : step x u <;> cases hy : step y u <;>
      simp [after,hx,hy] at next ⊢
    exact ih next

/-- Current answers alone suffice exactly when their equality survives
    every one-step update, including the decision to admit it. -/
theorem current_iff :
    (∀ x y, read x = read y → Equivalent read step x y) ↔
    Closed step (fun x y => read x = read y) := by
  constructor
  · intro agree x y eq u
    have h := closed read step x y (agree x y eq) u
    cases hx : step x u <;> cases hy : step y u <;>
      simp [hx,hy] at h ⊢
    exact present read step h
  · intro stable x y eq
    exact coarsest read step (fun _ _ h => h) stable eq

variable [DecidableEq O]

/-- Return the first separating trace in a supplied audit suite. -/
def distinguish (x y : X) : List (List U) → Option (List U)
  | [] => none
  | us :: rest =>
    if after read step us x = after read step us y then distinguish x y rest
    else some us

theorem none_iff (x y : X) (suite : List (List U)) :
    distinguish read step x y suite = none ↔
      ∀ us ∈ suite, after read step us x = after read step us y := by
  induction suite with
  | nil => simp [distinguish]
  | cons us rest ih =>
    by_cases h : after read step us x = after read step us y <;>
      simp [distinguish,h,ih]

theorem witness {x y : X} {suite : List (List U)} {us : List U}
    (h : distinguish read step x y suite = some us) :
    us ∈ suite ∧ after read step us x ≠ after read step us y := by
  induction suite with
  | nil => simp [distinguish] at h
  | cons head rest ih =>
    simp only [distinguish] at h
    split at h
    · exact ⟨List.mem_cons_of_mem _ (ih h).1, (ih h).2⟩
    · cases h
      exact ⟨List.mem_cons_self _ _, by assumption⟩

end LexKernel.Observation
