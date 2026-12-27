import LexKernel.Semantics.Interval
import LexKernel.Semantics.AbstractTruth

/-! Interval arithmetic, its soundness and precision order.
    Endpoint operations stay private to the verified implementation. -/
namespace LexKernel.Semantics
open LexKernel

def ApproxResult.wfInt (r : ApproxResult ApproxInt) : Prop :=
  ∀ v, r.val = some v → v.wf

/-- A well-formed refinement has witnesses for every finite endpoint and no gap. -/
theorem ApproxInt.infoLe_iff_gamma_subset (a b : ApproxResult ApproxInt) (hwf : b.wfInt) :
    ApproxResult.infoLe ApproxInt.le a b ↔ ∀ z, b.inGamma ApproxInt.mem z → a.inGamma ApproxInt.mem z := by
  apply ApproxResult.infoLe_iff_gamma_subset a b ApproxInt.le_compat
  · rintro ⟨lo, hi⟩ hb
    have hw := hwf _ hb
    refine ⟨lo.getD (hi.getD 0), ?_⟩
    cases lo <;> cases hi <;> simp_all [wf, mem, leLo, leHi]
  · rintro ⟨la, ha⟩ ⟨lb, hb⟩ heq h
    have hw := hwf _ heq
    -- Test each endpoint. For an unbounded side, try a point beyond the proposed bound.
    let below := la.getD 0 - 1
    let above := ha.getD 0 + 1
    have hl := h (lb.getD (min below (hb.getD below)))
    have hh := h (hb.getD (max above (lb.getD above)))
    dsimp [below] at hl
    dsimp [above] at hh
    cases la <;> cases ha <;> cases lb <;> cases hb <;>
      simp [wf, le, optLoLe, optHiLe, mem, leLo, leHi] at hw hl hh ⊢ <;>
      omega

/-- A reversed interval contains no integer but still has a structural value. -/
example :
    let empty : ApproxResult ApproxInt := ⟨none, false⟩
    let invalid := ApproxResult.ok (ApproxInt.mk (some 1) (some 0))
    (∀ z, invalid.inGamma ApproxInt.mem z → empty.inGamma ApproxInt.mem z) ∧
    ¬ ApproxResult.infoLe ApproxInt.le empty invalid := by
  simp [Option.forall, ApproxResult.inGamma, ApproxInt.mem, leLo, leHi, ApproxResult.ok, ApproxResult.infoLe]
  omega

private def addEndpoint : Option Int → Option Int → Option Int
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
  { lo := addEndpoint a.lo b.lo, hi := addEndpoint a.hi b.hi }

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

/-- Pair normal values once. This operation is for strict operators that
    introduce no further errors. Division and branching have different rules. -/
def ApproxResult.pair {α β : Type} (op : α → α → β) : Option α → Option α → Option β
  | some x,some y => some (op x y)
  | _,_ => none

def ApproxResult.combine {α β : Type} (op : α → α → β)
    (x y : ApproxResult α) : ApproxResult β :=
  ⟨pair op x.val y.val, x.canErr || y.canErr⟩

theorem ApproxResult.combine_value {α β : Type} (op : α → α → β)
    {a b : ApproxResult α} {v : β} (h : (combine op a b).val = some v) :
    ∃ x y, a.val = some x ∧ b.val = some y ∧ op x y = v := by
  cases ha : a.val <;> cases hb : b.val <;> simp [combine,pair,ha,hb] at h ⊢
  exact h

theorem ApproxResult.combine_nonEmpty {α β : Type} (op : α → α → β)
    {a b : ApproxResult α} (ha : a.nonEmpty) (hb : b.nonEmpty) : (combine op a b).nonEmpty := by
  cases h : a.val <;> cases g : b.val <;> simp_all [nonEmpty,combine,pair]

theorem ApproxResult.combine_sound {D α : Type} (mem : D → α → Prop)
    (op : α → α → α) (concrete : D → D → D)
    {a b : ApproxResult α} {x y : Option D} (hx : a.inGamma mem x) (hy : b.inGamma mem y)
    (closed : ∀ u v p q, mem u p → mem v q → mem (concrete u v) (op p q)) :
    (combine op a b).inGamma mem (pair concrete x y) := by
  cases x with
  | none => simp [combine,pair,inGamma] at hx ⊢; exact Or.inl hx
  | some u =>
    cases y with
    | none => simp [combine,pair,inGamma] at hy ⊢; exact Or.inr hy
    | some v =>
      rcases hx with ⟨p,hp,m⟩
      rcases hy with ⟨q,hq,n⟩
      exact ⟨op p q, by simp [combine,pair,hp,hq],closed u v p q m n⟩

theorem ApproxResult.combine_infoLe {α : Type} (le : α → α → Prop) (op : α → α → α)
    {a₁ a₂ b₁ b₂ : ApproxResult α} (ha : infoLe le a₁ a₂) (hb : infoLe le b₁ b₂)
    (mono : ∀ x₁ x₂ y₁ y₂, a₂.val = some x₂ → b₂.val = some y₂ →
      le x₁ x₂ → le y₁ y₂ → le (op x₁ y₁) (op x₂ y₂)) :
    infoLe le (combine op a₁ b₁) (combine op a₂ b₂) := by
  constructor
  · simp only [combine, Bool.or_eq_true]
    exact Or.imp ha.1 hb.1
  · intro v hv
    cases hx : a₂.val with
    | none => simp [combine,pair,hx] at hv
    | some x₂ =>
      cases hy : b₂.val with
      | none => simp [combine,pair,hx,hy] at hv
      | some y₂ =>
        obtain ⟨x₁,ex,lx⟩ := ha.2 x₂ hx
        obtain ⟨y₁,ey,ly⟩ := hb.2 y₂ hy
        simp only [combine,pair,hx,hy,Option.some.injEq] at hv
        subst v
        exact ⟨op x₁ y₁, by simp [combine,pair,ex,ey],mono x₁ x₂ y₁ y₂ hx hy lx ly⟩

def aiAdd (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  .combine aiAddInterval a b

def aiSub (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  .combine aiSubInterval a b

def aiMin (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  .combine aiMinInterval a b

def aiMax (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  .combine aiMaxInterval a b

def aiMul (a b : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  .combine aiMulInterval a b

/-- Interval floor division. A zero divisor adds error. For finite inputs, split around
    zero and bound each nonzero part by its corners. Unbounded inputs can return `top`. -/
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

/-- Interval comparison using the extreme endpoints, propagating possible error. -/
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

/-- An unknown test joins branch intervals, filling any gap between them. -/
def aiIf (cond : ApproxResult ApproxBool) (t e : ApproxResult ApproxInt) : ApproxResult ApproxInt :=
  match cond.val with
  | none           => { val := none, canErr := cond.canErr }
  | some .tTrue    => { val := t.val, canErr := cond.canErr || t.canErr }
  | some .tFalse   => { val := e.val, canErr := cond.canErr || e.canErr }
  | some .tUnknown => { val := joinApproxInt t.val e.val, canErr := cond.canErr || t.canErr || e.canErr }

/-- Concrete extended operations on `Option Int` (`none = ⊥_err`). -/
def cIntAdd (x y : Option Int) : Option Int :=
  ApproxResult.pair (· + ·) x y

def cIntSub (x y : Option Int) : Option Int :=
  ApproxResult.pair (· - ·) x y

def cIntMin (x y : Option Int) : Option Int :=
  ApproxResult.pair intMin x y

def cIntMax (x y : Option Int) : Option Int :=
  ApproxResult.pair intMax x y

def cIntMul (x y : Option Int) : Option Int :=
  ApproxResult.pair (· * ·) x y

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
  refine ApproxResult.combine_sound ApproxInt.mem aiAddInterval (· + ·) hx hy ?_
  rintro dx dy va vb ⟨hloA,hhiA⟩ ⟨hloB,hhiB⟩
  constructor
  · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
    cases la <;> cases lb <;> simp_all [aiAddInterval, addEndpoint, leLo] <;> omega
  · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
    cases ha <;> cases hb <;> simp_all [aiAddInterval, addEndpoint, leHi] <;> omega

theorem aiAdd_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2) :
    ApproxResult.infoLe ApproxInt.le (aiAdd a1 b1) (aiAdd a2 b2) := by
  refine ApproxResult.combine_infoLe ApproxInt.le aiAddInterval ha hb ?_
  rintro va1 va2 vb1 vb2 _ _ hleA hleB
  constructor
  · rcases va1 with ⟨la1, ha1⟩; rcases va2 with ⟨la2, ha2⟩
    rcases vb1 with ⟨lb1, hb1⟩; rcases vb2 with ⟨lb2, hb2⟩
    rcases hleA with ⟨hla, _⟩; rcases hleB with ⟨hlb, _⟩
    cases la1 <;> cases la2 <;> cases lb1 <;> cases lb2 <;>
      simp_all [aiAddInterval, addEndpoint, optLoLe] <;> omega
  · rcases va1 with ⟨la1, ha1⟩; rcases va2 with ⟨la2, ha2⟩
    rcases vb1 with ⟨lb1, hb1⟩; rcases vb2 with ⟨lb2, hb2⟩
    rcases hleA with ⟨_, hha⟩; rcases hleB with ⟨_, hhb⟩
    cases ha1 <;> cases ha2 <;> cases hb1 <;> cases hb2 <;>
      simp_all [aiAddInterval, addEndpoint, optHiLe] <;> omega

theorem aiSub_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiSub a b).inGamma ApproxInt.mem (cIntSub x y) := by
  refine ApproxResult.combine_sound ApproxInt.mem aiSubInterval (· - ·) hx hy ?_
  rintro dx dy va vb ⟨hloA,hhiA⟩ ⟨hloB,hhiB⟩
  constructor
  · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
    cases la <;> cases hb <;> simp_all [aiSubInterval, aiAddInterval, aiNegInterval, addEndpoint, optNeg, leLo, leHi] <;> omega
  · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
    cases ha <;> cases lb <;> simp_all [aiSubInterval, aiAddInterval, aiNegInterval, addEndpoint, optNeg, leLo, leHi] <;> omega

theorem aiMin_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiMin a b).inGamma ApproxInt.mem (cIntMin x y) := by
  refine ApproxResult.combine_sound ApproxInt.mem aiMinInterval intMin hx hy ?_
  rintro dx dy va vb ⟨hloA,hhiA⟩ ⟨hloB,hhiB⟩
  constructor
  · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
    cases la <;> cases lb <;> simp_all [aiMinInterval, optMinLo, leLo, intMin] <;>
      first | omega | (split <;> omega) | (split <;> split <;> omega)
  · rcases va with ⟨la, ha⟩; rcases vb with ⟨lb, hb⟩
    cases ha <;> cases hb <;> simp_all [aiMinInterval, optMinHi, leHi, intMin] <;>
      first | omega | (split <;> omega) | (split <;> split <;> omega)

theorem aiMax_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiMax a b).inGamma ApproxInt.mem (cIntMax x y) := by
  refine ApproxResult.combine_sound ApproxInt.mem aiMaxInterval intMax hx hy ?_
  rintro dx dy va vb ⟨hloA,hhiA⟩ ⟨hloB,hhiB⟩
  constructor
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

private theorem int_le_intMin4 {m a b c d : Int}
    (h1 : m ≤ a) (h2 : m ≤ b) (h3 : m ≤ c) (h4 : m ≤ d) : m ≤ intMin4 a b c d := by
  unfold intMin4 intMin; split <;> split <;> split <;> omega

private theorem intMax4_le {m a b c d : Int}
    (h1 : a ≤ m) (h2 : b ≤ m) (h3 : c ≤ m) (h4 : d ≤ m) : intMax4 a b c d ≤ m := by
  unfold intMax4 intMax; split <;> split <;> split <;> omega

private theorem approxInt_top_le (v : ApproxInt) : ApproxInt.le ApproxInt.top v :=
  ⟨trivial, by cases v.hi <;> trivial⟩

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
  refine ApproxResult.combine_sound ApproxInt.mem aiMulInterval (· * ·) hx hy ?_
  rintro dx dy va vb ⟨hloA,hhiA⟩ ⟨hloB,hhiB⟩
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

theorem aiSub_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2) :
    ApproxResult.infoLe ApproxInt.le (aiSub a1 b1) (aiSub a2 b2) := by
  refine ApproxResult.combine_infoLe ApproxInt.le aiSubInterval ha hb ?_
  rintro va1 va2 vb1 vb2 _ _ ⟨hla,hha⟩ ⟨hlb,hhb⟩
  constructor
  · rcases va1 with ⟨la1, _⟩; rcases va2 with ⟨la2, _⟩
    rcases vb1 with ⟨_, hb1⟩; rcases vb2 with ⟨_, hb2⟩
    cases la1 <;> cases la2 <;> cases hb1 <;> cases hb2 <;>
      simp only [aiSubInterval, aiAddInterval, aiNegInterval, addEndpoint, optNeg, optLoLe, optHiLe] at hla hhb ⊢ <;>
      first | trivial | omega | cases hla | cases hhb
  · rcases va1 with ⟨_, ha1⟩; rcases va2 with ⟨_, ha2⟩
    rcases vb1 with ⟨lb1, _⟩; rcases vb2 with ⟨lb2, _⟩
    cases ha1 <;> cases ha2 <;> cases lb1 <;> cases lb2 <;>
      simp only [aiSubInterval, aiAddInterval, aiNegInterval, addEndpoint, optNeg, optLoLe, optHiLe] at hha hlb ⊢ <;>
      first | trivial | omega | cases hha | cases hlb

