import LexKernel.Application.Evaluate

namespace LexKernel.EffectAttributionTests
open Lean Ports Application

private def c : Case where
  timeline := ⟨⟨2026,1,2⟩,fun k => if k == "early" then some ⟨2026,1,1⟩ else none⟩
  fact := fun k => if k == "yes" then some (.flag true) else none
  slot := fun _ => none
  rosters := [("pool",rosterOf [⟨"A","member",.tTrue⟩] false)]

private def other := Judgment.institution "other" []
private def origin : StatutoryRule where
  id := "origin"
  title := "fixture"
  source := ⟨"text","1",⟨2026,1,1⟩,none,"hash"⟩
  proponent := "A"
  pre := .fact "yes" "fixture"
  primary := .validity "act" .valid
  additional := [other]
  attribution := .legalFiction "deemed valid"
  outputs := [("amount",.const 42)]
  roster := some ⟨"pool",["member"],[],[("member",1)]⟩

private def rival := {origin with
  id := "rival", primary := .validity "act" .void, additional := [], roster := none,
  outputs := [], attribution := .ordinary, rebuts := [origin.primary]}

private def check (keys : List Judgment) (primary full : Truth3)
    (accepted : List Judgment) (uncertain := false) : Except String Bool := do
  let attack := {rival with
    rebuts := keys
    pre := if uncertain then .fact "unknown" "fixture" else rival.pre}
  -- The same public judgment is always established by a stronger producer.
  let second := {origin with id := "second",rank := .constitution,additional := []}
  let result ← Application.evaluate
    [{lawPath := "test", statuteId := "statute", title := "test", rules := [origin,attack,second]}] c
  let rules ← result.getObjVal? "rules"
  let row ← rules.getObjVal? origin.id
  let alt ← rules.getObjVal? second.id
  let value := fun j => optional (optional (optional j "computedValues") "amount") "value"
  let hasEffect := primary == .tTrue
  return (← row.getObjVal? "pleadingClosure") == .str "true" &&
    (← row.getObjVal? "primarySupport") == truth primary &&
    (← row.getObjVal? "effectFullyDetermined") == truth full &&
    (← row.getObjVal? "conclusions") == toJson (accepted.map judgment) &&
    (← row.getObjVal? "fiction") == (if hasEffect then .str "deemed valid" else .null) &&
    (if hasEffect then value row == .num 42 else optional row "computedValues" == .mkObj []) &&
    (optional row "shares" != .null) == hasEffect &&
    (← alt.getObjVal? "primarySupport") == .str "true" && value alt == .num 42

#guard (check [] .tTrue .tTrue origin.conclusions).toOption == some true
#guard (check [origin.primary] .tFalse .tFalse [other]).toOption == some true
#guard (check [other] .tTrue .tFalse [origin.primary]).toOption == some true
#guard (check origin.conclusions .tFalse .tFalse []).toOption == some true
#guard (check [origin.primary] .tUnknown .tUnknown [other] true).toOption == some true
#guard (check [other] .tTrue .tUnknown [origin.primary] true).toOption == some true

-- Report callers cannot substitute support from a different producer.
example (_a _b : RuleEffect) : True := by
  fail_if_success have : RuleEffect := {_a with support := _b.support}
  fail_if_success have : RuleEffect := {_a with amounts := _b.amounts}
  fail_if_success have : RuleSupport := {_a.support with primarySupport := .tTrue}
  trivial

-- Typed certainty is available without rendering any JSON. A unique
-- normal result does not rule out a simultaneous arithmetic failure.
#guard AmountReading.read (amount (-1)) == .known (-1)
#guard AmountReading.read (.mayErr (.exact 42)) == .uncertain (.exact 42) true
#guard AmountReading.read (.ok .top) == .uncertain .top false
#guard AmountReading.read .definitelyErr == .noValue true
#guard !(AmountReading.read (.mayErr (.exact 42))).determined
#guard !(AmountReading.read .definitelyErr).determined
#guard (ShareReading.reported [⟨"A",⟨1,2⟩,⟨2,4⟩⟩] false).determined
#guard !(ShareReading.reported [⟨"A",⟨1,2⟩,⟨2,3⟩⟩] false).determined
#guard !(ShareReading.reported [] true).determined
#guard !(ShareReading.missing).determined
#guard ShareReading.notApplicable.determined

-- Keep the public amount schema, including null bounds and an error
-- branch with no manufactured numeric value.
#guard resultAmount (amount 42) == .mkObj [("status",.str "known"),("value",.num 42),
  ("lo",.num 42),("hi",.num 42),("canErr",.bool false)]
#guard resultAmount (.mayErr (.exact 42)) == .mkObj [("status",.str "unknown"),("value",.null),
  ("lo",.num 42),("hi",.num 42),("canErr",.bool true)]
#guard resultAmount (.ok ⟨some 3,none⟩) == .mkObj [("status",.str "unknown"),("value",.null),
  ("lo",.num 3),("hi",.null),("canErr",.bool false)]
#guard resultAmount .definitelyErr == .mkObj [("status",.str "error")]

