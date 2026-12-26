import LexKernel.Semantics.CheckedResult
import LexKernel.Semantics.Completion
import LexKernel.Semantics.UnstipulatedProgram
import LexKernel.Semantics.CompiledSafety
import LexKernel.Semantics.Composition
import LexKernel.Semantics.ProgramFrame

/-!
Recursive judgment links share one well-founded model. Monetary and historical
links use checked return edges over the existing two-stage interpreter.
-/
namespace LexKernel.CyclicComposition
open Semantics

/-- Judgment recursion can cross any number of package boundaries. Keep
    source selection, path allocation, validation and lowering global. -/
structure Joint (packages : List StatutePackage) (raw : Case)
    extends UnstipulatedProgram packages raw where
  ordinary : program.editions.all (fun r => r.transition.isNone && r.premiseDate.isNone) = true

def link (packages : List StatutePackage) (raw : Case) : Except String (Joint packages raw) := do
  let s ← selectUnstipulated packages raw
  let reserved := fun (k : String) => k.startsWith "@stage/" || k.startsWith "@cycle/"
  if s.program.editions.any (Composition.invalidChannel reserved []) then throw "unlinked channel"
  if hh : s.program.editions.all (fun r => r.transition.isNone && r.premiseDate.isNone) then
    return ⟨s,hh⟩
  else throw "historical acts require the history evaluator"

namespace Joint
variable {packages : List StatutePackage} {raw : Case} (j : Joint packages raw)

def decision := j.program.historyDecision raw

def operative := j.program.operativeFrame raw

theorem closure_eq : j.decision.closure = j.operative.eval := j.program.closure_eq raw

theorem closure_sound {r : RefEvalResult} (h : j.operative.Stable r) :
    stateLe j.operative.size j.decision.closure.lower r.lower ∧
    stateLe j.operative.size r.upper j.decision.closure.upper := by
  rw [j.closure_eq]
  exact j.operative.encloses h

end Joint

namespace Feedback
variable (f : Feedback) (c : Case)

/-- Information grows pointwise, never by flipping a definite decision. -/
def Below {n : Nat} (x y : Fin n → Truth3) : Prop := ∀ i, (x i).infoLe (y i) = true
instance {n : Nat} (x y : Fin n → Truth3) : Decidable (Below x y) := by
  unfold Below
  infer_instance

theorem Below.antisymm {n : Nat} {x y : Fin n → Truth3}
    (xy : Below x y) (yx : Below y x) : x = y := by
  funext i
  have h1 := xy i
  have h2 := yx i
  cases hx : x i <;> cases hy : y i <;> simp [hx,hy,Truth3.infoLe] at h1 h2 ⊢

/-- A finite derivation from unknown inputs. Every step is checked against
    every refinement of its premises, including non-fixed assignments. -/
inductive Grounded : f.Values → Prop where
  | start : Grounded (fun _ => .tUnknown)
  | step {x y} (prior : Grounded x) (computed : f.trial c x = .ok y)
      (safe : ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t) : Grounded y

structure Solution where
  value : f.Values
  grounded : f.Grounded c value
  fixed : f.trial c value = .ok value
  invariant : ∀ z, Below value z → ∃ t, f.trial c z = .ok t ∧ Below value t

namespace Solution
variable {f : Feedback} {c : Case} (s : Solution f c)

theorem least (x : f.Values) (h : f.trial c x = .ok x) : Below s.value x := by
  suffices ∀ y, f.Grounded c y → Below y x from this _ s.grounded
  intro y hy
  induction hy with
  | start => exact fun _ => rfl
  | step _ _ safe ih =>
    obtain ⟨z,hz,sub⟩ := safe _ ih
    rw [h] at hz
    cases hz
    exact sub

theorem unique (i : Fin f.sources.length) (d : s.value i ≠ .tUnknown)
    (x : f.Values) (h : f.trial c x = .ok x) : x i = s.value i := by
  have hl := s.least x h i
  cases hs : s.value i <;> cases hx : x i <;> simp [hs,hx,Truth3.infoLe] at d hl ⊢

theorem ambiguous (i : Fin f.sources.length) {x y : f.Values}
    (hx : f.trial c x = .ok x) (hy : f.trial c y = .ok y) (hne : x i ≠ y i) :
    s.value i = .tUnknown := by
  by_cases h : s.value i = .tUnknown
  · exact h
  · exact False.elim (hne ((s.unique i h x hx).trans (s.unique i h y hy).symm))

end Solution

private abbrev Row (f : Feedback) := f.Values × Except String f.Values

private def compatible (x y : f.Values) (r : f.Row) : Bool :=
  if Below x r.1 then
    match r.2 with
    | .ok z => decide (Below y z)
    | .error _ => false
  else true

