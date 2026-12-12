import LexKernel.Semantics.Enactment
import LexKernel.Laws.Registry

/-! A finite simulation into the InstitutionalAuthority protocol. Compute
    the two endpoints independently, including the edition actually released.
    Reject undecided observations and every missing or extra enabled step. -/
namespace LexKernel.AuthorityRefinement
open Lean Enactment Laws.Constitution.RepublicOfKorea

inductive Stage where
  | beforeVote | voted | served
  deriving DecidableEq, ToJson, Repr

inductive Actor where
  | incumbent | substitute
  deriving DecidableEq, ToJson, Repr

structure Publication where
  actor : Actor
  atStage : Stage
  authorized : Bool
  deriving DecidableEq, ToJson, Repr

structure State where
  quorum : Bool
  passed : Bool := false
  stage : Stage := .beforeVote
  acting : Bool := false
  publication : Option Publication := none
  elapsed : Bool := false
  active : Bool := false
  deriving DecidableEq, ToJson, Repr

inductive Event where
  | passBill | impeach | serve | authorizeSubstitute
  | publishIncumbent | publishSubstitute
  | commencementReached | activateReviewed | activateOther
  deriving DecidableEq, ToJson, Repr

/-- Record the legal change and preserve every unrelated field. These
    checks constrain the observed pair, not the protocol's guards. -/
def effect (s : State) : Event → State
  | .passBill => {s with passed := true}
  | .impeach => {s with stage := .voted}
  | .serve => {s with stage := .served}
  | .authorizeSubstitute => {s with acting := true}
  | .publishIncumbent => {s with publication := some ⟨.incumbent,s.stage,s.acting⟩}
  | .publishSubstitute => {s with publication := some ⟨.substitute,s.stage,s.acting⟩}
  | .commencementReached => {s with elapsed := true}
  | .activateReviewed => {s with active := true}
  | .activateOther => s

private def enabled (s : State) : Event → Bool
  | .passBill => !s.passed && s.quorum
  | .impeach => s.stage == .beforeVote
  | .serve => s.stage == .voted
  | .authorizeSubstitute => !s.acting
  | .publishIncumbent => s.passed && s.publication.isNone && s.stage != .served
  | .publishSubstitute => s.passed && s.publication.isNone && s.acting
  | .commencementReached => s.publication.isSome && !s.elapsed
  | .activateReviewed => !s.active && s.publication.isSome && s.elapsed
  | .activateOther => false

/-- The fault-free TLA+ action relation as a partial function. -/
def next (s : State) (e : Event) : Option State :=
  if enabled s e then some (effect s e) else none

private def authorities := [statute,Laws.Statutes.NationalAssemblyAct.statute]

/-- Each assessment carries the equalities to buildProgram and
    historyDecision. Read support, including rebuttal, on the named path. -/
abbrev Record := Assessment authorities

def support (a : Record) (r : StatutoryRule) := a.support r

theorem supported (a : Record) (r : StatutoryRule) (h : support a r = .tTrue) :
    let d := a.program.historyDecision a.input
    a.program.supportTruth d.epistemic r r.primary = .tTrue ∧
    a.program.supportTruth d.closure r r.primary = .tTrue := by
  have both : ∀ x y, k3And2 x y = .tTrue → x = .tTrue ∧ y = .tTrue := by
    intro x y; cases x <;> cases y <;> decide
  unfold support Assessment.support at h
  rw [a.decided] at h
  exact both _ _ h

structure Snapshot where
  now : Record
  atExercise : Record
  actor : Actor
  editions : List StatutePackage

private def definite (a : Record) (r : StatutoryRule) : Except String Bool := do
  unless a.program.rules.any (·.id == r.id) do throw ("missing rule: " ++ r.id)
  match support a r with
  | .tUnknown => throw ("unresolved projection: " ++ r.id)
  | .tTrue => return true
  | .tFalse => return false

/-- The issued text is fixed in the plan. -/
private def reviewed := "reviewed-edition"

private def established (a : Record) (r : StatutoryRule) := support a r == .tTrue

private def stage (a : Record) : Stage :=
  if established a Laws.Statutes.NationalAssemblyAct.RULE_NA_134_2 then .served
  else if established a RULE_KR_65_2 then .voted else .beforeVote

