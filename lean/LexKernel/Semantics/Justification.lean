import LexKernel.Semantics.Priority
import LexKernel.Semantics.Transitions

/-! Arguments use the same well-founded evaluator as statutory rules. -/
namespace LexKernel.Semantics.Justification

structure Context where
  issue : String
  stage : String
  deriving DecidableEq, Repr

inductive EvidenceRef where
  | fact (key : String)
  | slot (key : String)
  deriving DecidableEq, Repr

structure Burden where
  context : Context
  proposition : EvidenceRef
  party : String
  standard : Option ProofStandard
  deriving DecidableEq, Repr

private def Context.checkIdentity (ctx : Context) : Except String Unit := do
  if isBlankString ctx.issue || isBlankString ctx.stage then throw "empty argument context"

private def EvidenceRef.checkIdentity (ref : EvidenceRef) : Except String Unit := do
  let key := match ref with | .fact k | .slot k => k
  if isBlankString key then throw "empty evidence reference"

private def Burden.checkIdentity (b : Burden) : Except String Unit := do
  b.context.checkIdentity
  b.proposition.checkIdentity
  if isBlankString b.party then throw "empty burden bearer"

structure Finding where
  epistemic : Truth3
  riskFallsOn : Option String
  deriving DecidableEq, Repr

/-- Only for a positive allegation whose proponent must discharge this burden.
    A failed application does not entail the opposite substantive proposition. -/
def Finding.established (f : Finding) : Truth3 :=
  if f.riskFallsOn.isSome then .tFalse else f.epistemic

/-- Positive allegations have no additional civil exception to discharge. -/
def Finding.read (f : Finding) : EvalLayer → Truth3
  | .epistemic => f.epistemic
  | .adjudicative | .pleadingClosure => f.established

def Burden.assess (b : Burden) : Option (EpistemicStatus String) → Finding
  | none => ⟨.tUnknown, none⟩
  | some v =>
    let t := v.resolvesTo3Opt b.standard
    ⟨t, if t == .tUnknown then some b.party else none⟩

def assess (schedule : List Burden) (ctx : Context) (key : EvidenceRef)
    (e : Option (EpistemicStatus String)) : Except String Finding := do
  let [b] := schedule.filter (fun b => b.context == ctx && b.proposition == key)
    | throw "missing or ambiguous burden"
  b.checkIdentity
  if let some value := e then value.checkObservation
  return b.assess e

theorem failed_proof_preserves_uncertainty (b : Burden) (e : EpistemicStatus String)
    (h : e.resolvesTo3Opt b.standard = .tUnknown) :
    b.assess (some e) = ⟨.tUnknown, some b.party⟩ := by
  simp [Burden.assess, h]

/-- One node per inference and conclusion. Several nodes may share a conclusion. -/
structure Argument where
  id : String
  conclusion : Judgment
  inference : String
  premises : List Judgment := []
  sourceReferences : List String := []
  assumptions : List Commitment := []
  evidenceReferences : List EvidenceRef := []

inductive Target where
  | premise (key : Judgment)
  | path (producer : String) (key : Judgment)
  | conclusion (key : Judgment)
  | inference (name : String)
  | undercut (name : String)
  deriving Repr, DecidableEq

/-- Validate the attack's own description before checking whether it
    reaches an argument or a separately authorized statutory inference. -/
private def Target.checkIdentity : Target → Except String Unit
  | .premise k | .conclusion k => k.checkIdentity
  | .path id k => do
    if isBlankString id then throw "empty path producer"
    k.checkIdentity
  | .inference id | .undercut id =>
    if isBlankString id then throw "empty inference" else pure ()

/-- A public challenge follows the judgment through every warrant.
    A path challenge reaches only consumers of that named witness. -/
def Target.hitsWith (a : Argument) (paths : List (String × Judgment)) : Target → Bool
  | .premise key => a.premises.any (·.canonical == key.canonical) ||
      paths.any (·.2.canonical == key.canonical)
  | .path producer key => paths.any fun (id,k) => id == producer && k.canonical == key.canonical
  | .conclusion key => a.conclusion.canonical == key.canonical
  | .inference name | .undercut name => a.inference == name

def Target.hits (a : Argument) : Target → Bool := Target.hitsWith a []

structure Attack where
  attacker : String
  target : Target

