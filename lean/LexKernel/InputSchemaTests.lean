import LexKernel.Semantics.Compile

namespace LexKernel.InputSchemaTests

private def standard (s : ProofStandard) : Slot := ⟨"s","label","A",s⟩
private def high := standard .highProbability
private def low := standard .primaFacie

#guard (checkSlotSchema [low,high]).toOption.isNone
#guard (checkSlotSchema [high,low]).toOption.isNone
#guard (checkSlotSchema [low,low]).toOption.isSome
#guard (checkSlotSchema [high,{high with bearer := "B"}]).toOption.isNone

#guard (checkSlotSchema [high,{high with label := "other question"}]).toOption.isNone
#guard (checkSlotSchema [high,{high with id := "another scope"}]).toOption.isSome

private def overdue := ConditionExpr.fact "arrears" "unpaid at expiry"
private def past := ConditionExpr.fact "arrears" "ever overdue"
#guard (checkObservationSchema [overdue,past] []).toOption.isNone
#guard (checkObservationSchema [past,overdue] []).toOption.isNone
#guard (checkObservationSchema [overdue,.fact "other" "unpaid at expiry"] []).toOption.isSome
#guard (checkObservationSchema [overdue,.fact "arrears" "unpaid at expiry" (some .primaFacie)] []).toOption.isSome
#guard (checkObservationSchema [.fact "s" "label",.slot high] []).toOption.isNone
#guard (checkObservationSchema [.slot high] [("s",.won)]).toOption.isNone

private def guarded : ConditionExpr := .guarded ["detail"]
  (.cmp (u := .won) .le (.input "key") (.const 20))
  (.cmp (u := .months) .le (.input "key") (.const 2))

#guard (checkDimensions guarded.inputs).toOption.isNone
#guard (checkDimensions guarded.inputs.reverse).toOption.isNone
#guard (checkDimensions [("amount",.won),("term",.months)]).toOption.isSome
#guard (checkDimensions (ValueExpr.applyRate (.input "key") (.input "key")).inputs).toOption.isNone

example : allowInterpretiveOp .literalOnly .literal .disadvantageous = true := rfl
example : allowInterpretiveOp .literalOnly .analogy .disadvantageous = false := rfl

private def migration : StatutePackage := {
  lawPath := "test", title := "test", statuteId := "test", rules := []
  inputs := [.retired "previous" ["first","second"]] }

private def record (key : String) (f : Fact) : Case where
  timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩
  fact k := if k == key then some f else none
  slot _ := none

#guard (inputDiagnostics [migration] (record "previous" (.flag false))).toOption.isNone
#guard (inputDiagnostics [migration] (record "previous" .absent)).toOption.isNone
#guard (inputDiagnostics [migration] (record "first" (.flag true))).toOption == some []

private def unproved : EpistemicStatus String := .unproven "$opponent" .highProbability
private def weak : EpistemicStatus String := .disproved .primaFacie
private def read (policy : FactFallback) (e : EpistemicStatus String)
    (n := false) : Truth3 := policy.assess e (some .highProbability) none none "A" n

#guard read .leaveOpen unproved == .tUnknown
#guard read .leaveOpen unproved true == .tUnknown
#guard read .fromRecord unproved == .tTrue
#guard read .fromRecord unproved true == .tFalse
#guard read .fromRecord (.unproven "$proponent" .highProbability) == .tFalse
#guard read .leaveOpen weak == .tUnknown
#guard read .fromRecord weak == .tUnknown
#guard read .leaveOpen (.disproved .highProbability) == .tFalse
#guard read .leaveOpen (.proved .highProbability) == .tTrue

private def allocationRule (pre : ConditionExpr) : StatutoryRule where
  id := "allocation"
  title := "Evidence"
  source := ⟨"A","1",⟨2026,1,1⟩,none,"hash"⟩
  proponent := "A"
  pre := pre
  primary := .institution "result" []

private def allowed (f : ConditionExpr) := (checkedRules
    [{migration with rules := [allocationRule f]}]).toOption.isSome

#guard allowed (.fact "x" "x" none none none .fromRecord)
#guard !allowed (.fact "x" "x" none (some "A") none .fromRecord)
#guard !allowed (.fact "x" "x" none none (some .constitutive) .fromRecord)

private def agreedKey := Judgment.institution "agreed" ["P"]
private def reference := ConditionExpr.judgment agreedKey
private def privatePath := ConditionExpr.supportedBy "source" agreedKey
private def agreement := {record "other" (.flag false) with stipulations := [(agreedKey,.tFalse)]}
#guard (ConditionExpr.both reference (.neg reference)).stipulationKeys.eraseDups == [agreedKey]
#guard privatePath.stipulationKeys.isEmpty
#guard Program.guardSelected agreement [] reference
#guard !(Program.guardSelected agreement [] privatePath)
#guard !(Program.guardSelected (record "other" (.flag true)) [] reference)

end LexKernel.InputSchemaTests