theorem aiMin_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2) :
    ApproxResult.infoLe ApproxInt.le (aiMin a1 b1) (aiMin a2 b2) := by
  refine ApproxResult.combine_infoLe ApproxInt.le aiMinInterval ha hb ?_
  rintro va1 va2 vb1 vb2 _ _ ⟨hla,hha⟩ ⟨hlb,hhb⟩
  constructor
  · rcases va1 with ⟨la1, _⟩; rcases va2 with ⟨la2, _⟩
    rcases vb1 with ⟨lb1, _⟩; rcases vb2 with ⟨lb2, _⟩
    cases la1 <;> cases la2 <;> cases lb1 <;> cases lb2 <;>
      simp only [aiMinInterval, optMinLo, optLoLe, intMin] at hla hlb ⊢ <;>
      first | trivial | omega | cases hla | cases hlb | (split <;> omega) | (split <;> split <;> omega)
  · rcases va1 with ⟨_, ha1⟩; rcases va2 with ⟨_, ha2⟩
    rcases vb1 with ⟨_, hb1⟩; rcases vb2 with ⟨_, hb2⟩
    cases ha1 <;> cases ha2 <;> cases hb1 <;> cases hb2 <;>
      simp only [aiMinInterval, optMinHi, optHiLe, intMin] at hha hhb ⊢ <;>
      first | trivial | omega | cases hha | cases hhb | (split <;> omega) | (split <;> split <;> omega)

theorem aiMax_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2) :
    ApproxResult.infoLe ApproxInt.le (aiMax a1 b1) (aiMax a2 b2) := by
  refine ApproxResult.combine_infoLe ApproxInt.le aiMaxInterval ha hb ?_
  rintro va1 va2 vb1 vb2 _ _ ⟨hla,hha⟩ ⟨hlb,hhb⟩
  constructor
  · rcases va1 with ⟨la1, _⟩; rcases va2 with ⟨la2, _⟩
    rcases vb1 with ⟨lb1, _⟩; rcases vb2 with ⟨lb2, _⟩
    cases la1 <;> cases la2 <;> cases lb1 <;> cases lb2 <;>
      simp only [aiMaxInterval, optMaxLo, optLoLe, intMax] at hla hlb ⊢ <;>
      first | trivial | omega | cases hla | cases hlb | (split <;> omega) | (split <;> split <;> omega)
  · rcases va1 with ⟨_, ha1⟩; rcases va2 with ⟨_, ha2⟩
    rcases vb1 with ⟨_, hb1⟩; rcases vb2 with ⟨_, hb2⟩
    cases ha1 <;> cases ha2 <;> cases hb1 <;> cases hb2 <;>
      simp only [aiMaxInterval, optMaxHi, optHiLe, intMax] at hha hhb ⊢ <;>
      first | trivial | omega | cases hha | cases hhb | (split <;> omega) | (split <;> split <;> omega)

private theorem exact_zero_refine {v : ApproxInt} (hle : ApproxInt.le (ApproxInt.exact 0) v) (hwf : v.wf) :
    v = ApproxInt.exact 0 := by
  rcases v with ⟨l, h⟩
  rcases hle with ⟨hl, hh⟩
  cases l with
  | none => cases hl
  | some lv =>
    cases h with
    | none => cases hh
    | some hv =>
      dsimp only [ApproxInt.exact, optLoLe, optHiLe, ApproxInt.wf] at hl hh hwf
      have hlv : lv = 0 := by omega
      have hhv : hv = 0 := by omega
      subst hlv; subst hhv; rfl

theorem aiMul_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2)
    (hwa2 : a2.wfInt) (hwb2 : b2.wfInt) :
    ApproxResult.infoLe ApproxInt.le (aiMul a1 b1) (aiMul a2 b2) := by
  refine ApproxResult.combine_infoLe ApproxInt.le aiMulInterval ha hb ?_
  rintro va1 va2 vb1 vb2 hA2 hB2 ⟨hla,hha⟩ ⟨hlb,hhb⟩
  unfold aiMulInterval
  by_cases hZ1 : (va1 == ApproxInt.exact 0 || vb1 == ApproxInt.exact 0) = true
  · rw [if_pos hZ1]
    simp only [Bool.or_eq_true, beq_iff_eq] at hZ1
    have hZ2 : (va2 == ApproxInt.exact 0 || vb2 == ApproxInt.exact 0) = true := by
      cases hZ1 with
      | inl h1 =>
        subst h1
        have := exact_zero_refine ⟨hla, hha⟩ (hwa2 va2 hA2)
        subst this; simp
      | inr h1 =>
        subst h1
        have := exact_zero_refine ⟨hlb, hhb⟩ (hwb2 vb2 hB2)
        subst this; simp
    rw [if_pos hZ2]
    exact ⟨by simp [ApproxInt.exact, optLoLe], by simp [ApproxInt.exact, optHiLe]⟩
  · rw [if_neg hZ1]
    by_cases hZ2 : (va2 == ApproxInt.exact 0 || vb2 == ApproxInt.exact 0) = true
    · rw [if_pos hZ2]
      rcases va1 with ⟨la1, ha1⟩; rcases vb1 with ⟨lb1, hb1⟩
      cases la1 <;> cases ha1 <;> cases lb1 <;> cases hb1
      all_goals try exact ⟨trivial, trivial⟩
      -- Both bounded: `0 ∈ γ(va1) * γ(vb1)` because `va2 = [0,0]` or `vb2 = [0,0]`!
      rename_i xl1 xh1 yl1 yh1
      simp only [Bool.or_eq_true, beq_iff_eq] at hZ2
      cases hZ2 with
      | inl hA20 =>
        subst hA20
        dsimp only [ApproxInt.exact, optLoLe, optHiLe] at hla hha
        have hwfB := hwb2 vb2 hB2
        rcases vb2 with ⟨lb2, hb2⟩
        cases lb2 with
        | none => cases hlb
        | some y2l =>
          cases hb2 with
          | none => cases hhb
          | some y2h =>
            dsimp only [optLoLe, optHiLe, ApproxInt.wf] at hlb hhb hwfB
            have ⟨hL, hH⟩ := int_mul_bounds hla hha hlb (Int.le_trans hwfB hhb)
            simpa [Int.zero_mul, ApproxInt.exact, optLoLe, optHiLe] using And.intro hL hH
      | inr hB20 =>
        subst hB20
        dsimp only [ApproxInt.exact, optLoLe, optHiLe] at hlb hhb
        have hwfA := hwa2 va2 hA2
        rcases va2 with ⟨la2, ha2⟩
        cases la2 with
        | none => cases hla
        | some x2l =>
          cases ha2 with
          | none => cases hha
          | some x2h =>
            dsimp only [optLoLe, optHiLe, ApproxInt.wf] at hla hha hwfA
            have ⟨hL, hH⟩ := int_mul_bounds hla (Int.le_trans hwfA hha) hlb hhb
            simpa [Int.mul_zero, ApproxInt.exact, optLoLe, optHiLe] using And.intro hL hH
    · rw [if_neg hZ2]
      rcases va1 with ⟨la1, ha1⟩; rcases va2 with ⟨la2, ha2⟩
      rcases vb1 with ⟨lb1, hb1⟩; rcases vb2 with ⟨lb2, hb2⟩
      cases la1 <;> cases ha1 <;> cases lb1 <;> cases hb1
      all_goals try exact approxInt_top_le _
      cases la2 with
      | none => cases hla
      | some x2l =>
        cases ha2 with
        | none => cases hha
        | some x2h =>
          cases lb2 with
          | none => cases hlb
          | some y2l =>
            cases hb2 with
            | none => cases hhb
            | some y2h =>
              have hwfA := hwa2 _ hA2
              have hwfB := hwb2 _ hB2
              dsimp only [optLoLe, optHiLe, ApproxInt.wf] at hla hha hlb hhb hwfA hwfB ⊢
              have ⟨h1L, h1H⟩ := int_mul_bounds hla (Int.le_trans hwfA hha) hlb (Int.le_trans hwfB hhb)
              have ⟨h2L, h2H⟩ := int_mul_bounds hla (Int.le_trans hwfA hha) (Int.le_trans hlb hwfB) hhb
              have ⟨h3L, h3H⟩ := int_mul_bounds (Int.le_trans hla hwfA) hha hlb (Int.le_trans hwfB hhb)
              have ⟨h4L, h4H⟩ := int_mul_bounds (Int.le_trans hla hwfA) hha (Int.le_trans hlb hwfB) hhb
              exact ⟨int_le_intMin4 h1L h2L h3L h4L, intMax4_le h1H h2H h3H h4H⟩

