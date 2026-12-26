import LexKernel.NormativeIR.PathQuery
import LexKernel.NormativeIR.Grounding
import LexKernel.Semantics.FiniteRelation

/-! Typed endpoints and a finite observed relation. Reachability and endpoint binding are evaluated separately. -/
namespace LexKernel.Reachability
open Grounding

/-- A typed comparison of two roots in a directed acyclic relation. -/
structure Query (k : Kind) where
  source : Entity k
  target : Entity k
  relation : Relation (Entity k × Entity k)

/-- A graph snapshot retains its own date during historical replay. -/
structure Snapshot where
  observed : Date
  projection : Projection
  query : Query .party

structure Result where
  forward : Truth3
  reverse : Truth3
  common : Truth3
  forwardDistance : Option Nat
  reverseDistance : Option Nat
  commonLegs : Option (Nat × Nat)
  deriving Repr, DecidableEq

end LexKernel.Reachability
