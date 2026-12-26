import LexKernel.Semantics.Transitions
import LexKernel.Semantics.ArgumentMethod
import LexKernel.Semantics.ProgramFrame
import LexKernel.Semantics.CheckedResult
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
      (basis : Option Contrast := none)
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
  defeats : List String
  /-- None is a non-supplying argument. Each ID in a supply permission
      identifies a producer within the requested scope of the hearing. -/
  permittedTargets : Option (List String)

private def Plan.inScope (x : Plan) (p : Program) : Bool :=
  x.permittedTargets.all fun ids =>
    p.rules.any fun r => ids.contains r.id && r.claims.contains x.argument.conclusion.canonical

private theorem Plan.inScope_iff (x : Plan) (p : Program) (ids : List String)
    (restricted : x.permittedTargets = some ids) :
    x.inScope p = true ↔ ∃ r ∈ p.rules, ids.contains r.id = true ∧
      r.claims.contains x.argument.conclusion.canonical = true := by
  simp [Plan.inScope,restricted]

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
    else expandDeclarations (laws.flatMap (·.rules))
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
  let args ← d.checkedIds ctx laws
  let ids := laws ++ args
  let keys := statutory ++ d.arguments.map (·.conclusion.canonical)
  for a in d.arguments do
    if reserved.contains a.id || reserved.contains a.inference then
      throw "reserved inference"
    unless a.premises.all (fun k => keys.contains k.canonical) do throw "missing premise"
    if statutory.contains a.conclusion.canonical &&
        !ws.any (fun w => w.argument == a.id && match w.permission with
          | .supply target .. => target.canonical == a.conclusion.canonical
          | _ => false) then
      throw "statutory conclusion requires an explicit warrant"
  let mut permitted : List (String × List String) := []
  for w in ws do
    let some a := d.arguments.find? (·.id == w.argument) | throw "unbound warrant"
    let some source := p.rules.find? (·.id == w.producer) | throw "unavailable warrant"
    unless source.claims.contains w.key.canonical do throw "unbound warrant path"
    match w.permission with
    | .read => pure ()
    | .challenge id op direction basis =>
      let some target := p.rules.find? (·.id == id) | throw "unknown challenge target"
      unless admitsChallenge target a op direction basis w.producer w.key do
        throw ("interpretation not permitted at " ++ target.id)
      unless source.rank.atLeast target.rank &&
          d.attacks.any (fun e => e.attacker == a.id && Target.ruleName e.target == some id) do
        throw "insufficient or unused challenge warrant"
    | .supply target op direction =>
      let k := target.canonical
      let targets := p.rules.filter (·.claims.contains k)
      unless k == a.conclusion.canonical && !targets.isEmpty &&
          targets.all (fun r => decide (source.rank.atLeast r.rank)) do
        throw "insufficient or unused supply warrant"
      let openRoutes := targets.filter (Inquiry.routeInScope p.inquiries c (Program.guardSelected c))
      if openRoutes.isEmpty then throw "statutory supply requires an active inquiry"
      permitted := (a.id, openRoutes.map (·.id)) :: permitted
      -- The permission adds a public route. A more permissive producer of
      -- the same judgment must not mask a restriction on another route.
      for r in targets do
        unless admitsSupply r op direction do throw ("interpretation not permitted at " ++ r.id)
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
  d.arguments.mapM fun a => do
    let findings ← a.evidenceReferences.mapM fun k => do
      return (k, ← assess d.burdens ctx k (observation c k))
    let defeats := ids.filter fun id =>
      let hits := fun e => match d.arguments.find? (·.id == id) with
        | some b => targets b e
        | none => Target.ruleName e == some id
      d.attacksFrom ctx a.id id hits
    return ⟨a, pathsFor a.id, findings, defeats, permitted.lookup a.id⟩

/-- Extracting from the executable body gives exactly the result of
    lowering the named condition for this party, record and layer. -/
theorem Program.readConjunct_lower (p : Program) (c : Case) (l : EvalLayer) (who label : String)
    (pre : ConditionExpr) (path : List Bool) (body : ConditionExpr)
    (found : pre.conjunct label = some (path,body)) :
    CoreCond.readConjunct path (p.lower c l who false pre) = p.lower c l who false body := by
  induction pre generalizing path <;> simp only [ConditionExpr.conjunct] at found <;> try contradiction
  case clause k a ih =>
    split at found
    · cases found
      rfl
    · exact ih _ found
  case both a b ha hb =>
    split at found
    · rename_i tail x left
      cases found
      exact ha _ left
    · cases right : b.conjunct label with
      | none => rw [right] at found; contradiction
      | some pair =>
        rcases pair with ⟨tail,x⟩
        rw [right] at found
        cases found
        exact hb _ right

