import LexKernel.Semantics.Dependencies
import LexKernel.Semantics.Obligations

namespace LexKernel
open Semantics

/-- `asOf` dates the legal relation. `knownAt` dates the record used to assess
    it. A later act can affect an earlier relation only in the later record. -/
structure StateQuery where
  asOf : Date
  knownAt : Date
  person : String
  objectId : String
  jurisdiction : String

structure EffectScope where
  persons : List String
  objectId : String
  jurisdiction : String
  begins : Option Date
  ends : Option Date := none

def EffectScope.matches (s : EffectScope) (q : StateQuery) : Bool :=
  s.persons.contains q.person && s.objectId == q.objectId &&
    s.jurisdiction == q.jurisdiction && (s.ends.map (q.asOf.lt ·)).getD true

/-- A query selects the legal date, never the record cutoff. -/
structure EffectQuery where
  legalDate : Date
  person : String
  objectId : String
  jurisdiction : String

def EffectQuery.atRecord (q : EffectQuery) (t : EventTimeline) : StateQuery :=
  ⟨q.legalDate,t.asOf,q.person,q.objectId,q.jurisdiction⟩

/-- Only the given support path is projected. No prior state, alternate
    grounds, observations, or past evaluations are rewritten. -/
def ScopedEffectSpec.applies (s : ScopedEffectSpec) (t : EventTimeline) (support : Truth3)
    (query : EffectQuery) : Truth3 :=
  let q := query.atRecord t
  let scope : EffectScope := ⟨s.persons,s.objectId,s.jurisdiction,t.event s.beginsEvent,none⟩
  if scope.matches q then
    k3And [support, optBoolToTruth3 ((t.event s.occursEvent).map (·.le q.knownAt)),
      optBoolToTruth3 (scope.begins.map (·.le q.asOf))]
  else .tFalse

/-- Statutory transitions require an authorized exercise. An independently
    recorded act may instead have separate findings on its validity and
    the operation of a particular effect. Neither supplies a power. -/
inductive ActBasis where
  | exercise
  | assessed (observedAt : Date) (validity operation : Truth3)

structure InstitutionalAct where
  scope : EffectScope
  occurred : Option Date
  power : Truth3
  exercise : Truth3
  lawful : Truth3
  formalities : Truth3 := .tTrue
  support : Truth3 := .tTrue
  establishes : Bool := true
  knownFrom : Option Date := none
  /-- An explicit end event whose date is not in the record. -/
  endUnknown : Bool := false
  basis : ActBasis := .exercise

def InstitutionalAct.existsAt (e : InstitutionalAct) (knownAt : Date) : Truth3 :=
  if e.knownFrom.any (knownAt.lt ·) then .tFalse else
    k3And2 e.exercise (optBoolToTruth3 (e.occurred.map (·.le knownAt)))

def InstitutionalAct.authorizedExercise (e : InstitutionalAct) (knownAt : Date) : Truth3 :=
  k3And [e.power, e.formalities, e.existsAt knownAt]

def InstitutionalAct.valid (e : InstitutionalAct) (knownAt : Date) : Truth3 :=
  match e.basis with
  | .exercise => e.authorizedExercise knownAt
  | .assessed d validity _ => k3And2 (e.existsAt knownAt) (if knownAt.lt d then .tUnknown else validity)

def InstitutionalAct.operative (e : InstitutionalAct) (knownAt : Date) : Truth3 :=
  match e.basis with
  | .exercise => e.authorizedExercise knownAt
  | .assessed d _ operation => k3And2 (e.existsAt knownAt) (if knownAt.lt d then .tUnknown else operation)

def InstitutionalAct.effective (e : InstitutionalAct) (q : StateQuery) : Truth3 :=
  if e.scope.matches q then
    k3And [e.operative q.knownAt, if e.endUnknown then k3And2 e.support .tUnknown else e.support,
      optBoolToTruth3 (e.scope.begins.map (·.le q.asOf))]
  else .tFalse

abbrev InstitutionalState := StateQuery → Truth3

/-- An independent prior ground survives an uncertain event of the same sign. -/
def InstitutionalAct.applyTo (e : InstitutionalAct) (before : InstitutionalState) :
    InstitutionalState := fun q =>
  if e.establishes then k3Or2 (before q) (e.effective q)
  else k3And2 (before q) (k3Not (e.effective q))

theorem outside_scope_unchanged (e : InstitutionalAct) (before : InstitutionalState)
    (q : StateQuery) (outside : e.scope.matches q = false) :
    e.applyTo before q = before q := by
  simp only [InstitutionalAct.applyTo, InstitutionalAct.effective, outside, Bool.false_eq_true, ↓reduceIte]
  cases e.establishes <;> cases before q <;> rfl

