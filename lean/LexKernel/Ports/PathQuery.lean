import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Reachability

namespace LexKernel.Ports
open Lean Grounding Reachability

def guardPathInputs (j : Json) : Except String Unit := do
  let timeline := optional j "timeline"
  for (obj,field) in [(j,"facts"),(j,"slotInputs"),(timeline,"events")] do
    for (key,_) in ← fields (optional obj field (.mkObj [])) do
      if key.startsWith "pathQuery/" then throw ("reserved pathQuery input: " ++ field)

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
def withPathQuery (j : Json) (c : Case) (policies : List PathBinding := [])
    (binding : Option (String × List Argument) := none) : Except String (Case × Option Json) := do
  let bound ← match j.getObjVal? "grounding", binding with
    | .ok g, some (scope,args) => do
      let profile ← string g "profile"
      match policies.filter (·.profile == profile) with
      | [] => pure none
      | [b] => pure (some (scope,b.projection.name,← b.endpoints args c))
      | _ => throw "ambiguous path binding"
    | .error _, none => pure none
    | _, _ => throw "unverified grounding"
  let .ok q := j.getObjVal? "pathQuery" | return (c,none)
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
  if binding.isSome then
    let some (_,expected,x,y) := bound | throw "grounding profile has no path binding"
    unless name == expected && query.source == x && query.target == y do
      throw "pathQuery and grounding disagree"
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
  let result := match bound with
    | some (scope,_) => result.setObjVal! "caseScope" (.str scope)
    | none => result
  return (projection.attach c answer, some result)

end LexKernel.Ports
