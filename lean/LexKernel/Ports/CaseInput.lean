import LexKernel.Ports.InputFields
import LexKernel.Semantics.Transitions
import LexKernel.Semantics.Inquiries

namespace LexKernel.Ports
open Lean

/-- Common evidence channels. Scope-specific metadata belongs to a request
    or a relation row, not to the case or to its open observation maps. -/
def recordFields : List String :=
  ["facts","timeline","procedure","units","slotInputs","stipulatedJudgments","rosters","inquiries"]

def disputeFields : List String := recordFields ++ ["effectQuery","grounding"]

def parseDate (s : String) : Except String Date :=
  match Date.parse s with
  | some d => .ok d
  | none => .error ("invalid date " ++ s)

def parseEffectQuery (j : Json) : Except String (Option EffectQuery) := do
  let .ok q := j.getObjVal? "effectQuery" | return none
  onlyFields "unsupported effect query field: " q ["legalDate","person","objectId","jurisdiction"]
  let name := fun k => do
    let v ← string q k
    if isBlankString v then throw ("blank effect query field: " ++ k)
    pure v
  return some ⟨← parseDate (← string q "legalDate"), ← name "person", ← name "objectId",
    ← name "jurisdiction"⟩

def parseEvidence (j : Json) : Except String (EpistemicStatus String) := do
  onlyFields "unsupported evidence field: " j ["kind","std","burdenBearer"]
  if let .ok bearer := j.getObjVal? "burdenBearer" then
    let _ ← bearer.getStr?
  let std ← match ← string j "std" with
    | "highProbability" => pure ProofStandard.highProbability
    | "primaFacie" => pure .primaFacie
    | "beyondReasonableDoubt" => pure .beyondReasonableDoubt
    | _ => throw "unknown standard"
  match ← string j "kind" with
  | "proved" => return .proved std
  | "disproved" => return .disproved std
  | "unproven" =>
    let bearer ← string j "burdenBearer"
    let e := EpistemicStatus.unproven bearer std
    e.checkObservation
    return e
  | _ => throw "unknown evidence kind"

private def parseAssessment (j : Json) : Except String LegalAssessment := do
  onlyFields "unsupported assessment field: " j ["kind","value","basis","reason"]
  let basis ← string j "basis"
  let reason ← string j "reason"
  unless hasVisibleText basis && hasVisibleText reason do throw "missing assessment basis or reason"
  return ⟨← (← j.getObjVal? "value").getBool?,basis,reason⟩

/-- A declaration fixes the input channel even if this submission is dated
    after the cutoff. An explicit non-answer is available in either mode. -/
def checkSlotKinds (schema : ObservationKeys) (slots : Fields) : Except String Unit := do
  let legal := schema.legalKeys
  for (key,v) in slots do
    if v == .str "undecided" then continue
    if (optional v "kind" == .str "assessment") != legal.contains key then
      throw ("wrong slot input kind: " ++ key)

def parseFact (j : Json) : Except String Fact := do
  match j with
  | .null => return .absent
  | .bool b => return .flag b
  | .str s => return .text s
  | .num _ => return .number (← j.getInt?)
  | .obj _ => return .evidence (← parseEvidence j)
  | _ => throw "invalid fact"

def parseStipulation (j : Json) : Except String (Judgment × Truth3) := do
  onlyFields "unsupported stipulation field: " j ["key","value"]
  let key ← j.getObjVal? "key"
  onlyFields "unsupported stipulation key field: " key ["kind","predicateId","args"]
  unless (← string key "kind") == "institutionalFact" do throw "invalid stipulation"
  let args ← (← (← key.getObjVal? "args").getArr?).toList.mapM Json.getStr?
  let v ← match ← string j "value" with
    | "true" => pure Truth3.tTrue
    | "false" => pure .tFalse
    | "unknown" => pure .tUnknown
    | _ => throw "invalid stipulated truth"
  return (.institution (← string key "predicateId") args, v)

private def parseRoster (j : Json) : Except String Roster := do
  onlyFields "unknown roster field " j ["openWorld","rows"]
  let rows ← (← (← j.getObjVal? "rows").getArr?).toList.mapM fun row => do
    onlyFields "unknown member field " row ["id","class","included"]
    let membership ← match optional row "included" with
      | .bool true => pure Truth3.tTrue
      | .bool false => pure Truth3.tFalse
      | .null => pure Truth3.tUnknown
      | _ => throw "invalid membership"
    return Member.mk (← string row "id") (← string row "class") membership
  return rosterOf rows (← (optional j "openWorld" (.bool true)).getBool?)

def checkRequestedUnits (laws : List StatutePackage) (j : Json) : Except String Unit := do
  let supplied ← fields (optional j "units" (.mkObj []))
  if supplied.isEmpty then return
  let schema := (laws.flatMap (·.rules)).flatMap StatutoryRule.inputs
  for (k,v) in supplied do
    let some u := schema.lookup k | throw ("unknown quantity: " ++ k)
    unless (optional j "facts").getObjVal? k |>.isOk do throw ("unit without value: " ++ k)
    unless v == toJson u do throw ("unit mismatch: " ++ k)

/-- Check the supplied names before visibility filtering. The caller may
    supply additional observations for external interpretation, but they
    cannot shadow a statutory event, slot, roster or fact. -/
