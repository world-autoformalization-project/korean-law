import LexKernel.Application.Evaluate

namespace LexKernel.AssessmentExplanationTests
open Application Lean

private def day : Date := ⟨2026,1,1⟩
private def rule (key : String) : StatutoryRule where
  id := key
  title := key
  source := ⟨"actual-" ++ key,key,day,none,"fixture"⟩
  proponent := "A"
  pre := .fact key key
  primary := .institution key []

private def yes := rule "x"
private def no := rule "y"
private def record (key : String) : Case :=
  {timeline := ⟨day,fun _ => none⟩,fact := fun k => some (.flag (k == key)),slot := fun _ => none}
private def pkg : StatutePackage :=
  {statuteId := "trial",lawPath := "trial",title := "example",rules := [yes,no]}

-- Keep the same identity and conclusion but change text and premises.
private def changed := {yes with source := {no.source with id := "changed"},pre := no.pre}
private def revised := {pkg with rules := [changed,no]}

example (a : Assessment [pkg] (record "x")) (_other : Assessment [pkg] (record "y"))
    (_raw : EffectLayers) : Explanation a := by
  let e := a.explanation
  fail_if_success have : Explanation _other := e
  fail_if_success have : Explanation a := {e with indexed := [(changed,0)]}
  fail_if_success have : Explanation a := {e with indexed := [(yes,1)]}
  fail_if_success have : Explanation a := {e with trace := _other.explanation.trace}
  fail_if_success have : Json :=
    Application.justificationPath a.program e.trace no.primary yes 0 pkg.rules
  fail_if_success have : List Json := e.paths yes.primary revised.rules
  fail_if_success have : List Json := Assessment.obligationRows _raw
  exact e

private def check (laws : List StatutePackage) (c : Case) (k : Judgment) :
    Except String (String × String × String × String) := do
  let a ← assess laws c
  let [path] := a.explanation.paths k | throw "expected one path"
  let [source] := (← (← path.getObjVal? "sourceReferences").getArr?).toList | throw "source"
  return (← (← path.getObjVal? "rule").getStr?,← source.getStr?,
    ← (← path.getObjVal? "ruleTruth").getStr?,← (← path.getObjVal? "supportTruth").getStr?)

#guard (check [pkg] (record "x") yes.primary).toOption == some ("x","actual-x","true","true")
#guard (check [pkg] (record "x") no.primary).toOption == some ("y","actual-y","false","false")
#guard (check [pkg] (record "x") (.institution "other" [])).toOption.isNone
#guard (check [pkg] (record "y") yes.primary).toOption == some ("x","actual-x","false","false")
#guard (check [revised] (record "x") yes.primary).toOption == some ("x","changed","false","false")

-- Two conclusions on the same row remain independent, including a
-- query expressed from the opposite end of a legal position.
private def right : Position := .claim "A" "B" {id := "pay"}
private def multiple := {pkg with rules := [
  {yes with additional := [.position right]},
  {no with pre := yes.pre,rebuts := [.position right]}]}
#guard (check [multiple] (record "x") yes.primary).toOption == some ("x","actual-x","true","true")
#guard (check [multiple] (record "x") (.position right.correlative)).toOption ==
  some ("x","actual-x","true","false")

-- A fixture can still cite both declarations outside the selected slice.
private def adapted : Except String Bool := do
  let model := {yes with pre := .clause "basis" yes.pre}
  let grant := {no with mutatis := some ⟨model.id,"adapted","basis",none⟩}
  let a ← assess [{pkg with rules := [model,grant]}] (record "x") ["adapted"]
  let [path] := a.explanation.paths model.primary | return false
  let refs ← path.getObjVal? "sourceReferences"
  let origins ← path.getObjVal? "adaptationContext"
  return refs == toJson [grant.source.id,model.source.id] &&
    (← (← origins.getObjVal? "model").getObjVal? "id") == .str model.id &&
    (← (← origins.getObjVal? "invoking").getObjVal? "id") == .str grant.id

#guard adapted.toOption == some true

end LexKernel.AssessmentExplanationTests