theorem before_start_unchanged (e : InstitutionalAct) (before : InstitutionalState)
    (q : StateQuery) (d : Date) (atDate : e.scope.begins = some d) (early : d.le q.asOf = false) :
    e.applyTo before q = before q := by
  have stopped (x : Truth3) : k3And2 x .tFalse = .tFalse := by cases x <;> rfl
  simp only [InstitutionalAct.applyTo, InstitutionalAct.effective, atDate, Option.map,
    early, optBoolToTruth3, k3And, stopped, show k3And2 .tFalse .tTrue = .tFalse by rfl]
  cases e.scope.matches q <;> cases e.establishes <;> cases before q <;> rfl

theorem before_event_unchanged (e : InstitutionalAct) (before : InstitutionalState)
    (q : StateQuery) (d : Date) (atDate : e.occurred = some d) (future : d.le q.knownAt = false) :
    e.applyTo before q = before q := by
  have absent : e.existsAt q.knownAt = .tFalse := by
    simp only [InstitutionalAct.existsAt, atDate, Option.map, future, optBoolToTruth3]
    split <;> first | rfl | cases e.exercise <;> rfl
  have invalid : e.operative q.knownAt = .tFalse := by
    simp only [InstitutionalAct.operative, InstitutionalAct.authorizedExercise, absent, k3And]
    cases e.basis with
    | exercise => cases e.power <;> cases e.formalities <;> rfl
    | assessed atDate _ value =>
      exact (show ∀ v : Truth3, k3And2 .tFalse v = .tFalse by intro v; cases v <;> rfl)
        (if q.knownAt.lt atDate then .tUnknown else value)
  have stopped (x : Truth3) : k3And2 .tFalse x = .tFalse := by cases x <;> rfl
  simp only [InstitutionalAct.applyTo, InstitutionalAct.effective, invalid, k3And, stopped]
  cases e.scope.matches q <;> cases e.establishes <;> cases before q <;> rfl

/-- Evaluate an occurrence at the same bounds and polarity as a prerequisite. -/
private def Program.preTruth (p : Program) (c : Case) (l : EvalLayer) (result : RefEvalResult)
    (who : String) (a : ConditionExpr) : Truth3 :=
  let cond := p.lower c l who false a
  let eval := fun x y => evalCondPolarity (p.compile c l) (p.environment c) l who false x y cond
  if isDefTrue (eval result.lower result.upper) then .tTrue
  else if canBeTrue (eval result.upper result.lower) then .tUnknown else .tFalse

/-- Re-select editions at exercise. Scheduled dates (e.g. a future expiry)
    remain available for comparisons. Only explicitly later records are hidden. -/
def Case.atExercise (c : Case) (date : Date) : Case :=
  let event := c.timeline.event
  let visible := fun k => !(c.evidenceFrom k).any (date.lt ·)
  {c with
    timeline := ⟨date,event⟩
    evidenceFrom := fun k => if c.present k then c.evidenceFrom k else none
    fact := fun k => if visible k then c.fact k else none
    assessment := fun k => if visible k then c.assessment k else none
    slot := fun k => if visible k then c.slot k else none}

/-- The declared anchor selects the edition. Even a scheduled anchor
    cannot make that edition available before its commencement. -/
def StatutoryRule.availableAtOccurrence (r : StatutoryRule) (atCase : Case) : Bool :=
  r.source.startDate.le atCase.timeline.asOf && r.activeAt atCase

theorem StatutoryRule.explicit_anchor_preserved (r : StatutoryRule) (c : Case)
    (anchor occurrence : Date) (chosen : c.timeline.event r.anchor = some anchor)
    (begun : r.source.startDate.le occurrence = true) :
    r.availableAtOccurrence (c.atExercise occurrence) = r.activeAt c := by
  simp [availableAtOccurrence, activeAt, Case.atExercise, Case.anchor, chosen, begun]

private def Program.atOccurrence (p : Program) (c : Case) (date : Date) : Program × Case :=
  let atCase := c.atExercise date
  let source := if p.editions.isEmpty then p.rules else p.editions
  let rules := source.filter (·.availableAtOccurrence atCase)
  let rules := bindNorms source rules
  let keys := (p.keys ++ rules.flatMap fun r => r.claims ++ r.rebuts.map Judgment.canonical ++
    r.leaves.filterMap (fun | .judgment k | .supportedBy _ k => some k.canonical | _ => none)).eraseDups
  let uncovered := coverageAt source rules keys p.closedSlice
  ({p with rules,keys,uncovered},atCase)

/-- The provenance of a dated norm premise belongs to the historical
    selection. Today's selected producer need not even have existed then. -/
def Program.premiseAt (p : Program) (c : Case) (r : StatutoryRule) : ConditionExpr :=
  if r.normPremises.isEmpty then r.pre else Id.run do
    let event := r.premiseDate.orElse fun _ => r.transition.map (·.event)
    let some day := event.bind c.timeline.event | return r.pre
    if c.timeline.asOf.lt day then return r.pre
    let q := (p.atOccurrence c day).1
    return ((q.rules.find? (·.id == r.id)).getD r).pre

