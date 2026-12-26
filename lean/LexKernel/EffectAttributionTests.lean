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
