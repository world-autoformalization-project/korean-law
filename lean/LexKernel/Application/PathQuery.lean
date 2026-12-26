import LexKernel.Ports.PathQuery
import LexKernel.Semantics.Reachability

/-! Bind the asserted endpoints to the active profile before deriving any path observations. -/
namespace LexKernel.Application
open Lean Grounding Reachability Ports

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
  let some (projection,query) ← parsePath j | return (c,none)
  if binding.isSome then
    let some (_,expected,x,y) := bound | throw "grounding profile has no path binding"
    unless projection.name == expected && query.source == x && query.target == y do
      throw "pathQuery and grounding disagree"
  let answer ← query.evaluate
  return (projection.attach c answer, some (pathAnswer projection query answer (bound.map Prod.fst)))

end LexKernel.Application