/-! ### Exact `Int.fdiv` Characterization & `aiFdiv` Soundness / Monotonicity -/

private theorem fdiv_spec_pos {a b : Int} (hb : 0 < b) :
    b * Int.fdiv a b ≤ a ∧ a < b * (Int.fdiv a b + 1) := by
  cases b with
  | negSucc n =>
    have : Int.negSucc n < 0 := Int.negSucc_lt_zero n
    omega
  | ofNat n =>
    cases n with
    | zero =>
      have : Int.ofNat 0 = 0 := rfl
      omega
    | succ k =>
      cases a with
      | ofNat m =>
        cases m with
        | zero =>
          have hf : Int.fdiv (Int.ofNat 0) (Int.ofNat (k + 1)) = 0 := rfl
          rw [hf, Int.mul_zero, Int.zero_add, Int.mul_one]
          have h0 : Int.ofNat 0 = 0 := rfl
          omega
        | succ m' =>
          have hf : Int.fdiv (Int.ofNat (m' + 1)) (Int.ofNat (k + 1)) = Int.ofNat ((m' + 1) / (k + 1)) := rfl
          rw [hf]
          let q := (m' + 1) / (k + 1)
          have hdm : (k + 1) * q + (m' + 1) % (k + 1) = m' + 1 := Nat.div_add_mod (m' + 1) (k + 1)
          have hlt : (m' + 1) % (k + 1) < k + 1 := Nat.mod_lt (m' + 1) (Nat.succ_pos k)
          have hsucc : (k + 1) * (q + 1) = (k + 1) * q + (k + 1) := Nat.mul_succ (k + 1) q
          have hL : Int.ofNat (k + 1) * Int.ofNat q = Int.ofNat ((k + 1) * q) := rfl
          have hQ1 : Int.ofNat q + 1 = Int.ofNat (q + 1) := rfl
          have hR : Int.ofNat (k + 1) * (Int.ofNat q + 1) = Int.ofNat ((k + 1) * (q + 1)) := by
            rw [hQ1]; rfl
          rw [hL, hR]
          exact ⟨Int.ofNat_le.mpr (by omega), Int.ofNat_lt.mpr (by omega)⟩
      | negSucc m =>
        have hf : Int.fdiv (Int.negSucc m) (Int.ofNat (k + 1)) = Int.negSucc (m / (k + 1)) := rfl
        rw [hf]
        let q := m / (k + 1)
        have hdm : (k + 1) * q + m % (k + 1) = m := Nat.div_add_mod m (k + 1)
        have hlt : m % (k + 1) < k + 1 := Nat.mod_lt m (Nat.succ_pos k)
        have hsucc : (k + 1) * (q + 1) = (k + 1) * q + (k + 1) := Nat.mul_succ (k + 1) q
        have hNegQ : Int.negSucc q = -Int.ofNat (q + 1) := rfl
        have hNegM : Int.negSucc m = -Int.ofNat (m + 1) := rfl
        have hNegQ1 : Int.negSucc q + 1 = -Int.ofNat q := by
          have hQ1 : Int.ofNat (q + 1) = Int.ofNat q + 1 := rfl
          rw [hNegQ, hQ1]; omega
        have hL : Int.ofNat (k + 1) * Int.negSucc q = -Int.ofNat ((k + 1) * (q + 1)) := by
          rw [hNegQ, Int.mul_neg]; rfl
        have hR : Int.ofNat (k + 1) * (Int.negSucc q + 1) = -Int.ofNat ((k + 1) * q) := by
          rw [hNegQ1, Int.mul_neg]; rfl
        rw [hL, hR, hNegM]
        have h1 : Int.ofNat (m + 1) ≤ Int.ofNat ((k + 1) * (q + 1)) := Int.ofNat_le.mpr (by omega)
        have h2 : Int.ofNat ((k + 1) * q) < Int.ofNat (m + 1) := Int.ofNat_lt.mpr (by omega)
        omega

private theorem fdiv_spec_neg {a b : Int} (hb : b < 0) :
    a ≤ b * Int.fdiv a b ∧ b * (Int.fdiv a b + 1) < a := by
  cases b with
  | ofNat n =>
    have : (0 : Int) ≤ Int.ofNat n := Int.ofNat_zero_le n
    omega
  | negSucc k =>
    have hNegK : Int.negSucc k = -Int.ofNat (k + 1) := rfl
    cases a with
    | ofNat m =>
      cases m with
      | zero =>
        have hf : Int.fdiv (Int.ofNat 0) (Int.negSucc k) = 0 := rfl
        rw [hf, Int.mul_zero, Int.zero_add, Int.mul_one]
        have : Int.negSucc k < 0 := Int.negSucc_lt_zero k
        have h0 : Int.ofNat 0 = 0 := rfl
        omega
      | succ m' =>
        have hf : Int.fdiv (Int.ofNat (m' + 1)) (Int.negSucc k) = Int.negSucc (m' / (k + 1)) := rfl
        rw [hf]
        let q := m' / (k + 1)
        have hdm : (k + 1) * q + m' % (k + 1) = m' := Nat.div_add_mod m' (k + 1)
        have hlt : m' % (k + 1) < k + 1 := Nat.mod_lt m' (Nat.succ_pos k)
        have hsucc : (k + 1) * (q + 1) = (k + 1) * q + (k + 1) := Nat.mul_succ (k + 1) q
        have hNegQ : Int.negSucc q = -Int.ofNat (q + 1) := rfl
        have hNegQ1 : Int.negSucc q + 1 = -Int.ofNat q := by
          have hQ1 : Int.ofNat (q + 1) = Int.ofNat q + 1 := rfl
          rw [hNegQ, hQ1]; omega
        have hL : Int.negSucc k * Int.negSucc q = Int.ofNat ((k + 1) * (q + 1)) := by
          rw [hNegK, hNegQ, Int.neg_mul_neg]; rfl
        have hR : Int.negSucc k * (Int.negSucc q + 1) = Int.ofNat ((k + 1) * q) := by
          rw [hNegK, hNegQ1, Int.neg_mul_neg]; rfl
        rw [hL, hR]
        exact ⟨Int.ofNat_le.mpr (by omega), Int.ofNat_lt.mpr (by omega)⟩
    | negSucc m =>
      have hf : Int.fdiv (Int.negSucc m) (Int.negSucc k) = Int.ofNat ((m + 1) / (k + 1)) := rfl
      rw [hf]
      let q := (m + 1) / (k + 1)
      have hdm : (k + 1) * q + (m + 1) % (k + 1) = m + 1 := Nat.div_add_mod (m + 1) (k + 1)
      have hlt : (m + 1) % (k + 1) < k + 1 := Nat.mod_lt (m + 1) (Nat.succ_pos k)
      have hsucc : (k + 1) * (q + 1) = (k + 1) * q + (k + 1) := Nat.mul_succ (k + 1) q
      have hNegM : Int.negSucc m = -Int.ofNat (m + 1) := rfl
      have hQ1 : Int.ofNat q + 1 = Int.ofNat (q + 1) := rfl
      have hL : Int.negSucc k * Int.ofNat q = -Int.ofNat ((k + 1) * q) := by
        rw [hNegK, Int.neg_mul]; rfl
      have hR : Int.negSucc k * (Int.ofNat q + 1) = -Int.ofNat ((k + 1) * (q + 1)) := by
        rw [hNegK, hQ1, Int.neg_mul]; rfl
      rw [hL, hR, hNegM]
      have h1 : Int.ofNat ((k + 1) * q) ≤ Int.ofNat (m + 1) := Int.ofNat_le.mpr (by omega)
      have h2 : Int.ofNat (m + 1) < Int.ofNat ((k + 1) * (q + 1)) := Int.ofNat_lt.mpr (by omega)
      omega

private theorem fdiv_le_of_mul_pos {a b k : Int} (hb : 0 < b) (h : a < b * (k + 1)) :
    Int.fdiv a b ≤ k := by
  have ⟨h1, _⟩ := fdiv_spec_pos (a := a) hb
  by_cases hle : Int.fdiv a b ≤ k
  · exact hle
  · have hge : k + 1 ≤ Int.fdiv a b := by omega
    have hm := Int.mul_le_mul_of_nonneg_left hge (by omega : 0 ≤ b)
    omega

private theorem le_fdiv_of_mul_pos {a b k : Int} (hb : 0 < b) (h : b * k ≤ a) :
    k ≤ Int.fdiv a b := by
  have ⟨_, h2⟩ := fdiv_spec_pos (a := a) hb
  by_cases hle : k ≤ Int.fdiv a b
  · exact hle
  · have hge : Int.fdiv a b + 1 ≤ k := by omega
    have hm := Int.mul_le_mul_of_nonneg_left hge (by omega : 0 ≤ b)
    omega

private theorem fdiv_le_of_mul_neg {a b k : Int} (hb : b < 0) (h : b * (k + 1) < a) :
    Int.fdiv a b ≤ k := by
  have ⟨h1, _⟩ := fdiv_spec_neg (a := a) hb
  by_cases hle : Int.fdiv a b ≤ k
  · exact hle
  · have hge : k + 1 ≤ Int.fdiv a b := by omega
    have hm := int_mul_le_of_nonpos_left hge (by omega : b ≤ 0)
    omega

private theorem le_fdiv_of_mul_neg {a b k : Int} (hb : b < 0) (h : a ≤ b * k) :
    k ≤ Int.fdiv a b := by
  have ⟨_, h2⟩ := fdiv_spec_neg (a := a) hb
  by_cases hle : k ≤ Int.fdiv a b
  · exact hle
  · have hge : Int.fdiv a b + 1 ≤ k := by omega
    have hm := int_mul_le_of_nonpos_left hge (by omega : b ≤ 0)
    omega

private theorem fdiv_mono_num_pos {a1 a2 b : Int} (ha : a1 ≤ a2) (hb : 0 < b) :
    Int.fdiv a1 b ≤ Int.fdiv a2 b :=
  le_fdiv_of_mul_pos hb (Int.le_trans (fdiv_spec_pos hb).1 ha)

private theorem fdiv_anti_num_neg {a1 a2 b : Int} (ha : a1 ≤ a2) (hb : b < 0) :
    Int.fdiv a2 b ≤ Int.fdiv a1 b :=
  le_fdiv_of_mul_neg hb (Int.le_trans ha (fdiv_spec_neg hb).1)

private theorem fdiv_bounds_pos {al ah bl bh x y : Int}
    (hxL : al ≤ x) (hxH : x ≤ ah) (hyL : bl ≤ y) (hyH : y ≤ bh) (hbl : 0 < bl) :
    intMin4 (Int.fdiv al bl) (Int.fdiv al bh) (Int.fdiv ah bl) (Int.fdiv ah bh) ≤ Int.fdiv x y ∧
    Int.fdiv x y ≤ intMax4 (Int.fdiv al bl) (Int.fdiv al bh) (Int.fdiv ah bl) (Int.fdiv ah bh) := by
  have hyPos : 0 < y := by omega
  have hbhPos : 0 < bh := by omega
  have hL1 : Int.fdiv al y ≤ Int.fdiv x y := fdiv_mono_num_pos hxL hyPos
  have hH1 : Int.fdiv x y ≤ Int.fdiv ah y := fdiv_mono_num_pos hxH hyPos
  have hDen : ∀ (a : Int), intMin (Int.fdiv a bl) (Int.fdiv a bh) ≤ Int.fdiv a y ∧
                           Int.fdiv a y ≤ intMax (Int.fdiv a bl) (Int.fdiv a bh) := by
    intro a
    by_cases ha : 0 ≤ a
    · -- `a ≥ 0`: `fdiv a d` is decreasing in `d > 0`
      have hLow : Int.fdiv a bh ≤ Int.fdiv a y := by
        have hq0 : 0 ≤ Int.fdiv a bh := le_fdiv_of_mul_pos hbhPos (by omega)
        have h1 : y * Int.fdiv a bh ≤ bh * Int.fdiv a bh := Int.mul_le_mul_of_nonneg_right hyH hq0
        exact le_fdiv_of_mul_pos hyPos (Int.le_trans h1 (fdiv_spec_pos hbhPos).1)
      have hHigh : Int.fdiv a y ≤ Int.fdiv a bl := by
        have hq0 : 0 ≤ Int.fdiv a y := le_fdiv_of_mul_pos hyPos (by omega)
        have h1 : bl * Int.fdiv a y ≤ y * Int.fdiv a y := Int.mul_le_mul_of_nonneg_right hyL hq0
        exact le_fdiv_of_mul_pos hbl (Int.le_trans h1 (fdiv_spec_pos hyPos).1)
      exact ⟨Int.le_trans (intMin_le_right _ _) hLow, Int.le_trans hHigh (intMax_le_left _ _)⟩
    · -- `a < 0`: `fdiv a d` is increasing in `d > 0`
      have hLow : Int.fdiv a bl ≤ Int.fdiv a y := by
        have hqNeg : Int.fdiv a bl ≤ -1 := fdiv_le_of_mul_pos hbl (by omega)
        have h1 : y * Int.fdiv a bl ≤ bl * Int.fdiv a bl := int_mul_le_of_nonpos_right hyL (by omega)
        exact le_fdiv_of_mul_pos hyPos (Int.le_trans h1 (fdiv_spec_pos hbl).1)
      have hHigh : Int.fdiv a y ≤ Int.fdiv a bh := by
        have hqNeg : Int.fdiv a y ≤ -1 := fdiv_le_of_mul_pos hyPos (by omega)
        have h1 : bh * Int.fdiv a y ≤ y * Int.fdiv a y := int_mul_le_of_nonpos_right hyH (by omega)
        exact le_fdiv_of_mul_pos hbhPos (Int.le_trans h1 (fdiv_spec_pos hyPos).1)
      exact ⟨Int.le_trans (intMin_le_left _ _) hLow, Int.le_trans hHigh (intMax_le_right _ _)⟩
  exact ⟨Int.le_trans (intMin_le_left _ _) (Int.le_trans (hDen al).1 hL1),
         Int.le_trans hH1 (Int.le_trans (hDen ah).2 (intMax_le_right _ _))⟩

private theorem fdiv_bounds_neg {al ah bl bh x y : Int}
    (hxL : al ≤ x) (hxH : x ≤ ah) (hyL : bl ≤ y) (hyH : y ≤ bh) (hbh : bh < 0) :
    intMin4 (Int.fdiv al bl) (Int.fdiv al bh) (Int.fdiv ah bl) (Int.fdiv ah bh) ≤ Int.fdiv x y ∧
    Int.fdiv x y ≤ intMax4 (Int.fdiv al bl) (Int.fdiv al bh) (Int.fdiv ah bl) (Int.fdiv ah bh) := by
  have hyNeg : y < 0 := by omega
  have hblNeg : bl < 0 := by omega
  have hL1 : Int.fdiv ah y ≤ Int.fdiv x y := fdiv_anti_num_neg hxH hyNeg
  have hH1 : Int.fdiv x y ≤ Int.fdiv al y := fdiv_anti_num_neg hxL hyNeg
  have hDen : ∀ (a : Int), intMin (Int.fdiv a bl) (Int.fdiv a bh) ≤ Int.fdiv a y ∧
                           Int.fdiv a y ≤ intMax (Int.fdiv a bl) (Int.fdiv a bh) := by
    intro a
    by_cases ha : a ≤ 0
    · -- `a ≤ 0, d < 0`: `fdiv a d ≥ 0`, increasing in `d` (smaller |d| gives larger quotient)
      have hLow : Int.fdiv a bl ≤ Int.fdiv a y := by
        have hq0 : 0 ≤ Int.fdiv a bl := le_fdiv_of_mul_neg hblNeg (by omega)
        have h1 : bl * Int.fdiv a bl ≤ y * Int.fdiv a bl := Int.mul_le_mul_of_nonneg_right hyL hq0
        exact le_fdiv_of_mul_neg hyNeg (Int.le_trans (fdiv_spec_neg hblNeg).1 h1)
      have hHigh : Int.fdiv a y ≤ Int.fdiv a bh := by
        have hq0 : 0 ≤ Int.fdiv a y := le_fdiv_of_mul_neg hyNeg (by omega)
        have h1 : y * Int.fdiv a y ≤ bh * Int.fdiv a y := Int.mul_le_mul_of_nonneg_right hyH hq0
        exact le_fdiv_of_mul_neg hbh (Int.le_trans (fdiv_spec_neg hyNeg).1 h1)
      exact ⟨Int.le_trans (intMin_le_left _ _) hLow, Int.le_trans hHigh (intMax_le_right _ _)⟩
    · -- `a > 0, d < 0`: `fdiv a d ≤ -1`, decreasing in `d`
      have hLow : Int.fdiv a bh ≤ Int.fdiv a y := by
        have hqNeg : Int.fdiv a bh ≤ -1 := fdiv_le_of_mul_neg hbh (by omega)
        have h1 : bh * Int.fdiv a bh ≤ y * Int.fdiv a bh := int_mul_le_of_nonpos_right hyH (by omega)
        exact le_fdiv_of_mul_neg hyNeg (Int.le_trans (fdiv_spec_neg hbh).1 h1)
      have hHigh : Int.fdiv a y ≤ Int.fdiv a bl := by
        have hqNeg : Int.fdiv a y ≤ -1 := fdiv_le_of_mul_neg hyNeg (by omega)
        have h1 : y * Int.fdiv a y ≤ bl * Int.fdiv a y := int_mul_le_of_nonpos_right hyL (by omega)
        exact le_fdiv_of_mul_neg hblNeg (Int.le_trans (fdiv_spec_neg hyNeg).1 h1)
      exact ⟨Int.le_trans (intMin_le_right _ _) hLow, Int.le_trans hHigh (intMax_le_left _ _)⟩
  exact ⟨Int.le_trans (intMin_le_right _ _) (Int.le_trans (hDen ah).1 hL1),
         Int.le_trans hH1 (Int.le_trans (hDen al).2 (intMax_le_left _ _))⟩

private theorem aiFdiv_canErr (a b : ApproxResult ApproxInt) (h : a.canErr = true ∨ b.canErr = true) :
    (aiFdiv a b).canErr = true := by
  have hErr := Bool.or_eq_true _ _ |>.mpr h
  unfold aiFdiv
  cases a.val with
  | none => simp only [hErr]
  | some x =>
    cases b.val with
    | none => simp only [hErr]
    | some y =>
      dsimp only
      by_cases hZ : (y == ApproxInt.exact 0) = true
      · simp [hZ]
      · simp only [if_neg hZ]
        cases y.lo with
        | none =>
          cases y.hi with
          | none => rfl
          | some _ => dsimp only; split <;> simp only [hErr]
        | some _ =>
          cases y.hi with
          | none => dsimp only; split <;> simp only [hErr]
          | some _ =>
            dsimp only
            split <;> (rcases x with ⟨xl, xh⟩; cases xl <;> cases xh <;> simp only [hErr])

theorem aiFdiv_gamma_sound (a b : ApproxResult ApproxInt) (x y : Option Int)
    (hx : a.inGamma ApproxInt.mem x) (hy : b.inGamma ApproxInt.mem y) :
    (aiFdiv a b).inGamma ApproxInt.mem (cIntFdiv x y) := by
  cases x with
  | none => exact aiFdiv_canErr a b (.inl hx)
  | some dx =>
    cases y with
    | none => exact aiFdiv_canErr a b (.inr hy)
    | some dy =>
      rcases hx with ⟨va, hva, hloA, hhiA⟩
      rcases hy with ⟨vb, hvb, hloB, hhiB⟩
      by_cases hdy0 : dy = 0
      · subst hdy0
        dsimp only [cIntFdiv, beq_self_eq_true, ite_true, ApproxResult.inGamma]
        unfold aiFdiv
        rw [hva, hvb]
        dsimp only
        by_cases hZ : (vb == ApproxInt.exact 0) = true
        · simp [hZ]
        · simp only [if_neg hZ]
          cases hBL : vb.lo with
          | none =>
            cases hBH : vb.hi with
            | none => rfl
            | some yh =>
              rw [hBH] at hhiB; dsimp only [leHi] at hhiB
              have hN : ¬ (yh < 0) := by omega
              simp [hN]
          | some yl =>
            cases hBH : vb.hi with
            | none =>
              rw [hBL] at hloB; dsimp only [leLo] at hloB
              have hN : ¬ (yl > 0) := by omega
              simp [hN]
            | some yh =>
              rw [hBL] at hloB; rw [hBH] at hhiB; dsimp only [leLo, leHi] at hloB hhiB
              have hN : ¬ (yh < 0 || yl > 0) = true := by simp; omega
              dsimp only
              rw [if_neg hN]
              cases va.lo <;> cases va.hi <;> rfl
      · have hNe : (dy == 0) = false := beq_false_of_ne hdy0
        dsimp only [cIntFdiv]
        rw [hNe]
        dsimp only [ApproxResult.inGamma]
        unfold aiFdiv
        rw [hva, hvb]
        dsimp only
        by_cases hZ : (vb == ApproxInt.exact 0) = true
        · simp only [beq_iff_eq] at hZ
          subst hZ
          dsimp only [ApproxInt.exact, leLo, leHi] at hloB hhiB
          omega
        · rw [if_neg hZ]
          cases hBL : vb.lo with
          | none =>
            cases hBH : vb.hi with
            | none => exact ⟨ApproxInt.top, rfl, trivial, trivial⟩
            | some yh => exact ⟨ApproxInt.top, by dsimp only; split <;> rfl, trivial, trivial⟩
          | some yl =>
            cases hBH : vb.hi with
            | none => exact ⟨ApproxInt.top, by dsimp only; split <;> rfl, trivial, trivial⟩
            | some yh =>
              rw [hBL] at hloB; rw [hBH] at hhiB; dsimp only [leLo, leHi] at hloB hhiB
              dsimp only
              by_cases hNoZero : (yh < 0 || yl > 0) = true
              · rw [if_pos hNoZero]
                cases hAL : va.lo with
                | none => exact ⟨ApproxInt.top, rfl, trivial, trivial⟩
                | some xl =>
                  cases hAH : va.hi with
                  | none => exact ⟨ApproxInt.top, rfl, trivial, trivial⟩
                  | some xh =>
                    rw [hAL] at hloA; rw [hAH] at hhiA; dsimp only [leLo, leHi] at hloA hhiA
                    refine ⟨fdivRangeNoZero xl xh yl yh, rfl, ?_⟩
                    simp only [Bool.or_eq_true, decide_eq_true_eq] at hNoZero
                    cases hNoZero with
                    | inl hNeg => exact fdiv_bounds_neg hloA hhiA hloB hhiB hNeg
                    | inr hPos => exact fdiv_bounds_pos hloA hhiA hloB hhiB hPos
              · rw [if_neg hNoZero]
                cases hAL : va.lo with
                | none => exact ⟨ApproxInt.top, rfl, trivial, trivial⟩
                | some xl =>
                  cases hAH : va.hi with
                  | none => exact ⟨ApproxInt.top, rfl, trivial, trivial⟩
                  | some xh =>
                    rw [hAL] at hloA; rw [hAH] at hhiA; dsimp only [leLo, leHi] at hloA hhiA
                    by_cases hdyNeg : dy < 0
                    · have hylNeg : yl < 0 := by omega
                      have ⟨hBndL, hBndH⟩ := fdiv_bounds_neg hloA hhiA hloB (by omega : dy ≤ -1) (by omega)
                      dsimp only
                      simp only [if_pos hylNeg]
                      by_cases hyhPos : yh > 0
                      · simp only [if_pos hyhPos, joinApproxInt]
                        refine ⟨{ lo := optMinLo (fdivRangeNoZero xl xh yl (-1)).lo (fdivRangeNoZero xl xh 1 yh).lo
                                , hi := optMaxHi (fdivRangeNoZero xl xh yl (-1)).hi (fdivRangeNoZero xl xh 1 yh).hi },
                                rfl, ?_, ?_⟩
                        · dsimp only [fdivRangeNoZero, optMinLo, leLo, intMin]
                          split <;> omega
                        · dsimp only [fdivRangeNoZero, optMaxHi, leHi, intMax]
                          split <;> omega
                      · simp only [if_neg hyhPos, joinApproxInt]
                        exact ⟨fdivRangeNoZero xl xh yl (-1), rfl, hBndL, hBndH⟩
                    · have hdyPos : 0 < dy := by omega
                      have hyhPos : yh > 0 := by omega
                      have ⟨hBndL, hBndH⟩ := fdiv_bounds_pos hloA hhiA (by omega : 1 ≤ dy) hhiB (by omega)
                      dsimp only
                      simp only [if_pos hyhPos]
                      by_cases hylNeg : yl < 0
                      · simp only [if_pos hylNeg, joinApproxInt]
                        refine ⟨{ lo := optMinLo (fdivRangeNoZero xl xh yl (-1)).lo (fdivRangeNoZero xl xh 1 yh).lo
                                , hi := optMaxHi (fdivRangeNoZero xl xh yl (-1)).hi (fdivRangeNoZero xl xh 1 yh).hi },
                                rfl, ?_, ?_⟩
                        · dsimp only [fdivRangeNoZero, optMinLo, leLo, intMin]
                          split <;> omega
                        · dsimp only [fdivRangeNoZero, optMaxHi, leHi, intMax]
                          split <;> omega
                      · simp only [if_neg hylNeg, joinApproxInt]
                        exact ⟨fdivRangeNoZero xl xh 1 yh, rfl, hBndL, hBndH⟩

private theorem fdivRangeNoZero_mono_pos {al1 ah1 bl1 bh1 al2 ah2 bl2 bh2 : Int}
    (hal : al1 ≤ al2) (hah : ah2 ≤ ah1) (hbl : bl1 ≤ bl2) (hbh : bh2 ≤ bh1)
    (hwA2 : al2 ≤ ah2) (hwB2 : bl2 ≤ bh2) (hPos1 : 0 < bl1) :
    ApproxInt.le (fdivRangeNoZero al1 ah1 bl1 bh1) (fdivRangeNoZero al2 ah2 bl2 bh2) := by
  have ⟨h1L, h1H⟩ := fdiv_bounds_pos hal (Int.le_trans hwA2 hah) hbl (Int.le_trans hwB2 hbh) hPos1
  have ⟨h2L, h2H⟩ := fdiv_bounds_pos hal (Int.le_trans hwA2 hah) (Int.le_trans hbl hwB2) hbh hPos1
  have ⟨h3L, h3H⟩ := fdiv_bounds_pos (Int.le_trans hal hwA2) hah hbl (Int.le_trans hwB2 hbh) hPos1
  have ⟨h4L, h4H⟩ := fdiv_bounds_pos (Int.le_trans hal hwA2) hah (Int.le_trans hbl hwB2) hbh hPos1
  exact ⟨int_le_intMin4 h1L h2L h3L h4L, intMax4_le h1H h2H h3H h4H⟩

private theorem fdivRangeNoZero_mono_neg {al1 ah1 bl1 bh1 al2 ah2 bl2 bh2 : Int}
    (hal : al1 ≤ al2) (hah : ah2 ≤ ah1) (hbl : bl1 ≤ bl2) (hbh : bh2 ≤ bh1)
    (hwA2 : al2 ≤ ah2) (hwB2 : bl2 ≤ bh2) (hNeg1 : bh1 < 0) :
    ApproxInt.le (fdivRangeNoZero al1 ah1 bl1 bh1) (fdivRangeNoZero al2 ah2 bl2 bh2) := by
  have ⟨h1L, h1H⟩ := fdiv_bounds_neg hal (Int.le_trans hwA2 hah) hbl (Int.le_trans hwB2 hbh) hNeg1
  have ⟨h2L, h2H⟩ := fdiv_bounds_neg hal (Int.le_trans hwA2 hah) (Int.le_trans hbl hwB2) hbh hNeg1
  have ⟨h3L, h3H⟩ := fdiv_bounds_neg (Int.le_trans hal hwA2) hah hbl (Int.le_trans hwB2 hbh) hNeg1
  have ⟨h4L, h4H⟩ := fdiv_bounds_neg (Int.le_trans hal hwA2) hah (Int.le_trans hbl hwB2) hbh hNeg1
  exact ⟨int_le_intMin4 h1L h2L h3L h4L, intMax4_le h1H h2H h3H h4H⟩

private theorem joinApproxInt_le_left (x : ApproxInt) (y : Option ApproxInt) :
    ∃ vj, joinApproxInt (some x) y = some vj ∧ ApproxInt.le vj x := by
  cases y with
  | none => exact ⟨x, rfl, by rcases x with ⟨l, h⟩; cases l <;> cases h <;> simp [ApproxInt.le, optLoLe, optHiLe]⟩
  | some vy =>
    refine ⟨{ lo := optMinLo x.lo vy.lo, hi := optMaxHi x.hi vy.hi }, rfl, ?_, ?_⟩
    · rcases x with ⟨lx, _⟩; rcases vy with ⟨ly, _⟩
      cases lx <;> cases ly <;> simp only [optMinLo, optLoLe, intMin] <;> first | trivial | omega | (split <;> omega)
    · rcases x with ⟨_, hx⟩; rcases vy with ⟨_, hy⟩
      cases hx <;> cases hy <;> simp only [optMaxHi, optHiLe, intMax] <;> first | trivial | omega | (split <;> omega)

private theorem joinApproxInt_le_right (x : Option ApproxInt) (y : ApproxInt) :
    ∃ vj, joinApproxInt x (some y) = some vj ∧ ApproxInt.le vj y := by
  cases x with
  | none => exact ⟨y, rfl, by rcases y with ⟨l, h⟩; cases l <;> cases h <;> simp [ApproxInt.le, optLoLe, optHiLe]⟩
  | some vx =>
    refine ⟨{ lo := optMinLo vx.lo y.lo, hi := optMaxHi vx.hi y.hi }, rfl, ?_, ?_⟩
    · rcases vx with ⟨lx, _⟩; rcases y with ⟨ly, _⟩
      cases lx <;> cases ly <;> simp only [optMinLo, optLoLe, intMin] <;> first | trivial | omega | (split <;> omega)
    · rcases vx with ⟨_, hx⟩; rcases y with ⟨_, hy⟩
      cases hx <;> cases hy <;> simp only [optMaxHi, optHiLe, intMax] <;> first | trivial | omega | (split <;> omega)

private theorem approxInt_le_trans {a b c : ApproxInt} (h1 : ApproxInt.le a b) (h2 : ApproxInt.le b c) :
    ApproxInt.le a c := by
  rcases a with ⟨la, ha⟩; rcases b with ⟨lb, hb⟩; rcases c with ⟨lc, hc⟩
  rcases h1 with ⟨hl1, hh1⟩; rcases h2 with ⟨hl2, hh2⟩
  constructor
  · cases la <;> cases lb <;> cases lc <;> simp only [optLoLe] at hl1 hl2 ⊢ <;> first | trivial | omega | cases hl1 | cases hl2
  · cases ha <;> cases hb <;> cases hc <;> simp only [optHiLe] at hh1 hh2 ⊢ <;> first | trivial | omega | cases hh1 | cases hh2

private theorem joinApproxInt_mono_both {a1 b1 a2 b2 : Option ApproxInt}
    (ha : ∀ v2, a2 = some v2 → ∃ v1, a1 = some v1 ∧ ApproxInt.le v1 v2)
    (hb : ∀ v2, b2 = some v2 → ∃ v1, b1 = some v1 ∧ ApproxInt.le v1 v2) :
    ∀ vj2, joinApproxInt a2 b2 = some vj2 → ∃ vj1, joinApproxInt a1 b1 = some vj1 ∧ ApproxInt.le vj1 vj2 := by
  intro vj2 hvj2
  cases hA2 : a2 with
  | none =>
    cases hB2 : b2 with
    | none => simp [joinApproxInt, hA2, hB2] at hvj2
    | some vb2 =>
      simp only [joinApproxInt, hA2, hB2, Option.some.injEq] at hvj2; subst hvj2
      rcases hb vb2 hB2 with ⟨vb1, hB1, hleB⟩
      rcases joinApproxInt_le_right a1 vb1 with ⟨vj1, hJ1, hleJ⟩
      exact ⟨vj1, by rw [hB1]; exact hJ1, approxInt_le_trans hleJ hleB⟩
  | some va2 =>
    cases hB2 : b2 with
    | none =>
      simp only [joinApproxInt, hA2, hB2, Option.some.injEq] at hvj2; subst hvj2
      rcases ha va2 hA2 with ⟨va1, hA1, hleA⟩
      rcases joinApproxInt_le_left va1 b1 with ⟨vj1, hJ1, hleJ⟩
      exact ⟨vj1, by rw [hA1]; exact hJ1, approxInt_le_trans hleJ hleA⟩
    | some vb2 =>
      simp only [joinApproxInt, hA2, hB2, Option.some.injEq] at hvj2; subst hvj2
      rcases ha va2 hA2 with ⟨va1, hA1, hla, hha⟩
      rcases hb vb2 hB2 with ⟨vb1, hB1, hlb, hhb⟩
      refine ⟨{ lo := optMinLo va1.lo vb1.lo, hi := optMaxHi va1.hi vb1.hi },
              by rw [hA1, hB1]; rfl, ?_, ?_⟩
      · rcases va1 with ⟨la1, _⟩; rcases va2 with ⟨la2, _⟩; rcases vb1 with ⟨lb1, _⟩; rcases vb2 with ⟨lb2, _⟩
        cases la1 <;> cases la2 <;> cases lb1 <;> cases lb2 <;>
          simp only [optMinLo, optLoLe, intMin] at hla hlb ⊢ <;>
          first | trivial | omega | cases hla | cases hlb | (split <;> omega) | (split <;> split <;> omega)
      · rcases va1 with ⟨_, ha1⟩; rcases va2 with ⟨_, ha2⟩; rcases vb1 with ⟨_, hb1⟩; rcases vb2 with ⟨_, hb2⟩
        cases ha1 <;> cases ha2 <;> cases hb1 <;> cases hb2 <;>
          simp only [optMaxHi, optHiLe, intMax] at hha hhb ⊢ <;>
          first | trivial | omega | cases hha | cases hhb | (split <;> omega) | (split <;> split <;> omega)

theorem aiFdiv_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2)
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2)
    (hwa2 : a2.wfInt) (hwb2 : b2.wfInt) :
    ApproxResult.infoLe ApproxInt.le (aiFdiv a1 b1) (aiFdiv a2 b2) := by
  constructor
  · intro hErr
    cases hA2 : a2.val with
    | none =>
      simp only [aiFdiv, hA2, Bool.or_eq_true] at hErr
      exact aiFdiv_canErr a1 b1 (Or.imp ha.1 hb.1 hErr)
    | some va2 =>
      cases hB2 : b2.val with
      | none =>
        simp only [aiFdiv, hA2, hB2, Bool.or_eq_true] at hErr
        exact aiFdiv_canErr a1 b1 (Or.imp ha.1 hb.1 hErr)
      | some vb2 =>
        rcases ha.2 va2 hA2 with ⟨va1, hA1, _, _⟩
        rcases hb.2 vb2 hB2 with ⟨vb1, hB1, hlb, hhb⟩
        by_cases hErrAB : a2.canErr = true ∨ b2.canErr = true
        · exact aiFdiv_canErr a1 b1 (Or.imp ha.1 hb.1 hErrAB)
        · -- Neither `a2` nor `b2` has `canErr = true`, so `aiFdiv a2 b2` errored ONLY because `0 ∈ γ(vb2) ⊆ γ(vb1)`!
          have h0Mem2 : ApproxInt.mem 0 vb2 := by
            unfold aiFdiv at hErr
            rw [hA2, hB2] at hErr
            dsimp only at hErr
            by_cases hZ2 : (vb2 == ApproxInt.exact 0) = true
            · simp only [beq_iff_eq] at hZ2; subst hZ2; exact ⟨by simp [ApproxInt.exact, leLo], by simp [ApproxInt.exact, leHi]⟩
            · rw [if_neg hZ2] at hErr
              rcases vb2 with ⟨lb2, hb2⟩
              cases lb2 with
              | none =>
                cases hb2 with
                | none => exact ⟨trivial, trivial⟩
                | some yh2 =>
                  dsimp only at hErr
                  by_cases hNeg : yh2 < 0
                  · simp only [if_pos hNeg, Bool.or_eq_true] at hErr; exact False.elim (hErrAB hErr)
                  · exact ⟨trivial, by dsimp [leHi]; omega⟩
              | some yl2 =>
                cases hb2 with
                | none =>
                  dsimp only at hErr
                  by_cases hPos : yl2 > 0
                  · simp only [if_pos hPos, Bool.or_eq_true] at hErr; exact False.elim (hErrAB hErr)
                  · exact ⟨by dsimp [leLo]; omega, trivial⟩
                | some yh2 =>
                  dsimp only at hErr
                  by_cases hNZ : (yh2 < 0 || yl2 > 0) = true
                  · simp only [if_pos hNZ] at hErr
                    rcases va2 with ⟨la2, ha2⟩
                    cases la2 <;> cases ha2 <;> simp only [Bool.or_eq_true] at hErr <;> exact False.elim (hErrAB hErr)
                  · simp only [Bool.or_eq_true, decide_eq_true_eq] at hNZ
                    exact ⟨by dsimp [leLo]; omega, by dsimp [leHi]; omega⟩
          have h0Mem1 : ApproxInt.mem 0 vb1 := by
            rcases h0Mem2 with ⟨hl2, hh2⟩
            rcases vb1 with ⟨lb1, hb1⟩; rcases vb2 with ⟨lb2, hb2⟩
            constructor
            · cases lb1 <;> cases lb2 <;> simp only [optLoLe, leLo] at hlb hl2 ⊢ <;> first | trivial | omega | cases hlb
            · cases hb1 <;> cases hb2 <;> simp only [optHiLe, leHi] at hhb hh2 ⊢ <;> first | trivial | omega | cases hhb
          -- Since `0 ∈ γ(vb1)`, `aiFdiv a1 b1` MUST have `canErr = true`!
          unfold aiFdiv
          rw [hA1, hB1]
          dsimp only
          by_cases hZ1 : (vb1 == ApproxInt.exact 0) = true
          · simp [hZ1]
          · simp only [if_neg hZ1]
            rcases h0Mem1 with ⟨h0l, h0h⟩
            cases hBL1 : vb1.lo with
            | none =>
              cases hBH1 : vb1.hi with
              | none => rfl
              | some yh1 =>
                rw [hBH1] at h0h; dsimp only [leHi] at h0h
                have hN : ¬ (yh1 < 0) := by omega
                simp [hN]
            | some yl1 =>
              cases hBH1 : vb1.hi with
              | none =>
                rw [hBL1] at h0l; dsimp only [leLo] at h0l
                have hN : ¬ (yl1 > 0) := by omega
                simp [hN]
              | some yh1 =>
                rw [hBL1] at h0l; rw [hBH1] at h0h; dsimp only [leLo, leHi] at h0l h0h
                have hN : ¬ (yh1 < 0 || yl1 > 0) = true := by simp; omega
                dsimp only
                rw [if_neg hN]
                cases va1.lo <;> cases va1.hi <;> rfl
  · intro v2 hv2
    cases hA2 : a2.val with
    | none => simp [aiFdiv, hA2] at hv2
    | some va2 =>
      cases hB2 : b2.val with
      | none => simp [aiFdiv, hA2, hB2] at hv2
      | some vb2 =>
        rcases ha.2 va2 hA2 with ⟨va1, hA1, hla, hha⟩
        rcases hb.2 vb2 hB2 with ⟨vb1, hB1, hlb, hhb⟩
        have hwfA2 := hwa2 va2 hA2
        have hwfB2 := hwb2 vb2 hB2
        unfold aiFdiv at hv2 ⊢
        rw [hA2, hB2] at hv2
        rw [hA1, hB1]
        dsimp only at hv2 ⊢
        by_cases hZ2 : (vb2 == ApproxInt.exact 0) = true
        · simp [hZ2] at hv2
        · rw [if_neg hZ2] at hv2
          by_cases hZ1 : (vb1 == ApproxInt.exact 0) = true
          · simp only [beq_iff_eq] at hZ1
            subst hZ1
            have := exact_zero_refine ⟨hlb, hhb⟩ hwfB2
            subst this; simp at hZ2
          · rw [if_neg hZ1]
            cases hBL1 : vb1.lo with
            | none =>
              cases hBH1 : vb1.hi with
              | none => exact ⟨ApproxInt.top, rfl, approxInt_top_le v2⟩
              | some yh1 => dsimp only; split <;> exact ⟨ApproxInt.top, rfl, approxInt_top_le v2⟩
            | some yl1 =>
              cases hBH1 : vb1.hi with
              | none => dsimp only; split <;> exact ⟨ApproxInt.top, rfl, approxInt_top_le v2⟩
              | some yh1 =>
                rw [hBL1] at hlb; rw [hBH1] at hhb
                cases hBL2 : vb2.lo with
                | none => rw [hBL2] at hlb; cases hlb
                | some yl2 =>
                  cases hBH2 : vb2.hi with
                  | none => rw [hBH2] at hhb; cases hhb
                  | some yh2 =>
                    rw [hBL2] at hlb hv2; rw [hBH2] at hhb hv2
                    dsimp only [optLoLe, optHiLe] at hlb hhb
                    dsimp only [ApproxInt.wf] at hwfB2; rw [hBL2, hBH2] at hwfB2
                    cases hAL1 : va1.lo with
                    | none => dsimp only; split <;> exact ⟨ApproxInt.top, rfl, approxInt_top_le v2⟩
                    | some xl1 =>
                      cases hAH1 : va1.hi with
                      | none => dsimp only; split <;> exact ⟨ApproxInt.top, rfl, approxInt_top_le v2⟩
                      | some xh1 =>
                        rw [hAL1] at hla; rw [hAH1] at hha
                        cases hAL2 : va2.lo with
                        | none => rw [hAL2] at hla; cases hla
                        | some xl2 =>
                          cases hAH2 : va2.hi with
                          | none => rw [hAH2] at hha; cases hha
                          | some xh2 =>
                            rw [hAL2] at hla hv2; rw [hAH2] at hha hv2
                            dsimp only [optLoLe, optHiLe] at hla hha
                            dsimp only [ApproxInt.wf] at hwfA2; rw [hAL2, hAH2] at hwfA2
                            dsimp only at hv2 ⊢
                            by_cases hNZ1 : (yh1 < 0 || yl1 > 0) = true
                            · rw [if_pos hNZ1]
                              simp only [Bool.or_eq_true, decide_eq_true_eq] at hNZ1
                              have hNZ2 : (yh2 < 0 || yl2 > 0) = true := by
                                simp only [Bool.or_eq_true, decide_eq_true_eq]; omega
                              rw [if_pos hNZ2] at hv2
                              simp only [Option.some.injEq] at hv2; subst hv2
                              refine ⟨fdivRangeNoZero xl1 xh1 yl1 yh1, rfl, ?_⟩
                              cases hNZ1 with
                              | inl hNeg1 => exact fdivRangeNoZero_mono_neg hla hha hlb hhb hwfA2 hwfB2 hNeg1
                              | inr hPos1 => exact fdivRangeNoZero_mono_pos hla hha hlb hhb hwfA2 hwfB2 hPos1
                            · rw [if_neg hNZ1]
                              simp only [Bool.or_eq_true, decide_eq_true_eq] at hNZ1
                              by_cases hNZ2 : (yh2 < 0 || yl2 > 0) = true
                              · rw [if_pos hNZ2] at hv2
                                simp only [Option.some.injEq] at hv2; subst hv2
                                simp only [Bool.or_eq_true, decide_eq_true_eq] at hNZ2
                                cases hNZ2 with
                                | inl hNeg2 =>
                                  have hyl1 : yl1 < 0 := by omega
                                  simp only [if_pos hyl1]
                                  rcases joinApproxInt_le_left (fdivRangeNoZero xl1 xh1 yl1 (-1))
                                    (if yh1 > 0 then some (fdivRangeNoZero xl1 xh1 1 yh1) else none) with ⟨vj, hJ, hleJ⟩
                                  exact ⟨vj, hJ, approxInt_le_trans hleJ
                                    (fdivRangeNoZero_mono_neg hla hha hlb (by omega : yh2 ≤ -1) hwfA2 hwfB2 (by omega))⟩
                                | inr hPos2 =>
                                  have hyh1 : yh1 > 0 := by omega
                                  simp only [if_pos hyh1]
                                  rcases joinApproxInt_le_right
                                    (if yl1 < 0 then some (fdivRangeNoZero xl1 xh1 yl1 (-1)) else none)
                                    (fdivRangeNoZero xl1 xh1 1 yh1) with ⟨vj, hJ, hleJ⟩
                                  exact ⟨vj, hJ, approxInt_le_trans hleJ
                                    (fdivRangeNoZero_mono_pos hla hha (by omega : 1 ≤ yl2) hhb hwfA2 hwfB2 (by omega))⟩
                              · rw [if_neg hNZ2] at hv2
                                exact joinApproxInt_mono_both
                                  (fun w hw => by
                                    split at hw
                                    · rename_i hyl2
                                      have hyl1 : yl1 < 0 := by omega
                                      simp only [if_pos hyl1]
                                      simp only [Option.some.injEq] at hw; subst hw
                                      exact ⟨fdivRangeNoZero xl1 xh1 yl1 (-1), rfl,
                                        fdivRangeNoZero_mono_neg hla hha hlb (Int.le_refl _) hwfA2 (by omega) (by omega)⟩
                                    · cases hw)
                                  (fun w hw => by
                                    split at hw
                                    · rename_i hyh2
                                      have hyh1 : yh1 > 0 := by omega
                                      simp only [if_pos hyh1]
                                      simp only [Option.some.injEq] at hw; subst hw
                                      exact ⟨fdivRangeNoZero xl1 xh1 1 yh1, rfl,
                                        fdivRangeNoZero_mono_pos hla hha (Int.le_refl _) hhb hwfA2 (by omega) (by omega)⟩
                                    · cases hw)
                                  v2 hv2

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
      dsimp only [cIntLe, ApproxResult.inGamma, aiLe]
      rw [hva, hvb]
      refine ⟨_, rfl, ?_⟩
      dsimp only
      split
      · rename_i hT
        cases hAH : va.hi with
        | none => simp [hAH] at hT
        | some xh =>
          cases hBL : vb.lo with
          | none => simp [hAH, hBL] at hT
          | some yl =>
            simp only [hAH, hBL, decide_eq_true_eq] at hT
            rw [hAH] at hhiA; rw [hBL] at hloB
            dsimp only [leHi, leLo] at hhiA hloB
            simp only [ApproxBool.mem, decide_eq_true_eq]
            omega
      · split
        · rename_i _ hF
          cases hAL : va.lo with
          | none => simp [hAL] at hF
          | some xl =>
            cases hBH : vb.hi with
            | none => simp [hAL, hBH] at hF
            | some yh =>
              simp only [hAL, hBH, decide_eq_true_eq] at hF
              rw [hAL] at hloA; rw [hBH] at hhiB
              dsimp only [leLo, leHi] at hloA hhiB
              simp only [ApproxBool.mem, decide_eq_false_iff_not]
              omega
        · trivial

/-- With an unknown test and two exact alternatives, the normal result is their interval hull. -/
theorem aiIf_unknown_exact_gamma_iff (x y z : Int) :
    (aiIf (.ok .tUnknown) (.ok (.exact x)) (.ok (.exact y))).inGamma ApproxInt.mem (some z) ↔
      min x y ≤ z ∧ z ≤ max x y := by
  simp [aiIf, ApproxResult.ok, ApproxInt.exact, joinApproxInt, optMinLo, optMaxHi,
    ApproxResult.inGamma, ApproxInt.mem, leLo, leHi, intMin, intMax]
  split <;> omega

/-- The hull contains 1 even though neither branch can produce it. -/
example :
    (aiIf (.ok .tUnknown) (.ok (.exact 0)) (.ok (.exact 2))).inGamma ApproxInt.mem (some 1) ∧
    (∀ c, cIntIf c (some 0) (some 2) ≠ some 1) := by
  refine ⟨(aiIf_unknown_exact_gamma_iff _ _ _).mpr (by decide), ?_⟩
  rintro (_|(_|_)) <;> decide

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
    (hb : ApproxResult.infoLe ApproxInt.le b1 b2)
    (hwa2 : a2.wfInt) (hwb2 : b2.wfInt) :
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
        refine ⟨_, by dsimp only [aiLe]; rw [hA1, hB1], ?_⟩
        dsimp only
        split
        · rename_i hT1
          have hT2 : (match va2.hi, vb2.lo with | some xh, some yl => decide (xh ≤ yl) | _, _ => false) = true := by
            cases hAH1 : va1.hi with
            | none => simp [hAH1] at hT1
            | some xh1 =>
              cases hBL1 : vb1.lo with
              | none => simp [hAH1, hBL1] at hT1
              | some yl1 =>
                simp only [hAH1, hBL1, decide_eq_true_eq] at hT1
                rw [hAH1] at hha; rw [hBL1] at hlb
                cases hAH2 : va2.hi with
                | none => rw [hAH2] at hha; cases hha
                | some xh2 =>
                  cases hBL2 : vb2.lo with
                  | none => rw [hBL2] at hlb; cases hlb
                  | some yl2 =>
                    rw [hAH2] at hha; rw [hBL2] at hlb
                    dsimp only [optHiLe, optLoLe] at hha hlb
                    simp only [decide_eq_true_eq]
                    omega
          rw [if_pos hT2]
          rfl
        · split
          · rename_i _ hF1
            have hF2 : (match va2.lo, vb2.hi with | some xl, some yh => decide (yh < xl) | _, _ => false) = true := by
              cases hAL1 : va1.lo with
              | none => simp [hAL1] at hF1
              | some xl1 =>
                cases hBH1 : vb1.hi with
                | none => simp [hAL1, hBH1] at hF1
                | some yh1 =>
                  simp only [hAL1, hBH1, decide_eq_true_eq] at hF1
                  rw [hAL1] at hla; rw [hBH1] at hhb
                  cases hAL2 : va2.lo with
                  | none => rw [hAL2] at hla; cases hla
                  | some xl2 =>
                    cases hBH2 : vb2.hi with
                    | none => rw [hBH2] at hhb; cases hhb
                    | some yh2 =>
                      rw [hAL2] at hla; rw [hBH2] at hhb
                      dsimp only [optLoLe, optHiLe] at hla hhb
                      simp only [decide_eq_true_eq]
                      omega
            split
            · rename_i hT2
              cases hAH2 : va2.hi with
              | none => simp [hAH2] at hT2
              | some xh2 =>
                cases hBL2 : vb2.lo with
                | none => simp [hAH2, hBL2] at hT2
                | some yl2 =>
                  simp only [hAH2, hBL2, decide_eq_true_eq] at hT2
                  cases hAL2 : va2.lo with
                  | none => simp [hAL2] at hF2
                  | some xl2 =>
                    cases hBH2 : vb2.hi with
                    | none => simp [hAL2, hBH2] at hF2
                    | some yh2 =>
                      simp only [hAL2, hBH2, decide_eq_true_eq] at hF2
                      have hwfA := hwa2 va2 hA2
                      have hwfB := hwb2 vb2 hB2
                      dsimp only [ApproxInt.wf] at hwfA hwfB
                      rw [hAL2, hAH2] at hwfA
                      rw [hBL2, hBH2] at hwfB
                      omega
            · rfl
          · rfl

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

/-- Derived comparisons reuse `aiLe`, `abAnd` and `abNot`. -/
def aiLt (a b : ApproxResult ApproxInt) : ApproxResult ApproxBool := abNot (aiLe b a)
def aiGe (a b : ApproxResult ApproxInt) : ApproxResult ApproxBool := aiLe b a
def aiGt (a b : ApproxResult ApproxInt) : ApproxResult ApproxBool := abNot (aiLe a b)
def aiEq (a b : ApproxResult ApproxInt) : ApproxResult ApproxBool := abAnd (aiLe a b) (aiLe b a)
def aiNe (a b : ApproxResult ApproxInt) : ApproxResult ApproxBool := abNot (aiEq a b)

theorem aiLt_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2) (hb : ApproxResult.infoLe ApproxInt.le b1 b2)
    (hwa2 : a2.wfInt) (hwb2 : b2.wfInt) :
    ApproxResult.infoLe ApproxBool.le (aiLt a1 b1) (aiLt a2 b2) :=
  abNot_info_monotone (aiLe_info_monotone hb ha hwb2 hwa2)

theorem aiEq_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxInt}
    (ha : ApproxResult.infoLe ApproxInt.le a1 a2) (hb : ApproxResult.infoLe ApproxInt.le b1 b2)
    (hwa2 : a2.wfInt) (hwb2 : b2.wfInt) :
    ApproxResult.infoLe ApproxBool.le (aiEq a1 b1) (aiEq a2 b2) :=
  abAnd_info_monotone (aiLe_info_monotone ha hb hwa2 hwb2) (aiLe_info_monotone hb ha hwb2 hwa2)

