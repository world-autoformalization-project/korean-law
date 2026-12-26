import LexKernel.Core

/-! Partial results. A missing normal value and an error are distinct.
    Boolean operations preserve the concrete error alternatives. -/
namespace LexKernel.Semantics
open LexKernel

/-! Common representation of normal outcomes and possible error -/

/-- `ok v` and `mayErr v` use the same normal outcomes, only the latter also allows error.
    With no normal value, `definitelyErr` denotes the singleton error and `⟨none, false⟩`
    denotes the empty set. -/
structure ApproxResult (α : Type) where
  val    : Option α
  canErr : Bool
  deriving Repr, DecidableEq

def ApproxResult.ok {α : Type} (v : α) : ApproxResult α :=
  { val := some v, canErr := false }

def ApproxResult.mayErr {α : Type} (v : α) : ApproxResult α :=
  { val := some v, canErr := true }

def ApproxResult.definitelyErr {α : Type} : ApproxResult α :=
  { val := none, canErr := true }

/-- Concretization `γ(r)` over `Option D` where `none = ⊥_err` and `some d = d ∈ D`. -/
def ApproxResult.inGamma {D α : Type} (mem : D → α → Prop)
    (r : ApproxResult α) : Option D → Prop
  | none   => r.canErr = true
  | some d => ∃ v, r.val = some v ∧ mem d v

theorem ApproxResult.inGamma_of_val_none {D α : Type} (mem : D → α → Prop)
    {r : ApproxResult α} (h : r.val = none) (z : Option D) :
    r.inGamma mem z ↔ z = none ∧ r.canErr = true := by
  cases z <;> simp [inGamma, h]

/-- Structural precision. If the value order respects membership, `a ⊑ b` implies `γ(b) ⊆ γ(a)`. -/
def ApproxResult.infoLe {α : Type} (le : α → α → Prop)
    (a b : ApproxResult α) : Prop :=
  (b.canErr = true → a.canErr = true) ∧
  (∀ vb, b.val = some vb → ∃ va, a.val = some va ∧ le va vb)

theorem ApproxResult.infoLe_refl {α : Type} {le : α → α → Prop}
    (hRefl : ∀ x, le x x) (a : ApproxResult α) :
    ApproxResult.infoLe le a a :=
  ⟨fun h => h, fun vb hb => ⟨vb, hb, hRefl vb⟩⟩

theorem ApproxResult.infoLe_trans {α : Type} {le : α → α → Prop}
    (hTrans : ∀ x y z, le x y → le y z → le x z)
    {a b c : ApproxResult α}
    (hab : ApproxResult.infoLe le a b)
    (hbc : ApproxResult.infoLe le b c) :
    ApproxResult.infoLe le a c :=
  ⟨fun hc => hab.1 (hbc.1 hc),
   fun vc hvc =>
     let ⟨vb, hvb, hbc'⟩ := hbc.2 vc hvc
     let ⟨va, hva, hab'⟩ := hab.2 vb hvb
     ⟨va, hva, hTrans va vb vc hab' hbc'⟩⟩

theorem ApproxResult.infoLe_imp_gamma_subset {D α : Type}
    {mem : D → α → Prop} {le : α → α → Prop}
    (hCompat : ∀ va vb d, le va vb → mem d vb → mem d va)
    {a b : ApproxResult α} (hle : ApproxResult.infoLe le a b)
    (x : Option D) (hx : b.inGamma mem x) :
    a.inGamma mem x := by
  cases x with
  | none => exact hle.1 hx
  | some d =>
    rcases hx with ⟨vb, hvb, hmem⟩
    rcases hle.2 vb hvb with ⟨va, hva, hle'⟩
    exact ⟨va, hva, hCompat va vb d hle' hmem⟩

/-- Reverse inclusion characterizes structural precision if each normal value in the
    refinement is inhabited and its containment in another value implies precision. -/
