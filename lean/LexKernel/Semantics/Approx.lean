import LexKernel.Core

/-!
# LexKernel.Semantics.Approx — Common AFT Partial-Information Semantics (v0.7 Stage 1 / S1)

Single Source of Truth for LexKernel's Approximation Fixpoint Theory (Denecker–Marek–Truszczyński)
partial-information algebra over extended concrete domains `D ⊎ {⊥_err}` (`Option D`).

Every domain (`ApproxBool`, `ApproxInt`, `ApproxDate`, `ApproxSet`) shares the exact same
orthogonal product wrapper `ApproxResult α = { val : Option α, canErr : Bool }`, guaranteeing:
1. **γ-Soundness:** `∀ w ∈ γ(σ), f(w) ∈ γ(f̂(σ))`
2. **Precision Monotonicity:** `σ₁ ⊑_p σ₂ → f̂(σ₁) ⊑_p f̂(σ₂)`

Pure Lean 4.14 Core (ZERO Mathlib dependencies).
-/

namespace LexKernel.Semantics

open LexKernel

/-! ## 1. Unified Orthogonal Product Wrapper `ApproxResult α` (`P(D ⊎ {⊥_err})`) -/

/-- Orthogonal decomposition of any subset `S ⊆ D ⊎ {⊥_err}` into `(S ∩ D, ⊥_err ∈ S)`.
    - `ok v`           : `val = some v, canErr = false` (`⊥_err ∉ S`)
    - `mayErr v`       : `val = some v, canErr = true`  (`S ∩ D ≠ ∅` and `⊥_err ∈ S`)
    - `definitelyErr`  : `val = none,   canErr = true`  (`S = {⊥_err}`) -/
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

/-- Precision order `a ⊑_p b` (`b` is at least as precise as `a`, i.e., `γ(b) ⊆ γ(a)`). -/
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

/-! ## 2. Domain 1: `ApproxBool` (Exact `P(Bool ⊎ {⊥_err})` — Subsumes `Truth3` & `CondEval`) -/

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

/-- Concrete strict-false Kleene operations on `Option Bool` (`none = ⊥_err`). -/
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

/-- Exact AFT Kleene conjunction over `P(Bool ⊎ {⊥_err})`:
    `false && ⊥_err = false`, while `true && ⊥_err = ⊥_err`. -/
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

/-- Exact AFT Kleene disjunction over `P(Bool ⊎ {⊥_err})`:
    `true || ⊥_err = true`, while `false || ⊥_err = ⊥_err`. -/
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

theorem abNot_gamma_sound (a : ApproxResult ApproxBool) (x : Option Bool)
    (hx : a.inGamma ApproxBool.mem x) :
    (abNot a).inGamma ApproxBool.mem (cBoolNot x) := by
  rcases a with ⟨va, ea⟩
  cases va with
  | none => cases x <;> simp_all [ApproxResult.inGamma, abNot, cBoolNot]
  | some ta =>
    cases ta <;> cases ea <;> cases x with
    | none => simp_all [ApproxResult.inGamma, abNot, cBoolNot]
    | some b => cases b <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abNot, cBoolNot, k3Not]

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

theorem abAnd_gamma_sound (a b : ApproxResult ApproxBool) (x y : Option Bool)
    (hx : a.inGamma ApproxBool.mem x) (hy : b.inGamma ApproxBool.mem y) :
    (abAnd a b).inGamma ApproxBool.mem (cBoolAnd x y) := by
  rcases a with ⟨va, ea⟩; rcases b with ⟨vb, eb⟩
  cases va with
  | none =>
    cases vb with
    | none => cases ea <;> cases eb <;> cases x <;> cases y <;> simp_all [ApproxResult.inGamma, abAnd, cBoolAnd]
    | some tb =>
      cases tb <;> cases ea <;> cases eb <;> cases x with
      | none =>
        cases y with
        | none => simp_all [ApproxResult.inGamma, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]
        | some by_ => cases by_ <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]
      | some bx => simp_all [ApproxResult.inGamma]
  | some ta =>
    cases vb with
    | none =>
      cases ta <;> cases ea <;> cases eb <;> cases x with
      | none =>
        cases y <;> simp_all [ApproxResult.inGamma, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]
      | some bx =>
        cases bx <;> cases y <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]
    | some tb =>
      cases ta <;> cases tb <;> cases ea <;> cases eb <;> cases x with
      | none =>
        cases y with
        | none => simp_all [ApproxResult.inGamma, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]
        | some by_ => cases by_ <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]
      | some bx =>
        cases bx <;> cases y with
        | none => simp_all [ApproxResult.inGamma, ApproxBool.mem, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]
        | some by_ => cases by_ <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abAnd, cBoolAnd, approxBoolHasFalse, approxBoolHasTrue]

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
    ∀ v2, (if t2 && f2 then some Truth3.tUnknown else if t2 then some Truth3.tTrue else if f2 then some Truth3.tFalse else none) = some v2 →
      ∃ v1, (if t1 && f1 then some Truth3.tUnknown else if t1 then some Truth3.tTrue else if f1 then some Truth3.tFalse else none) = some v1 ∧
        ApproxBool.le v1 v2 := by
  cases t1 <;> cases f1 <;> cases t2 <;> cases f2 <;>
    intro v2 hv2 <;> simp_all [ApproxBool.le, Truth3.infoLe]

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
    exact combine_tf_mono
      (fun h => by simp only [Bool.and_eq_true] at h ⊢; exact ⟨htA h.1, htB h.2⟩)
      (fun h => by simp only [Bool.or_eq_true] at h ⊢; exact h.elim (fun x => Or.inl (hfA x)) (fun x => Or.inr (hfB x)))
      v2 hv2

theorem abOr_gamma_sound (a b : ApproxResult ApproxBool) (x y : Option Bool)
    (hx : a.inGamma ApproxBool.mem x) (hy : b.inGamma ApproxBool.mem y) :
    (abOr a b).inGamma ApproxBool.mem (cBoolOr x y) := by
  rcases a with ⟨va, ea⟩; rcases b with ⟨vb, eb⟩
  cases va with
  | none =>
    cases vb with
    | none => cases ea <;> cases eb <;> cases x <;> cases y <;> simp_all [ApproxResult.inGamma, abOr, cBoolOr]
    | some tb =>
      cases tb <;> cases ea <;> cases eb <;> cases x with
      | none =>
        cases y with
        | none => simp_all [ApproxResult.inGamma, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]
        | some by_ => cases by_ <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]
      | some bx => simp_all [ApproxResult.inGamma]
  | some ta =>
    cases vb with
    | none =>
      cases ta <;> cases ea <;> cases eb <;> cases x with
      | none =>
        cases y <;> simp_all [ApproxResult.inGamma, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]
      | some bx =>
        cases bx <;> cases y <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]
    | some tb =>
      cases ta <;> cases tb <;> cases ea <;> cases eb <;> cases x with
      | none =>
        cases y with
        | none => simp_all [ApproxResult.inGamma, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]
        | some by_ => cases by_ <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]
      | some bx =>
        cases bx <;> cases y with
        | none => simp_all [ApproxResult.inGamma, ApproxBool.mem, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]
        | some by_ => cases by_ <;> simp_all [ApproxResult.inGamma, ApproxBool.mem, abOr, cBoolOr, approxBoolHasFalse, approxBoolHasTrue]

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
    exact combine_tf_mono
      (fun h => by simp only [Bool.or_eq_true] at h ⊢; exact h.elim (fun x => Or.inl (htA x)) (fun x => Or.inr (htB x)))
      (fun h => by simp only [Bool.and_eq_true] at h ⊢; exact ⟨hfA h.1, hfB h.2⟩)
      v2 hv2

/-! ## 3. Domain 2: `ApproxInt` (Extended Integer Interval Lattice `[lo, hi]`) -/

/-- Extended integer interval (`lo = none` represents `-∞`, `hi = none` represents `+∞`). -/
structure ApproxInt where
  lo : Option Int
  hi : Option Int
  deriving Repr, DecidableEq

def ApproxInt.exact (v : Int) : ApproxInt := { lo := some v, hi := some v }
def ApproxInt.top : ApproxInt := { lo := none, hi := none }

def leLo (lo : Option Int) (x : Int) : Prop :=
  match lo with
  | none   => True
  | some a => a ≤ x

def leHi (x : Int) (hi : Option Int) : Prop :=
  match hi with
  | none   => True
  | some b => x ≤ b

