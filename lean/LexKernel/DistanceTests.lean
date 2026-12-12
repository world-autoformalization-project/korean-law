import LexKernel.Semantics.Reachability

namespace LexKernel.Reachability.DistanceTests
open Grounding

-- Several routes to 4, including a longer one appearing first in the input.
private def graph := [(1,2),(2,3),(3,4),(4,1),(1,5),(5,4)]
example : Walk graph [1] 4 2 ∧ ∀ m, Walk graph [1] 4 m → 2 ≤ m :=
  (distances_iff graph 1 4 2).mp (by decide)
example : Walk graph [1] 1 3 ∧ ∀ m, Walk graph [1] 1 m → 3 ≤ m :=
  (distances_iff graph 1 1 3).mp (by decide)

-- Via 3 the legs are (2,1), via 5 they are (1,2). Both have sum 3.
private def tie := [(0,2),(2,3),(1,3),(0,5),(1,4),(4,5)]
example : Shared tie 0 1 (1,2) ∧ ∀ p, Shared tie 0 1 p → Earlier (1,2) p :=
  (nearest_iff tie 0 1 (1,2)).mp (by native_decide)
example : nearest (distances tie.reverse 0) (distances tie.reverse 1) = some (1,2) := by native_decide

private abbrev Party := Entity .party
private def x : Party := ⟨"x"⟩
private def y : Party := ⟨"y"⟩
private def z : Party := ⟨"z"⟩
private def a : Party := ⟨"a"⟩
private def b : Party := ⟨"b"⟩

-- Resolving one edge still leaves another undecided.
private def data (flag : Truth3) : Relation (Party × Party) where
  rows := [(x,z),(y,z),(x,a),(y,b)]
  membership e := if e.2 == a then flag else if e.2 == b then .tUnknown else .tTrue

private theorem refines : Refines (data .tUnknown) (data .tTrue) := by
  constructor
  · intro e he
    by_cases ha : e.2 = a <;> by_cases hb : e.2 = b <;> simp [edges,data,ha,hb] at he ⊢ <;>
      first | assumption | exact he.1
  · exact fun _ => rfl
  · intro _ e he
    by_cases ha : e.2 = a <;> by_cases hb : e.2 = b <;> simp [edges,data,ha,hb] at he ⊢ <;>
      first | assumption | exact he.1

private def answer : Result := ⟨.tFalse,.tFalse,.tTrue,none,none,some (1,1)⟩

private theorem initial : (Query.mk x y (data .tUnknown)).evaluate = .ok answer := by
  have h : (Query.mk x y (data .tUnknown)).evaluate.toOption = some answer := by native_decide
  cases he : (Query.mk x y (data .tUnknown)).evaluate <;> simp [he,Except.toOption] at h ⊢
  exact h

example {result : Result} (run : (Query.mk x y (data .tTrue)).evaluate = .ok result) :
    result.commonLegs = some (1,1) := (Query.refinement initial run refines).2.2 _ rfl

-- Matching upper and lower distances only constrain completions of a
-- closed graph. An open graph could gain the missing direct edge.
private def chain (ow : Bool) : Query .party :=
  ⟨x,y,{rows := [(x,z),(z,y)],openWorld := ow}⟩
#guard ((chain false).evaluate.toOption.bind Result.forwardDistance) == some 2
#guard ((chain true).evaluate.toOption.bind Result.forwardDistance).isNone

end LexKernel.Reachability.DistanceTests
