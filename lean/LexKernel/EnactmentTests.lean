import LexKernel.Semantics.Enactment
import LexKernel.Application.NormReview

namespace LexKernel.EnactmentTests
open Grounding Enactment

private def day (m : Nat) : Date := ⟨2026,m,2⟩
private def package (id : String) (rules : List StatutoryRule) : StatutePackage :=
  {lawPath := "test", title := id, statuteId := id, rules}
private def always : ConditionExpr := .cmp (u := .scalar) .eq (.const 0) (.const 0)
private def power : Position := .power "A" "B" {id := "publish"}
private def grant : StatutoryRule where
  id := "power"
  title := "change"
  source := ⟨"test","1",⟨2025,1,1⟩,none,"fixture"⟩
  rank := .constitution
  proponent := "A"
  pre := .fact "authorized" "authorized"
  primary := .position power

private def exercise := {grant with
  id := "issue"
  pre := .supportedBy grant.id grant.primary
  exerciseAt := some "publication"
  primary := .institution "issued" ["bill"]}

private def force : Signature := ⟨"effective",[⟨"bill",.action⟩],by decide⟩
private def start := {grant with
  id := "inForce", category := .constitutive
  pre := 판단 exercise.primary 그리고 사실 "final" "final" 그리고
    .temporal (.dayLE (.event "publication") .asOf 1)
  primary := force.template}

private def permission := Judgment.institution "permitted" ["applicant"]
private def text (m : Nat) (pre : ConditionExpr) : StatutePackage :=
  package "law" [{grant with
    id := "edition" ++ toString m, rank := .statute, pre, primary := permission
    source := {grant.source with startDate := day m}}]

private def enact : Measure :=
  ⟨⟨"a"⟩,day 1,grant.id,power,exercise.id,"publication",start.id,force,.enact (text 1 always)⟩
private def replace := {enact with
  id := ⟨"b"⟩, date := day 2
  change := .replace enact.id (text 2 (.fact "qualified" "qualified"))}
private def repeal := {enact with id := ⟨"c"⟩, date := day 3, change := .repeal replace.id}

private def current := {grant with
  id := "today", rank := .statute, pre := .judgment permission
  primary := .institution "admitted" ["applicant"]}
private def standing := {current with
  id := "request", pre := always
  primary := .position (.power "applicant" "board" {id := "apply"})}
private def past := {current with
  id := "filed", exerciseAt := some "application"
  pre := .both (.supportedBy standing.id standing.primary) current.pre
  primary := .institution "application_valid" ["applicant"]}

private def plan : Plan :=
  ⟨[package "authority" [grant,exercise,start]], [package "standing" [current,standing,past]],
   [repeal,enact,replace], .statute⟩

private def answers (value : String → Bool) (k : String) : Option Fact :=
  if ["authorized","qualified","final","missing","withinScope","listed","determination"].contains k then
    some (.flag (value k))
  else none

private def publicationDate (day : Date) (key : String) : Option Date :=
  if key == "publication" then some day else none

private def sample (date : Date) (event := "publication") (atDate := date.previous) : Case where
  timeline := ⟨date,fun k => if k == event then some atDate else none⟩
  fact := answers (· != "qualified")
  slot _ := none

private def record (m : Measure) (c : Case) := (force.ground (m.id,()),c)
private def first := record enact (sample enact.date)
private def second := record replace (sample replace.date)
private def third := record repeal (sample repeal.date)
private def records := [third,second,first]

-- The prospective date is available in both records. A separate rule
-- scheduled for that date cannot confer authority or block a valid change.
private def prospective (required : Bool) := do
  let future := {grant with
    id := "future", anchor := "scheduled", primary := .institution "later" []
    source := {grant.source with startDate := day 2}}
  let commencement := if required then
      {start with pre := .both start.pre (.supportedBy future.id future.primary)}
    else start
  let p := {plan with
    standing := [], measures := [enact]
    authorities := [package "authority" [grant,exercise,commencement,future]]}
  let c := {first.2 with timeline := ⟨enact.date,fun k =>
    if k == "scheduled" then some (day 2) else first.2.timeline.event k⟩}
  let r ← run p [record enact c] c
  return (r.steps.map Step.effective,r.downstream.isSome)

