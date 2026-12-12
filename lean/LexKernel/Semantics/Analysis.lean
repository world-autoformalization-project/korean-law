import LexKernel.Semantics.Compile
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

def Program.sensitivity (p : Program) (c : Case) (i : Nat) (slots : List String) : Impact :=
  match slots with
  | [] =>
    let layer := if c.procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative
    .leaf ((refEvalProgram (p.compile c layer) (p.environment c) layer).ruleTruth i)
  | k :: rest =>
    let set := fun e => { c with slot := fun key => if key == k then some e else c.slot key }
    let a := p.sensitivity (set (.proved .beyondReasonableDoubt)) i rest
    let b := p.sensitivity (set (.disproved .beyondReasonableDoubt)) i rest
    if a == b then a else .branch k a b

def Program.openSlots (p : Program) (c : Case) : List String :=
  ((p.rules.flatMap StatutoryRule.leaves).filterMap fun
    | .slot s =>
      if ((c.slot s.id).map (·.resolvesTo3Opt (some s.standard))).getD .tUnknown == .tUnknown
      then some s.id else none
    | _ => none).eraseDups

def Program.analyze (p : Program) (c : Case) (i : Nat) : Except String Impact := do
  let keys := p.openSlots c
  if keys.length > 12 then throw s!"search limit: {keys.length} open slots"
  return p.sensitivity c i keys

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