/-- A publication retains its own date's grant and service status. -/
def project (x : Snapshot) : State :=
  { quorum := established x.now RULE_KR_49_QUORUM
    passed := established x.now RULE_KR_49_PASS
    stage := stage x.now
    acting := established x.now RULE_KR_71
    publication := if established x.now RULE_KR_53_1_PUBLISH then
      some ⟨x.actor,stage x.atExercise,established x.atExercise RULE_KR_71⟩ else none
    elapsed := established x.now RULE_KR_53_7
    active := !x.editions.isEmpty }

/-- Refuse a lossy abstraction. The protocol does not include reinstatement,
    ambiguity, or a publication that is lawful only when assessed later. -/
private def check (x : Snapshot) : Except String Unit := do
  let ids := x.editions.map (·.statuteId)
  unless ids.isEmpty || ids == [reviewed] do throw "unexpected release"
  for a in [x.now,x.atExercise] do
    unless a.input.timeline.event "billPromulgationDate" == some x.atExercise.input.timeline.asOf &&
        a.input.fact "promulgate_law.bySubstitute" == some (.flag (x.actor == .substitute)) do
      throw "publication event or actor drift"
    for r in [RULE_KR_49_QUORUM,RULE_KR_49_PASS,RULE_KR_65_2,
        Laws.Statutes.NationalAssemblyAct.RULE_NA_134_2,RULE_KR_65_3,RULE_KR_71,
        RULE_KR_53_1_PUBLISH,RULE_KR_53_7] do
      let _ ← definite a r
    let served := stage a == .served
    unless served == established a RULE_KR_65_3 && (!served || established a RULE_KR_65_2) do
      throw "outside pending-service protocol"
  if (project x).publication.isSome && !(established x.atExercise RULE_KR_53_1_PUBLISH) then
    throw "retrospective authorization"

theorem publication_supported (x : Snapshot) (h : (project x).publication.isSome) :
    let d := x.now.program.historyDecision x.now.input
    x.now.program.supportTruth d.epistemic RULE_KR_53_1_PUBLISH RULE_KR_53_1_PUBLISH.primary = .tTrue ∧
    x.now.program.supportTruth d.closure RULE_KR_53_1_PUBLISH RULE_KR_53_1_PUBLISH.primary = .tTrue := by
  apply supported
  simpa [project,established] using h

/-- Read the concrete enabling conditions directly from legal support.
    In particular suspension is a different path from service. Their
    coincidence is a checked hypothesis of this pending-case model. -/
def permits (x : Snapshot) : Event → Bool
  | .passBill => !established x.now RULE_KR_49_PASS && established x.now RULE_KR_49_QUORUM
  | .impeach => !established x.now RULE_KR_65_2
  | .serve => established x.now RULE_KR_65_2 && !established x.now RULE_KR_65_3
  | .authorizeSubstitute => !established x.now RULE_KR_71
  | .publishIncumbent => established x.now RULE_KR_49_PASS &&
      !established x.now RULE_KR_53_1_PUBLISH && !established x.now RULE_KR_65_3
  | .publishSubstitute => established x.now RULE_KR_49_PASS &&
      !established x.now RULE_KR_53_1_PUBLISH && established x.now RULE_KR_71
  | .commencementReached => established x.now RULE_KR_53_1_PUBLISH && !established x.now RULE_KR_53_7
  | .activateReviewed => x.editions.isEmpty && established x.now RULE_KR_53_1_PUBLISH &&
      established x.now RULE_KR_53_7
  | .activateOther => false

def pending (x : Snapshot) :=
  let served := established x.now Laws.Statutes.NationalAssemblyAct.RULE_NA_134_2
  (served == established x.now RULE_KR_65_3) && (!served || established x.now RULE_KR_65_2)

private theorem stage_agreement (x : Snapshot) (h : pending x) :
    ((stage x.now == .beforeVote) = !established x.now RULE_KR_65_2) ∧
    ((stage x.now == .voted) = (established x.now RULE_KR_65_2 && !established x.now RULE_KR_65_3)) ∧
    ((stage x.now != .served) = !established x.now RULE_KR_65_3) := by
  unfold pending at h
  unfold stage
  generalize established x.now Laws.Statutes.NationalAssemblyAct.RULE_NA_134_2 = served at *
  generalize established x.now RULE_KR_65_3 = suspended at *
  generalize established x.now RULE_KR_65_2 = voted at *
  cases served <;> cases suspended <;> cases voted <;> first | contradiction | decide

