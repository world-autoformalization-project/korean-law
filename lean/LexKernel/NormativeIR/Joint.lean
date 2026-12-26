import LexKernel.NormativeIR.Profile

/-! A closed row is an instance of a registered profile. Extra typed fields
    are foreign keys or participants needed only by a consumer. Neither the
    rule selection nor the links are supplied by the caller. -/
namespace LexKernel.Grounding.Joint

structure Row where
  profile : String
  scope : String
  bindings : List Argument
  deriving DecidableEq

def Row.get (r : Row) (role : String) : Except String String := do
  let [a] := r.bindings.filter (·.role == role) | throw ("missing or duplicate role: " ++ role)
  return a.id

structure ExclusiveTerms where
  principal : String
  begins : String
  ends : String

structure Family where
  name : String
  identity : String
  rules : List String
  participants : List Field := []
  exclusive : Option ExclusiveTerms := none
  extraEvents : List String := []
  internalEvidence : Bool := false

/-- One-way observation of a complete cohort. The appointment and removal
    paths must identify both the individual and the seat in the same body. -/
structure Occupancy where
  groupRole : String
  entryProfile : String
  entryRule : String
  entryDate : String
  person : String
  seat : String
  termEnd : String
  exitProfile : String
  exitRule : String
  exitDate : String
  officer : String
  office : String
  routeRoster : String
  routes : List String
  routeCapacity : Nat
  inventory : String
  observer : String
  credential : String
  memberClass : String

structure Instance extends Row where
  object : String
  rules : List String
  keys : List (Judgment × Judgment)
  matter : List (String × String)
  deriving DecidableEq

/-- Producer and observation keys have disjoint namespaces. User identifiers
    occupy JSON fields, never a delimiter-separated path. -/
def address (scope key : String) : String := (Lean.toJson [scope,key]).compress

def Instance.observation (row : Instance) (key : String) := address row.scope key

def Row.bind (r : Row) (families : List Family) (profiles : List Profile) :
    Except String Instance := do
  let [p] := profiles.filter (·.name == r.profile) | throw "unknown or ambiguous profile"
  let [f] := families.filter (·.name == r.profile) | throw "unsupported joint profile"
  let fields := (p.signatures.flatMap (·.fields)).eraseDups
  let all := fields ++ f.participants
  if h : (all.map Field.role).Nodup then
    let signature := Signature.mk p.name all h
    let _ ← signature.resolve r.bindings
    let keys ← p.bind r.scope (r.bindings.filter fun a => fields.contains ⟨a.role,a.kind⟩)
    let matter ← fields.mapM fun field => do return (field.role,← r.get field.role)
    return ⟨r,← r.get f.identity,f.rules,keys,matter⟩
  else throw "conflicting joint roles"

/-- One environment per matching row of a universal join. The enclosing
    precondition has to hold in every environment. Only a named source can
    provide its keys and evidence. An explicitly absent optional source has
    no support and its observation keys cannot be set by the consumer. -/
structure Context where
  imports : List Instance := []
  absent : List Judgment := []
  owners : List (String × Option String) := []
  fixed : List (String × Bool) := []
  commitments : List Commitment := []

/-- Every requirement needs at least one authorized witness. -/
abbrev Join := List Instance → Instance → String → Except String (List (List Context))

def Context.fromRow (row : Option Instance) (keys : List String)
    (predicates : List Signature) : Context :=
  { imports := row.toList
    absent := if row.isSome then [] else predicates.map Signature.template
    owners := keys.map (·,row.map (·.scope)) }

def Context.combine (a b : Context) : Context :=
  ⟨a.imports ++ b.imports,a.absent ++ b.absent,a.owners ++ b.owners,a.fixed ++ b.fixed,
    a.commitments ++ b.commitments⟩

end LexKernel.Grounding.Joint