theorem ApproxResult.infoLe_iff_gamma_subset {D α : Type}
    {mem : D → α → Prop} {le : α → α → Prop} (a b : ApproxResult α)
    (hCompat : ∀ va vb d, le va vb → mem d vb → mem d va)
    (hInhabited : ∀ vb, b.val = some vb → ∃ d, mem d vb)
    (hReflect : ∀ va vb, b.val = some vb → (∀ d, mem d vb → mem d va) → le va vb) :
    ApproxResult.infoLe le a b ↔ ∀ z, b.inGamma mem z → a.inGamma mem z := by
  refine ⟨fun h => infoLe_imp_gamma_subset hCompat h, fun h => ⟨h none, ?_⟩⟩
  intro vb hb
  obtain ⟨d, hd⟩ := hInhabited vb hb
  obtain ⟨va, ha, _⟩ := h (some d) ⟨vb, hb, hd⟩
  refine ⟨va, ha, hReflect va vb hb fun x hx => ?_⟩
  simpa [inGamma, ha] using h (some x) ⟨vb, hb, hx⟩

/-- Non-emptiness well-formedness invariant on `ApproxResult`: excludes the uninhabited `∅`
    (`val = none ∧ canErr = false`). Every concrete/approximate constructor (`ok`, `mayErr`,
    `definitelyErr`) satisfies `nonEmpty`. -/
def ApproxResult.nonEmpty {α : Type} (r : ApproxResult α) : Prop :=
  r.val.isSome = true ∨ r.canErr = true

/-! Boolean results represent all subsets of `{false, true, error}`. -/

abbrev ApproxBool := Truth3

def ApproxBool.mem (b : Bool) : ApproxBool → Prop
  | .tTrue    => b = true
  | .tFalse   => b = false
  | .tUnknown => True

def ApproxBool.le (a b : ApproxBool) : Prop :=
  a.infoLe b = true

theorem ApproxBool.le_compat (va vb : ApproxBool) (d : Bool)
    (hle : ApproxBool.le va vb) (hmem : ApproxBool.mem d vb) :
    ApproxBool.mem d va := by
  cases va <;> cases vb <;> cases d <;> simp_all [ApproxBool.le, Truth3.infoLe, ApproxBool.mem]

/-- On the Boolean domain, reverse inclusion also implies the structural precision order. -/
theorem ApproxBool.infoLe_iff_gamma_subset (a b : ApproxResult ApproxBool) :
    ApproxResult.infoLe ApproxBool.le a b ↔ ∀ z, b.inGamma ApproxBool.mem z → a.inGamma ApproxBool.mem z := by
  apply ApproxResult.infoLe_iff_gamma_subset a b ApproxBool.le_compat
  · rintro (_|_|_) _ <;> simp [ApproxBool.mem]
  · intro va vb _ h
    have ht := h true
    have hf := h false
    cases va <;> cases vb <;> simp_all [ApproxBool.mem, ApproxBool.le, Truth3.infoLe]

/-- Concrete Boolean operations. False absorbs error in conjunction and true in disjunction. -/
def cBoolNot : Option Bool → Option Bool
  | none   => none
  | some b => some (!b)

def cBoolAnd : Option Bool → Option Bool → Option Bool
  | some false, _          => some false
  | _, some false          => some false
  | some true, some true   => some true
  | _, _                   => none

def cBoolOr : Option Bool → Option Bool → Option Bool
  | some true, _           => some true
  | _, some true           => some true
  | some false, some false => some false
  | _, _                   => none

def abNot (a : ApproxResult ApproxBool) : ApproxResult ApproxBool :=
  { val := a.val.map k3Not, canErr := a.canErr }

private def approxBoolHasFalse : Option ApproxBool → Bool
  | some .tFalse   => true
  | some .tUnknown => true
  | _              => false

private def approxBoolHasTrue : Option ApproxBool → Bool
  | some .tTrue    => true
  | some .tUnknown => true
  | _              => false

