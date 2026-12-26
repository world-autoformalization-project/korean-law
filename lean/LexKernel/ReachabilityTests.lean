import LexKernel.Semantics.Selection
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
  let (c,_) ← Projection.attach ⟨"test"⟩ raw q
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
#guard (parsePath (Lean.Json.mkObj [("pathQuery",emptyQuery),("roleBindings",.mkObj [])])).toOption.isNone

private def day : Date := ⟨2026,3,1⟩
private def blank : Case :=
  { timeline := ⟨day,fun _ => none⟩, fact := fun _ => none, slot := fun _ => none }
private def pathKey := links.flagKey .forward
private def lengthKey := links.lengthKey .forwardDistance
private def pathRule : StatutoryRule := {
  id := "grant", title := "path", proponent := "x"
  pre := .both (links.test .forward "link") (.cmp .eq (links.distance .forwardDistance) (.const 1))
  source := ⟨"example","test",⟨2025,1,1⟩,none,"test"⟩
  primary := .institution "linked" [] }
private def rules (r : StatutoryRule := pathRule) : List StatutePackage :=
  [{ lawPath := "test", title := "test", statuteId := "test", rules := [r] }]
private def accepts (c : Case) := (buildProgram (rules pathRule) c).toOption.isSome
private def fake (key : String) (value : Fact) (c : Case := blank) :=
  { c with fact := fun k => if k == key then some value else c.fact k }
private def direct := query [("x","y")]
#guard accepts blank
#guard !accepts (fake pathKey (.flag true))
#guard !accepts (fake lengthKey (.number 1))
#guard !accepts {fake pathKey (.flag true) with disclosed := fun _ => some day.next}
#guard (buildProgram (rules {pathRule with pre := .fact lengthKey "wrong channel"}) blank).toOption.isNone
#guard (buildProgram (rules {pathRule with pre := .cmp .eq (.input (u := .won) lengthKey) (.const 1)}) blank).toOption.isNone
#guard !((links.attach (fake lengthKey (.number 1)) direct).toOption.isSome)
#guard !(Projection.attach ⟨"a/b"⟩ blank direct).toOption.isSome
#guard ((ObservationKeys.ofRules []).checkEvidence (fake pathKey (.flag true)) [pathKey] [] [] []).toOption.isNone

private def replay : Except String Bool := do
  let (c,_) ← links.attach blank direct
  let (uncertain,_) ← links.attach blank shortcut
  let earlier := c.withCutoff day.previous
  let visible := earlier.atRecord
  return accepts c && accepts uncertain && accepts earlier && accepts visible &&
    visible.pathQuery.isNone && (visible.fact lengthKey).isNone && (visible.fact pathKey).isNone &&
    (c.atExercise day.previous).pathQuery.isNone &&
    !accepts (fake lengthKey (.number 1) uncertain) &&
    !accepts (fake pathKey (.flag false) c) &&
    !accepts {c with pathQuery := none} &&
    !accepts {c with evidenceFrom := fun _ => none} &&
    !accepts {c with pathQuery := some ⟨day,links,query []⟩} &&
    !accepts {c with pathQuery := some ⟨day,⟨"different"⟩,direct⟩} &&
    !accepts {c with pathQuery := some ⟨day.previous,links,direct⟩
                     evidenceFrom := fun k => (c.fact k).map fun _ => day.previous} &&
    (links.attach c direct).toOption.isNone

#guard replay.toOption == some true

end LexKernel.Reachability.Tests
