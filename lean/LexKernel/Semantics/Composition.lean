import LexKernel.Semantics.Analysis
import LexKernel.Semantics.Transitions

/-!
One directed boundary between two statutory programs. A producer's operative
support determines participation. Its declared won expressions supply claim and
cap. Transitions contribute scoped state, including independently observed state.
The consumer obtains operative results only. No conclusion is asserted by fiat
and no consumer result can change participation or the producer's history.
-/
namespace LexKernel.Composition
open Semantics

private def reserved (k : String) := k.startsWith "@stage/"
private def key (kind : String) (parts : List String) :=
  "@stage/" ++ kind ++ "/" ++ String.join (parts.map fun s => toString s.length ++ ":" ++ s)

/-- One producer's primary support path and two declared statutory outputs. -/
structure ClaimPort where
  producer : String
  member : String
  scope : String
  claimOutput : String
  capOutput : String

private def ClaimPort.address (p : ClaimPort) (kind : String) :=
  key kind [p.producer,p.member,p.scope,p.claimOutput,p.capOutput]

def ClaimPort.award (p : ClaimPort) : Money := .input (p.address "award")
/-- Gross face value of the selected claim expression. This stays available
    when the producer is rejected. Only the award is conditional on support. -/
def ClaimPort.principal (p : ClaimPort) : Money := .input (p.address "principal")

/-- Select a query by one scoped transition record. The selected rule is not
    the sole cause. The state also includes all related acts and prior evidence. -/
structure StatePort where
  selector : String
  actor : String
  objectId : String
  jurisdiction : String

private def StatePort.address (p : StatePort) :=
  key "state" [p.selector,p.actor,p.objectId,p.jurisdiction]

def StatePort.premise (p : StatePort) : ConditionExpr :=
  .fact p.address "prior institutional state"

/-- Open populations default to allowing unobserved competitors. -/
structure Plan where
  claims : List ClaimPort := []
  openWorld : Bool := true
  states : List StatePort := []

