import LexKernel.Semantics.Compile

/-! A finite, typed front end for existing institutional judgments. -/
namespace LexKernel.Grounding
open Semantics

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

theorem compiled_identity (a b : Atom) :
    a.ground.canonical.ir = b.ground.canonical.ir ↔ a = b := by
  cases a; cases b
  simp [Atom.ground,Judgment.canonical,Judgment.ir,encode_eq]

private theorem lookup_index (keys : List Judgment) (key : Judgment) (h : key ∈ keys) :
    keys[keys.indexOf key]? = some key := by
  induction keys with
  | nil => contradiction
  | cons head tail ih =>
    by_cases same : head = key
    · subst head; simp [List.indexOf_cons]
    · have rest : key ∈ tail := (List.mem_cons.mp h).resolve_left (Ne.symm same)
      have different : (head == key) = false := by simp [same]
      simpa [List.indexOf_cons,different] using ih rest

/-- Indices, not just exported IR labels, distinguish every registered pair.
    For absent keys indexOf would instead return the same sentinel. -/
theorem lowered_identity (p : Program) (c : Case) (l : EvalLayer)
    (who : String) (neg : Bool) (a b : Atom)
    (ha : a.ground ∈ p.keys) (hb : b.ground ∈ p.keys) :
    p.lower c l who neg (.judgment a.ground) =
    p.lower c l who neg (.judgment b.ground) ↔ a = b := by
  constructor
  · intro h
    change CoreCond.atom (.judgment (p.keys.indexOf a.ground)) =
      CoreCond.atom (.judgment (p.keys.indexOf b.ground)) at h
    have indices := CoreAtom.judgment.inj (CoreCond.atom.inj h)
    have lookup := lookup_index p.keys a.ground ha
    rw [indices, lookup_index p.keys b.ground hb] at lookup
    exact (ground_eq a b).mp (Option.some.inj lookup.symm)
  · rintro rfl; rfl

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

theorem bind_preserves_identity (s : Signature) (x y : Values s.fields) :
    (s.bind x).ground.canonical.ir = (s.bind y).ground.canonical.ir ↔ x = y := by
  rw [compiled_identity]
  simp [Signature.bind,erase_eq]

/-- Duplicate observations are rejected even if their payloads disagree. -/
structure Keyed (kind : Kind) (α : Type) where
  relation : Relation α
  key : α → Entity kind
  unique : (relation.rows.map key).Nodup
  nonemptyKeys : ∀ x ∈ relation.rows, isBlankString (key x).id = false

variable {k : Kind} {α β : Type}

