import LexKernel.Laws.Statutes.HousingLease.Concepts

namespace LexKernel.Laws.Statutes.HousingLease

def termination : TransitionSpec where
  power := "RULE-HL-6_2-NOTICE"
  actor := Concepts.tenant.role
  recipient := Concepts.landlord.role
  objectId := Concepts.house.role
  jurisdiction := "KR"
  act := "notify_lease_termination"
  exercise := "tenantSentTerminationNotice"
  event := "terminationNoticeReceiptDate"
  afterMonths := 3
  observed := "leaseEnded"

def terminatedLease : Judgment :=
  Concepts.renewedLeaseTerminated.template

def endedLease : ConditionExpr :=
  let direct := 사실 "leaseEnded" "임대차기간 만료·종료"
  .guarded [termination.event] (direct 또는 판단 terminatedLease) direct

end LexKernel.Laws.Statutes.HousingLease