theorem project_next (x : Snapshot) (event : Event) (h : pending x) :
    next (project x) event =
      if permits x event then some (effect (project x) event) else none := by
  obtain ⟨before,vote,service⟩ := stage_agreement x h
  have agree : enabled (project x) event = permits x event := by
    cases event <;> cases hp : established x.now RULE_KR_53_1_PUBLISH <;>
      simp [enabled,permits,project,before,vote,service,hp]
  rw [next,agree]

/-- Both endpoints are independently replayed. The domain assumption
    excludes reinstatement. A failed check aborts the entire export. -/
structure Edge where
  before : Snapshot
  after : Snapshot
  event : Event
  restricted : pending before
  observed : project after =
    if permits before event then effect (project before) event else project before

theorem forward (e : Edge) (changed : project e.before ≠ project e.after) :
    next (project e.before) e.event = some (project e.after) := by
  rw [project_next _ _ e.restricted]
  have obs := e.observed
  split <;> simp_all

theorem disabled (e : Edge) (refused : permits e.before e.event = false) :
    project e.after = project e.before ∧ next (project e.before) e.event = none := by
  rw [project_next _ _ e.restricted, e.observed]
  simp [refused]

theorem substitute_has_grant (e : Edge) (action : e.event = .publishSubstitute)
    (changed : project e.before ≠ project e.after) :
    let a := e.before.now
    let d := a.program.historyDecision a.input
    a.program.supportTruth d.epistemic RULE_KR_71 RULE_KR_71.primary = .tTrue ∧
    a.program.supportTruth d.closure RULE_KR_71 RULE_KR_71.primary = .tTrue := by
  have h := forward e changed
  rw [action] at h
  apply supported
  by_cases no : support e.before.now RULE_KR_71 = .tTrue
  · exact no
  have inactive : (project e.before).acting = false := by simp [project,established,no]
  simp [next,enabled,inactive] at h

private def certify (a b : Snapshot) (event : Event) : Except String Edge := do
  check a
  check b
  if h : pending a then
    if ok : project b = (if permits a event then effect (project a) event else project a)
      then return ⟨a,b,event,h,ok⟩
      else throw s!"simulation failed at {repr event}: {repr (project a)} → {repr (project b)}"
  else throw "outside pending-service protocol"

/-! Closed finite test domain. Vary the actual roster, the effective
    service date and the candidate's qualification. No abstract decision
    bits are supplied to the evaluator. -/
private def day (n : Nat) : Date := ⟨2026,3,n⟩

private structure Trial where
  absent : Nat
  vote : Nat
  service : Nat
  candidate : Bool
  actor : Actor

private def record (t : Trial) (n : Nat) : Case where
  procedure := .openRecord
  timeline := ⟨day n,fun k => match k with
    | "billVoteDate" => some (day 2)
    | "billGovernmentReceiptDate" => some (day 2)
    | "impeachmentVoteDate" => some (day t.vote)
    | "impeachmentServiceDate" => some (day t.service)
    | "actingPresidencyStart" => some (day 5)
    | "actingPresidencyEnd" => some (day 31)
    | "billPromulgationDate" => some (day 6)
    | _ => none⟩
  fact k := match k with
    | "assemblyOrdinaryVote" | "assemblyMotionIsBill" | "noBillReturnWithin15Days"
    | "noSpecialCommencement" | "impeachmentStillPending" | "impeachingPresident"
    | "substituteIsPrimeMinister" | "promulgate_law.inActingScope" => some (.flag true)
    | "billPromulgatedBySpeaker" => some (.flag false)
    | "primeMinisterAvailable" | "presidencyVacant" => some (.flag t.candidate)
    | "billPublicationByImpeachedOfficer" => some (.flag (t.actor == .incumbent))
    | "promulgate_law.bySubstitute" => some (.flag (t.actor == .substitute))
    | _ => none
  slot k := if k == presidentialInability.id then some (.disproved .highProbability) else none
  rosters := [
    ("assemblyMembers",rosterOf ((List.range 3).map fun i =>
      ⟨toString i,if i < t.absent then "absent" else if n < 2 then "abstain" else "yes",.tTrue⟩) false),
    ("impeachmentMembers",rosterOf
      [⟨"1","signedYes",.tTrue⟩,⟨"2","signedYes",.tTrue⟩,⟨"3","unsignedOther",.tTrue⟩] false)]

