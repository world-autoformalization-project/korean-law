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

/-- Resolve identities before projecting a result, which no longer carries
    the query endpoints. A scope labels a question and cannot supply evidence. -/
def PathBinding.endpoints (b : PathBinding) (args : List Argument) (c : Case) :
    Except String (Entity .party × Entity .party) := do
  let read := fun role kind => do
    let [a] := args.filter (·.role == role) | throw "missing or ambiguous path role"
    unless a.kind == kind && !isBlankString a.id do throw "invalid path binding"
    pure a.id
  let x ← read b.sourceRole .party
  let y ← read b.targetRole .party
  if x == y then throw "identical bound path endpoints"
  if let some (role,key) := b.numericScope then
    let label ← read role .scope
    match c.atRecord.fact key with
    | some (.number n) =>
      unless label == toString n do throw "path scope disagrees with numeric observation"
    | some .absent | none => pure ()
    | _ => throw "invalid path quantity"
  return (⟨x⟩,⟨y⟩)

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
def nearest (xs ys : List (α × Nat)) : Option (Nat × Nat) :=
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
      -- A missing witness has no onset. Never inherit an unrelated input's date.
      match values.lookup key with
      | some value => value.map fun _ => c.timeline.asOf
      | none => c.evidenceFrom key}

/-- A positive walk of exactly n edges. Repeating vertices is allowed. -/
inductive Walk (es : List (α × α)) (roots : List α) : α → Nat → Prop
  | first {x y} : x ∈ roots → (x,y) ∈ es → Walk es roots y 1
  | step {x y n} : Walk es roots x n → (x,y) ∈ es → Walk es roots y (n+1)

omit [DecidableEq α] in
theorem Walk.positive {es : List (α × α)} {roots : List α} {x n}
    (h : Walk es roots x n) : 0 < n := by
  cases h <;> omega

omit [DecidableEq α] in
theorem Walk.weaken {es more : List (α × α)} {roots : List α} {x n}
    (h : Walk es roots x n) (sub : es ⊆ more) : Walk more roots x n := by
  induction h with
  | first hx he => exact .first hx (sub he)
  | step _ he prev => exact .step prev (sub he)

private def numbered (start : Nat) (xs : List (List α)) : List (α × Nat) :=
  (xs.enumFrom start).flatMap fun (i,ys) => ys.map fun y => (y,i+1)

omit [DecidableEq α] in
private theorem numbered_cons (start : Nat) (ys : List α) (xs : List (List α)) :
    numbered start (ys :: xs) =
      ys.map (fun y => (y,start+1)) ++ numbered (start+1) xs := by
  simp [numbered]

private theorem walk_extend {es : List (α × α)} {roots : List α} {y n}
    (h : Walk (rest es roots) (next es roots) y n) : Walk es roots y (n+1) := by
  induction h with
  | first hx he =>
    obtain ⟨_,hroot,first⟩ := (next_iff _ _ _).mp hx
    exact .step (.first hroot first) (List.mem_filter.mp he).1
  | step _ he prev => exact .step prev (List.mem_filter.mp he).1

private theorem numbered_sound (fuel start : Nat) (es : List (α × α)) (roots : List α)
    (y : α) (d : Nat) (found : (y,d) ∈ numbered start (layers fuel es roots)) :
    ∃ n, Walk es roots y n ∧ d = start + n := by
  induction fuel generalizing start es roots with
  | zero => simp [layers, numbered] at found
  | succ fuel ih =>
    simp only [layers] at found
    split at found
    · simp [numbered] at found
    rw [numbered_cons] at found
    rcases List.mem_append.mp found with here | later
    · simp at here
      obtain ⟨_,hy,rfl,eq⟩ := here
      obtain ⟨_,hx,he⟩ := (next_iff _ _ _).mp hy
      exact ⟨1,.first hx he,eq.symm⟩
    obtain ⟨n,h,hn⟩ := ih _ _ _ later
    exact ⟨n+1,walk_extend h,by omega⟩

private theorem lookup_mem {xs : List (α × Nat)} {x n} (h : xs.lookup x = some n) :
    (x,n) ∈ xs := by
  obtain ⟨_,_,rfl,_⟩ := List.lookup_eq_some_iff.mp h
  simp