def checkEvidenceKeys (laws : List StatutePackage) (j : Json) (closedSlots := true) :
    Except String Unit := do
  let schema := ObservationKeys.ofRules (laws.flatMap (·.rules))
  let t ← j.getObjVal? "timeline"
  let facts ← fields (optional j "facts" (.mkObj []))
  let slots ← fields (optional j "slotInputs" (.mkObj []))
  let events ← fields (optional t "events" (.mkObj []))
  checkSlotKinds schema slots
  let declared := schema.facts
  for (key,_) in facts do
    if schema.slots.contains key then throw ("slot supplied as fact: " ++ key)
    if schema.events.contains key then throw ("event supplied as fact: " ++ key)
    if schema.rosters.contains key then throw ("roster supplied as fact: " ++ key)
  for (key,_) in slots do
    if declared.contains key || schema.events.contains key || schema.rosters.contains key then
      throw ("non-slot supplied as slot: " ++ key)
    if closedSlots && !schema.slots.contains key then throw ("unknown slot: " ++ key)
  for (key,_) in events do
    if declared.contains key || schema.slots.contains key || schema.rosters.contains key then
      throw ("non-event supplied as event: " ++ key)

def timelineFields : List String :=
  ["asOf","events","recorded","requiredEvents","evidenceFrom","disclosed"]

private def checkRecordNames (j timeline : Json) : Except String Unit := do
  onlyFields "unknown timeline field: " timeline timelineFields
  let mut used := ["asOf"]
  for channel in [optional timeline "events" (.mkObj []),optional j "facts" (.mkObj []),
      optional j "slotInputs" (.mkObj []),optional j "rosters" (.mkObj [])] do
    for (key,_) in ← fields channel do
      if key == "asOf" then throw "asOf is reserved"
      if isBlankString key || used.contains key then throw ("ambiguous observation name: " ++ key)
      used := key :: used

private def inquiryRequest (j : Json) : Except String Inquiry.Request := do
  if j == .str "all" then return .all
  let .ok xs := j.getArr? | throw "expected inquiry list or all"
  return .only (← xs.toList.mapM Json.getStr?)

def parseCase (j : Json) (laws : List StatutePackage := []) : Except String Case := do
  let rosters ← (← fields (optional j "rosters" (.mkObj []))).mapM fun (k,v) => do
    return (k, ← parseRoster v)
  let timeline ← j.getObjVal? "timeline"
  checkRecordNames j timeline
  let asOf ← parseDate (← string timeline "asOf")
  let events ← (← fields (optional timeline "events" (.mkObj []))).mapM fun (k,v) => do
    return (k, ← parseDate (← v.getStr?))
  let recorded ← (← fields (optional timeline "recorded" (.mkObj []))).mapM fun (k,v) => do
    let some occurrence := events.lookup k | throw ("record without event: " ++ k)
    let date ← parseDate (← v.getStr?)
    unless occurrence.le date do throw ("record before event: " ++ k)
    return (k,date)
  let facts ← (← fields (← j.getObjVal? "facts")).mapM fun (k,v) => do
    let value ← parseFact v
    return (k, value)
  let mut slots := []
  let mut assessments := []
  for (k,v) in ← fields (optional j "slotInputs" (.mkObj [])) do
    if v == .str "undecided" then continue
    if optional v "kind" == .str "assessment" then
      assessments := (k, ← parseAssessment v) :: assessments
    else slots := (k, ← parseEvidence v) :: slots
  let dates := fun field => do
    (← fields (optional timeline field (.mkObj []))).mapM fun (k,v) => do
      unless (facts.lookup k).isSome || (slots.lookup k).isSome || (assessments.lookup k).isSome do
        throw ("date without evidence: " ++ k)
      return (k, ← parseDate (← v.getStr?))
  let fromDates ← dates "evidenceFrom"
  let disclosed ← dates "disclosed"
  let stips ← (← (optional j "stipulatedJudgments" (.arr #[])).getArr?).toList.mapM parseStipulation
  if (stips.map Prod.fst).eraseDups.length != stips.length then throw "duplicate stipulation"
  let procedure ← match ← (optional j "procedure" (.str "civilPleading")).getStr? with
    | "civilPleading" => pure Procedure.civilPleading
    | "openRecord" => pure .openRecord
    | _ => throw "unknown procedure"
  let raw : Case := {
    timeline := ⟨asOf,events.lookup⟩, fact := facts.lookup, slot := slots.lookup
    assessment := assessments.lookup
    stipulations := stips, procedure, rosters, recorded := recorded.lookup
    evidenceFrom := fromDates.lookup, disclosed := disclosed.lookup }
  let raw ← match j.getObjVal? "inquiries" with
    | .error _ => pure raw
    | .ok v => do raw.withInquiries laws (← inquiryRequest v)
  let c := raw.atRecord
  for k in ← (← (optional timeline "requiredEvents" (.arr #[])).getArr?).toList.mapM Json.getStr? do
    unless (c.timeline.event k).isSome do throw ("required event missing: " ++ k)
  return c

/-- Adapters must run proposals only over the already admitted observation
    keys. No dates are interpreted or compared again by the adapter. -/
def withRecordVisibility (j : Json) (c : Case) (result : Json) : Except String Json := do
  let timeline := optional j "timeline"
  let dated ← ["disclosed","evidenceFrom"].mapM fun k => do
    return (← fields (optional timeline k (.mkObj []))).map Prod.fst
  let keys := dated.flatten.eraseDups
  if keys.isEmpty then return result
  let visible := keys.filter fun k => (c.fact k).isSome || c.hasSlot k
  -- Latest applicable onset first, so a combined observation cannot be backdated.
  let latest := visible.mergeSort fun a b =>
    match c.evidenceFrom a, c.evidenceFrom b with
    | some x, some y => y.le x
    | _, none => true
    | none, some _ => false
  return result.setObjVal! "admittedObservations" (toJson latest)

end LexKernel.Ports