/-- Distinguish an expired but historically available grant from one
    that becomes available only after the exercise. Exceptions stay current. -/
def Program.supportGaps (p : Program) (c : Case) : List (String × Judgment) :=
  let c := c.atRecord
  let missing := fun (q : Program) (date : Date) (a : ConditionExpr) => a.leaves.filterMap fun
    | .supportedBy id k => do
      let origin := p.editions.findSome? fun r => do
        guard (r.id == id)
        let s ← r.obligation
        guard ((Judgment.position s.duty).canonical == k.canonical)
        (← s.accrual).date c.timeline
      let view := match origin with
        | some d => if d.lt date then (p.atOccurrence c d).1 else q
        | none => q
      guard (view.missingOrigin id k)
      return (id,k.canonical)
    | _ => none
  (p.rules.flatMap fun r =>
    let event := r.premiseDate.orElse fun _ => r.transition.map (·.event)
    let (q,day) := match event.bind c.timeline.event with
      | some date => if date.le c.timeline.asOf then ((p.atOccurrence c date).1,date) else (p,c.timeline.asOf)
      | none => (p,c.timeline.asOf)
    let selected := if r.normPremises.isEmpty then r else (q.rules.find? (·.id == r.id)).getD r
    missing q day selected.pre ++ (r.exc.map (missing p c.timeline.asOf)).getD []).eraseDups

/-- The provenance of frozen premises is independent of present-day producers. -/
structure HistoricalInputs where
  slots : List String := []
  stipulations : List Judgment := []

private structure AtExercise where
  power : Truth3
  exercise : Truth3
  inputs : Thunk HistoricalInputs := Thunk.mk fun _ => {}

private structure Replay where
  prior : List (String × AtExercise) := []
  days : List (Date × DutyDay) := []
  dependencies : List ((String × Judgment) × Thunk HistoricalInputs) := []

private def Replay.inherited (h : Replay) (r : StatutoryRule) : List HistoricalInputs :=
  ((h.prior.lookup r.id).map (·.inputs.get)).toList ++ r.leaves.filterMap fun
    | .supportedBy id k => (h.dependencies.lookup (id,k.canonical)).map Thunk.get
    | _ => none

private def Program.dutyRules (p : Program) :=
  (if p.editions.isEmpty then p.rules else p.editions).filterMap fun r => do
    let s ← r.obligation
    return (r,s,← s.accrual)

/-- Earlier exercises cannot draw on future accruals. Same-day events are
    decided together. A frozen duty never grants other powers of the rule. -/
private def Program.withAccruals (p : Program) (t : EventTimeline) (h : Replay) : Program :=
  let accrued := p.dutyRules.filterMap fun (r,s,a) => do
    let k := Judgment.position s.duty
    let v ← match a.date t with
      | none => some Truth3.tUnknown
      | some d =>
        if t.asOf.lt d then some .tFalse else if d == t.asOf then none else
        some (k3And2 (((h.days.lookup d).map (·.support r.id k)).getD .tUnknown)
          (a.onExpiry.continues r.source.endDate t.asOf))
    return ((r.id,k.canonical),v)
  {p with accrued}

private def immediate (r : StatutoryRule) (c : Case) (prior : Option AtExercise) :
    Option Truth3 := do
  let key ← r.premiseDate
  let some date := c.timeline.event key | return .tUnknown
  if c.timeline.asOf.lt date then return .tFalse
  unless r.availableAtOccurrence (c.atExercise date) do
    return if r.closedHistory then .tFalse else .tUnknown
  if date.lt c.timeline.asOf then return (prior.map (·.power)).getD .tUnknown
  prior.map (·.power)

/-- Delay, exceptions and attacks stay in the evaluation-date fixed point. -/
private def Program.compileAt (p : Program) (c : Case) (layer : EvalLayer)
    (prior : List (String × AtExercise)) : CoreProgram :=
  let compiled := p.compile c layer
  if prior.isEmpty && !p.rules.any (·.premiseDate.isSome) then compiled else
    {compiled with rules := (compiled.rules.zip p.rules).map fun (row,r) =>
      match immediate r c (prior.lookup r.id), prior.lookup r.id, r.pre with
      | some value, _, _ => {row with pre := .cConst (.ok value)}
      | none, some a, .both _ (.both _ delay) =>
        {row with pre := .cAnd (.cConst (.ok a.power)) (.cAnd (.cConst (.ok a.exercise)) (p.lower c layer r.proponent false delay))}
      | _,_,_ => row}

