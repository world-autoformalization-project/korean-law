import LexKernel.Semantics.Composition
import LexKernel.NormativeIR.Grounding

/-! Prospective whole-edition changes. A Lean author fixes both the authorities
    and the exact texts before any evidence is read. Each instrument gets a
    separate record. A subsequent dispute supplies no legislative evidence. -/
namespace LexKernel.Enactment
open Grounding

abbrev Instrument := Entity .action

inductive Change where
  | enact (text : StatutePackage)
  | replace (prior : Instrument) (text : StatutePackage)
  | repeal (prior : Instrument)

def Change.prior : Change → Option Instrument
  | .enact _ => none
  | .replace i _ | .repeal i => some i

def Change.text : Change → Option StatutePackage
  | .enact t | .replace _ t => some t
  | .repeal _ => none

/-- The named exercise must be a prerequisite of the constitutive path.
    Both concern the same instrument in this single-action case. -/
structure Measure where
  id : Instrument
  date : Date
  producer : String
  power : Position
  exercise : String
  event : String
  commencement : String
  conclusion : Signature
  change : Change

def Measure.key (m : Measure) : Except String Judgment := do
  let [⟨role,.action⟩] := m.conclusion.fields | throw "expected one instrument"
  m.conclusion.instantiate [arg role m.id]

structure Plan where
  authorities : List StatutePackage
  standing : List StatutePackage
  measures : List Measure
  rank : NormRank := .statute

private def requires (producer : String) (goal : Judgment) (allowShared : Bool) : ConditionExpr → Bool
  | .judgment j => allowShared && j == goal
  | .supportedBy id j => id == producer && j == goal
  | .clause _ a => requires producer goal allowShared a
  | .both a b => requires producer goal allowShared a || requires producer goal allowShared b
  | .either a b | .guarded _ a b => requires producer goal allowShared a && requires producer goal allowShared b
  | _ => false

private def paths (rules : List StatutoryRule) (m : Measure) (rank : NormRank) :
    Except String (StatutoryRule × StatutoryRule) := do
  let some act := rules.find? (·.id == m.exercise) | throw "missing exercise path"
  let some start := rules.find? (·.id == m.commencement) | throw "missing commencement path"
  let .institution _ roles := act.primary | throw "expected institutional exercise"
  let .power .. := m.power | throw "expected a power"
  unless ![m.producer,act.id,start.id].any isBlankString &&
      m.producer != act.id && m.producer != start.id &&
      requires m.producer (.position m.power) false act.pre &&
      act.exerciseAt == some m.event && act.id != start.id && act.primary != start.primary &&
      start.premiseDate.isNone && start.transition.isNone && start.anchor == "asOf" &&
      roles == m.conclusion.fields.map Field.role && start.primary == m.conclusion.template &&
      start.category == .constitutive && requires act.id act.primary true start.pre &&
      start.rank.level > rank.level && act.rank.level > rank.level do
    throw "invalid change authority"
  return (act,start)

/-- A single prospective commencement and a permanent end. Reject additional
    clocks and package-wide metadata whose lifetime would otherwise be ambiguous. -/
private def checkText (t : StatutePackage) (m : Measure) (rank : NormRank) : Except String Unit := do
  unless !isBlankString t.statuteId && !t.rules.isEmpty && t.inputs.isEmpty && t.tables.isEmpty &&
      t.stipulable.isEmpty && t.aggregateCaps.isEmpty && t.mutexes.isEmpty &&
      t.rules.all (fun r => r.rank == rank && r.anchor == "asOf" && r.mutatis.isNone &&
        !isBlankString r.id && !isBlankString r.source.id && !isBlankString r.source.sha256 &&
        r.source.startDate == m.date && r.source.endDate.isNone) do
    throw ("expected a single prospective edition: " ++ t.statuteId)
  let _ ← checkedRules [t]