#guard (prospective false).toOption == some ([.tTrue],true)
#guard (prospective true).toOption == some ([.tUnknown],false)

private def observe (d : Date) (application := day 1) (inputs := records) (p := plan) := do
  let r ← run p inputs (sample d "application" application)
  let some a := r.downstream | throw "unresolved"
  return (r.steps.map Step.effective, status r.steps enact.id, status r.steps replace.id,
    a.decision.closure.ruleTruth 0, a.decision.closure.ruleTruth 2)

-- The dispute supports commencement one day too late. Both programs
-- have identical authority packages. Only the earlier record belongs
-- to this measure and it cannot release the proposed edition.
private def lateStart := do
  let p := {plan with standing := [],measures := [enact]}
  let onDay := sample enact.date "publication" enact.date
  let later := onDay.withCutoff enact.date.next
  let r ← run p [record enact onDay] later
  let some s := r.steps.head? | throw "missing step"
  let some d := r.downstream | throw "missing dispute"
  return (s.previous.support start,s.record.support start,d.support start,
    s.effective,(editions r.steps).isEmpty)
#guard lateStart.toOption == some (.tFalse,.tFalse,.tTrue,.tFalse,true)

-- The procedure, raw input and plan must agree, even when neither
-- assessment could distinguish the two projected records.
example {laws p} (a b : Assessment laws (some (p,first.2))) : a = b :=
  Subsingleton.elim _ _

example {laws p} (a : Assessment laws (some (p,first.2)))
    (b : Assessment laws (some (p,first.2.withCutoff enact.date.next))) :
    (⟨(p,first.2),a⟩ : Σ src : Plan × Case, Assessment laws (some src)) ≠
    ⟨(p,first.2.withCutoff enact.date.next),b⟩ := by
  intro h
  have eq := (Assessment.same_iff a b).mp h
  have bad := congrArg (fun c : Case => c.timeline.asOf) eq.2
  contradiction

-- Reordering records or declarations cannot supply a later power to an earlier filing.
#guard (observe (day 1).previous).toOption == some ([],.tFalse,.tFalse,.tFalse,.tFalse)
#guard (observe (day 1)).toOption == some ([.tTrue],.tTrue,.tFalse,.tTrue,.tTrue)
#guard (observe (day 2)).toOption == some ([.tTrue,.tTrue],.tFalse,.tTrue,.tFalse,.tTrue)
#guard (observe (day 3)).toOption ==
  some ([.tTrue,.tTrue,.tTrue],.tFalse,.tFalse,.tFalse,.tTrue)
#guard (observe (day 3) (day 1).previous).toOption ==
  some ([.tTrue,.tTrue,.tTrue],.tFalse,.tFalse,.tFalse,.tFalse)
#guard (observe (day 3) (day 2)).toOption ==
  some ([.tTrue,.tTrue,.tTrue],.tFalse,.tFalse,.tFalse,.tFalse)

-- A reviewed candidate identifies a premise even before commencement.
-- It adds no rule, no open historical gap and no private support path.
private def beforeRelease : Except String (List String × Truth3 × Bool) := do
  let c := sample (day 1).previous
  let result ← run plan [] c
  let some laws := result.packages | throw "unresolved"
  let some a := result.downstream | throw "missing replay"
  let denied := (buildProgram laws c).toOption.isNone && (checkedRules laws).toOption.isNone
  return (a.program.editions.map (·.id), a.decision.closure.ruleTruth 0, denied && a.program.uncovered.isEmpty)

#guard beforeRelease.toOption == some (["today","request","filed","power","issue","inForce"],.tFalse,true)
example : List StatutePackage → Except String (List StatutoryRule) := @checkedRules
example : List StatutePackage → Case → List String → Except String Program := @buildProgram

