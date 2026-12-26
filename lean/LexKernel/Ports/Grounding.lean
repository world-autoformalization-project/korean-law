import LexKernel.NormativeIR.Profile
import LexKernel.Ports.InputFields

namespace LexKernel.Ports
open Lean Grounding

private abbrev exactFields := onlyFields "unexpected grounding field: "

def argument (row : Json) : Except String Argument := do
  exactFields row ["role","kind","id"]
  let kind ← match ← string row "kind" with
    | "party" => pure Kind.party
    | "scope" => pure .scope
    | "action" => pure .action
    | "asset" => pure .asset
    | "contract" => pure .contract
    | "jurisdiction" => pure .jurisdiction
    | "time" => pure .time
    | "right" => pure .right
    | _ => throw "unknown grounding kind"
  return ⟨← string row "role",kind,← string row "id"⟩

def parseProfileInput (q : Json) : Except String ProfileInput := do
  exactFields q ["profile","scope","bindings"]
  let args ← (← (← q.getObjVal? "bindings").getArr?).toList.mapM argument
  return ⟨← string q "profile",← string q "scope",args⟩

def groundingInput (j : Json) : Except String (Option ProfileInput) := do
  let .ok q := j.getObjVal? "grounding" | return none
  return some (← parseProfileInput q)

end LexKernel.Ports
