import LexKernel.Ports.InputFields
import LexKernel.Semantics.PathInput

/-! Read the directed relation without querying it. -/
namespace LexKernel.Ports
open Lean Grounding Reachability

def guardPathInputs (j : Json) : Except String Unit := do
  let timeline := optional j "timeline"
  for (obj,field) in [(j,"facts"),(j,"slotInputs"),(timeline,"events")] do
    for (key,_) in ← fields (optional obj field (.mkObj [])) do
      if key.startsWith "pathQuery/" then throw ("reserved pathQuery input: " ++ field)

private abbrev checkFields := onlyFields "unsupported pathQuery field: "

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

def parsePath (j : Json) : Except String (Option (Projection × Query .party)) := do
  let .ok q := j.getObjVal? "pathQuery" | return none
  if (j.getObjVal? "roleBindings").isOk then throw "pathQuery cannot use roleBindings"
  if (j.getObjVal? "scope").isOk then throw "pathQuery cannot use relation scope"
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
  return some (⟨name⟩,query)

def pathAnswer (projection : Projection) (query : Query .party) (answer : Reachability.Result)
    (scope : Option String) : Json :=
  let name := projection.name
  let result := Json.mkObj [
    ("name",.str name),("from",.str query.source.id),("to",.str query.target.id),
    ("openWorld",.bool query.relation.openWorld),
    ("forward",truthValue answer.forward),("reverse",truthValue answer.reverse),
    ("common",truthValue answer.common),
    ("forwardDistance",toJson answer.forwardDistance),
    ("reverseDistance",toJson answer.reverseDistance),
    ("commonLegs",toJson answer.commonLegs)]
  match scope with
  | some s => result.setObjVal! "caseScope" (.str s)
  | none => result

end LexKernel.Ports
