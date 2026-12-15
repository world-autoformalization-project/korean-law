import LexKernel.Semantics.Justification

/-! Authoring API for a selected program. No case input can declare a warrant. -/
namespace LexKernel.Semantics.StatutoryArguments
open Justification

/-- A reading may depend on a particular enacted path. Only an explicit additional
    permission lets it participate in the derivation of a statutory judgment or
    challenge a named inference. Neither operation invalidates a norm. -/
inductive Permission where
  | read
  | supply (target : Judgment) (op : InterpretiveOp) (direction : EffectDirection)
  | challenge (rule : String) (op : InterpretiveOp) (direction : EffectDirection)
  deriving DecidableEq

structure Warrant where
  argument : String
  producer : String
  key : Judgment
  permission : Permission := .read

private structure Plan where
  argument : Argument
  paths : List (String × Judgment)
  findings : List (EvidenceRef × Finding)
  defeats : List Nat

private def Target.ruleName : Justification.Target → Option String
  | .inference id | .undercut id => some id
  | _ => none

private def observation (p : Program) (c : Case) (ref : EvidenceRef) :
    Except String (Option (EpistemicStatus String)) := do
  let key := match ref with | .fact k | .slot k => k
  if (c.assessment key).isSome || (p.rules ++ p.editions).any (fun r =>
      r.leaves.any (fun | .slot (.legal id _) => id == key | _ => false)) then
    throw ("legal assessment used as evidence: " ++ key)
  match ref with
  | .fact k =>
    if (c.fact k).isSome && (evidence c k).isNone then throw ("expected boolean evidence: " ++ k)
    return evidence c k
  | .slot k => return c.slot k

/-- The public case builder checks all of these references. Defend the
    lower-level API too. An out-of-range lookup in a hand-assembled graph
    could otherwise name a newly appended row after extension. -/
private def checkSelection (p : Program) (c : Case) : Except String Unit := do
  let ids := p.rules.map (·.id)
  let active := fun (r : StatutoryRule) =>
    let date := c.anchor r.anchor
    r.source.startDate.le date && (r.source.endDate.map (date.lt ·)).getD true
  unless ids.eraseDups == ids && p.rules.all active &&
      (p.editions.isEmpty || (p.editions.filter active).map (·.id) == ids) do
    throw "stale or ambiguous statutory selection"
  for r in p.rules do
    unless (r.claims ++ r.rebuts.map Judgment.canonical).all p.keys.contains do
      throw "unbound statutory conclusion"
    for leaf in r.leaves do
      match leaf with
      | .normValid id =>
        unless ids.contains id || p.editions.any (·.id == id) || p.closedSlice do
          throw ("unknown norm: " ++ id)
      | .judgment k | .supportedBy _ k =>
        unless p.keys.contains k.canonical do throw "unbound statutory premise"
      | _ => pure ()