private def approxBoolJoin (a b : Option ApproxBool) : Option ApproxBool :=
  match a, b with
  | none, x => x
  | x, none => x
  | some .tTrue, some .tTrue     => some .tTrue
  | some .tFalse, some .tFalse   => some .tFalse
  | some _, some _               => some .tUnknown

/-- Conjunction short-circuits on false even for an empty other operand. -/
def abAnd (a b : ApproxResult ApproxBool) : ApproxResult ApproxBool :=
  let hasFalseA := approxBoolHasFalse a.val
  let hasFalseB := approxBoolHasFalse b.val
  let hasTrueA  := approxBoolHasTrue a.val
  let hasTrueB  := approxBoolHasTrue b.val
  let canBeTrue  := hasTrueA && hasTrueB
  let canBeFalse := hasFalseA || hasFalseB
  let outVal : Option ApproxBool :=
    match canBeTrue, canBeFalse with
    | true, true   => some .tUnknown
    | true, false  => some .tTrue
    | false, true  => some .tFalse
    | false, false => none
  let outErr : Bool :=
    (a.canErr && (hasTrueB || b.canErr)) ||
    (b.canErr && (hasTrueA || a.canErr))
  { val := outVal, canErr := outErr }

/-- Disjunction short-circuits on true even for an empty other operand. -/
def abOr (a b : ApproxResult ApproxBool) : ApproxResult ApproxBool :=
  let hasFalseA := approxBoolHasFalse a.val
  let hasFalseB := approxBoolHasFalse b.val
  let hasTrueA  := approxBoolHasTrue a.val
  let hasTrueB  := approxBoolHasTrue b.val
  let canBeTrue  := hasTrueA || hasTrueB
  let canBeFalse := hasFalseA && hasFalseB
  let outVal : Option ApproxBool :=
    match canBeTrue, canBeFalse with
    | true, true   => some .tUnknown
    | true, false  => some .tTrue
    | false, true  => some .tFalse
    | false, false => none
  let outErr : Bool :=
    (a.canErr && (hasFalseB || b.canErr)) ||
    (b.canErr && (hasFalseA || a.canErr))
  { val := outVal, canErr := outErr }

theorem abNot_gamma_iff (a : ApproxResult ApproxBool) (z : Option Bool) :
    (abNot a).inGamma ApproxBool.mem z ↔ ∃ x, a.inGamma ApproxBool.mem x ∧ cBoolNot x = z := by
  rcases z with _|(_|_) <;> rcases a with ⟨_|(_|_|_), e⟩ <;>
    simp [Option.exists, Bool.exists_bool, ApproxResult.inGamma, ApproxBool.mem, cBoolNot, abNot, k3Not]

theorem abNot_gamma_sound (a : ApproxResult ApproxBool) (x : Option Bool)
    (hx : a.inGamma ApproxBool.mem x) :
    (abNot a).inGamma ApproxBool.mem (cBoolNot x) :=
  (abNot_gamma_iff _ _).mpr ⟨x, hx, rfl⟩

theorem abNot_info_monotone {a1 a2 : ApproxResult ApproxBool}
    (h : ApproxResult.infoLe ApproxBool.le a1 a2) :
    ApproxResult.infoLe ApproxBool.le (abNot a1) (abNot a2) := by
  rcases a1 with ⟨v1, e1⟩; rcases a2 with ⟨v2, e2⟩
  cases v1 with
  | none =>
    cases v2 with
    | none => cases e1 <;> cases e2 <;> simp_all [ApproxResult.infoLe, abNot]
    | some t2 => cases t2 <;> cases e1 <;> cases e2 <;> simp_all [ApproxResult.infoLe, abNot]
  | some t1 =>
    cases v2 with
    | none => cases t1 <;> cases e1 <;> cases e2 <;> simp_all [ApproxResult.infoLe, abNot]
    | some t2 =>
      cases t1 <;> cases t2 <;> cases e1 <;> cases e2 <;>
        simp_all [ApproxResult.infoLe, ApproxBool.le, Truth3.infoLe, abNot, k3Not]

