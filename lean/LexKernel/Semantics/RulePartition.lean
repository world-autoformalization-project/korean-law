import LexKernel.Semantics.KernelTheorems

/-! Transport a rule partition through the actual alternating evaluator.
    The two programs may have different sizes, private paths and cycle lengths. -/
namespace LexKernel.RulePartition
open Semantics

abbrev Bits := List Bool
abbrev Bounds := Bits × Bits

structure Evaluation where
  program : CoreProgram
  env : CaseEnv
  layer : EvalLayer
  programWF : program.wf
  envWF : env.wf

namespace Evaluation
variable (s : Evaluation)

def size := s.program.rules.length + s.program.judgments.length
def step := stepProgram s.program s.env s.layer
def close (upper : Bool) (neg : Bits) := computeLfp s.size (fun x => s.step upper x neg)
def initial : Bounds := (allFalse s.size,allTrue s.size)
def advance (b : Bounds) : Bounds := (s.close false b.2, s.close true b.1)
def result := refEvalProgram s.program s.env s.layer
def bounds : Bounds := (s.result.lower,s.result.upper)

private def times {α : Type} (f : α → α) : Nat → α → α
  | 0,x => x
  | n+1,x => times f n (f x)

private theorem fixed {α : Type} (f : α → α) (x : α) (h : f x = x) (n : Nat) :
    times f n x = x := by
  induction n <;> simp [times, h, *]

private theorem extend {α : Type} (f : α → α) (x : α) (n m : Nat)
    (h : f (times f n x) = times f n x) :
    times f (m+n) x = times f n x := by
  induction n generalizing x with
  | zero => exact fixed f x h m
  | succ n ih => exact ih (f x) h

private theorem inner (f : Bits → Bits) (n : Nat) (x : Bits) :
    lfpLoop f n x = times f n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [lfpLoop,times]
    split
    · rename_i h
      have he := eq_of_beq h
      rw [he,fixed _ _ he]
    · exact ih _

private theorem outer (n : Nat) (x : Bounds) :
    refWfsLoop s.program s.env s.layer n x.1 x.2 = times s.advance n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [refWfsLoop,times]
    split
    · rename_i h
      have e : s.advance x = x := Prod.ext (eq_of_beq (Bool.and_eq_true _ _ |>.mp h).1)
        (eq_of_beq (Bool.and_eq_true _ _ |>.mp h).2)
      rw [e,fixed _ _ e]
    · exact ih (s.advance x)

private theorem inner_synced (u : Bool) (y : Bits) (hy : y.length = s.size) (extra : Nat) :
    times (fun x => s.step u x y) (extra+s.size) s.initial.1 = s.close u y := by
  let f := fun x => s.step u x y
  have spec := computeLfp_spec s.size f
    (fun x => length_stepProgram _ _ _ _ _ _)
    (fun _ _ len le => stepProgram_mono _ s.programWF _ s.envWF _ _ len hy le (stateLe_refl _ _))
  have h : s.close u y = times f s.size s.initial.1 := inner f s.size _
  rw [extend,h]
  change f (times f s.size s.initial.1) = times f s.size s.initial.1
  rw [← h]
  exact spec.2.1

private theorem outer_synced (extra : Nat) :
    times s.advance (extra+(s.size+1)) s.initial = s.bounds := by
  have spec := aft_wfs_converges_and_consistent _ s.programWF _ s.envWF s.layer
  have h : s.bounds = times s.advance (s.size+1) s.initial := s.outer (s.size+1) s.initial
  have e : s.advance s.bounds = s.bounds :=
    Prod.ext spec.2.2.2.1.symm spec.2.2.2.2.1.symm
  rw [extend,h]
  rw [← h,e]

private theorem related {α : Type} (r : α → α → Prop) (f g : α → α)
    (preserves : ∀ x y, r x y → r (f x) (g y)) (n : Nat)
    {x y : α} (h : r x y) : r (times f n x) (times g n y) := by
  induction n generalizing x y with
  | zero => exact h
  | succ n ih => exact ih (preserves _ _ h)

end Evaluation

/-- A single relational obligation for every input to a consequence step.
    An unrelated internal bit does not need to be observable. -/
