import LexKernel.Semantics.Selection
import LexKernel.Semantics.Compile
import LexKernel.Semantics.Inquiries

namespace LexKernel.InputSchemaTests

private def standard (s : ProofStandard) : Slot := ⟨"s","label","A",s⟩
private def high := standard .highProbability
private def low := standard .primaFacie

#guard (checkSlotSchema [low,high]).toOption.isNone
#guard (checkSlotSchema [high,low]).toOption.isNone
#guard (checkSlotSchema [low,low]).toOption.isSome
#guard (checkSlotSchema [high,.proof {high with bearer := "B"}]).toOption.isNone

#guard (checkSlotSchema [high,.proof {high with label := "other question"}]).toOption.isNone
#guard (checkSlotSchema [high,.proof {high with id := "another scope"}]).toOption.isSome

private def overdue := ConditionExpr.fact "arrears" "unpaid at expiry"
private def past := ConditionExpr.fact "arrears" "ever overdue"
#guard (checkObservationSchema [overdue,past] []).toOption.isNone
#guard (checkObservationSchema [past,overdue] []).toOption.isNone
#guard (checkObservationSchema [overdue,.fact "other" "unpaid at expiry"] []).toOption.isSome
#guard (checkObservationSchema [overdue,.fact "arrears" "unpaid at expiry" (some .primaFacie)] []).toOption.isSome
#guard (checkObservationSchema [.fact "s" "label",.slot high] []).toOption.isNone
#guard (checkObservationSchema [.slot high] [("s",.won)]).toOption.isNone

private def first : StatutoryRule where
  id := "first"
  title := "first inquiry"
  source := ⟨"source","article",⟨2026,1,1⟩,none,"hash"⟩
  proponent := "applicant"
  pre := overdue
  primary := .institution "expired" ["contract"]
private def second : StatutoryRule := {first with
  id := "second", proponent := "reviewer"
  pre := .both overdue (.supportedBy first.id first.primary)
  primary := .institution "review" ["contract"]}

#guard second.readsProofReport [first] "arrears" "applicant"
#guard !second.readsProofReport [] "arrears" "applicant"
#guard !second.readsProofReport [first] "other" "applicant"
#guard !second.readsProofReport [first] "arrears" "stranger"
#guard !second.readsProofReport [{first with primary := second.primary}] "arrears" "applicant"
#guard !second.readsProofReport [{first with id := "unrelated"}] "arrears" "applicant"

-- An exercise makes the expired reader relevant, but cannot reactivate
-- its proponent for a different reader at the record date.
private def exercise : Date := ⟨2026,2,1⟩
private def expires : Date := ⟨2026,3,1⟩
private def closing : Date := ⟨2026,4,1⟩
private def oldReader := {first with
  source := {first.source with endDate := some expires}
  pre := .fact "arrears" "unpaid at expiry" none none none .fromRecord}
private def historicalPower := {oldReader with primary := .position (.power "applicant" "reviewer" {id := "file"})}
private def exercised := {second with
  anchor := "filing", exerciseAt := some "filing", pre := .supportedBy historicalPower.id historicalPower.primary}
private def submission (asOf : Date) (who : String) (filed := true) : Case where
  timeline := ⟨asOf,fun k => if k == "filing" && filed then some exercise else none⟩
  fact := fun k => if k == "arrears" then some (.evidence (.unproven who .highProbability)) else none
  slot _ := none
private def received (c : Case) (rs := [historicalPower,exercised]) :=
  let m : StatutePackage := {lawPath := "time",title := "time",statuteId := "time",rules := rs}
  (buildProgram [m] c).toOption.isSome

#guard received (submission exercise "applicant")
#guard received (submission closing "applicant")
#guard !received (submission exercise "intruder")
#guard !received (submission closing "intruder")
#guard received (submission closing "intruder" false)
#guard received {submission closing "intruder" with
  evidenceFrom := fun k => if k == "arrears" then some expires else none}
#guard !received {submission closing "intruder" with
  disclosed := fun k => if k == "arrears" then some expires else none}
