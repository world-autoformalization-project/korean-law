import LexKernel.Semantics.Dependencies
import LexKernel.Semantics.History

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

/-- Lawfulness is an independent observation. A law requiring compliance for
    validity must put that requirement in `formalities` explicitly. -/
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

def InstitutionalAct.valid (e : InstitutionalAct) (knownAt : Date) : Truth3 :=
  if e.knownFrom.any (knownAt.lt ·) then .tFalse else
    k3And [e.power, e.exercise, e.formalities, optBoolToTruth3 (e.occurred.map (·.le knownAt))]

def InstitutionalAct.effective (e : InstitutionalAct) (q : StateQuery) : Truth3 :=
  if e.scope.matches q then
    k3And [e.valid q.knownAt, if e.endUnknown then k3And2 e.support .tUnknown else e.support,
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
  have invalid : e.valid q.knownAt = .tFalse := by
    simp only [InstitutionalAct.valid, atDate, Option.map, future, optBoolToTruth3, k3And]
    split <;> first | rfl | cases e.exercise <;> cases e.power <;> cases e.formalities <;> rfl
  have stopped (x : Truth3) : k3And2 .tFalse x = .tFalse := by cases x <;> rfl
  simp only [InstitutionalAct.applyTo, InstitutionalAct.effective, invalid, k3And, stopped]
  cases e.scope.matches q <;> cases e.establishes <;> cases before q <;> rfl

/-- Evaluate an occurrence at the same bounds and polarity as a prerequisite. -/
private def Program.preTruth (p : Program) (c : Case) (result : RefEvalResult)
    (who : String) (a : ConditionExpr) : Truth3 :=
  let l := if c.procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative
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
    slot := fun k => if visible k then c.slot k else none}

private def Program.atOccurrence (p : Program) (c : Case) (date : Date) : Program × Case :=
  let atCase := c.atExercise date
  let source := if p.editions.isEmpty then p.rules else p.editions
  let rules := source.filter fun r =>
    let d := atCase.anchor r.anchor
    -- A scheduled event may select a text for a prospective query. Its
    -- commencement must still precede or coincide with this exercise.
    r.source.startDate.le date && r.source.startDate.le d &&
      (r.source.endDate.map (d.lt ·)).getD true
  let keys := (p.keys ++ rules.flatMap fun r => r.claims ++ r.rebuts.map Judgment.canonical ++
    r.leaves.filterMap (fun | .judgment k | .supportedBy _ k => some k.canonical | _ => none)).eraseDups
  let uncovered := coverageAt source rules keys p.closedSlice
  ({p with rules,keys,uncovered},atCase)

/-- Distinguish an expired but historically available grant from one
    that becomes available only after the exercise. Exceptions stay current. -/
def Program.supportGaps (p : Program) (c : Case) : List (String × Judgment) :=
  let c := c.atRecord
  let missing := fun (q : Program) (a : ConditionExpr) => a.leaves.filterMap fun
    | .supportedBy id k => if q.missingOrigin id k then some (id,k.canonical) else none
    | _ => none
  (p.rules.flatMap fun r =>
    let event := r.premiseDate.orElse fun _ => r.transition.map (·.event)
    let q := match event.bind c.timeline.event with
      | some date => if date.le c.timeline.asOf then (p.atOccurrence c date).1 else p
      | none => p
    missing q r.pre ++ (r.exc.map (missing p)).getD []).eraseDups

/-- The provenance of frozen premises is independent of present-day producers. -/
structure HistoricalInputs where
  slots : List String := []
  stipulations : List Judgment := []

private structure AtExercise where
  power : Truth3
  exercise : Truth3
  inputs : HistoricalInputs := {}
  duties : List (String × Truth3) := []