structure Simulation (a b : Evaluation) (R : Bits → Bits → Prop) : Prop where
  start : R a.initial.1 b.initial.1
  finish : R a.initial.2 b.initial.2
  shape : ∀ {x y}, R x y → x.length = a.size ∧ y.length = b.size
  step : ∀ u {x y m n}, R x y → R m n → R (a.step u x m) (b.step u y n)

namespace Simulation
open Evaluation
variable {a b : Evaluation} {R : Bits → Bits → Prop} (h : Simulation a b R)
include h
theorem close (u : Bool) {x y : Bits} (hxy : R x y) :
    R (a.close u x) (b.close u y) := by
  have sync := related R (fun z => a.step u z x) (fun z => b.step u z y)
    (fun _ _ hp => h.step u hp hxy) (b.size + a.size) h.start
  rw [a.inner_synced u x (h.shape hxy).1, Nat.add_comm, b.inner_synced u y (h.shape hxy).2] at sync
  exact sync

/-- Different rule counts change both iteration budgets. Padding both
    loops up to a common bound is justified by the kernel fixed points. -/
theorem transport : R a.result.lower b.result.lower ∧ R a.result.upper b.result.upper := by
  let S := fun (x y : Bounds) => R x.1 y.1 ∧ R x.2 y.2
  have sync := related S a.advance b.advance
    (fun _ _ hp => ⟨h.close false hp.2,h.close true hp.1⟩)
    ((b.size+1)+(a.size+1)) (x := a.initial) (y := b.initial) ⟨h.start,h.finish⟩
  rw [a.outer_synced, Nat.add_comm (b.size+1), b.outer_synced] at sync
  exact sync

/-- A sequence of independently checked refactorings can be composed. -/
theorem compose {c : Evaluation} {S : Bits → Bits → Prop} (k : Simulation b c S) :
    Simulation a c (fun x z => ∃ y, R x y ∧ S y z) where
  start := ⟨_,h.start,k.start⟩
  finish := ⟨_,h.finish,k.finish⟩
  shape := by
    rintro _ _ ⟨_,x,y⟩
    exact ⟨(h.shape x).1,(k.shape y).2⟩
  step := by
    rintro u _ _ _ _ ⟨_,x,y⟩ ⟨_,w,z⟩
    exact ⟨_,h.step u x w,k.step u y z⟩

end Simulation

/-- One coordinate of the old system is the disjunction of its new
    alternatives. Extra coordinates are allowed in the refined system. -/
structure Projection where
  blocks : List (List Nat)
  deriving Repr, DecidableEq

namespace Projection
variable (p : Projection) (a b : Evaluation)

def read (bits : Bits) : Bits :=
  p.blocks.map fun js => js.any (getBool bits ·)

def relates (x y : Bits) : Prop := x = p.read y ∧ x.length = a.size ∧ y.length = b.size

def matchesResult (x y : RefEvalResult) : Prop :=
  x.lower = p.read y.lower ∧ x.upper = p.read y.upper

theorem truth {i : Nat} {js : List Nat} {x y : RefEvalResult}
    (h : p.matchesResult x y) (atIndex : p.blocks[i]? = some js) :
    x.ruleTruth i =
      match js.any (getBool y.lower ·), js.any (getBool y.upper ·) with
      | true,true => Truth3.tTrue
      | false,false => .tFalse
      | _,_ => .tUnknown := by
  have pick (s : Bits) : getBool (p.read s) i = js.any (getBool s ·) := by
    have eq : (p.read s)[i]? = some (js.any (getBool s ·)) := by
      simp [read,atIndex]
    clear atIndex
    generalize p.read s = xs at *
    induction xs generalizing i with
    | nil => simp at eq
    | cons b bs ih =>
      cases i with
      | zero => simpa [getBool] using eq
      | succ i => exact ih (by simpa using eq)
  unfold RefEvalResult.ruleTruth
  rw [h.1,h.2,pick,pick]
  cases js.any (getBool y.lower ·) <;> cases js.any (getBool y.upper ·) <;> rfl

/-- Depth-first enumeration with short-circuiting. No table of all state
    pairs is allocated. Use on small components or supply a proof directly. -/
private def every : Nat → (Bits → Bool) → Bool
  | 0,f => f []
  | n+1,f => every n (fun xs => f (false::xs)) && every n (fun xs => f (true::xs))