def ApproxInt.mem (x : Int) (i : ApproxInt) : Prop :=
  leLo i.lo x ∧ leHi x i.hi

def optLoLe : Option Int → Option Int → Prop
  | none, _        => True
  | some _, none   => False
  | some a, some b => a ≤ b

def optHiLe : Option Int → Option Int → Prop
  | _, none        => True
  | none, some _   => False
  | some a, some b => a ≤ b

/-- Precision order `a ⊑_p b` (`b ⊆ a`, i.e., `a.lo ≤ b.lo` and `b.hi ≤ a.hi`). -/
def ApproxInt.le (a b : ApproxInt) : Prop :=
  optLoLe a.lo b.lo ∧ optHiLe b.hi a.hi

theorem ApproxInt.le_refl (a : ApproxInt) : ApproxInt.le a a := by
  rcases a with ⟨lo, hi⟩
  constructor
  · cases lo <;> simp [optLoLe]
  · cases hi <;> simp [optHiLe]

theorem ApproxInt.le_compat (va vb : ApproxInt) (d : Int)
    (hle : ApproxInt.le va vb) (hmem : ApproxInt.mem d vb) :
    ApproxInt.mem d va := by
  rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
  rcases hle with ⟨hlo, hhi⟩; rcases hmem with ⟨hmlo, hmhi⟩
  constructor
  · cases la <;> cases lb <;> simp_all [optLoLe, leLo] <;> omega
  · cases ha <;> cases hb <;> simp_all [optHiLe, leHi] <;> omega

private def optAddLo : Option Int → Option Int → Option Int
  | some a, some b => some (a + b)
  | _, _           => none

private def optAddHi : Option Int → Option Int → Option Int
  | some a, some b => some (a + b)
  | _, _           => none

private def optNeg : Option Int → Option Int
  | none   => none
  | some a => some (-a)

private def optMinLo : Option Int → Option Int → Option Int
  | some a, some b => some (intMin a b)
  | _, _           => none

private def optMaxHi : Option Int → Option Int → Option Int
  | some a, some b => some (intMax a b)
  | _, _           => none

private def optMinHi : Option Int → Option Int → Option Int
  | some a, some b => some (intMin a b)
  | some a, none   => some a
  | none, some b   => some b
  | none, none     => none

private def optMaxLo : Option Int → Option Int → Option Int
  | some a, some b => some (intMax a b)
  | some a, none   => some a
  | none, some b   => some b
  | none, none     => none

/-- Interval hull join over `Option ApproxInt` (`none` = empty set). -/
def joinApproxInt (a b : Option ApproxInt) : Option ApproxInt :=
  match a, b with
  | none, x => x
  | x, none => x
  | some x, some y => some { lo := optMinLo x.lo y.lo, hi := optMaxHi x.hi y.hi }

def aiAddInterval (a b : ApproxInt) : ApproxInt :=
  { lo := optAddLo a.lo b.lo, hi := optAddHi a.hi b.hi }

def aiNegInterval (a : ApproxInt) : ApproxInt :=
  { lo := optNeg a.hi, hi := optNeg a.lo }

def aiSubInterval (a b : ApproxInt) : ApproxInt :=
  aiAddInterval a (aiNegInterval b)

def aiMinInterval (a b : ApproxInt) : ApproxInt :=
  { lo := optMinLo a.lo b.lo, hi := optMinHi a.hi b.hi }

def aiMaxInterval (a b : ApproxInt) : ApproxInt :=
  { lo := optMaxLo a.lo b.lo, hi := optMaxHi a.hi b.hi }

private def intMin4 (a b c d : Int) : Int := intMin (intMin a b) (intMin c d)
private def intMax4 (a b c d : Int) : Int := intMax (intMax a b) (intMax c d)

def aiMulInterval (a b : ApproxInt) : ApproxInt :=
  if a == ApproxInt.exact 0 || b == ApproxInt.exact 0 then
    ApproxInt.exact 0
  else
    match a.lo, a.hi, b.lo, b.hi with
    | some al, some ah, some bl, some bh =>
      let p1 := al * bl
      let p2 := al * bh
      let p3 := ah * bl
      let p4 := ah * bh
      { lo := some (intMin4 p1 p2 p3 p4), hi := some (intMax4 p1 p2 p3 p4) }
    | _, _, _, _ => ApproxInt.top

private def fdivRangeNoZero (al ah bl bh : Int) : ApproxInt :=
  let q1 := Int.fdiv al bl
  let q2 := Int.fdiv al bh
  let q3 := Int.fdiv ah bl
  let q4 := Int.fdiv ah bh
  { lo := some (intMin4 q1 q2 q3 q4), hi := some (intMax4 q1 q2 q3 q4) }

