import LexKernel.Semantics.GroundingProofs
import LexKernel.Semantics.Declarations
import LexKernel.NormativeIR.Joint
import LexKernel.Semantics.Grounding
import LexKernel.Semantics.Specialize

namespace LexKernel.Grounding.Joint
open Lean

/-- Closed-domain terms of one principal must be provably disjoint in
    the admitted record. A hidden end cannot settle their relative order. -/
def checkTerms (families : List Family) (rows : List Instance) (c : Case) : Except String Unit := do
  let event := c.atRecord.timeline.event
  for f in families do
    let some spec := f.exclusive | continue
    let terms := rows.filter (·.profile == f.name)
    let apart := fun (a b : Instance) =>
      (event (a.observation spec.ends)).any fun stop =>
        (event (a.observation spec.begins)).any (·.lt stop) &&
        (event (b.observation spec.begins)).any (stop.le ·)
    for a in terms do
      for b in terms do
        if a.scope != b.scope && (← a.get spec.principal) == (← b.get spec.principal) &&
            !apart a b && !apart b a then throw ("overlapping or undated terms: " ++ a.scope ++ ", " ++ b.scope)

/-- Unbound institutional roles and concrete parties have disjoint wire
    representations, including a caller ID that itself looks encoded. -/
private def Instance.actor (row : Instance) (role : String) : String :=
  match row.bindings.find? (fun a => a.role == role && a.kind == .party) with
  | some a => if a.id.startsWith "[" then address "entity" a.id else a.id
  | none => address "role" role

/-- Keep matter identifiers in declaration order, even if the caller
    permutes the role bindings. -/
private def Instance.action (row : Instance) (t : ActionTerm) : ActionTerm :=
  let matter := row.matter.map fun (role,id) => ("binding." ++ role,id)
  {bindAction row.scope row.bindings t with qualifiers := ("caseScope",row.scope) :: (matter ++ t.qualifiers)}

private def Instance.position (row : Instance) : Position → Position
  | .claim a b t => .claim (row.actor a) (row.actor b) (row.action t)
  | .duty a b t => .duty (row.actor a) (row.actor b) (row.action t)
  | .privilege a b t => .privilege (row.actor a) (row.actor b) (row.action t)
  | .noRight a b t => .noRight (row.actor a) (row.actor b) (row.action t)
  | .power a b t => .power (row.actor a) (row.actor b) (row.action t)
  | .liability a b t => .liability (row.actor a) (row.actor b) (row.action t)
  | .immunity a b t => .immunity (row.actor a) (row.actor b) (row.action t)
  | .disability a b t => .disability (row.actor a) (row.actor b) (row.action t)

theorem position_scope (a b : Instance) (x y : Position)
    (h : canonicalPosition (a.position x) = canonicalPosition (b.position y)) :
    a.scope = b.scope := by
  let first := fun p : Position => (positionParts p).2.2.2.qualifiers.head?
  have origin : ∀ (r : Instance) (p : Position),
      first (canonicalPosition (r.position p)) = some ("caseScope",r.scope) := by
    intro r p; cases p <;> rfl
  have eq := congrArg first h
  rw [origin,origin] at eq
  exact (Prod.mk.inj (Option.some.inj eq)).2

private def Instance.key (row : Instance) : Judgment → Judgment
  | .position p => .position (row.position p)
  | .validity act status => .validity (address row.scope act) status
  | .finding act q yes => .finding (address row.scope act) (q.bindParty row.actor) yes
  | k => (row.keys.lookup k).getD k

private def datePoint (f : String → String) : DatePoint → DatePoint
  | .event k => .event (f k)
  | a => a

private def temporal (f : String → String) : TemporalEffect → TemporalEffect
  | .dayLE a b n => .dayLE (datePoint f a) (datePoint f b) n
  | .nextDay keys event => .nextDay (keys.map f) (event.map f)
  | .onOrBefore a b => .onOrBefore (f a) (f b)
  | .elapsed k n => .elapsed (f k) n
  | .window a b n m => .window (f a) (f b) n m
  | .duration n => .duration n