private def selectedClause (p : Program) (key : Judgment) : Option (StatutoryRule × String) :=
  p.rules.findSome? fun r => (r.requiredClause key).map (r,·)

/-- Always read the local edition's executable premise. In particular,
    neither the original producer's defeat nor its exception is copied. -/
def required (base : CoreProgram) (r : StatutoryRule) (label : String) : CoreCond :=
  match r.pre.conjunct label, base.rules.find? (·.id == r.id) with
  | some (path,_), some row => CoreCond.readConjunct path row.pre
  | _, _ => .cConst (.ok .tUnknown)

def subjectToClause (base : CoreProgram) (body : CoreCond) :
    Option (StatutoryRule × String) → CoreCond
  | none => body
  | some (r,label) => body.cAnd (required base r label)

private theorem subjectToClause_wf (base : CoreProgram) (safe : base.wf)
    (body : CoreCond) (req : Option (StatutoryRule × String)) (h : body.wf) :
    (subjectToClause base body req).wf := by
  cases req with
  | none => exact h
  | some pair =>
    refine ⟨⟨h,?_⟩,.inl rfl⟩
    unfold required
    split
    · rename_i row _ found
      exact CoreCond.readConjunct_wf _ _ (safe row (List.mem_of_find?_eq_some found)).1
    · exact .inl rfl

/-- No indirect premise, evidence choice or independent warrant can
    raise either fixed-point bound above the mandatory condition. -/
theorem subjectToClause_bounds (base p : CoreProgram) (body : CoreCond)
    (r : StatutoryRule) (label : String) (e : CaseEnv) (l : EvalLayer) (x y : List Bool) :
    let read := evalCondPolarity p e l r.proponent false x y
    let joined := read (subjectToClause base body (some (r,label)))
    let clause := read (required base r label)
    isDefTrue joined = (isDefTrue (read body) && isDefTrue clause) ∧
    canBeTrue joined = (canBeTrue (read body) && canBeTrue clause) := by
  simp only [subjectToClause,eval_cAnd,isDefTrue_abAnd,canBeTrue_abAnd,and_self]

/-- Rebuttals follow a judgment onto every new private witness. A witness
    itself has exactly one producer. Native judgment indices never move. -/
private def extend (p : Program) (base : CoreProgram) (plans : List Plan) (layer : EvalLayer) : CoreProgram :=
  -- A filtered occurrence can drop or reorder producers. Resolve attack
  -- targets in that local space, including attacks on other arguments.
  let ids := base.rules.map (·.id) ++ plans.map (·.argument.id)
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
    -- A private permission is never borrowed from a scheduled edition.
    -- An open gap in a named origin has the statutory K₃ reading. The
    -- supply permission also requires a contemporaneous statutory target.
    let gap := fun (path : String × Judgment) => p.missingOrigin path.1 path.2
    let asserted := if x.paths.any gap then k3And2 asserted .tUnknown else asserted
    let asserted := if x.inScope p then asserted else .tFalse
    let req := if x.permittedTargets.isSome then selectedClause p a.conclusion else none
    let who := (req.map (·.1.proponent)).getD a.id

    let premises := a.premises.map Judgment.ir ++
      (x.paths.filter (!gap ·)).map (fun (id,k) => pathKey id k)
    let body := premises.foldl (fun acc k =>
      acc.cAnd (.atom (.judgment (keys.indexOf k)))) (CoreCond.cConst (.ok asserted))
    { id := a.id, rankLevel := 0, proponent := who, pre := subjectToClause base body req, exc := none
      conclusions := [keys.indexOf a.conclusion.ir], excludes := CoreProgram.targetIndices ids x.defeats
      invalidates := [], rebuts := [] : CoreRule }
  ⟨(base.rules ++ rows).map augment, keys⟩

private theorem premises_wf (keys premises : List JudgmentKeyIR) (body : CoreCond) (h : body.wf) :
    (premises.foldl (fun acc k =>
      acc.cAnd (.atom (.judgment (keys.indexOf k)))) body).wf := by
  induction premises generalizing body with
  | nil => exact h
  | cons k ks ih => exact ih _ ⟨⟨h,True.intro⟩,.inl rfl⟩

private theorem extend_wf (p : Program) (base : CoreProgram) (plans : List Plan) (l : EvalLayer)
    (h : base.wf) : (extend p base plans l).wf := by
  intro row hr
  simp only [extend, List.mem_map, List.mem_append] at hr
  obtain ⟨r,hr,rfl⟩ := hr
  rcases hr with hb | ⟨x,_,rfl⟩
  · exact h r hb
  · exact ⟨subjectToClause_wf base h _ _ (premises_wf _ _ _ (.inl rfl)), True.intro⟩

