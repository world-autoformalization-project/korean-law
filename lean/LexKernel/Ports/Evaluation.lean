import LexKernel.Ports.CaseInput
import LexKernel.Ports.PathQuery

/-! Route the input once, before scope information can be discarded.
    Each envelope admits only the channels consumed by that evaluation.
    The observation vocabulary inside facts remains open to adapters. -/
namespace LexKernel.Ports
open Lean

/-- The decoder receives the public vocabulary of the linked corpus.
    The application alone chooses which declarations are operative. -/
structure RecordSchema where
  observations : ObservationKeys
  inquiries : List Inquiry
  stipulable : List Judgment

private def submittedCase (schema : RecordSchema) (fixture : Bool) (j : Json) : Except String Case := do
  guardPathInputs j
  checkEvidenceKeys schema.observations j (!fixture)
  checkRequestedUnits schema.observations j
  let c ← submittedRecord j schema.inquiries
  if !fixture then c.checkOriginal schema.stipulable
  return c

def checkedCase (schema : RecordSchema) (fixture : Bool) (j : Json) : Except String Case :=
  Case.atRecord <$> submittedCase schema fixture j

structure SingleInput where
  /-- Raw only until selection. In particular the trial checker must not
      infer permission to overwrite a value from its projected absence. -/
  record : Case
  slice : List String
  sensitivity : Option String
  view : Option EffectQuery
  roster : Option (String × String)

inductive Evaluation
  | single (input : SingleInput)
  | relations (rows : List RelationRow) (openWorld : Bool)
  | joint
  | reviews

private def relationRow (schema : RecordSchema) (j : Json) : Except String RelationRow := do
  onlyFields "unsupported relation row field: " j (["id","scope","roleBindings"] ++ recordFields)
  let roles ← fields (optional j "roleBindings" (.mkObj []))
  let bindings ← roles.filterMapM fun (role,v) => do
    if isBlankString role then throw "empty relation role"
    if v == .null then return none
    let actor ← v.getStr?
    if isBlankString actor then throw "empty entity ID"
    if actor.startsWith "[" then throw "reserved entity ID prefix"
    return some (role,actor)
  let unresolved := roles.filterMap fun (k,v) => if v == .null then some k else none
  let id ← string j "id"
  let scope ← string j "scope"
  if isBlankString id || isBlankString scope then throw "missing participant or scope"
  return ⟨id,scope,bindings,← checkedCase schema false j,unresolved⟩

private def rosterQuery (j : Json) : Except String (Option (String × String)) := do
  let .ok query := j.getObjVal? "rosterAnalysis" | return none
  onlyFields "unknown rosterAnalysis field: " query ["roster","rule"]
  let roster ← string query "roster"
  let rule ← string query "rule"
  if isBlankString roster || isBlankString rule then throw "empty rosterAnalysis identifier"
  return some (roster,rule)

/-- Joint and batch inputs are closed by their own qualified decoders.
    A row is never decoded as an independent evaluation request. -/
def parseEvaluation (schema : RecordSchema) (fixture : Bool) (j : Json) :
    Except String Evaluation := do
  if (j.getObjVal? "normReviews").isOk then
    if fixture then throw "normReviews requires complete statutory assessments"
    return .reviews
  if (j.getObjVal? "joint").isOk then return .joint
  if let .ok relations := j.getObjVal? "relations" then
    onlyFields "unsupported distribution field: " j ["relations","openWorld"]
    return .relations (← (← relations.getArr?).toList.mapM (relationRow schema))
      (← (optional j "openWorld" (.bool true)).getBool?)
  if (j.getObjVal? "normReview").isOk then
    if fixture then throw "normReview requires one complete statutory assessment"
    onlyFields "unsupported normReview field: " j ("normReview" :: disputeFields)
  else
    if !fixture && (j.getObjVal? "ruleIds").isOk then throw "rule selection is limited to fixtures"
    onlyFields "unsupported case field: " j (disputeFields ++
      ["pathQuery","sensitivity","slotAnalysis","rosterAnalysis","ruleIds"])
    if (j.getObjVal? "slotAnalysis").isOk && (j.getObjVal? "rosterAnalysis").isOk then
      throw "slotAnalysis requires a single case without other record changes"
  let target ← match j.getObjVal? "sensitivity" with
    | .ok t => some <$> t.getStr?
    | .error _ => pure none
  let slice ← (← (optional j "ruleIds" (.arr #[])).getArr?).toList.mapM Json.getStr?
  return .single ⟨← submittedCase schema fixture j, slice, target,
    ← parseEffectQuery j, ← rosterQuery j⟩

end LexKernel.Ports