private def immediate (r : StatutoryRule) (c : Case) (prior : Option AtExercise) :
    Option Truth3 := do
  let key ← r.premiseDate
  let some date := c.timeline.event key | return .tUnknown
  if c.timeline.asOf.lt date then return .tFalse
  unless r.source.startDate.le date && (r.source.endDate.map (date.lt ·)).getD true do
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
    (prior : List (String × AtExercise)) (nodes : List SignedNode) : HistoricalInputs :=
  let earlier := nodes.filterMap fun (i,_) => do
    let row ← compiled.rules[i]?
    return (← prior.lookup row.id).inputs
  let slots := nodes.flatMap fun (i,_) =>
    match compiled.rules[i]? with
    | some row => row.pre.slots ++ (row.exc.map CoreCond.slots).getD []
    | none => []
  let stips := c.stipulations.filterMap fun (k,_) => do
    guard (p.keys.contains k.canonical &&
      nodes.any (·.1 == p.rules.length + p.keys.indexOf k.canonical))
    return k
  ⟨(slots ++ earlier.flatMap (·.slots)).eraseDups,
   (stips ++ earlier.flatMap (·.stipulations)).eraseDups⟩

/-- One WFS per distinct earlier date. Each batch sees exactly the same
    previously fixed premises. Same-day immediate exercises share their
    WFS. Future exercises cannot supply an earlier prerequisite. -/
private def Program.authorities (p : Program) (c : Case) (layer : EvalLayer)
    (trace := false) (trackDuties := false) : List (String × AtExercise) := Id.run do
  let source := if p.editions.isEmpty then p.rules else p.editions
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
  for date in (dated.map Prod.fst).eraseDups.mergeSort Date.le do
    let (old,input) := p.atOccurrence c date
    let compiled := old.compileAt input layer prior
    let env := old.environment input
    let fixed := refEvalProgram compiled env layer
    let graph := if trace then compiled.graph else []
    let previous := prior
    for (day,r) in dated do
      if day != date then continue
      let some (power,exercise) := (match r.premiseDate, r.pre with
        | some k, _ => some (r.pre, ConditionExpr.temporal (.window k k 0 0))
        | none, .both a (.both b _) => some (a,b)
        | _,_ => none) | continue
      if !old.rules.any (·.id == r.id) then
        let absent := if r.premiseDate.isSome && !r.closedHistory then Truth3.tUnknown else .tFalse
        prior := (r.id,{power := absent, exercise := .tUnknown}) :: prior
        continue
      let cond := old.lower input layer r.proponent false power
      let status := fun body =>
        let eval := fun a b => evalCondPolarity compiled env layer r.proponent false a b body
        if isDefTrue (eval fixed.lower fixed.upper) then Truth3.tTrue
        else if canBeTrue (eval fixed.upper fixed.lower) then .tUnknown else .tFalse
      let inputs := if trace then
          let nodes := (cond.dependencies compiled false).flatMap (reachable graph (fun _ => true))
          let inherited := old.pastInputs input compiled previous nodes
          {inherited with slots := (cond.slots ++ inherited.slots).eraseDups}
        else {}
      let exercised := status (old.lower input layer r.proponent false exercise)
      -- A later obligation cannot be discharged by an earlier act which
      -- happened to be effective for an independent purpose.
      let duties := if trackDuties then old.rules.filterMap fun debtor => do
          let s ← debtor.obligation
          guard ((s.performances ++ s.releases).any (·.producer == r.id))
          return (debtor.id,old.supportTruth fixed debtor (.position s.duty))
        else []
      prior := (r.id,⟨status cond,exercised,inputs,duties⟩) :: prior
  return prior

def Program.historyLayer (p : Program) (c : Case) (layer : EvalLayer) : CoreProgram :=
  let c := c.atRecord
  p.compileAt c layer (p.authorities c layer)

/-- Preserve historical inputs even if their earlier source expired or a
    different producer independently proves the same proposition today. -/
def Program.historyTrace (p : Program) (c : Case) (layer : EvalLayer) :
    CoreProgram × (Nat → HistoricalInputs) :=
  let c := c.atRecord
  if !p.rules.any (fun r => r.transition.isSome || r.premiseDate.isSome) then (p.compile c layer,fun _ => {}) else
  let prior := p.authorities c layer true
  let compiled := p.compileAt c layer prior
  if prior.isEmpty then (compiled,fun _ => {}) else
    let graph := compiled.graph
    (compiled,fun i =>
      let inherited := (reachable graph (fun _ => true) (i,false)).filterMap fun (j,_) => do
        let r ← p.rules[j]?
        return (← prior.lookup r.id).inputs
      ⟨(inherited.flatMap (·.slots)).eraseDups, (inherited.flatMap (·.stipulations)).eraseDups⟩)

