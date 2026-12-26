import LexKernel.Semantics.Premises

/-! Tests for required positive paths and label scope. -/
namespace LexKernel.RequiredPremiseTests

private def grant : ConditionExpr := .supportedBy "act" (.institution "grant" [])
private def needsGrant := ConditionExpr.requiresPositive fun
  | .supportedBy "act" (.institution "grant" []) => true
  | _ => false

private def sameConclusion : ConditionExpr := .judgment (.institution "grant" [])
private def other : ConditionExpr := .fact "other" "다른 사실"

#guard needsGrant (.both grant other)
#guard needsGrant (.clause "ref" grant)
#guard needsGrant (.either (.both grant other) (.clause "ref" grant))
#guard needsGrant (.guarded ["k"] grant (.both other grant))
#guard !(needsGrant (.either grant sameConclusion))
#guard !(needsGrant (.guarded ["k"] sameConclusion grant))
#guard !(needsGrant (.neg grant))
#guard !(needsGrant (.neg (.neg grant)))

-- A matching name can also be used under an exception. That ambiguity
-- defeats the reference even when the branch itself is mandatory.
private def r : StatutoryRule where
  id := "read"
  title := "test"
  source := ⟨"source","1",⟨2026,1,1⟩,none,"hash"⟩
  pre := .clause "ref" grant
  proponent := "P"
  primary := .institution "dependent" []

#guard r.uniqueClause "ref"
#guard !({ r with exc := some (.neg (.clause "ref" other)) } : StatutoryRule).uniqueClause "ref"

end LexKernel.RequiredPremiseTests