private def reading (rosters : List (String × Roster)) (money : Money)
    (expected : AmountReading) (shares : Bool) (full : Truth3) : Except String Bool := do
  let r := {origin with outputs := [("amount",money)]}
  let input := {c with rosters}
  let laws : List StatutePackage := [{lawPath := "test",statuteId := "law",title := "law",rules := [r]}]
  let base ← Application.assess laws input
  let [e] := base.execution.layers.closure.ruleEffects | return false
  let result ← Application.evaluate laws input
  let row ← (← result.getObjVal? "rules").getObjVal? r.id
  let values ← row.getObjVal? "computedValues"
  return e.amounts == [("amount",expected)] && e.shares.rows?.isSome == shares &&
    e.support.established == origin.conclusions && e.fullyDetermined == full &&
    optional row "effectFullyDetermined" == truth full &&
    optional row "shares" == toJson e.shares.rows? &&
    optional values "amount" == resultAmount (money.eval input [])

private def pool (openWorld : Bool) (status : Truth3) :=
  [("pool",rosterOf [⟨"A","member",.tTrue⟩,⟨"B","member",status⟩] openWorld)]

#guard (reading c.rosters (.const 42) (.known 42) true .tTrue).toOption == some true
#guard (reading c.rosters (.input "missing") (.uncertain .top false) true .tUnknown).toOption == some true
#guard (reading [] (.const 42) (.known 42) false .tUnknown).toOption == some true
#guard (reading (pool false .tUnknown) (.const 42) (.known 42) true .tUnknown).toOption == some true
#guard (reading (pool true .tFalse) (.const 42) (.known 42) true .tUnknown).toOption == some true
#guard (reading (pool false .tFalse) (.const 42) (.known 42) true .tTrue).toOption == some true

-- Closed and empty is a reported distribution. An unbounded or absent
-- population cannot certify the result even with no named candidate.
#guard (reading [("pool", rosterOf [] false)] (.const 0) (.known 0) true .tTrue).toOption == some true
#guard (reading [("pool", rosterOf [] true)] (.const 0) (.known 0) true .tUnknown).toOption == some true

-- Competing rights do not settle each other. A rebuttal from the
-- counterparty's perspective removes exactly the targeted support.
private def pay : Position := .claim "A" "B" {id := "pay"}
private def contrary (rebut : List Judgment) (primary full : Truth3)
    (survivors : List Judgment) : Except String Bool := do
  let left := {origin with primary := .position pay,outputs := [("amount",.const 0)]}
  let right := {rival with
    primary := .position pay.opposite.correlative, rebuts := rebut
    outputs := [("amount",.const 7)]}
  let base ← assess [{lawPath := "test",statuteId := "law",title := "law",rules := [left,right]}] c
  let [first,second] := base.execution.ruleEffects | return false
  let day := base.execution.layers.closure.current
  return first.support.primarySupport == primary && first.fullyDetermined == full &&
    first.support.established == survivors &&
    first.amounts == (if primary == .tTrue then [("amount",.known 0)] else []) &&
    first.shares.rows?.isSome == (primary == .tTrue) &&
    second.support.established == [right.primary] && second.fullyDetermined == .tTrue &&
    second.amounts == [("amount",.known 7)] && second.shares.rows?.isNone &&
    (day.won left.id (some "amount")).isNone && day.won right.id (some "amount") == some 7

#guard (contrary [] .tTrue .tTrue [.position pay,other]).toOption == some true
#guard (contrary [.position pay.correlative] .tFalse .tFalse [other]).toOption == some true
#guard (contrary [other] .tTrue .tFalse [.position pay]).toOption == some true

-- An unobserved branch admits both 42 and a lookup outside coverage.
-- A different exact output still belongs to this same producer.
private def mixedAmounts : Except String Bool := do
  let fee : Money := .lookup "limits" "fee" "area" "asOf"
  let bill : Money := .ifAbsent "choice" (.const 42) fee
  let r := {origin with outputs := [("zero",.const 0),("possible",bill),("missing",fee)]}
  let law : StatutePackage := {
    lawPath := "test",statuteId := "law",title := "law",rules := [r]
    inputs := [.tableKey "limits" "area"]
    tables := [⟨"limits",[⟨"text",⟨2026,2,1⟩,none,[("area","A")],[("fee",7)]⟩]⟩]}
  let input := {c with fact := fun k => if k == "area" then some (.text "A") else c.fact k}
  let base ← assess [law] input
  let [effect] := base.execution.ruleEffects | return false
  let day := base.execution.layers.closure.current
  let result ← evaluate [law] input
  let row := optional (optional result "rules") r.id
  let values := optional row "computedValues"
  return effect.fullyDetermined == .tUnknown && optional row "effectFullyDetermined" == .str "unknown" &&
    effect.amounts == [("zero",.known 0),("possible",.uncertain (.exact 42) true),("missing",.noValue true)] &&
    optional values "zero" == resultAmount (amount 0) &&
    optional (optional values "zero") "value" == .num 0 &&
    optional values "possible" == resultAmount (.mayErr (.exact 42)) &&
    optional values "missing" == resultAmount .definitelyErr &&
    (day.won r.id (some "possible")).isNone

#guard mixedAmounts.toOption == some true

-- The conflict report checks dates. A declared rebuttal targets a judgment
-- across selected producers even if they used different edition anchors.
private def distinctAnchors : Except String Bool := do
  let result ← Application.evaluate [{
    lawPath := "test", statuteId := "statute", title := "test"
    rules := [{origin with anchor := "early"},rival]}] c
  let [pair] := (← (← result.getObjVal? "normativeConflicts").getArr?).toList | return false
  let row ← (← result.getObjVal? "rules").getObjVal? origin.id
  return (← pair.getObjVal? "sameScope") == .str "false" &&
    (← row.getObjVal? "primarySupport") == .str "false"

#guard distinctAnchors.toOption == some true

end LexKernel.EffectAttributionTests