def Program.historyDecision (p : Program) (c : Case) : Decision :=
  let c := c.atRecord
  let run := fun l => refEvalProgram (p.historyLayer c l) (p.environment c) l
  let adj := run .adjudicative
  ⟨run .epistemic,adj,if c.procedure == .civilPleading then run .pleadingClosure else adj⟩

structure TransitionRecord where
  rule : String
  spec : TransitionSpec
  act : InstitutionalAct
  result : Judgment
  supersedes : List String := []
  /-- Preserve a displacement that took effect at onset after the new state expires. -/
  permanentSupersession : Bool := false
  effectiveUntil : Option String := none

def TransitionRecord.query (r : TransitionRecord) (atDate : Date) : StateQuery :=
  ⟨atDate,atDate,r.spec.actor,r.spec.objectId,r.spec.jurisdiction⟩

def TransitionRecord.effect (q : StateQuery) (r : TransitionRecord) : History.Effect :=
  let effective := r.act.effective q
  -- Query onset only if reached. Retain record time, unknown end, and empty intervals.
  let displacement := match r.act.scope.begins with
    | some d => if r.permanentSupersession && d.le q.asOf then
        r.act.effective {q with asOf := d} else effective
    | none => effective
  ⟨r.rule,⟨r.act.scope.begins,r.act.establishes,effective⟩,r.supersedes,displacement⟩

/-- Matching the querying participant alone would let an A→C change
    determine the state of A→B. Both ordered roles are part of the key. -/
def TransitionRecord.sameState (a b : TransitionRecord) : Bool :=
  a.result.canonical == b.result.canonical && a.spec.observed == b.spec.observed &&
    a.spec.actor == b.spec.actor && a.spec.recipient == b.spec.recipient &&
    a.spec.objectId == b.spec.objectId && a.spec.jurisdiction == b.spec.jurisdiction

/-- Fold only records for the same legal state. Each act checks the scope
    of its own authority, so independent paths remain distinct. -/
def TransitionRecord.state (r : TransitionRecord) (c : Case) (records : List TransitionRecord) : Truth3 :=
  let prior := ((evidence c.atRecord r.spec.observed).map (·.resolvesTo3Opt none)).getD .tUnknown
  let related := records.filter r.sameState
  let q := r.query c.timeline.asOf
  History.state prior (related.map (TransitionRecord.effect q))

/-- Reuse the actual WFS authority clause, including historical guards and
    producer-specific rebuttals. A transition never writes into the fact map. -/
def Program.transitions (p : Program) (c : Case) (result : RefEvalResult) :
    Except String (List TransitionRecord) := do
  let layer := if c.procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative
  let c := c.atRecord
  let powers := p.authorities c layer
  let mut records := []
  for r in p.rules do
    let some s := r.transition | continue
    let .both power (.both exercise _) := r.pre
      | throw ("invalid transition body: " ++ r.id)
    let occurrence := c.timeline.event s.event
    let untilDate := r.effectiveUntil.bind c.timeline.event
    let scope : EffectScope := ⟨[s.actor,s.recipient],s.objectId,s.jurisdiction,
      occurrence.map (·.elapsed s.afterMonths),untilDate⟩
    if scope.begins.any (fun d => untilDate.any (·.lt d)) then
      throw ("end before effective date: " ++ r.id)
    for target in r.supersedes do
      let some prior := p.rules.find? (·.id == target) | continue
      let some old := prior.transition | throw ("missing replaced transition: " ++ target)
      if occurrence.any (fun d => (c.timeline.event old.event).any (d.lt ·)) then
        throw ("replacement precedes target: " ++ r.id)
    let lawful := (s.lawful.bind (evidence c)).map (·.resolvesTo3Opt none)
    let act : InstitutionalAct := {
      scope, occurred := occurrence, knownFrom := c.recorded s.event, lawful := lawful.getD .tUnknown
      power := if occurrence.isNone then .tUnknown else
        ((powers.lookup r.id).map (·.power)).getD (p.preTruth c result r.proponent power)
      exercise := ((powers.lookup r.id).map (·.exercise)).getD (p.preTruth c result r.proponent exercise)
      endUnknown := r.effectiveUntil.isSome && untilDate.isNone
      establishes := !r.terminatesState
      support := p.supportTruth result r r.primary }
    let record : TransitionRecord := ⟨r.id,s,act,r.primary,r.supersedes,r.permanentSupersession,r.effectiveUntil⟩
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