abbrev Won := { i : ApproxInt // i.wf }

structure ClaimOrigin where
  port : ClaimPort
  source : Source
  judgment : Judgment
  support : Truth3
  principal : Won
  cap : Won

structure Award where
  origin : ClaimOrigin
  allocation : Allocation
  amount : Won
  lower : amount.val.lo = some (Int.ofNat allocation.lo)
  upper : amount.val.hi = allocation.hi.map Int.ofNat

structure StateOrigin where
  port : StatePort
  selectorSource : Source
  record : TransitionRecord
  query : StateQuery

private def output (p : Program) (r : StatutoryRule) (c : Case) (name : String) :
    Except String Won := do
  let [(_,e)] := r.outputs.filter (·.1 == name) | throw ("missing or ambiguous output: " ++ name)
  let ⟨some i,false⟩ := e.eval c p.tables | throw ("unsafe amount: " ++ name)
  if h : i.wf then
    unless i.lo.any (· ≥ 0) do throw ("nonnegative amount required: " ++ name)
    return ⟨i,h⟩
  else throw ("inconsistent amount: " ++ name)

private def origin (p : Program) (c : Case) (d : Decision) (port : ClaimPort) :
    Except String ClaimOrigin := do
  if [port.producer,port.member,port.scope,port.claimOutput,port.capOutput].any isBlankString then
    throw "empty allocation binding"
  let some r := p.rules.find? (·.id == port.producer) | throw "missing claim producer"
  return ⟨port,r.source,r.primary,p.supportTruth d.closure r r.primary,
    ← output p r c port.claimOutput, ← output p r c port.capOutput⟩

private def participant (entry : ClaimOrigin) : Participant :=
  { id := entry.port.member, scope := entry.port.scope, cap := entry.cap.val
    must := entry.support == .tTrue
    claim := if entry.support == .tFalse then .exact 0 else entry.principal.val }

private def distribute (p : Program) (c : Case) (d : Decision) (plan : Plan) :
    Except String (List Award) := do
  let paths := plan.claims.map fun a => (a.producer,a.claimOutput)
  unless paths.eraseDups == paths do throw "duplicate claim path"
  let entries ← plan.claims.mapM (origin p c d)
  let results ← allocate (entries.map participant) plan.openWorld
  results.mapM fun a => do
    let some entry := entries.find? (·.port.member == a.id) | throw "unknown allocation recipient"
    let bounds : ApproxInt := ⟨some (Int.ofNat a.lo),a.hi.map Int.ofNat⟩
    if h : bounds.wf then return ⟨entry,a,⟨bounds,h⟩,rfl,rfl⟩
    else throw "inconsistent allocation bounds"

private def observe (p : Program) (c : Case) (records : List TransitionRecord) (port : StatePort) :
    Except String StateOrigin := do
  let some r := p.rules.find? (·.id == port.selector) | throw "missing state selector"
  let some t := records.find? (·.rule == port.selector) | throw "missing transition"
  let q := t.query c.timeline.asOf
  unless q.person == port.actor && q.objectId == port.objectId && q.jurisdiction == port.jurisdiction do
    throw "transition scope mismatch"
  return ⟨port,r.source,t,q⟩

private def flag : Truth3 → Option Fact
  | .tTrue => some (.flag true)
  | .tFalse => some (.flag false)
  | .tUnknown => none

/-- A completed transfer certifies every binding, including an unknown state.
    The original case is never mutated or made available as a writable stage. -/
private def delivered (c : Case) (records : List TransitionRecord) (d : Case) (awards : List Award) (states : List StateOrigin) : Bool :=
  (awards.all fun a =>
    d.fact (a.origin.port.address "award") == some (.wonInterval a.amount) &&
    d.fact (a.origin.port.address "principal") == some (.wonInterval a.origin.principal)) &&
    (states.all fun s => d.fact s.port.address == flag (s.record.state c records))

private def transfer (raw c : Case) (targetRosters : List (String × Roster))
    (records : List TransitionRecord) (awards : List Award) (states : List StateOrigin) :
    Except String { d : Case // delivered c records d awards states } := do
  let bindings := (awards.flatMap fun a =>
    [(a.origin.port.address "award",some (Fact.wonInterval a.amount)),
     (a.origin.port.address "principal",some (.wonInterval a.origin.principal))]) ++
    states.map (fun s => (s.port.address,flag (s.record.state c records)))
  let keys := bindings.map Prod.fst
  if keys.eraseDups != keys || keys.any (fun k => raw.present k || (raw.recorded k).isSome ||
      (raw.evidenceFrom k).isSome || (raw.disclosed k).isSome || (raw.rosters.lookup k).isSome) then
    throw "stage input collision"
  -- As-of results cannot supply a fact for an earlier exercise of a power.
  let d := {c with
    rosters := targetRosters
    fact := fun k => if reserved k then (bindings.lookup k).join else c.fact k
    evidenceFrom := fun k => if reserved k then some c.timeline.asOf else c.evidenceFrom k}
  if h : delivered c records d awards states then return ⟨d,h⟩
  else throw "incomplete stage transfer"

private def certify {α : Type} (x : Except String α) : Except String { v // x = .ok v } :=
  match x with
  | .error e => .error e
  | .ok v => .ok ⟨v,rfl⟩

structure Result where
  sourceCase : Case
  plan : Plan
  producer : Program
  sourceDecision : Decision
  records : List TransitionRecord
  awards : List Award
  states : List StateOrigin
  consumer : Program
  input : Case
  consistent : checkSharedObservations (producer.editions ++ consumer.editions) = .ok ()
  transferred : delivered sourceCase records input awards states = true
  closure : RefEvalResult
  decided : sourceDecision = producer.historyDecision sourceCase
  recorded : producer.transitions sourceCase sourceDecision.closure = .ok records
  distributed : distribute producer sourceCase sourceDecision plan = .ok awards
  observed : plan.states.mapM (observe producer sourceCase records) = .ok states
  concluded : closure = (consumer.historyDecision input).closure

/-- Candidate causes used by this state query, including other producers.
    The act's own scope and history determine actual effectiveness. -/
def Result.related (res : Result) (s : StateOrigin) : List TransitionRecord :=
  res.records.filter s.record.sameState

def Result.prior (res : Result) (s : StateOrigin) : Truth3 :=
  ((evidence res.sourceCase.atRecord s.record.spec.observed).map (·.resolvesTo3Opt none)).getD .tUnknown

theorem Result.state_history (res : Result) (s : StateOrigin) :
    s.record.state res.sourceCase res.records =
      History.state (res.prior s) ((res.related s).map
        (TransitionRecord.effect (s.record.query res.sourceCase.timeline.asOf))) := rfl

theorem Result.principal_read (res : Result) (a : Award) (h : a ∈ res.awards) :
    a.origin.port.principal.eval res.input res.consumer.tables = .ok a.origin.principal.val := by
  have ok := (Bool.and_eq_true_iff.mp res.transferred).1
  have hv := eq_of_beq (Bool.and_eq_true_iff.mp (List.all_eq_true.mp ok a h)).2
  simp only [ClaimPort.principal,ValueExpr.eval,hv]
  rfl

/-- The consumer's typed quantity reads the precise bounds produced by
    allocate, even for a missing upper bound. -/
theorem Result.award_read (res : Result) (a : Award) (h : a ∈ res.awards) :
    a.origin.port.award.eval res.input res.consumer.tables =
      .ok ⟨some (Int.ofNat a.allocation.lo),a.allocation.hi.map Int.ofNat⟩ := by
  have ok := (Bool.and_eq_true_iff.mp res.transferred).1
  have hv := eq_of_beq (Bool.and_eq_true_iff.mp (List.all_eq_true.mp ok a h)).1
  simp only [ClaimPort.award,ValueExpr.eval,hv]
  change ApproxResult.ok a.amount.val = _
  rw [← a.lower, ← a.upper]

/-- The bridge preserves true, false and unknown for either polarity.
    No synthetic unproven evidence is used to settle an unknown. -/
theorem Result.state_read (res : Result) (s : StateOrigin) (h : s ∈ res.states)
    (layer : EvalLayer) (who : String) (neg : Bool) :
    res.consumer.lower res.input layer who neg s.port.premise =
      .cConst (.ok (s.record.state res.sourceCase res.records)) := by
  have ok := (Bool.and_eq_true_iff.mp res.transferred).2
  have hv := eq_of_beq (List.all_eq_true.mp ok s h)
  simp only [StatePort.premise, Program.lower, evidence, hv]
  cases s.record.state res.sourceCase res.records <;> cases layer <;> rfl

/-- Reserved stage keys may not select fallback branches, be read as table
    selectors, or stand in for a missing fact. -/
private def auxiliary : {u : Dimension} → ValueExpr u → Bool
  | _, .add a b | _, .least a b | _, .greatest a b | _, .applyRate a b =>
    auxiliary a || auxiliary b
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => auxiliary a
  | _, .ifAbsent k a b => reserved k || auxiliary a || auxiliary b
  | _, .lookup _ _ k _ => reserved k
  | _, .const _ | _, .input _ | _, .count _ _ => false

private def indirect : ConditionExpr → Bool
  | .neg a | .clause _ a => indirect a
  | .both a b | .either a b => indirect a || indirect b
  | .guarded ks a b => ks.any reserved || indirect a || indirect b
  | .absent k => reserved k
  | .cmp _ a b => auxiliary a || auxiliary b
  | .slot s => reserved s.id
  | .fact .. | .judgment _ | .supportedBy .. | .normValid _ | .temporal _ => false

private def validate (here other : List StatutoryRule) (amounts states : List String) : Except String Unit := do
  let foreignIds := other.map (·.id)
  let foreignKeys := other.flatMap StatutoryRule.claims
  for r in here do
    if foreignIds.contains r.id || r.claims.any foreignKeys.contains ||
        r.overrides.any (fun e => foreignIds.contains e.target) ||
        r.rebuts.any (fun k => foreignKeys.contains k.canonical) then
      throw ("cross-stage definition or attack: " ++ r.id)
    if indirect r.pre || r.exc.any indirect || r.outputs.any (fun o => auxiliary o.2) ||
        r.roster.any (fun s => reserved s.id) ||
        r.transition.any (fun t => reserved t.observed || t.lawful.any reserved) then
      throw "indirect read of reserved stage key"
    for (k,u) in r.inputs do
      if reserved k && (u != .won || !amounts.contains k) then throw "unbound amount port"
    for leaf in r.leaves do
      match leaf with
      | .fact k _ std bearer role fallback =>
        if reserved k && (!states.contains k || std.isSome || bearer.isSome || role.isSome || fallback != .leaveOpen) then
          throw "unbound or reclassified state port"
      | .supportedBy id k =>
        if foreignIds.contains id || foreignKeys.contains k.canonical then
          throw "cross-stage support dependency"
      | .judgment k =>
        if foreignKeys.contains k.canonical then throw "cross-stage judgment dependency"
      | _ => pure ()

/-- The protected program may not read a candidate judgment or attack
    a candidate definition. Enactment permits the converse dependency. -/
def independentOf (source candidates : List StatutoryRule) : Except String Unit :=
  validate source candidates [] []

/-- Check a boundary with no value transfer, including all inactive editions.
    Both sides must have passed checkedRules separately. -/
def isolated (a b : List StatutoryRule) : Except String Unit := do
  independentOf a b
  independentOf b a

private def runStages (producer consumer : Case → Except String Program)
    (before after : List StatutoryRule) (c : Case) (plan : Plan) :
    Except String Result := do
  unless c.stipulations.isEmpty do throw "composition does not admit stipulations"
  -- Visibility is established before edition selection or expression evaluation.
  -- Keep raw metadata only for rejecting attempts to shadow stage bindings.
  let raw := c
  let visible := raw.atRecord
  let c := {visible with rosters := visible.stageRosters before}
  let p ← producer c
  let d := p.historyDecision c
  let records ← certify (p.transitions c d.closure)
  let awards ← certify (distribute p c d plan)
  let states ← certify (plan.states.mapM (observe p c records.val))
  let input ← transfer raw c (visible.stageRosters after)
    records.val awards.val states.val
  let q ← consumer input.val
  let schema ← certify (checkSharedObservations (p.editions ++ q.editions))
  checkRosters (p.rules ++ q.rules) visible.rosters
  validate p.editions q.editions [] []
  validate q.editions p.editions (awards.val.flatMap fun a =>
    [a.origin.port.address "award",a.origin.port.address "principal"]) (states.val.map (·.port.address))
  let result := q.historyDecision input.val
  let _ ← q.transitions input.val result.closure
  return ⟨c,plan,p,d,records.val,awards.val,states.val,q,input.val,schema.property,input.property,
    result.closure,rfl,records.property,awards.property,states.property,rfl⟩

/-- A single pass. Both rule programs use the case's timeline and procedure.
    The intermediate case is derived internally from checked producer results.
    The published consumer answer is conditional on source procedural closure. -/
def run (producers consumers : List StatutePackage) (c : Case) (plan : Plan) :
    Except String Result :=
  runStages (fun x => buildProgram producers x) (fun y => buildProgram consumers y)
    (producers.flatMap StatutePackage.rules) (consumers.flatMap StatutePackage.rules) c plan

theorem run_congr {a b u v : List StatutePackage}
    (first : ∀ x, buildProgram a x = buildProgram b x)
    (second : ∀ x, buildProgram u x = buildProgram v x)
    (before : a.flatMap StatutePackage.rules = b.flatMap StatutePackage.rules)
    (after : u.flatMap StatutePackage.rules = v.flatMap StatutePackage.rules)
    (c : Case) (plan : Plan) : run a u c plan = run b v c plan := by
  simp only [run,first,second,before,after]

end LexKernel.Composition
