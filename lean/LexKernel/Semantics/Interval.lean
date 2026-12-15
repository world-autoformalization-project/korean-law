import LexKernel.Core

/-! Integer intervals and the refinement order shared by recorded ranges,
    finite relations, and evaluation. No expression semantics is needed
    to state or validate an interval. -/
namespace LexKernel.Semantics

/-- Extended integer interval (`lo = none` represents `-∞`, `hi = none` represents `+∞`). -/
structure ApproxInt where
  lo : Option Int
  hi : Option Int
  deriving Repr, DecidableEq

def ApproxInt.exact (v : Int) : ApproxInt := { lo := some v, hi := some v }

/-- Non-emptiness / well-formedness invariant for `ApproxInt` (`lo ≤ hi`). -/
def ApproxInt.wf (i : ApproxInt) : Prop :=
  match i.lo, i.hi with
  | some l, some h => l ≤ h
  | _, _ => True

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

/-- Endpoint containment represents reverse inclusion for well-formed intervals. -/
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

instance (i : ApproxInt) : Decidable i.wf := by
  unfold ApproxInt.wf
  split <;> infer_instance

end LexKernel.Semantics