/-- Each contribution points back to an independently rebuttable judgment. -/
structure DutyContribution where
  path : DutyEvent
  event : Option String
  change : History.Change

structure ObligationRecord where
  rule : String
  spec : ObligationSpec
  created : Truth3
  performances : List DutyContribution
  releases : List DutyContribution
  violated : Option Truth3

private def ObligationRecord.ended (r : ObligationRecord) : Truth3 :=
  History.holdsAt .tFalse ((r.performances ++ r.releases).map (·.change))

/-- A candidate can explain the first extinction unless a strictly earlier
    event of the other kind is certain. Ties and undated evidence admit both. -/
private def possibleFirst (xs ys : List DutyContribution) : Bool :=
  xs.any fun x => x.change.effective != .tFalse && !ys.any fun y =>
    y.change.effective == .tTrue &&
      y.change.effectiveFrom.any fun a => x.change.effectiveFrom.any (a.lt ·)

private def ObligationRecord.cause (r : ObligationRecord) (xs ys : List DutyContribution) : Truth3 :=
  let first := if !possibleFirst xs ys then Truth3.tFalse
    else if possibleFirst ys xs then .tUnknown else .tTrue
  k3And [r.created,r.ended,first]

def ObligationRecord.released (r : ObligationRecord) : Truth3 :=
  r.cause r.releases r.performances

def ObligationRecord.discharged (r : ObligationRecord) : Truth3 :=
  r.cause r.performances r.releases

def ObligationRecord.outstanding (r : ObligationRecord) : Truth3 :=
  k3And2 r.created (k3Not r.ended)

theorem discharge_ends_duty (r : ObligationRecord) (h : r.discharged = .tTrue) :
    r.outstanding = .tFalse := by
  have closed (a b c : Truth3) (ht : k3And [a,b,c] = .tTrue) :
      k3And2 a (k3Not b) = .tFalse := by
    cases a <;> cases b <;> cases c <;> first | rfl | contradiction
  unfold ObligationRecord.discharged ObligationRecord.cause at h
  exact closed _ _ _ h

/-- Query the operative layer of the same history used for the decision.
    Omission evidence can rule out an undated act, but a negative answer
    to an omission question supplies neither a valid act nor a date. -/
def Program.obligations (p : Program) (c : Case) (result : RefEvalResult) :
    List ObligationRecord :=
  if !p.rules.any (·.obligation.isSome) then [] else
  let c := c.atRecord
  let now := c.timeline.asOf
  let layer := if c.procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative
  let prior := p.authorities c layer false true
  let support := fun (id : String) (k : Judgment) =>
    match p.rules.find? (·.id == id) with
    | some r => p.supportTruth result r k
    | none => if p.missingOrigin id k then .tUnknown else .tFalse
  p.rules.filterMap fun r => do
    let s ← r.obligation
    let .duty debtor creditor _ := s.duty | none
    let created := p.supportTruth result r (.position s.duty)
    let q : StateQuery := ⟨now,now,debtor,s.objectId,s.jurisdiction⟩
    let contribution := fun (e : DutyEvent) =>
      let event := (p.rules.find? (·.id == e.producer)).bind (·.exerciseAt)
      let date := event.bind c.timeline.event
      let atAct := prior.lookup e.producer
      let thenCreated := if date == some now then created else
        (atAct.bind fun a => a.duties.lookup r.id).getD .tUnknown
      -- An immediate exercise requires a named power on every branch.
      -- Its frozen prerequisites include the exercise formalities.
      let act : InstitutionalAct := {
        scope := ⟨[debtor,creditor],s.objectId,s.jurisdiction,date,none⟩
        occurred := date, knownFrom := event.bind c.recorded
        power := (atAct.map (·.power)).getD (support e.producer e.result)
        formalities := thenCreated
        exercise := optBoolToTruth3 (date.map (·.le now))
        lawful := .tUnknown
        support := support e.producer e.result }
      DutyContribution.mk e event ⟨date,true,act.effective q⟩
    let violated := s.violation.map fun (id,k) => k3And2 created (support id k)
    return ⟨r.id,s,created,s.performances.map contribution,s.releases.map contribution,violated⟩

end LexKernel
