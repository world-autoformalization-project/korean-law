import LexKernel.Semantics.Justification
import LexKernel.Semantics.UnstipulatedProgram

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

/-- The declaration vocabulary authorizes a public read, never a witness
    or a new producer. External questions are already registered by the
    statutory compiler and remain open without direct stipulations. -/
private def declared (p : Program) :=
  p.externalPremises ++ p.editions.flatMap StatutoryRule.claims

def requested (d : Dispute) :=
  ((d.arguments.flatMap (·.premises)).map Judgment.canonical).eraseDups

def extraPremises (p : Program) (d : Dispute) :=
  let allowed := declared p
  (requested d).filter fun k => !p.keys.contains k && allowed.contains k

theorem extraPremises_iff (p : Program) (d : Dispute) (k : Judgment) :
    k ∈ extraPremises p d ↔ k ∈ requested d ∧ k ∉ p.keys ∧
      (k ∈ p.externalPremises ∨ ∃ r ∈ p.editions, k ∈ r.claims) := by
  simp [extraPremises,declared]

/-- Register only the public questions demanded by the argument network.
    No rule is imported and no new ground is stipulated. -/
def withPremises (p : Program) (d : Dispute) : Program :=
  let extra := extraPremises p d
  if extra.isEmpty then p else
    {p with
      keys := p.keys ++ extra
      uncovered := p.uncovered ++ coverageAt p.editions p.rules extra p.closedSlice}

theorem withPremises_unchanged (p : Program) (d : Dispute)
    (none : extraPremises p d = []) : withPremises p d = p := by
  simp [withPremises,none]

theorem withPremises_read (p : Program) (d : Dispute) (k : Judgment)
    (read : k ∈ extraPremises p d) :
    k ∈ (withPremises p d).keys ∧
      (withPremises p d).openPremise k =
        (p.openPremise k || (coverageAt p.editions p.rules (extraPremises p d) p.closedSlice).any
          (·.1 == k)) := by
  simp only [withPremises]
  split
  · rename_i empty
    simp [List.isEmpty_iff.mp empty] at read
  · simp [Program.openPremise, read, Bool.or_assoc]

theorem withPremises_retains (p : Program) (d : Dispute) :
    let q := withPremises p d
    q.rules = p.rules ∧ q.editions = p.editions ∧ q.origins = p.origins ∧
    q.externalPremises = p.externalPremises ∧ q.closedSlice = p.closedSlice ∧
    ∀ i, i < p.keys.length → q.keys[i]? = p.keys[i]? := by
  simp only [withPremises]
  split
  · simp
  · simp only [Program.origins, true_and]
    exact fun i h => List.getElem?_append_left h

private def observation (c : Case) : EvidenceRef → Option (EpistemicStatus String)
  | .fact k => evidence c k
  | .slot k => c.slot k

/-- Check channels before applying record visibility. A slice restricts
    legal support but cannot free a reserved observation name. -/
private def checkEvidence {laws raw slice} (s : UnstipulatedProgram laws raw slice)
    (d : Dispute) : Except String Unit := do
  let refs := (d.arguments.flatMap (·.evidenceReferences)).eraseDups
  if refs.isEmpty then return
  let declarations ← if slice.isEmpty then pure s.program.editions
    else expandMutatis (laws.flatMap (·.rules))
  let facts := refs.filterMap fun | .fact k => some k | _ => none
  let proofs := refs.filterMap fun | .slot k => some k | _ => none
  (ObservationKeys.ofRules declarations).checkEvidence raw facts proofs
    (laws.flatMap (·.inputs)) s.program.tables

