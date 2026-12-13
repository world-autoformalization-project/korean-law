import LexKernel.Semantics.RefEvaluator

/-!
The basis result concerns propositional conditions with the same atomic
observations on both sides. It does not eliminate attacks, rule identities,
or procedural policies. The two lower bounds fix the inputs of each atom
so that a new atom cannot silently compute the operation under examination.
-/

namespace LexKernel.Expressiveness
open Semantics

/-- Source syntax for the comparison. Constants include possible and definite errors. -/
inductive Formula where
  | constant (v : ApproxResult ApproxBool)
  | atom (a : CoreAtom)
  | neg (a : Formula)
  | both (a b : Formula)
  | either (a b : Formula)

def Formula.compile : Formula → CoreCond
  | .constant v => .cConst v
  | .atom a => .atom a
  | .neg a => a.compile.cNot
  | .both a b => a.compile.cAnd b.compile
  | .either a b => a.compile.cOr b.compile

/-- Direct semantics. Each negation flips the polarity passed to its leaves. -/
def Formula.eval (observe : Bool → CoreAtom → ApproxResult ApproxBool)
    (negative : Bool) : Formula → ApproxResult ApproxBool
  | .constant v => v
  | .atom a => observe negative a
  | .neg a => abNot (a.eval observe (!negative))
  | .both a b => abAnd (a.eval observe negative) (b.eval observe negative)
  | .either a b => abOr (a.eval observe negative) (b.eval observe negative)

