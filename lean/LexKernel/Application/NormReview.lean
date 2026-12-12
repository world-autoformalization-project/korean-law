import LexKernel.Application.Evaluate
import LexKernel.Semantics.Cessation

namespace LexKernel.Application
open Lean Ports

/-- This operation consumes only the registered paths. It cannot import a
    replacement rule, a cutoff date, a truth value or a judgment from JSON. -/
def normReview (laws : List StatutePackage) (c : Case) (paths : List Cessation.Path)
    (target : Cessation.Target) : Except String (List StatutePackage × Json) := do
  let c := c.atRecord
  let p ← buildProgram laws c
  let d ← checkedDecision p c
  let some o ← Cessation.resolve paths p d c | throw "no supported loss of force"
  for m in laws do
    if m.rules.any (fun r => target.matches m r && paths.any (·.producer == r.id)) then
      throw "self-review requires independent authority"
  let revised ← Cessation.project laws target (some o)
  let changed := revised.flatMap fun m => m.rules.filterMap fun r => do
    guard (target.matches m r)
    return Json.mkObj [("rule",.str r.id),("anchor",.str r.anchor),
      ("sha256",.str r.source.sha256),("untilExclusive",toJson (r.source.endDate.map Date.iso))]
  return (revised,Json.mkObj [("producer",.str o.producer),
    ("statuteId",.str target.statute),("sourceId",toJson target.source),
    ("recordDate",.str c.timeline.asOf.iso),("editions",toJson changed)])

end LexKernel.Application
