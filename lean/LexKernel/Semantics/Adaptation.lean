import LexKernel.Semantics.ObservationKeys

/-! Expansion and interpretation of provisions applied by reference. -/
namespace LexKernel

/-- An adapted rule cannot license an operation that either source forbids.
    Equally permissive regimes keep the invoking provision's label. -/
def InterpretationRegime.restrict (invoking model : InterpretationRegime) : InterpretationRegime :=
  match invoking, model with
  | .literalOnly, _ | _, .literalOnly => .literalOnly
  | .taxStrict, _ | _, .taxStrict => .taxStrict
  | .criminalStrict, _ | _, .criminalStrict => .criminalStrict
  | _, _ => invoking

theorem InterpretationRegime.restrict_iff (invoking model : InterpretationRegime)
    (op : InterpretiveOp) (dir : EffectDirection) :
    allowInterpretiveOp (invoking.restrict model) op dir =
      (allowInterpretiveOp invoking op dir && allowInterpretiveOp model op dir) := by
  cases invoking <;> cases model <;> cases op <;> cases dir <;> rfl

/-- Absence of a classification is not a closed list. A known illustrative
    list cannot be reclassified by silence in the other declaration. -/
def ListNature.restrict (invoking model : Option ListNature) : Option ListNature :=
  match invoking, model with
  | some .illustrative, _ | _, some .illustrative => some .illustrative
  | some .exhaustive, some .exhaustive => some .exhaustive
  | _, _ => none

theorem ListNature.restrict_iff (invoking model : Option ListNature) :
    (restrict invoking model).any allowEContrario =
      (invoking.any allowEContrario && model.any allowEContrario) := by
  rcases invoking with _|(_|_) <;> rcases model with _|(_|_) <;> rfl

/-- For a contrast warranted by an independent premise, an illustrative
    list is a veto even when the other provision is silent. -/
theorem ListNature.restrict_all (invoking model : Option ListNature) :
    (restrict invoking model).all allowEContrario =
      (invoking.all allowEContrario && model.all allowEContrario) := by
  rcases invoking with _|(_|_) <;> rcases model with _|(_|_) <;> rfl

def ConditionExpr.replaceClause (key : String) (replacement : ConditionExpr) :
    ConditionExpr → ConditionExpr
  | .both l r => .both (replaceClause key replacement l) (replaceClause key replacement r)
  | .either l r => .either (replaceClause key replacement l) (replaceClause key replacement r)
  | .neg a => .neg (replaceClause key replacement a)
  | .guarded ks a b => .guarded ks (replaceClause key replacement a) (replaceClause key replacement b)
  | .clause k b => if k == key then replacement else .clause k (replaceClause key replacement b)
  | a => a

/-- A mandatory positive premise cannot be bypassed by choosing another
    branch. Negation never establishes the presence of such a premise. -/
def ConditionExpr.requiresPositive (matchesPremise : ConditionExpr → Bool) : ConditionExpr → Bool
  | .both a b => requiresPositive matchesPremise a || requiresPositive matchesPremise b
  | .either a b | .guarded _ a b => requiresPositive matchesPremise a && requiresPositive matchesPremise b
  | .neg _ => false
  | clause@(.clause _ body) => matchesPremise clause || requiresPositive matchesPremise body
  | leaf => matchesPremise leaf

def expandMutatis (rules : List StatutoryRule) : Except String (List StatutoryRule) := do
  let mut expanded := rules
  for r in rules do
    if !r.adaptedNorms.isEmpty && r.mutatis.isNone then
      throw s!"{r.id}: norm without an adaptation"
    if r.adaptedGrantEvent.isSome && r.mutatis.isNone then
      throw s!"{r.id}: missing adaptation for dated grant"
    if let some spec := r.mutatis then
      let some target := rules.find? (·.id == spec.targetRuleId)
        | throw s!"{r.id}: unresolved reference"
      if target.mutatis.isSome || target.derivedFrom.isSome ||
          expanded.any (·.id == spec.derivedRuleId) then
        throw s!"{r.id}: cyclic, nested or duplicate reference"
      unless !isBlankString spec.replaceClause &&
          (target.leaves.filter (fun | .clause k _ => k == spec.replaceClause | _ => false)).length == 1 do
        throw s!"{r.id}: missing or ambiguous clause"
      unless ConditionExpr.requiresPositive (fun | .clause k _ => k == spec.replaceClause | _ => false) target.pre do
        throw s!"{r.id}: adaptation requires a mandatory positive clause"
      let overrideTarget ← match target.overrides,spec.newOverrideTarget with
        | [],none => pure id
        | _::_,some k => do
          unless rules.any (·.id == k) do throw s!"{r.id}: unknown adapted override target"
          pure (fun (_ : String) => k)
        | _,_ => throw s!"{r.id}: override target must correspond to an inherited edge"
      let transition := target.transition.map fun s => {s with power := r.id}
      let replacement ← match transition, r.adaptedGrantEvent with
        | some s, some k => do
          if isBlankString k then throw s!"{r.id}: empty grant event"
          pure <| ConditionExpr.guarded [k]
            (.both s.authorization (.temporal (.onOrBefore k s.event))) s.authorization
        | none, some _ => throw s!"{r.id}: dated grant requires a transition"
        | some s, none => pure s.authorization
        -- The adapting rule supplies its own activation, with its burden,
        -- exception, supporting norms and defeats. Another producer of
        -- the same public judgment cannot activate this provision.
        | none, none => pure (.supportedBy r.id r.primary)
      expanded := expanded ++ [{ target with
        id := spec.derivedRuleId, source := r.source, closedHistory := r.closedHistory
        title := r.title ++ " (준용 전개)"
        -- Borrowing a rule does not confer its rank or its power to delegate.
        rank := r.rank, delegatedFrom := r.delegatedFrom, authorizes := []
        -- Retain the invocation's commitments as assumptions of this path.
        -- The source model remains independently inspectable through derivedFrom.
        interpretiveCommitments := r.interpretiveCommitments
        regime := r.regime.restrict target.regime
        enumeration := ListNature.restrict r.enumeration target.enumeration
        derivedFrom := some target.id, transition
        transitionExpiry := none
        norms := r.adaptedNorms, adaptedNorms := []
        pre := ConditionExpr.replaceClause spec.replaceClause replacement target.pre
        references := [target.id, r.id], coupledArticleJustification := none
        overrides := target.overrides.map fun edge => {edge with target := overrideTarget edge.target} }]
  return expanded

end LexKernel