-- An unverified measure cannot be used just to legalize a negative read,
-- even before its date. A reached measure cannot be skipped by its caller.
private def negative := {plan with standing := [package "standing" [{current with pre := .neg current.pre}]]}

-- A gap in either named path must not make the negative standing premise
-- true. A certified absence may block the change and permit that reading.
private def gapTest (rules : List StatutoryRule) : Except String (List Truth3 × Option Truth3) := do
  let p := {negative with authorities := [package "authority" rules]}
  let r ← run p [first] first.2
  return (r.steps.map Step.effective, r.downstream.map fun a => a.decision.closure.ruleTruth 0)

private def outside (r : StatutoryRule) (closed := false) (fromDate := day 2) :=
  {r with source := {r.source with startDate := fromDate}, closedHistory := closed}
private def ended (r : StatutoryRule) (closed := false) :=
  {r with source := {r.source with endDate := some enact.date}, closedHistory := closed}

#guard (gapTest [grant,exercise,start]).toOption == some ([.tTrue],some .tFalse)
#guard (gapTest [grant,exercise,outside start]).toOption == some ([.tUnknown],none)
#guard (gapTest [grant,outside exercise,start]).toOption == some ([.tUnknown],none)
#guard (gapTest [outside grant,exercise,start]).toOption == some ([.tUnknown],none)
#guard (gapTest [grant,exercise,ended start]).toOption == some ([.tUnknown],none)
#guard (gapTest [grant,exercise,ended start true]).toOption == some ([.tFalse],some .tTrue)
#guard (gapTest [grant,outside exercise true,start]).toOption == some ([.tFalse],some .tTrue)
#guard (gapTest [grant,exercise,outside start true]).toOption == some ([.tFalse],some .tTrue)
#guard (gapTest [grant,exercise,outside start,{start with id := "other"}]).toOption ==
  some ([.tUnknown],none)
-- Commencement today still requires evidence of absence yesterday.
#guard (gapTest [grant,exercise,outside start false enact.date]).toOption == some ([.tUnknown],none)
#guard (gapTest [grant,exercise,outside start true enact.date]).toOption == some ([.tTrue],some .tFalse)
-- Independent objections can still rule out the instrument.
#guard (gapTest [grant,outside exercise,{start with exc := some always}]).toOption ==
  some ([.tFalse],some .tTrue)

#guard (run {negative with measures := [{enact with producer := "absent"}]} []
  (sample (day 1).previous)).toOption.isNone
#guard (run negative [] (sample (day 1))).toOption.isNone
private def named := {current with pre := .supportedBy "edition1" permission}
#guard (run {plan with standing := [package "standing" [named]]} []
  (sample (day 1).previous)).toOption.any fun result => result.downstream.isNone
#guard (observe (day 1).previous (inputs := []) (p := {plan with measures := []})).toOption.isNone

-- A failed replacement leaves the first edition untouched. A successful
-- attempt to repeal the absent second edition cannot repeal the first.
private def refused : Case := {second.2 with fact := answers (fun _ => false)}
#guard (observe (day 3) (day 1) [first,record replace refused,third]).toOption ==
  some ([.tTrue,.tFalse,.tFalse],.tTrue,.tFalse,.tTrue,.tTrue)

private def check (c : Case) (rs := [grant,exercise,start]) := do
  let r ← run {plan with authorities := [package "authority" rs]} [record enact c] first.2
  return (r.steps.map Step.effective,r.downstream.isSome)

#guard (check {first.2 with fact := fun _ => none}).toOption == some ([.tUnknown],false)
#guard (check {first.2 with evidenceFrom := fun k => (first.2.fact k).map fun _ => enact.date}).toOption ==
  some ([.tUnknown],false)
#guard (check {first.2 with recorded := publicationDate (day 2)}).toOption ==
  some ([.tUnknown],false)
#guard (check (sample enact.date "publication" (day 2))).toOption == some ([.tFalse],true)
#guard (check (sample enact.date "publication" ⟨2025,12,31⟩)).toOption.isNone
-- A late disclosure cannot certify that yesterday's record already excluded commencement.
#guard (check {first.2 with recorded := publicationDate enact.date}).toOption ==
  some ([.tUnknown],false)
