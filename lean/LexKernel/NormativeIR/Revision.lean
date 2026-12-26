import LexKernel.NormativeIR.Rule

namespace LexKernel

deriving instance DecidableEq for Source

private def revisionPredicate := "@revision/selected"

/-- The authority declares that this change applies. Merely holding a
    power to make the change does not establish this proposition. -/
def Judgment.revision (base path : String) : Judgment :=
  .institution revisionPredicate [base,path]

/-- A selection signal is scoped to its own rule family. -/
def Judgment.selectsRevision (key : Judgment) (base : String) : Bool :=
  match key with
  | .institution _ [_,path] => key == .revision base path
  | _ => false

/-- An active defeater of the base cannot use that same route to change
    the base. A registered judgment must describe this specific alternative. -/
def Revision.authorized (base path authority : StatutoryRule) : Bool :=
  base.id != authority.id && path.id != authority.id && authority.derivedFrom.isNone &&
  decide (authority.rank.atLeast base.rank) &&
  authority.conclusions.contains (.revision base.id path.id) &&
  !authority.overrides.any (fun e => e.target == base.id || e.target == path.id)

theorem Revision.grant {base path authority : StatutoryRule}
    (h : authorized base path authority = true) :
    authority.rank.atLeast base.rank ∧
      Judgment.revision base.id path.id ∈ authority.conclusions := by
  simp [authorized] at h
  exact ⟨h.1.1.2,h.1.2⟩

/-- An independent exclusion limits admission. It has no evidential force
    as counterproof of a presumed conclusion. -/
def AdmissionChange.gate (a : AdmissionChange) (base : String) : ConditionExpr :=
  let valid := ConditionExpr.normValid base
  let required := (a.required.map (ConditionExpr.both valid)).getD valid
  (a.exception.map (fun b => .both required (.neg b))).getD required

def ConsequenceChange.install (patch : ConsequenceChange) (base : StatutoryRule) :
    Except String StatutoryRule := do
  match patch with
  | .amend amounts =>
    let keys := amounts.map Prod.fst
    unless keys.eraseDups == keys && keys.all (fun k => (base.outputs.lookup k).isSome) do
      throw "unknown or duplicate output"
    let outputs := base.outputs.map fun (k,v) => (k,(amounts.lookup k).getD v)
    return base.replaceOutcome {base.toRuleOutcome with outputs} base.exc
  | .replace fresh exception =>
    return base.replaceOutcome fresh exception

theorem ConsequenceChange.install_replace (base : StatutoryRule)
    (fresh : RuleOutcome) (exception : Option ConditionExpr) :
    (ConsequenceChange.replace fresh exception).install base =
      .ok (base.replaceOutcome fresh exception) := rfl

theorem ConsequenceChange.amend_clauses {base path : StatutoryRule} {amounts : List (String × Money)}
    (h : (ConsequenceChange.amend amounts).install base = .ok path) :
    path.requiredClauses = base.requiredClauses := by
  simp [install] at h
  split at h
  · injection h with eq
    subst path
    rfl
  · contradiction

theorem ConsequenceChange.amend_same {base path : StatutoryRule} {amounts : List (String × Money)}
    (h : (ConsequenceChange.amend amounts).install base = .ok path) :
    path.primary = base.primary ∧ path.additional = base.additional ∧
    path.attribution = base.attribution ∧ path.exc = base.exc := by
  simp [install] at h
  split at h
  · injection h with eq
    subst path
    exact ⟨rfl,rfl,rfl,rfl⟩
  · contradiction

end LexKernel
