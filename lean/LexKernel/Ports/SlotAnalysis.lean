import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Completion

namespace LexKernel.Ports.SlotAnalysis
open Lean Completion

structure Query where
  rule : String
  slots : List String
  explicit : Option (List Assignment)
  undecided : List String
  expressionCheck : Bool := false

/-- Check the pairing even for a directly constructed Lean query, so a
    hand-built row cannot silently overwrite a column outside its scope. -/
def Query.choices (q : Query) : Except String (List Assignment) := do
  if q.slots.length > 5 then throw "slotAnalysis limit: 5 slots"
  if isBlankString q.rule || q.slots.any isBlankString then throw "blank slotAnalysis identifier"
  if q.slots.eraseDups.length != q.slots.length then throw "duplicate slotAnalysis slot"
  let some rows := q.explicit | return assignments q.slots
  if rows.length > 32 then throw "slotAnalysis limit: 32 assignments"
  unless rows.all (fun a => a.map Prod.fst == q.slots) do throw "invalid slotAnalysis columns"
  if rows.eraseDups.length != rows.length then throw "duplicate slotAnalysis assignment"
  return rows

/-- Parse after record-time visibility filtering. Do not turn a hidden,
    dated assertion into an undated hypothesis. -/
def parse (j : Json) (c : Case) : Except String (Option Query) := do
  let .ok q := j.getObjVal? "slotAnalysis" | return none
  for (k,_) in ← fields q do
    unless ["rule","slots","assignments","expressionCheck"].contains k do
      throw ("unknown slotAnalysis field: " ++ k)
  let rule ← string q "rule"
  let columns ← (← q.getObjVal? "slots").getArr?
  if columns.size > 5 then throw "slotAnalysis limit: 5 slots"
  let slots ← columns.toList.mapM Json.getStr?
  let input := optional j "slotInputs" (.mkObj [])
  let mut undecided := []
  for k in slots do
    if let .ok v := input.getObjVal? k then
      if v == .str "undecided" then undecided := k :: undecided
      else if (c.slot k).isNone then throw ("slot not visible at record cutoff: " ++ k)
  let explicit ← match q.getObjVal? "assignments" with
    | .error _ => pure none
    | .ok a => do
      let rows ← a.getArr?
      if rows.size > 32 then throw "slotAnalysis limit: 32 assignments"
      let choices ← rows.toList.mapM fun row => do
        let values ← row.getArr?
        if values.size != slots.length then throw "slotAnalysis assignment width"
        return slots.zip (← values.toList.mapM Json.getBool?)
      pure (some choices)
  let check ← (optional q "expressionCheck" (.bool false)).getBool?
  return some ⟨rule,slots,explicit,undecided,check⟩

end LexKernel.Ports.SlotAnalysis
