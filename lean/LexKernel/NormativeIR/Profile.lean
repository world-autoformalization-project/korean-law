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

/-- Only unqualified action parameters need a unique owner. Ordinary
    roles can have the same spelling in unrelated transactions. -/
def Profile.declaresAction (p : Profile) (role : String) : Bool :=
  p.signatures.any fun sig => sig.fields.contains ⟨role,.action⟩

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

/-- A scoped row precedes resolution. Joint rows can additionally carry
    the participants required by their family. -/
structure ProfileInput where
  profile : String
  scope : String
  bindings : List Argument
  deriving DecidableEq, Repr

def ProfileInput.get (r : ProfileInput) (role : String) : Except String String := do
  let [a] := r.bindings.filter (·.role == role) | throw ("missing or duplicate role: " ++ role)
  return a.id

def ProfileInput.registered (row : ProfileInput) (profiles : List Profile) : Except String Profile := do
  let [p] := profiles.filter (·.name == row.profile) | throw "unknown or ambiguous grounding profile"
  if isBlankString row.profile then throw "blank grounding profile"
  return p

def ProfileInput.keysFor (row : ProfileInput) (profiles : List Profile) :
    Except String (List (Judgment × Judgment)) := do
  (← row.registered profiles).bind row.scope row.bindings

/-- The row, selection of a registered profile and complete substitution
    cannot be exchanged independently. The witness is erased at runtime. -/
structure Binding (profiles : List Profile) extends ProfileInput where
  private mk ::
  keys : List (Judgment × Judgment)
  resolved : toProfileInput.keysFor profiles = .ok keys

def ProfileInput.certify (row : ProfileInput) (profiles : List Profile) :
    Except String (Binding profiles) :=
  match h : row.keysFor profiles with
  | .ok keys => .ok ⟨row,keys,h⟩
  | .error message => .error message

theorem Binding.sameRow {profiles} (a b : Binding profiles)
    (same : a.toProfileInput = b.toProfileInput) : a = b := by
  have checked := a.resolved
  rw [same,b.resolved] at checked
  have keys := Except.ok.inj checked
  cases a; cases b; cases same; cases keys; rfl

end LexKernel.Grounding
