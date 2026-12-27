import LexKernel.Application.Justification
import LexKernel.Application.Assessment
import LexKernel.Semantics.Grouping
import LexKernel.Semantics.Allocation

namespace LexKernel.Application
open Lean Semantics Ports

private structure EvaluatedInput where
  program : Program
  trace : DependencyTrace program

/-- Keep the support with the bound rule until after conflict discovery.
    A rule can have several conclusions subject to different rebuttals. -/
private structure SupportedRule where
  bound : BoundRule
  shared : Bool
  support : Option Judgment → List (String × HistoricalInputs)

/-- Keep each member's own dependencies when one conclusion supports
    several awards. The per-amount record is projected before merging. -/
private def SupportedRule.records (a : SupportedRule) (key : Option Judgment) : List Json :=
  (a.support key).map fun (id,inputs) =>
    Json.mkObj (("relation",.str id) :: dependencyFields inputs)

private def mergeRecords (records : List (String × HistoricalInputs)) : List (String × HistoricalInputs) :=
  (records.map Prod.fst).eraseDups.map fun id =>
    let inputs := (records.filter (·.1 == id)).map Prod.snd
    (id,⟨inputs.flatMap (·.slots),inputs.flatMap (·.stipulations)⟩)

/-- Shared rules have one grouping context, checked in schemes. Their
    separately established amounts may require different entitlements. -/
private def addSupport (active : List SupportedRule) (a : SupportedRule) : List SupportedRule :=
  let same := fun (b : SupportedRule) =>
    a.bound.relation == b.bound.relation && a.bound.rule == b.bound.rule
  if !active.any same then active ++ [a] else
  active.map fun b => if !same b then b else
    {b with support := fun key => mergeRecords (b.support key ++ a.support key)}

private structure ClaimAssessment where
  status : Truth3
  claim : Relation.Bounds
  limit : Relation.Bounds
  ordinary : List SupportedRule
  shared : List SupportedRule
  amountId : String
  record : String × List String

private structure Contribution where
  participant : Participant
  active : List SupportedRule
  group : Json
  records : List (String × List String)

/-- Attach the actual path before grounding removes the original role
    names. Multiple source conclusions can bind to the same effect. -/
private def supportedRule (p : Program) [p.OriginTable] (trace : DependencyTrace p)
    (row : RelationRow) (actor : String → String) (rule : StatutoryRule) (i : Nat)
    (shared : Bool) (required : List Nat) : SupportedRule :=
  let accepted := p.established trace.decision.closure rule
  let bound := BoundRule.mk row.id row.scope rule.id (bindEffects actor accepted)
  let support := fun (effect : Option Judgment) =>
    let paths := accepted.filterMap fun k =>
      if effect.all (fun key => (bindEffects actor [k]).contains key) then
        some (Justification.supportNode p i rule k)
      else none
    let nodes := (i :: paths ++ required).eraseDups
    [(row.id,trace.inputs nodes)]
  ⟨bound,shared,support⟩

/-- Run the same statutory program as a single case, substituting the group
    total before threshold comparison. Never substitute a partial sum. -/