/-! ### Exact-Value & Unbounded-Bound Lemmas for Downstream Statute Invariants -/

theorem aiAdd_exact (a b : Int) :
    aiAdd (ApproxResult.ok (ApproxInt.exact a)) (ApproxResult.ok (ApproxInt.exact b)) =
      ApproxResult.ok (ApproxInt.exact (a + b)) := rfl

theorem aiSub_exact (a b : Int) :
    aiSub (ApproxResult.ok (ApproxInt.exact a)) (ApproxResult.ok (ApproxInt.exact b)) =
      ApproxResult.ok (ApproxInt.exact (a - b)) := rfl

theorem aiMin_exact (a b : Int) :
    aiMin (ApproxResult.ok (ApproxInt.exact a)) (ApproxResult.ok (ApproxInt.exact b)) =
      ApproxResult.ok (ApproxInt.exact (intMin a b)) := rfl

theorem aiMax_exact (a b : Int) :
    aiMax (ApproxResult.ok (ApproxInt.exact a)) (ApproxResult.ok (ApproxInt.exact b)) =
      ApproxResult.ok (ApproxInt.exact (intMax a b)) := rfl

theorem aiMul_exact (a b : Int) :
    aiMul (ApproxResult.ok (ApproxInt.exact a)) (ApproxResult.ok (ApproxInt.exact b)) =
      ApproxResult.ok (ApproxInt.exact (a * b)) := by
  dsimp only [aiMul, ApproxResult.combine, ApproxResult.pair, aiMulInterval, ApproxResult.ok]
  split
  · next h =>
    simp only [Bool.or_eq_true, beq_iff_eq, ApproxInt.exact, ApproxInt.mk.injEq,
      Option.some.injEq, and_self] at h
    cases h with
    | inl ha => subst ha; simp [ApproxInt.exact]
    | inr hb => subst hb; simp [ApproxInt.exact]
  · simp [ApproxInt.exact, intMin4, intMax4, intMin, intMax]

