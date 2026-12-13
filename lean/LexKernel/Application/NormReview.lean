import LexKernel.Application.Evaluate
import LexKernel.Semantics.CessationSet

namespace LexKernel.Application
open Lean Ports

private def resolveReview (laws : List StatutePackage) (c : Case)
    (paths : List Cessation.Path) (e : Cessation.Edition) : Except String Cessation.Outcome := do
  let c := c.atRecord
  let p ← buildProgram laws c
  let d ← checkedDecision p c
  let some o ← Cessation.resolve paths p d c | throw "no supported loss of force"
  let text := {e with norm := none}
  for m in laws do
    if m.rules.any (fun r => text.matches m r && paths.any (·.producer == r.id)) then
      throw "self-review requires independent authority"
  return o

/-- The author identifies the effect and the reviewed edition. Each record
    must independently establish a ground on the same unmodified corpus. -/
structure ReviewRecord where
  id : String
  edition : Cessation.Edition
  input : Case

def reviewFinding (laws : List StatutePackage) (paths : List Cessation.Path)
    (asOf : Date) (row : ReviewRecord) : Except String Cessation.Finding := do
  let recorded := row.input.timeline.asOf
  unless recorded.le asOf do throw "future review record"
  unless row.input.stipulations.isEmpty && (row.input.timeline.event "asOf").isNone do
    throw "stipulated judgment or shadowed review cutoff"
  let o ← resolveReview laws row.input paths row.edition
  if h : o.endDate.all (fun d => Date.parse d.iso == some d) = true then
    return Cessation.Finding.mk row.id row.edition recorded o h
  else throw "invalid review boundary"

def normReviews (laws : List StatutePackage) (paths : List Cessation.Path) (asOf : Date)
    (records : List ReviewRecord) :
    Except String (List StatutePackage × List Cessation.Finding) := do
  unless Date.parse asOf.iso == some asOf do throw "invalid review cutoff"
  let findings ← records.mapM (reviewFinding laws paths asOf)
  return (← Cessation.projectMany laws findings,findings)

def reviewedEditions (laws : List StatutePackage) (e : Cessation.Edition) : List Json :=
  laws.flatMap fun m => m.rules.filterMap fun r => do
    guard (e.matches m r)
    return Json.mkObj [("rule",.str r.id),("anchor",.str r.anchor),
      ("sourceId",.str r.source.id),("fromInclusive",.str r.source.startDate.iso),
      ("sha256",.str r.source.sha256),("untilExclusive",toJson (r.source.endDate.map Date.iso))]

/-- This operation consumes only the registered paths. It cannot import a
    replacement rule, a cutoff date, a truth value or a judgment from JSON. -/
def normReview (laws : List StatutePackage) (c : Case) (paths : List Cessation.Path)
    (target : Cessation.Target) (editionFrom : Option Date := none) :
    Except String (List StatutePackage × Json) := do
  let e := Cessation.Edition.mk target editionFrom none
  let o ← resolveReview laws c paths e
  let revised ← Cessation.project laws target (some o) editionFrom
  let changed := reviewedEditions revised e
  return (revised,Json.mkObj [("producer",.str o.producer),
    ("statuteId",.str target.statute),("sourceId",toJson target.source),
    ("boundary",toJson (o.endDate.map Date.iso)),("recordDate",.str c.timeline.asOf.iso),("editions",toJson changed)])

end LexKernel.Application