private def Program.pastInputs (p : Program) (c : Case) (compiled : CoreProgram)
    (history : Replay) (nodes : List SignedNode) : HistoricalInputs :=
  let earlier := nodes.flatMap fun (i,_) => ((p.rules[i]?).map history.inherited).getD []
  let slots := nodes.flatMap fun (i,_) =>
    match compiled.rules[i]? with
    | some row => row.pre.slots ++ (row.exc.map CoreCond.slots).getD []
    | none => []
  let stips := c.stipulations.filterMap fun (k,_) => do
    guard (p.keys.contains k.canonical &&
      nodes.any (·.1 == p.rules.length + p.keys.indexOf k.canonical))
    return k.canonical
  ⟨(slots ++ earlier.flatMap (·.slots)).eraseDups,
   (stips ++ earlier.flatMap (·.stipulations)).eraseDups⟩

/-- Only an already arisen contribution of an expired record-date edition
    is a candidate. A missing date or a still pending delay creates none.
    Other anchors retain the selection made by the statutory declaration. -/
def StatutoryRule.pastTransition (r : StatutoryRule) (t : EventTimeline) :
    Option (Date × Date) := do
  let s ← r.transition
  let stop ← r.source.endDate
  guard (r.anchor == "asOf" && stop.le t.asOf)
  let event ← t.event s.event
  let onset := event.elapsed s.afterMonths
  guard (r.source.startDate.le event && event.lt stop && onset.lt stop)
  return (onset,stop)

theorem StatutoryRule.pastTransition_before_end (r : StatutoryRule) (t : EventTimeline)
    (onset stop : Date) (h : r.pastTransition t = some (onset,stop)) :
    r.source.endDate = some stop ∧ onset.lt stop = true ∧ stop.le t.asOf = true := by
  unfold pastTransition at h
  cases tr : r.transition <;> simp [tr] at h
  rename_i s
  cases ed : r.source.endDate <;> simp [ed] at h
  rename_i endDate
  cases day : t.event s.event <;> simp [day] at h
  simp [guard] at h
  split at h <;> simp_all <;> try contradiction
  split at h <;> simp_all <;> contradiction

private def Program.pastTransitions (p : Program) (t : EventTimeline) :=
  p.editions.filterMap fun r => do
    let (onset,stop) ← r.pastTransition t
    return (r,onset,stop)

/-- One WFS per distinct earlier date. Each batch sees exactly the same
    previously fixed premises. Same-day immediate exercises share their
    WFS. Future exercises cannot supply an earlier prerequisite. -/
private def Program.authorities (p : Program) (c : Case) (layer : EvalLayer) : Replay := Id.run do
  let source := if p.editions.isEmpty then p.rules else p.editions
  -- A program without dated premises, transitions or accruals has no
  -- batches at any layer. Avoid sorting the empty schedule even in proofs.
  unless source.any (fun r => r.premiseDate.isSome || r.transition.isSome ||
      r.obligation.any (·.accrual.isSome)) do return {}
  let events := source.filterMap fun r =>
    (r.premiseDate.orElse fun _ => r.transition.map (·.event)).map (r,·)
  -- Normally today's fixed point already evaluates today's exercises.
  -- A future-anchored edition in it requires the same filtered batch as a
  -- past day. All exercises in that batch still see one common fixed point.
  let projected := p.rules.any (fun r => c.timeline.asOf.lt r.source.startDate)
  let mut prior : List (String × AtExercise) := []
  let mut dated := []
  for (r,k) in events do
    if (c.timeline.event k).any (c.timeline.asOf.lt ·) then
      prior := (r.id,{power := .tFalse, exercise := .tUnknown}) :: prior
    else if let some date := c.timeline.event k then
      if date.lt c.timeline.asOf || projected then dated := (date,r) :: dated
  let extra := (p.dutyRules.flatMap fun (_,_,a) =>
    (a.date c.timeline).toList ++ (a.checkpoint c.timeline).toList)
    |>.filter fun d => d.lt c.timeline.asOf || (projected && d == c.timeline.asOf)
  let mut history : Replay := {}
  let boundaryDays := (p.pastTransitions c.timeline).flatMap fun (_,onset,stop) => [onset,stop.previous]
  for date in (dated.map Prod.fst ++ extra ++ boundaryDays).eraseDups.mergeSort Date.le do
    let (edition,input) := p.atOccurrence c date
    let old := edition.withAccruals input.timeline history
    let compiled := old.compileAt input layer prior
    let env := old.environment input
    let fixed := refEvalProgram compiled env layer
    -- Share the dated graph lazily. Truth queries never have to force it.
    let graph := Thunk.mk fun _ => compiled.graph
    let previous := {history with prior}
    history := {history with days := (date,⟨old,input,fixed⟩) :: history.days}
    for (r,s,a) in p.dutyRules do
      if a.date c.timeline != some date || !old.rules.any (·.id == r.id) then continue
      let k := (Judgment.position s.duty).canonical
      let deps := Thunk.mk fun _ =>
        let node := if old.origins.contains (r.id,k) then
            old.rules.length + old.keys.length + old.origins.indexOf (r.id,k)
          else (old.rules.map (·.id)).indexOf r.id
        old.pastInputs input compiled previous (reachable graph.get (fun _ => true) (node,false))
      history := {history with dependencies := ((r.id,k),deps) :: history.dependencies}
    for (day,r) in dated do
      if day != date then continue
      let r := if r.normPremises.isEmpty then r else (old.rules.find? (·.id == r.id)).getD r
      let some (power,exercise) := (match r.premiseDate, r.pre with
        | some k, _ => some (r.pre, ConditionExpr.temporal (.window k k 0 0))
        | none, .both a (.both b _) => some (a,b)
        | _,_ => none) | continue
      if !old.rules.any (·.id == r.id) then
        -- A delay in the effect does not close a gap in the text at exercise.
        let absent := if r.closedHistory then Truth3.tFalse else .tUnknown
        prior := (r.id,{power := absent, exercise := .tUnknown}) :: prior
        continue
      let cond := old.lower input layer r.proponent false power
      let status := fun body =>
        let eval := fun a b => evalCondPolarity compiled env layer r.proponent false a b body
        if isDefTrue (eval fixed.lower fixed.upper) then Truth3.tTrue
        else if canBeTrue (eval fixed.upper fixed.lower) then .tUnknown else .tFalse
      let inputs := Thunk.mk fun _ =>
        let nodes := (cond.dependencies compiled false).flatMap (reachable graph.get (fun _ => true))
        let inherited := old.pastInputs input compiled previous ((old.rules.findIdx? (·.id == r.id)).toList.map (·,false) ++ nodes)
        {inherited with slots := (cond.slots ++ inherited.slots).eraseDups}
      let exercised := status (old.lower input layer r.proponent false exercise)
      prior := (r.id,⟨status cond,exercised,inputs⟩) :: prior
  return {history with prior}