def aiAdd (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  { val := match a.val, b.val with | some x, some y => some (aiAddInterval x y) | _, _ => none
  , canErr := a.canErr || b.canErr }

def aiSub (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  { val := match a.val, b.val with | some x, some y => some (aiSubInterval x y) | _, _ => none
  , canErr := a.canErr || b.canErr }

def aiMin (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  { val := match a.val, b.val with | some x, some y => some (aiMinInterval x y) | _, _ => none
  , canErr := a.canErr || b.canErr }

def aiMax (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  { val := match a.val, b.val with | some x, some y => some (aiMaxInterval x y) | _, _ => none
  , canErr := a.canErr || b.canErr }

def aiMul (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  { val := match a.val, b.val with | some x, some y => some (aiMulInterval x y) | _, _ => none
  , canErr := a.canErr || b.canErr }

/-- Exact γ-sound & precision-monotone floor division (`Int.fdiv`) over `ApproxResult ApproxInt`:
    - Denominator `[0, 0]` → `definitelyErr` (`val = none, canErr = true`)
    - Denominator containing `0` and non-zero values (e.g. `[-1, 1]`) → splits around `0` and returns `mayErr`!
    - Denominator strictly positive or strictly negative → exact 4-corner `Int.fdiv` hull! -/
def aiFdiv (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  match a.val, b.val with
  | none, _ | _, none => { val := none, canErr := a.canErr || b.canErr }
  | some x, some y =>
    if y == ApproxInt.exact 0 then
      { val := none, canErr := true }
    else
      match y.lo, y.hi with
      | some yl, some yh =>
        if yh < 0 || yl > 0 then
          match x.lo, x.hi with
          | some xl, some xh => { val := some (fdivRangeNoZero xl xh yl yh), canErr := a.canErr || b.canErr }
          | _, _             => { val := some ApproxInt.top, canErr := a.canErr || b.canErr }
        else
          -- `yl ≤ 0 ≤ yh` and not `[0, 0]`: split into negative `[yl, -1]` and positive `[1, yh]`
          match x.lo, x.hi with
          | some xl, some xh =>
            let negPart : Option ApproxInt := if yl < 0 then some (fdivRangeNoZero xl xh yl (-1)) else none
            let posPart : Option ApproxInt := if yh > 0 then some (fdivRangeNoZero xl xh 1 yh) else none
            { val := joinApproxInt negPart posPart, canErr := true }
          | _, _ => { val := some ApproxInt.top, canErr := true }
      | some yl, none =>
        if yl > 0 then { val := some ApproxInt.top, canErr := a.canErr || b.canErr }
        else { val := some ApproxInt.top, canErr := true }
      | none, some yh =>
        if yh < 0 then { val := some ApproxInt.top, canErr := a.canErr || b.canErr }
        else { val := some ApproxInt.top, canErr := true }
      | none, none =>
        { val := some ApproxInt.top, canErr := true }

/-- Interval `<=` returning exact `ApproxResult ApproxBool`. -/
def aiLe (a b : ApproxResult ApproxInt) : ApproxResult ApproxBool :=
  match a.val, b.val with
  | none, _ | _, none => { val := none, canErr := a.canErr || b.canErr }
  | some x, some y =>
    let definitelyTrue : Bool :=
      match x.hi, y.lo with
      | some xh, some yl => decide (xh ≤ yl)
      | _, _             => false
    let definitelyFalse : Bool :=
      match x.lo, y.hi with
      | some xl, some yh => decide (yh < xl)
      | _, _             => false
    let tv : ApproxBool :=
      if definitelyTrue then .tTrue
      else if definitelyFalse then .tFalse
      else .tUnknown
    { val := some tv, canErr := a.canErr || b.canErr }

/-- Exact AFT conditional `if(cond, t, e)` — identical-branch collapse falls out of `joinApproxInt`! -/
def aiIf (cond : ApproxResult ApproxBool) (t e : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  match cond.val with
  | none           => { val := none, canErr := cond.canErr }
  | some .tTrue    => { val := t.val, canErr := cond.canErr || t.canErr }
  | some .tFalse   => { val := e.val, canErr := cond.canErr || e.canErr }
  | some .tUnknown => { val := joinApproxInt t.val e.val, canErr := cond.canErr || t.canErr || e.canErr }

/-- Concrete extended operations on `Option Int` (`none = ⊥_err`). -/
def cIntAdd (x y : Option Int) : Option Int :=
  match x, y with | some a, some b => some (a + b) | _, _ => none

def cIntSub (x y : Option Int) : Option Int :=
  match x, y with | some a, some b => some (a - b) | _, _ => none

def cIntMin (x y : Option Int) : Option Int :=
  match x, y with | some a, some b => some (intMin a b) | _, _ => none

def cIntMax (x y : Option Int) : Option Int :=
  match x, y with | some a, some b => some (intMax a b) | _, _ => none

def cIntMul (x y : Option Int) : Option Int :=
  match x, y with | some a, some b => some (a * b) | _, _ => none

def cIntFdiv (x y : Option Int) : Option Int :=
  match x, y with
  | some a, some b => if b == 0 then none else some (Int.fdiv a b)
  | _, _           => none

def cIntLe (x y : Option Int) : Option Bool :=
  match x, y with | some a, some b => some (decide (a ≤ b)) | _, _ => none

def cIntIf (c : Option Bool) (t e : Option Int) : Option Int :=
  match c with
  | none       => none
  | some true  => t
  | some false => e

/-! ### Kernel-Verified γ-Soundness & Precision Monotonicity Proofs for `ApproxInt` -/

theorem aiAdd_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiAdd a b).inGamma ApproxInt.mem (cIntAdd x y) := by
  cases x with
  | none =>
    simp [cIntAdd, ApproxResult.inGamma, aiAdd]
    exact Or.inl hx
  | some dx =>
    cases y with
    | none =>
      simp [cIntAdd, ApproxResult.inGamma, aiAdd]
      exact Or.inr hy
    | some dy =>
      rcases hx with ⟨va, hva, hloA, hhiA⟩
      rcases hy with ⟨vb, hvb, hloB, hhiB⟩
      refine ⟨aiAddInterval va vb, by simp [aiAdd, hva, hvb], ?_, ?_⟩
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases la <;> cases lb <;> simp_all [aiAddInterval, optAddLo, leLo] <;> omega
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases ha <;> cases hb <;> simp_all [aiAddInterval, optAddHi, leHi] <;> omega

theorem aiAdd_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2) :
    ApproxResult.infoLe ApproxInt.le (aiAdd a1 b1) (aiAdd a2 b2) := by
  constructor
  · intro hErr
    simp [aiAdd] at hErr ⊢
    cases hErr with
    | inl h => exact Or.inl (ha.1 h)
    | inr h => exact Or.inr (hb.1 h)
  · intro v2 hv2
    cases hA2 : a2.val with
    | none => simp [aiAdd, hA2] at hv2
    | some va2 =>
      cases hB2 : b2.val with
      | none => simp [aiAdd, hA2, hB2] at hv2
      | some vb2 =>
        simp [aiAdd, hA2, hB2] at hv2
        subst hv2
        rcases ha.2 va2 hA2 with ⟨va1, hA1, hleA⟩
        rcases hb.2 vb2 hB2 with ⟨vb1, hB1, hleB⟩
        refine ⟨aiAddInterval va1 vb1, by simp [aiAdd, hA1, hB1], ?_, ?_⟩
        · rcases va1 with ⟨la1, ha1⟩; rcases va2 with ⟨la2, ha2⟩
          rcases vb1 with ⟨lb1, hb1⟩; rcases vb2 with ⟨lb2, hb2⟩
          rcases hleA with ⟨hla, _⟩; rcases hleB with ⟨hlb, _⟩
          cases la1 <;> cases la2 <;> cases lb1 <;> cases lb2 <;>
            simp_all [aiAddInterval, optAddLo, optLoLe] <;> omega
        · rcases va1 with ⟨la1, ha1⟩; rcases va2 with ⟨la2, ha2⟩
          rcases vb1 with ⟨lb1, hb1⟩; rcases vb2 with ⟨lb2, hb2⟩
          rcases hleA with ⟨_, hha⟩; rcases hleB with ⟨_, hhb⟩
          cases ha1 <;> cases ha2 <;> cases hb1 <;> cases hb2 <;>
            simp_all [aiAddInterval, optAddHi, optHiLe] <;> omega

theorem aiSub_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiSub a b).inGamma ApproxInt.mem (cIntSub x y) := by
  cases x with
  | none => simp [cIntSub, ApproxResult.inGamma, aiSub]; exact Or.inl hx
  | some dx =>
    cases y with
    | none => simp [cIntSub, ApproxResult.inGamma, aiSub]; exact Or.inr hy
    | some dy =>
      rcases hx with ⟨va, hva, hloA, hhiA⟩
      rcases hy with ⟨vb, hvb, hloB, hhiB⟩
      refine ⟨aiSubInterval va vb, by simp [aiSub, hva, hvb], ?_, ?_⟩
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases la <;> cases hb <;> simp_all [aiSubInterval, aiAddInterval, aiNegInterval, optAddLo, optNeg, leLo, leHi] <;> omega
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases ha <;> cases lb <;> simp_all [aiSubInterval, aiAddInterval, aiNegInterval, optAddHi, optNeg, leLo, leHi] <;> omega

theorem aiMin_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiMin a b).inGamma ApproxInt.mem (cIntMin x y) := by
  cases x with
  | none => simp [cIntMin, ApproxResult.inGamma, aiMin]; exact Or.inl hx
  | some dx =>
    cases y with
    | none => simp [cIntMin, ApproxResult.inGamma, aiMin]; exact Or.inr hy
    | some dy =>
      rcases hx with ⟨va, hva, hloA, hhiA⟩
      rcases hy with ⟨vb, hvb, hloB, hhiB⟩
      refine ⟨aiMinInterval va vb, by simp [aiMin, hva, hvb], ?_, ?_⟩
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases la <;> cases lb <;> simp_all [aiMinInterval, optMinLo, leLo, intMin] <;>
          first | omega | (split <;> omega) | (split <;> split <;> omega)
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases ha <;> cases hb <;> simp_all [aiMinInterval, optMinHi, leHi, intMin] <;>
          first | omega | (split <;> omega) | (split <;> split <;> omega)

theorem aiMax_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiMax a b).inGamma ApproxInt.mem (cIntMax x y) := by
  cases x with
  | none => simp [cIntMax, ApproxResult.inGamma, aiMax]; exact Or.inl hx
  | some dx =>
    cases y with
    | none => simp [cIntMax, ApproxResult.inGamma, aiMax]; exact Or.inr hy
    | some dy =>
      rcases hx with ⟨va, hva, hloA, hhiA⟩
      rcases hy with ⟨vb, hvb, hloB, hhiB⟩
      refine ⟨aiMaxInterval va vb, by simp [aiMax, hva, hvb], ?_, ?_⟩
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases la <;> cases lb <;> simp_all [aiMaxInterval, optMaxLo, leLo, intMax] <;>
          first | omega | (split <;> omega) | (split <;> split <;> omega)
      · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases ha <;> cases hb <;> simp_all [aiMaxInterval, optMaxHi, leHi, intMax] <;>
          first | omega | (split <;> omega) | (split <;> split <;> omega)

private theorem intMin4_le_1 (a b c d : Int) : intMin4 a b c d ≤ a :=
  Int.le_trans (intMin_le_left _ _) (intMin_le_left _ _)
private theorem intMin4_le_2 (a b c d : Int) : intMin4 a b c d ≤ b :=
  Int.le_trans (intMin_le_left _ _) (intMin_le_right _ _)
private theorem intMin4_le_3 (a b c d : Int) : intMin4 a b c d ≤ c :=
  Int.le_trans (intMin_le_right _ _) (intMin_le_left _ _)
private theorem intMin4_le_4 (a b c d : Int) : intMin4 a b c d ≤ d :=
  Int.le_trans (intMin_le_right _ _) (intMin_le_right _ _)

private theorem intMax4_ge_1 (a b c d : Int) : a ≤ intMax4 a b c d :=
  Int.le_trans (intMax_le_left _ _) (intMax_le_left _ _)
private theorem intMax4_ge_2 (a b c d : Int) : b ≤ intMax4 a b c d :=
  Int.le_trans (intMax_le_right _ _) (intMax_le_left _ _)
private theorem intMax4_ge_3 (a b c d : Int) : c ≤ intMax4 a b c d :=
  Int.le_trans (intMax_le_left _ _) (intMax_le_right _ _)
private theorem intMax4_ge_4 (a b c d : Int) : d ≤ intMax4 a b c d :=
  Int.le_trans (intMax_le_right _ _) (intMax_le_right _ _)

private theorem int_mul_le_of_nonpos_left {k a b : Int} (h : a ≤ b) (hk : k ≤ 0) :
    k * b ≤ k * a := by
  have hnn : 0 ≤ -k := by omega
  have h1 : (-k) * a ≤ (-k) * b := Int.mul_le_mul_of_nonneg_left h hnn
  rw [Int.neg_mul, Int.neg_mul] at h1
  omega

private theorem int_mul_le_of_nonpos_right {k a b : Int} (h : a ≤ b) (hk : k ≤ 0) :
    b * k ≤ a * k := by
  rw [Int.mul_comm b k, Int.mul_comm a k]
  exact int_mul_le_of_nonpos_left h hk

private theorem int_mul_bounds {al ah bl bh x y : Int}
    (hxL : al ≤ x) (hxH : x ≤ ah) (hyL : bl ≤ y) (hyH : y ≤ bh) :
    intMin4 (al * bl) (al * bh) (ah * bl) (ah * bh) ≤ x * y ∧
    x * y ≤ intMax4 (al * bl) (al * bh) (ah * bl) (ah * bh) := by
  have hLinear : ∀ (k : Int),
      intMin (k * bl) (k * bh) ≤ k * y ∧ k * y ≤ intMax (k * bl) (k * bh) := by
    intro k
    by_cases hk : 0 ≤ k
    · have h1 := Int.mul_le_mul_of_nonneg_left hyL hk
      have h2 := Int.mul_le_mul_of_nonneg_left hyH hk
      exact ⟨Int.le_trans (intMin_le_left _ _) h1, Int.le_trans h2 (intMax_le_right _ _)⟩
    · have hk' : k ≤ 0 := by omega
      have h1 := int_mul_le_of_nonpos_left hyH hk'
      have h2 := int_mul_le_of_nonpos_left hyL hk'
      exact ⟨Int.le_trans (intMin_le_right _ _) h1, Int.le_trans h2 (intMax_le_left _ _)⟩
  have ⟨hAL, hAH⟩ := hLinear al
  have ⟨hBL, hBH⟩ := hLinear ah
  by_cases hy : 0 ≤ y
  · have h1 := Int.mul_le_mul_of_nonneg_right hxL hy
    have h2 := Int.mul_le_mul_of_nonneg_right hxH hy
    exact ⟨Int.le_trans (intMin_le_left _ _) (Int.le_trans hAL h1),
           Int.le_trans h2 (Int.le_trans hBH (intMax_le_right _ _))⟩
  · have hy' : y ≤ 0 := by omega
    have h1 := int_mul_le_of_nonpos_right hxH hy'
    have h2 := int_mul_le_of_nonpos_right hxL hy'
    exact ⟨Int.le_trans (intMin_le_right _ _) (Int.le_trans hBL h1),
           Int.le_trans h2 (Int.le_trans hAH (intMax_le_left _ _))⟩

theorem aiMul_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiMul a b).inGamma ApproxInt.mem (cIntMul x y) := by
  cases x with
  | none => simp [cIntMul, ApproxResult.inGamma, aiMul]; exact Or.inl hx
  | some dx =>
    cases y with
    | none => simp [cIntMul, ApproxResult.inGamma, aiMul]; exact Or.inr hy
    | some dy =>
      rcases hx with ⟨va, hva, hloA, hhiA⟩
      rcases hy with ⟨vb, hvb, hloB, hhiB⟩
      refine ⟨aiMulInterval va vb, by simp [aiMul, hva, hvb], ?_⟩
      unfold aiMulInterval
      by_cases hZero : (va == ApproxInt.exact 0 || vb == ApproxInt.exact 0) = true
      · rw [if_pos hZero]
        simp only [Bool.or_eq_true, beq_iff_eq] at hZero
        cases hZero with
        | inl hA0 =>
          subst hA0
          have hdx : dx = 0 := by dsimp [ApproxInt.exact, leLo, leHi] at hloA hhiA; omega
          subst hdx; simp [ApproxInt.mem, ApproxInt.exact, leLo, leHi]
        | inr hB0 =>
          subst hB0
          have hdy : dy = 0 := by dsimp [ApproxInt.exact, leLo, leHi] at hloB hhiB; omega
          subst hdy; simp [ApproxInt.mem, ApproxInt.exact, leLo, leHi]
      · rw [if_neg hZero]
        rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
        cases la <;> cases ha <;> cases lb <;> cases hb
        all_goals try exact ⟨trivial, trivial⟩
        exact int_mul_bounds hloA hhiA hloB hhiB

private theorem aiLe_canErr (a b : ApproxResult ApproxInt) :
    (aiLe a b).canErr = (a.canErr || b.canErr) := by
  unfold aiLe
  cases a.val <;> cases b.val <;> rfl

theorem aiLe_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiLe a b).inGamma ApproxBool.mem (cIntLe x y) := by
  cases x with
  | none =>
    simp only [cIntLe, ApproxResult.inGamma, aiLe_canErr, Bool.or_eq_true]
    exact Or.inl hx
  | some dx =>
    cases y with
    | none =>
      simp only [cIntLe, ApproxResult.inGamma, aiLe_canErr, Bool.or_eq_true]
      exact Or.inr hy
    | some dy =>
      rcases hx with ⟨va, hva, hloA, hhiA⟩
      rcases hy with ⟨vb, hvb, hloB, hhiB⟩
      dsimp [cIntLe, ApproxResult.inGamma, aiLe]
      rw [hva, hvb]
      refine ⟨_, rfl, ?_⟩
      rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
      cases ha <;> cases lb <;> cases la <;> cases hb <;>
        simp_all [ApproxBool.mem, leLo, leHi] <;>
        first
        | trivial
        | (split <;> simp_all [ApproxBool.mem] <;> omega)
        | (split <;> simp_all [ApproxBool.mem] <;> try (split <;> simp_all [ApproxBool.mem] <;> omega) <;> try omega)

