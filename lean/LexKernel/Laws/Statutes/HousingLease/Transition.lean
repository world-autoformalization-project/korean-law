import LexKernel.Laws.Statutes.HousingLease.Scope
import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.HousingLease.Sources

namespace LexKernel.Laws.Statutes.HousingLease.Transition

/-- Date of formation or latest renewal of the term now approaching expiry. -/
def agreement := "leaseAgreementOrRenewalDate"
def demand := "renewalDemandDate"

private def since (s : Source) (d : DatePoint) : ConditionExpr :=
  .temporal (.dayLE (.fixed s.startDate) d)

private def yes := ConditionExpr.cmp (u := .scalar) .eq (.const 1) (.const 1)

def noticeReform : 규범 where
  id := "RULE-HL-ADD-17363-2"
  title := "계약 체결·갱신 시점에 따른 두 달 전 통지기한 적용"
  source := HL_ADD_17363_2
  category := .constitutive
  proponent := "tenant"
  closedHistory := true
  pre := since HL_ADD_17363_2 (.event agreement) 그리고
    .temporal (.dayLE (.event agreement) .asOf)
  primary := Concepts.revisedNoticePeriod.template
  interpretiveCommitments := [
    {phrase := "최초로 체결되거나 갱신된 임대차", choice := "만료를 앞둔 이번 계약의 체결일 또는 직전 갱신일을 적용례의 기준일로 확인함"
     rationale := "통지일이나 조회일만으로 시행 전 계약의 기간을 바꾸지 않음"}]

private def refusal := "landlordRefusedBefore17470"
private def replacement := "thirdPartyLeaseBefore17470"

def exclusion : 규범 where
  id := "RULE-HL-ADD-17470-2-2"
  title := "시행 전 갱신거절과 제3자 계약의 적용 제외"
  source := HL_ADD_17470_2_2
  category := .constitutive
  proponent := "landlord"
  pre := 사실 refusal "시행 전에 임대인이 해당 임대차의 갱신을 거절함" 그리고
    사실 replacement "시행 전에 같은 임대인이 해당 주택에 관하여 제3자와 임대차계약을 체결함"
  primary := Concepts.priorLeaseExcluded.template
  interpretiveCommitments := [
    {phrase := "시행 전에", choice := "두 사건이 각각 2020년 7월 31일 전에 있었는지 확인함"
     rationale := "거절 또는 제3자와의 계약 중 하나만으로는 적용을 배제하지 않음"}]

private def prior := ConditionExpr.neg (since HL_ADD_17470_2_1 (.event agreement))
private def continuing := 사실 "leaseContinuingAt17470" "시행 당시 이 임대차가 존속 중이었음"

private def continued := ConditionExpr.guarded ["leaseExpiryDate"]
  (since HL_ADD_17470_2_1 (.event "leaseExpiryDate") 그리고
   .guarded ["leaseContinuingAt17470"] continuing yes)
  continuing

def ongoing : 규범 where
  id := "RULE-HL-ADD-17470-2-1"
  title := "시행 당시 존속하던 임대차에 대한 갱신요구 및 차임 규정의 적용"
  source := HL_ADD_17470_2_1
  category := .constitutive
  proponent := "tenant"
  pre := prior 그리고 continued 그리고 .neg (판단 Concepts.priorLeaseExcluded.template)
  primary := Concepts.priorLeaseCovered.template
  references := [exclusion.id]
  interpretiveCommitments := [
    {phrase := "존속 중인 임대차", choice := "실제 존속 자료가 없을 때만 예정 만료일까지 존속을 가정하며 종전 계약에는 제2항도 확인함"
     rationale := "시행일에 계약이 존속하더라도 시행 전 요구를 신설 권능의 행사로 소급하지 않음"}]

/-- Undated summaries concern a lease in scope. Supplying transition facts
    requires the detailed test and cannot silently recover that assumption. -/
def amendmentApplies : ConditionExpr := Scope.applicable 그리고
  .guarded [agreement,refusal,replacement,"leaseContinuingAt17470"]
    ((since HL_ADD_17470_2_1 (.event agreement) 그리고 .temporal (.dayLE (.event agreement) .asOf)) 또는
      판단 Concepts.priorLeaseCovered.template)
    yes

private def summaryWindow (last : Nat) : ConditionExpr :=
  .cmp (u := .months) .ge (.input "monthsBeforeExpiry") (.const last) 그리고
  .cmp (u := .months) .le (.input "monthsBeforeExpiry") (.const 6)

def window (last : Nat) : ConditionExpr :=
  .guarded ["leaseExpiryDate",demand]
    (.temporal (.window "leaseExpiryDate" demand 6 last))
    (summaryWindow last)

def demandContext := amendmentApplies 그리고 ConditionExpr.guarded [agreement]
  (.guarded [demand] (.temporal (.onOrBefore agreement demand))
    (.guarded ["leaseExpiryDate"] (.temporal (.onOrBefore agreement "leaseExpiryDate")) yes)) yes

/-- The six-to-two-month core is shared by both periods. In the extra
    month only the prior edition suffices. -/
def applicableWindow (test : Nat → ConditionExpr) : ConditionExpr :=
  let beforeReform := ConditionExpr.neg (ConditionExpr.guarded [demand]
    (since HL_ADD_17363_2 (.event demand))
    (.guarded ["leaseExpiryDate"] (since HL_ADD_17363_2 (.event "leaseExpiryDate"))
      (since HL_ADD_17363_2 .asOf)))
  let legacy := beforeReform 또는 (.neg (since HL_ADD_17363_2 (.event agreement)) 그리고
    .neg (판단 Concepts.revisedNoticePeriod.template))
  test 2 또는 (legacy 그리고 test 1)

def demandWindow : ConditionExpr := applicableWindow window

/-- A separate observation needs a consistency check even if a date is
    missing. A month count cannot override a complete pair of dates. -/
def compatibleWindow : ConditionExpr :=
  let summary := ConditionExpr.guarded ["monthsBeforeExpiry"] (applicableWindow summaryWindow) yes
  .guarded [demand] (.guarded ["leaseExpiryDate"] demandWindow summary) summary

end LexKernel.Laws.Statutes.HousingLease.Transition
