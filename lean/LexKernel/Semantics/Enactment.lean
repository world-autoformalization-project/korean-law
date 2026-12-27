import LexKernel.Semantics.CheckedResult
import LexKernel.Semantics.Premises
import LexKernel.Semantics.SharedSupport
import LexKernel.Semantics.Composition
import LexKernel.NormativeIR.Enactment

/-! Prospective whole-edition changes. A Lean author fixes both the authorities
    and the exact texts before any evidence is read. Each instrument gets a
    separate record. A subsequent dispute supplies no legislative evidence. -/
namespace LexKernel.Enactment
open Grounding

private def requiresExercise (act : StatutoryRule) : ConditionExpr → Bool :=
  ConditionExpr.requiresPositive fun
    | .judgment j => j == act.primary
    | .supportedBy id j => id == act.id && j == act.primary
    | _ => false

private def paths (rules : List StatutoryRule) (m : Measure) (rank : NormRank) :
    Except String (StatutoryRule × StatutoryRule) := do
  let some act := rules.find? (·.id == m.exercise) | throw "missing exercise path"
  let some start := rules.find? (·.id == m.commencement) | throw "missing commencement path"
  let .institution _ roles := act.primary | throw "expected institutional exercise"
  let .power _ _ action := m.power | throw "expected a power"
  unless action.scopes.all (fun scope =>
      if scope.parameter then roles == [scope.context] && scope.instanceKey.all (·.2 == m.id.id)
      else scope.context == m.id.id) do
    throw "grant belongs to a different instrument"
  unless ![m.producer,act.id,start.id].any isBlankString &&
      m.producer != act.id && m.producer != start.id &&
      ConditionExpr.requiresPowerFrom m.producer m.power act.pre &&
      act.exerciseAt == some m.event && act.id != start.id && act.primary != start.primary &&
      start.premiseDate.isNone && start.transition.isNone && start.anchor == "asOf" &&
      roles == m.conclusion.fields.map Field.role && start.primary == m.conclusion.template &&
      start.category == .constitutive && requiresExercise act start.pre &&
      start.rank.above rank && act.rank.above rank do
    throw "invalid change authority"
  return (act,start)

/-- A single prospective commencement and a permanent end. Reject additional
    clocks and package-wide metadata whose lifetime would otherwise be ambiguous. -/
private def checkText (t : StatutePackage) (m : Measure) (rank : NormRank) : Except String Unit := do
  unless !isBlankString t.statuteId && !t.rules.isEmpty && t.inputs.isEmpty && t.tables.isEmpty &&
      t.stipulable.isEmpty && t.aggregateCaps.isEmpty && t.mutexes.isEmpty &&
      t.rules.all (fun r => r.rank == rank && r.anchor == "asOf" && r.mutatis.isNone && r.revisions.isEmpty &&
        !isBlankString r.id && !isBlankString r.source.id && !isBlankString r.source.sha256 &&
        r.source.startDate == m.date && r.source.endDate.isNone) do
    throw ("expected a single prospective edition: " ++ t.statuteId)

/-- Repeals take the rank and delegation of the named target. -/
private def Plan.target (p : Plan) (m : Measure) : Except String StatutePackage := do
  if let some old := m.change.prior then
    let some prior := p.measures.find? (·.id == old) | throw "unregistered predecessor"
    let some t := prior.change.text | throw "expected a prior edition"
    unless prior.date.lt m.date && m.change.text.all (fun next =>
        next.statuteId == t.statuteId && next.rules.head?.map (·.rank) == t.rules.head?.map (·.rank)) do
      throw "unrelated or non-earlier predecessor"
    return t
  let some t := m.change.text | throw "missing text"
  return t

private def Plan.rankOf (p : Plan) (m : Measure) : NormRank :=
  (((p.target m).toOption.bind (·.rules.head?)).map (·.rank)).getD p.rank

/-- The catalog already satisfies Authorizes. Each delegated measure must
    additionally use its designated single-subject grant throughout. -/
private def checkDelegation (grant : StatutoryRule) (r : StatutoryRule) : Except String Unit := do
  if let some d := r.delegatedFrom then
    unless grant.authorizes == [d.subject] && d.parentId == grant.id do
      throw "outside declared delegation"

