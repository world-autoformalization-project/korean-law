import LexKernel.Semantics.Selection
import LexKernel.Semantics.CheckedResult
import LexKernel.Semantics.Allocation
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
  return ⟨port,r.source,r.primary,p.primarySupport d.closure r,
    ← output p r c port.claimOutput, ← output p r c port.capOutput⟩

private def participant (entry : ClaimOrigin) : Except String Participant := do
  let cap ← Relation.Bounds.allocatable entry.cap.val
  let amount ← Relation.Bounds.allocatable entry.principal.val
  return {
    id := entry.port.member, scope := entry.port.scope, cap
    must := entry.support == .tTrue
    claim := if entry.support == .tFalse then .exact 0 else amount }

private def distribute (p : Program) (c : Case) (d : Decision) (plan : Plan) :
    Except String (List Award) := do
  let paths := plan.claims.map fun a => (a.producer,a.claimOutput)
  unless paths.eraseDups == paths do throw "duplicate claim path"
  let entries ← plan.claims.mapM (origin p c d)
  let results ← allocate (← entries.mapM participant) plan.openWorld
  results.mapM fun a => do
    let some entry := entries.find? (·.port.member == a.id) | throw "unknown allocation recipient"
    let bounds := a.interval
    if h : bounds.wf then return ⟨entry,a,⟨bounds,h⟩,rfl,rfl⟩
    else throw "inconsistent allocation bounds"

private def observe (p : Program) (c : Case) (records : List TransitionRecord) (port : StatePort) :
    Except String StateOrigin := do
  let some t := records.find? (·.rule == port.selector) | throw "missing transition"
  let source := p.declarationRules
  let some r := source.find? (·.id == port.selector) | throw "missing state selector"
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
    (d.derivedKeys.contains (a.origin.port.address "award") &&
     d.derivedKeys.contains (a.origin.port.address "principal")) &&
    (d.fact (a.origin.port.address "award") == some (.wonInterval a.amount) &&
     d.fact (a.origin.port.address "principal") == some (.wonInterval a.origin.principal))) &&
    (states.all fun s => d.derivedKeys.contains s.port.address &&
      d.fact s.port.address == flag (s.record.state c records))

private def transfer (raw c : Case) (targetRosters : List (String × Roster))
    (records : List TransitionRecord) (awards : List Award) (states : List StateOrigin) :
    Except String { d : Case // delivered c records d awards states = true ∧
      ∀ key, reserved key = true → d.evidenceFrom key = some c.timeline.asOf } := do
  let bindings := (awards.flatMap fun a =>
    [(a.origin.port.address "award",some (Fact.wonInterval a.amount)),
     (a.origin.port.address "principal",some (.wonInterval a.origin.principal))]) ++
    states.map (fun s => (s.port.address,flag (s.record.state c records)))
  let keys := bindings.map Prod.fst
  if keys.eraseDups != keys || keys.any (fun k => raw.present k || raw.derivedKeys.contains k ||
      (raw.recorded k).isSome ||
      (raw.evidenceFrom k).isSome || (raw.disclosed k).isSome || (raw.rosters.lookup k).isSome) then
    throw "stage input collision"
  -- As-of results cannot supply a fact for an earlier exercise of a power.
  let d := {c with
    rosters := targetRosters
    derivedKeys := keys ++ c.derivedKeys
    fact := fun k => if reserved k then (bindings.lookup k).join else c.fact k
    evidenceFrom := fun k => if reserved k then some c.timeline.asOf else c.evidenceFrom k}
  if h : delivered c records d awards states then
    return ⟨d,h,by intro key hk; simp [d,hk]⟩
  else throw "incomplete stage transfer"

structure Trace where
  private mk ::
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
  dated : ∀ key, reserved key = true → input.evidenceFrom key = some sourceCase.timeline.asOf
  closure : RefEvalResult
  decided : sourceDecision = producer.historyDecision sourceCase
  recorded : (producer.effectLayers sourceCase).closure.transitions = .ok records
  distributed : distribute producer sourceCase sourceDecision plan = .ok awards
  observed : plan.states.mapM (observe producer sourceCase records) = .ok states
  concluded : closure = (consumer.historyDecision input).closure

