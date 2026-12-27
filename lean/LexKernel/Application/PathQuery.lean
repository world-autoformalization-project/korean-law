import LexKernel.NormativeIR.Profile
import LexKernel.Ports.PathQuery
import LexKernel.Semantics.PathRecord

/-! Bind the asserted endpoints to the active profile before deriving any path observations. -/
namespace LexKernel.Application
open Lean Grounding Reachability Ports

/-- One party-to-party relation per request. No caller-supplied derived facts. -/
def withPathQuery {profiles} (path : Option (Projection × Query .party))
    (c : Case) (policies : List PathBinding) (binding : Option (Binding profiles)) :
    Except String (Case × Option Json) := do
  if c.pathQuery.isSome then throw "unexpected attached pathQuery"
  let bound ← match binding with
    | some row => do
      match policies.filter (·.profile == row.profile) with
      | [] => pure none
      | [b] => pure (some (row.scope,b.projection.name,← b.endpoints row.bindings c))
      | _ => throw "ambiguous path binding"
    | none => pure none
  let some (projection,query) := path | return (c,none)
  if binding.isSome then
    let some (_,expected,x,y) := bound | throw "grounding profile has no path binding"
    unless projection.name == expected && query.source == x && query.target == y do
      throw "pathQuery and grounding disagree"
  let (record,answer) ← projection.attach c query
  return (record, some (pathAnswer projection query answer (bound.map Prod.fst)))

end LexKernel.Application