private theorem every_iff (n : Nat) (f : Bits → Bool) :
    every n f = true ↔ ∀ xs, xs.length = n → f xs = true := by
  induction n generalizing f with
  | zero => simp [every]
  | succ n ih =>
    rw [every,Bool.and_eq_true,ih,ih]
    constructor
    · rintro ⟨a,b⟩ (_|⟨v,xs⟩) len
      · simp at len
      cases v
      · exact a xs (Nat.succ.inj len)
      · exact b xs (Nat.succ.inj len)
    · exact fun h => ⟨fun xs l => h _ (by simp [l]),fun xs l => h _ (by simp [l])⟩

def commutes (u : Bool) (x y : Bits) : Bool :=
  a.step u (p.read x) (p.read y) == p.read (b.step u x y)

def check : Bool :=
  a.initial.1 == p.read b.initial.1 && a.initial.2 == p.read b.initial.2 &&
  every b.size fun x => every b.size fun y =>
    p.commutes a b false x y && p.commutes a b true x y

theorem simulation (ok : p.check a b = true) : Simulation a b (p.relates a b) := by
  simp only [check,Bool.and_eq_true,beq_iff_eq,every_iff] at ok
  refine ⟨⟨ok.1.1,length_mkBoolList _ _,length_mkBoolList _ _⟩,
    ⟨ok.1.2,length_mkBoolList _ _,length_mkBoolList _ _⟩,fun h => h.2,?_⟩
  rintro u _ x _ y ⟨rfl,_,hx⟩ ⟨rfl,_,hy⟩
  have h := ok.2 x hx y hy
  refine ⟨?_,length_stepProgram _ _ _ _ _ _,length_stepProgram _ _ _ _ _ _⟩
  cases u
  · exact eq_of_beq h.1
  · exact eq_of_beq h.2

/-- Failure refutes this particular one-step property. It does not refute
    equality of final outcomes on the reachable part of the lattice. -/
theorem check_iff : p.check a b = true ↔ Simulation a b (p.relates a b) := by
  refine ⟨p.simulation a b,fun h => ?_⟩
  have len : p.blocks.length = a.size := by
    have ha := h.start.2.1
    rw [h.start.1] at ha
    simpa [read] using ha
  have related (x : Bits) (hx : x.length = b.size) :
      p.relates a b (p.read x) x := ⟨rfl,by simp [read,len],hx⟩
  simp only [check,Bool.and_eq_true,beq_iff_eq,every_iff]
  refine ⟨⟨h.start.1,h.finish.1⟩,fun x hx y hy => ?_⟩
  have one (u : Bool) : p.commutes a b u x y = true :=
    beq_iff_eq.mpr (h.step u (related x hx) (related y hy)).1
  exact ⟨one false,one true⟩

theorem sound (ok : p.check a b = true) : p.matchesResult a.result b.result :=
  let t := (p.simulation a b ok).transport
  ⟨t.1.1,t.2.1⟩

end Projection
/-- Splitting a disjunctive premise leaves its exception under the same
    burden, even for civil closure. An erroneous branch requires a separate
    check because an error in one disjunct may affect the whole expression. -/
theorem split_body (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) (u : Bool)
    (r : CoreRule) (a b : CoreCond) (x y : Bits) (v w : Truth3)
    (ha : evalCondPolarity p e l r.proponent false x y a = .ok v)
    (hb : evalCondPolarity p e l r.proponent false x y b = .ok w) :
    ruleBodyActive p e l u {r with pre := a.cOr b} x y =
      (ruleBodyActive p e l u {r with pre := a} x y ||
        ruleBodyActive p e l u {r with pre := b} x y) := by
  have distribute (z : Bool) :
      ((if u then canBeTrue (abOr (.ok v) (.ok w)) else isDefTrue (abOr (.ok v) (.ok w))) && z) =
      (((if u then canBeTrue (.ok v) else isDefTrue (.ok v)) && z) ||
       ((if u then canBeTrue (.ok w) else isDefTrue (.ok w)) && z)) := by
    cases u <;> cases v <;> cases w <;> cases z <;> rfl
  simp only [ruleBodyActive,eval_cOr,ha,hb]
  exact distribute _

end LexKernel.RulePartition