private theorem numbered_lookup (start : Nat) (ys : List α) (xs : List (List α)) (y : α) :
    (numbered start (ys :: xs)).lookup y =
      if y ∈ ys then some (start+1) else (numbered (start+1) xs).lookup y := by
  rw [numbered_cons]
  induction ys with
  | nil => simp
  | cons z ys ih =>
    by_cases h : y = z
    · simp [h,List.lookup_cons]
    simp [List.lookup_cons,beq_eq_false_iff_ne.mpr h,h,ih]

private theorem edge_bound (fuel start lim : Nat) (es : List (α × α)) (roots : List α)
    (bound : es.length ≤ fuel) (base : start ≤ lim) (x y : α) (he : (x,y) ∈ es)
    (hx : x ∈ roots ∨ ∃ d ≤ lim, (numbered start (layers fuel es roots)).lookup x = some d) :
    ∃ d ≤ lim+1, (numbered start (layers fuel es roots)).lookup y = some d := by
  induction fuel generalizing start es roots with
  | zero => simp_all
  | succ n ih =>
    simp only [layers] at hx ⊢
    split at hx
    next empty =>
      have seen : x ∈ roots := by simpa [numbered] using hx
      have hy := (next_iff es roots y).mpr ⟨x,seen,he⟩
      simp [show next es roots = [] by simpa using empty] at hy
    next nonempty =>
      rw [if_neg nonempty,numbered_lookup]
      split
      · exact ⟨start+1,by omega,rfl⟩
      next missing =>
        have unseen : x ∉ roots := fun h => missing ((next_iff es roots y).mpr ⟨x,h,he⟩)
        obtain ⟨d,hd,found⟩ := hx.resolve_left unseen
        have lt : start < d := by
          have seen : (numbered start (layers (n+1) es roots)).lookup x = some d := by
            simpa only [layers,if_neg nonempty] using found
          obtain ⟨_,w,eq⟩ := numbered_sound _ _ _ _ _ _ (lookup_mem seen)
          have := w.positive
          omega
        have smaller : (rest es roots).length < es.length := by
          apply List.length_filter_lt_length_iff_exists.mpr
          obtain ⟨z,hz⟩ := List.exists_mem_of_ne_nil _ (show next es roots ≠ [] by simpa using nonempty)
          obtain ⟨u,hu,huz⟩ := (next_iff _ _ _).mp hz
          exact ⟨(u,z),huz,by simp [hu]⟩
        apply ih (start+1) (rest es roots) (next es roots) (by omega) (by omega)
          (List.mem_filter.mpr ⟨he,by simpa using unseen⟩)
        rw [numbered_lookup] at found
        split at found
        · exact .inl (by assumption)
        · exact .inr ⟨d,hd,found⟩

theorem distances_sound {es : List (α × α)} {x y : α} {n : Nat}
    (h : (y,n) ∈ distances es x) : Walk es [x] y n := by
  obtain ⟨m,w,hm⟩ := numbered_sound es.length 0 es [x] y n h
  simpa [hm] using w

theorem Walk.lookup_le {es : List (α × α)} {x y : α} {n : Nat}
    (h : Walk es [x] y n) :
    ∃ d ≤ n, (distances es x).lookup y = some d := by
  induction h with
  | first hx he =>
    exact edge_bound es.length 0 0 es [x] (Nat.le_refl _) (Nat.le_refl _) _ _ he (.inl hx)
  | step _ he ih =>
    exact edge_bound es.length 0 _ es [x] (Nat.le_refl _) (Nat.zero_le _) _ _ he (.inr ih)

/-- The executable first match is exactly the shortest positive walk.
    This includes distances from a vertex back to itself in cyclic graphs. -/
theorem distances_iff (es : List (α × α)) (x y : α) (n : Nat) :
    (distances es x).lookup y = some n ↔
      Walk es [x] y n ∧ ∀ m, Walk es [x] y m → n ≤ m := by
  constructor
  · intro h
    refine ⟨distances_sound (lookup_mem h), ?_⟩
    intro m walk
    obtain ⟨d,le,eq⟩ := walk.lookup_le
    rw [h] at eq
    exact (Option.some.inj eq).symm ▸ le
  · rintro ⟨walk,least⟩
    obtain ⟨d,le,eq⟩ := walk.lookup_le
    rw [eq,Nat.le_antisymm le (least d (distances_sound (lookup_mem eq)))]