private def prepare {laws raw slice} (s : UnstipulatedProgram laws raw slice) (ctx : Context) (d : Dispute)
    (ws : List Warrant) : Except String (List Plan) := do
  unless d.evidence.isEmpty do throw "integrated arguments read the case record"
  checkEvidence s d
  let p := s.program
  let c := raw.atRecord
  let laws := p.rules.map (·.id)
  let reserved := laws ++ p.editions.map (·.id) ++ p.origins.map Prod.fst
  let statutory := p.keys ++ declared p
  let args := d.arguments.map (·.id)
  let ids := laws ++ args
  unless args.eraseDups == args && !args.any isBlankString do throw "ambiguous argument"
  let keys := statutory ++ d.arguments.map (·.conclusion.canonical)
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
      return (k, ← assess d.burdens ctx k (observation c k))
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
  private mk ::
  /-- Exact statutory program underlying both sides of an audit. -/
  selection : Program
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
  ⟨p,last.1, ⟨(run .epistemic).2,adj.2,last.2⟩,plans.map fun x => (x.argument.id,x.findings)⟩

/-- Resolve a checked selection. The record is inferred from the selection,
    so it cannot be exchanged for another record at the same date. -/
def resolve {laws c slice} (s : UnstipulatedProgram laws c slice)
    (ctx : Context) (d : Dispute) (warrants : List Warrant := []) : Except String Resolution := do
  return evaluate (withPremises s.program d) c (← prepare s ctx d warrants)

/-- Argument evidence consults the ordered declarations, independently
    of how a source package was split into files. -/
theorem resolve_congr {a b c slice} (x : UnstipulatedProgram a c slice)
    (y : UnstipulatedProgram b c slice) (ctx : Context) (d : Dispute) (ws : List Warrant)
    (programs : x.program = y.program)
    (rules : a.flatMap StatutePackage.rules = b.flatMap StatutePackage.rules)
    (inputs : a.flatMap StatutePackage.inputs = b.flatMap StatutePackage.inputs) :
    resolve x ctx d ws = resolve y ctx d ws := by
  have evidence : checkEvidence x d = checkEvidence y d := by
    simp only [checkEvidence,programs,rules,inputs]
  simp only [resolve,prepare,evidence,programs]

def resolveCase (laws : List StatutePackage) (c : Case) (ctx : Context) (d : Dispute)
    (warrants : List Warrant := []) : Except String Resolution := do
  resolve (← selectUnstipulated laws c) ctx d warrants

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

theorem conservative {laws c slice} (s : UnstipulatedProgram laws c slice) (ctx : Context) :
    (resolve s ctx {arguments := [], attacks := []}).toOption.map Resolution.decision =
      some (s.program.historyDecision c) := by
  change some (evaluate s.program c []).decision = _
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

private theorem resolved_as {laws c slice} (s : UnstipulatedProgram laws c slice)
    (ctx : Context) (d : Dispute)
    (ws : List Warrant) (r : Resolution) (h : resolve s ctx d ws = .ok r) :
    ∃ plans, r = evaluate (withPremises s.program d) c plans := by
  unfold resolve at h
  cases h' : prepare s ctx d ws with
  | error e => rw [h'] at h; contradiction
  | ok plans =>
    rw [h'] at h
    change Except.ok (evaluate (withPremises s.program d) c plans) = Except.ok r at h
    exact ⟨plans,(Except.ok.inj h).symm⟩

/-- The program kept for an independent baseline was enriched exactly once. -/
theorem selection_eq {laws c slice} (s : UnstipulatedProgram laws c slice) (ctx : Context) (d : Dispute)
    (ws : List Warrant) (r : Resolution) (h : resolve s ctx d ws = .ok r) :
    r.selection = withPremises s.program d := by
  obtain ⟨_,rfl⟩ := resolved_as s ctx d ws r h
  rfl

/-- The extra conditions preserve the premise required by the universal WFS
    theorem even if the signed graph has cycles. -/
theorem resolution_wf {laws c slice} (s : UnstipulatedProgram laws c slice) (ctx : Context) (d : Dispute)
    (ws : List Warrant) (r : Resolution) (h : resolve s ctx d ws = .ok r)
    (base : ∀ l, ((withPremises s.program d).historyLayer c.atRecord l).wf) : r.program.wf := by
  obtain ⟨_,rfl⟩ := resolved_as s ctx d ws r h
  simp only [evaluate]
  split <;> exact extend_wf _ _ _ (base _)

end LexKernel.Semantics.StatutoryArguments
