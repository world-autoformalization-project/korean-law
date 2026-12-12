import LexKernel.Application.Evaluate

namespace LexKernel.Application
open Lean Semantics Ports

/-- Claims and shared caps come from the same executable outputs as a single case. -/
def participant (laws : List StatutePackage) (cap : AggregateCap)
    (id scope : String) (bindings : List (String × String)) (c : Case) : Except String (Participant × List BoundRule) := do
  let p ← buildProgram laws c
  let d ← checkedDecision p c
  let matchesCap := p.rules.filter fun r => (r.outputs.lookup cap.amountKey).isSome
  let [r] := matchesCap | throw "missing or ambiguous aggregate rule"
  let ids := p.rules.map (·.id)
  let own := p.supportTruth d.closure r r.primary
  -- A delegated amount cannot establish the underlying right by itself.
  let status := match r.delegatedFrom with
    | none => own
    | some grant =>
      match p.rules[ids.indexOf grant.parentId]? with
      | some parent => k3And2 own (p.supportTruth d.closure parent parent.primary)
      | none => Truth3.tFalse
  let value := fun k => do
    let some expr := r.outputs.lookup k | throw "missing aggregate output"
    let result := expr.eval c p.tables
    if result.canErr then throw "invalid aggregate input"
    let some interval := result.val | throw "invalid amount"
    pure interval
  if id.isEmpty then throw "missing participant"
  let limit ← value cap.capKey
  let claim ← if status == .tFalse then pure (.exact 0) else value cap.amountKey
  let actor := fun role => (bindings.lookup role).getD (toJson (id,role)).compress
  let active := (p.rules.zip (List.range p.rules.length)).filterMap fun (rule,i) =>
    if d.closure.ruleTruth i == .tTrue then
      let effects := if rule.id == r.id && status != .tTrue then []
        else bindEffects actor (p.established d.closure rule)
      some (BoundRule.mk id scope rule.id effects)
    else none
  return (⟨id,scope,status == .tTrue,claim,limit⟩, active)

def distribution (laws : List StatutePackage) (rows : List (String × String × List (String × String) × Case))
    (openWorld : Bool) : Except String Json := do
  let [cap] := laws.flatMap (·.aggregateCaps) | throw "specify a unique aggregate scheme"
  if rows.isEmpty then throw "empty relations"
  let parts ← rows.mapM fun (id,scope,bindings,c) => participant laws cap id scope bindings c
  let shares ← allocate (parts.map Prod.fst) openWorld
  let active := parts.flatMap Prod.snd
  let effects := active.flatMap BoundRule.expand
  let describe := fun (a : BoundEffect) =>
    let detail := match a.conclusion with
      | .position p => ("effect",position p)
      | k => ("validity",judgment k)
    Json.mkObj [("relation",.str a.origin.relation), ("rule",.str a.origin.rule), detail]
  let positions := effects.filter fun a => match a.conclusion with | .position .. => true | _ => false
  let validities := effects.filter fun a => match a.conclusion with | .validity .. => true | _ => false
  let conflicts := (conflictingPairs effects).map fun (a,b) => [describe a,describe b]
  let excess := (laws.flatMap (·.mutexes)).flatMap (·.excess active)
  let results := shares.map fun a => Json.mkObj [("id",.str a.id),("lo",toJson a.lo),("hi",toJson a.hi)]
  return .mkObj [("scopeRole",.str cap.scopeRole),("openWorld",toJson openWorld),
    ("boundEffects",toJson (positions.map describe)), ("boundValidities",toJson (validities.map describe)),
    ("conflicts",toJson conflicts),
    ("mutexViolations",toJson excess), ("amount",.str cap.amountKey),("allocations",toJson results)]

end LexKernel.Application
