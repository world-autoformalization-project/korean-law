import LexKernel.Semantics.Compile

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

def InstitutionalAct.valid (e : InstitutionalAct) (knownAt : Date) : Truth3 :=
  k3And [e.power, e.exercise, e.formalities, optBoolToTruth3 (e.occurred.map (·.le knownAt))]

def InstitutionalAct.effective (e : InstitutionalAct) (q : StateQuery) : Truth3 :=
  if e.scope.matches q then
    k3And [e.valid q.knownAt, e.support, optBoolToTruth3 (e.scope.begins.map (·.le q.asOf))]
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
    cases e.exercise <;> cases e.power <;> cases e.formalities <;> rfl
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

structure TransitionRecord where
  rule : String
  spec : TransitionSpec
  act : InstitutionalAct
  result : Judgment

def TransitionRecord.query (r : TransitionRecord) (atDate : Date) : StateQuery :=
  ⟨atDate,atDate,r.spec.actor,r.spec.objectId,r.spec.jurisdiction⟩

/-- Fold only records for the same legal state. Each act checks the scope
    of its own authority, so independent paths remain distinct. -/
def TransitionRecord.state (r : TransitionRecord) (c : Case) (records : List TransitionRecord) : Truth3 :=
  let prior := ((evidence c r.spec.observed).map (·.resolvesTo3Opt none)).getD .tUnknown
  let related := records.filter (fun x => x.result.canonical == r.result.canonical &&
    x.spec.observed == r.spec.observed)
  let state := related.foldl (fun acc x => x.act.applyTo acc) (fun _ => prior)
  state (r.query c.timeline.asOf)

/-- Reuse the actual WFS authority clause, including historical guards and
    producer-specific rebuttals. A transition never writes into the fact map. -/
def Program.transitions (p : Program) (c : Case) (result : RefEvalResult) :
    Except String (List TransitionRecord) := do
  let mut records := []
  for r in p.rules do
    let some s := r.transition | continue
    let .both power (.both exercise _) := r.pre
      | throw ("invalid transition body: " ++ r.id)
    let occurrence := c.timeline.event s.event
    let scope : EffectScope := ⟨[s.actor,s.recipient],s.objectId,s.jurisdiction,
      occurrence.map (·.elapsed s.afterMonths),none⟩
    let lawful := (s.lawful.bind (evidence c)).map (·.resolvesTo3Opt none)
    let act : InstitutionalAct := {
      scope, occurred := occurrence, lawful := lawful.getD .tUnknown
      power := p.preTruth c result r.proponent power
      exercise := p.preTruth c result r.proponent exercise
      support := p.supportTruth result r r.primary }
    let record : TransitionRecord := ⟨r.id,s,act,r.primary⟩
    if act.effective (record.query c.timeline.asOf) == .tTrue &&
        (evidence c s.observed).any (fun e => e.resolvesTo3Opt none == .tFalse) then
      throw ("state observation contradicts established transition: " ++ s.observed)
    records := record :: records
  return records.reverse

end LexKernel