private def prepare (p : Program) (c : Case) (ctx : Context) (d : Dispute)
    (ws : List Warrant) : Except String (List Plan) := do
  if !d.arguments.isEmpty then checkSelection p c
  unless d.evidence.isEmpty do throw "integrated arguments read the case record"
  let laws := p.rules.map (·.id)
  let reserved := laws ++ p.editions.map (·.id) ++ p.origins.map Prod.fst
  let statutory := p.keys ++ p.editions.flatMap StatutoryRule.claims
  let args := d.arguments.map (·.id)
  let ids := laws ++ args
  unless args.eraseDups == args && !args.any isBlankString do throw "ambiguous argument"
  let keys := p.keys ++ d.arguments.map (·.conclusion.canonical)
  for a in d.arguments do
    if reserved.contains a.id || reserved.contains a.inference || isBlankString a.inference then
      throw "reserved or empty inference"
    unless a.premises.all (fun k => keys.contains k.canonical) do throw "missing premise"
    if statutory.contains a.conclusion.canonical &&
        !ws.any (fun w => w.argument == a.id && match w.permission with
          | .supply target .. => target.canonical == a.conclusion.canonical
          | _ => false) then
      throw "statutory conclusion requires an explicit warrant"
  for w in ws do
    let some a := d.arguments.find? (·.id == w.argument) | throw "unbound warrant"
    let some source := p.rules.find? (·.id == w.producer) | throw "unavailable warrant"
    unless source.claims.contains w.key.canonical do throw "unbound warrant path"
    match w.permission with
    | .read => pure ()
    | .challenge id op direction =>
      let some target := p.rules.find? (·.id == id) | throw "unknown challenge target"
      unless allowInterpretiveOp target.regime op direction do
        throw ("interpretation not permitted at " ++ target.id)
      unless target.rank.level ≤ source.rank.level &&
          d.attacks.any (fun e => e.attacker == a.id && Target.ruleName e.target == some id) do
        throw "insufficient or unused challenge warrant"
    | .supply target op direction =>
      let k := target.canonical
      unless k == a.conclusion.canonical && p.rules.any (·.claims.contains k) &&
          p.rules.all (fun r =>
        !r.claims.contains k || decide (r.rank.level ≤ source.rank.level)) do
        throw "insufficient or unused supply warrant"
      -- The permission adds a public route. A more permissive producer of
      -- the same judgment must not mask a restriction on another route.
      for r in p.rules do
        if r.claims.contains k && !allowInterpretiveOp r.regime op direction then
          throw ("interpretation not permitted at " ++ r.id)
  let pathsFor := fun id =>
    ((ws.filter (·.argument == id)).map fun w => (w.producer,w.key.canonical)).eraseDups
  let targets := fun (a : Argument) (t : Justification.Target) =>
    t.hitsWith a (pathsFor a.id)
  for edge in d.attacks do
    unless args.contains edge.attacker do throw "unknown argument attacker"
    unless d.arguments.any (targets · edge.target) || ws.any (fun w =>
        w.argument == edge.attacker && match w.permission with
          | .challenge id .. => Target.ruleName edge.target == some id
          | _ => false) do throw "unbound or unwarranted attack"
  for pref in d.preferences do
    unless ids.contains pref.stronger && ids.contains pref.weaker &&
        pref.stronger != pref.weaker && !isBlankString pref.ground do throw "invalid preference"
  let indexed := ids.zip (List.range ids.length)
  d.arguments.mapM fun a => do
    let findings ← a.evidenceReferences.mapM fun k => do
      return (k, ← assess d.burdens ctx k (← observation p c k))
    let defeats := indexed.filterMap fun (id,i) =>
      let hits := fun e => match d.arguments.find? (·.id == id) with
        | some b => targets b e
        | none => Target.ruleName e == some id
      if d.attacks.any (fun e => e.attacker == a.id && hits e.target &&
          !e.blocked ctx d.preferences id) then some i else none
    return ⟨a, pathsFor a.id, findings, defeats⟩

/-- Rebuttals follow a judgment onto every new private witness. A witness
    itself has exactly one producer. Native judgment indices never move. -/
private def extend (base : CoreProgram) (plans : List Plan) (layer : EvalLayer) : CoreProgram :=
  let additions := ((plans.map (·.argument.conclusion.ir)).filter
    (!base.judgments.contains ·)).eraseDups
  let publicKeys := base.judgments ++ additions
  let pathKey := fun (id : String) (k : Judgment) =>
    JudgmentKeyIR.supportPath id (publicKeys.indexOf k.ir)
  let paths := ((plans.flatMap fun x =>
    pathKey x.argument.id x.argument.conclusion :: x.paths.map (fun (id,k) => pathKey id k)).filter
    (!base.judgments.contains ·)).eraseDups
  let keys := publicKeys ++ paths
  let witnesses := paths.zip (List.range paths.length)
  let augment := fun (r : CoreRule) =>
    let extra := fun (test : String → Nat → Bool) => witnesses.filterMap fun
      | (.supportPath id j,n) => if test id j then some (publicKeys.length+n) else none
      | _ => none
    { r with
      conclusions := r.conclusions ++ extra (fun id j => id == r.id && r.conclusions.contains j)
      rebuts := r.rebuts ++ extra (fun _ j => r.rebuts.contains j) }
  let rows := plans.map fun x =>
    let a := x.argument
    let asserted := x.findings.foldl (fun v (_,f) =>
      k3And2 v (f.read layer)) Truth3.tTrue
    let premises := a.premises.map Judgment.ir ++ x.paths.map (fun (id,k) => pathKey id k)
    let pre := premises.foldl (fun acc k =>
      acc.cAnd (.atom (.judgment (keys.indexOf k)))) (CoreCond.cConst (.ok asserted))
    { id := a.id, rankLevel := 0, proponent := a.id, pre, exc := none
      conclusions := [keys.indexOf a.conclusion.ir], excludes := x.defeats
      invalidates := [], rebuts := [] : CoreRule }
  ⟨(base.rules ++ rows).map augment, keys⟩

structure Resolution where
  /-- Compiled graph for procedural closure. Indices are shared by all layers. -/
  program : CoreProgram
  decision : Decision
  findings : List (String × List (EvidenceRef × Finding))

