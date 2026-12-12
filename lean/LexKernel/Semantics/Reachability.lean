import LexKernel.NormativeIR.PathQuery
import LexKernel.Semantics.Grounding

/-! Positive transitive closure over a finite, possibly incomplete relation. -/
namespace LexKernel.Reachability
variable {α : Type}

/-- Paths have at least one edge. Roots are not automatically reachable. -/
inductive Path (edges : List (α × α)) (roots : List α) : α → Prop
  | first {x y} : x ∈ roots → (x,y) ∈ edges → Path edges roots y
  | step {x y} : Path edges roots x → (x,y) ∈ edges → Path edges roots y

variable [DecidableEq α]

private def next (edges : List (α × α)) (roots : List α) :=
  (edges.filter (fun e => decide (e.1 ∈ roots))).map Prod.snd

private def rest (edges : List (α × α)) (roots : List α) :=
  edges.filter (fun e => decide (e.1 ∉ roots))

/-- Consume all outgoing edges of the frontier together. Even in a cycle
    each edge contributes to at most one layer. -/
private def layers : Nat → List (α × α) → List α → List (List α)
  | 0, _, _ => []
  | n+1, edges, roots =>
    let ys := next edges roots
    if ys.isEmpty then [] else ys :: layers n (rest edges roots) ys

private theorem next_iff (edges : List (α × α)) (roots : List α) (y : α) :
    y ∈ next edges roots ↔ ∃ x ∈ roots, (x,y) ∈ edges := by
  simp [next,List.mem_map]
  simp [and_comm]

private theorem sound (n : Nat) (edges : List (α × α)) (roots : List α) (y : α)
    (h : y ∈ (layers n edges roots).flatten) : Path edges roots y := by
  induction n generalizing edges roots y with
  | zero => simp [layers] at h
  | succ n ih =>
    simp only [layers] at h
    split at h
    · contradiction
    simp only [List.flatten_cons,List.mem_append] at h
    have one : ∀ z ∈ next edges roots, Path edges roots z := by
      intro z hz
      obtain ⟨_,hx,he⟩ := (next_iff _ _ _).mp hz
      exact .first hx he
    rcases h with h | h
    · exact one y h
    have path := ih _ _ _ h
    clear h
    induction path with
    | first hx he => exact .step (one _ hx) (List.mem_filter.mp he).1
    | step _ he prev => exact .step prev (List.mem_filter.mp he).1

private theorem closed (n : Nat) (edges : List (α × α)) (roots : List α)
    (bound : edges.length ≤ n) (x y : α) (he : (x,y) ∈ edges)
    (hx : x ∈ roots ∨ x ∈ (layers n edges roots).flatten) :
    y ∈ (layers n edges roots).flatten := by
  induction n generalizing edges roots x y with
  | zero => simp_all [layers]
  | succ n ih =>
    by_cases seen : x ∈ roots
    · have hy := (next_iff edges roots y).mpr ⟨x,seen,he⟩
      have hn : next edges roots ≠ [] := by intro h; simp [h] at hy
      simp [layers,hn,hy]
    have hx := hx.resolve_left seen
    simp only [layers] at hx ⊢
    split at hx
    · contradiction
    next hn =>
      rw [if_neg hn]
      simp only [List.flatten_cons,List.mem_append] at hx ⊢
      have smaller : (rest edges roots).length < edges.length := by
        apply List.length_filter_lt_length_iff_exists.mpr
        obtain ⟨z,hz⟩ := List.exists_mem_of_ne_nil _ (show next edges roots ≠ [] by simpa using hn)
        obtain ⟨u,hu,huz⟩ := (next_iff _ _ _).mp hz
        exact ⟨(u,z),huz,by simp [hu]⟩
      exact .inr (ih _ _ (by omega) x y (List.mem_filter.mpr ⟨he,by simpa using seen⟩) hx)

def closure (edges : List (α × α)) (root : α) : List (List α) :=
  layers edges.length edges [root]

/-- Completeness for paths of arbitrary length, without an acyclicity assumption. -/
theorem closure_iff (edges : List (α × α)) (root y : α) :
    y ∈ (closure edges root).flatten ↔ Path edges [root] y := by
  refine ⟨sound _ _ _ _, ?_⟩
  intro path
  induction path with
  | first hx he => exact closed _ _ _ (Nat.le_refl _) _ _ he (.inl hx)
  | step _ he prev => exact closed _ _ _ (Nat.le_refl _) _ _ he (.inr prev)

/-- The first occurrence of a vertex is in its nearest layer. Keeping
    repeated targets avoids merging distinct observations by spelling. -/
def distances (edges : List (α × α)) (root : α) : List (α × Nat) :=
  (closure edges root).enum.flatMap fun (i,ys) => ys.map fun y => (y,i+1)

/-- Lower and upper edge sets differ only on unconfirmed observations. -/
def edges (r : Relation (α × α)) (possible : Bool) : List (α × α) :=
  r.rows.filter fun e =>
    r.membership e == .tTrue || (possible && r.membership e == .tUnknown)