private def value (f : String → String) : {u : Dimension} → ValueExpr u → ValueExpr u
  | _, .const x => .const x
  | _, .input k => .input (f k)
  | _, .count k cs => .count (f k) cs
  | _, .add a b => .add (value f a) (value f b)
  | _, .least a b => .least (value f a) (value f b)
  | _, .greatest a b => .greatest (value f a) (value f b)
  | _, .scale a n => .scale (value f a) n
  | _, .divFloor a n h => .divFloor (value f a) n h
  | _, .applyRate a b => .applyRate (value f a) (value f b)
  | _, .percentToBps a => .percentToBps (value f a)
  | _, .ifAbsent k a b => .ifAbsent (f k) (value f a) (value f b)
  | _, .lookup t col k a => .lookup t col (f k) (if a == "asOf" then a else f a)

private def Context.observation (ctx : Context) (row : Instance) (k : String) : String :=
  match ctx.owners.lookup k with
  | some (some scope) => address scope k
  | some none => (toJson ["unavailable",row.scope,k]).compress
  | none => row.observation k

private def truth (b : Bool) := ConditionExpr.cmp (u := .scalar) .eq (.const 0) (.const (if b then 0 else 1))

private def condition (row : Instance) (ctx : Context) : ConditionExpr → ConditionExpr
  | .fact k label std who role fallback =>
    match ctx.fixed.lookup k with
    | some b => truth b
    | none => .fact (ctx.observation row k) label std who role fallback
  | .slot s => .slot (s.rename (ctx.observation row s.id))
  | .absent k => .absent (ctx.observation row k)
  | .cmp op a b => .cmp op (value (ctx.observation row) a) (value (ctx.observation row) b)
  | .temporal t => .temporal (temporal (ctx.observation row) t)
  | .normValid id => .normValid (address row.scope id)
  | .judgment k =>
    if ctx.absent.contains k then truth false else
    let owner := (ctx.imports.find? fun r => (r.keys.lookup k).isSome).getD row
    .judgment (owner.key k)
  | .supportedBy id k =>
    if ctx.absent.contains k then truth false else
    let owner := (ctx.imports.find? fun r => r.rules.contains id).getD row
    .supportedBy (address owner.scope id) (owner.key k)
  | .neg x => .neg (condition row ctx x)
  | .both a b => .both (condition row ctx a) (condition row ctx b)
  | .either a b => .either (condition row ctx a) (condition row ctx b)
  | .guarded keys a b =>
    if keys.any (fun k => (ctx.fixed.lookup k).isSome) then condition row ctx a
    else
      -- An absent optional source exports no name. Keep any remaining
      -- observation keys and stipulated judgments of the detailed branch.
      let bound := keys.filter (fun k => ctx.owners.lookup k != some none)
      .guarded (bound.map (ctx.observation row)) (condition row ctx a) (condition row ctx b)
  | .clause k a => .clause k (condition row ctx a)

private def obligation (row : Instance) (s : ObligationSpec) : ObligationSpec :=
  let mapped := s.mapKeys row.observation (address row.scope) row.key
  {mapped with
    duty := row.position s.duty, objectId := dutyObject row.keys row.bindings s
    transfers := mapped.transfers.map fun t =>
      {t with debtor := row.actor t.debtor, creditor := row.actor t.creditor}}

/-- Keep a power on every syntactic arm of an immediate exercise.
    Even a constant-false final alternative would violate that invariant. -/
private def choose (xs : List Context) (f : Context → ConditionExpr) :=
  match xs with
  | [] => truth false
  | x :: rest => rest.foldl (fun a b => .either a (f b)) (f x)