private def validate (here other : List StatutoryRule) (amounts states : List String) : Except String Unit := do
  let foreignIds := other.map (·.id)
  let foreignKeys := other.flatMap StatutoryRule.claims
  for r in here do
    if foreignIds.contains r.id || r.claims.any foreignKeys.contains ||
        r.normPremises.any (fun n => foreignKeys.contains n.key.canonical) ||
        r.overrides.any (fun e => foreignIds.contains e.target) ||
        r.rebuts.any (fun k => foreignKeys.contains k.canonical) then
      throw ("cross-stage definition or attack: " ++ r.id)
    if r.indirectRead reserved then
      throw "indirect read of reserved stage key"
    for (k,u) in r.inputs do
      if reserved k && (u != .won || !amounts.contains k) then throw "unbound amount port"
    for leaf in r.leaves do
      if leaf.invalidPort reserved states then throw "unbound or reclassified state port"
      match leaf with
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
    Except String Trace := do
  -- Visibility is established before edition selection or expression evaluation.
  -- Keep raw metadata only for rejecting attempts to shadow stage bindings.
  let raw := c
  let before ← expandDeclarations before
  let after ← expandDeclarations after
  (ObservationKeys.ofRules (before ++ after)).checkRecord raw
  let visible := raw.atRecord
  let c := {visible with rosters := visible.rostersFor before}
  let selected ← producer c
  let p := selected.authorityAtRecord c
  let source := p.effectLayers c
  let d := source.decision
  let records ← certifyResult source.closure.transitions
  let awards ← certifyResult (distribute p c d plan)
  let states ← certifyResult (plan.states.mapM (observe p c records.val))
  let input ← transfer raw c (visible.rostersFor after)
    records.val awards.val states.val
  let q ← consumer input.val
  let schema ← certifyResult (checkSharedObservations (p.editions ++ q.editions))
  checkRosters (selected.rules ++ q.rules) visible.rosters
  validate p.editions q.editions [] []
  validate q.editions p.editions (awards.val.flatMap fun a =>
    [a.origin.port.address "award",a.origin.port.address "principal"]) (states.val.map (·.port.address))
  let target := q.effectLayers input.val
  let _ ← target.closure.transitions
  return ⟨c,plan,p,d,records.val,awards.val,states.val,q,input.val,schema.property,input.property.1,
    input.property.2,
    target.closure.result,p.effectLayers_decision c,records.property,awards.property,states.property,
    congrArg Decision.closure (q.effectLayers_decision input.val)⟩

def invalidChannel (reserved : String → Bool) (allowed : List String)
    (r : StatutoryRule) : Bool :=
  r.indirectRead reserved || r.inputs.any (fun (k,_) => reserved k) ||
    r.leaves.any (·.invalidPort reserved allowed)

/-- Only the feedback trial below can pass return addresses here.
    An ordinary pass has no permission to read even a correctly named
    return value as a fact. -/
private def forward (producers consumers : List StatutePackage) (c : Case) (plan : Plan)
    (allowed : List String) : Except String Trace := do
  let r ← runStages (fun x => buildProgram producers x) (fun y => buildProgram consumers y)
    (producers.flatMap StatutePackage.rules) (consumers.flatMap StatutePackage.rules) c plan
  let cycle := fun (k : String) => k.startsWith "@cycle/"
  if r.producer.editions.any (invalidChannel cycle allowed) ||
      r.consumer.editions.any (invalidChannel cycle []) then
    throw "indirect or reclassified feedback"
  return r

private def compute (producers consumers : List StatutePackage) (c : Case) (plan : Plan) :
    Except String Trace := do
  c.checkSubmission []
  forward producers consumers c plan []

/-- A feedback trial may use the internal trace. Only the ordinary forward
    computation certifies a result at this exact record and plan. -/
structure Result (producers consumers : List StatutePackage) (raw : Case) (request : Plan)
    extends Trace where
  private mk ::
  computed : compute producers consumers raw request = .ok toTrace

/-- A single pass. Both rule programs use the case's timeline and procedure.
    The published consumer answer is conditional on source procedural closure. -/
def run (producers consumers : List StatutePackage) (c : Case) (plan : Plan) :
    Except String (Result producers consumers c plan) :=
  (certifyResult (compute producers consumers c plan)).map fun r => ⟨r.val,r.property⟩

variable {producers consumers : List StatutePackage} {raw : Case} {request : Plan}

theorem Result.replay (r : Result producers consumers raw request) :
    run producers consumers raw request = .ok r := by
  unfold run
  rw [certifyResult_ok r.computed]
  rfl

instance : Subsingleton (Result producers consumers raw request) where
  allEq x y := Except.ok.inj (x.replay.symm.trans y.replay)

private theorem forget (p q : List StatutePackage) (c : Case) (plan : Plan) :
    (run p q c plan).map Result.toTrace = compute p q c plan := by
  unfold run
  apply certifyResult_forget
  intro r
  rfl

theorem run_original {a b c p r} (h : run a b c p = .ok r) :
    c.checkSubmission [] = .ok () := by
  have ok := forget a b c p
  rw [h] at ok
  cases hc : c.checkSubmission [] with
  | error msg => simp [compute,hc,bind,Except.bind,Except.map] at ok
  | ok u => rfl