private def assessClaim {laws : List StatutePackage} (catalog : Catalog laws) (cap : AggregateCap)
    (includeOrdinary : Bool) (plan : Option Grouping) (group : ClaimGroup)
    (row : RelationRow) : Except String ClaimAssessment := do
  let c ← match plan with
    | none => pure row.input
    | some g => do
      if !group.uncertain && group.members.length == 1 then pure row.input else
      let b := group.possible
      let interval := b.interval
      if h : interval.wf then
        let total := if b.hi == some b.lo then Fact.number b.lo
          else Fact.wonInterval ⟨interval,h⟩
        pure {row.input with fact := fun k => if k == g.sumKey then some total else row.input.fact k}
      else throw "inconsistent group interval"
  let assessed ← assessSelection (← catalog.select c)
  let p := assessed.program
  let c := assessed.input
  let execution := assessed.execution
  let d := assessed.decision
  let matchesCap := p.rules.filter fun r => (r.outputs.lookup cap.amountKey).isSome
  if matchesCap.isEmpty then throw ("no applicable aggregate rule for date of " ++ row.id)
  let [r] := matchesCap | throw "ambiguous aggregate rule"
  let own := p.primarySupport d.closure r
  -- A delegation establishes provenance. Only a declared entitlement
  -- adds a support condition to this allocation. Look up its declaration
  -- even if no edition is active, so an open gap stays unknown.
  let status ← match cap.entitlementId with
    | none => pure own
    | some id => do
      let some basis := p.editions.find? (·.id == id) | throw ("missing aggregate entitlement: " ++ id)
      pure (k3And2 own (p.primarySupport d.closure basis))
  let value := fun k => do
    let some expr := r.outputs.lookup k | throw "missing aggregate output"
    let result := expr.eval c p.tables
    if result.canErr then throw "invalid aggregate input"
    let some interval := result.val | throw "invalid amount"
    Relation.Bounds.allocatable interval
  let limit ← value cap.capKey
  let claim ← if status == .tFalse then pure (.exact 0) else value cap.amountKey
  let actor := fun role => (row.bindings.lookup role).getD (toJson (row.id,role)).compress
  let shared := fun id => id == r.id || cap.entitlementId == some id
  let roles := (p.rules.filter (fun rule => shared rule.id)).flatMap StatutoryRule.boundRoles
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
  let caps := laws.flatMap (·.aggregateCaps)
  let reserved := caps.flatMap fun scheme =>
    let producers := p.rules.filter fun producer => (producer.outputs.lookup scheme.amountKey).isSome
    producers.map (·.id) ++ scheme.entitlementId.toList
  let trace := dependencyTrace execution
  let substituted := group.uncertain || group.members.length > 1
  let context ← if includeOrdinary && substituted then do
      let original ← assessSelection (← catalog.select row.input)
      pure (EvaluatedInput.mk original.program (dependencyTrace original.execution))
    else pure (EvaluatedInput.mk p trace)
  let ⟨individual,originalTrace⟩ := context
  let decision := originalTrace.decision
  -- A group total can select a detailed branch even when the member
  -- supplied no value. Only the amount and its entitlement read that branch.
  let slots := if !includeOrdinary then trace.proofSlotIds (some shared)
    else if !substituted && caps.length == 1 then trace.proofSlotIds none
    else originalTrace.proofSlotIds (some (fun id => !reserved.contains id)) ++
      trace.proofSlotIds (some shared)
  let ordinary := if !includeOrdinary then [] else
    (individual.rules.zip (List.range individual.rules.length)).filterMap fun (rule,i) =>
      if !reserved.contains rule.id && decision.closure.ruleTruth i == .tTrue then
        some (supportedRule individual originalTrace row actor rule i false [])
      else none
  -- The amount uses both primary conclusions, even when a different
  -- conclusion from the amount rule is the one being displayed.
  let required := (p.rules.zip (List.range p.rules.length)).filterMap fun (rule,i) =>
    if shared rule.id then some (Justification.supportNode p i rule rule.primary) else none
  let active := (p.rules.zip (List.range p.rules.length)).filterMap fun (rule,i) =>
    if shared rule.id && d.closure.ruleTruth i == .tTrue then
      some (supportedRule p trace row groupActor rule i true (if rule.id == r.id then required else []))
    else none
  return ⟨status,claim,limit,ordinary,active,r.id,(row.id,slots)⟩

private def participant {laws : List StatutePackage} (catalog : Catalog laws) (cap : AggregateCap)
    (includeOrdinary : Bool) (plan : Option Grouping) (groups : List ClaimGroup) (group : ClaimGroup) :
    Except String Contribution := do
  let some first := group.members.head? | throw "empty group"
  let rows ← group.members.mapM (assessClaim catalog cap includeOrdinary plan group)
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
        candidates := candidates ++ (← other.members.mapM (assessClaim catalog cap false plan merged))
  let excluded := candidates.all (·.status == .tFalse)
  -- Mixed qualifications are not a license to pick a favorable representative.
  let some hull := candidates.foldl (fun acc a => joinApproxInt acc (some a.claim.interval)) none
    | throw "empty claim range"
  let claim ← Relation.Bounds.allocatable hull
  -- An underlying entitlement can survive uncertainty about the amount.
  let agreed := base.shared.filterMap fun a => do
    guard (!group.uncertain && (a.bound.rule != base.amountId || certain))
    let members ← rows.mapM fun other => other.shared.find? fun b =>
      b.bound.rule == a.bound.rule && b.bound.effects == a.bound.effects
    return {a with support := fun key => members.flatMap (·.support key)}
  let active := rows.flatMap (·.ordinary) ++ agreed
  let support := agreed.map fun a => (a.bound.rule,toJson (a.records none))
  let info := Json.mkObj [("sharedSupport",.mkObj support),
    ("id",.str first.id), ("scope",.str first.scope), ("members",toJson (group.members.map (·.id))),
    ("groupingCertain",.bool (!group.uncertain)), ("observedTotal",toJson group.total),
    ("eligible",.str (if certain then "true" else if excluded then "false" else "unknown"))]
  return ⟨⟨first.id,first.scope,certain,claim,base.limit⟩,active,info,rows.map (·.record)⟩

private structure Scheme where
  cap : AggregateCap
  plan : Option Grouping
  sharedIds : List String

/-- Each relation supplies a single scope. Two independently named amounts
    may share a producer or entitlement only in one binding context. -/