theorem aiFdiv_exact_pos (a b : Int) (hb : 0 < b) :
    aiFdiv (ApproxResult.ok (ApproxInt.exact a)) (ApproxResult.ok (ApproxInt.exact b)) =
      ApproxResult.ok (ApproxInt.exact (intFloorDiv a b)) := by
  have hNe : (b == 0) = false := by
    cases h : (b == 0)
    · rfl
    · have := eq_of_beq h; omega
  have hNotEq : (ApproxInt.exact b == ApproxInt.exact 0) = false := by
    cases h : (ApproxInt.exact b == ApproxInt.exact 0)
    · rfl
    · have hEq := eq_of_beq h
      injection hEq with h1 _
      injection h1 with h2
      omega
  have hPos : (decide (b < 0) || decide (b > 0)) = true := by
    have : decide (b > 0) = true := decide_eq_true (by omega)
    simp [this]
  dsimp only [aiFdiv, ApproxResult.ok]
  rw [hNotEq]
  simp only [Bool.false_eq_true, ↓reduceIte, ApproxInt.exact, hPos, fdivRangeNoZero,
    intMin4, intMax4, intMin, intMax, Int.le_refl, intFloorDiv, hNe, Bool.or_self]

theorem approxBoolToTruth3_aiLe_exact {x y : Int}
    (h : approxBoolToTruth3 (aiLe (ApproxResult.ok (ApproxInt.exact x)) (ApproxResult.ok (ApproxInt.exact y))) = .tTrue) :
    x ≤ y := by
  simp only [approxBoolToTruth3, aiLe, ApproxResult.ok, ApproxInt.exact, Bool.or_self,
    Bool.false_eq_true, ↓reduceIte] at h
  by_cases hle : x ≤ y
  · exact hle
  · have hgt : y < x := by omega
    simp [hle, hgt] at h

