import LexKernel.NormativeIR.Profile
import LexKernel.Ports.CaseInput

namespace LexKernel.Ports
open Lean Grounding

private def exactFields (j : Json) (keys : List String) : Except String Unit := do
  for (k,_) in ← fields j do
    unless keys.contains k do throw ("unexpected grounding field: " ++ k)

private def argument (row : Json) : Except String Argument := do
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

def groundingInput (profiles : List Profile) (j : Json) :
    Except String (List (Judgment × Judgment) × Option (String × List Argument)) := do
  let .ok q := j.getObjVal? "grounding" | return ([],none)
  exactFields q ["profile","scope","bindings"]
  let name ← string q "profile"
  let [p] := profiles.filter (·.name == name) | throw "unknown or ambiguous grounding profile"
  let scope ← string q "scope"
  let args ← (← (← q.getObjVal? "bindings").getArr?).toList.mapM argument
  return (← p.bind scope args, some (scope,args))

end LexKernel.Ports
