import LexKernel.Semantics.Interval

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

/-- Embed nonnegative quantity bounds without dropping an unbounded top. -/
def Bounds.interval (b : Bounds) : ApproxInt :=
  ⟨some b.lo,b.hi.map Int.ofNat⟩

/-- Restrict an integer range to realizable nonnegative quantities.
    In particular a negative upper bound must not become a zero award. -/
def Bounds.ofInterval (x : ApproxInt) : Option Bounds :=
  let lo := (x.lo.getD 0).toNat
  if x.hi.all (fun h => decide (Int.ofNat lo ≤ h)) then
    some ⟨lo,x.hi.map Int.toNat⟩
  else none

@[simp] theorem Bounds.of_interval (b : Bounds) (valid : b.interval.wf) :
    ofInterval b.interval = some b := by
  rcases b with ⟨lo,hi⟩
  cases hi <;> simp [interval,ofInterval,ApproxInt.wf] at valid ⊢
  exact valid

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

theorem Bounds.ofInterval_exact {x : ApproxInt} {b : Bounds} (ok : ofInterval x = some b) :
    b.interval.wf ∧ ∀ n, b.contains n ↔ ApproxInt.mem (Int.ofNat n) x := by
  simp only [ofInterval] at ok
  split at ok
  · rename_i h
    cases ok
    rcases x with ⟨lo,hi⟩
    cases lo <;> cases hi <;>
      simp [interval,contains,ApproxInt.wf,ApproxInt.mem,leLo,leHi] at h ⊢ <;>
      first | (constructor <;> first | omega | (intro n; omega)) | (intro n; omega) | omega
  · contradiction

theorem Bounds.ofInterval_none {x : ApproxInt} :
    ofInterval x = none ↔ ¬ ∃ n, ApproxInt.mem (Int.ofNat n) x := by
  constructor
  · rintro h ⟨n,hn⟩
    rcases x with ⟨lo,hi⟩
    cases lo <;> cases hi <;> simp [ofInterval,ApproxInt.mem,leLo,leHi] at h hn <;> omega
  · intro empty
    cases h : ofInterval x with
    | none => rfl
    | some b =>
      have valid := (ofInterval_exact h).1
      apply False.elim
      refine empty ⟨b.lo,((ofInterval_exact h).2 _).mp ?_⟩
      refine ⟨Nat.le_refl _,?_⟩
      intro hi eq
      simpa [interval,ApproxInt.wf,eq] using valid

theorem Bounds.interval_mem (b : Bounds) (n : Nat) :
    ApproxInt.mem (Int.ofNat n) b.interval ↔ b.contains n := by
  rcases b with ⟨lo,hi⟩
  cases hi <;> simp [interval,ApproxInt.mem,contains,leLo,leHi]

theorem Bounds.includeIf_wf (b : Bounds) (v : Truth3) (h : b.interval.wf) :
    (b.includeIf v).interval.wf := by
  rcases b with ⟨lo,hi⟩
  cases hi <;> cases v <;> simp [includeIf,interval,exact,ApproxInt.wf] at h ⊢ <;> omega

theorem Bounds.plus_wf (a b : Bounds) (ha : a.interval.wf) (hb : b.interval.wf) :
    (a.plus b).interval.wf := by
  rcases a with ⟨x,u⟩
  rcases b with ⟨y,v⟩
  cases u <;> cases v <;> simp [plus,interval,ApproxInt.wf] at ha hb ⊢ <;> omega

theorem aggregate_wf (r : Relation α) (weight : α → Bounds)
    (ok : ∀ x ∈ r.rows, (weight x).interval.wf) :
    (r.aggregate weight).interval.wf := by
  rcases r with ⟨xs,mem,extra⟩
  induction xs with
  | nil => cases extra <;> simp [aggregate,Bounds.interval,ApproxInt.wf]
  | cons x xs ih =>
    exact Bounds.plus_wf _ _ (Bounds.includeIf_wf _ _ (ok x (by simp)))
      (ih (fun y h => ok y (by simp [h])))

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

end Relation
end LexKernel
