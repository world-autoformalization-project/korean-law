import LexKernel.Semantics.Transitions
import LexKernel.Semantics.FiniteRelation

namespace LexKernel
open Semantics

/-- Small exact decision trees only. Never label a truncated search "irrelevant". -/
inductive Impact where
  | leaf (result : Truth3)
  | branch (id : String) (yes no : Impact)
  deriving DecidableEq

def Impact.critical : Impact → List String
  | .leaf _ => []
  | .branch k a b => (k :: a.critical ++ b.critical).eraseDups

/-- Every completion supplies all open slots. Guard selection can therefore
    use their presence once, before searching any of the assignments. -/
private def explore (p : Program) (compiled : CoreProgram) (layer : EvalLayer)
    (c : Case) (i : Nat) (slots : List String) : Impact :=
  match slots with
  | [] =>
    let actual := if p.editions.any (fun r => r.obligation.any (·.accrual.isSome)) || p.rules.any (fun r => r.premiseDate.isSome || r.transition.any (fun s => (c.timeline.event s.event).isSome ||
      (c.recorded s.event).isSome)) then p.historyLayer c layer else compiled
    .leaf ((refEvalProgram actual (p.environment c) layer).ruleTruth i)
  | k :: rest =>
    let set := fun e => { c with slot := fun key => if key == k then some e else c.slot key }
    let a := explore p compiled layer (set (.proved .beyondReasonableDoubt)) i rest
    let b := explore p compiled layer (set (.disproved .beyondReasonableDoubt)) i rest
    if a == b then a else .branch k a b

def Program.slotDeclarations (p : Program) : List Slot :=
  ((if p.editions.isEmpty then p.rules else p.editions).flatMap StatutoryRule.leaves).filterMap fun
    | .slot s => some s
    | _ => none

def Program.openSlots (p : Program) (c : Case) : List String :=
  (p.slotDeclarations.filterMap fun s =>
    if ((c.slot s.id).map (·.resolvesTo3Opt (some s.standard))).getD .tUnknown == .tUnknown
    then some s.id else none).eraseDups

private def prepareSearch (p : Program) (c : Case) (i : Nat) (slots : List String) :=
  let layer := if c.procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative
  let value := fun k => if slots.contains k then some (.proved .beyondReasonableDoubt) else c.slot k
  let supplied := { c with slot := value }
  let (compiled,prior) := p.historyTrace supplied layer
  let deps := slotDependencies compiled compiled.graph i ++ (prior i).slots
  (compiled,layer,supplied,slots.filter deps.contains)

def Program.sensitivity (p : Program) (c : Case) (i : Nat) (slots : List String) : Impact :=
  let (compiled,layer,supplied,keys) := prepareSearch p c i slots
  explore p compiled layer supplied i keys

def Program.analyze (p : Program) (c : Case) (i : Nat) : Except String Impact := do
  let (compiled,layer,supplied,keys) := prepareSearch p c i (p.openSlots c)
  if keys.length > 12 then throw s!"search limit: {keys.length} reachable open slots"
  return explore p compiled layer supplied i keys

structure Participant where
  id : String
  scope : String
  must : Bool
  claim : ApproxInt
  cap : ApproxInt

structure Allocation where
  id : String
  lo : Nat
  hi : Option Nat

/-- Only independently established amounts enter the lower bound. -/
def allocate (entries : List Participant) (openWorld : Bool) : Except String (List Allocation) := do
  if (entries.map (·.id)).eraseDups.length != entries.length then throw "duplicate participant"
  entries.mapM fun e => do
    if e.scope.isEmpty then throw "missing shared scope"
    let group := entries.filter (·.scope == e.scope)
    let others : Relation Participant := {
      rows := group.filter (·.id != e.id)
      membership := fun a => if a.must then .tTrue else .tUnknown
      openWorld := openWorld }
    if group.any (·.cap != e.cap) then throw "inconsistent aggregate caps"
    let weight := fun (o : Participant) => Relation.Bounds.ofInterval o.claim
    let bounds := others.share weight (if e.must then .tTrue else .tUnknown)
      (weight e) (.ofInterval e.cap)
    return ⟨e.id,bounds.lo,bounds.hi⟩

end LexKernel
