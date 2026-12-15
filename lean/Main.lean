import LexKernel.Application.Enactment
import LexKernel.Application.ReviewBatch
import LexKernel.Ports.Joint
import LexKernel.Application.Occupancy
import LexKernel.Ports.Grounding
import LexKernel.Semantics.Specialize
import LexKernel.Laws.Registry
import LexKernel.Application.Allocation
import LexKernel.Application.Arguments
import LexKernel.Application.RosterAnalysis
import LexKernel.Ports.PathQuery

open Lean LexKernel LexKernel.Ports

def checkedCase (fixture : Bool) (j : Json) : Except String Case := do
  guardPathInputs j
  checkEvidenceKeys Laws.registry j
  checkRequestedUnits Laws.registry j
  let c ← parseCase j Laws.registry
  if !fixture then
    if (j.getObjVal? "ruleIds").isOk then throw "rule selection is limited to fixtures"
    let allowed := Laws.registry.flatMap (·.stipulable)
    unless c.stipulations.all (fun (k,_) => allowed.contains k) do throw "non-stipulable judgment"
    let known := (Laws.registry.flatMap (·.rules)).flatMap StatutoryRule.leaves
    for (id,_) in ← fields (optional j "slotInputs" (.mkObj [])) do
      unless known.any (fun | .slot s => s.id == id | _ => false) do throw ("unknown slot: " ++ id)
  return c

private def groundedCase (registry : List StatutePackage) (j : Json) (c : Case) :
    Except String ReviewBatch.Prepared := do
  let (pairs,binding) ← groundingInput Laws.profiles j
  let (laws,c) ← Grounding.specialize pairs registry c binding Laws.partyConstraints
  return (laws,c,binding)

private def reviewBatch (j : Json) : Except String Json := do
  let prepare := fun record => do groundedCase Laws.registry record (← checkedCase false record)
  let (rows,dispute,asOf) ← ReviewBatch.parse Laws.registry Laws.reviewPolicy prepare j
  let raw ← checkedCase false dispute
  let (revised,records) ← Application.ReviewBatch.execute Laws.registry Laws.reviewPolicy asOf rows
  let (laws,c,_) ← groundedCase revised dispute raw
  let result ← Application.evaluate laws c [] none (← parseEffectQuery dispute)
  return .mkObj [("asOf",.str asOf.iso),("normReviews",toJson records),
    ("dispute",← withRecordVisibility dispute c result)]