#guard (check first.2 [grant,exercise,{start with exc := some (.fact "missing" "missing")}]).toOption ==
  some ([.tFalse],true)
#guard (check {first.2 with fact := fun k => if k == "missing" then none else first.2.fact k}
  [grant,exercise,{start with exc := some (.fact "missing" "missing")}]).toOption ==
  some ([.tUnknown],false)

-- An alternative public support path cannot substitute for the selected one.
private def alternative := {start with id := "other", pre := always}
#guard (check {first.2 with fact := answers (· != "final")}
  [grant,exercise,start,alternative]).toOption == some ([.tFalse],true)
private def attack := {grant with
  id := "attack", pre := always, primary := .institution "stop" []
  rebuts := [start.primary]}
#guard (check first.2 [grant,exercise,start,attack]).toOption == some ([.tFalse],true)
#guard (check first.2 [grant,exercise,{start with pre := .either start.pre always}]).toOption.isNone
#guard (check first.2 [grant,{exercise with exerciseAt := none},start]).toOption.isNone
#guard (check first.2 [grant,exercise,{start with rank := .statute}]).toOption.isNone
#guard (check first.2 [{grant with rank := .statute},exercise,start]).toOption.isNone

-- The exercise and producer can present different views of one power.
-- The designated holder's role and each named grant's rank stay fixed.
private def subjectView := {exercise with
  pre := .supportedBy grant.id (.position power.correlative)}
#guard (check first.2 [grant,subjectView,start]).toOption == some ([.tTrue],true)
#guard (check first.2 [{grant with primary := .position power.correlative},exercise,start]).toOption ==
  some ([.tTrue],true)
#guard (check first.2 [{grant with rank := .statute},subjectView,start]).toOption.isNone
#guard (check first.2 [grant,{exercise with pre := .supportedBy grant.id (.position power.opposite)},
  start]).toOption.isNone
#guard (run {plan with measures := [{enact with power := power.correlative}]} [first] first.2).toOption.isNone

private def supplementary : Position := .power "C" "D" {id := "sign"}
private def extraGrant (k : Position) (rank : NormRank) := do
  let low := {grant with id := "supplement",rank,primary := .position supplementary}
  let act := {exercise with pre := .both exercise.pre (.supportedBy low.id (.position k))}
  check first.2 [grant,low,act,start]

#guard (extraGrant supplementary .constitution).toOption == some ([.tTrue],true)
#guard (extraGrant supplementary.correlative .constitution).toOption == some ([.tTrue],true)
private def rejectedRank (k : Position) :=
  match extraGrant k .statute with
  | .error e => e == "insufficient grant rank"
  | .ok _ => false
#guard rejectedRank supplementary
#guard rejectedRank supplementary.correlative
-- An unrelated power, a second producer of the same power and a fallback
-- branch all fail even if they independently support the institutional act.
private def foreignPower := {grant with primary := .position (.power "A" "B" {id := "appoint"})}
private def otherGrant := {grant with id := "otherPower"}
private def otherPath := ConditionExpr.supportedBy otherGrant.id otherGrant.primary
#guard (check first.2 [foreignPower,{exercise with pre := .supportedBy grant.id foreignPower.primary},
  start]).toOption.isNone
#guard (check first.2 [grant,otherGrant,{exercise with pre := otherPath},start]).toOption.isNone
#guard (check first.2 [grant,otherGrant,{exercise with pre := .either exercise.pre otherPath},
  start]).toOption.isNone
#guard (check first.2 [grant,otherGrant,{exercise with pre := .guarded ["authorized"] exercise.pre otherPath},
  start]).toOption.isNone
#guard (check (sample enact.date "publication" ⟨2026,1,0⟩)).toOption.isNone
#guard (check {first.2 with recorded := publicationDate ⟨2025,12,31⟩}).toOption.isNone
#guard (check {first.2 with timeline := ⟨enact.date,fun _ => some enact.date⟩}).toOption.isNone
#guard (check first.2 [{grant with
  source := {grant.source with startDate := enact.date}, closedHistory := true},exercise,start]).toOption ==
  some ([.tFalse],true)