theorem ApproxBool.gamma_empty_iff (a : ApproxResult ApproxBool) :
    (¬ ∃ z, a.inGamma ApproxBool.mem z) ↔ a = ⟨none, false⟩ := by
  rcases a with ⟨_|(_|_|_), _|_⟩ <;>
    simp [Option.exists, Bool.exists_bool, ApproxResult.inGamma, ApproxBool.mem]

/-- Empty operands do not denote errors. The absorbing results below cannot arise from
    a concrete pair because there is no choice for the first operand. -/
example :
    let empty : ApproxResult ApproxBool := ⟨none, false⟩
    (¬ ∃ z, empty.inGamma ApproxBool.mem z) ∧
    (abAnd empty (.ok .tFalse)).inGamma ApproxBool.mem (some false) ∧
    (abOr empty (.ok .tTrue)).inGamma ApproxBool.mem (some true) :=
  ⟨(ApproxBool.gamma_empty_iff _).mpr rfl, ⟨.tFalse, rfl, rfl⟩, ⟨.tTrue, rfl, rfl⟩⟩

private theorem memBoolGamma (a : ApproxResult ApproxBool) (z : Option Bool) :
    a.inGamma ApproxBool.mem z ↔
      (match z with
       | none => a.canErr
       | some false => approxBoolHasFalse a.val
       | some true => approxBoolHasTrue a.val) = true := by
  rcases a with ⟨_|(_|_|_), e⟩ <;> rcases z with _|(_|_) <;>
    simp [ApproxResult.inGamma, ApproxBool.mem, approxBoolHasFalse, approxBoolHasTrue]

theorem abAnd_gamma_iff (a b : ApproxResult ApproxBool)
    (ha : ∃ x, a.inGamma ApproxBool.mem x) (hb : ∃ y, b.inGamma ApproxBool.mem y)
    (z : Option Bool) :
    (abAnd a b).inGamma ApproxBool.mem z ↔
      ∃ x y, a.inGamma ApproxBool.mem x ∧ b.inGamma ApproxBool.mem y ∧ cBoolAnd x y = z := by
  rcases z with _|(_|_) <;>
    simp [Option.exists, Bool.exists_bool, memBoolGamma, cBoolAnd, abAnd] at ha hb ⊢
  · simp only [and_or_left, or_assoc, and_comm, or_left_comm, or_comm, or_self_left, or_self]
  · cases fa : approxBoolHasFalse a.val <;> cases fb : approxBoolHasFalse b.val <;>
      simp [fa, fb] at ha hb ⊢ <;> split <;> simp_all [approxBoolHasFalse]
  · split <;> simp_all [approxBoolHasTrue]

theorem abAnd_gamma_sound (a b : ApproxResult ApproxBool) (x y : Option Bool)
    (hx : a.inGamma ApproxBool.mem x) (hy : b.inGamma ApproxBool.mem y) :
    (abAnd a b).inGamma ApproxBool.mem (cBoolAnd x y) :=
  (abAnd_gamma_iff a b ⟨x, hx⟩ ⟨y, hy⟩ _).mpr ⟨x, y, hx, hy, rfl⟩

private theorem abHasFalse_mono {a b : Option ApproxBool}
    (h : ∀ vb, b = some vb → ∃ va, a = some va ∧ ApproxBool.le va vb) :
    approxBoolHasFalse b = true → approxBoolHasFalse a = true := by
  intro hb
  cases b with
  | none => cases hb
  | some vb =>
    rcases h vb rfl with ⟨va, rfl, hle⟩
    cases va <;> cases vb <;> simp_all [ApproxBool.le, Truth3.infoLe, approxBoolHasFalse]