private theorem choose_preserves (p : Program) (c : Case) (layer : Semantics.EvalLayer)
    (who : String) (posState negState : List Bool) (xs : List Context) (f : Context → ConditionExpr) :
    let eval := fun e => Semantics.evalCondPolarity (p.compile c layer) (p.environment c)
      layer who false posState negState (p.lower c layer who false e)
    eval (choose xs f) = match xs with
      | [] => .ok .tFalse
      | x :: rest => rest.foldl (fun a b => Semantics.abOr a (eval (f b))) (eval (f x)) := by
  cases xs with
  | nil => simp only [choose,truth,Program.lower,Semantics.eval_observation]; rfl
  | cons x rest =>
    simp only [choose]
    generalize f x = init
    induction rest generalizing init with
    | nil => rfl
    | cons y ys ih =>
      simp only [List.foldl, ih, Program.lower, Semantics.eval_cOr]

private def copy (row : Instance) (r : StatutoryRule) (requirements : List (List Context)) : StatutoryRule :=
  let contexts := requirements.flatten
  let f := row.observation
  let producer := address row.scope
  let norm := fun (n : NormRef) => NormRef.mk ⟨address row.scope n.id.name⟩ (row.key n.key)
  let refs := r.references.flatMap fun id =>
    if row.rules.contains id then [producer id] else
    contexts.flatMap fun c => c.imports.filterMap fun owner =>
      if owner.rules.contains id then some (address owner.scope id) else none
  {r with
    id := producer r.id
    norms := r.norms.map norm, normPremises := r.normPremises.map norm
    references := refs.eraseDups
    interpretiveCommitments := r.interpretiveCommitments ++ contexts.flatMap Context.commitments
    pre := expand .every requirements (fun choices => choose choices (fun ctx => condition row ctx r.pre))
    exc := r.exc.map fun x => expand .someMember contexts (fun ctx => condition row ctx x)
    primary := row.key r.primary, additional := r.additional.map row.key, rebuts := r.rebuts.map row.key
    overrides := r.overrides.map fun e => {e with target := producer e.target}
    anchor := if r.anchor == "asOf" then r.anchor else f r.anchor
    roster := r.roster.map fun spec => {spec with id := f spec.id}
    temporal := r.temporal.map (temporal f)
    obligation := r.obligation.map (obligation row)
    exerciseAt := r.exerciseAt.map f, establishedAt := r.establishedAt.map f
    outputs := r.outputs.map fun (k,v) => (k,value f v)}

theorem copied_source (row : Instance) (r : StatutoryRule) (cs : List (List Context)) :
    (copy row r cs).source = r.source := rfl

theorem copied_commitments (row : Instance) (r : StatutoryRule) (cs : List (List Context))
    (note : Commitment) :
    note ∈ (copy row r cs).interpretiveCommitments ↔ note ∈ r.interpretiveCommitments ∨
      ∃ ctx ∈ cs.flatten, note ∈ ctx.commitments := by
  simp only [copy,List.mem_append,List.mem_flatMap]

theorem joined_precondition (row : Instance) (r : StatutoryRule) (cs : List (List Context))
    (p : Program) (c : Case) (layer : Semantics.EvalLayer)
    (posState negState : List Bool) :
    let eval := fun e => Semantics.evalCondPolarity (p.compile c layer) (p.environment c)
      layer r.proponent false posState negState (p.lower c layer r.proponent false e)
    eval (copy row r cs).pre =
      cs.foldr (fun choices acc =>
        Semantics.abAnd (match choices with
          | [] => .ok .tFalse
          | x :: rest => rest.foldl (fun a b => Semantics.abOr a (eval (condition row b r.pre)))
              (eval (condition row x r.pre))) acc) (.ok .tTrue) := by
  simp only [copy, expansion_preserves, choose_preserves]

/-- A join cannot generate vacuous authorizations, mix two origins for
    one predicate, import an unregistered predicate or leave a free key. -/
