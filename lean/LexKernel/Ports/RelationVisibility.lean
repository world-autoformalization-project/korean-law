import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Grouping

namespace LexKernel.Ports
open Lean

/-- Preserve the admitted observation order of each original record.
    Claim grouping and representative selection can reorder the rows. -/
def withRelationVisibility (request : Json) (rows : List RelationRow) (result : Json) :
    Except String Json := do
  let records ← (← result.getObjVal? "relationSupport").getArr?
  let input ← (← request.getObjVal? "relations").getArr?
  unless input.size == rows.length && rows.length == records.size do throw "missing relation record"
  let visible ← (rows.zip (input.toList.zip records.toList)).mapM fun (row,raw,context) => do
    unless (← string raw "id") == row.id && (← string context "id") == row.id do
      throw "misplaced relation record"
    withRecordVisibility raw row.input context
  return result.setObjVal! "relationSupport" (toJson visible)

end LexKernel.Ports
