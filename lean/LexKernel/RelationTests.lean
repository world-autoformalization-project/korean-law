import LexKernel.Semantics.Allocation

/-! Synthetic examples of independent domains. These numbers do not encode
    positive law. Both examples use the same typed relational operators. -/
namespace LexKernel.RelationTests

private structure Heir where
  estate : Nat
  shares : Nat
  entitled : Truth3

private def estate (other : Truth3) (incomplete : Bool) : Relation Heir :=
  { rows := [⟨1,1,other⟩,⟨2,5,.tTrue⟩], membership := (·.entitled), openWorld := incomplete }

/-- The known heir has two weight units. Multiplying each weight by the
    distributable amount turns pure weights into claims for pro-rata division. -/
private def inheritance (other : Truth3) (incomplete : Bool) : Relation.Bounds :=
  let competitors := (estate other incomplete).filter (fun a =>
    if a.estate == 1 then .tTrue else .tFalse)
  competitors.share (fun a => .exact (a.shares * 120)) .tTrue (.exact 240) (.exact 120)

theorem inheritance_refinements :
    inheritance .tUnknown false = ⟨80,some 120⟩ ∧
    inheritance .tTrue false = .exact 80 ∧
    inheritance .tFalse false = .exact 120 ∧
    inheritance .tTrue true = ⟨0,some 80⟩ := by decide

private structure Seat where
  assembly : Nat
  weight : Nat
  occupied : Truth3
  present : Truth3

private def meetings (status : Truth3) : Relation Seat :=
  { rows := [⟨1,3,.tTrue,.tTrue⟩,⟨1,2,status,.tTrue⟩,
      ⟨1,6,.tFalse,.tFalse⟩,⟨2,9,.tTrue,.tTrue⟩]
    membership := (·.occupied) }

private def votes (s : Truth3) :=
  ((meetings s).groupBy (·.assembly)).map fun (id,body) =>
    (id,body.quorum (·.present) (·.weight) 5)

theorem vacancies_and_uncertain_seats :
    votes .tFalse = [(1,.tFalse),(2,.tTrue)] ∧
    votes .tUnknown = [(1,.tUnknown),(2,.tTrue)] ∧
    votes .tTrue = [(1,.tTrue),(2,.tTrue)] := by decide

theorem quantified_membership :
    (meetings .tUnknown).forAll (·.present) = .tTrue ∧
    (meetings .tFalse).existsWhere (fun a => k3Not a.present) = .tFalse ∧
    {meetings .tFalse with openWorld := true}.forAll (·.present) = .tUnknown ∧
    {meetings .tFalse with openWorld := true}.existsWhere (·.present) = .tTrue := by decide

end LexKernel.RelationTests

namespace LexKernel.AllocationRangeTests
open Relation

#guard (Bounds.ofInterval (.exact (-1))).isNone
#guard (Bounds.ofInterval ⟨some 20,some 10⟩).isNone
#guard (Bounds.ofInterval ⟨some (-20),some 10⟩) == some ⟨0,some 10⟩
#guard (Bounds.ofInterval .top) == some ⟨0,none⟩
#guard (Bounds.ofInterval ⟨some 10,none⟩) == some ⟨10,none⟩
private def item : Participant := ⟨"one","scope",true,.exact 7,.exact 6⟩
#guard ((allocate [item] false).toOption.bind (·.head?)).any (fun a => a.toBounds == .exact 6)
#guard (allocate [{item with cap := ⟨10,some 2⟩}] true).toOption.isNone
#guard (allocate [{item with claim := ⟨9,some 1⟩}] false).toOption.isNone
#guard (allocate [{item with id := " "}] false).toOption.isNone

end LexKernel.AllocationRangeTests