theorem approxBoolToTruth3_aiGe_exact {x y : Int}
    (h : approxBoolToTruth3 (aiGe (ApproxResult.ok (ApproxInt.exact x)) (ApproxResult.ok (ApproxInt.exact y))) = .tTrue) :
    x ≥ y :=
  approxBoolToTruth3_aiLe_exact h

theorem approxBoolToTruth3_aiLe_unbounded_lo
    (a b : ApproxResult ApproxInt) (hLo : ∀ v, b.val = some v → v.lo = none) :
    approxBoolToTruth3 (aiLe a b) ≠ .tTrue := by
  intro h
  unfold approxBoolToTruth3 aiLe at h
  cases ha : a.val with
  | none =>
    rw [ha] at h
    cases (a.canErr || b.canErr) <;> simp at h
  | some va =>
    cases hb : b.val with
    | none =>
      rw [ha, hb] at h
      cases (a.canErr || b.canErr) <;> simp at h
    | some vb =>
      have hvbLo : vb.lo = none := hLo vb hb
      rw [ha, hb] at h
      dsimp only at h
      rw [hvbLo] at h
      cases hErr : (a.canErr || b.canErr)
      · rw [hErr] at h
        simp only [Bool.false_eq_true, ↓reduceIte] at h
        cases va.lo <;> cases vb.hi <;> simp at h <;> split at h <;> cases h
      · rw [hErr] at h
        simp at h