structure Preference where
  context : Context
  stronger : String
  weaker : String
  ground : String

/-- Only reasons submitted at this issue and stage participate. -/
def preferenceRelation (ctx : Context) (ps : List Preference) : Relation (String × String) :=
  {rows := ps.filterMap fun p =>
    if p.context == ctx && !isBlankString p.ground then some (p.stronger,p.weaker) else none}

def grounded (ctx : Context) (ps : List Preference) (a b : String) : Bool :=
  (preferenceRelation ctx ps).rows.contains (a,b)

/-- A chain can expose a contrary path. Blocking a particular attack
    still needs a direct reason comparing those two arguments. -/
def prefer (ctx : Context) (ps : List Preference) (a b : String) : Bool :=
  let r := preferenceRelation ctx ps
  r.rows.contains (a,b) && Priority.stronger r a b

theorem prefer_iff (ctx : Context) (ps : List Preference) (a b : String) :
    prefer ctx ps a b = true ↔ grounded ctx ps a b = true ∧
      ¬ Reachability.Path (preferenceRelation ctx ps).rows [b] a := by
  simp only [prefer,grounded,Bool.and_eq_true,Priority.stronger_iff]
  have same (possible : Bool) : Reachability.edges (preferenceRelation ctx ps) possible =
      (preferenceRelation ctx ps).rows := by simp [Reachability.edges,preferenceRelation]
  rw [same,same]
  constructor
  · exact fun h => ⟨h.1,h.2.2.2⟩
  · rintro ⟨direct,no⟩
    refine ⟨direct,.first (x := a) (by simp) ?_,rfl,no⟩
    simpa [grounded] using direct

/-- A challenge to the applicability of a warrant is independent of
    preferences between rival readings. Its own support must still survive. -/
def Attack.blocked (e : Attack) (ctx : Context) (ps : List Preference) (target : String) : Bool :=
  match e.target with
  | .undercut _ => false
  | _ => prefer ctx ps target e.attacker

theorem undercut_independent (a b name : String) (ctx : Context) (ps : List Preference) :
    (Attack.mk a (.undercut name)).blocked ctx ps b = false := rfl

theorem prefer_asymmetric (ctx : Context) (ps : List Preference) (a b : String)
    (h : prefer ctx ps a b = true) : prefer ctx ps b a = false := by
  have no := ((prefer_iff ..).mp h).2
  cases rev : prefer ctx ps b a with
  | false => rfl
  | true =>
    apply False.elim
    apply no
    exact .first (x := b) (by simp) (by simpa [grounded] using ((prefer_iff ..).mp rev).1)

structure Dispute where
  arguments : List Argument
  attacks : List Attack
  preferences : List Preference := []
  burdens : List Burden := []
  evidence : List (EvidenceRef × EpistemicStatus String) := []

/-- Both ways to compile an argument use the statutory judgment identity.
    An authored network can share an inference between several arguments.
    The statutory producer IDs are available for preferences only. -/
def Dispute.checkedIds (d : Dispute) (ctx : Context) (statutory : List String := []) :
    Except String (List String) := do
  let ids := d.arguments.map (·.id)
  unless ids.eraseDups == ids && !ids.any isBlankString do throw "ambiguous argument"
  if !ids.isEmpty then ctx.checkIdentity
  for a in d.arguments do
    if isBlankString a.inference then throw "empty inference"
    if a.sourceReferences.any isBlankString then throw "empty source reference"
    a.conclusion.checkIdentity
    for k in a.premises do k.checkIdentity
    for ref in a.evidenceReferences do ref.checkIdentity
  for edge in d.attacks do edge.target.checkIdentity
  let parties := statutory ++ ids
  for p in d.preferences do
    p.context.checkIdentity
    unless parties.contains p.stronger && parties.contains p.weaker && p.stronger != p.weaker &&
        !isBlankString p.ground do throw "invalid preference"
  for b in d.burdens do b.checkIdentity
  for (ref,_) in d.evidence do ref.checkIdentity
  return ids

/-- Conjunctive argument network. An attack only operates if its own
    argument survives. A preference can block an attack, never add support. -/
