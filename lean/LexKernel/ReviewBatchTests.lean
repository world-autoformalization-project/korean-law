import LexKernel.Application.ReviewBatch

/-! Exercise the public batch entry directly, independent of the executable
    registry. Reuse every identifier while changing only the authority's
    premise or the reviewed text. The dispute uses a separate grounding. -/
namespace LexKernel.ReviewBatchTests
open Lean Application

private def signature : Grounding.Signature :=
  ⟨"ruling",[⟨"act",.action⟩,⟨"target",.scope⟩],by decide⟩
private def profile : Grounding.Profile := ⟨"review",[signature]⟩
private def policy : Cessation.Policy := ⟨"review","target",[⟨"judge",.event "issued"⟩]⟩

private def judge : StatutoryRule where
  id := "judge"
  title := "judge"
  source := ⟨"authority","1",⟨2026,1,1⟩,none,"authority-text"⟩
  proponent := "court"
  anchor := "issued"
  pre := .fact "determined" "determined"
  primary := signature.template

private def corpus (authority : StatutoryRule) (digest : String) : List StatutePackage :=
  let target := {judge with
    id := "permit", anchor := "asOf", source := ⟨"norm","1",⟨2026,1,1⟩,none,digest⟩
    primary := .institution "permit" [], pre := .fact "qualified" "qualified"}
  [{statuteId := "court",lawPath := "court",title := "court",rules := [authority]},
   {statuteId := "permits",lawPath := "permits",title := "permits",rules := [target]}]

private def request := r#"{
  "normReviews": [{"id":"A","disclosed":"2026-01-08","record":{
    "timeline":{"asOf":"2026-01-07","events":{"issued":"2026-01-05"}},
    "facts":{"determined":true},
    "normReview":{"statuteId":"permits","sourceId":"norm"},
    "grounding":{"scope":"original","profile":"review","bindings":[
      {"role":"act","kind":"action","id":"decision"},
      {"role":"target","kind":"scope","id":"norm"}]}}}],
  "dispute":{"timeline":{"asOf":"2026-01-09"},"facts":{"qualified":true},
    "grounding":{"scope":"later","profile":"review","bindings":[
      {"role":"act","kind":"action","id":"different"},
      {"role":"target","kind":"scope","id":"other"}]}}
}"#

private def run (authority : StatutoryRule) (digest : String) (raw := request) :
    Except String (String × String) := do
  let result ← ReviewBatch.execute (← prepareCatalog (corpus authority digest)) [profile] [] policy (← Json.parse raw)
  let [effect] := (← (← result.getObjVal? "normReviews").getArr?).toList | throw "missing effect"
  let [text] := (← (← effect.getObjVal? "projected").getArr?).toList | throw "missing edition"
  return (← Ports.string text "sha256",← Ports.string text "untilExclusive")

#guard (run judge "first").toOption == some ("first","2026-01-05")
#guard (run judge "replacement").toOption == some ("replacement","2026-01-05")
#guard (run {judge with pre := .neg judge.pre} "first").toOption.isNone
#guard (run judge "first" (request.replace "2026-01-05" "2026-01-08")).toOption.isNone
#guard (run judge "first" (request.replace "\"record\":" "\"laws\":[],\"record\":")).toOption.isNone

-- A raw name can be both a statute and a source of another statute.
-- A qualified address is independent of catalog order and never aliases
-- the shorthand for another statutory unit.
private def addressed (id : String) : Except String Unit := do
  let laws := corpus judge "text" ++
    [{lawPath := "another",statuteId := "norm",title := "other",rules := [judge]}]
  let req : Grounding.ProfileInput := ⟨"review","S",[⟨"act",.action,"D"⟩,⟨"target",.scope,id⟩]⟩
  let row ← req.certify [profile]
  let query := Json.mkObj [("normReview",Json.mkObj [
    ("statuteId",.str "permits"),("sourceId",.str "norm")])]
  let target ← Ports.requestedEdition query
  discard (reviewBinding laws target policy (some row))
  discard (reviewBinding laws.reverse target policy (some row))

#guard (addressed "norm").toOption.isNone
#guard (addressed r#"["permits","norm",null]"#).isOk
end LexKernel.ReviewBatchTests