theorem approxBoolToTruth3_aiLe_hi_exceeded
    (x yh : Int) (b : ApproxResult ApproxInt)
    (hb : ∃ vb, b.val = some vb ∧ vb.hi = some yh ∧ vb.wf)
    (hbOk : b.canErr = false)
    (hGt : yh < x) :
    approxBoolToTruth3 (aiLe (ApproxResult.ok (ApproxInt.exact x)) b) = .tFalse := by
  rcases hb with ⟨vb, hval, hhi, hwf⟩
  unfold approxBoolToTruth3 aiLe
  rw [hval]
  simp only [ApproxResult.ok, ApproxInt.exact, hbOk, Bool.or_self, Bool.false_eq_true, ↓reduceIte, hhi]
  have hDetFalse : decide (yh < x) = true := decide_eq_true hGt
  cases hlo : vb.lo with
  | none => simp [hDetFalse]
  | some yl =>
    have hYlLeYh : yl ≤ yh := by
      unfold ApproxInt.wf at hwf
      rw [hlo, hhi] at hwf
      exact hwf
    have hNotLe : decide (x ≤ yl) = false := decide_eq_false (by omega)
    simp [hNotLe, hDetFalse]

theorem aiMul_top_right_unbounded_lo (a : ApproxResult ApproxInt)
    (hNotZero : a.val ≠ some (ApproxInt.exact 0)) :
    ∀ v, (aiMul a (ApproxResult.ok ApproxInt.top)).val = some v → v.lo = none := by
  intro v hv
  obtain ⟨va,vb,ha,hb,rfl⟩ := ApproxResult.combine_value aiMulInterval hv
  have htop : vb = ApproxInt.top := (Option.some.inj hb).symm
  subst vb
  rw [ha] at hNotZero
  unfold aiMulInterval
  have hNeA : (va == ApproxInt.exact 0) = false := by
    cases h : (va == ApproxInt.exact 0)
    · rfl
    · exact absurd (congrArg some (eq_of_beq h)) hNotZero
  have hNeB : (ApproxInt.top == ApproxInt.exact 0) = false := rfl
  rw [hNeA, hNeB]
  simp [ApproxInt.top]