private theorem abHasTrue_mono {a b : Option ApproxBool}
    (h : ∀ vb, b = some vb → ∃ va, a = some va ∧ ApproxBool.le va vb) :
    approxBoolHasTrue b = true → approxBoolHasTrue a = true := by
  intro hb
  cases b with
  | none => cases hb
  | some vb =>
    rcases h vb rfl with ⟨va, rfl, hle⟩
    cases va <;> cases vb <;> simp_all [ApproxBool.le, Truth3.infoLe, approxBoolHasTrue]

private theorem combine_tf_mono {t1 f1 t2 f2 : Bool}
    (ht : t2 = true → t1 = true) (hf : f2 = true → f1 = true) :
    ∀ v2, (match t2, f2 with | true, true => some Truth3.tUnknown | true, false => some Truth3.tTrue | false, true => some Truth3.tFalse | false, false => none) = some v2 →
      ∃ v1, (match t1, f1 with | true, true => some Truth3.tUnknown | true, false => some Truth3.tTrue | false, true => some Truth3.tFalse | false, false => none) = some v1 ∧
        ApproxBool.le v1 v2 := by
  intro v2 hv2
  cases t1 <;> cases f1 <;> cases t2 <;> cases f2 <;>
    simp_all <;>
    first | contradiction | (try subst hv2; rfl)

theorem abAnd_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxBool}
    (ha : ApproxResult.infoLe ApproxBool.le a1 a2)
    (hb : ApproxResult.infoLe ApproxBool.le b1 b2) :
    ApproxResult.infoLe ApproxBool.le (abAnd a1 b1) (abAnd a2 b2) := by
  have hfA := abHasFalse_mono ha.2
  have htA := abHasTrue_mono ha.2
  have hfB := abHasFalse_mono hb.2
  have htB := abHasTrue_mono hb.2
  constructor
  · intro hErr
    simp only [abAnd, Bool.or_eq_true, Bool.and_eq_true] at hErr ⊢
    rcases hErr with ⟨heA2, hB2⟩ | ⟨heB2, hA2⟩
    · left
      refine ⟨ha.1 heA2, ?_⟩
      rcases hB2 with h | h
      · exact Or.inl (htB h)
      · exact Or.inr (hb.1 h)
    · right
      refine ⟨hb.1 heB2, ?_⟩
      rcases hA2 with h | h
      · exact Or.inl (htA h)
      · exact Or.inr (ha.1 h)
  · intro v2 hv2
    unfold abAnd at hv2 ⊢
    dsimp only at hv2 ⊢
    exact combine_tf_mono
      (t1 := approxBoolHasTrue a1.val && approxBoolHasTrue b1.val)
      (f1 := approxBoolHasFalse a1.val || approxBoolHasFalse b1.val)
      (t2 := approxBoolHasTrue a2.val && approxBoolHasTrue b2.val)
      (f2 := approxBoolHasFalse a2.val || approxBoolHasFalse b2.val)
      (fun h => by simp only [Bool.and_eq_true] at h ⊢; exact ⟨htA h.1, htB h.2⟩)
      (fun h => by simp only [Bool.or_eq_true] at h ⊢; exact h.elim (fun x => Or.inl (hfA x)) (fun x => Or.inr (hfB x)))
      v2 hv2

theorem abOr_gamma_iff (a b : ApproxResult ApproxBool)
    (ha : ∃ x, a.inGamma ApproxBool.mem x) (hb : ∃ y, b.inGamma ApproxBool.mem y)
    (z : Option Bool) :
    (abOr a b).inGamma ApproxBool.mem z ↔
      ∃ x y, a.inGamma ApproxBool.mem x ∧ b.inGamma ApproxBool.mem y ∧ cBoolOr x y = z := by
  rcases z with _|(_|_) <;>
    simp [Option.exists, Bool.exists_bool, memBoolGamma, cBoolOr, abOr] at ha hb ⊢
  · simp only [and_or_left, or_assoc, and_comm, or_left_comm, or_comm, or_self_left, or_self]
  · split <;> simp_all [approxBoolHasFalse]
  · cases ta : approxBoolHasTrue a.val <;> cases tb : approxBoolHasTrue b.val <;>
      simp [ta, tb] at ha hb ⊢ <;> split <;> simp_all [approxBoolHasTrue]

