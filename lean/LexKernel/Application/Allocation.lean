import LexKernel.Application.Evaluate
import LexKernel.Semantics.Grouping

namespace LexKernel.Application
open Lean Semantics Ports

private structure Assessment where
  status : Truth3
  claim : ApproxInt
  limit : ApproxInt
  ordinary : List BoundRule
  shared : List BoundRule
  amountId : String
  dependencies : String → Json

/-- Run the same statutory program as a single case, substituting the group
    total before threshold comparison. Never substitute a partial sum. -/
private def assess (laws : List StatutePackage) (cap : AggregateCap)
    (plan : Option Grouping) (group : ClaimGroup) (row : RelationRow) : Except String Assessment := do
  let c ← match plan with
    | none => pure row.input
    | some g => do
      if !group.uncertain && group.members.length == 1 then pure row.input else
      let b := group.possible
      let interval : ApproxInt := ⟨some b.lo, b.hi.map Int.ofNat⟩
      if h : interval.wf then
        let total := if b.hi == some b.lo then Fact.number b.lo
          else Fact.wonInterval ⟨interval,h⟩
        pure {row.input with fact := fun k => if k == g.sumKey then some total else row.input.fact k}
      else throw "inconsistent group interval"
  let p ← buildProgram laws c
  let d ← checkedDecision p c
  let matchesCap := p.rules.filter fun r => (r.outputs.lookup cap.amountKey).isSome
  if matchesCap.isEmpty then throw ("no applicable aggregate rule for date of " ++ row.id)
  let [r] := matchesCap | throw "ambiguous aggregate rule"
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
  let limit ← value cap.capKey
  let claim ← if status == .tFalse then pure (.exact 0) else value cap.amountKey
  let actor := fun role => (row.bindings.lookup role).getD (toJson (row.id,role)).compress
  let shared := fun id => id == r.id || r.delegatedFrom.any (·.parentId == id)
  let roles := (p.rules.filter (fun rule => shared rule.id)).flatMap fun rule =>
    rule.conclusions.flatMap fun
      | .position pos => let (_,a,b,_) := positionParts pos; [a,b]
      | .validity _ (.voidable holder _) => [holder]
      | _ => []
  let assigned := fun role => (group.members.filterMap (fun m => m.bindings.lookup role)).eraseDups
  for role in roles.eraseDups do
    if plan.map (·.identityRole) != some role && (assigned role).length > 1 then
      throw ("inconsistent group counterparty: " ++ role)
  let first := group.members.head?.getD row
  let groupActor := fun role =>
    let common := (assigned role).head?.getD (toJson (first.id,role)).compress
    match plan,group.subject with
    | some g,.collective name =>
      if role == g.identityRole && group.members.length > 1 then
        (toJson (g.groupRole,row.scope,name)).compress
      else common
    | _,_ => common
  -- Grouping may only change the producer and its underlying entitlement.
  -- Preserve the original case for every other legal relationship.
  let individual ← if group.uncertain || group.members.length > 1 then do
      let original ← buildProgram laws row.input
      pure (original, ← checkedDecision original row.input)
    else pure (p,d)
  let active := (p.rules.zip (List.range p.rules.length)).filterMap fun (rule,i) =>
    let (program,decision) := if shared rule.id then (p,d) else individual
    if decision.closure.ruleTruth i == .tTrue then
      let bind := if shared rule.id then groupActor else actor
      some (BoundRule.mk row.id row.scope rule.id (bindEffects bind (program.established decision.closure rule)))
    else none
  let dependencies := fun id =>
    let compiled := p.compile c (if c.procedure == .civilPleading then .pleadingClosure else .adjudicative)
    let graph := compiled.graph
    let stip := Justification.stipulationDependencies p c d compiled graph
    let origins := if id == r.id then id :: r.delegatedFrom.toList.map (·.parentId) else [id]
    let nodes := origins.map ids.indexOf
    Json.mkObj [("relation",.str row.id),
      ("slotDependencies",toJson ((nodes.flatMap (slotDependencies compiled graph)).eraseDups)),
      ("stipulationDependencies",toJson ((nodes.flatMap stip).eraseDups.map judgment))]
  return ⟨status,claim,limit,active.filter (fun a => !(shared a.rule)),active.filter (shared ·.rule),r.id,dependencies⟩

private def participant (laws : List StatutePackage) (cap : AggregateCap)
    (plan : Option Grouping) (groups : List ClaimGroup) (group : ClaimGroup) :
    Except String (Participant × List BoundRule × Json) := do
  let some first := group.members.head? | throw "empty group"
  let rows ← group.members.mapM (assess laws cap plan group)
  let some base := rows.head? | throw "empty assessment"
  if rows.any (·.limit != base.limit) then throw "inconsistent group caps"
  let certain := !group.uncertain && rows.all (·.status == .tTrue)
  -- The representative may be ineligible on its own while another member
  -- of a possible merger qualifies. Both known deposits then count.
  let mut candidates := rows
  if group.uncertain && rows.all (·.status == .tFalse) then
    for other in groups do
      if other.subject != group.subject && other.members.any (·.scope == first.scope) then
        let merged := {other with possible := {group.possible with
          lo := group.possible.lo + other.possible.lo}}
        candidates := candidates ++ (← other.members.mapM (assess laws cap plan merged))
  let excluded := candidates.all (·.status == .tFalse)
  -- Mixed qualifications are not a license to pick a favorable representative.
  let claim := (candidates.foldl (fun acc a => joinApproxInt acc (some a.claim)) none).getD .top
  -- A delegated quantity requires its parent. The converse does not hold.
  let agreed := base.shared.filter fun a =>
    !group.uncertain && (a.rule != base.amountId || certain) &&
      rows.all (fun other => other.shared.any (fun b => b.rule == a.rule && b.effects == a.effects))
  let active := rows.flatMap (·.ordinary) ++ agreed
  let support := agreed.map fun a => (a.rule,toJson (rows.map fun row => row.dependencies a.rule))
  let info := Json.mkObj [("sharedSupport",.mkObj support),
    ("id",.str first.id), ("scope",.str first.scope), ("members",toJson (group.members.map (·.id))),
    ("groupingCertain",.bool (!group.uncertain)), ("observedTotal",toJson group.total),
    ("eligible",.str (if certain then "true" else if excluded then "false" else "unknown"))]
  return (⟨first.id,first.scope,certain,claim,base.limit⟩,active,info)

def distribution (laws : List StatutePackage) (rows : List RelationRow)
    (openWorld : Bool) : Except String Json := do
  let [cap] := laws.flatMap (·.aggregateCaps) | throw "specify a unique aggregate scheme"
  let producers := (laws.flatMap (·.rules)).filter fun r => (r.outputs.lookup cap.amountKey).isSome
  let [plan] := (producers.map (·.grouping)).eraseDups | throw "missing or inconsistent grouping scheme"
  let groups ← claimGroups plan rows openWorld
  let parts ← groups.mapM (participant laws cap plan groups)
  let shares ← allocate (parts.map Prod.fst) openWorld
  let active := parts.flatMap (·.2.1)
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
    ("groups",toJson (parts.map (·.2.2))),
    ("boundEffects",toJson (positions.map describe)), ("boundValidities",toJson (validities.map describe)),
    ("conflicts",toJson conflicts),
    ("mutexViolations",toJson excess), ("amount",.str cap.amountKey),("allocations",toJson results)]

end LexKernel.Application
