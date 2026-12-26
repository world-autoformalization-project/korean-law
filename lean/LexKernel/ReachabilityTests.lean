import LexKernel.Application.PathQuery
import LexKernel.Semantics.Transitions

namespace LexKernel.Reachability.Tests
open Grounding Ports

private def chain : List (Nat × Nat) := (List.range 80).map fun i => (i,i+1)
example : (distances chain 0).lookup 80 = some 80 := by native_decide
example : reachable {rows := chain} 80 0 = .tFalse := by native_decide
example : reachable {rows := chain, openWorld := true} 80 0 = .tUnknown := by native_decide
example : reachable {rows := chain, membership := fun e =>
    if e.1 == 40 then .tUnknown else .tTrue} 0 80 = .tUnknown := by native_decide
example : reachable {rows := [(1,2),(2,1)]} 1 1 = .tTrue := by native_decide
example : reachable {rows := [(1,2)]} 1 1 = .tFalse := by native_decide

private def query (xs : List (String × String)) (ow := false) : Query .party :=
  ⟨⟨"x"⟩,⟨"y"⟩,{ rows := xs.map fun (a,b) => (⟨a⟩,⟨b⟩), openWorld := ow }⟩

private def result (q : Query .party) := q.evaluate.toOption
private def fork := [("x","a"),("y","a"),("a","b"),("b","c")]
example : (result (query fork)).bind Result.commonLegs = some (1,1) := by native_decide
example : (result (query fork.reverse)).bind Result.commonLegs = some (1,1) := by native_decide
example : (result (query fork true)).bind Result.commonLegs = none := by native_decide
example : (result (query fork true)).map Result.common = some .tTrue := by native_decide
example : (result (query [("x","y")] true)).bind Result.forwardDistance = some 1 := by native_decide
example : result (query (("b","x")::fork)) = none := by native_decide
example : result (query (fork ++ fork)) = none := by native_decide
example : result (query [("x"," ")]) = none := by native_decide
example : result {query fork with target := ⟨"x"⟩} = none := by native_decide

private def shortcut : Query .party :=
  let q := query [("x","a"),("a","y"),("x","y")]
  { q with relation := { q.relation with membership := fun (a,b) =>
    if a.id == "x" && b.id == "y" then .tUnknown else .tTrue }}
example : (result shortcut).map Result.forward = some .tTrue := by native_decide
example : (result shortcut).bind Result.forwardDistance = none := by native_decide

private def snapshot (pre : ConditionExpr) (q := query [("x","y")]) : Except String (Truth3 × Truth3) := do
  let spec : TransitionSpec :=
    ⟨"grant","x","y","item","J","change","exercise","event",0,"prior",none⟩
  let grant : StatutoryRule := {
    id := "grant", title := "test", proponent := "x", pre
    source := ⟨"example","test",⟨2025,1,1⟩,none,"test"⟩
    primary := .position (.power "x" "y" {id := "change"}) }
  let act := {grant with
    id := "act", transition := some spec
    pre := spec.condition spec.authorization "exercise", primary := .institution "changed" []}
  let raw : Case := {
    timeline := ⟨⟨2026,3,1⟩,fun k => if k == "event" then some ⟨2026,2,1⟩ else none⟩
    fact := fun k => if k == "exercise" then some (.flag true) else none
    slot := fun _ => none }
  let c := Projection.attach ⟨"test"⟩ raw (← q.evaluate)
  let p ← buildProgram [{lawPath := "test", title := "test", statuteId := "test", rules := [grant,act]}] c
  let operative := p.effectsAt c .pleadingClosure
  let d := operative.result
  let some record := (← operative.transitions).head? | throw "missing transition"
  return (p.supportTruth d grant grant.primary,record.act.power)

private def links : Projection := ⟨"test"⟩
#guard (snapshot (links.test .forward "now")).toOption == some (.tTrue,.tUnknown)
#guard (snapshot (.cmp .eq (links.distance .forwardDistance) (.const 1))).toOption ==
  some (.tTrue,.tUnknown)
-- A possible path without a known length carries no asserted date.
#guard (snapshot (links.test .forward "now") (query [] true)).toOption == some (.tUnknown,.tUnknown)
#guard (snapshot (.cmp .eq (links.distance .forwardDistance) (.const 1)) shortcut).toOption ==
  some (.tUnknown,.tUnknown)
private def emptyQuery := Lean.Json.mkObj [("name",.str "test"),("from",.str "a"),
  ("to",.str "b"),("edges",.arr #[])]
#guard (Application.withPathQuery (Lean.Json.mkObj [("pathQuery",emptyQuery),("roleBindings",.mkObj [])])
    {timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩, fact := fun _ => none, slot := fun _ => none}).toOption.isNone

end LexKernel.Reachability.Tests
