import LexKernel.Ports.Grounding
import LexKernel.Semantics.Joint

/-! Assemble one input using the very same qualified keys as the rule
    instances. Validate the shape *after* joins, before visibility filtering,
    so a misplaced record cannot silently change a guard. -/
namespace LexKernel.Ports.Joint
open Lean Grounding Grounding.Joint

private def exact (j : Json) (keys : List String) : Except String Unit := do
  for (k,_) in ← fields j do
    unless keys.contains k do throw ("unexpected joint field: " ++ k)

private def parseRow (j : Json) : Except String Row := do
  exact j ["grounding","timeline","rosters","facts","slotInputs","units"]
  let g ← j.getObjVal? "grounding"
  exact g ["profile","scope","bindings"]
  let args ← (← (← g.getObjVal? "bindings").getArr?).toList.mapM Ports.argument
  return ⟨← string g "profile",← string g "scope",args⟩

private def events : TemporalEffect → List String
  | .dayLE a b _ => [a,b].filterMap fun | .event k => some k | _ => none
  | .nextDay ks byEvent => ks ++ byEvent.toList
  | .onOrBefore a b | .window a b .. => [a,b]
  | .elapsed k _ => [k]
  | .duration _ => []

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
  let leaves := rules.flatMap StatutoryRule.leaves
  let slots := leaves.filterMap fun | .slot s => some s.id | _ => none
  let numeric := (rules.flatMap StatutoryRule.inputs).map Prod.fst
  let facts := numeric ++ leaves.filterMap fun | .fact k .. | .absent k => some k | _ => none
  let dates := extra ++ (rules.flatMap fun r => r.anchor :: r.premiseDate.toList) ++
    (leaves.flatMap fun | .temporal t => events t | _ => [])
  let mut required := []
  for (row,v) in rows do
    let t := optional v "timeline" (.mkObj [])
    exact t ["events","recorded","evidenceFrom","disclosed","requiredEvents"]
    for e in ← (optional t "requiredEvents" (.arr #[])).getArr? do
      required := row.observation (← e.getStr?) :: required
  let timeline ← j.getObjVal? "timeline"
  exact timeline ["asOf"]
  let time := Json.mkObj [
    ("asOf",← timeline.getObjVal? "asOf"),("requiredEvents",toJson required),
    ("events",← flatten rows "events" dates true),("recorded",← flatten rows "recorded" dates true),
    ("evidenceFrom",← flatten rows "evidenceFrom" (facts ++ slots) true),
    ("disclosed",← flatten rows "disclosed" (facts ++ slots) true)]
  let rosters := (rules.filterMap (·.roster)).map (·.id)
  return .mkObj [("timeline",time),("procedure",optional j "procedure" (.str "civilPleading")),
    ("facts",← flatten rows "facts" facts),("slotInputs",← flatten rows "slotInputs" slots),
    ("rosters",← flatten rows "rosters" rosters),("units",← flatten rows "units" numeric)]

def parse (registry : List StatutePackage) (profiles : List Profile) (families : List Family)
    (join : Join) (j : Json) : Except String (List StatutePackage × Case × List Instance × Json × Json) := do
  exact j ["joint","openWorld","timeline","procedure"]
  if ← (optional j "openWorld" (.bool true)).getBool? then throw "joint requires a closed domain"
  let input := (← (← j.getObjVal? "joint").getArr?).toList
  let (laws,rows) ← instantiate registry profiles families join (← input.mapM parseRow)
  let combined ← observations families laws (rows.zip input) j
  checkEvidenceKeys laws combined
  checkRequestedUnits laws combined
  let c ← parseCase combined
  checkTerms families rows c
  let slots ← fields (optional combined "slotInputs")
  let admitted := slots.filter fun (k,v) => (c.slot k).isSome || v == .str "undecided"
  let instances := (rows.zip input).map fun (row,v) => Json.mkObj [
    ("grounding",optional v "grounding"),
    ("producers",.mkObj (row.rules.map fun k => (k,.str (address row.scope k))))]
  return (laws,c,rows,toJson instances,.mkObj admitted)

end LexKernel.Ports.Joint
