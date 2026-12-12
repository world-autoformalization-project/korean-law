import LexKernel.Semantics.InputSchema

/-! One declaration of where an observation may enter a statutory program.
    The vocabulary describes channels, not the truth of their contents. -/

namespace LexKernel

def ConditionExpr.leaves : ConditionExpr → List ConditionExpr
  | .both a b | .either a b | .guarded _ a b => a.leaves ++ b.leaves
  | .neg a => a.leaves
  | .clause k a => .clause k a :: a.leaves
  | a => [a]

def StatutoryRule.leaves (r : StatutoryRule) :=
  r.pre.leaves ++ (r.exc.map ConditionExpr.leaves).getD []

def ConditionExpr.guardKeys : ConditionExpr → List String
  | .both a b | .either a b => a.guardKeys ++ b.guardKeys
  | .guarded ks a b => ks ++ a.guardKeys ++ b.guardKeys
  | .clause _ a | .neg a => a.guardKeys
  | _ => []

/-- The absence test only observes the fact channel. A table lookup
    reads both a textual selector and a legal date. -/
private inductive Auxiliary
  | presence (key : String)
  | table (selector anchor : String)

private def ValueExpr.auxiliary : {u : Dimension} → ValueExpr u → List Auxiliary
  | _, .add a b | _, .least a b | _, .greatest a b | _, .applyRate a b =>
    a.auxiliary ++ b.auxiliary
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => a.auxiliary
  | _, .ifAbsent k a b => .presence k :: (a.auxiliary ++ b.auxiliary)
  | _, .lookup _ _ k event => [.table k event]
  | _, _ => []

private def StatutoryRule.dates (r : StatutoryRule) : List String :=
  let transition := r.transition.map (fun t => [t.event])
  let effect := r.scopedEffect.map (fun e => [e.beginsEvent,e.occursEvent])
  let accrual := (r.obligation.bind (·.accrual)).map fun a =>
    a.trigger.event :: (a.alternative.map (fun t => [t.event,t.trigger.event])).getD []
  [r.anchor] ++ r.premiseDate.toList ++ r.effectiveUntil.toList ++ r.adaptedGrantEvent.toList ++
    (r.temporal.map (·.eventKeys)).getD [] ++ (r.grouping.map (·.uniformEvents)).getD [] ++
    transition.getD [] ++ effect.getD [] ++ accrual.getD []

structure ObservationKeys where
  flags : List String
  slots : List String
  quantities : List String
  selectors : List String
  rosters : List String
  events : List String
  otherFacts : List String
  guards : List String

namespace ObservationKeys

def ofRules (rules : List StatutoryRule) : ObservationKeys :=
  let leaves := rules.flatMap StatutoryRule.leaves
  let aux := (rules.flatMap (·.outputs)).flatMap (fun o => o.2.auxiliary) ++
    leaves.flatMap fun
      | .cmp _ a b => a.auxiliary ++ b.auxiliary
      | .absent k => [.presence k]
      | _ => []
  let flags := leaves.filterMap fun | .fact k .. => some k | _ => none
  let states := (rules.filterMap (·.transition)).flatMap (fun t => t.observed :: t.lawful.toList)
  let dates := rules.flatMap StatutoryRule.dates ++
    (leaves.flatMap fun | .temporal t => t.eventKeys | _ => []) ++
    (aux.filterMap fun | .table _ k => some k | _ => none)
  { flags := (flags ++ states).eraseDups
    slots := (leaves.filterMap fun | .slot s => some s.id | _ => none).eraseDups
    quantities := ((rules.flatMap StatutoryRule.inputs).map Prod.fst).eraseDups
    selectors := (aux.filterMap fun | .table k _ => some k | _ => none).eraseDups
    rosters := ((rules.filterMap (·.roster)).map (·.id)).eraseDups
    events := (dates.filter (· != "asOf")).eraseDups
    otherFacts := ((aux.filterMap fun | .presence k => some k | _ => none) ++
      (rules.filterMap (·.grouping)).flatMap (fun g => g.sumKey :: g.uniformFacts)).eraseDups
    guards := (rules.flatMap (fun r => r.pre.guardKeys ++ (r.exc.map (·.guardKeys)).getD [])).eraseDups }

def facts (v : ObservationKeys) := v.flags ++ v.quantities ++ v.selectors ++ v.otherFacts

/-- Fact presence tests may share a key with the fact they inspect. -/
def check (v : ObservationKeys) : Except String Unit := do
  let mut used := ["asOf"]
  for names in [v.events,v.slots,v.rosters,v.flags,v.quantities,v.selectors] do
    for k in names do
      if isBlankString k || used.contains k then throw ("conflicting observation channels: " ++ k)
    used := names ++ used
  for k in v.otherFacts do
    if isBlankString k || k == "asOf" || v.events.contains k || v.slots.contains k || v.rosters.contains k then
      throw ("expected a fact channel: " ++ k)
  let channels := v.facts ++ v.events ++ v.slots
  for key in v.guards do
    unless channels.contains key do throw ("undeclared guard observation: " ++ key)

/-- A guard checks presence, so a malformed observation must not count as
    a detail. Even a withheld value cannot reserve a different channel. -/
def checkGuards (v : ObservationKeys) (c : Case) : Except String Unit := do
  for key in v.guards do
    let event := v.events.contains key
    let slot := v.slots.contains key
    if (!event && ((c.timeline.event key).isSome || (c.recorded key).isSome)) ||
        (!slot && (c.slot key).isSome) ||
        ((event || slot) && (c.fact key).isSome) ||
        (event && ((c.disclosed key).isSome || (c.evidenceFrom key).isSome)) then
      throw ("misplaced guard observation: " ++ key)

end ObservationKeys

/-- A generated value is available exclusively through its typed port.
    Neither its presence, timing nor an alias can be used as a further input. -/
def StatutoryRule.indirectRead (r : StatutoryRule) (reserved : String → Bool) : Bool :=
  let v := ObservationKeys.ofRules [r]
  [v.slots,v.selectors,v.rosters,v.events,v.otherFacts,v.guards].any (·.any reserved) ||
    r.transition.any (fun s => [s.exercise,s.observed].any reserved || s.lawful.any reserved)

def ConditionExpr.invalidPort (leaf : ConditionExpr) (reserved : String → Bool)
    (allowed : List String) : Bool :=
  match leaf with
  | .fact k _ std bearer role fallback =>
    reserved k && (!allowed.contains k || std.isSome || bearer.isSome || role.isSome || fallback != .leaveOpen)
  | _ => false

end LexKernel