#guard received {submission closing "intruder" with
  disclosed := fun k => if k == "arrears" then some closing.next else none}
#guard received (submission exercise "applicant") [oldReader,second]
#guard !received (submission closing "applicant") [oldReader,second]
#guard received (submission closing "$opponent") [oldReader,second]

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

private def context : InputConstraint := .assessmentContext "scope" "review"
private def scope := ConditionExpr.slot (Slot.legal "scope" "applies")
private def issue := ConditionExpr.fact "review" "review requested"
#guard (ObservationKeys.checkReservedUses [scope,issue] [context] []).toOption.isSome
#guard (ObservationKeys.checkReservedUses [issue] [context] []).toOption.isNone
#guard (ObservationKeys.checkReservedUses [scope] [context] []).toOption.isNone

private def submitted (flag : Fact) (value : Bool) :=
  let c := {record "review" flag with
    assessment := fun k => if k == "scope" then some ⟨value,"law","reason"⟩ else none}
  (inputDiagnostics [{migration with inputs := [context]}] c).toOption.isSome
#guard submitted (.flag true) true
#guard submitted (.flag true) false
#guard !submitted (.flag false) false
#guard !submitted .absent true
#guard !submitted (.evidence (.proved .highProbability)) true

#guard (ObservationKeys.checkReservedUses [scope,issue] [context,context] []).toOption.isNone

private def hearings := [{migration with inputs := [context,.assessmentContext "exception" "review",
    .assessmentContext "foreign" "appeal"]}]
private def ask (q : Inquiry.Request) :=
  ((record "observation" (.flag false)).withInquiries (Inquiry.groups hearings) q).toOption.map fun c =>
    ((Inquiry.groups hearings).map (·.selected c), c.hasSlot "scope", c.fact "observation")
#guard ask (.only ["scope"]) == some ([true,false],false,some (.flag false))
#guard ask (.only ["scope","exception"]) == ask (.only ["exception"])
#guard ask .all == some ([true,true],false,some (.flag false))
#guard ask (.only ["scope","scope"]) == none
#guard ask (.only ["review"]) == none
#guard ((record "review" (.flag false)).withInquiries (Inquiry.groups hearings) .all).toOption.isNone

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

private def onDate : ConditionExpr := .temporal (.dayLE (.event "instant") .asOf)
private def active : ConditionExpr := .fact "valid" "agreement is active"
private def observedDate : ConditionExpr := .guarded ["instant"] onDate active
private def amount : ConditionExpr := .cmp (u := .won) .ge (.input "n") (.const 0)
private def selector : ConditionExpr :=
  .cmp (u := .won) .le (.lookup "caps" "amount" "district" "instant") (.const 100)
#guard allowed observedDate
#guard !allowed (.guarded ["untyped"] onDate active)
#guard !allowed (.both onDate (.fact "instant" "instant"))
#guard !allowed (.both onDate (.slot (.proof ⟨"instant","instant","A",.highProbability⟩)))
#guard !allowed (.both onDate (.cmp (u := .won) .ge (.input "instant") (.const 0)))
#guard !allowed (.both onDate (.absent "instant"))
#guard !allowed (.both selector (.fact "district" "yes"))
#guard !allowed (.both selector (.fact "instant" "yes"))
#guard !allowed (.both amount (.slot (.proof ⟨"n","n","A",.highProbability⟩)))
#guard !allowed (.fact "asOf" "today")
#guard !allowed (.guarded ["asOf"] onDate active)

private def build (c : Case) := buildProgram [{migration with rules := [allocationRule observedDate]}] c
private def plain := record "valid" (.flag true)
#guard (build plain).toOption.isSome
#guard (build (record "instant" (.flag true))).toOption.isNone
#guard (build {plain with slot := fun k => if k == "instant" then some (.proved .primaFacie)
    else none}).toOption.isNone
#guard (build {plain with timeline := ⟨⟨2026,1,1⟩,fun k =>
    if k == "instant" then some ⟨2026,1,1⟩ else none⟩}).toOption.isSome

end LexKernel.InputSchemaTests