private def evaluate (p : Program) (c : Case) (plans : List Plan) : Resolution :=
  let c := c.atRecord
  let env := p.environment c
  let run := fun layer =>
    let prog := extend (p.historyLayer c layer) plans layer
    (prog,refEvalProgram prog env layer)
  let adj := run .adjudicative
  let last := if c.procedure == .civilPleading then run .pleadingClosure else adj
  ⟨last.1, ⟨(run .epistemic).2,adj.2,last.2⟩,plans.map fun x => (x.argument.id,x.findings)⟩

/-- Use the program selected by buildProgram for this case. Statutory and
    argument dependencies, including cycles, share one current WFS per layer. -/
def resolve (p : Program) (c : Case) (ctx : Context) (d : Dispute)
    (warrants : List Warrant := []) : Except String Resolution := do
  return evaluate p c (← prepare p c.atRecord ctx d warrants)

/-- Select and validate all declarations against the same case as the joint
    decision. Unchecked external judgment assertions are excluded here. -/
def resolveCase (laws : List StatutePackage) (c : Case) (ctx : Context) (d : Dispute)
    (warrants : List Warrant := []) : Except String Resolution := do
  unless c.stipulations.isEmpty do throw "external judgment in argument network"
  resolve (← buildProgram laws c) c ctx d warrants

private def Resolution.result (r : Resolution) : EvalLayer → RefEvalResult
  | .epistemic => r.decision.epistemic
  | .adjudicative => r.decision.adjudicative
  | .pleadingClosure => r.decision.closure

def Resolution.lookup (r : Resolution) (l : EvalLayer) (k : Judgment) : Except String Truth3 := do
  let keys := r.program.judgments
  unless keys.contains k.ir do throw "unknown judgment"
  return (r.result l).judgmentTruth r.program (keys.indexOf k.ir)

def Resolution.status (r : Resolution) (l : EvalLayer) (id : String) : Except String Truth3 := do
  let ids := r.program.rules.map (·.id)
  unless ids.contains id do throw "unknown producer"
  return (r.result l).ruleTruth (ids.indexOf id)

/-- Use the combined rule count when reading a private witness. No other
    producer or stipulated judgment can discharge this query. -/
def Resolution.support (r : Resolution) (l : EvalLayer) (id : String) (k : Judgment) :
    Except String Truth3 := do
  let some row := r.program.rules.find? (·.id == id) | throw "unknown producer"
  let keys := r.program.judgments
  let j := keys.indexOf k.ir
  unless keys.contains k.ir && row.conclusions.contains j do throw "unknown path"
  let path := JudgmentKeyIR.supportPath id j
  if keys.contains path then return (r.result l).judgmentTruth r.program (keys.indexOf path)
  r.status l id

private theorem extend_empty (base : CoreProgram) (l : EvalLayer) :
    extend base [] l = base := by
  simp [extend, List.eraseDups, List.eraseDups.loop]

theorem conservative (p : Program) (c : Case) (ctx : Context) :
    (resolve p c ctx {arguments := [], attacks := []}).toOption.map Resolution.decision =
      some (p.historyDecision c) := by
  change some (evaluate p c []).decision = _
  simp only [evaluate, extend_empty, Program.historyDecision]
  split <;> rfl

private theorem premises_wf (keys premises : List JudgmentKeyIR) (body : CoreCond) (h : body.wf) :
    (premises.foldl (fun acc k =>
      acc.cAnd (.atom (.judgment (keys.indexOf k)))) body).wf := by
  induction premises generalizing body with
  | nil => exact h
  | cons k ks ih => exact ih _ ⟨⟨h,True.intro⟩,.inl rfl⟩

private theorem extend_wf (base : CoreProgram) (plans : List Plan) (l : EvalLayer)
    (h : base.wf) : (extend base plans l).wf := by
  intro row hr
  simp only [extend, List.mem_map, List.mem_append] at hr
  obtain ⟨r,hr,rfl⟩ := hr
  rcases hr with hb | ⟨x,_,rfl⟩
  · exact h r hb
  · exact ⟨premises_wf _ _ _ (.inl rfl), True.intro⟩

/-- The extra conditions preserve the premise required by the universal WFS
    theorem even if the signed graph has cycles. -/
theorem resolution_wf (p : Program) (c : Case) (ctx : Context) (d : Dispute)
    (ws : List Warrant) (r : Resolution) (h : resolve p c ctx d ws = .ok r)
    (base : ∀ l, (p.historyLayer c.atRecord l).wf) : r.program.wf := by
  unfold resolve at h
  cases h' : prepare p c.atRecord ctx d ws with
  | error e => rw [h'] at h; contradiction
  | ok plans =>
    rw [h'] at h
    change Except.ok (evaluate p c plans) = Except.ok r at h
    cases h
    simp only [evaluate]
    split <;> exact extend_wf _ _ _ (base _)

end LexKernel.Semantics.StatutoryArguments