def Dispute.compile (d : Dispute) (ctx : Context) (layer := EvalLayer.adjudicative) :
    Except String CoreProgram := do
  let ids ← d.checkedIds ctx
  let keys := (d.arguments.map (·.conclusion.canonical)).eraseDups
  for a in d.arguments do
    unless a.premises.all (fun k => keys.contains k.canonical) do throw "missing premise"
  for edge in d.attacks do
    unless ids.contains edge.attacker && d.arguments.any (edge.target.hits ·) do throw "unbound attack"
  let indexed := d.arguments.zip (List.range ids.length)
  let inputs := d.evidence.map Prod.fst
  unless inputs.eraseDups == inputs do throw "ambiguous evidence"
  for (_,e) in d.evidence do e.checkObservation
  let rows ← d.arguments.mapM fun a => do
    let findings ← a.evidenceReferences.mapM fun k => assess d.burdens ctx k (d.evidence.lookup k)
    let asserted := findings.foldl (fun v f => k3And2 v (f.read layer)) Truth3.tTrue
    let pre := a.premises.foldl (fun acc k =>
      acc.cAnd (.atom (.judgment (keys.indexOf k.canonical)))) (CoreCond.cConst (.ok asserted))
    let defeats := indexed.filterMap fun (b,i) =>
      if d.attacks.any (fun edge => edge.attacker == a.id && edge.target.hits b &&
          !edge.blocked ctx d.preferences b.id) then some i else none
    return ({
      id := a.id, rankLevel := 0, proponent := a.id, pre, exc := none,
      conclusions := [keys.indexOf a.conclusion.canonical], excludes := defeats,
      invalidates := [], rebuts := [] } : CoreRule)
  return ⟨rows, keys.map Judgment.ir⟩

/-- One compilation and one fixed point for all path and conclusion queries. -/
structure Resolution where
  program : CoreProgram
  result : RefEvalResult

def Dispute.resolveAll (d : Dispute) (ctx : Context) (layer := EvalLayer.adjudicative) :
    Except String Resolution := do
  let prog ← d.compile ctx layer
  return ⟨prog, refEvalProgram prog {factVal := fun _ => .ok .tUnknown} layer⟩

def Resolution.lookup (r : Resolution) (key : Judgment) : Except String Truth3 := do
  unless r.program.judgments.contains key.ir do throw "unbound conclusion"
  return r.result.judgmentTruth r.program (r.program.judgments.indexOf key.ir)

def Dispute.resolve (d : Dispute) (ctx : Context) (key : Judgment)
    (layer := EvalLayer.adjudicative) : Except String Truth3 := do
  (← d.resolveAll ctx layer).lookup key

/-- Include rebuttals of this path without borrowing alternative producers. -/
@[nospecialize] def supportNode (p : Program) [table : p.OriginTable] (producer : Nat) (r : StatutoryRule) (k : Judgment) : Nat :=
  let path := (r.id,k.canonical)
  if table.paths.contains path then p.rules.length + p.keys.length + table.paths.indexOf path
  else producer

/-- Reachability is computed on the actual compiled guards. A stipulation can
    be discharged by a successful producer that neither reads another assertion
    nor circles back through this same stipulation. Never switch to a different
    fallback branch merely by deleting the stipulation and re-lowering. -/
@[nospecialize] def stipulationDependencies (p : Program) [p.OriginTable] (c : Case) (d : Decision)
    (compiled : CoreProgram) (graph : List (List SignedNode))
    (prior : Nat → HistoricalInputs := fun _ => {}) : Nat → List Judgment :=
  if c.stipulations.isEmpty then fun _ => []
  else
    let public := c.stipulations.map fun (k,_) => (p.rules.length + p.keys.indexOf k.canonical,k.canonical)
    let reaches := fun node =>
      let visited := reachable graph (fun _ => true) (node,false)
      public.filterMap fun (j,k) => if visited.any (·.1 == j) then some k else none
    let indexed := p.rules.zip (List.range p.rules.length)
    let independent := public.filterMap fun (j,k) =>
      if d.closure.ruleTruth j == .tTrue && indexed.any (fun (r,i) =>
        let path := supportNode p i r k
        p.supportTruth d.closure r k == .tTrue && (reaches path).isEmpty &&
          (prior path).stipulations.isEmpty &&
          !(slotDependencies compiled graph path ++ (prior path).slots).any c.hasSlot)
      then some k else none
    fun node => ((reaches node).filter (fun k => !independent.contains k) ++
      (prior node).stipulations).eraseDups

end LexKernel.Semantics.Justification