def reachable (r : Relation (α × α)) (x y : α) : Truth3 :=
  if y ∈ (closure (edges r false) x).flatten then .tTrue
  else if r.openWorld || decide (y ∈ (closure (edges r true) x).flatten) then .tUnknown
  else .tFalse

theorem true_iff (r : Relation (α × α)) (x y : α) :
    reachable r x y = .tTrue ↔ Path (edges r false) [x] y := by
  rw [← closure_iff]
  unfold reachable
  split
  next h => exact iff_of_true rfl h
  next h => split <;> exact iff_of_false (by decide) h

theorem false_iff (r : Relation (α × α)) (x y : α) :
    reachable r x y = .tFalse ↔ r.openWorld = false ∧ ¬ Path (edges r true) [x] y := by
  rw [← closure_iff]
  unfold reachable
  split
  next h =>
    have path := (closure_iff _ _ _).mp h
    have upper : Path (edges r true) [x] y := by
      have sub : ∀ e ∈ edges r false, e ∈ edges r true := by
        simp [edges]
        intro a b h h'
        exact ⟨h,Or.inl h'⟩
      clear h
      induction path with
      | first hx he => exact .first hx (sub _ he)
      | step _ he prev => exact .step prev (sub _ he)
    simp [(closure_iff _ _ _).mpr upper]
  next => simp

open Grounding
variable {k : Kind}

/-- A typed comparison of two roots in a directed acyclic relation. -/
structure Query (k : Kind) where
  source : Entity k
  target : Entity k
  relation : Relation (Entity k × Entity k)

structure Result where
  forward : Truth3
  reverse : Truth3
  common : Truth3
  forwardDistance : Option Nat
  reverseDistance : Option Nat
  commonLegs : Option (Nat × Nat)
  deriving Repr, DecidableEq

private def acyclic : Nat → List (String × String) → Bool
  | 0, es => es.isEmpty
  | n+1, es =>
    let sources := Std.HashSet.ofList (es.map Prod.fst)
    let remaining := es.filter (fun e => sources.contains e.2)
    remaining.isEmpty || (remaining.length < es.length && acyclic n remaining)

/-- Among common targets select the least combined length, breaking
    equal sums by the length of the first leg. -/
private def nearest (xs ys : List (α × Nat)) : Option (Nat × Nat) :=
  let pairs := xs.filterMap fun (z,a) => (ys.lookup z).map fun b => (a,b)
  (pairs.mergeSort fun (a,b) (c,d) => (a+b < c+d) || (a+b == c+d && a ≤ c)).head?

private def status {β : Type} (openWorld : Bool) (lower upper : Option β) : Truth3 :=
  if lower.isSome then .tTrue else if openWorld || upper.isSome then .tUnknown else .tFalse

private def exactDistance (openWorld : Bool) (lower upper : Option Nat) : Option Nat :=
  if lower == upper && (!openWorld || lower == some 1) then lower else none

def Query.evaluate (q : Query k) : Except String Result := do
  let r := q.relation
  let x := q.source
  let y := q.target
  if x == y then throw "identical query endpoints"
  if isBlankString x.id || isBlankString y.id ||
      r.rows.any (fun (a,b) => isBlankString a.id || isBlankString b.id) then
    throw "blank entity key"
  unless r.rows.Nodup do throw "duplicate directed edge"
  let lower := edges r false
  let upper := edges r true
  unless acyclic upper.length (upper.map fun (a,b) => (a.id,b.id)) do
    throw "cycle in possible directed edges"
  let a := distances lower x
  let b := distances lower y
  let a' := distances upper x
  let b' := distances upper y
  let common := nearest a b
  let common' := nearest a' b'
  return {
    forward := if (b.lookup x).isSome then .tFalse else status r.openWorld (a.lookup y) (a'.lookup y)
    reverse := if (a.lookup y).isSome then .tFalse else status r.openWorld (b.lookup x) (b'.lookup x)
    common := status r.openWorld common common'
    forwardDistance := exactDistance r.openWorld (a.lookup y) (a'.lookup y)
    reverseDistance := exactDistance r.openWorld (b.lookup x) (b'.lookup x)
    commonLegs := if !r.openWorld && common == common' then common else none }

def Projection.attach (p : Projection) (c : Case) (r : Result) : Case :=
  let flag : Truth3 → Option Fact
    | .tTrue => some (.flag true)
    | .tFalse => some (.flag false)
    | .tUnknown => none
  let number := fun (v : Option Nat) => v.map fun n => Fact.number n
  let values := [(p.flagKey .forward,flag r.forward), (p.flagKey .reverse,flag r.reverse),
    (p.flagKey .common,flag r.common), (p.lengthKey .forwardDistance,number r.forwardDistance),
    (p.lengthKey .reverseDistance,number r.reverseDistance),
    (p.lengthKey .firstLeg,number (r.commonLegs.map Prod.fst)),
    (p.lengthKey .secondLeg,number (r.commonLegs.map Prod.snd))]
  -- The graph is a snapshot. Today's links cannot authorize an earlier act.
  {c with
    fact := fun key => (values.lookup key).getD (c.fact key)
    evidenceFrom := fun key =>
      if (values.lookup key).isSome then some c.timeline.asOf else c.evidenceFrom key}

end LexKernel.Reachability
