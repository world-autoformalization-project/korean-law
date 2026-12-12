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

end LexKernel.Grounding
