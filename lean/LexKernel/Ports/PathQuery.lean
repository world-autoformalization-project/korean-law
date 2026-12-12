import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Reachability

namespace LexKernel.Ports
open Lean Grounding Reachability

def guardPathInputs (j : Json) : Except String Unit := do
  for (key,_) in ← fields (optional j "facts" (.mkObj [])) do
    if key.startsWith "pathQuery/" then throw "reserved pathQuery fact"

private def checkFields (j : Json) (allowed : List String) : Except String Unit := do
  for (key,_) in ← fields j do
    unless allowed.contains key do throw ("unsupported pathQuery field: " ++ key)

private def parseEdge (row : Json) : Except String ((Entity .party × Entity .party) × Truth3) := do
  checkFields row ["from","to","included"]
  let status ← match optional row "included" with
    | .bool true => pure Truth3.tTrue
    | .bool false => pure Truth3.tFalse
    | .null => pure Truth3.tUnknown
    | _ => throw "invalid directed edge membership"
  return ((⟨← string row "from"⟩,⟨← string row "to"⟩),status)

private def truthValue : Truth3 → Json
  | .tTrue => .bool true
  | .tFalse => .bool false
  | .tUnknown => .null

/-- One party-to-party relation per request. No caller-supplied derived facts. -/
def withPathQuery (j : Json) (c : Case) : Except String (Case × Option Json) := do
  let .ok q := j.getObjVal? "pathQuery" | return (c,none)
  if (j.getObjVal? "roleBindings").isOk then throw "pathQuery cannot use roleBindings"
  checkFields q ["name","from","to","edges","openWorld"]
  let name ← string q "name"
  if isBlankString name || name.contains '/' then throw "invalid pathQuery name"
  let rows ← (← (← q.getObjVal? "edges").getArr?).toList.mapM parseEdge
  let query : Query .party := {
    source := ⟨← string q "from"⟩
    target := ⟨← string q "to"⟩
    relation := {
      rows := rows.map Prod.fst
      membership := fun e => (rows.lookup e).getD .tUnknown
      openWorld := ← (optional q "openWorld" (.bool true)).getBool? } }
  let answer ← query.evaluate
  let projection : Projection := ⟨name⟩
  let result := Json.mkObj [
    ("name",.str name),("from",.str query.source.id),("to",.str query.target.id),
    ("openWorld",.bool query.relation.openWorld),
    ("forward",truthValue answer.forward),("reverse",truthValue answer.reverse),
    ("common",truthValue answer.common),
    ("forwardDistance",toJson answer.forwardDistance),
    ("reverseDistance",toJson answer.reverseDistance),
    ("commonLegs",toJson answer.commonLegs)]
  return (projection.attach c answer, some result)

end LexKernel.Ports
