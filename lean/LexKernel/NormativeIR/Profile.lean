import LexKernel.NormativeIR.Grounding

namespace LexKernel.Grounding

/-- Each profile selects a family of statutory predicates. Unrelated
    predicates are not inferred to share a role from its spelling alone. -/
structure Profile where
  name : String
  signatures : List Signature

private def scopeField : Field := ⟨"caseScope",.scope⟩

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
      let key ← (s.within scopeField fresh).instantiate (⟨scopeField.role,.scope,scope⟩ :: selected)
      return (s.template,key)
    else throw "reserved case scope role"

end LexKernel.Grounding
