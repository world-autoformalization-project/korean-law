import LexKernel.Ports.CaseInput
import LexKernel.Ports.NormReview

/-! Only decode the review envelope and its records. Decision authority, identity and effects are checked by the application. -/
namespace LexKernel.Ports.ReviewBatch
open Lean

private abbrev exact := onlyFields "misplaced review field: "

private def timeline (j : Json) : Except String Json := do
  let t ← j.getObjVal? "timeline"
  exact t timelineFields
  return t

/-- Only observations declared by the reviewing package belong in a record.
    Inspect every submitted name, including invisible and undecided inputs. -/
def checkObservations (rules : List StatutoryRule) (j : Json) (day : Date) : Except String Unit := do
  exact j ["timeline","grounding","normReview","facts","slotInputs","procedure"]
  let t ← timeline j
  let schema := ObservationKeys.ofRules rules
  exact (optional t "events" (.mkObj [])) schema.events
  for field in ["events","recorded","disclosed","evidenceFrom"] do
    for (key,v) in ← fields (optional t field (.mkObj [])) do
      unless (← parseDate (← v.getStr?)).le day do throw ("unavailable review observation: " ++ key)
  exact (← j.getObjVal? "facts") schema.facts
  exact (optional j "slotInputs" (.mkObj [])) schema.slots

structure Entry where
  id : String
  disclosed : Date
  record : Json

structure Request where
  dispute : Json
  asOf : Date
  entries : List Entry

def parse (j : Json) : Except String Request := do
  exact j ["normReviews","dispute"]
  let dispute ← j.getObjVal? "dispute"
  exact dispute disputeFields
  let asOf ← parseDate (← string (← timeline dispute) "asOf")
  let raw ← (← j.getObjVal? "normReviews").getArr?
  if raw.isEmpty then throw "expected at least one decision record"
  let mut seen : List (String × String) := []
  let mut entries := []
  for entry in raw do
    exact entry ["id","disclosed","record"]
    let id ← string entry "id"
    if isBlankString id then throw "empty review record ID"
    if let some prior := seen.lookup id then
      unless prior == entry.compress do throw ("conflicting review record: " ++ id)
      continue
    seen := (id,entry.compress) :: seen
    let disclosed ← parseDate (← string entry "disclosed")
    let record ← entry.getObjVal? "record"
    entries := Entry.mk id disclosed record :: entries
  return ⟨dispute,asOf,entries.reverse⟩

end LexKernel.Ports.ReviewBatch