/-- Refinement may reorder the edges and resolve any subset of unknowns. -/
theorem distance_stable {lower actual upper : List (α × α)}
    (lo : lower ⊆ actual) (hi : actual ⊆ upper) {x y : α} {n : Nat}
    (a : (distances lower x).lookup y = some n)
    (b : (distances upper x).lookup y = some n) :
    (distances actual x).lookup y = some n := by
  rw [distances_iff] at a b ⊢
  exact ⟨a.1.weaken lo,fun m h => b.2 m (h.weaken hi)⟩

private theorem exact_stable {r : Relation (α × α)} {actual : List (α × α)}
    (lo : edges r false ⊆ actual) (hi : r.openWorld = false → actual ⊆ edges r true)
    {x y : α} {n : Nat}
    (answer : exactDistance r.openWorld ((distances (edges r false) x).lookup y)
      ((distances (edges r true) x).lookup y) = some n) :
    (distances actual x).lookup y = some n := by
  unfold exactDistance at answer
  split at answer
  next h =>
    obtain ⟨equal,closed⟩ := Bool.and_eq_true_iff.mp h
    cases ow : r.openWorld with
    | false => exact distance_stable lo (hi ow) answer ((eq_of_beq equal).symm.trans answer)
    | true =>
      have one : n = 1 := by simpa [ow,answer] using closed
      rw [distances_iff] at answer ⊢
      exact ⟨answer.1.weaken lo,fun _ w => one.symm ▸ w.positive⟩
  next => contradiction

/-- A common endpoint and the two positive walk lengths to it. -/
def Shared (es : List (α × α)) (x y : α) (p : Nat × Nat) : Prop :=
  ∃ z, Walk es [x] z p.1 ∧ Walk es [y] z p.2

omit [DecidableEq α] in
theorem Shared.weaken {es more : List (α × α)} {x y : α} {p : Nat × Nat}
    (h : Shared es x y p) (sub : es ⊆ more) : Shared more x y p := by
  obtain ⟨z,a,b⟩ := h
  exact ⟨z,a.weaken sub,b.weaken sub⟩

/-- Minimize the sum, then the first leg, without selecting an identity
    when several endpoints realize the same lengths. -/
def Earlier (a b : Nat × Nat) : Prop :=
  a.1+a.2 < b.1+b.2 ∨ (a.1+a.2 = b.1+b.2 ∧ a.1 ≤ b.1)

private def cmpLegs : Nat × Nat → Nat × Nat → Bool :=
  fun (a,b) (c,d) => (a+b < c+d) || (a+b == c+d && a ≤ c)

private theorem cmp_iff (a b) : cmpLegs a b = true ↔ Earlier a b := by
  simp [cmpLegs, Earlier]

private theorem cmp_trans (a b c) (h : cmpLegs a b = true) (g : cmpLegs b c = true) :
    cmpLegs a c = true := by
  simp only [cmp_iff,Earlier] at *
  omega

private theorem cmp_total (a b) : (cmpLegs a b || cmpLegs b a) = true := by
  simp only [Bool.or_eq_true,cmp_iff,Earlier]
  omega

private def candidates (es : List (α × α)) (x y : α) :=
  (distances es x).filterMap fun (z,a) => ((distances es y).lookup z).map fun b => (a,b)

/-- Any common path pair is matched or improved by a pair considered
    by the executable. The right lookup keeps only the first occurrence. -/
private theorem candidate_le {es : List (α × α)} {x y : α} {p : Nat × Nat}
    (h : Shared es x y p) : ∃ q ∈ candidates es x y, Earlier q p := by
  obtain ⟨z,hx,hy⟩ := h
  obtain ⟨a,ha,ea⟩ := hx.lookup_le
  obtain ⟨b,hb,eb⟩ := hy.lookup_le
  refine ⟨(a,b),List.mem_filterMap.mpr ⟨(z,a),lookup_mem ea,by simp [eb]⟩,?_⟩
  simp only [Earlier]
  omega

private theorem candidate_sound {es : List (α × α)} {x y : α} {p : Nat × Nat}
    (h : p ∈ candidates es x y) : Shared es x y p := by
  obtain ⟨⟨z,a⟩,hx,hy⟩ := List.mem_filterMap.mp h
  simp at hy
  obtain ⟨b,hb,rfl⟩ := hy
  exact ⟨z,distances_sound hx,distances_sound (lookup_mem hb)⟩