private def assess (c : Case) : Except String Record := do
  match h : buildProgram authorities c with
  | .error msg => throw msg
  | .ok p => return ⟨c,p,p.historyDecision c,h,rfl⟩

private def text : StatutePackage where
  lawPath := reviewed
  title := "Reviewed fixture"
  statuteId := reviewed
  rules := [{
    id := "reviewed-rule", title := "Reviewed fixture"
    source := ⟨"reviewed-source","1",day 27,none,"fixture"⟩
    proponent := "applicant"
    pre := .fact "fixtureApplication" "Application"
    primary := .institution "fixtureResult" [] }]

private def release (t : Trial) (n : Nat) (other : Bool) : Except String (List StatutePackage) := do
  let some power := RULE_KR_53_1.conclusions.findSome?
      (fun | .position p@(.power ..) => some p | _ => none) | throw "missing institutional grant"
  let bill : Measure :=
    ⟨⟨"bill-A"⟩,day 27,RULE_KR_53_1.id,power,RULE_KR_53_1_PUBLISH.id,"billPromulgationDate",
      RULE_KR_53_7.id,Concepts.promulgatedLawInForce,.enact text⟩
  let plan : Plan := {authorities,standing := [],measures := [bill]}
  let supplied := if other then {bill with id := ⟨"bill-B"⟩} else bill
  let input ← supplied.key
  match run plan [(input,record t 27)] {record t n with rosters := []} with
  | .error msg =>
    if other && msg == "unknown or duplicate instrument record" then return []
    throw msg
  | .ok result =>
    if other then throw "unreviewed record admitted"
    if result.downstream.isNone then throw "unresolved issuance"
    return editions result.steps

private def protocolState (s : State) : Json :=
  (toJson s).setObjVal! "active" (.str (if s.active then "reviewed" else "none"))

private def serialize (e : Edge) := Json.mkObj [
  ("before",protocolState (project e.before)),("after",protocolState (project e.after)),
  ("event",toJson e.event),("date",toJson e.after.now.input.timeline.asOf)]

private def trace (t : Trial) : Except String (List Json) := do
  let atExercise ← assess (record t 6)
  let build : Nat → Except String Snapshot := fun n => do
    return Snapshot.mk (← assess (record t n)) atExercise t.actor []
  let mut current ← build 1
  let start := project current
  unless start == {quorum := start.quorum : State} do throw "invalid initial projection"
  let publish := if t.actor == .incumbent then Event.publishIncumbent else .publishSubstitute
  let events := [(2,Event.passBill),(t.vote,.impeach),(t.service,.serve),(6,publish)] ++
    (if t.candidate then [(5,.authorizeSubstitute)] else [])
  let mut edges := []
  for (n,event) in events.mergeSort (fun a b => a.1 ≤ b.1) do
    let after ← build n
    edges := serialize (← certify current after event) :: edges
    current := after
  let early := {← build 26 with editions := ← release t 26 false}
  let commenced ← build 27
  let foreign := {commenced with editions := ← release t 27 true}
  let active := {commenced with editions := ← release t 27 false}
  for (after,event) in [(early,Event.activateReviewed),(commenced,.commencementReached),
      (foreign,.activateOther),(active,.activateReviewed)] do
    edges := serialize (← certify current after event) :: edges
    current := after
  return edges.reverse

/-- Counterexamples to a projection that equates unknown with false or
    silently exchanges the two actors while preserving the action name. -/
private def negativeControls : Except String Unit := do
  let t : Trial := ⟨0,3,7,false,.incumbent⟩
  let c := record t 6
  let d ← assess c
  let hidden ← assess {c with
    timeline := {c.timeline with event := fun k =>
      if k == "impeachmentServiceDate" then none else c.timeline.event k}}
  if (check ⟨d,d,.substitute,[]⟩).isOk then throw "actor exchange undetected"
  if (check ⟨hidden,hidden,.incumbent,[]⟩).isOk then throw "incomplete service silently closed"

def traces : Except String Json := do
  negativeControls
  let mut traces := []
  for absent in [0,2] do
    for (vote,service) in [(3,4),(3,7),(8,9)] do
      for (grant,actor) in [(false,Actor.incumbent),(false,.substitute),(true,.substitute)] do
        let t : Trial := ⟨absent,vote,service,grant,actor⟩
        traces := (← trace t) :: traces
  return toJson traces.reverse

end LexKernel.AuthorityRefinement