/-- Candidate causes used by this state query, including other producers.
    The act's own scope and history determine actual effectiveness. -/
def Result.related (res : Result producers consumers raw request) (s : StateOrigin) : List TransitionRecord :=
  res.records.filter s.record.sameState

def Result.prior (res : Result producers consumers raw request) (s : StateOrigin) : Truth3 :=
  ((evidence res.sourceCase.atRecord s.record.spec.observed).map (·.resolvesTo3Opt none)).getD .tUnknown

theorem Result.state_history (res : Result producers consumers raw request) (s : StateOrigin) :
    s.record.state res.sourceCase res.records =
      History.state (res.prior s) ((res.related s).map
        (TransitionRecord.effect (s.record.query res.sourceCase.timeline.asOf))) := rfl

theorem Result.principal_read (res : Result producers consumers raw request) (a : Award) (h : a ∈ res.awards) :
    a.origin.port.principal.eval res.input res.consumer.tables = .ok a.origin.principal.val := by
  have ok := (Bool.and_eq_true_iff.mp res.transferred).1
  have pair := (Bool.and_eq_true_iff.mp (List.all_eq_true.mp ok a h)).2
  have hv := eq_of_beq (Bool.and_eq_true_iff.mp pair).2
  simp only [ClaimPort.principal,ValueExpr.eval,hv]
  rfl

/-- The consumer's typed quantity reads the precise bounds produced by
    allocate, even for a missing upper bound. -/
theorem Result.award_read (res : Result producers consumers raw request) (a : Award) (h : a ∈ res.awards) :
    a.origin.port.award.eval res.input res.consumer.tables =
      .ok ⟨some (Int.ofNat a.allocation.lo),a.allocation.hi.map Int.ofNat⟩ := by
  have ok := (Bool.and_eq_true_iff.mp res.transferred).1
  have pair := (Bool.and_eq_true_iff.mp (List.all_eq_true.mp ok a h)).2
  have hv := eq_of_beq (Bool.and_eq_true_iff.mp pair).1
  simp only [ClaimPort.award,ValueExpr.eval,hv]
  change ApproxResult.ok a.amount.val = _
  rw [← a.lower, ← a.upper]

/-- The flag travels separately from the value, including a top interval. -/
theorem Result.amounts_derived (res : Result producers consumers raw request) (a : Award) (h : a ∈ res.awards) :
    a.origin.port.award.readsDerived res.input = true ∧
    a.origin.port.principal.readsDerived res.input = true := by
  have ok := (Bool.and_eq_true_iff.mp res.transferred).1
  exact Bool.and_eq_true_iff.mp (Bool.and_eq_true_iff.mp (List.all_eq_true.mp ok a h)).1

/-- The bridge preserves true, false and unknown for either polarity.
    No synthetic unproven evidence is used to settle an unknown. -/
theorem Result.state_read (res : Result producers consumers raw request) (s : StateOrigin) (h : s ∈ res.states)
    (layer : EvalLayer) (who : String) (neg : Bool) :
    res.consumer.lower res.input layer who neg s.port.premise =
      .atom (.fixedJudgment (s.record.state res.sourceCase res.records)) := by
  have ok := (Bool.and_eq_true_iff.mp res.transferred).2
  obtain ⟨derived,value⟩ := Bool.and_eq_true_iff.mp (List.all_eq_true.mp ok s h)
  simp only [StatePort.premise, Program.lower, evidence, eq_of_beq value, derived]
  cases s.record.state res.sourceCase res.records <;> cases layer <;> rfl

theorem run_congr {a b u v : List StatutePackage}
    (first : ∀ x, buildProgram a x = buildProgram b x)
    (second : ∀ x, buildProgram u x = buildProgram v x)
    (before : a.flatMap StatutePackage.rules = b.flatMap StatutePackage.rules)
    (after : u.flatMap StatutePackage.rules = v.flatMap StatutePackage.rules)
    (c : Case) (plan : Plan) :
    (run a u c plan).map Result.toTrace = (run b v c plan).map Result.toTrace := by
  rw [forget,forget]
  simp only [compute,forward,first,second,before,after]

end LexKernel.Composition

/-! Only a vector of support values leaves a trial. Guessed return edges
    cannot be used to obtain an ordinary one-way composition result. -/
namespace LexKernel.CyclicComposition
open Semantics

/-- One coordinate per consumer rule, read at its own primary support.
    Forward links remain the original typed monetary and historical ports. -/
structure Feedback where
  producers : List StatutePackage
  consumers : List StatutePackage
  plan : Composition.Plan
  sources : List String

namespace Feedback

