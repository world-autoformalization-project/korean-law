import LexKernel.NormativeIR.Rule

namespace LexKernel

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
  authority : StatutoryRule
  trigger : Judgment
  admission : AdmissionChange := {}
  consequence : ConsequenceChange := {}

/-- A revision is an alternative path. Only an accepted path produces effects.
    Higher-ranked and later sources take priority. Ties require explicit resolution. -/
def revisions (base : StatutoryRule) (changes : List Revision) : Except String (List StatutoryRule) := do
  let order := fun (a b : Revision) =>
    let x := a.authority
    let y := b.authority
    x.rank.level > y.rank.level ||
      (x.rank == y.rank && y.source.startDate.lt x.source.startDate)
  let mut rest := base
  let mut paths := []
  let mut seen := []
  for change in changes.mergeSort order do
    let author := change.authority
    if seen.contains (author.rank,author.source.startDate) then throw "ambiguous revision priority"
    seen := (author.rank,author.source.startDate) :: seen
    unless author.conclusions.contains change.trigger do throw "missing revision trigger"
    if author.overrides.any (·.target == base.id) then throw "incompatible revision and defeat"
    let test := ConditionExpr.supportedBy author.id change.trigger
    let pre := ConditionExpr.both rest.pre test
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
      id := change.id, derivedFrom := some base.id, references := [base.id,author.id]
      norms := [], adaptedNorms := []
      pre := (change.admission.required.map (ConditionExpr.both pre)).getD pre, exc
      primary := patch.primary.getD base.primary
      outputs, additional := patch.additional.getD base.additional }
    paths := path :: paths
    rest := {rest with pre := .both rest.pre (.neg test)}
  return rest :: paths.reverse

end LexKernel
