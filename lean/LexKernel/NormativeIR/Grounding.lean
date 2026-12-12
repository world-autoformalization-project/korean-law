import LexKernel.NormativeIR.Rule

/-! Typed declaration syntax shared by registered laws and the finite evaluator. -/
namespace LexKernel.Grounding

inductive Kind where
  | contract | action | party | asset | right | time | scope | jurisdiction
  deriving DecidableEq, Repr

structure Entity (kind : Kind) where
  id : String
  deriving DecidableEq, Repr

structure Argument where
  role : String
  kind : Kind
  id : String
  deriving DecidableEq, Repr

def arg (role : String) {kind : Kind} (value : Entity kind) : Argument :=
  ⟨role, kind, value.id⟩

structure Atom where
  predicate : String
  args : List Argument
  deriving DecidableEq, Repr

private def tag : Kind → String
  | .contract => "contract"
  | .action => "action"
  | .party => "party"
  | .asset => "asset"
  | .right => "right"
  | .time => "time"
  | .scope => "scope"
  | .jurisdiction => "jurisdiction"

private theorem tag_eq (x y : Kind) : tag x = tag y ↔ x = y := by
  cases x <;> cases y <;> decide

/-- Each component occupies one field, so arbitrary delimiters in IDs are safe. -/
private def encode : List Argument → List String
  | [] => []
  | a :: tail => a.role :: tag a.kind :: a.id :: encode tail

private theorem encode_eq (xs ys : List Argument) : encode xs = encode ys ↔ xs = ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp [encode]
  | cons x xs ih =>
    cases ys with
    | nil => simp [encode]
    | cons y ys =>
      cases x; cases y
      simp [encode, tag_eq, ih, and_assoc]

/-- The namespace separates these keys by convention from hand-written judgments.
    The theorem below concerns two typed atoms, not arbitrary legacy strings. -/
def Atom.ground (a : Atom) : Judgment := .institution "typed/v1" (a.predicate :: encode a.args)

theorem ground_eq (a b : Atom) : a.ground = b.ground ↔ a = b := by
  cases a; cases b
  simp [Atom.ground,encode_eq]

structure Field where
  role : String
  kind : Kind
  deriving Repr, DecidableEq

/-- A signature fixes both argument order and sorts before any values are supplied. -/
structure Signature where
  name : String
  fields : List Field
  rolesUnique : (fields.map Field.role).Nodup

def Values : List Field → Type
  | [] => Unit
  | f :: fs => Entity f.kind × Values fs

private def erase : (fields : List Field) → Values fields → List Argument
  | [], _ => []
  | f :: fs, (x, xs) => arg f.role x :: erase fs xs

def Signature.bind (s : Signature) (values : Values s.fields) : Atom :=
  ⟨s.name,erase s.fields values⟩

private theorem erase_eq (fs : List Field) (x y : Values fs) : erase fs x = erase fs y ↔ x = y := by
  induction fs with
  | nil =>
    change Unit at x y
    cases x; cases y; simp
  | cons f fs ih =>
    change Entity f.kind × Values fs at x y
    rcases x with ⟨⟨a⟩,xs⟩
    rcases y with ⟨⟨b⟩,ys⟩
    simp [erase, arg, ih, Values]

theorem bind_ground (s : Signature) (x y : Values s.fields) :
    (s.bind x).ground = (s.bind y).ground ↔ x = y := by
  rw [ground_eq]
  simp [Signature.bind,erase_eq]

namespace Signature

/-- Unbound statutory wire form. It intentionally contains role names only.
    Use ground to distinguish concrete parties and objects. -/
def template (s : Signature) : Judgment :=
  .institution s.name (s.fields.map Field.role)

theorem template_eq (s t : Signature) :
    s.template = t.template ↔ s.name = t.name ∧
      s.fields.map Field.role = t.fields.map Field.role := by
  simp [template]

def ground (s : Signature) (values : Values s.fields) : Judgment :=
  (s.bind values).ground

theorem identity (s : Signature) (x y : Values s.fields) :
    s.ground x = s.ground y ↔ x = y :=
  bind_ground s x y

/-- Add the missing context explicitly when several instances share the
    same participants. The extra dimension cannot overwrite an existing role. -/
def within (s : Signature) (scope : Field) (fresh : scope.role ∉ s.fields.map Field.role) :
    Signature :=
  ⟨s.name,scope :: s.fields,List.nodup_cons.mpr ⟨fresh,s.rolesUnique⟩⟩

theorem scoped_identity (s : Signature) (scope : Field)
    (fresh : scope.role ∉ s.fields.map Field.role)
    (u v : Entity scope.kind) (x y : Values s.fields) :
    (s.within scope fresh).ground (u,x) = (s.within scope fresh).ground (v,y) ↔
      u = v ∧ x = y := by
  rw [identity]
  exact Prod.mk.injEq .. ▸ Iff.rfl

private theorem shape (fs : List Field) (x : Values fs) :
    (erase fs x).map (fun a => Field.mk a.role a.kind) = fs := by
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    change Entity f.kind × Values fs at x
    rcases x with ⟨a,rest⟩
    simp [erase,arg,ih]

/-- Equality of ground keys forces equality of the declaration, including
    kinds erased by the template view. -/
theorem same_signature (s t : Signature) (x : Values s.fields) (y : Values t.fields)
    (same : s.ground x = t.ground y) : s = t := by
  have eq := (ground_eq _ _).mp same
  have names := congrArg Atom.predicate eq
  have fields := congrArg (fun a => a.args.map (fun u => Field.mk u.role u.kind)) eq
  simp only [bind,shape] at fields names
  cases s; cases t
  simp_all

private def read (row : List Argument) : (fields : List Field) → Except String (Values fields)
  | [] => .ok ()
  | f :: fs => do
    let some a := row.find? (·.role == f.role) | throw ("missing role: " ++ f.role)
    let rest ← read row fs
    return (⟨a.id⟩,rest)

/-- Resolve a row by role name, never by order. The permutation certificate
    rules out extra, duplicate, missing and ill-sorted bindings. -/
def resolve (s : Signature) (row : List Argument) :
    Except String {x : Values s.fields // (s.bind x).args.Perm row} := do
  if isBlankString s.name || row.any (fun a => isBlankString a.role || isBlankString a.id) then
    throw "blank predicate, role or entity"
  let x ← read row s.fields
  if h : (s.bind x).args.Perm row then return ⟨x,h⟩
  else throw "role or entity kind mismatch"

def instantiate (s : Signature) (row : List Argument) : Except String Judgment := do
  return s.ground (← s.resolve row).val

end Signature

end LexKernel.Grounding