theorem aiIf_gamma_sound (c : ApproxResult ApproxBool) (t e : ApproxResult ApproxInt)
    (xc : Option Bool) (xt xe : Option Int)
    (hc : c.inGamma ApproxBool.mem xc)
    (ht : t.inGamma ApproxInt.mem xt)
    (he : e.inGamma ApproxInt.mem xe) :
    (aiIf c t e).inGamma ApproxInt.mem (cIntIf xc xt xe) := by
  cases xc with
  | none =>
    have hce : c.canErr = true := hc
    cases hcv : c.val with
    | none => simp [cIntIf, ApproxResult.inGamma, aiIf, hcv, hce]
    | some tv => cases tv <;> simp [cIntIf, ApproxResult.inGamma, aiIf, hcv, hce]
  | some b =>
    rcases hc with ⟨vc, hvc, hmemC⟩
    cases b with
    | true =>
      cases vc with
      | tFalse => cases hmemC
      | tTrue =>
        cases xt with
        | none => simp [cIntIf, ApproxResult.inGamma, aiIf, hvc]; exact Or.inr ht
        | some dt =>
          rcases ht with ⟨vt, hvt, hmemT⟩
          exact ⟨vt, by simp [aiIf, hvc, hvt], hmemT⟩
      | tUnknown =>
        cases xt with
        | none => simp [cIntIf, ApproxResult.inGamma, aiIf, hvc]; exact Or.inl (Or.inr ht)
        | some dt =>
          rcases ht with ⟨vt, hvt, hloT, hhiT⟩
          cases hve : e.val with
          | none => exact ⟨vt, by simp [aiIf, hvc, hvt, hve, joinApproxInt], hloT, hhiT⟩
          | some ve =>
            refine ⟨{ lo := optMinLo vt.lo ve.lo, hi := optMaxHi vt.hi ve.hi },
                    by simp [aiIf, hvc, hvt, hve, joinApproxInt], ?_, ?_⟩
            · rcases vt with ⟨lt, ht'⟩; rcases ve with ⟨le', he'⟩
              cases lt <;> cases le' <;> simp_all [optMinLo, leLo, intMin] <;> split <;> omega
            · rcases vt with ⟨lt, ht'⟩; rcases ve with ⟨le', he'⟩
              cases ht' <;> cases he' <;> simp_all [optMaxHi, leHi, intMax] <;> split <;> omega
    | false =>
      cases vc with
      | tTrue => cases hmemC
      | tFalse =>
        cases xe with
        | none => simp [cIntIf, ApproxResult.inGamma, aiIf, hvc]; exact Or.inr he
        | some de =>
          rcases he with ⟨ve, hve, hmemE⟩
          exact ⟨ve, by simp [aiIf, hvc, hve], hmemE⟩
      | tUnknown =>
        cases xe with
        | none => simp [cIntIf, ApproxResult.inGamma, aiIf, hvc]; exact Or.inr he
        | some de =>
          rcases he with ⟨ve, hve, hloE, hhiE⟩
          cases hvt : t.val with
          | none => exact ⟨ve, by simp [aiIf, hvc, hvt, hve, joinApproxInt], hloE, hhiE⟩
          | some vt =>
            refine ⟨{ lo := optMinLo vt.lo ve.lo, hi := optMaxHi vt.hi ve.hi },
                    by simp [aiIf, hvc, hvt, hve, joinApproxInt], ?_, ?_⟩
            · rcases vt with ⟨lt, ht'⟩; rcases ve with ⟨le', he'⟩
              cases lt <;> cases le' <;> simp_all [optMinLo, leLo, intMin] <;> split <;> omega
            · rcases vt with ⟨lt, ht'⟩; rcases ve with ⟨le', he'⟩
              cases ht' <;> cases he' <;> simp_all [optMaxHi, leHi, intMax] <;> split <;> omega

