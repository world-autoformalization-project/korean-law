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
    (includeOrdinary : Bool) (plan : Option Grouping) (group : ClaimGroup)
    (row : RelationRow) : Except String Assessment := do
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
      | .finding _ (.opposability who) _ => [who]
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
  -- Another scheme may reject or regroup this rule. Never project its
  -- ungrouped version as an ordinary entitlement in this pass.
  let amounts := (laws.flatMap (·.aggregateCaps)).map (·.amountKey)
  let reserved := p.rules.flatMap fun producer =>
    if amounts.any (fun key => (producer.outputs.lookup key).isSome) then
      producer.id :: producer.delegatedFrom.toList.map (·.parentId)
    else []
  let individual ← if includeOrdinary && (group.uncertain || group.members.length > 1) then do
      let original ← buildProgram laws row.input
      pure (original, ← checkedDecision original row.input)
    else pure (p,d)
  let active := (p.rules.zip (List.range p.rules.length)).filterMap fun (rule,i) =>
    let (program,decision) := if shared rule.id then (p,d) else individual
    if (shared rule.id || (includeOrdinary && !reserved.contains rule.id)) &&
        decision.closure.ruleTruth i == .tTrue then
      let bind := if shared rule.id then groupActor else actor
      some (BoundRule.mk row.id row.scope rule.id (bindEffects bind (program.established decision.closure rule)))
    else none
  let dependencies := fun id =>
    let (compiled,prior) := p.historyTrace c (if c.procedure == .civilPleading then .pleadingClosure else .adjudicative)
    let graph := compiled.graph
    let stip := Justification.stipulationDependencies p c d compiled graph prior
    let origins := if id == r.id then id :: r.delegatedFrom.toList.map (·.parentId) else [id]
    let nodes := origins.map ids.indexOf
    Json.mkObj [("relation",.str row.id),
      ("slotDependencies",toJson ((nodes.flatMap (fun i => slotDependencies compiled graph i ++ (prior i).slots)).eraseDups)),
      ("stipulationDependencies",toJson ((nodes.flatMap stip).eraseDups.map judgment))]
  return ⟨status,claim,limit,active.filter (fun a => !(shared a.rule)),active.filter (shared ·.rule),r.id,dependencies⟩

private def participant (laws : List StatutePackage) (cap : AggregateCap)
    (includeOrdinary : Bool) (plan : Option Grouping) (groups : List ClaimGroup) (group : ClaimGroup) :
    Except String (Participant × List BoundRule × Json) := do
  let some first := group.members.head? | throw "empty group"
  let rows ← group.members.mapM (assess laws cap includeOrdinary plan group)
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
        candidates := candidates ++ (← other.members.mapM (assess laws cap false plan merged))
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

private structure Scheme where
  cap : AggregateCap
  plan : Option Grouping
  sharedIds : List String

/-- Each relation supplies a single scope. Two independently named amounts
    may share a producer or grant only if it has one binding context. -/
private def schemes (rules : List StatutoryRule) (scope : String) (caps : List AggregateCap) :
    Except String (List Scheme) := do
  let mut result : List Scheme := []
  for cap in caps do
    if [cap.scopeRole,cap.amountKey,cap.capKey].any isBlankString then throw "invalid aggregate scheme"
    if cap.scopeRole != scope then throw "incompatible aggregate scopes"
    if result.any (·.cap.amountKey == cap.amountKey) then throw "duplicate aggregate amount"
    let producers := rules.filter fun r => (r.outputs.lookup cap.amountKey).isSome
    let [plan] := (producers.map (·.grouping)).eraseDups | throw "missing or inconsistent grouping scheme"
    for r in producers do
      let keys := r.outputs.map Prod.fst
      unless keys.count cap.amountKey == 1 && keys.count cap.capKey == 1 do
        throw ("missing or ambiguous aggregate outputs: " ++ r.id)
    let sharedIds := producers.flatMap fun r => r.id :: r.delegatedFrom.toList.map (·.parentId)
    if result.any (fun s => s.plan != plan && s.sharedIds.any sharedIds.contains) then
      throw "incompatible grouping for shared entitlement"
    result := result ++ [⟨cap,plan,sharedIds⟩]
  return result

def distribution (laws : List StatutePackage) (rows : List RelationRow)
    (openWorld : Bool) : Except String Json := do
  let caps := laws.flatMap (·.aggregateCaps)
  let some first := caps.head? | throw "missing aggregate scheme"
  let rules ← checkedRules laws
  let plans ← schemes rules first.scopeRole caps
  let names := ObservationKeys.ofRules rules
  let multiple := caps.length > 1
  let roles := plans.filterMap fun s => s.plan.map (·.groupRole)
  for row in rows do
    -- Grouping projects each input to the visible record.
    names.checkGuards row.input
    names.checkSlots row.input
    if row.unresolved.any (fun role => !roles.contains role ||
        plans.any (fun s => s.plan.any (·.identityRole == role))) then
      throw "unknown entity ID outside grouping role"
  let mut active : List BoundRule := []
  let mut groups : List Json := []
  let mut results : List Json := []
  for s in plans do
    let schemeRows := rows.map fun row => { row with
      unresolved := row.unresolved.filter fun k => s.plan.any (·.groupRole == k) }
    let units ← claimGroups s.plan schemeRows openWorld
    let parts ← units.mapM (participant laws s.cap (s.cap.amountKey == first.amountKey) s.plan units)
    let shares ← allocate (parts.map Prod.fst) openWorld
    let tag := fun (j : Json) => if multiple then j.setObjVal! "amount" (.str s.cap.amountKey) else j
    groups := groups ++ parts.map (fun p => tag p.2.2)
    results := results ++ shares.map fun a =>
      tag (Json.mkObj [("id",.str a.id),("lo",toJson a.lo),("hi",toJson a.hi)])
    -- A common grant can support multiple amounts without creating new rights.
    let fresh := (parts.flatMap (·.2.1)).filter fun a =>
      !active.any (fun b => a.relation == b.relation && a.rule == b.rule)
    active := active ++ fresh
  let effects := active.flatMap BoundRule.expand
  let describe := fun (a : BoundEffect) =>
    let detail := match a.conclusion with
      | .position p => ("effect",position p)
      | k@(.finding ..) => ("finding",judgment k)
      | k => ("validity",judgment k)
    Json.mkObj [("relation",.str a.origin.relation), ("rule",.str a.origin.rule), detail]
  let positions := effects.filter fun a => match a.conclusion with | .position .. => true | _ => false
  let validities := effects.filter fun a => match a.conclusion with | .validity .. => true | _ => false
  let findings := effects.filter fun a => match a.conclusion with | .finding .. => true | _ => false
  let conflicts := (conflictingPairs effects).map fun (a,b) => [describe a,describe b]
  let excess := (laws.flatMap (·.mutexes)).flatMap (·.excess active)
  let amounts := if multiple then ("amounts",toJson (caps.map (·.amountKey)))
    else ("amount",.str first.amountKey)
  return .mkObj [("scopeRole",.str first.scopeRole),("openWorld",toJson openWorld),
    ("groups",toJson groups), ("boundEffects",toJson (positions.map describe)),
    ("boundFindings",toJson (findings.map describe)), ("boundValidities",toJson (validities.map describe)),
    ("conflicts",toJson conflicts),
    ("mutexViolations",toJson excess), amounts, ("allocations",toJson results)]

end LexKernel.Application