private def schemes (rules : List StatutoryRule) (scope : String) (caps : List AggregateCap) :
    Except String (List Scheme) := do
  let mut result : List Scheme := []
  for cap in caps do
    if cap.scopeRole != scope then throw "incompatible aggregate scopes"
    let producers := rules.filter fun r => (r.outputs.lookup cap.amountKey).isSome
    let [plan] := (producers.map (·.grouping)).eraseDups | throw "missing or inconsistent grouping scheme"
    let sharedIds := producers.map (·.id) ++ cap.entitlementId.toList
    if result.any (fun s => s.plan != plan && s.sharedIds.any sharedIds.contains) then
      throw "incompatible grouping for shared entitlement"
    result := result ++ [⟨cap,plan,sharedIds⟩]
  return result

def distributionWith {laws} (catalog : Catalog laws) (rows : List RelationRow)
    (openWorld : Bool) : Except String Json := do
  let caps := laws.flatMap (·.aggregateCaps)
  let some first := caps.head? | throw "missing aggregate scheme"
  let rules := catalog.rules
  let plans ← schemes rules first.scopeRole caps
  let names := catalog.observations
  let multiple := caps.length > 1
  checkRelationRoles (rules.flatMap StatutoryRule.boundRoles) (plans.filterMap (·.plan))
    first.scopeRole rows
  for row in rows do
    -- Grouping projects each input to the visible record.
    names.checkRecord row.input
  let mut active : List SupportedRule := []
  let mut records := []
  let mut groups : List Json := []
  let mut results : List Json := []
  for s in plans do
    let schemeRows := rows.map fun row => { row with
      unresolved := row.unresolved.filter fun k => s.plan.any (·.groupRole == k) }
    let units ← claimGroups s.plan schemeRows openWorld
    let parts ← units.mapM (participant catalog s.cap (s.cap.amountKey == first.amountKey) s.plan units)
    let shares ← allocate (parts.map (·.participant)) openWorld
    let tag := fun (j : Json) => if multiple then j.setObjVal! "amount" (.str s.cap.amountKey) else j
    groups := groups ++ parts.map (fun p => tag p.group)
    records := records ++ parts.flatMap (·.records)
    results := results ++ shares.map fun a =>
      tag (Json.mkObj [("id",.str a.id),("lo",toJson a.lo),("hi",toJson a.hi)])
    let current := parts.flatMap (·.active)
    active := if active.isEmpty then current else current.foldl addSupport active
  let bound := active.map (·.bound)
  let effects := bound.flatMap BoundRule.expand
  let describe := fun (a : BoundEffect) => do
    let some source := active.find? (fun b =>
      b.bound.relation == a.origin.relation && b.bound.rule == a.origin.rule)
      | throw "missing bound support"
    let detail := match a.conclusion with
      | .position p => ("effect",position p)
      | k@(.finding ..) => ("finding",judgment k)
      | k => ("validity",judgment k)
    let context := Json.mkObj [("kind",.str (if source.shared then "group" else "individual")),
      ("records",toJson (source.records (some a.conclusion)))]
    return Json.mkObj [("relation",.str a.origin.relation), ("rule",.str a.origin.rule),
      ("support",context),detail]
  let positions := effects.filter fun a => match a.conclusion with | .position .. => true | _ => false
  let validities := effects.filter fun a => match a.conclusion with | .validity .. => true | _ => false
  let findings := effects.filter fun a => match a.conclusion with | .finding .. => true | _ => false
  let conflicts ← (conflictingPairs effects).mapM fun (a,b) => do pure [← describe a,← describe b]
  let excess := (laws.flatMap (·.mutexes)).flatMap (·.excess bound)
  let amounts := if multiple then ("amounts",toJson (caps.map (·.amountKey)))
    else ("amount",.str first.amountKey)
  let contexts := rows.map fun row =>
    let slots := (records.filter (·.1 == row.id)).flatMap Prod.snd
    Json.mkObj [("id",.str row.id),("proofSlotIds",toJson slots.eraseDups)]
  return .mkObj [("scopeRole",.str first.scopeRole),("openWorld",toJson openWorld),
    ("groups",toJson groups), ("relationSupport",toJson contexts),
    ("boundEffects",toJson (← positions.mapM describe)),
    ("boundFindings",toJson (← findings.mapM describe)), ("boundValidities",toJson (← validities.mapM describe)),
    ("conflicts",toJson conflicts),
    ("mutexViolations",toJson excess), amounts, ("allocations",toJson results)]

def distribution (laws : List StatutePackage) (rows : List RelationRow)
    (openWorld : Bool) : Except String Json := do
  distributionWith (← prepareCatalog laws) rows openWorld

end LexKernel.Application
