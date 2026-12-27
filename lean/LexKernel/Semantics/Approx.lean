import LexKernel.Semantics.IntervalArithmetic
import LexKernel.Semantics.ProRataSafety

/-! Full approximation library including reference date and set models.
    Each production reader imports only its own operations. -/
namespace LexKernel.Semantics
open LexKernel

structure ApproxDate where
  earliest : Option Date
  latest   : Option Date
  deriving Repr, DecidableEq

def ApproxDate.exact (d : Date) : ApproxDate := { earliest := some d, latest := some d }
def ApproxDate.top : ApproxDate := { earliest := none, latest := none }

def ApproxDate.toApproxInt (d : ApproxDate) : ApproxInt :=
  { lo := d.earliest.map (fun x => Int.ofNat x.toOrd)
  , hi := d.latest.map (fun x => Int.ofNat x.toOrd) }

def ApproxDate.wf (d : ApproxDate) : Prop := d.toApproxInt.wf
def ApproxDate.le (a b : ApproxDate) : Prop := ApproxInt.le a.toApproxInt b.toApproxInt
def ApproxDate.mem (x : Date) (d : ApproxDate) : Prop := ApproxInt.mem (Int.ofNat x.toOrd) d.toApproxInt

def adToAi (r : ApproxResult ApproxDate) : ApproxResult ApproxInt :=
  { val := r.val.map ApproxDate.toApproxInt, canErr := r.canErr }

def adLe (a b : ApproxResult ApproxDate) : ApproxResult ApproxBool :=
  aiLe (adToAi a) (adToAi b)

theorem adLe_gamma_sound (a b : ApproxResult ApproxDate) (x y : Option Date)
    (hx : a.inGamma ApproxDate.mem x) (hy : b.inGamma ApproxDate.mem y) :
    (adLe a b).inGamma ApproxBool.mem
      (match x, y with | some dx, some dy => some (Date.le dx dy) | _, _ => none) := by
  have hx' : (adToAi a).inGamma ApproxInt.mem (x.map (fun d => Int.ofNat d.toOrd)) := by
    cases x with
    | none => exact hx
    | some dx =>
      rcases hx with ⟨va, hva, hmem⟩
      exact ⟨va.toApproxInt, by simp [adToAi, hva], hmem⟩
  have hy' : (adToAi b).inGamma ApproxInt.mem (y.map (fun d => Int.ofNat d.toOrd)) := by
    cases y with
    | none => exact hy
    | some dy =>
      rcases hy with ⟨vb, hvb, hmem⟩
      exact ⟨vb.toApproxInt, by simp [adToAi, hvb], hmem⟩
  have hS := aiLe_gamma_sound (adToAi a) (adToAi b)
    (x.map (fun d => Int.ofNat d.toOrd)) (y.map (fun d => Int.ofNat d.toOrd)) hx' hy'
  cases x with
  | none => exact hS
  | some dx =>
    cases y with
    | none => exact hS
    | some dy =>
      simpa [adLe, cIntLe, Date.le] using hS

theorem adLe_info_monotone {a1 a2 b1 b2 : ApproxResult ApproxDate}
    (ha : ApproxResult.infoLe ApproxDate.le a1 a2)
    (hb : ApproxResult.infoLe ApproxDate.le b1 b2)
    (hwa2 : ∀ v, a2.val = some v → v.wf)
    (hwb2 : ∀ v, b2.val = some v → v.wf) :
    ApproxResult.infoLe ApproxBool.le (adLe a1 b1) (adLe a2 b2) := by
  have liftLe : ∀ {r1 r2 : ApproxResult ApproxDate},
      ApproxResult.infoLe ApproxDate.le r1 r2 →
      ApproxResult.infoLe ApproxInt.le (adToAi r1) (adToAi r2) := by
    intro r1 r2 hr
    refine ⟨hr.1, ?_⟩
    intro v2 hv2
    cases hR2 : r2.val with
    | none => simp [adToAi, hR2] at hv2
    | some d2 =>
      simp only [adToAi, hR2, Option.map_some', Option.some.injEq] at hv2
      subst hv2
      rcases hr.2 d2 hR2 with ⟨d1, hR1, hle⟩
      exact ⟨d1.toApproxInt, by simp [adToAi, hR1], hle⟩
  have liftWf : ∀ {r : ApproxResult ApproxDate},
      (∀ v, r.val = some v → v.wf) → (adToAi r).wfInt := by
    intro r hw v hv
    cases hR : r.val with
    | none => simp [adToAi, hR] at hv
    | some d =>
      simp only [adToAi, hR, Option.map_some', Option.some.injEq] at hv
      subst hv
      exact hw d hR
  exact aiLe_info_monotone (liftLe ha) (liftLe hb) (liftWf hwa2) (liftWf hwb2)

/-- Finite set approximation: `must ⊆ may` when `may = some ms`, or Open World when `may = none`. -/
structure ApproxSet (α : Type) where
  must : List α
  may  : Option (List α)
  deriving Repr, DecidableEq

def ApproxSet.closed {α : Type} (must may : List α) : ApproxSet α :=
  { must := must, may := some may }

def ApproxSet.openWorld {α : Type} (must : List α) : ApproxSet α :=
  { must := must, may := none }

def ApproxSet.wf {α : Type} (a : ApproxSet α) : Prop :=
  match a.may with
  | none    => True
  | some ms => ∀ x, x ∈ a.must → x ∈ ms

def ApproxSet.mem {α : Type} (S : α → Prop) (a : ApproxSet α) : Prop :=
  (∀ x, x ∈ a.must → S x) ∧
  (match a.may with
   | none    => True
   | some ms => ∀ x, S x → x ∈ ms)

/-- Precision order `a ⊑_p b` on `ApproxSet`: `a.must ⊆ b.must` and `b.may ⊆ a.may` (`none = Universe`). -/
def ApproxSet.infoLe {α : Type} (a b : ApproxSet α) : Prop :=
  (∀ x, x ∈ a.must → x ∈ b.must) ∧
  (match a.may, b.may with
   | none, _           => True
   | some _, none      => False
   | some ma, some mb  => ∀ x, x ∈ mb → x ∈ ma)

theorem ApproxSet.infoLe_imp_gamma_subset {α : Type} {a b : ApproxSet α}
    (hle : ApproxSet.infoLe a b) (S : α → Prop) (hS : ApproxSet.mem S b) :
    ApproxSet.mem S a := by
  refine ⟨fun x hx => hS.1 x (hle.1 x hx), ?_⟩
  cases hA : a.may with
  | none => trivial
  | some ma =>
    cases hB : b.may with
    | none =>
      have h2 := hle.2
      rw [hA, hB] at h2
      exact False.elim h2
    | some mb =>
      have h2 := hle.2
      rw [hA, hB] at h2
      have hSb := hS.2
      rw [hB] at hSb
      intro x hxS
      exact h2 x (hSb x hxS)

end LexKernel.Semantics
