import LexKernel.NormativeIR.Grounding

namespace LexKernel.Grounding

/-- Each profile selects a family of statutory predicates. Unrelated
    predicates are not inferred to share a role from its spelling alone. -/
structure Profile where
  name : String
  signatures : List Signature

inductive PartyRelation where
  | same | distinct
  deriving DecidableEq

/-- A declared conjunction of affirmative assertions places a necessary
    condition on identities in one profile. There is no converse inference. -/
structure PartyConstraint where
  profile : Profile
  assertions : List String
  left : String
  right : String
  required : PartyRelation

def PartyConstraint.valid (link : PartyConstraint) : Bool :=
  let fields := link.profile.signatures.flatMap Signature.fields
  !link.assertions.isEmpty && !link.assertions.any isBlankString &&
    link.assertions.eraseDups == link.assertions && link.left != link.right &&
    fields.contains ⟨link.left,.party⟩ && fields.contains ⟨link.right,.party⟩

def PartyConstraint.coherent (link : PartyConstraint) (positive : String → Bool)
    (left right : String) : Bool :=
  !(link.assertions.all positive) || match link.required with
    | .same => left == right
    | .distinct => left != right

theorem PartyConstraint.when_unasserted (link : PartyConstraint) (positive : String → Bool)
    (left right : String) {key : String} (listed : key ∈ link.assertions) (missing : positive key = false) :
    link.coherent positive left right = true := by
  have h : link.assertions.all positive ≠ true := by
    intro all
    have := List.all_eq_true.mp all key listed
    simp [missing] at this
  simp [coherent, Bool.eq_false_iff.mpr h]

private def scopeField : Field := ⟨"caseScope",.scope⟩

private def scopeArgument (scope : String) : Argument := ⟨scopeField.role,.scope,scope⟩

def Profile.bind (p : Profile) (scope : String) (args : List Argument) :
    Except String (List (Judgment × Judgment)) := do
  let fields := p.signatures.flatMap (·.fields)
  if p.signatures.isEmpty || isBlankString scope ||
      (p.signatures.map Signature.template).eraseDups.length != p.signatures.length then
    throw "invalid grounding profile or scope"
  unless args.all (fun a => fields.contains ⟨a.role,a.kind⟩) do throw "unexpected grounding field"
  p.signatures.mapM fun s => do
    if fresh : scopeField.role ∉ s.fields.map Field.role then
      let selected := args.filter fun a => (s.fields.map Field.role).contains a.role
      let key ← (s.within scopeField fresh).instantiate (scopeArgument scope :: selected)
      return (s.template,key)
    else throw "reserved case scope role"

/-- A direct Lean caller can supply the judgment substitution and the row
    separately. Ensure both identify exactly the same scoped individuals. -/
def checkBoundKeys (pairs : List (Judgment × Judgment))
    (binding : Option (String × List Argument)) : Except String Unit := do
  let some (scope,args) := binding | do
    for (_,target) in pairs do
      if let .institution "typed/v1" _ := target then throw "missing grounding row"
    return
  if isBlankString scope || args.any (fun a =>
      isBlankString a.id || isBlankString a.role || a.role == scopeField.role) ||
      (args.map Argument.role).eraseDups.length != args.length then throw "invalid grounding row"
  for (source,target) in pairs do
    let .institution name roles := source | throw "expected grounding template"
    let some selected := roles.mapM (fun k => args.find? (·.role == k))
      | throw "missing template role"
    unless target == (Atom.mk name (scopeArgument scope :: selected)).ground do
      throw "ground judgment and row disagree"

end LexKernel.Grounding