/-- The historical core is a compilation of this program with dated
    exercise premises. Reconstruct it only when reasoning about the compiler. -/
def Program.historyPremises (p : Program) (c : Case) (layer : EvalLayer) : Program :=
  p.withAccruals c.atRecord.timeline (p.authorities c.atRecord layer)

private def Program.replayLayer (p : Program) (c : Case) (layer : EvalLayer) : CoreProgram × Replay :=
  let c := c.atRecord
  let h := p.authorities c layer
  ((p.withAccruals c.timeline h).compileAt c layer h.prior,h)

def Program.historyLayer (p : Program) (c : Case) (layer : EvalLayer) : CoreProgram :=
  (p.replayLayer c layer).1

/-- A filtered batch for this date, when present, takes precedence over
    the current selection. Consult the current result only at the cutoff. -/
private def Replay.snapshot (h : Replay) (current : DutyDay) (d : Date) : Option DutyDay :=
  (h.days.lookup d).orElse fun _ => if d == current.input.timeline.asOf then some current else none

/-- Inputs are carried by the same batches that froze their truth values.
    The selected producers at the cutoff need not have existed then. -/
private def Replay.inputs (h : Replay) (p : Program) (compiled : CoreProgram) :
    Nat → HistoricalInputs :=
  if h.prior.isEmpty && h.dependencies.isEmpty then fun _ => {} else
    let graph := Thunk.mk fun _ => compiled.graph
    fun i =>
      let inherited := (reachable graph.get (fun _ => true) (i,false)).flatMap fun (j,_) =>
        ((p.rules[j]?).map h.inherited).getD []
      ⟨(inherited.flatMap (·.slots)).eraseDups, (inherited.flatMap (·.stipulations)).eraseDups⟩

def Program.historyTrace (p : Program) (c : Case) (layer : EvalLayer) :
    CoreProgram × (Nat → HistoricalInputs) :=
  let (compiled,h) := p.replayLayer c layer
  (compiled,h.inputs p compiled)

theorem Program.historyTrace_layer (p : Program) (c : Case) (layer : EvalLayer) :
    (p.historyTrace c layer).1 = p.historyLayer c layer := rfl

def Program.historyDecision (p : Program) (c : Case) : Decision :=
  let c := c.atRecord
  let run := fun l => refEvalProgram (p.historyLayer c l) (p.environment c) l
  let adj := run .adjudicative
  ⟨run .epistemic,adj,if c.procedure == .civilPleading then run .pleadingClosure else adj⟩

/-- Provenance of a past contribution. Even a survival clause cannot
    create missing support or restore support defeated before expiry. -/
structure PastTransition where
  source : Source
  onset : Date
  stop : Date
  atOnset : Truth3
  beforeEnd : Truth3
  policy : TransitionExpiry

def PastTransition.remaining (h : PastTransition) : Truth3 :=
  k3And [h.atOnset,h.beforeEnd,h.policy.continues (some h.stop) h.stop]

