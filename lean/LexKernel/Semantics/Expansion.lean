import LexKernel.NormativeIR.Revision
import LexKernel.Semantics.Adaptation

/-! Generate and validate all paths before selecting a date or a case. -/
namespace LexKernel

/-- Run only on authored declarations. Generated rows are never read back
    as declarations, even if their trigger and provenance seem plausible. -/
private def family (declared : List StatutoryRule) (original : StatutoryRule) :
    Except String (List StatutoryRule) := do
  if original.derivedFrom.isSome then throw s!"{original.id}: untrusted derived path"
  let changes := original.revisions
  if changes.isEmpty then return [original]
  if original.mutatis.isSome then throw s!"{original.id}: nested revision and adaptation"
  let base := {original with revisions := []}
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
    let some authority := declared.find? (·.id == change.authority)
      | throw s!"{change.id}: missing revision authority"
    let disposition ← change.consequence.install base
    let path := {disposition with
      id := change.id, derivedFrom := some base.id, references := [base.id,change.authority]
      pre := .both test (.both (change.admission.gate base.id) rest.pre)}
    unless Revision.authorized base path authority do
      throw s!"{change.id}: unauthorized revision of {base.id} by {change.authority}"
    paths := path :: paths
    rest := {rest with pre := .both (.neg test) rest.pre}
  return rest :: paths.reverse

/-- Local priority and the base's validity are installed before the linker
    checks the entire set of paths, including inactive alternatives. -/
private def expandRevisions (declared : List StatutoryRule) : Except String (List StatutoryRule) := do
  return (← declared.mapM (family declared)).flatten

/-- Only the linker creates paths. Reference to a family would silently
    copy one branch without its alternatives, so the single-clause operation
    requires an unbranched model. -/
def expandDeclarations (declared : List StatutoryRule) : Except String (List StatutoryRule) := do
  for r in declared do
    -- Protect the original path too. Removing every generated alternative
    -- must not leave a row guarded by its own inaccessible selection signal.
    for leaf in r.leaves do
      match leaf with
      | .supportedBy _ key | .judgment key =>
        if key.selectsRevision r.id then throw s!"{r.id}: authored revision gate"
      | _ => pure ()
    if let some spec := r.mutatis then
      if declared.any (fun m => m.id == spec.targetRuleId && !m.revisions.isEmpty) then
        throw s!"{r.id}: reference to a revision family"
  expandMutatis (← expandRevisions declared)

end LexKernel
