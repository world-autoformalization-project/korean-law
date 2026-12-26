import LexKernel.Semantics.Justification

/-! Admissibility of a method is distinct from evaluation of the support
    on which its application depends. No inference from silence. -/
namespace LexKernel.Semantics.StatutoryArguments
open Justification

/-- A reason for treating the marked issue as a contrast. The rule and
    the alternative are the challenge target and the warrant key. -/
structure Contrast where
  clause : String
  rationale : String
  deriving DecidableEq

/-- Require an exact contrary, not a merely incompatible obligation.
    Distinct institutional predicates have no logical opposite by name.
    Validity and nullity do not exhaust the possible states of an act. -/
private def contrary (key : Judgment) : ConditionExpr → Bool
  | .neg (.judgment original) => original.canonical == key.canonical
  | .judgment (.finding act question value) =>
    Judgment.finding act question (!value) == key.canonical
  | .judgment (.position p) =>
    (Judgment.position p.opposite).canonical == key.canonical
  | _ => false

/-- A required conjunct, not a disjunct, an exception, a negated group or
    an unselected fallback. Labels are scoped to this particular rule. -/
private def mandatory (label : String) (key : Judgment) : ConditionExpr → Bool
  | .both a b => mandatory label key a || mandatory label key b
  | .clause name body =>
    if name == label then contrary key body else mandatory label key body
  | _ => false

def Contrast.applies (x : Contrast) (r : StatutoryRule) (a : Argument)
    (source : String) (key : Judgment) : Bool :=
  source != r.id && !r.claims.contains key.canonical &&
    !isBlankString x.clause && !isBlankString x.rationale &&
    (r.leaves.filter fun | .clause k _ => k == x.clause | _ => false).length == 1 &&
    mandatory x.clause key r.pre &&
    a.premises.any (fun k => k.canonical == key.canonical)

theorem Contrast.premise {x : Contrast} {r a source key}
    (h : x.applies r a source key = true) :
    ∃ k ∈ a.premises, k.canonical = key.canonical := by
  simpa using ((Bool.and_eq_true _ _).mp h).2

/-- Excluding the applicability of a ground alone cannot establish a
    conclusion. An independent affirmative route requires its own warrant. -/
def admitsSupply (r : StatutoryRule) (op : InterpretiveOp)
    (direction : EffectDirection) : Bool :=
  allowInterpretiveOp r.regime op direction && op != .eContrario

theorem contrast_not_supply (r : StatutoryRule) (d : EffectDirection) :
    admitsSupply r .eContrario d = false := by simp [admitsSupply]

/-- The public premise and a named statutory path to the same alternative
    are both evaluated in the joint fixed point. The distinction can be
    temporal even where no enumeration has been declared. -/
def admitsChallenge (r : StatutoryRule) (a : Argument) (op : InterpretiveOp)
    (direction : EffectDirection) (basis : Option Contrast)
    (source : String) (key : Judgment) : Bool :=
  allowInterpretiveOp r.regime op direction &&
    match op, basis with
    | .eContrario, some x => r.enumeration.all allowEContrario && x.applies r a source key
    | .eContrario, none => false
    | _, x => x.isNone

theorem method_regime {r a op direction x source key}
    (ok : admitsChallenge r a op direction x source key = true) :
    allowInterpretiveOp r.regime op direction = true :=
  (Bool.and_eq_true _ _ |>.mp ok).1

theorem contrast_scope {r a direction basis source key}
    (ok : admitsChallenge r a .eContrario direction basis source key = true) :
    r.enumeration ≠ some .illustrative ∧
      ∃ x, basis = some x ∧ x.applies r a source key = true := by
  cases basis with
  | none => simp [admitsChallenge] at ok
  | some x =>
    refine ⟨?_,x,rfl,?_⟩
    · intro h
      simp [admitsChallenge, h, allowEContrario] at ok
    · simp [admitsChallenge] at ok
      exact ok.2.2

end LexKernel.Semantics.StatutoryArguments
