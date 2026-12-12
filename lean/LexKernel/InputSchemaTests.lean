import LexKernel.Semantics.Compile

namespace LexKernel.InputSchemaTests

private def standard (s : ProofStandard) : Slot := ⟨"s","label","A",s⟩
private def high := standard .highProbability
private def low := standard .primaFacie

#guard (checkSlotSchema [low,high]).toOption.isNone
#guard (checkSlotSchema [high,low]).toOption.isNone
#guard (checkSlotSchema [low,low]).toOption.isSome
#guard (checkSlotSchema [high,{high with bearer := "B"}]).toOption.isNone

private def guarded : ConditionExpr := .guarded ["detail"]
  (.cmp (u := .won) .le (.input "key") (.const 20))
  (.cmp (u := .months) .le (.input "key") (.const 2))

#guard (checkDimensions guarded.inputs).toOption.isNone
#guard (checkDimensions guarded.inputs.reverse).toOption.isNone
#guard (checkDimensions [("amount",.won),("term",.months)]).toOption.isSome
#guard (checkDimensions (ValueExpr.applyRate (.input "key") (.input "key")).inputs).toOption.isNone

example : allowInterpretiveOp .literalOnly .literal .disadvantageous = true := rfl
example : allowInterpretiveOp .literalOnly .analogy .disadvantageous = false := rfl

end LexKernel.InputSchemaTests
