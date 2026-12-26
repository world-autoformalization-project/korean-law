import LexKernel.NormativeIR.Rule

namespace LexKernel

deriving instance DecidableEq for Source

/-- Changes to a named condition are evaluated inside the same fixed point. -/
structure AdmissionChange where
  required : Option ConditionExpr := none
  exception : Option ConditionExpr := none

/-- A typed replacement is explicit about which outputs survive. -/
structure ConsequenceChange where
  primary : Option Judgment := none
  outputs : List (String × Money) := []
  additional : Option (List Judgment) := none

structure Revision where
  id : String
  authority : String
  /-- Local order among this rule's alternatives. Larger values come first. -/
  priority : Nat
  admission : AdmissionChange := {}
  consequence : ConsequenceChange := {}

private def revisionPredicate := "@revision/selected"

/-- The authority declares that this change applies. Merely holding a
    power to make the change does not establish this proposition. -/
def Judgment.revision (base path : String) : Judgment :=
  .institution revisionPredicate [base,path]

/-- The order is explicitly scoped to one base. The compiler checks the
    actual authority of every alternative before selecting any edition. -/
def revisions (base : StatutoryRule) (changes : List Revision) : Except String (List StatutoryRule) := do
  let ids := base.id :: changes.map (·.id)
  unless ids.eraseDups == ids && !ids.any isBlankString do throw "ambiguous revision path"
  let priorities := changes.map (·.priority)
  unless priorities.eraseDups == priorities do throw "ambiguous revision priority"
  let mut rest := base
  let mut paths := []
  for change in changes.mergeSort (·.priority > ·.priority) do
    if ids.contains change.authority || isBlankString change.authority then
      throw "missing or circular revision authority"
    let test := ConditionExpr.supportedBy change.authority (.revision base.id change.id)
    let valid := ConditionExpr.normValid base.id
    let required := (change.admission.required.map (ConditionExpr.both valid)).getD valid
    let patch := change.consequence
    let keys := patch.outputs.map Prod.fst
    unless keys.eraseDups == keys && keys.all (fun k => (base.outputs.lookup k).isSome) do
      throw "unknown or duplicate output"
    let outputs := base.outputs.map fun (k,v) => (k,(patch.outputs.lookup k).getD v)
    let exc := match base.exc, change.admission.exception with
      | some a, some b => some (.either a b)
      | a, none => a
      | none, b => b
    let path := { base with
      id := change.id, derivedFrom := some base.id, references := [base.id,change.authority]
      norms := [], adaptedNorms := [], authorizes := []
      pre := .both test (.both required rest.pre), exc
      primary := patch.primary.getD base.primary
      outputs, additional := patch.additional.getD base.additional }
    paths := path :: paths
    rest := {rest with pre := .both (.neg test) rest.pre}
  return rest :: paths.reverse

/-- An active defeater of the base cannot use that same route to change
    the base. A registered judgment must describe this specific alternative. -/
def Revision.authorized (base path authority : StatutoryRule) : Bool :=
  base.id != authority.id && path.id != authority.id && authority.derivedFrom.isNone &&
  decide (base.rank.level ≤ authority.rank.level) &&
  authority.conclusions.contains (.revision base.id path.id) &&
  !authority.overrides.any (fun e => e.target == base.id || e.target == path.id)

theorem Revision.grant {base path authority : StatutoryRule}
    (h : authorized base path authority = true) :
    base.rank.level ≤ authority.rank.level ∧
      Judgment.revision base.id path.id ∈ authority.conclusions := by
  simp [authorized] at h
  exact ⟨h.1.1.2,h.1.2⟩

/-- The base is blocked by all selected changes. A change is blocked only
    by earlier alternatives. The latest block appears outermost. -/
private def revisionBlocks (base : String) : ConditionExpr → List (String × String)
  | .both (.neg (.supportedBy a (.institution pred [b,p]))) rest =>
    if pred == revisionPredicate && b == base then (a,p) :: revisionBlocks base rest else []
  | _ => []

/-- Check authored alternatives before adding any mutatis paths. Both
    products of expansion use derivedFrom, with different legal grounds. -/
def checkRevisions (rules : List StatutoryRule) : Except String Unit := do
  for path in rules do
    for (a,p) in revisionBlocks path.id path.pre do
      unless rules.any (fun r =>
          r.id == p && r.derivedFrom == some path.id && r.references == [path.id,a]) do
        throw s!"{path.id}: missing revision alternative {p}"
    let some parent := path.derivedFrom | continue
    let [origin,producer] := path.references | throw s!"{path.id}: missing revision references"
    let some base := rules.find? (·.id == parent) | throw s!"{path.id}: missing revision base"
    let some authority := rules.find? (·.id == producer)
      | throw s!"{path.id}: missing revision authority"
    unless origin == parent && base.derivedFrom.isNone && base.mutatis.isNone &&
        path.mutatis.isNone && path.rank == base.rank && path.delegatedFrom == base.delegatedFrom &&
        path.authorizes.isEmpty && path.source == base.source && path.anchor == base.anchor &&
        path.exerciseAt == base.exerciseAt && path.establishedAt == base.establishedAt &&
        path.closedHistory == base.closedHistory do
      throw s!"{path.id}: inconsistent revision origin"
    unless Revision.authorized base path authority do
      throw s!"{path.id}: unauthorized revision of {base.id} by {producer}"
    let .both (.supportedBy witness key) (.both required rest) := path.pre
      | throw s!"{path.id}: missing revision premise"
    let valid := match required with
      | .normValid id | .both (.normValid id) _ => id == parent
      | _ => false
    unless witness == producer && key == .revision parent path.id && valid do
      throw s!"{path.id}: inconsistent revision trigger"
    let _ :: prior := (revisionBlocks parent base.pre).dropWhile (· != (producer,path.id))
      | throw s!"{path.id}: missing revision guard"
    unless revisionBlocks parent rest == prior do throw s!"{path.id}: inconsistent revision order"

end LexKernel