/-- The reviewed declarations can bind a public premise even before a
    measure succeeds. Only released editions enter a running program. -/
private def Plan.candidates (p : Plan) : List StatutoryRule :=
  (p.measures.filterMap (·.change.text)).flatMap (·.rules)

private def Plan.validate (p : Plan) : Except String Unit := do
  let ids := p.measures.map Measure.id
  unless ids.eraseDups == ids do throw "duplicate instrument"
  let roots ← checkedRules p.authorities
  let texts := p.measures.filterMap (·.change.text)
  let catalog ← checkedRules (p.authorities ++ texts)
  let complete ← checkedRules (p.standing ++ texts ++ p.authorities)
  let owners := (p.standing ++ texts).flatMap StatutePackage.declaredRuleIds
  Composition.independentOf roots (complete.filter fun r => owners.contains r.id)
  let reserved := (p.authorities ++ p.standing).map StatutePackage.statuteId
  let mut creations := []
  let mut days := []
  for m in p.measures do
    let _ ← m.key
    let target ← p.target m
    let rank := p.rankOf m
    unless p.rank.atLeast rank do throw "change above plan ceiling"
    -- Declaration checks do not put any candidate into a running program.
    let (act,start) ← paths catalog m rank
    let some grant := catalog.find? (·.id == m.producer) | throw "undeclared grant"
    unless grant.declaresPosition m.power do throw "wrong power"
    for premise in act.pre.leaves do
      if let some (id,_) := premise.powerPath then
        unless catalog.any (fun r => r.id == id && r.rank.above rank) do
          throw "insufficient grant rank"
    for owner in p.measures do
      if owner.change.text.any (fun t => t.rules.any (fun r =>
          [grant.id,act.id,start.id].contains r.id)) then
        unless owner.date.lt m.date do throw "non-prior legislative authority"
        if p.measures.any (fun other => other.date == m.date && other.change.prior == some owner.id) then
          throw "simultaneous authority change"
    unless m.date.isValid do throw "invalid change date"
    if let some t := m.change.text then
      checkText t m rank
    for r in target.rules do
      checkDelegation grant r
    if let .replace _ next := m.change then
      for r in next.rules do checkDelegation grant r
    if m.change.prior.isNone then
      if reserved.contains target.statuteId || creations.contains target.statuteId then
        throw "duplicate or protected statute"
      creations := target.statuteId :: creations
    if days.contains (target.statuteId,m.date) then throw "simultaneous changes to one statute"
    days := (target.statuteId,m.date) :: days

/-- A reviewed candidate is a declaration, never an extra edition,
    stipulation or named path. Keep this operation local to the replay. -/