private def validateLinks (row : Instance) (r : StatutoryRule) (contexts : List Context) :
    Except String Unit := do
  if contexts.isEmpty then throw "empty joint precondition"
  if r.transition.isSome || r.scopedEffect.isSome || r.grouping.isSome || r.mutatis.isSome ||
      r.delegatedFrom.isSome || r.derivedFrom.isSome || !r.revisions.isEmpty then throw ("unsupported joint effect: " ++ r.id)
  for ctx in contexts do
    let keys := ((row :: ctx.imports).flatMap (·.keys)).map Prod.fst ++ ctx.absent
    unless keys.Nodup && (ctx.owners.map Prod.fst).Nodup && (ctx.fixed.map Prod.fst).Nodup do
      throw "ambiguous joint source"
    for (_,owner) in ctx.owners do
      if let some scope := owner then
        unless ctx.imports.any (·.scope == scope) do throw "unbound joint observation"
    let used := r.leaves.filterMap fun
      | .judgment k | .supportedBy _ k => some k
      | _ => none
    for k in used do
      if let .institution .. := k then
        unless keys.contains k do throw ("unbound joint judgment: " ++ r.id)

/-- These keys are substituted by the declaring row. An imported or absent
    premise cannot also bind an output, rebuttal, norm or duty event. -/
def localKeys (r : StatutoryRule) : List Judgment :=
  let events := r.obligation.toList.flatMap fun s =>
    (s.performances ++ s.releases ++ s.transfers.map (·.path)).map (·.result) ++
      s.violation.toList.map Prod.snd
  r.conclusions ++ r.rebuts ++ (r.norms ++ r.normPremises).map NormRef.key ++ events

private def owns (row : Instance) : Judgment → Bool
  | k@(.institution ..) => (row.keys.lookup k).isSome
  | _ => true

/-- Check whole instances, including their bindings, rule lists and mapped
    predicates. A matching scope name alone does not identify an import. -/
def validate (domain : List Instance) (row : Instance) (r : StatutoryRule)
    (contexts : List Context) : Except String Unit :=
  if !(localKeys r).all (owns row) then .error ("unbound local judgment: " ++ r.id)
  else if domain.contains row && row.rules.contains r.id &&
      contexts.all (fun ctx => ctx.imports.all domain.contains) then
    validateLinks row r contexts
  else .error ("unregistered joint source: " ++ r.id)