private theorem nearest_optimal {es : List (α × α)} {x y : α} {p : Nat × Nat}
    (found : nearest (distances es x) (distances es y) = some p) :
    Shared es x y p ∧ ∀ q, Shared es x y q → Earlier p q := by
  let cs := candidates es x y
  change (cs.mergeSort cmpLegs).head? = some p at found
  obtain ⟨tail,h⟩ := List.head?_eq_some_iff.mp found
  have perm := List.mergeSort_perm cs cmpLegs
  have sorted := List.sorted_mergeSort cmp_trans cmp_total cs
  rw [h] at perm sorted
  refine ⟨candidate_sound (perm.mem_iff.mp (by simp)),?_⟩
  intro q hq
  obtain ⟨v,hv,le⟩ := candidate_le hq
  have least : Earlier p v := by
    rcases List.mem_cons.mp (perm.mem_iff.mpr hv) with rfl | inside
    · exact Or.inr ⟨rfl,Nat.le_refl _⟩
    exact (cmp_iff _ _).mp ((List.pairwise_cons.mp sorted).1 v inside)
  unfold Earlier at *
  omega

theorem nearest_iff (es : List (α × α)) (x y : α) (p : Nat × Nat) :
    nearest (distances es x) (distances es y) = some p ↔
      Shared es x y p ∧ ∀ q, Shared es x y q → Earlier p q := by
  refine ⟨nearest_optimal,?_⟩
  rintro ⟨hp,least⟩
  cases found : nearest (distances es x) (distances es y) with
  | none =>
    obtain ⟨v,hv,_⟩ := candidate_le hp
    have mem := (List.mergeSort_perm (candidates es x y) cmpLegs).mem_iff.mpr hv
    change ((candidates es x y).mergeSort cmpLegs).head? = none at found
    rw [List.head?_eq_none_iff.mp found] at mem
    contradiction
  | some q =>
    obtain ⟨hq,best⟩ := nearest_optimal found
    have a := best p hp
    have b := least q hq
    unfold Earlier at a b
    exact congrArg some (Prod.ext (by omega) (by omega))

theorem nearest_stable {lower actual upper : List (α × α)}
    (lo : lower ⊆ actual) (hi : actual ⊆ upper) {x y : α} {p : Nat × Nat}
    (a : nearest (distances lower x) (distances lower y) = some p)
    (b : nearest (distances upper x) (distances upper y) = some p) :
    nearest (distances actual x) (distances actual y) = some p := by
  rw [nearest_iff] at a b ⊢
  exact ⟨a.1.weaken lo,fun q h => b.2 q (h.weaken hi)⟩