theorem PastTransition.continuity (h : PastTransition)
    (began : h.atOnset = .tTrue) (held : h.beforeEnd = .tTrue) :
    h.remaining = match h.policy with
      | .survives => .tTrue
      | .terminates => .tFalse
      | .unresolved => .tUnknown := by
  cases policy : h.policy <;>
    simp [remaining,began,held,policy,DutyExpiry.continues,DutyExpiry.change,Date.le] <;> rfl

theorem PastTransition.needs_support (h : PastTransition) (ok : h.remaining = .tTrue) :
    h.atOnset = .tTrue ∧ h.beforeEnd = .tTrue ∧ h.policy = .survives := by
  unfold remaining at ok
  cases a : h.atOnset <;> cases b : h.beforeEnd <;> cases p : h.policy <;>
    simp [a,b,p,DutyExpiry.continues,DutyExpiry.change,Date.le] at ok ⊢ <;> contradiction

structure TransitionRecord where
  rule : String
  spec : TransitionSpec
  identity : TransitionIdentity
  act : InstitutionalAct
  result : Judgment
  supersedes : List String := []
  /-- Preserve a displacement that took effect at onset after the new state expires. -/
  permanentSupersession : Bool := false
  effectiveUntil : Option String := none
  past : Option PastTransition := none

def TransitionRecord.query (r : TransitionRecord) (atDate : Date) : StateQuery :=
  ⟨atDate,atDate,r.identity.actor,r.identity.objectId,r.spec.jurisdiction⟩

def TransitionRecord.effect (q : StateQuery) (r : TransitionRecord) : History.Effect :=
  let effective := r.act.effective q
  -- Query onset only if reached. Retain record time, unknown end, and empty intervals.
  let displacement := match r.act.scope.begins with
    | some d => if r.permanentSupersession && d.le q.asOf then
        let origin := (r.past.map (·.atOnset)).getD r.act.support
        ({r.act with support := origin} : InstitutionalAct).effective {q with asOf := d}
      else effective
    | none => effective
  ⟨r.rule,⟨r.act.scope.begins,r.act.establishes,effective⟩,r.supersedes,displacement⟩

/-- Matching the querying participant alone would let an A→C change
    determine the state of A→B. Both ordered roles are part of the key. -/
def TransitionRecord.sameState (a b : TransitionRecord) : Bool :=
  a.result.canonical == b.result.canonical && a.spec.observed == b.spec.observed &&
    a.identity == b.identity && a.spec.jurisdiction == b.spec.jurisdiction

/-- Fold only records for the same legal state. Each act checks the scope
    of its own authority, so independent paths remain distinct. -/
def TransitionRecord.state (r : TransitionRecord) (c : Case) (records : List TransitionRecord) : Truth3 :=
  let prior := ((evidence c.atRecord r.spec.observed).map (·.resolvesTo3Opt none)).getD .tUnknown
  let related := records.filter r.sameState
  let q := r.query c.timeline.asOf
  History.state prior (related.map (TransitionRecord.effect q))

/-- Reuse the actual WFS authority clause, including historical guards and
    producer-specific rebuttals. A transition never writes into the fact map. -/
private def Program.projectTransitions (p : Program) (c : Case) (layer : EvalLayer)
    (result : RefEvalResult) (h : Replay) :
    Except String (List TransitionRecord) := do
  let priorRows := p.pastTransitions c.timeline
  unless p.rules.any (·.transition.isSome) || !priorRows.isEmpty do return []
  let rows := p.rules ++ priorRows.map Prod.fst
  let powers := h.prior
  let current := p.withAccruals c.timeline h
  let mut records := []
  for r in rows do
    let some s := r.transition | continue
    let .both power (.both exercise _) := r.pre
      | throw ("invalid transition body: " ++ r.id)
    let occurrence := c.timeline.event s.event
    let untilDate := r.effectiveUntil.bind c.timeline.event
    let identity := r.boundTransition.getD s.identity
    let scope : EffectScope := ⟨[identity.actor,identity.recipient],identity.objectId,s.jurisdiction,
      occurrence.map (·.elapsed s.afterMonths),untilDate⟩
    if scope.begins.any (fun d => untilDate.any (·.lt d)) then
      throw ("end before effective date: " ++ r.id)
    for target in r.supersedes do
      let some prior := rows.find? (·.id == target) | continue
      let some old := prior.transition | throw ("missing replaced transition: " ++ target)
      if occurrence.any (fun d => (c.timeline.event old.event).any (d.lt ·)) then
        throw ("replacement precedes target: " ++ r.id)
    let lawful := (s.lawful.bind (evidence c)).map (·.resolvesTo3Opt none)
    let past := (r.pastTransition c.timeline).map fun (onset,stop) =>
      let support := fun d =>
        ((h.days.lookup d).map (·.support r.id r.primary)).getD .tUnknown
      PastTransition.mk r.source onset stop (support onset) (support stop.previous)
        (r.transitionExpiry.getD .unresolved)
    let act : InstitutionalAct := {
      scope, occurred := occurrence, knownFrom := c.recorded s.event, lawful := lawful.getD .tUnknown
      power := if occurrence.isNone then .tUnknown else match powers.lookup r.id with
        | some past => past.power
        | none => if past.isSome then .tUnknown else current.preTruth c layer result r.proponent power
      exercise := match powers.lookup r.id with
        | some past => past.exercise
        | none => if past.isSome then .tUnknown else current.preTruth c layer result r.proponent exercise
      endUnknown := r.effectiveUntil.isSome && untilDate.isNone
      establishes := !r.terminatesState
      support := match past with
        | some old => old.remaining
        | none => p.supportTruth result r r.primary }
    let record : TransitionRecord := ⟨r.id,s,identity,act,r.primary,r.supersedes,r.permanentSupersession,r.effectiveUntil,past⟩
    records := record :: records
  for record in records do
    let some seen := evidence c record.spec.observed | continue
    if records.any (fun x => x.spec.observed == record.spec.observed && !record.sameState x) then
      throw ("ambiguous state observation: " ++ record.spec.observed)
    let current := record.state c records
    let given := seen.resolvesTo3Opt none
    if current != .tUnknown && given != .tUnknown && current != given then
      throw ("state observation contradicts established transition: " ++ record.spec.observed)
  return records.reverse

