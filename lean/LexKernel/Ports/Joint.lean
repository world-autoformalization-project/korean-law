import LexKernel.Ports.CaseInput
import LexKernel.Ports.Grounding
import LexKernel.NormativeIR.Joint

/-! Read unqualified rows, then decode the fields against the bound producer and observation names. -/
namespace LexKernel.Ports.Joint
open Lean Grounding Grounding.Joint


private abbrev exact := onlyFields "unexpected joint field: "

private def parseRow (j : Json) : Except String Row := do
  exact j ["grounding","timeline","rosters","facts","slotInputs","units"]
  let g ← j.getObjVal? "grounding"
  exact g ["profile","scope","bindings"]
  let args ← (← (← g.getObjVal? "bindings").getArr?).toList.mapM Ports.argument
  return ⟨← string g "profile",← string g "scope",args⟩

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

structure Request where
  common : Json
  entries : List (Row × Json)

def parse (j : Json) : Except String Request := do
  exact j ["joint","openWorld","timeline","procedure"]
  if ← (optional j "openWorld" (.bool true)).getBool? then throw "joint requires a closed domain"
  let input := (← (← j.getObjVal? "joint").getArr?).toList
  let entries ← input.mapM fun entry => do return (← parseRow entry,entry)
  return ⟨j,entries⟩

def decode (request : Request) (families : List Family) (laws : List StatutePackage)
    (rows : List Instance) : Except String (Case × Json × Json) := do
  let input := request.entries.map Prod.snd
  unless (request.entries.map (·.1.scope)) == rows.map (·.scope) do
    throw "joint record does not match bound scopes"
  let combined ← observations families laws (rows.zip input) request.common
  checkEvidenceKeys laws combined
  checkRequestedUnits laws combined
  let c ← parseCase combined
  let slots ← fields (optional combined "slotInputs")
  let admitted := slots.filter fun (k,v) => c.hasSlot k || v == .str "undecided"
  let instances := (rows.zip input).map fun (row,v) => Json.mkObj [
    ("grounding",optional v "grounding"),
    ("producers",.mkObj (row.rules.map fun k => (k,.str (address row.scope k))))]
  return (c,toJson instances,.mkObj admitted)

end LexKernel.Ports.Joint
