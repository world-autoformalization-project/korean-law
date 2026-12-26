import LexKernel.Semantics.FiniteRelation
import LexKernel.Semantics.ProRata

/-! Shared pro-rata allocation over a bounded or open population.
    Both composition and grouped applications use this implementation.
    Allocation never reads statutory programs, slots, or case histories. -/
namespace LexKernel
open Semantics

namespace Relation
variable {α : Type}

/-- The relation contains all other claimants in the same scope. -/
def share (others : Relation α) (weight : α → Bounds)
    (status : Truth3) (amount cap : Bounds) : Bounds :=
  let other := others.aggregate weight
  let own := amount.includeIf status
  let b := evalParticipantProRataBound (status == .tTrue) own.lo own.hi
    other.lo other.hi cap.lo cap.hi
  ⟨b.1,b.2⟩

theorem uncertain_no_guarantee (r : Relation α) (weight : α → Bounds) (a c : Bounds) :
    (r.share weight .tUnknown a c).lo = 0 := rfl

theorem open_no_guarantee (r : Relation α) (weight : α → Bounds) (a c : Bounds)
    (h : r.openWorld = true) :
    (r.share weight .tTrue a c).lo = 0 := by
  simp [share,evalParticipantProRataBound,open_upper r weight h]

end Relation

structure Participant where
  id : String
  scope : String
  must : Bool
  claim : ApproxInt
  cap : ApproxInt

structure Allocation extends Relation.Bounds where
  id : String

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
    return ⟨bounds,e.id⟩

end LexKernel