/-- Equality of the whole result, including the error flag, at every WFS iterate. -/
theorem compile_correct (p : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (who : String) (positiveState negativeState : List Bool) (negative : Bool) (f : Formula) :
    evalCondPolarity p env layer who negative positiveState negativeState f.compile =
      f.eval (fun n => evalAtomPolarity p env layer who n positiveState negativeState) negative := by
  induction f generalizing negative with
  | constant _ | atom _ => rfl
  | neg a ih => simp only [Formula.compile, Formula.eval, eval_cNot, ih]
  | both a b ih₁ ih₂ => simp only [Formula.compile, Formula.eval, eval_cAnd, ih₁, ih₂]
  | either a b ih₁ ih₂ => simp only [Formula.compile, Formula.eval, eval_cOr, ih₁, ih₂]

/-- Independent fact inputs. Other observations are fixed by the empty context. -/
private def inputs (x y : Truth3) : CaseEnv where
  factVal k := .ok (if k = "x" then x else y)

def run (c : CoreCond) (x y : Truth3) (negative := false) : ApproxResult ApproxBool :=
  evalCondPolarity ⟨[], []⟩ (inputs x y) .epistemic "" negative [] [] c

def isLeaf : CoreCond → Prop
  | .nand _ _ => False
  | _ => True

/-- With the one available compound connective the bound is attained. -/
theorem conjunction_witness :
    ∃ c : CoreCond, ∀ x y, run c x y = abAnd (.ok x) (.ok y) := by
  refine ⟨CoreCond.cAnd (.atom (.fact "x")) (.atom (.fact "y")), ?_⟩
  intro x y
  unfold run
  rw [eval_cAnd]
  rfl

/-- Every leaf ignores at least one of the inputs, including constants with errors. -/
private theorem leaf_ignores_input (c : CoreCond) (h : isLeaf c) :
    run c .tTrue .tTrue = run c .tTrue .tFalse ∨
    run c .tTrue .tTrue = run c .tFalse .tTrue := by
  cases c with
  | cConst _ => exact .inl rfl
  | nand _ _ => exact False.elim h
  | atom a =>
    cases a with
    | fact k _ _ =>
      by_cases hk : k = "x"
      · subst k; exact .inl rfl
      · right; simp only [run, evalCondPolarity, evalAtomPolarity, inputs, if_neg hk]
    | slot _ _ _ _ | assessment _ | fixedJudgment _ | judgment _ | normValid _ => exact .inl rfl

/-- Zero compound connectives cannot express even conjunction of two independent facts. -/
theorem conjunction_requires_connective (c : CoreCond)
    (h : ∀ x y, run c x y = abAnd (.ok x) (.ok y)) : ¬ isLeaf c := by
  intro leaf
  rcases leaf_ignores_input c leaf with hx | hy
  · rw [h, h] at hx; contradiction
  · rw [h, h] at hy; contradiction

private theorem same (v : ApproxResult ApproxBool) : ApproxResult.infoLe ApproxBool.le v v :=
  ApproxResult.infoLe_refl (fun x => by cases x <;> rfl) v

/-- Refining an unknown fact preserves precision for every NAND tree, at either polarity. -/
theorem refine_unknown (c : CoreCond) (x y : Truth3) (negative : Bool) :
    ApproxResult.infoLe ApproxBool.le (run c .tUnknown y negative) (run c x y negative) := by
  induction c generalizing negative with
  | cConst _ => exact same _
  | atom a =>
    cases a with
    | fact k _ _ =>
      simp only [run, evalCondPolarity, evalAtomPolarity, inputs]
      split
      · exact ⟨fun h => h, fun v hv => ⟨.tUnknown, rfl, by cases v <;> rfl⟩⟩
      · exact same _
    | slot _ _ _ _ | assessment _ | fixedJudgment _ | judgment _ | normValid _ => exact same _
  | nand a b ih₁ ih₂ =>
    exact abNot_info_monotone (abAnd_info_monotone (ih₁ (!negative)) (ih₂ (!negative)))

/-- A total unknown test would change a definite true to definite false on refinement.
    The same pair of observations also rules out a truth function accepting an
    unknown exception and rejecting a proven one. -/
theorem cannot_detect_unknown (c : CoreCond) (y : Truth3) :
    ¬ (run c .tUnknown y = .ok .tTrue ∧ run c .tTrue y = .ok .tFalse) := by
  rintro ⟨hu, ht⟩
  have h := refine_unknown c .tTrue y false
  rw [hu, ht] at h
  obtain ⟨v, hv, hle⟩ := h.2 .tFalse rfl
  cases hv
  contradiction

/-- The direct source evaluator in the same two-input context. -/
def sourceRun (f : Formula) (x y : Truth3) : ApproxResult ApproxBool :=
  f.eval (fun n => evalAtomPolarity ⟨[], []⟩ (inputs x y) .epistemic "" n [] []) false

/-- No formula in the original signature defines the total characteristic
    function of unknown. Even an auxiliary fixed input y does not help. -/
theorem no_unknown_formula (y : Truth3) :
    ¬ ∃ f : Formula, ∀ x, sourceRun f x y =
      .ok (if x = .tUnknown then .tTrue else .tFalse) := by
  rintro ⟨f, hf⟩
  apply cannot_detect_unknown f.compile y
  have agree (x : Truth3) : run f.compile x y = sourceRun f x y :=
    compile_correct _ _ _ _ _ _ _ _
  rw [agree, agree, hf, hf]
  exact ⟨rfl, rfl⟩

/-- Civil pleading with a true prerequisite accepts a possibly false
    exception. This Boolean decision cannot be internalized as a definite
    truth value by a NAND condition over the same evidence. -/
theorem no_pleading_condition (y : Truth3) :
    ¬ ∃ c : CoreCond, ∀ x, run c x y =
      .ok (if canBeFalse (.ok x) then .tTrue else .tFalse) := by
  rintro ⟨c, hc⟩
  exact cannot_detect_unknown c y ⟨hc .tUnknown, hc .tTrue⟩

namespace Comparison

/-!
Compare error-free truth tables on three values with the propositional
fragment above. A complete basis must be able to *define* the characteristic
function of unknown. Making it primitive is one sufficient extension.
This operation is deliberately absent from the fixed-point evaluator.
-/

def isUnknown (v : Truth3) : Truth3 :=
  if v = .tUnknown then .tTrue else .tFalse

theorem isUnknown_not_monotone :
    ¬ (∀ x y : Truth3, x.infoLe y = true → (isUnknown x).infoLe (isUnknown y) = true) := by
  intro h
  have bad := h .tUnknown .tTrue rfl
  contradiction

theorem original_basis_incomplete (y : Truth3) :
    ¬ (∀ f : Truth3 → Truth3, ∃ a : Formula, ∀ x, sourceRun a x y = .ok (f x)) := by
  intro h
  exact no_unknown_formula y (h isUnknown)

/-- The only observations are projections. Branch selection must itself be a term. -/
inductive Term (n : Nat) where
  | input (i : Fin n)
  | constant (v : Truth3)
  | nand (a b : Term n)
  | test (a : Term n)

variable {m n : Nat}

def Term.eval (ρ : Fin n → Truth3) : Term n → Truth3
  | .input i => ρ i
  | .constant v => v
  | .nand a b => k3Not (k3And2 (a.eval ρ) (b.eval ρ))
  | .test a => isUnknown (a.eval ρ)

/-- On a definite guard this is the ordinary Boolean selector, even when
    one or both of the alternatives are unknown. -/
private def choose (guard yes no : Term n) : Term n :=
  (guard.nand yes).nand ((guard.nand (.constant .tTrue)).nand no)

private def splitThree (x : Term n) (branch : Truth3 → Term n) : Term n :=
  choose (.test x) (branch .tUnknown) (choose x (branch .tTrue) (branch .tFalse))

private theorem eval_splitThree (ρ : Fin n → Truth3) (x : Term n) (branch : Truth3 → Term n) :
    (splitThree x branch).eval ρ = (branch (x.eval ρ)).eval ρ := by
  unfold splitThree choose
  simp only [Term.eval]
  cases x.eval ρ <;> cases (branch .tTrue).eval ρ <;>
    cases (branch .tFalse).eval ρ <;> cases (branch .tUnknown).eval ρ <;> rfl

private def prepend (head : Truth3) (tail : Fin n → Truth3) : Fin (n+1) → Truth3 :=
  Fin.cases head tail

/-- Shannon expansion along the first remaining input. The table is consumed
    at construction time. No table lookup survives in the resulting syntax. -/
def tabulate : (n : Nat) → ((Fin n → Truth3) → Truth3) → (Fin n → Term m) → Term m
  | 0, f, _ => .constant (f Fin.elim0)
  | n+1, f, xs => splitThree (xs 0) fun head =>
      tabulate n (fun tail => f (prepend head tail)) (fun i => xs i.succ)

theorem tabulate_correct (ρ : Fin m → Truth3) (f : (Fin n → Truth3) → Truth3)
    (xs : Fin n → Term m) :
    (tabulate n f xs).eval ρ = f (fun i => (xs i).eval ρ) := by
  induction n with
  | zero =>
    rw [tabulate, Term.eval]
    apply congrArg f
    funext i
    exact Fin.elim0 i
  | succ n ih =>
    rw [tabulate, eval_splitThree, ih]
    apply congrArg f
    funext i
    cases i using Fin.cases <;> rfl

/-- Every finite arity, including constants at arity zero. This statement is
    about truth functions only, with no error flags or procedural effects. -/
theorem all_truth_tables (n : Nat) (f : (Fin n → Truth3) → Truth3) :
    ∃ t : Term n, ∀ ρ, t.eval ρ = f ρ :=
  ⟨tabulate n f Term.input, fun ρ => tabulate_correct ρ f Term.input⟩

end Comparison

end LexKernel.Expressiveness
