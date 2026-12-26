import LexKernel.Application.NormReview
import LexKernel.Ports.ReviewBatch
import LexKernel.Ports.Export

namespace LexKernel.Application.ReviewBatch
open Lean Ports Cessation Ports.ReviewBatch

private def audit (policy : Policy) (revised : List StatutePackage) (row : Row)
    (f : Finding) : Except String Json := do
  let o := f.outcome
  let some r := (row.laws.flatMap (·.rules)).find? (·.id == o.producer)
    | throw "missing decision source"
  let authority := Json.mkObj [("rule",.str r.id),("groundedJudgment",judgment r.primary),
    ("sourceId",.str r.source.id),("sha256",.str r.source.sha256),("fromInclusive",.str r.source.startDate.iso)]
  return .mkObj [("id",.str row.id),("profile",.str policy.profile),("scope",.str row.scope),
    ("decision",.str row.decision),("decisionDate",.str row.decided.iso),
    ("recordDate",.str f.recorded.iso),("disclosed",.str row.disclosed.iso),
    ("statuteId",.str f.edition.target.statute),("sourceId",toJson f.edition.target.source),
    ("authority",authority),("boundary",toJson (o.endDate.map Date.iso)),
    ("original",toJson (reviewedEditions row.laws f.edition)),
    ("projected",toJson (reviewedEditions revised f.edition))]

/-- First check each decision in its own grounded program. Project only the
    resulting temporal limits onto the ungrounded registry. Neither evidence
    nor the review instances are passed into the dispute. -/
def execute (registry : List StatutePackage) (policy : Policy) (asOf : Date)
    (rows : List Row) : Except String (List StatutePackage × List Json) := do
  let findings ← rows.mapM fun row => do
    match reviewFinding row.laws policy.paths asOf ⟨row.id,row.edition,row.input⟩ with
    | .error msg => throw ("review " ++ row.id ++ ": " ++ msg)
    | .ok f => return f
  let revised ← projectMany registry findings
  let records ← (rows.zip findings).mapM fun (row,f) => audit policy revised row f
  return (revised,records)

end LexKernel.Application.ReviewBatch