private def unknowns : {n : Nat} → (Fin n → Truth3) → Nat
  | 0, _ => 0
  | _+1, x => unknowns (fun i => x i.succ) + if x 0 == .tUnknown then 1 else 0

private theorem initial_size (n : Nat) :
    unknowns (n := n) (fun _ => .tUnknown) = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [unknowns,ih]; rfl

private theorem progress {n : Nat} {x y : Fin n → Truth3} (h : Below x y) :
    unknowns y < unknowns x ∨ ∀ i, x i = y i := by
  induction n with
  | zero => exact .inr fun i => Fin.elim0 i
  | succ n ih =>
    have tail := ih (x := fun i => x i.succ) (y := fun i => y i.succ) (fun i => h i.succ)
    have hd := h 0
    simp only [unknowns,Fin.forall_fin_succ]
    rcases tail with ht | ht
    · left
      cases hx : x 0 <;> cases hy : y 0 <;> simp [hx,hy,Truth3.infoLe] at hd ⊢ <;> omega
    · by_cases eq : x 0 = y 0
      · exact .inr ⟨eq,ht⟩
      left
      have eqTail : (fun i : Fin n => x i.succ) = fun i => y i.succ := funext ht
      rw [eqTail]
      cases hx : x 0 <;> cases hy : y 0 <;> simp [hx,hy,Truth3.infoLe] at hd eq ⊢

/-- A successful trial and any more precise input have compatible outputs.
    A failure on a refinement of a successful trial is not admissible. -/
def Monotone : Prop :=
  ∀ x y, f.trial c x = .ok y → ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t

private def search (verify : f.Values → f.Values → Bool)
    (sound : ∀ x y, f.trial c x = .ok y → verify x y = true →
      ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t) :
    (fuel : Nat) → (x : f.Values) → f.Grounded c x → unknowns x < fuel → Except String (f.Solution c)
  | 0, _, _, h => False.elim (Nat.not_lt_zero _ h)
  | fuel+1, x, hx, bound => do
    let y ← certifyResult (f.trial c x)
    if h : verify x y.val then
      have safe := sound x y.val y.property h
      if eq : ∀ i, x i = y.val i then
        return ⟨x,hx,y.property.trans (congrArg Except.ok (funext eq).symm),
          by rw [← funext eq] at safe; exact safe⟩
      else if grows : Below x y.val then
        have lt := (progress grows).resolve_right eq
        search verify sound fuel y.val (.step hx y.property safe) (by omega)
      else throw "feedback lost information"
    else throw "unsafe feedback refinement"

/-- The caller budgets the number of assignments before any enumeration.
    At most n strict increases can occur along a chain in K₃ⁿ. -/
def solve (maxAssignments : Nat := 729) : Except String (f.Solution c) := do
  let n := f.sources.length
  if n > maxAssignments || 3^n > maxAssignments then throw "feedback assignment budget"
  let rows := (Completion.profiles n).map fun x => (x,f.trial c x)
  have full : ∀ x, (x,f.trial c x) ∈ rows :=
    fun x => List.mem_map.mpr ⟨x,Completion.mem_profiles x,rfl⟩
  let verify := fun x y => rows.all (f.compatible x y)
  have sound : ∀ x y, f.trial c x = .ok y → verify x y = true →
      ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t := by
    intro x y _ h z hz
    have a := List.all_eq_true.mp h _ (full z)
    simp only [compatible, hz, ↓reduceIte] at a
    cases he : f.trial c z with
    | error e => simp [he] at a
    | ok t => exact ⟨t,rfl,by simpa [he] using a⟩
  search f c verify sound (n+1) (fun _ => .tUnknown) .start (by rw [initial_size]; exact Nat.lt_succ_self _)

/-- No assignment table is built when Lean has already verified monotonicity
    for this exact transfer plan and record. At most n + 1 trials are needed.
    This certificate is erased at runtime and cannot come from case data. -/
def solveMonotone (proof : f.Monotone c) : Except String (f.Solution c) :=
  search f c (fun _ _ => true) (fun x y hy _ => proof x y hy)
    (f.sources.length+1) (fun _ => .tUnknown) .start (by rw [initial_size]; exact Nat.lt_succ_self _)

/-- The proof includes definedness. Ignoring a shared cap, an indirect
    edge or a failure on a refinement is not licensed by a dependency list. -/
abbrev Index (f : Feedback) := Fin f.sources.length

def Local (reads : f.Index → List f.Index) : Prop :=
  ∀ i x y, f.trial c x = .ok y → ∀ z, (∀ j ∈ reads i, x j = z j) →
    ∃ t, f.trial c z = .ok t ∧ t i = y i

