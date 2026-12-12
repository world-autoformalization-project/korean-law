import LexKernel.Semantics.Compile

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
    let others := group.filter (·.id != e.id)
    if group.any (·.cap != e.cap) then throw "inconsistent aggregate caps"
    let lo := ((others.filter (·.must)).map fun o => (o.claim.lo.getD 0).toNat).sum
    let hi := if openWorld then none else (others.mapM (fun (o : Participant) => o.claim.hi.map Int.toNat)).map List.sum
    let bounds := evalParticipantProRataBound e.must (e.claim.lo.getD 0).toNat
      (e.claim.hi.map Int.toNat) lo hi (e.cap.lo.getD 0).toNat (e.cap.hi.map Int.toNat)
    return ⟨e.id,bounds.1,bounds.2⟩

end LexKernel