#guard (check first.2 [{grant with pre := .judgment permission},exercise,start]).toOption.isNone
#guard (check {first.2 with derivedKeys := ["unrelated"]}).toOption.isNone
#guard (check {first.2 with stipulations := [(start.primary,.tTrue)]}).toOption.isNone

private def rejects (ms : List Measure) (inputs := records) :=
  (run {plan with measures := ms} inputs (sample (day 3))).toOption.isNone

#guard rejects plan.measures [first,first,second,third]
#guard rejects plan.measures [second,third]
#guard rejects plan.measures [(force.ground (⟨"other"⟩,()),first.2),second,third]
#guard rejects plan.measures [record enact second.2,second,third]
#guard rejects [enact,enact,replace,repeal]
#guard rejects [enact,{replace with change := .replace ⟨"missing"⟩ (text 2 always)},repeal]
#guard rejects [{enact with change := .replace replace.id (text 1 always)},replace,repeal]
#guard rejects [enact,replace,{repeal with date := replace.date}]
#guard rejects [enact,replace,{repeal with date := replace.date, change := .repeal enact.id}]
#guard rejects [enact,{replace with change := .replace enact.id {text 2 always with statuteId := "other"}},repeal]
#guard rejects [{enact with change := .enact (text 2 always)},replace,repeal]
#guard rejects [{enact with exercise := "other"},replace,repeal]
#guard rejects [{enact with change := .enact {text 1 always with statuteId := "authority"}}] [first]
#guard rejects [{enact with change := .enact {text 1 always with rules := []}}] [first]
#guard rejects [{enact with change := .enact {text 1 always with stipulable := [start.primary]}}] [first]

-- A second bill on the same date has an independent evidentiary record.
private def unrelated := {enact with
  id := ⟨"z"⟩
  change := .enact (package "other" [{current with
    id := "other", source := {current.source with startDate := day 1}, pre := always}])}
private def separate := do
  let z := record unrelated {first.2 with fact := answers (fun _ => false)}
  let result ← run {plan with measures := [unrelated,enact]} [first,z] first.2
  return (status result.steps enact.id, status result.steps unrelated.id)
#guard separate.toOption == some (.tTrue,.tFalse)

/-! Enabling legislation, delegated instruments and an administrative act.
    This entire declaration set is synthetic. -/
private def subject := "facilityClasses"
private def delegatedPower : Position := .power "minister" "operators" {id := "list"}
private def delegate := {grant with
  id := "delegate", rank := .statute, authorizes := [subject]
  source := {grant.source with startDate := day 1}
  pre := .fact "withinScope" "specific matter"
  primary := .position delegatedPower}
private def issue := {delegate with
  id := "issueList", exerciseAt := some "signed"
  pre := .supportedBy delegate.id delegate.primary
  primary := .institution "listPublished" ["decree"]}
private def commenced : Signature := ⟨"listBinds",[⟨"decree",.action⟩],by decide⟩
private def commence := {delegate with
  id := "commenceList", category := .constitutive
  pre := .supportedBy issue.id issue.primary 그리고 .temporal (.dayLE (.event "signed") .asOf 1)
  primary := commenced.template}
private def enabling := {enact with
  change := .enact (package "law" [delegate,issue,commence])}
private def listRule := {delegate with
  id := "class", rank := .presidentialDecree, authorizes := []
  delegatedFrom := some ⟨delegate.id,subject,"classes of facilities"⟩
  source := {delegate.source with startDate := day 2}
  pre := .fact "listed" "listed"
  primary := permission}
private def regulation : Measure :=
  ⟨⟨"list"⟩,day 2,delegate.id,delegatedPower,issue.id,"signed",commence.id,commenced,
    .enact (package "decree" [listRule])⟩