/-- Argument rows may extend the graph. The layer and environment are fixed
    by the same source frame used by a plain statutory evaluation. -/
private def extension (plans : List Plan) (l : EvalLayer) : CurrentExtension where
  run p core := extend p core plans l
  safe p core := extend_wf p core plans l
  rows p core := by
    simp [extend, List.map_map, Function.comp_def]
  keys p core := by
    simp [extend,List.append_assoc]

private def augment (p : Program) (f : Frame) (plans : List Plan) : Frame :=
  let ext := extension plans f.layer
  ⟨ext.run p f.core,f.env,f.layer,ext.safe p f.core f.programWf,f.envWf⟩

structure Outcome where
  selection : Program
  operative : Frame
  decision : Decision
  findings : List (String × List (EvidenceRef × Finding))
  occurrenceContributors : Nat → List String

private def runLayer (p : Program) (c : Case) (plans : List Plan) (layer : EvalLayer) :
    Frame × RefEvalResult × (Nat → List String) :=
  let join := if plans.isEmpty then none else some (extension plans layer)
  let (native,prior) := p.occurrenceFrame c layer join
  let f := augment p native plans
  (f,f.eval,prior)

private def evaluate (p : Program) (c : Case) (plans : List Plan) : Outcome :=
  let run := runLayer p c plans
  let ep := run .epistemic
  let adj := run .adjudicative
  let last := if c.procedure == .civilPleading then run .pleadingClosure else adj
  ⟨p,last.1,⟨ep.2.1,adj.2.1,last.2.1⟩,plans.map (fun x => (x.argument.id,x.findings)),
    fun i => (ep.2.2 i ++ adj.2.2 i ++ last.2.2 i).eraseDups⟩

private def compute {laws c slice} (s : UnstipulatedProgram laws c slice)
    (ctx : Context) (d : Dispute) (ws : List Warrant) : Except String Outcome :=
  (prepare s ctx d ws).map (evaluate (withPremises s.program d) c)

/-- Only a checked selection and the entire successful argument calculation
    can witness this resolution. Package changes compare their outcomes. -/
structure Resolution (laws : List StatutePackage) (c : Case) (slice : List String)
    (ctx : Context) (d : Dispute) (ws : List Warrant) extends Outcome where
  private mk ::
  selected : UnstipulatedProgram laws c slice
  computed : compute selected ctx d ws = .ok toOutcome

def resolve {laws c slice} (s : UnstipulatedProgram laws c slice)
    (ctx : Context) (d : Dispute) (warrants : List Warrant := []) :
    Except String (Resolution laws c slice ctx d warrants) :=
  (certifyResult (compute s ctx d warrants)).map fun r => ⟨r.val,s,r.property⟩

private theorem forget {laws c slice} (s : UnstipulatedProgram laws c slice)
    (ctx : Context) (d : Dispute) (ws : List Warrant) :
    (resolve s ctx d ws).map Resolution.toOutcome = compute s ctx d ws := by
  unfold resolve
  apply certifyResult_forget
  intro a; rfl

/-- Argument evidence consults the ordered declarations, independently
    of how a source package was split into files. -/
theorem resolve_congr {a b c slice} (x : UnstipulatedProgram a c slice)
    (y : UnstipulatedProgram b c slice) (ctx : Context) (d : Dispute) (ws : List Warrant)
    (programs : x.program = y.program)
    (rules : a.flatMap StatutePackage.rules = b.flatMap StatutePackage.rules)
    (inputs : a.flatMap StatutePackage.inputs = b.flatMap StatutePackage.inputs) :
    (resolve x ctx d ws).map Resolution.toOutcome =
      (resolve y ctx d ws).map Resolution.toOutcome := by
  have evidence : checkEvidence x d = checkEvidence y d := by
    simp only [checkEvidence,programs,rules,inputs]
  simp only [forget,compute,prepare,evidence,programs]

def resolveCase (laws : List StatutePackage) (c : Case) (ctx : Context) (d : Dispute)
    (warrants : List Warrant := []) : Except String (Resolution laws c [] ctx d warrants) := do
  resolve (← selectUnstipulated laws c) ctx d warrants

variable {laws : List StatutePackage} {c : Case} {slice : List String} {ctx : Context}
  {d : Dispute} {ws : List Warrant}

def Resolution.program (r : Resolution laws c slice ctx d ws) := r.operative.core

def Resolution.result (r : Resolution laws c slice ctx d ws) : EvalLayer → RefEvalResult
  | .epistemic => r.decision.epistemic
  | .adjudicative => r.decision.adjudicative
  | .pleadingClosure => r.decision.closure