theorem abOr_gamma_sound (a b : ApproxResult ApproxBool) (x y : Option Bool)
    (hx : a.inGamma ApproxBool.mem x) (hy : b.inGamma ApproxBool.mem y) :
    (abOr a b).inGamma ApproxBool.mem (cBoolOr x y) :=
  (abOr_gamma_iff a b ⟨x, hx⟩ ⟨y, hy⟩ _).mpr ⟨x, y, hx, hy, rfl⟩

theorem abOr_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxBool}
    (ha : ApproxResult.infoLe ApproxBool.le a1 a2)
    (hb : ApproxResult.infoLe ApproxBool.le b1 b2) :
    ApproxResult.infoLe ApproxBool.le (abOr a1 b1) (abOr a2 b2) := by
  have hfA := abHasFalse_mono ha.2
  have htA := abHasTrue_mono ha.2
  have hfB := abHasFalse_mono hb.2
  have htB := abHasTrue_mono hb.2
  constructor
  · intro hErr
    simp only [abOr, Bool.or_eq_true, Bool.and_eq_true] at hErr ⊢
    rcases hErr with ⟨heA2, hB2⟩ | ⟨heB2, hA2⟩
    · left
      refine ⟨ha.1 heA2, ?_⟩
      rcases hB2 with h | h
      · exact Or.inl (hfB h)
      · exact Or.inr (hb.1 h)
    · right
      refine ⟨hb.1 heB2, ?_⟩
      rcases hA2 with h | h
      · exact Or.inl (hfA h)
      · exact Or.inr (ha.1 h)
  · intro v2 hv2
    unfold abOr at hv2 ⊢
    dsimp only at hv2 ⊢
    exact combine_tf_mono
      (t1 := approxBoolHasTrue a1.val || approxBoolHasTrue b1.val)
      (f1 := approxBoolHasFalse a1.val && approxBoolHasFalse b1.val)
      (t2 := approxBoolHasTrue a2.val || approxBoolHasTrue b2.val)
      (f2 := approxBoolHasFalse a2.val && approxBoolHasFalse b2.val)
      (fun h => by simp only [Bool.or_eq_true] at h ⊢; exact h.elim (fun x => Or.inl (htA x)) (fun x => Or.inr (htB x)))
      (fun h => by simp only [Bool.and_eq_true] at h ⊢; exact ⟨hfA h.1, hfB h.2⟩)
      v2 hv2

/-- Conservative projection from `ApproxResult ApproxBool` to `Truth3`:
    any possible error (`canErr = true`) stays `.tUnknown` rather than falsely claiming `.tTrue`/`.tFalse`. -/
def approxBoolToTruth3 (r : ApproxResult ApproxBool) : Truth3 :=
  if r.canErr then .tUnknown
  else match r.val with
    | some t => t
    | none   => .tUnknown

/-- A definite Boolean projection is equivalent to exactly one concrete outcome,
    with no possible error. The empty set projects to unknown. -/
theorem approxBoolToTruth3_definite_iff (a : ApproxResult ApproxBool) (b : Bool) :
    approxBoolToTruth3 a = (if b then .tTrue else .tFalse) ↔
      ∀ z, a.inGamma ApproxBool.mem z ↔ z = some b := by
  rcases a with ⟨_|(_|_|_), _|_⟩ <;> cases b <;>
    simp [approxBoolToTruth3, Option.forall, Bool.forall_bool, ApproxResult.inGamma, ApproxBool.mem]

end LexKernel.Semantics