private def Plan.review (plan : Plan) (_valid : plan.validate = .ok ())
    (packages : List StatutePackage) (raw : Case) :
    Except String { v : Program × Decision // v.2 = v.1.historyDecision raw.atRecord } := do
  raw.checkSubmission []
  let declarations ← linkDeclarations packages plan.candidates
  let p := (← declarations.select raw []).program
  let c := raw.atRecord
  if p.rules.any (fun r => c.timeline.asOf.lt r.source.startDate) then
    throw "future edition"
  let layers := p.effectLayers c
  let _ ← layers.closure.transitions
  return ⟨(p,layers.decision),p.effectLayers_decision c⟩

/-- The optional replay source is part of the type. Independent authority
    projections keep their ordinary public-builder certificate. -/
structure Assessment (packages : List StatutePackage) (source : Option (Plan × Case) := none) where
  input : Case
  program : Program
  decision : Decision
  built : match source with
    | none => buildProgram packages input = .ok program
    | some (p,raw) => raw.atRecord = input ∧ ∃ valid : p.validate = .ok (),
        (p.review valid packages raw).map Subtype.val = .ok (program,decision)
  decided : decision = program.historyDecision input

private def assess (plan : Plan) (valid : plan.validate = .ok ())
    (packages : List StatutePackage) (raw : Case) :
    Except String (Assessment packages (some (plan,raw))) := do
  let r ← certifyResult (plan.review valid packages raw)
  return ⟨raw.atRecord,r.val.val.1,r.val.val.2,
    ⟨rfl,valid,congrArg (Except.map Subtype.val) r.property⟩,r.val.property⟩

theorem Assessment.input_eq {laws p raw} (a : Assessment laws (some (p,raw))) :
    a.input = raw.atRecord := a.built.1.symm

instance {laws p raw} : Subsingleton (Assessment laws (some (p,raw))) where
  allEq
    | ⟨_,_,_,⟨rfl,_,left⟩,_⟩, ⟨_,_,_,⟨rfl,_,right⟩,_⟩ => by
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj (Except.ok.inj (left.symm.trans right))
      rfl

/-- A packaged assessment may be substituted exactly when its plan and
    original input match, even if distinct raw inputs project identically. -/
theorem Assessment.same_iff {laws p q raw other}
    (a : Assessment laws (some (p,raw))) (b : Assessment laws (some (q,other))) :
    (⟨(p,raw),a⟩ : Σ src : Plan × Case, Assessment laws (some src)) = ⟨(q,other),b⟩ ↔
    p = q ∧ raw = other := by
  constructor
  · exact fun h => Prod.mk.inj (congrArg Sigma.fst h)
  · rintro ⟨rfl,rfl⟩
    rw [Subsingleton.elim a b]

/-- No procedural default may turn an epistemically unresolved path into
    authority to amend the corpus. -/
def Assessment.support {packages plan} (a : Assessment packages plan) (r : StatutoryRule) : Truth3 :=
  a.program.sharedSupport a.decision r r.primary

/-- In particular, an enactment must keep a missing exercise or commencement open. -/
theorem Assessment.support_gap {packages plan} (a : Assessment packages plan) (r : StatutoryRule)
    (gap : a.program.missingOrigin r.id r.primary = true) : a.support r = .tUnknown := by
  exact a.program.sharedSupport_gap a.decision r r.primary
    (by simp [StatutoryRule.claims,StatutoryRule.conclusions]) gap

abbrev Records := List (Judgment × Case)

structure Step (plan : Plan) (records : Records) where
  private mk ::
  measure : Measure
  basis : List (Measure × StatutePackage)
  source : Case
  supplied : ∃ k, measure.key = .ok k ∧ records.lookup k = some source
  cutoff : source.timeline.asOf = measure.date
  record : Assessment (plan.authorities ++ basis.map Prod.snd)
    (some (plan,{source with procedure := .openRecord}))
  previous : Assessment (plan.authorities ++ basis.map Prod.snd)
    (some (plan,{source.withCutoff measure.date.previous with procedure := .openRecord}))
  prior : Truth3
  listed : measure ∈ plan.measures

variable {plan : Plan} {records : Records}

theorem Step.source_unique (s t : Step plan records) (same : s.measure = t.measure) :
    s.source = t.source := by
  obtain ⟨k,ls,rs⟩ := s.supplied
  obtain ⟨l,lt,rt⟩ := t.supplied
  rw [same,lt] at ls
  cases Except.ok.inj ls
  exact Option.some.inj (rs.symm.trans rt)

/-- The two prefix-dependent values and the measure suffice. Neither
    evaluation may be chosen independently from a second execution. -/
theorem Step.unique (s t : Step plan records) (same : s.measure = t.measure)
    (basis : s.basis = t.basis) (prior : s.prior = t.prior) : s = t := by
  have src := s.source_unique t same
  obtain ⟨_,_,_,_,_,a,b,_,_⟩ := s
  obtain ⟨_,_,_,_,_,c,d,_,_⟩ := t
  cases same
  cases basis
  cases prior
  cases src
  rw [Subsingleton.elim a c,Subsingleton.elim b d]

theorem Step.dates (s : Step plan records) :
    s.record.input.timeline.asOf = s.measure.date ∧
    s.previous.input.timeline.asOf = s.measure.date.previous := by
  rw [s.record.input_eq,s.previous.input_eq]
  exact ⟨s.cutoff,rfl⟩

/-- Resolve the named paths in the editions admitted to this step. Active
    selection is a separate question for supportTruth on each date. A
    rejected or future proposal never enters the replay's editions. -/
def Step.selected (s : Step plan records) :=
  (paths s.record.program.editions s.measure (plan.rankOf s.measure)).toOption

/-- Use the same named-path lookup on the preceding day's own record. -/
def Step.earlier (s : Step plan records) (start : StatutoryRule) : Truth3 :=
  s.previous.support start

def Step.effective (s : Step plan records) : Truth3 :=
  match s.selected with
  | none => .tFalse
  | some (act,start) =>
    k3And [s.prior, k3Not (s.earlier start), s.record.support act, s.record.support start]

private theorem and_true (x y : Truth3) :
    k3And2 x y = .tTrue ↔ x = .tTrue ∧ y = .tTrue := by
  cases x <;> cases y <;> decide

private theorem and_false (x y : Truth3) :
    k3And2 x y = .tFalse ↔ x = .tFalse ∨ y = .tFalse := by
  cases x <;> cases y <;> decide

/-- For a selected change, a negative answer requires a concrete blocker.
    No procedural failure by itself can establish a failed exercise or
    commencement in the legal history. -/
theorem Step.rejected_iff (s : Step plan records) (act start : StatutoryRule)
    (selected : s.selected = some (act,start)) :
    let d := s.record.program.historyDecision s.record.input
    s.effective = .tFalse ↔
      s.prior = .tFalse ∨ s.earlier start = .tTrue ∨ ∃ r ∈ [act,start],
        s.record.program.supportTruth d.epistemic r r.primary = .tFalse ∧
        s.record.program.supportTruth d.closure r r.primary = .tFalse := by
  have neg (v : Truth3) : k3Not v = .tFalse ↔ v = .tTrue := by cases v <;> decide
  simp [effective, selected, k3And, and_false, neg, Assessment.support,
    Program.sharedSupport, Truth3.common_false, s.record.decided]

theorem Step.authorized (s : Step plan records) (ok : s.effective = .tTrue) :
    ∃ act start, s.selected = some (act,start) ∧
      s.prior = .tTrue ∧ s.earlier start = .tFalse ∧ ∀ r ∈ [act,start],
      let d := s.record.program.historyDecision s.record.input
      s.record.program.supportTruth d.epistemic r r.primary = .tTrue ∧
      s.record.program.supportTruth d.closure r r.primary = .tTrue := by
  unfold effective at ok
  split at ok
  · contradiction
  rename_i act start selected
  simp only [k3And, Assessment.support, Program.sharedSupport, Truth3.common_true, and_true, s.record.decided] at ok
  have neg : ∀ x, k3Not x = .tTrue → x = .tFalse := by intro x; cases x <;> simp [k3Not]
  refine ⟨act,start,selected,ok.1, neg _ ok.2.1, ?_⟩
  intro r hr
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl
  · exact ok.2.2.1
  · exact ok.2.2.2.1

/-- Each edition has its own history. A replacement ends only its named
    predecessor, permanently. Repealing the replacement cannot revive it. -/
def status (steps : List (Step plan records)) (id : Instrument) : Truth3 :=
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

private def release (steps : List (Step plan records)) (s : Step plan records) : Option StatutePackage :=
  if s.effective = .tTrue then s.measure.change.text.map fun t =>
    let endDate := (steps.find? fun later =>
      later.measure.change.prior == some s.measure.id && later.effective == .tTrue).map (·.measure.date)
    untilDate t endDate
  else none

def editions (steps : List (Step plan records)) := steps.filterMap (release steps)

/-- Every newly compiled edition has a listed and effective instrument.
    Step.authorized recovers both named supports from that same step. -/
theorem edition_origin (steps : List (Step plan records)) (t : StatutePackage) (h : t ∈ editions steps) :
    ∃ s ∈ steps, s.measure ∈ plan.measures ∧ s.effective = .tTrue ∧
      ∃ original cutoff, s.measure.change.text = some original ∧ t = untilDate original cutoff := by
  obtain ⟨s,hs,ok⟩ := List.mem_filterMap.mp h
  unfold release at ok
  split at ok
  · rename_i accepted
    obtain ⟨original,source,rfl⟩ := Option.map_eq_some'.mp ok
    exact ⟨s,hs,s.listed,accepted,original,_,source,rfl⟩
  · contradiction

/-- All changes on one day read the same prior state. The edition cutoffs
    retain earlier texts for the compiler's exercise-time selection. -/
private def before (steps : List (Step plan records)) (m : Measure) :=
  steps.filter fun s => s.measure.date.lt m.date

private def basisFor (steps : List (Step plan records)) (m : Measure) :=
  let prior := before steps m
  prior.filterMap fun s => do
    let t ← release prior s
    return (s.measure,t)

/-- Each step was compiled against the exact prefix of this execution. -/
inductive Replay (p : Plan) {records : Records} : List (Step p records) → Prop where
  | empty : Replay p (records := records) []
  | next {steps : List (Step p records)} (history : Replay p steps) (s : Step p records)
      (basis : s.basis = basisFor steps s.measure)
      (prior : s.prior = (s.measure.change.prior.map (status steps)).getD .tTrue) :
      Replay p (steps ++ [s])

/-- Every non-root package read when assessing a measure came from an
    accepted, strictly earlier measure in this very execution. -/
theorem Replay.authority_origin {steps : List (Step plan records)} (h : Replay plan steps) (s : Step plan records) (hs : s ∈ steps)
    (origin : Measure) (t : StatutePackage) (ht : (origin,t) ∈ s.basis) :
    ∃ parent ∈ steps, parent.measure = origin ∧ parent.effective = .tTrue ∧
      parent.measure.date.toOrd < s.measure.date.toOrd ∧
      ∃ original cutoff, parent.measure.change.text = some original ∧ t = untilDate original cutoff := by
  induction h with
  | empty => contradiction
  | @next xs h last basis _ ih =>
    rcases List.mem_append.mp hs with earlier | now
    · obtain ⟨parent,hp,rest⟩ := ih earlier
      exact ⟨parent,List.mem_append_left _ hp,rest⟩
    · obtain rfl := List.mem_singleton.mp now
      rw [basis] at ht
      obtain ⟨parent,hp,read⟩ := List.mem_filterMap.mp ht
      obtain ⟨mem,lt⟩ := List.mem_filter.mp hp
      cases source : release (before xs s.measure) parent with
      | none => simp [source] at read
      | some text =>
        simp [source] at read
        obtain ⟨rfl,rfl⟩ := read
        refine ⟨parent,List.mem_append_left _ mem,rfl,?_,of_decide_eq_true lt,?_⟩
        · unfold release at source
          split at source
          · assumption
          · contradiction
        · unfold release at source
          split at source
          · obtain ⟨original,src,rfl⟩ := Option.map_eq_some'.mp source
            exact ⟨original,_,src,rfl⟩
          · contradiction

/-- Follow one or more uses of actual released editions through the trace.
    Chronology is derived from compilation provenance at each hop. -/
inductive Depends (steps : List (Step plan records)) : Measure → Measure → Prop where
  | direct {s : Step plan records} {parent : Measure} (member : s ∈ steps)
      (t : StatutePackage) (read : (parent,t) ∈ s.basis) :
      Depends steps s.measure parent
  | trans {a b c} : Depends steps a b → Depends steps b c → Depends steps a c

theorem Replay.descending {steps : List (Step plan records)} (h : Replay plan steps) {a b} (chain : Depends steps a b) :
    b.date.toOrd < a.date.toOrd := by
  induction chain with
  | direct member t read =>
    obtain ⟨_,_,rfl,_,lt,_⟩ := h.authority_origin _ member _ t read
    exact lt
  | trans _ _ ab bc => exact Nat.lt_trans bc ab

theorem Replay.no_bootstrap {steps : List (Step plan records)} (h : Replay plan steps) (m : Measure) :
    ¬ Depends steps m m := fun chain => Nat.lt_irrefl _ (h.descending chain)

structure Trace (p : Plan) (records : Records) (dispute : Case) where
  steps : List (Step p records)
  replay : Replay p steps
  downstream : Option (Assessment (p.standing ++ editions steps ++ p.authorities) (some (p,dispute)))

/-- An explicit producer named by standing law cannot be replaced by
    a public proposition. A rejected or not-yet-reached measure can leave
    this dependency unavailable even after a determinate replay. -/
def unavailable (steps : List (Step plan records)) : Except String (List String) := do
  let active := (plan.standing ++ editions steps ++ plan.authorities).flatMap StatutePackage.declaredRuleIds
  let standing := plan.standing.flatMap StatutePackage.declaredRuleIds
  let texts := plan.measures.filterMap (·.change.text)
  let paths ← expandDeclarations ((plan.standing ++ texts ++ plan.authorities).flatMap StatutePackage.rules)
  let dependencies := ((paths.filter fun r => standing.contains r.id).flatMap StatutoryRule.leaves).filterMap fun
    | .supportedBy id _ | .normValid id => some id
    | _ => none
  return dependencies.eraseDups.filter fun id => !active.contains id

private def instrument (m : Measure) (records : Records) :
    Except String { c : Case // (∃ k, m.key = .ok k ∧ records.lookup k = some c) ∧
      c.timeline.asOf = m.date } := do
  let k ← certifyResult m.key
  match h : records.lookup k.val with
  | none => throw "missing instrument record"
  | some c =>
    if d : c.timeline.asOf = m.date then return ⟨c,⟨k.val,k.property,h⟩,d⟩
    else throw "wrong commencement cutoff"

private def replayPlan (plan : Plan) (records : Records) (dispute : Case) :
    Except String (Trace plan records dispute) := do
  let valid := (← certifyResult plan.validate).property
  let keys ← plan.measures.mapM Measure.key
  let supplied := records.map Prod.fst
  unless supplied.eraseDups == supplied && supplied.all keys.contains do
    throw "unknown or duplicate instrument record"
  let mut trace : { steps // Replay plan steps } := ⟨[],.empty⟩
  let order := fun (a b : Measure) => a.date.le b.date
  for h : m in plan.measures.mergeSort order do
    if dispute.timeline.asOf.lt m.date then continue
    -- Nobody may act on a guessed resolution of a previous day.
    if (before trace.val m).any (·.effective == .tUnknown) then break
    let source ← instrument m records
    let c := source.val
    let history := trace
    let basis := basisFor history.val m
    let a ← assess plan valid (plan.authorities ++ basis.map Prod.snd) {c with procedure := .openRecord}
    let previous ← assess plan valid (plan.authorities ++ basis.map Prod.snd) {c.withCutoff m.date.previous with
      procedure := .openRecord}
    if let some d := a.input.timeline.event m.event then
      unless d.isValid && (a.input.recorded m.event).all d.le do
        throw "invalid exercise date or recording order"
    let predecessor := (m.change.prior.map (status history.val)).getD .tTrue
    let listed := (List.mergeSort_perm plan.measures order).mem_iff.mp h
    let s : Step plan records := ⟨m,basis,c,source.property.1,source.property.2,a,previous,predecessor,listed⟩
    let next : { steps // Replay plan steps } :=
      ⟨history.val ++ [s],.next history.property s rfl rfl⟩
    if s.selected.any (fun (_,start) => s.earlier start == .tTrue) then
      throw "already in force before declared date"
    trace := next
  if trace.val.any (·.effective == .tUnknown) then return ⟨trace.val,trace.property,none⟩
  unless (← unavailable trace.val).isEmpty do return ⟨trace.val,trace.property,none⟩
  let result ← assess plan valid (plan.standing ++ editions trace.val ++ plan.authorities) dispute
  return ⟨trace.val,trace.property,some result⟩

/-- Replay certifies prefix dependencies. This extra equation also covers
    chronological traversal, halting and the separate dispute evaluation. -/
structure Result (p : Plan) (records : Records) (dispute : Case) extends Trace p records dispute where
  private mk ::
  computed : replayPlan p records dispute = .ok toTrace

variable {dispute : Case}

def Result.packages (r : Result plan records dispute) : Option (List StatutePackage) :=
  r.downstream.map fun _ => plan.standing ++ editions r.steps ++ plan.authorities

/-- The key is the typed, fully grounded commencement judgment. No case
    may supply a package, a support value, or a choice of authority. -/
def run (plan : Plan) (records : Records) (dispute : Case) :
    Except String (Result plan records dispute) :=
  (certifyResult (replayPlan plan records dispute)).map fun r => ⟨r.val,r.property⟩

theorem Result.rerun (r : Result plan records dispute) : run plan records dispute = .ok r := by
  unfold run
  rw [certifyResult_ok r.computed]
  rfl

instance : Subsingleton (Result plan records dispute) where
  allEq a b := Except.ok.inj (a.rerun.symm.trans b.rerun)

end LexKernel.Enactment