/-- Retain dated origins from expired editions. A declaration lacking an
    accrual event can only give a present-tense assessment. -/
private def Program.projectObligations (p : Program) (c : Case) (result : RefEvalResult) (h : Replay) :
    List ObligationRecord :=
  let source := if p.editions.isEmpty then p.rules else p.editions
  if !source.any (·.obligation.isSome) then [] else
  let now := c.timeline.asOf
  let current : DutyDay := ⟨p,c,result⟩
  let snapshot := h.snapshot current
  source.filterMap fun r => do
    let s ← r.obligation
    guard (s.accrual.isSome || p.rules.any (·.id == r.id))
    let .duty debtor creditor _ := s.duty | none
    let start := s.accrual.bind (·.date c.timeline)
    let check := s.accrual.bind (·.checkpoint c.timeline)
    let origin := start.bind snapshot
    let created := s.creation r.id current snapshot
    let q : StateQuery := ⟨now,now,debtor,s.objectId,s.jurisdiction⟩
    let contribution := fun (e : DutyEvent) =>
      let event := (source.find? (·.id == e.producer)).bind (·.exerciseAt)
      let date := event.bind c.timeline.event
      let day := date.bind snapshot
      let atAct := h.prior.lookup e.producer
      let thenCreated := match s.accrual with
        | none => (day.map (·.support r.id (.position s.duty))).getD .tUnknown
        | some a => k3And [created,optBoolToTruth3 (do return (← start).le (← date)),
            (date.map (a.onExpiry.continues r.source.endDate)).getD .tUnknown]
      let view := if s.accrual.isSome then day.getD current else current
      -- A missing exercise date might fall before its rule's repeal. The
      -- current absence of a closed edition cannot prove nonperformance.
      let supported := if s.accrual.isSome && date.isNone &&
          !view.program.rules.any (·.id == e.producer) then Truth3.tUnknown
        else view.support e.producer e.result
      let act : InstitutionalAct := {
        scope := ⟨[debtor,creditor],s.objectId,s.jurisdiction,date,none⟩
        occurred := date, knownFrom := event.bind c.recorded
        power := (atAct.map (·.power)).getD supported
        formalities := thenCreated
        exercise := optBoolToTruth3 (date.map (·.le now))
        lawful := .tUnknown
        support := supported }
      DutyContribution.mk e event ⟨date,true,act.effective q⟩ (day.bind (·.won e.producer s.amountKey))
    let violated := s.violation.map fun (id,k) =>
      match s.accrual with
      | none => k3And2 created (current.support id k)
      | some a =>
        if check.any now.lt then .tFalse else
        k3And [created,(check.map (a.onExpiry.continues r.source.endDate)).getD .tUnknown,
          ((check.bind snapshot).map (·.support id k)).getD .tUnknown]
    return {
      rule := r.id, source := r.source.id, spec := s, created, trigger := start, checkpoint := check
      performances := s.performances.map contribution, releases := s.releases.map contribution
      violated, expiredAt := r.source.endDate.filter (·.le now)
      expiry := s.accrual.bind (·.onExpiry.change r.source.endDate now)
      principal := origin.bind (·.won r.id s.amountKey)
      transfers := s.transfers.map fun x => (x,contribution x.path) }

def Procedure.closureLayer (procedure : Procedure) :=
  if procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative

/-- The layer, decision and provenance are produced together. No public
    projection can pair a different fixed point with these dated batches. -/
