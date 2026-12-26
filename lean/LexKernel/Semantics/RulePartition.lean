import LexKernel.Semantics.Frame

/-! Transport a rule partition through the actual alternating evaluator.
    The two programs may have different sizes, private paths and cycle lengths. -/
namespace LexKernel.RulePartition
open Semantics

open Semantics.Frame (Bits)

/-- One coordinate of the old system is the disjunction of its new
    alternatives. Extra coordinates are allowed in the refined system. -/
structure Projection where
  blocks : List (List Nat)
  deriving Repr, DecidableEq

namespace Projection
variable (p : Projection) (a b : Frame)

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

theorem sound (ok : p.check a b = true) : p.matchesResult a.eval b.eval :=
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