private def delegatedRecord (m : Measure) (c : Case) := (commenced.ground (m.id,()),c)
private def published := delegatedRecord regulation (sample (day 2) "signed")
private def series (ms := [regulation,enabling]) (rs := [published,first])
    (d := day 3) (applied := day 2) := do
  let result ← run {plan with measures := ms} rs (sample d "application" applied)
  let disposition := match result.downstream with
    | none => none
    | some a => some (a.decision.closure.ruleTruth 2)
  return (result.steps.map Step.effective, disposition)

#guard (series [regulation,enabling]).toOption == some ([.tTrue,.tTrue],some .tTrue)
#guard (series [enabling,regulation] [first,published] (day 3) (day 2).previous).toOption ==
  some ([.tTrue,.tTrue],some .tFalse)
#guard (series [enabling,regulation] [first] (day 1)).toOption == some ([.tTrue],some .tFalse)
#guard (series [enabling,regulation] [record enabling {first.2 with fact := fun _ => none}]).toOption ==
  some ([.tUnknown],none)
#guard (series [enabling,regulation] [record enabling {first.2 with fact := answers (fun _ => false)},published]).toOption ==
  some ([.tFalse,.tFalse],some .tFalse)
#guard (series [enabling,regulation] [first,delegatedRecord regulation
  {published.2 with evidenceFrom := fun k => (published.2.fact k).map fun _ => day 2}]).toOption == some ([.tTrue,.tUnknown],none)

private def offScope (d : Option Delegation) :=
  series [enabling,{regulation with change := .enact (package "decree" [{listRule with delegatedFrom := d}])}]
#guard (offScope none).toOption.isNone
#guard (offScope (some ⟨delegate.id,"other","classes"⟩)).toOption.isNone
#guard (offScope (some ⟨grant.id,subject,"classes"⟩)).toOption.isNone
#guard (offScope (some ⟨delegate.id,subject," "⟩)).toOption.isNone
#guard (series [enabling,{regulation with change := .enact (package "decree" [{listRule with rank := .statute}])}]).toOption.isNone
#guard (series [enabling,{regulation with date := day 1, change := .enact (package "decree" [{listRule with source := delegate.source}])}]).toOption.isNone

-- Even if the act would have enough votes, a prior revocation of the
-- enabling edition cannot be repaired by the record of a later regulation.
private def endGrant := {enact with id := ⟨"end"⟩, date := ⟨2026,1,17⟩, change := .repeal enabling.id}
private def revoked := record endGrant (sample endGrant.date)
#guard (series [enabling,regulation,endGrant] [first,published,revoked]).toOption ==
  some ([.tTrue,.tTrue,.tFalse],some .tFalse)
#guard (series [enabling,regulation,endGrant] [first,published,record endGrant
  {revoked.2 with fact := answers (fun _ => false)}]).toOption ==
  some ([.tTrue,.tFalse,.tTrue],some .tTrue)
private def substitute := {endGrant with change := .replace enabling.id (package "law"
  [{current with id := "amended", source := {grant.source with startDate := endGrant.date}}])}
#guard (series [enabling,regulation,substitute] [first,published,revoked]).toOption ==
  some ([.tTrue,.tTrue,.tFalse],some .tFalse)
private def endList := {regulation with id := ⟨"endList"⟩, date := day 3, change := .repeal regulation.id}
private def endPublication := delegatedRecord endList (sample (day 3) "signed")
#guard (series [endList,enabling,regulation] [first,published,endPublication]).toOption ==
  some ([.tTrue,.tTrue,.tTrue],some .tTrue)
#guard (series [endList,enabling,regulation] [first,published,endPublication] (day 3) (day 3)).toOption ==
  some ([.tTrue,.tTrue,.tTrue],some .tFalse)

-- Both the recorded act and its producer mention the same power, but that
-- grant still cannot be applied to another instrument or template role.
private def bound (scope : ActionScope) := do
  let p : Position := .power "A" "B" {id := "publish",scopes := [scope]}
  let g := {grant with primary := Judgment.position p}
  let action := {exercise with pre := .supportedBy g.id g.primary}
  let m := {enact with power := p}
  let r ← run {plan with authorities := [package "authority" [g,action,start]], measures := [m]}
    [first] first.2
  return status r.steps m.id