private theorem Query.fields {q : Query k} {a : Result} (run : q.evaluate = .ok a) :
    let r := q.relation
    let x := distances (edges r false) q.source
    let y := distances (edges r false) q.target
    let x' := distances (edges r true) q.source
    let y' := distances (edges r true) q.target
    a.forwardDistance = exactDistance r.openWorld (x.lookup q.target) (x'.lookup q.target) ∧
    a.reverseDistance = exactDistance r.openWorld (y.lookup q.source) (y'.lookup q.source) ∧
    a.commonLegs = (if !r.openWorld && nearest x y == nearest x' y' then nearest x y else none) := by
  dsimp only [Query.evaluate] at run
  split at run <;> try contradiction
  split at run <;> try contradiction
  split at run <;> try contradiction
  split at run <;> try contradiction
  cases run
  exact ⟨rfl,rfl,rfl⟩

/-- A concrete graph contains every confirmed edge. An open graph may
    gain other edges without a finite upper bound. -/
structure Completion (r : Relation (α × α)) (actual : List (α × α)) : Prop where
  lower : edges r false ⊆ actual
  upper : r.openWorld = false → actual ⊆ edges r true

/-- The actual values returned by a successful typed query, including
    common legs, are shortest in every compatible finite graph. -/
theorem Query.optimal {q : Query k} {a : Result} (run : q.evaluate = .ok a)
    {actual : List (Entity k × Entity k)} (h : Completion q.relation actual) :
    (∀ n, a.forwardDistance = some n →
      Walk actual [q.source] q.target n ∧ ∀ m, Walk actual [q.source] q.target m → n ≤ m) ∧
    (∀ n, a.reverseDistance = some n →
      Walk actual [q.target] q.source n ∧ ∀ m, Walk actual [q.target] q.source m → n ≤ m) ∧
    (∀ p, a.commonLegs = some p →
      Shared actual q.source q.target p ∧ ∀ v, Shared actual q.source q.target v → Earlier p v) := by
  obtain ⟨fwd,rev,common⟩ := Query.fields run
  refine ⟨fun n found => (distances_iff ..).mp ?_, fun n found => (distances_iff ..).mp ?_,
    fun p found => (nearest_iff ..).mp ?_⟩
  · exact exact_stable h.lower h.upper (fwd.symm.trans found)
  · exact exact_stable h.lower h.upper (rev.symm.trans found)
  · rw [common] at found
    split at found
    next yes =>
      obtain ⟨closed,equal⟩ := Bool.and_eq_true_iff.mp yes
      exact nearest_stable h.lower (h.upper (by simpa using closed)) found
        ((eq_of_beq equal).symm.trans found)
    next => contradiction

/-- A partially resolved relation may still contain uncertain edges.
    An earlier closed record cannot be reopened by refinement. -/
structure Refines (old new : Relation (α × α)) : Prop where
  lower : edges old false ⊆ edges new false
  closed : old.openWorld = false → new.openWorld = false
  upper : old.openWorld = false → edges new true ⊆ edges old true

omit [DecidableEq α] in
private theorem nested (r : Relation (α × α)) : edges r false ⊆ edges r true := by
  intro e h
  simp [edges] at h ⊢
  exact ⟨h.1,.inl h.2⟩

private theorem exact_permitted {ow : Bool} {l u : Option Nat} {n : Nat}
    (ans : exactDistance ow l u = some n) : ow = false ∨ n = 1 := by
  unfold exactDistance at ans
  split at ans
  next h => simpa [ans] using (Bool.and_eq_true_iff.mp h).2
  next => contradiction

private theorem exact_retained {old new : Bool} {n : Nat}
    (closed : old = false → new = false) {l u : Option Nat}
    (ans : exactDistance old l u = some n) :
    exactDistance new (some n) (some n) = some n := by
  rcases exact_permitted ans with h | h
  · simp [exactDistance,closed h]
  · simp [exactDistance,h]

/-- A second successful query for the same endpoints cannot lose or
    change a reported distance even if other edges remain undecided. -/
theorem Query.refinement {x y : Entity k} {r s : Relation (Entity k × Entity k)}
    {a b : Result} (old : (Query.mk x y r).evaluate = .ok a)
    (new : (Query.mk x y s).evaluate = .ok b) (h : Refines r s) :
    (∀ n, a.forwardDistance = some n → b.forwardDistance = some n) ∧
    (∀ n, a.reverseDistance = some n → b.reverseDistance = some n) ∧
    (∀ p, a.commonLegs = some p → b.commonLegs = some p) := by
  have lo : Completion r (edges s false) :=
    ⟨h.lower,fun hr _ he => h.upper hr (nested s he)⟩
  have hi : Completion r (edges s true) :=
    ⟨fun _ he => nested s (h.lower he),h.upper⟩
  obtain ⟨f₁,r₁,c₁⟩ := Query.optimal old lo
  obtain ⟨f₂,r₂,c₂⟩ := Query.optimal old hi
  obtain ⟨f,r',c⟩ := Query.fields old
  obtain ⟨F,R,C⟩ := Query.fields new
  dsimp only at f₁ r₁ c₁ f₂ r₂ c₂ f r' c F R C
  refine ⟨?_,?_,?_⟩
  · intro n hn
    rw [F,(distances_iff ..).mpr (f₁ n hn),(distances_iff ..).mpr (f₂ n hn)]
    exact exact_retained h.closed (f.symm.trans hn)
  · intro n hn
    rw [R,(distances_iff ..).mpr (r₁ n hn),(distances_iff ..).mpr (r₂ n hn)]
    exact exact_retained h.closed (r'.symm.trans hn)
  · intro p hp
    rw [C,(nearest_iff ..).mpr (c₁ p hp),(nearest_iff ..).mpr (c₂ p hp)]
    rw [c] at hp
    split at hp
    next yes =>
      have closed := h.closed (by simpa using (Bool.and_eq_true_iff.mp yes).1)
      simp [closed]
    next => contradiction

end LexKernel.Reachability