def Resolution.lookup (r : Resolution laws c slice ctx d ws) (l : EvalLayer) (k : Judgment) : Except String Truth3 := do
  let keys := r.program.judgments
  unless keys.contains k.ir do throw "unknown judgment"
  return (r.result l).judgmentTruth r.program (keys.indexOf k.ir)

def Resolution.status (r : Resolution laws c slice ctx d ws) (l : EvalLayer) (id : String) : Except String Truth3 := do
  let ids := r.program.rules.map (·.id)
  unless ids.contains id do throw "unknown producer"
  return (r.result l).ruleTruth (ids.indexOf id)

/-- Use the combined rule count when reading a private witness. No other
    producer or stipulated judgment can discharge this query. -/
def Resolution.support (r : Resolution laws c slice ctx d ws) (l : EvalLayer) (id : String) (k : Judgment) :
    Except String Truth3 := do
  let some row := r.program.rules.find? (·.id == id) | throw "unknown producer"
  let keys := r.program.judgments
  let j := keys.indexOf k.ir
  unless keys.contains k.ir && row.conclusions.contains j do throw "unknown path"
  let path := JudgmentKeyIR.supportPath id j
  if keys.contains path then return (r.result l).judgmentTruth r.program (keys.indexOf path)
  r.status l id

private theorem extend_empty (p : Program) (base : CoreProgram) (l : EvalLayer) :
    extend p base [] l = base := by
  simp [extend, List.eraseDups, List.eraseDups.loop]

theorem conservative {laws c slice} (s : UnstipulatedProgram laws c slice) (ctx : Context) :
    (resolve s ctx {arguments := [], attacks := []}).toOption.map (·.decision) =
      some (s.program.historyDecision c) := by
  change some (evaluate s.program c []).decision = _
  simp only [evaluate,runLayer,augment,extension,List.isEmpty_nil,↓reduceIte,Frame.eval,Program.occurrenceFrame,
    extend_empty,Program.historyDecision,Case.atRecord]
  split <;> rfl

private theorem Resolution.evaluated (r : Resolution laws c slice ctx d ws) :
    ∃ plans, r.toOutcome = evaluate (withPremises r.selected.program d) c plans := by
  have h := r.computed
  unfold compute at h
  cases he : prepare r.selected ctx d ws with
  | error _ => rw [he] at h; contradiction
  | ok plans =>
    rw [he] at h
    exact ⟨plans,(Except.ok.inj h).symm⟩

theorem Resolution.selection_eq (r : Resolution laws c slice ctx d ws) :
    r.selection = withPremises r.selected.program d := by
  obtain ⟨plans,h⟩ := r.evaluated
  exact congrArg Outcome.selection h

private theorem chosen_eval (usePleading : Bool) (x y : Frame × RefEvalResult × (Nat → List String))
    (hx : x.2.1 = x.1.eval) (hy : y.2.1 = y.1.eval) :
    let chosen := if usePleading then x else y
    chosen.2.1 = chosen.1.eval := by
  cases usePleading
  · exact hy
  · exact hx

private theorem evaluation_of (frame : Frame) (prior : Nat → List String) :
    let r := (frame,frame.eval,prior)
    r.2.1 = r.1.eval := rfl

private theorem runLayer_eval (p : Program) (c : Case) (plans : List Plan) (l : EvalLayer) :
    let r := runLayer p c plans l
    r.2.1 = r.1.eval := by
  let join := if plans.isEmpty then none else some (extension plans l)
  let report := p.occurrenceFrame c l join
  exact evaluation_of (augment p report.1 plans) report.2

private theorem closure_eval (p : Program) (c : Case) (plans : List Plan) :
    (evaluate p c plans).decision.closure = (evaluate p c plans).operative.eval := by
  let run := runLayer p c plans
  exact chosen_eval (c.procedure == .civilPleading) (run .pleadingClosure) (run .adjudicative)
    (runLayer_eval p c plans .pleadingClosure) (runLayer_eval p c plans .adjudicative)

theorem Resolution.closure_eq (r : Resolution laws c slice ctx d ws) :
    r.decision.closure = r.operative.eval := by
  obtain ⟨plans,h⟩ := r.evaluated
  rw [h]
  exact closure_eval _ _ _

theorem Resolution.environment_eq (r : Resolution laws c slice ctx d ws) :
    r.operative.env = r.selection.environment c.atRecord ∧
      r.operative.layer = c.procedure.closureLayer := by
  obtain ⟨plans,h⟩ := r.evaluated
  rw [h]
  simp only [evaluate,Procedure.closureLayer]
  split <;> exact ⟨rfl,rfl⟩

end LexKernel.Semantics.StatutoryArguments