def request (fixture : Bool) (j : Json) : Except String Json := do
  if (j.getObjVal? "slotAnalysis").isOk &&
      ["joint","relations","normReview","normReviews","rosterAnalysis"].any (fun k => (j.getObjVal? k).isOk) then
    throw "slotAnalysis requires a single case without other record changes"
  if (j.getObjVal? "normReviews").isOk then
    if fixture then throw "normReviews requires complete statutory assessments"
    return ← reviewBatch j
  if (j.getObjVal? "normReview").isOk && (fixture ||
      ["joint","relations","sensitivity","pathQuery","rosterAnalysis"].any (fun k => (j.getObjVal? k).isOk)) then
    throw "normReview requires one complete statutory assessment"
  if (j.getObjVal? "joint").isOk then
    let (laws,c,bindings,rows,slots) ← Ports.Joint.parse Laws.registry Laws.profiles Laws.jointFamilies Laws.jointContexts j
    let (active,cohorts) ← Grounding.Joint.Occupancy.derive Laws.courtInventory laws bindings c
    let assessment ← Application.evaluate laws active
    let result := assessment.setObjVal! "courtOccupancy" (toJson (cohorts.map (Application.occupancy Laws.courtInventory)))
    return (result.setObjVal! "instances" rows).setObjVal! "jointSlots" slots
  let view ← parseEffectQuery j
  if let .ok relations := j.getObjVal? "relations" then
    if (j.getObjVal? "inquiries").isOk then throw "inquiries must be scoped to a relation row"
    if (j.getObjVal? "grounding").isOk then throw "grounding requires a single case"
    if (j.getObjVal? "pathQuery").isOk then throw "pathQuery requires a single case"
    if view.isSome then throw "effectQuery requires a single case"
    if (j.getObjVal? "rosterAnalysis").isOk then
      throw "rosterAnalysis requires a single case"
    let rows ← (← relations.getArr?).toList.mapM fun row => do
      if (row.getObjVal? "slotAnalysis").isOk then throw "slotAnalysis requires a single case"
      if (row.getObjVal? "normReview").isOk || (row.getObjVal? "normReviews").isOk then
        throw "normReview requires a single case"
      if (row.getObjVal? "grounding").isOk then throw "grounding requires a single case"
      if (row.getObjVal? "pathQuery").isOk then throw "pathQuery requires a single case"
      if (← parseEffectQuery row).isSome then throw "effectQuery requires a single case"
      if (row.getObjVal? "rosterAnalysis").isOk then
        throw "rosterAnalysis requires a single case"
      let roles ← fields (optional row "roleBindings" (.mkObj []))
      let bindings ← roles.filterMapM fun (role,v) => do
        if v == .null then return none
        let actor ← v.getStr?
        if actor.trim.isEmpty then throw "empty entity ID"
        if actor.startsWith "[" then throw "reserved entity ID prefix"
        return some (role,actor)
      let unresolved := roles.filterMap fun (k,v) => if v == .null then some k else none
      return RelationRow.mk (← string row "id") (← string row "scope")
        bindings (← checkedCase false row) unresolved
    return ← Application.distribution Laws.registry rows (← (optional j "openWorld" (.bool true)).getBool?)
  let (pairs,binding) ← groundingInput Laws.profiles j
  let (c,paths) ← withPathQuery j (← checkedCase fixture j) Laws.pathBindings binding
  let (laws,c) ← Grounding.specialize pairs Laws.registry c binding Laws.partyConstraints
  let slice ← (← (optional j "ruleIds" (.arr #[])).getArr?).toList.mapM Json.getStr?
  let target ← match j.getObjVal? "sensitivity" with
    | .ok t => some <$> t.getStr?
    | .error _ => pure none
  let (laws,review) ← if (j.getObjVal? "normReview").isOk then do
      let focus ← reviewTarget j Laws.reviewPolicy binding
      let (revised,record) ← Application.normReview laws c Laws.reviewPolicy.paths focus.target focus.fromDate
      pure (revised,some record)
    else pure (laws,none)
  let slots ← Ports.SlotAnalysis.parse j c
  let result ← Application.evaluate laws c slice target view slots
  let result := (review.map (result.setObjVal! "normReview")).getD result
  let result ← withRecordVisibility j c result
  let result := paths.map (result.setObjVal! "pathQuery") |>.getD result
  let .ok query := j.getObjVal? "rosterAnalysis" | return result
  for (k,_) in ← fields query do
    unless ["roster","rule"].contains k do throw ("unknown rosterAnalysis field: " ++ k)
  let roster ← string query "roster"
  let rule ← string query "rule"
  if isBlankString roster || isBlankString rule then throw "empty rosterAnalysis identifier"
  let report ← Application.RosterAnalysis.analyze laws c slice roster rule
  return result.setObjVal! "rosterAnalysis" report

def main (args : List String) : IO UInt32 := do
  if args == ["export"] then
    match exportRegistry Laws.registry with
    | .ok v => IO.println v.compress
    | .error e => IO.eprintln e; return 1
  else if args == [] || args == ["--fixture"] || args == ["--arguments"] || args == ["--enact"] then
    let input ← IO.getStdin
    repeat
      let line ← input.getLine
      if line.isEmpty then break
      let response := if args == ["--arguments"] then
          Arguments.parseLine line >>= Application.compareArguments
        else if args == ["--enact"] then
          StrictJson.parse line >>= EnactmentInput.parse Laws.enactments >>= Application.EnactmentReport.execute
        else StrictJson.parse line >>= request (args == ["--fixture"])
      match response with
      | .ok v => IO.println v.compress
      | .error e => IO.println (Json.mkObj [("error",.str e)]).compress
      (← IO.getStdout).flush
  else
    IO.eprintln "usage: lexkernel [export | --fixture | --arguments | --enact]"
    return 2
  return 0
