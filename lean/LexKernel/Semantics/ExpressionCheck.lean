import LexKernel.Semantics.Completion

/-! Search only the already evaluated table. No program evaluation at a
    forbidden combination is required for the obstruction. -/
namespace LexKernel.Completion
open Semantics Truth3

abbrev Input (n : Nat) := Fin n → Truth3
variable {n : Nat}

def Refines (ρ σ : Input n) : Prop := ∀ i, (ρ i).infoLe (σ i) = true

instance (ρ σ : Input n) : Decidable (Refines ρ σ) := by
  unfold Refines
  infer_instance

/-- Retain exactly those listed worlds extending the observation. The
    worlds may be correlated, and their readings may themselves be partial. -/
def readings (worlds : List (Input n × Truth3)) (ρ : Input n) : List Truth3 :=
  (worlds.filter fun row => decide (Refines ρ row.1)).map Prod.snd

/-- Fill the undecided coordinates of the left vector from the right.
    This always extends the left. It extends both iff some vector does. -/
def combine (a b : Input n) : Input n :=
  fun i => if a i == tUnknown then b i else a i

theorem combine_left (a b : Input n) : Refines a (combine a b) := by
  intro i
  unfold combine
  cases a i <;> rfl

theorem combine_right {a b c : Input n} (ac : Refines a c) (bc : Refines b c) :
    Refines b (combine a b) := by
  intro i
  have point (x y z : Truth3) : x.infoLe z = true → y.infoLe z = true →
      y.infoLe (if x == tUnknown then y else x) = true := by
    cases x <;> cases y <;> cases z <;> decide
  exact point _ _ _ (ac i) (bc i)

def specified (ρ : Input n) : Nat :=
  ((Array.ofFn ρ).filter (· != tUnknown)).size

def cost (p : Input n × Input n) := specified p.1 + specified p.2

/-- Keep the first of equally small elements. -/
def leastBy {α : Type} (size : α → Nat) : List α → Option α
  | [] => none
  | x :: xs => match leastBy size xs with
    | none => some x
    | some y => some (if size x ≤ size y then x else y)

def table (worlds : List (Input n × Truth3)) :=
  (profiles n).map fun ρ => (ρ,agreed (readings worlds ρ))

def forcing (t : List (Input n × Option Truth3)) (v : Truth3) :=
  (t.filter (·.2 == some v)).map Prod.fst

theorem mem_forcing (worlds : List (Input n × Truth3)) (ρ : Input n) (v : Truth3) :
    ρ ∈ forcing (table worlds) v ↔ agreed (readings worlds ρ) = some v := by
  simp [forcing,table,List.mem_map,mem_profiles]

def totals (n : Nat) : List (Input n) :=
  (profiles n).filter fun z => decide (∀ i, z i ≠ tUnknown)

/-- Any common refinement has a Boolean refinement. Search below each of
    those vectors independently. Such a vector need not be an admitted row. -/
def below (xs : List (Input n)) (z : Input n) :=
  leastBy specified (xs.filter fun x => decide (Refines x z))

def candidates (worlds : List (Input n × Truth3)) : List (Input n × Input n) :=
  let t := table worlds
  let yes := forcing t tTrue
  let no := forcing t tFalse
  (totals n).filterMap fun z =>
    match below yes z, below no z with
    | some a,some b => some (a,b)
    | _,_ => none

def obstruction (worlds : List (Input n × Truth3)) : Option (Input n × Input n) :=
  leastBy cost (candidates worlds)

end LexKernel.Completion