theorem aiLe_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2) :
    ApproxResult.infoLe ApproxBool.le (aiLe a1 b1) (aiLe a2 b2) := by
  constructor
  · intro hErr
    rw [aiLe_canErr, Bool.or_eq_true] at hErr ⊢
    cases hErr with
    | inl h => exact Or.inl (ha.1 h)
    | inr h => exact Or.inr (hb.1 h)
  · intro v2 hv2
    cases hA2 : a2.val with
    | none => simp [aiLe, hA2] at hv2
    | some va2 =>
      cases hB2 : b2.val with
      | none => simp [aiLe, hA2, hB2] at hv2
      | some vb2 =>
        rcases ha.2 va2 hA2 with ⟨va1, hA1, hla, hha⟩
        rcases hb.2 vb2 hB2 with ⟨vb1, hB1, hlb, hhb⟩
        simp only [aiLe, hA2, hB2, Option.some.injEq] at hv2
        subst hv2
        refine ⟨_, by simp [aiLe, hA1, hB1], ?_⟩
        rcases va1 with ⟨la1, ha1⟩; rcases va2 with ⟨la2, ha2⟩
        rcases vb1 with ⟨lb1, hb1⟩; rcases vb2 with ⟨lb2, hb2⟩
        cases ha1 <;> cases ha2 <;> cases lb1 <;> cases lb2 <;>
          cases la1 <;> cases la2 <;> cases hb1 <;> cases hb2 <;>
          simp_all [ApproxBool.le, Truth3.infoLe, optLoLe, optHiLe] <;>
          first
          | trivial
          | (split <;> simp_all [Truth3.infoLe] <;> omega)
          | (split <;> simp_all [Truth3.infoLe] <;> try (split <;> simp_all [Truth3.infoLe] <;> omega) <;> try omega)