structure HistoryEffects where
  private mk ::
  current : DutyDay
  layer : EvalLayer
  compiled : CoreProgram
  prior : Nat → HistoricalInputs
  days : List (Date × DutyDay)
  snapshot : Date → Option DutyDay
  private transitionRows : Thunk (Except String (List TransitionRecord))
  private dutyRows : Thunk (List ObligationRecord)

def HistoryEffects.observedAt (h : HistoryEffects) := h.current.input.timeline.asOf
def HistoryEffects.result (h : HistoryEffects) := h.current.result
def HistoryEffects.transitions (h : HistoryEffects) := h.transitionRows.get
def HistoryEffects.obligations (h : HistoryEffects) := h.dutyRows.get

/-- Read the two public conclusions from one evaluated layer. Unasserted
    answers supply no support. Neither silence nor conflicting determinate
    answers decide the issue. Both paths remain in the judgment audit. -/
private def HistoryEffects.answer (h : HistoryEffects) (positive negative : Judgment) : Truth3 :=
  let supported := fun (k : Judgment) =>
    let i := h.compiled.judgments.indexOf k.ir
    if i < h.compiled.judgments.length then h.result.judgmentTruth h.compiled i else .tFalse
  match supported positive, supported negative with
  | .tTrue, .tFalse => .tTrue
  | .tFalse, .tTrue => .tFalse
  | _, _ => .tUnknown

def HistoryEffects.finding (h : HistoryEffects) (act : String) (question : ActQuestion) : Truth3 :=
  h.answer (.finding act question true) (.finding act question false)

/-- Assess one independently recorded act for the named standard and effect.
    The caller supplies its occurrence, competence and scope. This projection
    cannot change a transition's authority, WFS result or history. -/
def InstitutionalAct.assess (e : InstitutionalAct) (h : HistoryEffects)
    (act standard effect : String) : InstitutionalAct :=
  let validity := h.answer (.validity act .valid) (.validity act .void)
  {e with lawful := h.finding act (.lawfulness standard)
          basis := .assessed h.observedAt validity (h.finding act (.operativeness effect))}

private def Program.replayEffects (p : Program) (c : Case) (l : EvalLayer) : HistoryEffects :=
  let c := c.atRecord
  let (compiled,h) := p.replayLayer c l
  let result := refEvalProgram compiled (p.environment c) l
  let current : DutyDay := ⟨p,c,result⟩
  ⟨current,l,compiled,h.inputs p compiled,h.days,h.snapshot current,
   Thunk.mk (fun _ => p.projectTransitions c l result h),
   Thunk.mk (fun _ => p.projectObligations c result h)⟩

def Program.effectsAt (p : Program) (c : Case) (layer : EvalLayer) : HistoryEffects :=
  p.replayEffects c (match layer with
    | .pleadingClosure => c.procedure.closureLayer
    | other => other)

structure EffectLayers where
  private mk ::
  epistemic : HistoryEffects
  adjudicative : HistoryEffects
  closure : HistoryEffects

def EffectLayers.decision (e : EffectLayers) : Decision :=
  ⟨e.epistemic.result,e.adjudicative.result,e.closure.result⟩

/-- Share one replay per effective layer even when the final policy is open. -/
def Program.effectLayers (p : Program) (c : Case) : EffectLayers :=
  let adj := p.replayEffects c .adjudicative
  ⟨p.replayEffects c .epistemic,adj,
    if c.procedure == .civilPleading then p.replayEffects c .pleadingClosure else adj⟩

theorem Program.effectLayers_decision (p : Program) (c : Case) :
    (p.effectLayers c).decision = p.historyDecision c := by
  unfold Program.effectLayers Program.historyDecision
  dsimp only [EffectLayers.decision, Case.atRecord]
  split <;> rfl

theorem Program.closure_effects (p : Program) (c : Case) :
    (p.effectLayers c).closure = p.effectsAt c .pleadingClosure := by
  have choose (run : EvalLayer → HistoryEffects) :
      (if c.procedure == .civilPleading then run .pleadingClosure else run .adjudicative) =
        run c.procedure.closureLayer := by unfold Procedure.closureLayer; split <;> rfl
  exact choose (p.replayEffects c)

theorem Program.effectsAt_trace (p : Program) (c : Case) (l : EvalLayer) :
    let h := p.effectsAt c l
    (h.compiled,h.prior) = p.historyTrace c h.layer := by
  let layer := (p.effectsAt c l).layer
  change p.historyTrace c.atRecord layer = p.historyTrace c layer
  unfold Program.historyTrace Program.replayLayer
  rw [Case.atRecord_idem]

theorem Program.open_effects (p : Program) (c : Case) (h : c.procedure = .openRecord) :
    p.effectsAt c .pleadingClosure = p.effectsAt c .adjudicative := by
  exact congrArg (p.replayEffects c)
    (show c.procedure.closureLayer = .adjudicative by simp [Procedure.closureLayer,h])

end LexKernel
