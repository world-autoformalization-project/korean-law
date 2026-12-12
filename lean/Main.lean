import LexKernel.Laws.Registry
import LexKernel.Application.Allocation

open Lean LexKernel LexKernel.Ports

def checkedCase (fixture : Bool) (j : Json) : Except String Case := do
  let c ← parseCase j
  if !fixture then
    if (j.getObjVal? "ruleIds").isOk then throw "rule selection is limited to fixtures"
    let allowed := Laws.registry.flatMap (·.stipulable)
    unless c.stipulations.all (fun (k,_) => allowed.contains k) do throw "non-stipulable judgment"
    let known := (Laws.registry.flatMap (·.rules)).flatMap StatutoryRule.leaves
    for (id,_) in ← fields (optional j "slotInputs" (.mkObj [])) do
      unless known.any (fun | .slot s => s.id == id | _ => false) do throw ("unknown slot: " ++ id)
  return c

def request (fixture : Bool) (j : Json) : Except String Json := do
  if let .ok relations := j.getObjVal? "relations" then
    let rows ← (← relations.getArr?).toList.mapM fun row => do
      let bindings ← (← fields (optional row "roleBindings" (.mkObj []))).mapM fun (role,v) => do
        let actor ← v.getStr?
        if actor.isEmpty then throw "empty entity ID"
        return (role,actor)
      return (← string row "id", ← string row "scope", bindings, ← checkedCase false row)
    return ← Application.distribution Laws.registry rows (← (optional j "openWorld" (.bool true)).getBool?)
  let c ← checkedCase fixture j
  let slice ← (← (optional j "ruleIds" (.arr #[])).getArr?).toList.mapM Json.getStr?
  let target ← match j.getObjVal? "sensitivity" with
    | .ok t => some <$> t.getStr?
    | .error _ => pure none
  Application.evaluate Laws.registry c slice target

def main (args : List String) : IO UInt32 := do
  if args == ["export"] then
    match exportRegistry Laws.registry with
    | .ok v => IO.println v.compress
    | .error e => IO.eprintln e; return 1
  else if args == [] || args == ["--fixture"] then
    let input ← IO.getStdin
    repeat
      let line ← input.getLine
      if line.isEmpty then break
      match Json.parse line >>= request (args == ["--fixture"]) with
      | .ok v => IO.println v.compress
      | .error e => IO.println (Json.mkObj [("error",.str e)]).compress
      (← IO.getStdout).flush
  else
    IO.eprintln "usage: lexkernel [export]"
    return 2
  return 0
