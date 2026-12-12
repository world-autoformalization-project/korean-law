import LexKernel.NormativeIR.Grounding

namespace LexKernel.Grounding

/-- Each profile selects a family of statutory predicates. Unrelated
    predicates are not inferred to share a role from its spelling alone. -/
structure Profile where
  name : String
  signatures : List Signature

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