abbrev Values (f : Feedback) := Fin f.sources.length → Truth3
def key (source : String) := "@cycle/support/" ++ source
def premise (source : String) : ConditionExpr := .fact (key source) "operative support"

private def flag : Truth3 → Option Fact
  | .tTrue => some (.flag true)
  | .tFalse => some (.flag false)
  | .tUnknown => none

variable (f : Feedback) (c : Case)

/-- Return edges have no force at an earlier exercise date. -/
def bind (v : f.Values) : Case :=
  let keys := f.sources.map key
  {c with
    derivedKeys := keys ++ c.derivedKeys
    fact := fun k =>
      let i := keys.indexOf k
      if h : i < f.sources.length then flag (v ⟨i,h⟩) else c.fact k
    evidenceFrom := fun k => if keys.contains k then some c.timeline.asOf else c.evidenceFrom k}

private def delivered (v : f.Values) : Bool :=
  decide (∀ i, (f.bind c v).fact (key (f.sources.get i)) = flag (v i))

private theorem premise_read (p : Program) (v : f.Values) (h : f.delivered c v)
    (i : Fin f.sources.length) (l : EvalLayer) (who : String) (negative : Bool) :
    p.lower (f.bind c v) l who negative (premise (f.sources.get i)) = .atom (.fixedJudgment (v i)) := by
  have hv : ∀ i, (f.bind c v).fact (key (f.sources.get i)) = flag (v i) := of_decide_eq_true h
  have derived : (f.bind c v).derivedKeys.contains (key (f.sources.get i)) = true := by
    simp [bind]
    exact Or.inl ⟨_,List.get_mem f.sources i.val i.isLt,rfl⟩
  simp only [premise,Program.lower,evidence,hv i,derived]
  cases v i <;> cases l <;> rfl

/-- One synchronous trial. The forward program is run once for the entire
    assignment, including when several coordinates compete for the same cap. -/
def trial (v : f.Values) : Except String f.Values := do
  if !f.delivered c v then throw "incomplete feedback"
  c.checkSubmission []
  let keys := f.sources.map key
  if keys.isEmpty || f.sources.any isBlankString || keys.eraseDups != keys then
    throw "empty or ambiguous feedback"
  if keys.any (fun k => c.present k ||
      (c.recorded k).isSome || (c.evidenceFrom k).isSome ||
      (c.disclosed k).isSome || (c.rosters.lookup k).isSome) then
    throw "feedback input collision"
  let r ← Composition.forward f.producers f.consumers (f.bind c v) f.plan keys
  let readings ← f.sources.mapM fun source => do
    let some rule := r.consumer.rules.find? (·.id == source) | throw "missing feedback source"
    return r.consumer.supportTruth r.closure rule rule.primary
  if h : readings.length = f.sources.length then
    return fun i => readings.get (Fin.cast h.symm i)
  else throw "incomplete support vector"

theorem trial_read {v y : f.Values} (h : f.trial c v = .ok y)
    (p : Program) (i : Fin f.sources.length) (l : EvalLayer) (who : String) (negative : Bool) :
    p.lower (f.bind c v) l who negative (premise (f.sources.get i)) = .atom (.fixedJudgment (v i)) := by
  apply f.premise_read c p v _ i l who negative
  cases he : f.delivered c v with
  | true => rfl
  | false =>
    simp only [trial,he,Bool.not_false,↓reduceIte] at h
    contradiction

theorem trial_original {v y : f.Values} (h : f.trial c v = .ok y) :
    c.checkSubmission [] = .ok () := by
  cases hc : c.checkSubmission [] with
  | error msg =>
    cases hd : f.delivered c v <;> simp [trial,hc,hd,Bind.bind,Except.bind,pure,Except.pure,throw,Except.error] at h
  | ok u => rfl

theorem trial_keys {v y : f.Values} (h : f.trial c v = .ok y) :
    (f.bind c v).derivedKeys = f.sources.map key := by
  have original := ((c.checkSubmission_iff []).mp (f.trial_original c h)).1
  simp [bind,original]

theorem trial_congr {a b u v : List StatutePackage}
    (first : ∀ x, buildProgram a x = buildProgram b x)
    (second : ∀ x, buildProgram u x = buildProgram v x)
    (before : a.flatMap StatutePackage.rules = b.flatMap StatutePackage.rules)
    (after : u.flatMap StatutePackage.rules = v.flatMap StatutePackage.rules)
    (raw : Case) (plan : Composition.Plan) (sources : List String)
    (x : Fin sources.length → Truth3) :
    (Feedback.mk a u plan sources).trial raw x = (Feedback.mk b v plan sources).trial raw x := by
  simp only [trial,Composition.forward,first,second,before,after]
  rfl

end Feedback
end LexKernel.CyclicComposition
