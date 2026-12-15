import LexKernel.Application.Evaluate

namespace LexKernel.ConflictDiscoveryTests
open Lean Application Ports

private def day : Date := ⟨2026,3,1⟩
private def c : Case where
  timeline := ⟨day.next,fun k => if k == "before" then some day else none⟩
  fact := fun k => if k == "ready" then some (.flag true) else none
  slot := fun _ => none

private def pay : Position := .duty "A" "B" {id := "pay"}
private def left : StatutoryRule where
  id := "left"
  title := "synthetic"
  source := ⟨"source","fixture",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .fact "ready" "ready"
  primary := .institution "approved" []
  additional := [.position pay]

private def right := {left with id := "right", primary := .position pay.opposite.correlative, additional := []}

private def scan (rules : List StatutoryRule) : Except String (List Json) := do
  let result ← evaluate [{lawPath := "test", title := "test", statuteId := "test", rules}] c
  return (← (← result.getObjVal? "normativeConflicts").getArr?).toList

private def states (rules : List StatutoryRule) :=
  (scan rules).toOption.map (·.map fun row => optional row "pleadingClosure")

-- Neither a named norm nor an attack is needed, even within one rule.
#guard (scan [left,right]).toOption.any fun rows =>
  rows.length == 1 && rows.all fun row =>
    optional row "pleadingClosure" == .str "true" &&
    ["left","right"].all fun side => optional (optional row side) "attacksOther" == .arr #[]
#guard states [{left with primary := right.primary}] == some [.str "true"]
#guard states [right,left] == some [.str "true"]
#guard states [left,{right with pre := .fact "missing" "missing"}] == some [.str "unknown"]
#guard states [left,{right with pre := .neg left.pre}] == some [.str "false"]
#guard states [left,{right with source := {right.source with endDate := some day.next}}] == some []

-- Closure may resolve a missing factual exception that the other layers keep open.
private def withException := {right with exc := some (.fact "missing" "missing")}
#guard (scan [left,withException]).toOption.any fun rows =>
  rows.length == 1 && rows.all fun row =>
    optional row "epistemic" == .str "unknown" && optional row "adjudicative" == .str "unknown" &&
    optional row "pleadingClosure" == .str "true"

-- Rebut the duty via the correlative. Its producer is still accepted.
-- A higher-ranked second path continues to support the public conclusion.
private def rebut := {right with rebuts := [.position pay.correlative]}
private def higher := {left with id := "higher", rank := .constitution}
#guard states [left,rebut,higher] == some [.str "false",.str "true"]
#guard states [left,{right with overrides := [⟨left.id,.exclude,.lexSpecialis⟩]}] == some [.str "false"]

-- Same act in a different relation or direction does not suffice.
#guard states [left,{right with primary := .position pay.correlative}] == some []
#guard states [left,{right with primary := .position (.privilege "A" "B" {id := "pay"})}] == some []
#guard states [left,{right with primary := .position (.noRight "C" "A" {id := "pay"})}] == some []
#guard states [left,{right with primary := .position (.claim "B" "A"
  {id := "pay", refrain := true, qualifiers := [("contract","other")]})}] == some []
#guard states [left,{right with primary := .position (.claim "B" "A"
  {id := "pay", refrain := true})}] == some [.str "true"]

private def finding (person : String) (yes : Bool) :=
  Judgment.finding "contract" (.opposability person) yes
#guard states [{left with primary := finding "C" true},{right with primary := finding "C" false}] ==
  some [.str "true"]
#guard states [{left with primary := finding "C" true},{right with primary := finding "D" false}] == some []
#guard states [left,{right with primary := .institution "not_approved" []}] == some []

private def spec : ScopedEffectSpec := ⟨["A","B"],"contract","J","before","before"⟩
private def valid := {left with primary := .validity "act" .valid, scopedEffect := some spec}
private def invalid := {right with primary := .validity "act" .void, scopedEffect := some spec}
private def checkScope (s : ScopedEffectSpec) := states [valid,{invalid with scopedEffect := some s}]

#guard checkScope {spec with persons := ["B","C"]} == some [.str "true"]
#guard checkScope {spec with persons := ["C"]} == some [.str "false"]
#guard checkScope {spec with objectId := "other"} == some [.str "false"]
#guard checkScope {spec with jurisdiction := "other"} == some [.str "false"]
#guard checkScope {spec with beginsEvent := "missing"} == some [.str "unknown"]
#guard states [valid,{invalid with scopedEffect := none}] == some [.str "unknown"]
#guard states [left,{right with anchor := "before"}] == some [.str "false"]
#guard states [left,{right with anchor := "missing"}] == some [.str "unknown"]

end LexKernel.ConflictDiscoveryTests
