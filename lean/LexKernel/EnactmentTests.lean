import LexKernel.Semantics.Enactment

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

private def sample (date : Date) (event := "publication") (atDate := date.previous) : Case where
  timeline := ⟨date,fun k => if k == event then some atDate else none⟩
  fact k := if k == "qualified" then some (.flag false) else some (.flag true)
  slot _ := none

private def record (m : Measure) (c : Case) := (force.ground (m.id,()),c)
private def first := record enact (sample enact.date)
private def second := record replace (sample replace.date)
private def third := record repeal (sample repeal.date)
private def records := [third,second,first]

private def observe (d : Date) (application := day 1) (inputs := records) (p := plan) := do
  let r ← run p inputs (sample d "application" application)
  let some a := r.downstream | throw "unresolved"
  return (r.steps.map Step.effective, status r.steps enact.id, status r.steps replace.id,
    a.decision.closure.ruleTruth 0, a.decision.closure.ruleTruth 2)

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

-- A failed replacement leaves the first edition untouched. A successful
-- attempt to repeal the absent second edition cannot repeal the first.
private def refused : Case := {second.2 with fact := fun _ => some (.flag false)}
#guard (observe (day 3) (day 1) [first,record replace refused,third]).toOption ==
  some ([.tTrue,.tFalse,.tFalse],.tTrue,.tFalse,.tTrue,.tTrue)

private def check (c : Case) (rs := [grant,exercise,start]) := do
  let r ← run {plan with authorities := [package "authority" rs]} [record enact c] first.2
  return (r.steps.map Step.effective,r.downstream.isSome)

#guard (check {first.2 with fact := fun _ => none}).toOption == some ([.tUnknown],false)
#guard (check {first.2 with evidenceFrom := fun _ => some enact.date}).toOption ==
  some ([.tUnknown],false)
#guard (check {first.2 with recorded := fun _ => some (day 2)}).toOption ==
  some ([.tUnknown],false)
#guard (check (sample enact.date "publication" (day 2))).toOption == some ([.tFalse],true)
#guard (check (sample enact.date "publication" ⟨2025,12,31⟩)).toOption.isNone
-- A late disclosure cannot certify that yesterday's record already excluded commencement.
#guard (check {first.2 with recorded := fun _ => some enact.date}).toOption ==
  some ([.tUnknown],false)
#guard (check first.2 [grant,exercise,{start with exc := some (.fact "missing" "missing")}]).toOption ==
  some ([.tFalse],true)
#guard (check {first.2 with fact := fun k => if k == "missing" then none else first.2.fact k}
  [grant,exercise,{start with exc := some (.fact "missing" "missing")}]).toOption ==
  some ([.tUnknown],false)

-- An alternative public support path cannot substitute for the selected one.
private def alternative := {start with id := "other", pre := always}
#guard (check {first.2 with fact := fun k => some (.flag (k != "final"))}
  [grant,exercise,start,alternative]).toOption == some ([.tFalse],true)
private def attack := {grant with
  id := "attack", pre := always, primary := .institution "stop" []
  rebuts := [start.primary]}
#guard (check first.2 [grant,exercise,start,attack]).toOption == some ([.tFalse],true)
#guard (check first.2 [grant,exercise,{start with pre := .either start.pre always}]).toOption.isNone
#guard (check first.2 [grant,{exercise with exerciseAt := none},start]).toOption.isNone
#guard (check first.2 [grant,exercise,{start with rank := .statute}]).toOption.isNone
#guard (check first.2 [{grant with rank := .statute},exercise,start]).toOption.isNone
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
#guard (check {first.2 with recorded := fun _ => some ⟨2025,12,31⟩}).toOption.isNone
#guard (check {first.2 with timeline := ⟨enact.date,fun _ => some enact.date⟩}).toOption.isNone
#guard (check first.2 [{grant with
  source := {grant.source with startDate := enact.date}, closedHistory := true},exercise,start]).toOption ==
  some ([.tFalse],true)
#guard (check first.2 [{grant with pre := .judgment permission},exercise,start]).toOption.isNone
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
  let z := record unrelated {first.2 with fact := fun _ => some (.flag false)}
  let result ← run {plan with measures := [unrelated,enact]} [first,z] first.2
  return (status result.steps enact.id, status result.steps unrelated.id)
#guard separate.toOption == some (.tTrue,.tFalse)

end LexKernel.EnactmentTests