private def Plan.validate (p : Plan) : Except String Unit := do
  let ids := p.measures.map Measure.id
  unless ids.eraseDups == ids do throw "duplicate instrument"
  let authority ← checkedRules p.authorities
  let _ ← checkedRules p.standing
  let texts := p.measures.filterMap (·.change.text)
  let downstream ← checkedRules (p.standing ++ texts)
  Composition.isolated authority downstream
  let reserved := (p.authorities ++ p.standing).map StatutePackage.statuteId
  let mut creations := []
  let mut days := []
  for m in p.measures do
    let _ ← m.key
    let (act,_) ← paths authority m p.rank
    -- Inspect all editions here. The grant need only be in force at exercise.
    unless authority.any (fun r => r.id == m.producer && r.conclusions.contains (.position m.power)) do
      throw "undeclared grant"
    for premise in act.pre.leaves do
      if let .supportedBy id (.position (.power ..)) := premise then
        unless authority.any (fun r => r.id == id && r.rank.level > p.rank.level) do
          throw "insufficient grant rank"
    unless Date.parse m.date.iso == some m.date do throw "invalid change date"
    if let some t := m.change.text then
      checkText t m p.rank
      for r in t.rules do
        for edge in r.overrides do
          unless downstream.any (fun target => target.id == edge.target && target.rank.level ≤ r.rank.level) do
            throw "missing or superior override target"
    let statute ← match m.change.prior with
      | none => do
        let some t := m.change.text | throw "missing text"
        if reserved.contains t.statuteId || creations.contains t.statuteId then
          throw "duplicate or protected statute"
        creations := t.statuteId :: creations
        pure t.statuteId
      | some old => do
        let some prior := p.measures.find? (·.id == old) | throw "unregistered predecessor"
        let some t := prior.change.text | throw "expected a prior edition"
        unless prior.date.lt m.date && (m.change.text.all (·.statuteId == t.statuteId)) do
          throw "unrelated or non-earlier predecessor"
        pure t.statuteId
    if days.contains (statute,m.date) then throw "simultaneous changes to one statute"
    days := (statute,m.date) :: days

/-- Both stages retain their own normalized record and checked compilation. -/
structure Assessment (packages : List StatutePackage) where
  input : Case
  program : Program
  decision : Decision
  built : buildProgram packages input = .ok program
  decided : decision = program.historyDecision input

private def assess (packages : List StatutePackage) (raw : Case) :
    Except String (Assessment packages) := do
  let c := raw.atRecord
  unless Date.parse c.timeline.asOf.iso == some c.timeline.asOf do throw "invalid cutoff"
  unless c.stipulations.isEmpty && (c.timeline.event "asOf").isNone do
    throw "stipulated judgment or shadowed cutoff"
  match h : buildProgram packages c with
  | .error msg => throw msg
  | .ok p =>
    if p.rules.any (fun r => c.timeline.asOf.lt r.source.startDate) then
      throw "future edition"
    let d := p.historyDecision c
    let _ ← p.transitions c d.closure
    return ⟨c,p,d,h,rfl⟩

/-- No procedural default may turn an epistemically unresolved path into
    authority to amend the corpus. -/
def Assessment.support {packages} (a : Assessment packages) (r : StatutoryRule) : Truth3 :=
  k3And2 (a.program.supportTruth a.decision.epistemic r r.primary)
    (a.program.supportTruth a.decision.closure r r.primary)

structure Step (plan : Plan) where
  measure : Measure
  record : Assessment plan.authorities
  previous : Assessment plan.authorities
  exercise : StatutoryRule
  commencement : StatutoryRule
  prior : Truth3
  listed : measure ∈ plan.measures
  checked : paths record.program.rules measure plan.rank = .ok (exercise,commencement)

variable {plan : Plan}

/-- Read the named commencement path on the preceding day's own record.
    An unavailable edition or either unresolved layer cannot certify absence. -/
def Step.earlier (s : Step plan) : Truth3 :=
  let a := s.previous
  match a.program.rules.find? (·.id == s.commencement.id) with
  | none => if s.commencement.closedHistory then .tFalse else .tUnknown
  | some r => k3Or2 (a.program.supportTruth a.decision.epistemic r r.primary)
      (a.program.supportTruth a.decision.closure r r.primary)

def Step.effective (s : Step plan) : Truth3 :=
  k3And [s.prior, k3Not s.earlier, s.record.support s.exercise, s.record.support s.commencement]

private theorem and_true (x y : Truth3) :
    k3And2 x y = .tTrue ↔ x = .tTrue ∧ y = .tTrue := by
  cases x <;> cases y <;> decide

theorem Step.authorized (s : Step plan) (ok : s.effective = .tTrue) :
    s.prior = .tTrue ∧ s.earlier = .tFalse ∧ ∀ r ∈ [s.exercise, s.commencement],
      let d := s.record.program.historyDecision s.record.input
      s.record.program.supportTruth d.epistemic r r.primary = .tTrue ∧
      s.record.program.supportTruth d.closure r r.primary = .tTrue := by
  simp only [effective, k3And, Assessment.support, and_true, s.record.decided] at ok
  have neg : ∀ x, k3Not x = .tTrue → x = .tFalse := by intro x; cases x <;> simp [k3Not]
  refine ⟨ok.1, neg _ ok.2.1, ?_⟩
  intro r hr
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl
  · exact ok.2.2.1
  · exact ok.2.2.2.1