#guard (bound {office := "chair",context := "a"}).toOption == some .tTrue
#guard (bound {office := "chair",context := "other"}).toOption.isNone
#guard (bound {office := "chair",context := "bill",parameter := true}).toOption == some .tTrue
#guard (bound {office := "chair",context := "other",parameter := true}).toOption.isNone
#guard (bound {office := "chair",context := "bill",parameter := true,instanceKey := some ("case","other")}).toOption.isNone

-- An earlier regulation can resolve a negative prerequisite in the law
-- governing later changes. Hiding it would incorrectly allow its own repeal.
private def conditional := {enabling with change := .enact (package "law"
  [{delegate with pre := .neg (.judgment permission)},issue,commence])}
#guard (series [endList,conditional,regulation] [first,published,endPublication] (day 3) (day 3)).toOption ==
  some ([.tTrue,.tTrue,.tFalse],some .tTrue)

section Review
open Cessation

-- Both actions published the same source ID and digest. Select the actual
-- release, then recompute the present claim and the past exercise.
private def review (fromDate : Option Date) (boundary : Option Date := none)
    (source : Option String := some "test") :
    Except String (List (Option Date × Bool) × Truth3 × Truth3) := do
  let c := sample (day 2) "application" (day 1)
  let r ← run plan records c
  let some laws := r.packages | throw "unresolved"
  let laws : List StatutePackage ← Cessation.Hypothetical.project laws ⟨"law",source⟩ (some ⟨"decision",boundary⟩) fromDate
  let p ← buildProgram laws c
  let d := p.historyDecision c
  let texts := (laws.filter (·.statuteId == "law")).flatMap (·.rules)
  return (texts.map (fun x => (x.source.endDate,x.closedHistory)),
    d.closure.ruleTruth 0,d.closure.ruleTruth 2)

#guard (review none).toOption.isNone
#guard (review none none none).toOption.isNone
#guard (review (some (day 3))).toOption.isNone
#guard (review (some (day 1))).toOption ==
  some ([(some (day 1),false),(none,true)],.tFalse,.tUnknown)
#guard (review (some (day 2)) (some (day 1)) none).toOption ==
  some ([(some (day 2),true),(some (day 2),false)],.tUnknown,.tTrue)
#guard (review (some (day 1)) (some (day 3))).toOption ==
  some ([(some (day 2),true),(none,true)],.tFalse,.tTrue)

private def splitSource (start : Date) (digest := "fixture") (fromDate : Option Date := none)
    (source : Option String := some "test") : Except String (List (Option Date)) := do
  let secondRule := {current with source := {grant.source with startDate := start, sha256 := digest}}
  let t := package "law" ((text 1 always).rules ++ [secondRule])
  let revised : List StatutePackage ← Cessation.Hypothetical.project [t] ⟨"law",source⟩ (some ⟨"decision",none⟩) fromDate
  return (revised.flatMap (·.rules)).map (·.source.endDate)

#guard (splitSource (day 1)).toOption == some [some (day 1),some (day 1)]
#guard (splitSource (day 1) "other").toOption.isNone
#guard (splitSource (day 2)).toOption.isNone
#guard (splitSource (day 2) "fixture" (some (day 1))).toOption == some [some (day 1),none]
#guard (splitSource (day 2) "fixture" (some (day 1)) none).toOption.isNone

-- Three independently checked records touch two editions. A whole-law
-- disposition and one on a paragraph can overlap on the same release.
private def finding (id : String) (start cutoff : Date) (source : Option String := some "test") :
    Application.ReviewRecord :=
  ⟨id,⟨⟨"law",source⟩,some start,none⟩,sample (day 3) "boundary" cutoff⟩

private def early := finding "early" (day 1) ⟨2026,1,16⟩
private def late := finding "late" (day 1) ⟨2026,1,21⟩ none
private def retro := finding "retro" (day 2) (day 1)

