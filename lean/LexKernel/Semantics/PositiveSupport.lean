import LexKernel.Semantics.CompiledSafety
import LexKernel.Semantics.Premises

/-! Required premises evaluated at both fixed-point bounds. -/
namespace LexKernel
open Semantics

private def accepts (upper : Bool) (x : ApproxResult ApproxBool) :=
  if upper then canBeTrue x else isDefTrue x

private theorem accepts_both (upper : Bool) (a b : ApproxResult ApproxBool) :
    accepts upper (abAnd a b) = (accepts upper a && accepts upper b) := by
  cases upper
  · exact isDefTrue_abAnd a b
  · exact canBeTrue_abAnd a b

private theorem accepts_either (upper : Bool) (a b : ApproxResult ApproxBool)
    (ha : a.nonEmpty) (hb : b.nonEmpty) :
    accepts upper (abOr a b) = (accepts upper a || accepts upper b) := by
  rcases a with ⟨_|⟨_|_|_⟩,ea⟩ <;> rcases b with ⟨_|⟨_|_|_⟩,eb⟩ <;>
    cases ea <;> cases eb <;> cases upper <;>
    first | rfl | simp [ApproxResult.nonEmpty] at ha hb

/-- At either bound and in any evaluation layer, an active body has a
    matching precondition witness evaluated at that same bound, with the
    same proponent and state. Possibility alone gives only a possible
    witness. The evaluator may also contain joint argument rules. -/
theorem Program.active_requiresPositive (p : Program) (c : Case)
    (prog : CoreProgram) (l : EvalLayer) (upper : Bool)
    (pos neg : List Bool) (rule : CoreRule) (e : ConditionExpr)
    (pre : rule.pre = p.lower c l rule.proponent false e)
    (test : ConditionExpr → Bool) (required : e.requiresPositive test = true)
    (active : ruleBodyActive prog (p.environment c) l upper rule pos neg = true) :
    ∃ x ∈ e.leaves, test x = true ∧
      let result := evalCondPolarity prog (p.environment c) l rule.proponent false
        pos neg (p.lower c l rule.proponent false x)
      (if upper then canBeTrue result else isDefTrue result) = true := by
  let run := fun a => evalCondPolarity prog (p.environment c) l rule.proponent false
    pos neg (p.lower c l rule.proponent false a)
  have nonempty (a : ConditionExpr) : (run a).nonEmpty :=
    evalCondPolarity_nonEmpty prog _ (p.environment_wf c) l _ pos neg _
      (p.lower_wf c l _ false a) false
  have ok : accepts upper (run e) = true := by
    unfold ruleBodyActive at active
    rw [pre] at active
    exact ((Bool.and_eq_true _ _).mp active).1
  apply ConditionExpr.requiresPositive_sound (fun a => accepts upper (run a) = true)
    _ _ _ _ test e required ok
  · intro a b h
    have eq : run (.both a b) = abAnd (run a) (run b) := by
      simp only [run,Program.lower,eval_cAnd]
    rwa [eq,accepts_both,Bool.and_eq_true] at h
  · intro a b h
    have eq : run (.either a b) = abOr (run a) (run b) := by
      simp only [run,Program.lower,eval_cOr]
    rwa [eq,accepts_either upper _ _ (nonempty a) (nonempty b),Bool.or_eq_true] at h
  · intro ks a b h
    simp only [run,Program.lower] at h
    split at h
    · exact Or.inl h
    · exact Or.inr h
  · intro _ _ h
    exact h

/-- An exact characterization in the same split state as the caller.
    A definite finding needs a definitely failed criterion, while a merely
    possible failure supplies at most the upper bound. Neither projection
    may discard an alternative producer or a possible invalidation. -/
theorem Program.unmetRequirementFor_bounds (p : Program) (c : Case) (prog : CoreProgram)
    (env : CaseEnv) (l : EvalLayer) (who : String) (pos neg : List Bool)
    (r : StatutoryRule) (criterion : ConditionExpr)
    (key : Judgment) (owned : key ∈ r.conclusions) :
    let run := fun n e => evalCondPolarity prog env l who n pos neg (p.lower c l who n e)
    let result := run false (r.unmetRequirementFor criterion key owned)
    let valid := run false (.normValid r.id)
    let basis := run true criterion
    let finding := run true (.judgment key)
    isDefTrue result = (isDefTrue valid && (isDefFalse basis && isDefFalse finding)) ∧
    canBeTrue result = (canBeTrue valid && (canBeFalse basis && canBeFalse finding)) := by
  simp only [StatutoryRule.unmetRequirementFor,Program.lower,eval_cAnd,eval_cNot,
    Bool.not_false,isDefTrue_abAnd,canBeTrue_abAnd,isDefTrue_abNot,canBeTrue_abNot,
    and_self]

theorem Program.unmetRequirement_bounds (p : Program) (c : Case) (prog : CoreProgram)
    (env : CaseEnv) (l : EvalLayer) (who : String) (pos neg : List Bool)
    (r : StatutoryRule) (criterion : ConditionExpr) :
    let run := fun n e => evalCondPolarity prog env l who n pos neg (p.lower c l who n e)
    let result := run false (r.unmetRequirement criterion)
    let valid := run false (.normValid r.id)
    let basis := run true criterion
    let finding := run true (.judgment r.primary)
    isDefTrue result = (isDefTrue valid && (isDefFalse basis && isDefFalse finding)) ∧
    canBeTrue result = (canBeTrue valid && (canBeFalse basis && canBeFalse finding)) :=
  p.unmetRequirementFor_bounds c prog env l who pos neg r criterion r.primary (.head _)

end LexKernel