/-- Each edition has its own history. A replacement ends only its named
    predecessor, permanently. Repealing the replacement cannot revive it. -/
def status (steps : List (Step plan)) (id : Instrument) : Truth3 :=
  History.holdsAt .tFalse (steps.filterMap fun s =>
    if s.measure.id == id && s.measure.change.text.isSome then
      some ⟨some s.measure.date,true,s.effective⟩
    else if s.measure.change.prior == some id then
      some ⟨some s.measure.date,false,s.effective⟩
    else none)

/-- Only the exclusive cutoff and closed-history flag change in the execution
    view. Original source declarations remain available on the steps. -/
def untilDate (t : StatutePackage) (endDate : Option Date) : StatutePackage :=
  {t with rules := t.rules.map fun r =>
    {r with source := {r.source with endDate}, closedHistory := true}}

private def release (steps : List (Step plan)) (s : Step plan) : Option StatutePackage :=
  if s.effective = .tTrue then s.measure.change.text.map fun t =>
    let endDate := (steps.find? fun later =>
      later.measure.change.prior == some s.measure.id && later.effective == .tTrue).map (·.measure.date)
    untilDate t endDate
  else none

def editions (steps : List (Step plan)) := steps.filterMap (release steps)

/-- Every newly compiled edition has a listed and effective instrument.
    Step.authorized recovers both named supports from that same step. -/
theorem edition_origin (steps : List (Step plan)) (t : StatutePackage) (h : t ∈ editions steps) :
    ∃ s ∈ steps, s.measure ∈ plan.measures ∧ s.effective = .tTrue ∧
      ∃ original cutoff, s.measure.change.text = some original ∧ t = untilDate original cutoff := by
  obtain ⟨s,hs,ok⟩ := List.mem_filterMap.mp h
  unfold release at ok
  split at ok
  · rename_i accepted
    obtain ⟨original,source,rfl⟩ := Option.map_eq_some'.mp ok
    exact ⟨s,hs,s.listed,accepted,original,_,source,rfl⟩
  · contradiction

structure Result (p : Plan) where
  steps : List (Step p)
  downstream : Option (Assessment (p.standing ++ editions steps))

/-- The key is the typed, fully grounded commencement judgment. No case
    may supply a package, a support value, or a choice of authority. -/
def run (plan : Plan) (records : List (Judgment × Case)) (dispute : Case) :
    Except String (Result plan) := do
  plan.validate
  let keys ← plan.measures.mapM Measure.key
  let supplied := records.map Prod.fst
  unless supplied.eraseDups == supplied && supplied.all keys.contains do
    throw "unknown or duplicate instrument record"
  let mut steps : List (Step plan) := []
  let order := fun (a b : Measure) => a.date.le b.date
  for h : m in plan.measures.mergeSort order do
    if dispute.timeline.asOf.lt m.date then continue
    let some c := records.lookup (← m.key) | throw "missing instrument record"
    unless c.timeline.asOf == m.date do throw "wrong commencement cutoff"
    let a ← assess plan.authorities {c with procedure := .openRecord}
    let previous ← assess plan.authorities {c with
      timeline := {c.timeline with asOf := m.date.previous}, procedure := .openRecord}
    if let some d := a.input.timeline.event m.event then
      unless Date.parse d.iso == some d && (a.input.recorded m.event).all d.le do
        throw "invalid exercise date or recording order"
    let before := (m.change.prior.map (status steps)).getD .tTrue
    match selected : paths a.program.rules m plan.rank with
    | .error e => throw e
    | .ok (act,start) =>
      let listed := (List.mergeSort_perm plan.measures order).mem_iff.mp h
      let s : Step plan := ⟨m,a,previous,act,start,before,listed,selected⟩
      if s.earlier == .tTrue then throw "already in force before declared date"
      steps := steps ++ [s]
  if steps.any (·.effective == .tUnknown) then return ⟨steps,none⟩
  let result ← assess (plan.standing ++ editions steps) dispute
  return ⟨steps,some result⟩

end LexKernel.Enactment