theorem aiIf_info_monotone {c1 c2 : ApproxResult ApproxBool}
    {t1 t2 e1 e2 : ApproxResult ApproxInt}
    (hc : ApproxResult.infoLe ApproxBool.le c1 c2)
    (ht : ApproxResult.infoLe ApproxInt.le t1 t2)
    (he : ApproxResult.infoLe ApproxInt.le e1 e2) :
    ApproxResult.infoLe ApproxInt.le (aiIf c1 t1 e1) (aiIf c2 t2 e2) := by
  have hJoinLeft : ∀ (a b : Option ApproxInt) (va : ApproxInt),
      a = some va → ∃ vj, joinApproxInt a b = some vj ∧ ApproxInt.le vj va := by
    intro a b va ha
    subst ha
    cases b with
    | none => exact ⟨va, rfl, ApproxInt.le_refl va⟩
    | some vb =>
      refine ⟨{ lo := optMinLo va.lo vb.lo, hi := optMaxHi va.hi vb.hi }, rfl, ?_, ?_⟩
      · rcases va with ⟨la, ha'⟩; rcases vb with ⟨lb, hb'⟩
        cases la <;> cases lb <;> simp [optMinLo, optLoLe, intMin] <;> split <;> omega
      · rcases va with ⟨la, ha'⟩; rcases vb with ⟨lb, hb'⟩
        cases ha' <;> cases hb' <;> simp [optMaxHi, optHiLe, intMax] <;> split <;> omega
  have hJoinRight : ∀ (a b : Option ApproxInt) (vb : ApproxInt),
      b = some vb → ∃ vj, joinApproxInt a b = some vj ∧ ApproxInt.le vj vb := by
    intro a b vb hb
    subst hb
    cases a with
    | none => exact ⟨vb, rfl, ApproxInt.le_refl vb⟩
    | some va =>
      refine ⟨{ lo := optMinLo va.lo vb.lo, hi := optMaxHi va.hi vb.hi }, rfl, ?_, ?_⟩
      · rcases va with ⟨la, ha'⟩; rcases vb with ⟨lb, hb'⟩
        cases la <;> cases lb <;> simp [optMinLo, optLoLe, intMin] <;> split <;> omega
      · rcases va with ⟨la, ha'⟩; rcases vb with ⟨lb, hb'⟩
        cases ha' <;> cases hb' <;> simp [optMaxHi, optHiLe, intMax] <;> split <;> omega
  have hJoinMono : ∀ {a1 a2 b1 b2 : Option ApproxInt} {v2 : ApproxInt},
      (∀ va2, a2 = some va2 → ∃ va1, a1 = some va1 ∧ ApproxInt.le va1 va2) →
      (∀ vb2, b2 = some vb2 → ∃ vb1, b1 = some vb1 ∧ ApproxInt.le vb1 vb2) →
      joinApproxInt a2 b2 = some v2 →
      ∃ v1, joinApproxInt a1 b1 = some v1 ∧ ApproxInt.le v1 v2 := by
    intro a1 a2 b1 b2 v2 ha' hb' hj2
    cases a2 with
    | none =>
      cases b2 with
      | none => simp [joinApproxInt] at hj2
      | some vb2 =>
        simp [joinApproxInt] at hj2; subst hj2
        rcases hb' vb2 rfl with ⟨vb1, hB1, hleB⟩
        rcases hJoinRight a1 b1 vb1 hB1 with ⟨vj, hJ, hleJ⟩
        refine ⟨vj, hJ, ?_, ?_⟩
        · rcases vj with ⟨lj, _⟩; rcases vb1 with ⟨l1, _⟩; rcases vb2 with ⟨l2, _⟩
          rcases hleJ with ⟨h1, _⟩; rcases hleB with ⟨h2, _⟩
          cases lj <;> cases l1 <;> cases l2 <;> simp_all [optLoLe] <;> omega
        · rcases vj with ⟨_, hj'⟩; rcases vb1 with ⟨_, h1'⟩; rcases vb2 with ⟨_, h2'⟩
          rcases hleJ with ⟨_, h1⟩; rcases hleB with ⟨_, h2⟩
          cases hj' <;> cases h1' <;> cases h2' <;> simp_all [optHiLe] <;> omega
    | some va2 =>
      cases b2 with
      | none =>
        simp [joinApproxInt] at hj2; subst hj2
        rcases ha' va2 rfl with ⟨va1, hA1, hleA⟩
        rcases hJoinLeft a1 b1 va1 hA1 with ⟨vj, hJ, hleJ⟩
        refine ⟨vj, hJ, ?_, ?_⟩
        · rcases vj with ⟨lj, _⟩; rcases va1 with ⟨l1, _⟩; rcases va2 with ⟨l2, _⟩
          rcases hleJ with ⟨h1, _⟩; rcases hleA with ⟨h2, _⟩
          cases lj <;> cases l1 <;> cases l2 <;> simp_all [optLoLe] <;> omega
        · rcases vj with ⟨_, hj'⟩; rcases va1 with ⟨_, h1'⟩; rcases va2 with ⟨_, h2'⟩
          rcases hleJ with ⟨_, h1⟩; rcases hleA with ⟨_, h2⟩
          cases hj' <;> cases h1' <;> cases h2' <;> simp_all [optHiLe] <;> omega
      | some vb2 =>
        simp [joinApproxInt] at hj2; subst hj2
        rcases ha' va2 rfl with ⟨va1, hA1, hla, hha⟩
        rcases hb' vb2 rfl with ⟨vb1, hB1, hlb, hhb⟩
        refine ⟨{ lo := optMinLo va1.lo vb1.lo, hi := optMaxHi va1.hi vb1.hi },
                by simp [joinApproxInt, hA1, hB1], ?_, ?_⟩
        · rcases va1 with ⟨la1, _⟩; rcases va2 with ⟨la2, _⟩
          rcases vb1 with ⟨lb1, _⟩; rcases vb2 with ⟨lb2, _⟩
          cases la1 <;> cases la2 <;> cases lb1 <;> cases lb2 <;>
            simp_all [optMinLo, optLoLe, intMin] <;> try (split <;> split <;> omega) <;> try (split <;> omega)
        · rcases va1 with ⟨_, ha1⟩; rcases va2 with ⟨_, ha2⟩
          rcases vb1 with ⟨_, hb1⟩; rcases vb2 with ⟨_, hb2⟩
          cases ha1 <;> cases ha2 <;> cases hb1 <;> cases hb2 <;>
            simp_all [optMaxHi, optHiLe, intMax] <;> try (split <;> split <;> omega) <;> try (split <;> omega)
  cases hC2 : c2.val with
  | none =>
    constructor
    · intro hErr
      simp [aiIf, hC2] at hErr
      have hC1Err := hc.1 hErr
      cases hC1 : c1.val with
      | none => simp [aiIf, hC1, hC1Err]
      | some tc1 => cases tc1 <;> simp [aiIf, hC1, hC1Err]
    · intro v2 hv2; simp [aiIf, hC2] at hv2
  | some tc2 =>
    rcases hc.2 tc2 hC2 with ⟨tc1, hC1, hleC⟩
    cases tc2 with
    | tTrue =>
      cases tc1 with
      | tFalse => simp [ApproxBool.le, Truth3.infoLe] at hleC
      | tTrue =>
        constructor
        · intro hErr; simp [aiIf, hC2] at hErr; simp [aiIf, hC1]
          cases hErr with
          | inl h => exact Or.inl (hc.1 h)
          | inr h => exact Or.inr (ht.1 h)
        · intro v2 hv2; simp [aiIf, hC2] at hv2
          rcases ht.2 v2 hv2 with ⟨v1, hT1, hleT⟩
          exact ⟨v1, by simp [aiIf, hC1, hT1], hleT⟩
      | tUnknown =>
        constructor
        · intro hErr; simp [aiIf, hC2] at hErr; simp [aiIf, hC1]
          cases hErr with
          | inl h => exact Or.inl (Or.inl (hc.1 h))
          | inr h => exact Or.inl (Or.inr (ht.1 h))
        · intro v2 hv2; simp [aiIf, hC2] at hv2
          rcases ht.2 v2 hv2 with ⟨v1, hT1, hleT⟩
          rcases hJoinLeft t1.val e1.val v1 hT1 with ⟨vj, hJ, hleJ⟩
          refine ⟨vj, by simp [aiIf, hC1, hJ], ?_, ?_⟩
          · rcases vj with ⟨lj, _⟩; rcases v1 with ⟨l1, _⟩; rcases v2 with ⟨l2, _⟩
            rcases hleJ with ⟨h1, _⟩; rcases hleT with ⟨h2, _⟩
            cases lj <;> cases l1 <;> cases l2 <;> simp_all [optLoLe] <;> omega
          · rcases vj with ⟨_, hj'⟩; rcases v1 with ⟨_, h1'⟩; rcases v2 with ⟨_, h2'⟩
            rcases hleJ with ⟨_, h1⟩; rcases hleT with ⟨_, h2⟩
            cases hj' <;> cases h1' <;> cases h2' <;> simp_all [optHiLe] <;> omega
    | tFalse =>
      cases tc1 with
      | tTrue => simp [ApproxBool.le, Truth3.infoLe] at hleC
      | tFalse =>
        constructor
        · intro hErr; simp [aiIf, hC2] at hErr; simp [aiIf, hC1]
          cases hErr with
          | inl h => exact Or.inl (hc.1 h)
          | inr h => exact Or.inr (he.1 h)
        · intro v2 hv2; simp [aiIf, hC2] at hv2
          rcases he.2 v2 hv2 with ⟨v1, hE1, hleE⟩
          exact ⟨v1, by simp [aiIf, hC1, hE1], hleE⟩
      | tUnknown =>
        constructor
        · intro hErr; simp [aiIf, hC2] at hErr; simp [aiIf, hC1]
          cases hErr with
          | inl h => exact Or.inl (Or.inl (hc.1 h))
          | inr h => exact Or.inr (he.1 h)
        · intro v2 hv2; simp [aiIf, hC2] at hv2
          rcases he.2 v2 hv2 with ⟨v1, hE1, hleE⟩
          rcases hJoinRight t1.val e1.val v1 hE1 with ⟨vj, hJ, hleJ⟩
          refine ⟨vj, by simp [aiIf, hC1, hJ], ?_, ?_⟩
          · rcases vj with ⟨lj, _⟩; rcases v1 with ⟨l1, _⟩; rcases v2 with ⟨l2, _⟩
            rcases hleJ with ⟨h1, _⟩; rcases hleE with ⟨h2, _⟩
            cases lj <;> cases l1 <;> cases l2 <;> simp only [optLoLe] at h1 h2 ⊢ <;> first | trivial | omega | cases h1 | cases h2
          · rcases vj with ⟨_, hj'⟩; rcases v1 with ⟨_, h1'⟩; rcases v2 with ⟨_, h2'⟩
            rcases hleJ with ⟨_, h1⟩; rcases hleE with ⟨_, h2⟩
            cases hj' <;> cases h1' <;> cases h2' <;> simp only [optHiLe] at h1 h2 ⊢ <;> first | trivial | omega | cases h1 | cases h2
    | tUnknown =>
      cases tc1 with
      | tTrue => simp [ApproxBool.le, Truth3.infoLe] at hleC
      | tFalse => simp [ApproxBool.le, Truth3.infoLe] at hleC
      | tUnknown =>
        constructor
        · intro hErr; simp [aiIf, hC2] at hErr; simp [aiIf, hC1]
          cases hErr with
          | inl h =>
            cases h with
            | inl h1 => exact Or.inl (Or.inl (hc.1 h1))
            | inr h2 => exact Or.inl (Or.inr (ht.1 h2))
          | inr h3 => exact Or.inr (he.1 h3)
        · intro v2 hv2; simp [aiIf, hC2] at hv2
          rcases hJoinMono ht.2 he.2 hv2 with ⟨v1, hJ1, hle1⟩
          exact ⟨v1, by simp [aiIf, hC1, hJ1], hle1⟩

/-! ## 4. Domain 3 & 4: `ApproxDate` and `ApproxSet` (Closed / Open World) -/

structure ApproxDate where
  earliest : Option Date
  latest   : Option Date
  deriving Repr, DecidableEq

def ApproxDate.exact (d : Date) : ApproxDate := { earliest := some d, latest := some d }
def ApproxDate.top : ApproxDate := { earliest := none, latest := none }

/-- Finite set approximation: `must ⊆ may` when `may = some ms`, or Open World when `may = none`. -/
structure ApproxSet (α : Type) where
  must : List α
  may  : Option (List α)
  deriving Repr, DecidableEq

def ApproxSet.closed {α : Type} (must may : List α) : ApproxSet α :=
  { must := must, may := some may }

def ApproxSet.openWorld {α : Type} (must : List α) : ApproxSet α :=
  { must := must, may := none }

def ApproxSet.mem {α : Type} (S : α → Prop) (a : ApproxSet α) : Prop :=
  (∀ x, x ∈ a.must → S x) ∧
  (match a.may with
   | none    => True
   | some ms => ∀ x, S x → x ∈ ms)

/-! ## 5. Exact Sound & Tight Interval Pro-Rata Allocation (`allocation_cap_soundness`) -/

/-- Exact concrete pro-rata allocation for non-negative claim `a`, other claims sum `sOther`, and cap `c`:
    `min(a, ⌊a * c / (a + sOther)⌋)`. Note `a = 0` or `c = 0` yields `0` cleanly (even at `sOther = 0`). -/