private def indicesOf : (n : Nat) → List (Fin n)
  | 0 => []
  | n+1 => 0 :: (indicesOf n).map Fin.succ

private theorem indexed {n : Nat} (i : Fin n) : i ∈ indicesOf n := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
    cases i using Fin.cases with
    | zero => simp [indicesOf]
    | succ i => exact List.mem_cons_of_mem _ (List.mem_map_of_mem Fin.succ (ih i))

private def embed : (js : List f.Index) → (Fin js.length → Truth3) → f.Values
  | [], _ => fun _ => .tUnknown
  | k::ks, v => fun i => if k = i then v ⟨0,by simp⟩ else embed ks (fun j => v j.succ) i

private def localRows (js : List f.Index) : List f.Row :=
  (Completion.profiles js.length).map fun v =>
    let x := f.embed js v
    (x,f.trial c x)

private theorem covers (js : List f.Index) (z : f.Values) :
    ∃ x, (x,f.trial c x) ∈ f.localRows c js ∧ ∀ j ∈ js, x j = z j := by
  let v := fun i => z (js.get i)
  refine ⟨f.embed js v,List.mem_map.mpr ⟨v,Completion.mem_profiles v,rfl⟩,?_⟩
  intro j hj
  dsimp [v]
  induction js with
  | nil => contradiction
  | cons k ks ih =>
    by_cases eq : k = j
    · simp [embed,eq]
    · simp only [embed,eq,↓reduceIte]
      exact ih ((List.mem_cons.mp hj).resolve_left (Ne.symm eq))

private def consistent (i : f.Index) (js : List f.Index) (x y : f.Values) (r : f.Row) : Bool :=
  if js.all fun j => (x j).infoLe (r.1 j) then
    match r.2 with
    | .ok t => (y i).infoLe (t i)
    | .error _ => false
  else true

/-- One cached table per output. The budget counts the sum of the sizes
    before allocating any table. The same least-solution proof is reused. -/
def solveLocal (reads : f.Index → List f.Index) (proof : f.Local c reads)
    (maxAssignments : Nat := 729) : Except String (f.Solution c) := do
  let indices := indicesOf f.sources.length
  if indices.any (fun i => (reads i).length > maxAssignments) ||
      (indices.map fun i => 3^(reads i).length).sum > maxAssignments then
    throw "feedback assignment budget"
  let tables := indices.map fun i => (i,f.localRows c (reads i))
  let verify := fun x y => tables.all fun r => r.2.all (f.consistent r.1 (reads r.1) x y)
  have sound : ∀ x y, f.trial c x = .ok y → verify x y = true →
      ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t := by
    intro x y h pass z hz
    have per : ∀ i, ∃ t, f.trial c z = .ok t ∧ (y i).infoLe (t i) = true := by
      intro i
      obtain ⟨a,ha,same⟩ := f.covers c (reads i) z
      have hi : (i,f.localRows c (reads i)) ∈ tables :=
        List.mem_map.mpr ⟨i, indexed i,rfl⟩
      have ok := List.all_eq_true.mp (List.all_eq_true.mp pass _ hi) _ ha
      have sub : ((reads i).all fun j => (x j).infoLe (a j)) = true :=
        List.all_eq_true.mpr fun j hj => by rw [same j hj]; exact hz j
      simp only [consistent, sub, ↓reduceIte] at ok
      cases he : f.trial c a with
      | error e => simp [he] at ok
      | ok b =>
        obtain ⟨t,ht,e⟩ := proof i a b he z same
        exact ⟨t,ht,by rw [e]; simpa [he] using ok⟩
    by_cases hn : f.sources.length = 0
    · have ez : z = x := funext fun i => Fin.elim0 (Fin.cast hn i)
      exact ⟨y,by rw [ez,h],fun i => Fin.elim0 (Fin.cast hn i)⟩
    obtain ⟨t,ht,_⟩ := per ⟨0,by omega⟩
    refine ⟨t,ht,?_⟩
    intro i
    obtain ⟨u,hu,le⟩ := per i
    rw [ht] at hu
    cases hu
    exact le
  search f c verify sound (f.sources.length+1) (fun _ => .tUnknown) .start
    (by rw [initial_size]; exact Nat.lt_succ_self _)

/-- Includes agreement of the table and proof-directed solvers when both
    succeed. The default budget is still enforced by solve. -/
theorem Solution.agree {f : Feedback} {c : Case} (a b : f.Solution c) : a.value = b.value :=
  Below.antisymm (a.least _ b.fixed) (b.least _ a.fixed)

end Feedback

end LexKernel.CyclicComposition