theorem validate_closed {domain row r contexts} (h : validate domain row r contexts = .ok ()) :
    (∀ name args, Judgment.institution name args ∈ localKeys r →
      (row.keys.lookup (.institution name args)).isSome = true) ∧
    row ∈ domain ∧ r.id ∈ row.rules ∧
      ∀ ctx ∈ contexts, ∀ src ∈ ctx.imports, src ∈ domain := by
  unfold validate at h
  split at h
  · contradiction
  · rename_i localBound
    split at h
    · rename_i imports
      simp only [Bool.not_eq_true',Bool.not_eq_false,List.all_eq_true] at localBound
      refine ⟨fun name args member => localBound _ member,?_⟩
      simpa [and_assoc] using imports
    · contradiction

private def assemble (registry : List StatutePackage) (join : Join) (all : List Instance) :
    Except String (List StatutePackage) := do
  if all.isEmpty then throw "empty joint domain"
  let _ ← keyed (k := .scope) {rows := all} (fun r => ⟨r.scope⟩)
  unless (all.map (fun r => (r.profile,r.object))).Nodup do throw "duplicate joint object"
  let registryRules ← checkedRules registry
  for row in all do
    if row.rules.isEmpty || !decide row.rules.Nodup then throw "empty or duplicate joint producers"
    for id in row.rules do
      let some r := registryRules.find? (·.id == id) | throw ("missing registered rule: " ++ id)
      if r.derivedFrom.isSome then throw ("unsupported joint effect: " ++ id)
  let mut packages := []
  for m in registry do
    let mut rules := []
    for r in m.rules do
      let selected := all.filter (·.rules.contains r.id)
      if selected.isEmpty then continue
      let plans ← selected.mapM fun row => do
        let contexts ← join all row r.id
        if contexts.any (·.isEmpty) then throw "empty joint alternatives"
        validate all row r contexts.flatten
        return (row,contexts)
      let group ← keyed (k := .scope) {rows := plans} (fun p => ⟨p.1.scope⟩)
      let instances ← group.instantiate fun _ (row,contexts) => copy row r contexts
      rules := rules ++ instances
    if rules.isEmpty then continue
    if !m.aggregateCaps.isEmpty || !m.mutexes.isEmpty || !m.stipulable.isEmpty ||
        !m.inputs.all (fun | .retired .. => true | _ => false) then throw "unsupported joint package"
    packages := {m with rules,inputs := []} :: packages
  let _ ← checkedRules packages.reverse
  return packages.reverse

def expected (rows : List Instance) : List String :=
  rows.flatMap fun row => row.rules.map (address row.scope)

def producers (packages : List StatutePackage) :=
  (packages.flatMap StatutePackage.rules).map StatutoryRule.id

/-- The wire projection zips rows with the input in order. Production order
    may follow the registry, but every requested address occurs exactly once. -/
def Covers (input : List Row) (packages : List StatutePackage) (rows : List Instance) : Prop :=
  rows.map Instance.toRow = input ∧ rows ≠ [] ∧ (rows.map (·.scope)).Nodup ∧
  rows.all (fun row => !row.rules.isEmpty) = true ∧
  (expected rows).Nodup ∧ (expected rows).Perm (producers packages)

instance (input packages rows) : Decidable (Covers input packages rows) := by
  unfold Covers
  infer_instance

def instantiate (registry : List StatutePackage) (profiles : List Profile)
    (families : List Family) (join : Join) (input : List Row) :
    Except String (List StatutePackage × List Instance) :=
  match input.mapM (·.bind families profiles) with
  | .error e => .error e
  | .ok rows =>
    match assemble registry join rows with
    | .error e => .error e
    | .ok packages =>
      if Covers input packages rows then .ok (packages,rows)
      else .error "joint instantiation does not cover the submitted rows"

/-- Including the bind equation ties the producer lists to the registered
    families. A replay cannot substitute a different list for the same row. -/
theorem instantiate_covers {registry profiles families join input packages rows}
    (h : instantiate registry profiles families join input = .ok (packages,rows)) :
    input.mapM (·.bind families profiles) = .ok rows ∧ Covers input packages rows := by
  unfold instantiate at h
  split at h
  · contradiction
  · split at h
    · contradiction
    · split at h
      · cases h
        exact ⟨by assumption,by assumption⟩
      · contradiction

theorem Covers.producers_unique {input packages rows} (h : Covers input packages rows) :
    (producers packages).Nodup := by
  obtain ⟨_,_,_,_,unique,perm⟩ := h
  exact perm.nodup_iff.mp unique

theorem Covers.producer_iff {input packages rows} (h : Covers input packages rows) (id : String) :
    id ∈ producers packages ↔
      ∃ row ∈ rows, ∃ k ∈ row.rules, address row.scope k = id := by
  obtain ⟨_,_,_,_,_,perm⟩ := h
  rw [← perm.mem_iff]
  simp only [expected,List.mem_flatMap,List.mem_map]

/-- A successful expansion binds both the producer packages and the
    complete instances to their submitted rows and registered joins. -/
structure Expansion (registry : List StatutePackage) (profiles : List Profile)
    (families : List Family) (join : Join) (input : List Row) where
  private mk ::
  laws : List StatutePackage
  rows : List Instance
  replay : instantiate registry profiles families join input = .ok (laws,rows)

def expand (registry : List StatutePackage) (profiles : List Profile)
    (families : List Family) (join : Join) (input : List Row) :
    Except String (Expansion registry profiles families join input) :=
  match checked : instantiate registry profiles families join input with
  | .ok (laws,rows) => .ok ⟨laws,rows,checked⟩
  | .error msg => .error msg

end LexKernel.Grounding.Joint