def proRataNat (a sOther c : Nat) : Nat :=
  min a ((a * c) / (a + sOther))

private theorem nat_div_le_div_right {a b c : Nat} (h : a ≤ b) : a / c ≤ b / c := by
  by_cases hc : c = 0
  · subst hc; simp
  · have hPos : 0 < c := Nat.pos_of_ne_zero hc
    rw [Nat.le_div_iff_mul_le hPos]
    exact Nat.le_trans (Nat.div_mul_le_self a c) h

private theorem nat_div_le_div_left {a b c : Nat} (h : b ≤ c) (hb : 0 < b) : a / c ≤ a / b := by
  rw [Nat.le_div_iff_mul_le hb]
  exact Nat.le_trans (Nat.mul_le_mul_left (a / c) h) (Nat.div_mul_le_self a c)

private theorem nat_le_min {x a b : Nat} (h1 : x ≤ a) (h2 : x ≤ b) : x ≤ min a b := by
  omega

theorem proRataNat_le_claim (a s c : Nat) : proRataNat a s c ≤ a :=
  Nat.min_le_left _ _

theorem proRataNat_le_cap (a s c : Nat) : proRataNat a s c ≤ c := by
  unfold proRataNat
  by_cases h0 : a + s = 0
  · have ha : a = 0 := by omega
    subst ha; simp
  · have hPos : 0 < a + s := Nat.pos_of_ne_zero h0
    have hMul : a * c ≤ (a + s) * c := Nat.mul_le_mul_right c (Nat.le_add_right a s)
    have hDiv : (a * c) / (a + s) ≤ ((a + s) * c) / (a + s) := nat_div_le_div_right hMul
    rw [Nat.mul_div_cancel_left c hPos] at hDiv
    exact Nat.le_trans (Nat.min_le_right _ _) hDiv

theorem proRataNat_mono_cap {a s c1 c2 : Nat} (hc : c1 ≤ c2) :
    proRataNat a s c1 ≤ proRataNat a s c2 := by
  unfold proRataNat
  have hDiv : (a * c1) / (a + s) ≤ (a * c2) / (a + s) :=
    nat_div_le_div_right (Nat.mul_le_mul_left a hc)
  exact nat_le_min (Nat.min_le_left _ _) (Nat.le_trans (Nat.min_le_right _ _) hDiv)

theorem proRataNat_anti_other {a s1 s2 c : Nat} (hs : s1 ≤ s2) :
    proRataNat a s2 c ≤ proRataNat a s1 c := by
  unfold proRataNat
  by_cases ha : a = 0
  · subst ha; simp
  · have hPos : 0 < a + s1 := by omega
    have hLe : a + s1 ≤ a + s2 := Nat.add_le_add_left hs a
    have hDiv : (a * c) / (a + s2) ≤ (a * c) / (a + s1) := nat_div_le_div_left hLe hPos
    exact nat_le_min (Nat.min_le_left _ _) (Nat.le_trans (Nat.min_le_right _ _) hDiv)

theorem proRataNat_mono_claim {a1 a2 s c : Nat} (ha : a1 ≤ a2) :
    proRataNat a1 s c ≤ proRataNat a2 s c := by
  unfold proRataNat
  by_cases h1 : a1 = 0
  · subst h1; simp
  · have hPos1 : 0 < a1 := Nat.pos_of_ne_zero h1
    have hPosDen2 : 0 < a2 + s := by omega
    have hDivLe : (a1 * c) / (a1 + s) ≤ (a2 * c) / (a2 + s) := by
      rw [Nat.le_div_iff_mul_le hPosDen2]
      let q := (a1 * c) / (a1 + s)
      have hq : q * (a1 + s) ≤ a1 * c := Nat.div_mul_le_self (a1 * c) (a1 + s)
      have hStep1 : q * (a1 + s) * a2 ≤ a1 * c * a2 := Nat.mul_le_mul_right a2 hq
      have hStep2 : q * (a2 + s) * a1 ≤ q * (a1 + s) * a2 := by
        have hS : s * a1 ≤ s * a2 := Nat.mul_le_mul_left s ha
        have hExpand1 : q * (a2 + s) * a1 = q * (a2 * a1) + q * (s * a1) := by
          rw [Nat.mul_add, Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc]
        have hExpand2 : q * (a1 + s) * a2 = q * (a1 * a2) + q * (s * a2) := by
          rw [Nat.mul_add, Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc]
        rw [hExpand1, hExpand2, Nat.mul_comm a2 a1]
        exact Nat.add_le_add_left (Nat.mul_le_mul_left q hS) _
      have hComb : q * (a2 + s) * a1 ≤ (a2 * c) * a1 := by
        have hComm : a1 * c * a2 = (a2 * c) * a1 := by
          rw [Nat.mul_assoc, Nat.mul_comm c a2, ← Nat.mul_assoc, Nat.mul_comm a1 a2, Nat.mul_assoc, Nat.mul_comm a1 c, ← Nat.mul_assoc]
        omega
      exact Nat.le_of_mul_le_mul_right hComb hPos1
    exact nat_le_min
      (Nat.le_trans (Nat.min_le_left _ _) ha)
      (Nat.le_trans (Nat.min_le_right _ _) hDivLe)

/-- Combined 3-argument monotonicity of `proRataNat`:
    increasing in `a` and `c`, decreasing in `sOther`. -/
theorem proRataNat_mono {a1 a2 s1 s2 c1 c2 : Nat}
    (ha : a1 ≤ a2) (hs : s2 ≤ s1) (hc : c1 ≤ c2) :
    proRataNat a1 s1 c1 ≤ proRataNat a2 s2 c2 :=
  Nat.le_trans (proRataNat_mono_claim ha)
    (Nat.le_trans (proRataNat_anti_other hs) (proRataNat_mono_cap hc))

/-- Helper: integer division sub-additivity `∑ (x_i / d) ≤ (∑ x_i) / d`. -/
private theorem sum_div_le_div_sum (xs : List Nat) (d : Nat) :
    (xs.map (fun x => x / d)).sum ≤ xs.sum / d := by
  induction xs with
  | nil => simp
  | cons h t ih =>
    by_cases hd : d = 0
    · subst hd
      simp only [List.map_cons, List.sum_cons, Nat.div_zero, Nat.zero_add] at ih ⊢
      exact ih
    · have hPos : 0 < d := Nat.pos_of_ne_zero hd
      simp only [List.map_cons, List.sum_cons]
      have h1 : h / d * d ≤ h := Nat.div_mul_le_self h d
      have h2 : t.sum / d * d ≤ t.sum := Nat.div_mul_le_self t.sum d
      have hSum : (h / d + t.sum / d) * d ≤ h + t.sum := by
        rw [Nat.add_mul]; omega
      have hLe : h / d + t.sum / d ≤ (h + t.sum) / d :=
        (Nat.le_div_iff_mul_le hPos).2 hSum
      omega

private theorem sum_mul_right (xs : List Nat) (c : Nat) :
    (xs.map (fun x => x * c)).sum = xs.sum * c := by
  induction xs with
  | nil => simp
  | cons h t ih =>
    simp only [List.map_cons, List.sum_cons, ih, Nat.add_mul]

/-- Universal Realized Cap Soundness: for ANY finite list of non-negative claims `xs` with total `S = xs.sum`,
    applying `proRataNat x (S - x) c` to each claim ALWAYS keeps the total realized allocation `≤ c`! -/
