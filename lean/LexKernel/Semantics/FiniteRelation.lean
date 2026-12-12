import LexKernel.Semantics.Approx

/-! Finite observations of a possibly incomplete relation. Rows retain their
    own types and keys. A missing row in an open relation may still exist. -/
namespace LexKernel
open Semantics

structure Relation (α : Type) where
  rows : List α
  membership : α → Truth3 := fun _ => .tTrue
  openWorld : Bool := false

namespace Relation
variable {α β : Type}

def filter (r : Relation α) (p : α → Truth3) : Relation α :=
  {r with membership := fun a => k3And2 (r.membership a) (p a)}

/-- Return observed groups only. An open group can gain additional members. -/
def groupBy [DecidableEq β] (r : Relation α) (key : α → β) : List (β × Relation α) :=
  (r.rows.map key).eraseDups.map fun k =>
    (k, {r with rows := r.rows.filter fun a => decide (key a = k)})

def orderBy (r : Relation α) (le : α → α → Bool) : Relation α :=
  {r with rows := r.rows.mergeSort le}

def existsWhere (r : Relation α) (p : α → Truth3) : Truth3 :=
  let seen := k3Or (r.rows.map (r.filter p).membership)
  if r.openWorld then k3Or2 seen .tUnknown else seen

def forAll (r : Relation α) (p : α → Truth3) : Truth3 :=
  k3Not (r.existsWhere (fun a => k3Not (p a)))

/-- Bounds on nonnegative quantities. No finite upper endpoint means unbounded. -/
structure Bounds where
  lo : Nat
  hi : Option Nat
  deriving Repr, DecidableEq

def Bounds.exact (x : Nat) : Bounds := ⟨x,some x⟩

def Bounds.ofInterval (x : ApproxInt) : Bounds :=
  ⟨(x.lo.getD 0).toNat,x.hi.map Int.toNat⟩

def Bounds.includeIf (w : Bounds) : Truth3 → Bounds
  | .tTrue => w
  | .tUnknown => ⟨0,w.hi⟩
  | .tFalse => .exact 0

def Bounds.plus (a b : Bounds) : Bounds :=
  ⟨a.lo + b.lo, b.hi.bind (fun y => a.hi.map (· + y))⟩

def aggregate (r : Relation α) (weight : α → Bounds) : Bounds :=
  r.rows.foldr (fun a total => ((weight a).includeIf (r.membership a)).plus total)
    ⟨0,if r.openWorld then none else some 0⟩

def Bounds.atLeast (b : Bounds) (minimum : Nat) : Truth3 :=
  if minimum ≤ b.lo then .tTrue
  else if b.hi.any (· < minimum) then .tFalse else .tUnknown

/-- Absolute weighted threshold. An absent or ineligible member contributes
    zero, while a possible member contributes only to the upper bound. -/
def quorum (r : Relation α) (eligible : α → Truth3) (weight : α → Nat)
    (minimum : Nat) : Truth3 :=
  ((r.filter eligible).aggregate (fun a => .exact (weight a))).atLeast minimum

/-- Each bound holds for every choice of membership and weight consistent
    with the corresponding row. Extra unobserved members can only add mass. -/
def Bounds.contains (b : Bounds) (x : Nat) : Prop :=
  b.lo ≤ x ∧ ∀ hi, b.hi = some hi → x ≤ hi

theorem Bounds.plus_sound {a b : Bounds} {x y : Nat}
    (hx : a.contains x) (hy : b.contains y) : (a.plus b).contains (x+y) := by
  refine ⟨Nat.add_le_add hx.1 hy.1, ?_⟩
  intro hi h
  cases ha : a.hi <;> cases hb : b.hi <;> simp [Bounds.plus,ha,hb] at h
  subst hi
  exact Nat.add_le_add (hx.2 _ ha) (hy.2 _ hb)

theorem aggregate_sound (r : Relation α) (weight : α → Bounds) (actual : α → Nat)
    (fits : ∀ a ∈ r.rows, ((weight a).includeIf (r.membership a)).contains (actual a))
    (extra : Nat) (closed : r.openWorld = false → extra = 0) :
    (r.aggregate weight).contains ((r.rows.map actual).sum + extra) := by
  rcases r with ⟨rows,mem,openWorld⟩
  induction rows with
  | nil =>
    cases openWorld <;> simp [aggregate,Bounds.contains] at closed ⊢
    exact closed
  | cons a rest ih =>
    rw [List.map_cons, List.sum_cons, Nat.add_assoc]
    exact Bounds.plus_sound (fits a (by simp)) (ih (fun b hb => fits b (by simp [hb])) closed)

theorem open_upper (r : Relation α) (weight : α → Bounds) (h : r.openWorld = true) :
    (r.aggregate weight).hi = none := by
  rcases r with ⟨rows,mem,ow⟩
  change ow = true at h
  subst ow
  induction rows with
  | nil => rfl
  | cons x xs ih =>
    let tail : Relation α := ⟨xs,mem,true⟩
    change (((weight x).includeIf (mem x)).plus (tail.aggregate weight)).hi = none
    change (tail.aggregate weight).hi = none at ih
    simp [Bounds.plus,ih]

/-- The relation contains all other claimants in the same scope. -/
def share (others : Relation α) (weight : α → Bounds)
    (status : Truth3) (amount cap : Bounds) : Bounds :=
  let other := others.aggregate weight
  let own := amount.includeIf status
  let b := evalParticipantProRataBound (status == .tTrue) own.lo own.hi
    other.lo other.hi cap.lo cap.hi
  ⟨b.1,b.2⟩

theorem uncertain_no_guarantee (r : Relation α) (weight : α → Bounds) (a c : Bounds) :
    (r.share weight .tUnknown a c).lo = 0 := rfl

theorem open_no_guarantee (r : Relation α) (weight : α → Bounds) (a c : Bounds)
    (h : r.openWorld = true) :
    (r.share weight .tTrue a c).lo = 0 := by
  simp [share,evalParticipantProRataBound,open_upper r weight h]

end Relation
end LexKernel