def keyed (r : Relation α) (key : α → Entity k) : Except String (Keyed k α) := do
  if h : (r.rows.map key).Nodup then
    if valid : r.rows.all (fun x => !isBlankString (key x).id) then
      return ⟨r,key,h,by simpa only [List.all_eq_true,Bool.not_eq_true'] using valid⟩
    else throw "blank entity key"
  else throw "duplicate entity key"

private theorem unique_key (rows : List α) (key : α → Entity k)
    (nodup : (rows.map key).Nodup) (x y : α)
    (hx : x ∈ rows) (hy : y ∈ rows) (same : key x = key y) : x = y := by
  induction rows with
  | nil => contradiction
  | cons head tail ih =>
    obtain ⟨fresh,rest⟩ := List.nodup_cons.mp nodup
    rcases List.mem_cons.mp hx with rfl | inX <;> rcases List.mem_cons.mp hy with rfl | inY
    · rfl
    · exact False.elim (fresh (same.symm ▸ List.mem_map_of_mem key inY))
    · exact False.elim (fresh (same ▸ List.mem_map_of_mem key inX))
    · exact ih rest inX inY

theorem Keyed.same_key_same_row (r : Keyed k α) (x y : α)
    (hx : x ∈ r.relation.rows) (hy : y ∈ r.relation.rows) (same : r.key x = r.key y) :
    x = y := unique_key _ _ r.unique x y hx hy same

/-- Validate the same roster carried by a Case, without replacing its
    membership function or assigning identities based on position. -/
def fromRoster (kind : Kind) (r : Roster) : Except String (Keyed kind Member) :=
  keyed r (fun m => ⟨m.id⟩)

/-- The membership domain of a bounded quantifier must be complete.
    Its body can still involve any number of unresolved judgments. -/
def Keyed.domain (r : Keyed k α) : Except String (List α) := do
  if r.relation.openWorld then throw "open relation has no complete domain"
  if r.relation.rows.any (fun x => r.relation.membership x == .tUnknown) then
    throw "unresolved membership"
  return r.relation.rows.filter (fun x => r.relation.membership x == .tTrue)

def Keyed.checkSubset (r : Keyed k α) (parent : Keyed k β) : Except String Unit := do
  let allowed := (← parent.domain).map parent.key
  for x in ← r.domain do
    unless allowed.contains (r.key x) do throw "entity outside parent relation"

/-- Ground one producer per member. Rule IDs remain separate from entity
    keys and judgment identities, and cannot alias within an expansion. -/
def Keyed.instantiate (r : Keyed k α) (template : Entity k → α → StatutoryRule) :
    Except String (List StatutoryRule) := do
  let rules := (← r.domain).map (fun x => template (r.key x) x)
  let ids := rules.map StatutoryRule.id
  unless ids.Nodup && !ids.any isBlankString do throw "duplicate or blank producer"
  return rules

inductive Quantifier where
  | every | someMember
  deriving DecidableEq

/-- Empty universals hold and empty existentials fail. Scalar constants use
    the existing typed comparison and introduce no new facts or defaults. -/
def expand (q : Quantifier) (xs : List α) (body : α → ConditionExpr) : ConditionExpr :=
  match q with
  | .every => xs.foldr (fun x acc => .both (body x) acc)
      (.cmp (u := .scalar) .eq (.const 0) (.const 0))
  | .someMember => xs.foldr (fun x acc => .either (body x) acc)
      (.cmp (u := .scalar) .eq (.const 0) (.const 1))

def Keyed.quantify (r : Keyed k α) (q : Quantifier)
    (body : Entity k → α → ConditionExpr) : Except String ConditionExpr := do
  return expand q (← r.domain) (fun x => body (r.key x) x)

/-- Preservation at arbitrary WFS bounds, for each procedure and polarity.
    The fold is on approximations, including their error components. -/
theorem expansion_preserves (p : Program) (c : Case) (layer : EvalLayer)
    (who : String) (neg : Bool) (posState negState : List Bool)
    (q : Quantifier) (xs : List α) (body : α → ConditionExpr) :
    let eval := fun a => evalCondPolarity (p.compile c layer) (p.environment c)
      layer who neg posState negState (p.lower c layer who neg a)
    eval (expand q xs body) =
      match q with
      | .every => xs.foldr (fun x acc => abAnd (eval (body x)) acc) (.ok .tTrue)
      | .someMember => xs.foldr (fun x acc => abOr (eval (body x)) acc) (.ok .tFalse) := by
  cases q <;> induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [expand,List.foldr,Program.lower,eval_cAnd,eval_cOr] at ih ⊢
    rw [ih]

/-- A ratio first selects a population and then a subset of it. -/
structure Ratio where
  numerator : Nat
  denominator : Nat
  positive : 0 < denominator
  bounded : numerator ≤ denominator
  strict : Bool := false

theorem split_denominator (r : Ratio) (yes other : Nat) :
    ((r.denominator - r.numerator) * yes ≥ r.numerator * other ↔
      r.denominator * yes ≥ r.numerator * (yes + other)) ∧
    ((r.denominator - r.numerator) * yes > r.numerator * other ↔
      r.denominator * yes > r.numerator * (yes + other)) := by
  have eq : r.denominator * yes =
      (r.denominator - r.numerator) * yes + r.numerator * yes := by
    rw [← Nat.add_mul,Nat.sub_add_cancel r.bounded]
  rw [eq,Nat.mul_add]
  omega

private def mass (spec : RosterSpec) (classes : List String) : ValueExpr .scalar :=
  classes.foldr (fun kind acc =>
    .add (.scale (.count spec.id [kind]) ((spec.weights.lookup kind).getD 1)) acc) (.const 0)

/-- Count a member on just one side of the comparison. Repeated classes
    are rejected. Nonempty weights are validated by checkRosterDecl.
    A zero population never passes, including an inclusive threshold. -/
def Ratio.condition (r : Ratio) (spec : RosterSpec) (population votes : List String) :
    Except String ConditionExpr := do
  unless !population.isEmpty && population.Nodup && votes.Nodup &&
      population.all spec.classes.contains && votes.all population.contains do
    throw "invalid voting classes or subset"
  let other := population.filter (fun kind => !votes.contains kind)
  let left := (mass spec votes).scale (r.denominator - r.numerator)
  let right := (mass spec other).scale r.numerator
  return .both (.cmp .gt (.count spec.id population) (.const 0))
    (.cmp (if r.strict then .gt else .ge) left right)

end LexKernel.Grounding