private def loss := {current with
  id := "loss", category := .constitutive
  pre := .fact "determination" "supported determination"
  primary := .institution "cessation" ["subject"]}

private def batch (rows : List Application.ReviewRecord) :
    Except String (List (Option Date × Bool) × Truth3 × Truth3) := do
  let c := sample (day 3) "application" ⟨2026,1,16⟩
  let r ← run plan records c
  let some laws := r.packages | throw "unresolved"
  let laws := laws ++ [package "court" [loss]]
  let (revised,fs) ← Application.normReviews laws [⟨loss.id,.event "boundary"⟩] (day 3) rows
  let revised ← Hypothetical.projectMany revised (fs.map (·.finding))
  let p ← buildProgram revised c
  let d := p.historyDecision c
  let texts := (revised.filter (·.statuteId == "law")).flatMap (·.rules)
  return (texts.map (fun x => (x.source.endDate,x.closedHistory)),
    d.closure.ruleTruth 0,d.closure.ruleTruth 2)

#guard (batch [late]).toOption ==
  some ([(some ⟨2026,1,21⟩,false),(some (day 3),true)],.tUnknown,.tTrue)
#guard (batch [late,early,early]).toOption ==
  some ([(some ⟨2026,1,16⟩,false),(some (day 3),true)],.tUnknown,.tUnknown)
#guard (batch [early,late,retro]).toOption ==
  some ([(some ⟨2026,1,16⟩,false),(some (day 2),false)],.tUnknown,.tUnknown)
#guard (batch [retro,late,early,retro]).toOption == (batch [early,late,retro]).toOption
#guard (batch [late,{early with id := late.id}]).toOption.isNone
#guard (batch [early,{early with edition := retro.edition}]).toOption.isNone
#guard (batch [late,{early with id := " "}]).toOption.isNone
#guard (batch [early,{late with edition := ⟨⟨"court",none⟩,none,none⟩}]).toOption.isNone
#guard (batch [late,{early with edition := ⟨⟨"law",none⟩,none,none⟩}]).toOption.isNone
#guard (batch [late,{early with input := {early.input with fact := fun _ => none}}]).toOption.isNone
#guard (batch [early,{late with input := {late.input with fact := answers (fun _ => false)}}]).toOption.isNone
#guard (batch [early,{late with input := sample (day 3).next "boundary" (day 1)}]).toOption.isNone
#guard (batch [late,finding "invalid" (day 1) ⟨2026,1,32⟩]).toOption.isNone

end Review

namespace AdaptedAuthority

private def source := {grant with
  id := "ordinary"
  pre := .clause "basis" (.fact "ordinary" "ordinary")
  primary := .institution "condition" []}

private def upper := {grant with
  id := "upper"
  pre := .neg (.judgment source.primary)
  primary := .institution "protected" []}

private def invoke := {grant with
  id := "invoke"
  rank := .statute
  pre := .fact "special" "special"
  primary := .institution "special-path" []
  mutatis := some ⟨source.id,"generated","basis",none⟩}

private def query (rows : List StatutoryRule) : Except String Truth3 := do
  let p : Plan := ⟨[package "authority" [source,upper]],[package "standing" rows],[],.statute⟩
  let c : Case := {
    timeline := ⟨day 1,fun _ => none⟩
    fact := fun k => if k == "ordinary" then some (.flag false)
      else if k == "special" then some (.flag true) else none
    slot := fun _ => none }
  let r ← run p [] c
  let some a := r.downstream | throw "missing result"
  return a.support upper

-- The ordinary row does not affect the authority. Only its generated
-- path can defeat the negative premise by introducing a second ground.
#guard (query [{invoke with mutatis := none}]).toOption == some .tTrue
private def rejected : Bool :=
  match query [invoke] with
  | .ok _ => false
  | .error e => e == "cross-stage definition or attack: ordinary"
#guard rejected

end AdaptedAuthority
end LexKernel.EnactmentTests