theorem proRataNat_realized_sum_le_cap (xs : List Nat) (c : Nat) :
    let S := xs.sum
    (xs.map (fun x => proRataNat x (S - x) c)).sum ≤ c := by
  intro S
  by_cases hS : S ≤ c
  · have hEach : (xs.map (fun x => proRataNat x (S - x) c)).sum ≤ xs.sum := by
      have hGen : ∀ (ys : List Nat), (ys.map (fun x => proRataNat x (S - x) c)).sum ≤ ys.sum := by
        intro ys
        induction ys with
        | nil => simp
        | cons h t ih =>
          simp only [List.map_cons, List.sum_cons]
          have := proRataNat_le_claim h (S - h) c
          omega
      exact hGen xs
    exact Nat.le_trans hEach hS
  · have hPosS : 0 < S := by omega
    have hStep : ∀ (ys : List Nat),
        (∀ y, y ∈ ys → y ≤ S) →
        (ys.map (fun x => proRataNat x (S - x) c)).sum ≤ (ys.map (fun x => (x * c) / S)).sum := by
      intro ys hMem
      induction ys with
      | nil => simp
      | cons h t ih =>
        simp only [List.map_cons, List.sum_cons]
        have hh : h ≤ S := hMem h (List.mem_cons_self _ _)
        have hEq : h + (S - h) = S := Nat.add_sub_of_le hh
        have hMin : proRataNat h (S - h) c ≤ (h * c) / S := by
          unfold proRataNat; rw [hEq]; exact Nat.min_le_right _ _
        have hTail := ih (fun y hy => hMem y (List.mem_cons_of_mem _ hy))
        omega
    have hMemAll : ∀ y, y ∈ xs → y ≤ S := by
      intro y hy
      have hGen : ∀ (ys : List Nat), y ∈ ys → y ≤ ys.sum := by
        intro ys hIn
        induction ys with
        | nil => cases hIn
        | cons h t ih =>
          simp only [List.sum_cons]
          cases hIn with
          | head => omega
          | tail _ ht => have := ih ht; omega
      exact hGen xs hy
    have h1 := hStep xs hMemAll
    have hMapEq : xs.map (fun x => (x * c) / S) = (xs.map (fun x => x * c)).map (fun z => z / S) := by
      simp [List.map_map]
    have h2 : (xs.map (fun x => (x * c) / S)).sum ≤ (xs.sum * c) / S := by
      rw [hMapEq]
      have hSub := sum_div_le_div_sum (xs.map (fun x => x * c)) S
      rw [sum_mul_right] at hSub
      exact hSub
    have h3 : (xs.sum * c) / S = c := Nat.mul_div_cancel_left c hPosS
    omega

/-- Extended non-negative pro-rata bound (`none` represents `+∞` for upper bounds / open world). -/
def proRataExt (a sOther c : Option Nat) : Option Nat :=
  match a, sOther, c with
  | some 0, _, _          => some 0
  | _, _, some 0          => some 0
  | _, none, _            => some 0             -- `sOther = +∞` forces pro-rata share to `0`
  | some av, some _, none => some av            -- `cap = +∞`, finite `sOther`: uncapped `av`
  | none, some _, none    => none               -- `a = +∞, cap = +∞`: unbounded
  | none, some _, some cv => some cv            -- `a = +∞`, finite `cap`: approaches `cv`
  | some av, some sv, some cv => some (proRataNat av sv cv)

/-- Interval pro-rata bound for a single participant given `isMust`, claim `[lo, hi]`,
    other-participants sum `[sMin, sMax]` (`sMax = none` if open world or unbounded),
    and cap `[capLo, capHi]`. -/
def evalParticipantProRataBound
    (isMust : Bool)
    (claimLo : Nat) (claimHi : Option Nat)
    (sOtherMin : Nat) (sOtherMax : Option Nat)
    (capLo : Nat) (capHi : Option Nat) : Nat × Option Nat :=
  let allocLo : Nat :=
    if !isMust then 0
    else
      match sOtherMax with
      | none    => 0
      | some sm => proRataNat claimLo sm capLo
  let allocHi : Option Nat :=
    proRataExt claimHi (some sOtherMin) capHi
  (allocLo, allocHi)

/-- Universal Kernel Theorem (`allocation_cap_soundness` — Member γ-Soundness):
    For ANY realization `(a, sOther, c)` within the participant's intervals (`a ∈ [claimLo, claimHi]`,
    `sOther ∈ [sOtherMin, sOtherMax]`, `c ∈ [capLo, capHi]`), the realized pro-rata allocation lies
    within `[allocLo, allocHi]`! -/
theorem evalParticipantProRataBound_gamma_sound
    (isMust : Bool)
    (claimLo : Nat) (claimHi : Option Nat)
    (sOtherMin : Nat) (sOtherMax : Option Nat)
    (capLo : Nat) (capHi : Option Nat)
    (a sOther c : Nat)
    (hPresent : isMust = true → claimLo ≤ a)
    (hHi : match claimHi with | none => True | some hi => a ≤ hi)
    (hSMin : sOtherMin ≤ sOther)
    (hSMax : match sOtherMax with | none => True | some sm => sOther ≤ sm)
    (hCLo : capLo ≤ c)
    (hCHi : match capHi with | none => True | some ch => c ≤ ch) :
    let (allocLo, allocHi) :=
      evalParticipantProRataBound isMust claimLo claimHi sOtherMin sOtherMax capLo capHi
    allocLo ≤ proRataNat a sOther c ∧
    (match allocHi with | none => True | some hi => proRataNat a sOther c ≤ hi) := by
  dsimp [evalParticipantProRataBound]
  constructor
  · cases isMust with
    | false => exact Nat.zero_le _
    | true =>
      dsimp
      cases sOtherMax with
      | none => exact Nat.zero_le _
      | some sm => exact proRataNat_mono (hPresent rfl) hSMax hCLo
  · cases claimHi with
    | none =>
      cases capHi with
      | none => trivial
      | some ch =>
        dsimp [proRataExt]
        cases ch with
        | zero => exact Nat.le_trans (proRataNat_le_cap a sOther c) hCHi
        | succ _ => exact Nat.le_trans (proRataNat_le_cap a sOther c) hCHi
    | some hi =>
      cases capHi with
      | none =>
        cases hi with
        | zero =>
          have ha0 : a = 0 := by omega
          subst ha0; simp [proRataExt, proRataNat]
        | succ n =>
          dsimp [proRataExt]
          exact Nat.le_trans (proRataNat_le_claim a sOther c) hHi
      | some ch =>
        cases hi with
        | zero =>
          have ha0 : a = 0 := by omega
          subst ha0; simp [proRataExt, proRataNat]
        | succ _ =>
          cases ch with
          | zero =>
            have hc0 : c = 0 := by omega
            subst hc0; simp [proRataExt, proRataNat]
          | succ _ =>
            dsimp [proRataExt]
            exact proRataNat_mono hHi hSMin hCHi

/-- Universal Kernel Theorem (`allocation_cap_soundness` — Must Lower-Bound Sum ≤ `capLo` with `may` / Open World):
    For any list of `must` participants with lower claims `los` and per-participant `sOtherMax ≥ S - lo`,
    `∑ allocLo_i ≤ capLo` holds unconditionally (adding `may` participants or open-world `none` only reduces `allocLo_i`). -/
theorem must_allocLo_sum_le_capLo (los : List Nat) (capLo : Nat) :
    let S := los.sum
    (los.map (fun lo => proRataNat lo (S - lo) capLo)).sum ≤ capLo :=
  proRataNat_realized_sum_le_cap los capLo

theorem must_allocLo_sum_le_capLo_with_may
    (entries : List (Nat × Option Nat)) (capLo : Nat)
    (hGe : ∀ p, p ∈ entries → match p.2 with | none => True | some sm => (entries.map Prod.fst).sum - p.1 ≤ sm) :
    (entries.map (fun p => match p.2 with | none => 0 | some sm => proRataNat p.1 sm capLo)).sum ≤ capLo := by
  let S := (entries.map Prod.fst).sum
  have hPointwise : ∀ (ys : List (Nat × Option Nat)),
      (∀ p, p ∈ ys → match p.2 with | none => True | some sm => S - p.1 ≤ sm) →
      (ys.map (fun p => match p.2 with | none => 0 | some sm => proRataNat p.1 sm capLo)).sum ≤
      (ys.map (fun p => proRataNat p.1 (S - p.1) capLo)).sum := by
    intro ys hY
    induction ys with
    | nil => simp
    | cons h t ih =>
      simp only [List.map_cons, List.sum_cons]
      have hh := hY h (List.mem_cons_self _ _)
      have hHead : (match h.2 with | none => 0 | some sm => proRataNat h.1 sm capLo) ≤ proRataNat h.1 (S - h.1) capLo := by
        cases h2 : h.2 with
        | none => exact Nat.zero_le _
        | some sm => rw [h2] at hh; exact proRataNat_anti_other hh
      have hTail := ih (fun p hp => hY p (List.mem_cons_of_mem _ hp))
      omega
  have h1 := hPointwise entries hGe
  have hMapEq : entries.map (fun p => proRataNat p.1 (S - p.1) capLo) =
      (entries.map Prod.fst).map (fun lo => proRataNat lo (S - lo) capLo) := by
    simp [List.map_map]
  rw [hMapEq] at h1
  exact Nat.le_trans h1 (must_allocLo_sum_le_capLo (entries.map Prod.fst) capLo)

end LexKernel.Semantics
