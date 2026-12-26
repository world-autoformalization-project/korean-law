import LexKernel.Ports.InputFields
import LexKernel.NormativeIR.Cessation

namespace LexKernel.Ports
open Lean

def requestedEdition (request : Json) : Except String Cessation.Edition := do
  let j ← request.getObjVal? "normReview"
  onlyFields "unexpected normReview field: " j ["statuteId","sourceId","editionFrom"]
  let statute ← string j "statuteId"
  let source ← match j.getObjVal? "sourceId" with
    | .ok v => some <$> v.getStr?
    | .error _ => pure none
  let fromDate ← match j.getObjVal? "editionFrom" with
    | .ok v => some <$> parseDate (← v.getStr?)
    | .error _ => pure none
  return ⟨⟨statute,source⟩,fromDate,none⟩

end LexKernel.Ports