theorem aiFdiv_unbounded_lo_left (a : ApproxResult ApproxInt) (d : Int) (hd : 0 < d)
    (hLo : ∀ v, a.val = some v → v.lo = none) :
    ∀ v, (aiFdiv a (ApproxResult.ok (ApproxInt.exact d))).val = some v → v.lo = none := by
  intro v hv
  have hNotEq : (ApproxInt.exact d == ApproxInt.exact 0) = false := by
    cases h : (ApproxInt.exact d == ApproxInt.exact 0)
    · rfl
    · have hEq := eq_of_beq h; injection hEq with h1 _; injection h1 with h2; omega
  have hPos : (decide (d < 0) || decide (d > 0)) = true := by
    have : decide (d > 0) = true := decide_eq_true (by omega)
    simp [this]
  unfold aiFdiv ApproxResult.ok at hv
  cases ha : a.val with
  | none => rw [ha] at hv; cases hv
  | some va =>
    have hvaLo := hLo va ha
    rw [ha] at hv
    dsimp only at hv
    rw [hNotEq] at hv
    simp only [Bool.false_eq_true, ↓reduceIte, ApproxInt.exact, hPos, hvaLo, Option.some.injEq] at hv
    subst hv
    rfl

theorem aiMin_unbounded_lo_right (a b : ApproxResult ApproxInt)
    (hLo : ∀ v, b.val = some v → v.lo = none) :
    ∀ v, (aiMin a b).val = some v → v.lo = none := by
  intro v hv
  obtain ⟨va,vb,_,hb,rfl⟩ := ApproxResult.combine_value aiMinInterval hv
  simp [aiMinInterval, optMinLo, hLo vb hb]

theorem aiIf_unknown_unbounded_lo_left (t e : ApproxResult ApproxInt)
    (hLo : ∀ v, t.val = some v → v.lo = none)
    (hNonNone : t.val.isSome = true) :
    ∀ v, (aiIf (ApproxResult.ok .tUnknown) t e).val = some v → v.lo = none := by
  intro v hv
  unfold aiIf ApproxResult.ok at hv
  dsimp only at hv
  cases ht : t.val with
  | none => rw [ht] at hNonNone; cases hNonNone
  | some vt =>
    have hvtLo := hLo vt ht
    rw [ht] at hv
    cases he : e.val with
    | none =>
      rw [he] at hv
      simp only [joinApproxInt, Option.some.injEq] at hv
      subst hv
      exact hvtLo
    | some ve =>
      rw [he] at hv
      simp only [joinApproxInt, Option.some.injEq] at hv
      subst hv
      simp [optMinLo, hvtLo]

theorem approxBoolToTruth3_aiLe_err_right
    (a b : ApproxResult ApproxInt) (hErr : b.canErr = true) :
    approxBoolToTruth3 (aiLe a b) = .tUnknown := by
  unfold approxBoolToTruth3 aiLe
  cases a.val <;> cases b.val <;> simp [hErr]

theorem aiAdd_unbounded_lo_right (a b : ApproxResult ApproxInt)
    (hLo : ∀ v, b.val = some v → v.lo = none) :
    ∀ v, (aiAdd a b).val = some v → v.lo = none := by
  intro v hv
  obtain ⟨va,vb,_,hb,rfl⟩ := ApproxResult.combine_value aiAddInterval hv
  simp [aiAddInterval, addEndpoint, hLo vb hb]

theorem aiFdiv_val_isSome_pos (a : ApproxResult ApproxInt) (d : Int) (hd : 0 < d)
    (hSome : a.val.isSome = true) :
    (aiFdiv a (ApproxResult.ok (ApproxInt.exact d))).val.isSome = true := by
  have hNotEq : (ApproxInt.exact d == ApproxInt.exact 0) = false := by
    cases h : (ApproxInt.exact d == ApproxInt.exact 0)
    · rfl
    · have hEq := eq_of_beq h; injection hEq with h1 _; injection h1 with h2; omega
  have hPos : (decide (d < 0) || decide (d > 0)) = true := by
    have : decide (d > 0) = true := decide_eq_true (by omega)
    simp [this]
  cases ha : a.val with
  | none => rw [ha] at hSome; cases hSome
  | some va =>
    dsimp only [aiFdiv, ApproxResult.ok]
    rw [ha]
    dsimp only
    rw [hNotEq]
    simp only [Bool.false_eq_true, ↓reduceIte, ApproxInt.exact, hPos]
    cases va.lo <;> cases va.hi <;> rfl

theorem aiAdd_if_min_top_eq (curr f : Int) :
    aiAdd (ApproxResult.ok (ApproxInt.exact curr))
      (aiIf (ApproxResult.ok .tUnknown)
        (aiMin (ApproxResult.ok (ApproxInt.exact f)) (ApproxResult.ok ApproxInt.top))
        (ApproxResult.ok (ApproxInt.exact f))) =
    ApproxResult.ok { lo := none, hi := some (curr + f) } := by
  simp [aiAdd, aiAddInterval, aiIf, aiMin, aiMinInterval, ApproxResult.combine, ApproxResult.pair, joinApproxInt,
    optMinLo, optMinHi, optMaxHi, addEndpoint, ApproxResult.ok, ApproxInt.exact,
    ApproxInt.top, intMax, Int.le_refl]

end LexKernel.Semantics
