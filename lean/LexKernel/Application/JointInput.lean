import LexKernel.Semantics.Catalog
import LexKernel.Ports.Joint
import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Joint

/-! Decode only against the actual expansion of the submitted request. -/
namespace LexKernel.Application.JointInput
open Lean Ports Grounding Grounding.Joint

private abbrev exact := onlyFields "unexpected joint field: "

private def flatten (rows : List (Instance × Json)) (field : String)
    (allowed : List String) (dated := false) : Except String Json := do
  let mut entries := []
  for (row,j) in rows do
    let object := if dated then optional j "timeline" (.mkObj []) else j
    for (k,v) in ← fields (optional object field (.mkObj [])) do
      let key := row.observation k
      unless allowed.contains key do throw ("unknown or misplaced joint " ++ field ++ ": " ++ key)
      entries := (key,v) :: entries
  return .mkObj entries

private def observations (families : List Family) (laws : List StatutePackage) (rows : List (Instance × Json))
    (j : Json) : Except String Json := do
  let internal := families.filter (·.internalEvidence) |>.map (·.name)
  let protectedIds := rows.flatMap fun (r,_) =>
    if internal.contains r.profile then r.rules.map (address r.scope) else []
  let rules := (laws.flatMap (·.rules)).filter fun r => !protectedIds.contains r.id
  let extra := rows.flatMap fun (r,_) =>
    ((families.find? (·.name == r.profile)).map (·.extraEvents) |>.getD []).map r.observation
  let schema := ObservationKeys.ofRules rules
  let slots := schema.slots
  let numeric := schema.quantities
  let facts := schema.facts
  let dates := extra ++ schema.events
  let mut required := []
  for (row,v) in rows do
    let t := optional v "timeline" (.mkObj [])
    exact t (timelineFields.erase "asOf")
    for e in ← (optional t "requiredEvents" (.arr #[])).getArr? do
      required := row.observation (← e.getStr?) :: required
  let timeline ← j.getObjVal? "timeline"
  exact timeline ["asOf"]
  let time := Json.mkObj [
    ("asOf",← timeline.getObjVal? "asOf"),("requiredEvents",toJson required),
    ("events",← flatten rows "events" dates true),("recorded",← flatten rows "recorded" dates true),
    ("evidenceFrom",← flatten rows "evidenceFrom" (facts ++ slots) true),
    ("disclosed",← flatten rows "disclosed" (facts ++ slots) true)]
  let rosters := schema.rosters
  return .mkObj [("timeline",time),("procedure",optional j "procedure" (.str "civilPleading")),
    ("facts",← flatten rows "facts" facts),("slotInputs",← flatten rows "slotInputs" slots),
    ("rosters",← flatten rows "rosters" rosters),("units",← flatten rows "units" numeric)]

def decode {registry profiles families join} (request : Ports.Joint.Request)
    (checked : Expansion registry profiles families join request.rows)
    (catalog : Catalog checked.laws) : Except String (Case × Json × Json) := do
  let input := request.entries.map Prod.snd
  let rows := checked.rows
  let laws := checked.laws
  let combined ← observations families laws (rows.zip input) request.common
  checkEvidenceKeys catalog.observations combined
  checkRequestedUnits catalog.observations combined
  let c ← parseCase combined
  let slots ← fields (optional combined "slotInputs")
  let admitted := slots.filter fun (k,v) => c.hasSlot k || v == .str "undecided"
  let instances := (rows.zip input).map fun (row,v) => Json.mkObj [
    ("grounding",optional v "grounding"),
    ("producers",.mkObj (row.rules.map fun k => (k,.str (address row.scope k))))]
  return (c,toJson instances,.mkObj admitted)

end LexKernel.Application.JointInput
