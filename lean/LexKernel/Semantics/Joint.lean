import LexKernel.NormativeIR.Joint
import LexKernel.Semantics.Grounding
import LexKernel.Semantics.Specialize

namespace LexKernel.Grounding.Joint
open Lean

/-- Producer and observation keys have disjoint namespaces. User identifiers
    occupy JSON fields, never a delimiter-separated path. -/
def address (scope key : String) : String := (toJson [scope,key]).compress

def Instance.observation (row : Instance) (key : String) := address row.scope key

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
    interpretiveCommitments := r.interpretiveCommitments ++ (contexts.head?.map (·.commitments)).getD []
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
private def validate (row : Instance) (r : StatutoryRule) (contexts : List Context) :
    Except String Unit := do
  if contexts.isEmpty then throw "empty joint precondition"
  if r.transition.isSome || r.scopedEffect.isSome || r.grouping.isSome || r.mutatis.isSome ||
      r.delegatedFrom.isSome || r.derivedFrom.isSome then throw ("unsupported joint effect: " ++ r.id)
  for ctx in contexts do
    let keys := ((row :: ctx.imports).flatMap (·.keys)).map Prod.fst ++ ctx.absent
    unless keys.Nodup && (ctx.owners.map Prod.fst).Nodup && (ctx.fixed.map Prod.fst).Nodup do
      throw "ambiguous joint source"
    for (_,owner) in ctx.owners do
      if let some scope := owner then
        unless ctx.imports.any (·.scope == scope) do throw "unbound joint observation"
    let used := r.conclusions ++ r.rebuts ++ r.leaves.filterMap fun
      | .judgment k | .supportedBy _ k => some k
      | _ => none
    for k in used do
      if let .institution .. := k then
        unless keys.contains k do throw ("unbound joint judgment: " ++ r.id)

/-- Instantiate only registered families, retaining original source records.
    The final package passes through the ordinary checked compiler. -/
def instantiate (registry : List StatutePackage) (profiles : List Profile)
    (families : List Family) (join : Join) (input : List Row) :
    Except String (List StatutePackage × List Instance) := do
  if (input.map (·.scope)).any isBlankString then throw "blank joint scope"
  if input.isEmpty then throw "empty joint domain"
  let rows ← input.mapM (·.bind families profiles)
  let domain ← keyed (k := .scope) {rows} (fun r => ⟨r.scope⟩)
  let all ← domain.domain
  unless (all.map (fun r => (r.profile,r.object))).Nodup do throw "duplicate joint object"
  let registryRules ← checkedRules registry
  for row in all do
    unless row.rules.all (fun id => registryRules.any (·.id == id)) do throw "missing registered rule"
  let mut packages := []
  for m in registry do
    let mut rules := []
    for r in m.rules do
      let selected := all.filter (·.rules.contains r.id)
      if selected.isEmpty then continue
      let plans ← selected.mapM fun row => do
        let contexts ← join all row r.id
        if contexts.any (·.isEmpty) then throw "empty joint alternatives"
        validate row r contexts.flatten
        return (row,contexts)
      let group ← keyed (k := .scope) {rows := plans} (fun p => ⟨p.1.scope⟩)
      let instances ← group.instantiate fun _ (row,contexts) => copy row r contexts
      rules := rules ++ instances
    if rules.isEmpty then continue
    if !m.aggregateCaps.isEmpty || !m.mutexes.isEmpty || !m.stipulable.isEmpty ||
        !m.inputs.all (fun | .retired .. => true | _ => false) then throw "unsupported joint package"
    packages := {m with rules,inputs := []} :: packages
  let claims := (packages.flatMap (·.rules)).flatMap StatutoryRule.claims
  for r in packages.flatMap (·.rules) do
    for leaf in r.leaves do
      if let .judgment k := leaf then
        unless claims.contains k.canonical do throw ("missing joint producer: " ++ r.id)
  return (packages.reverse,all)

end LexKernel.Grounding.Joint
