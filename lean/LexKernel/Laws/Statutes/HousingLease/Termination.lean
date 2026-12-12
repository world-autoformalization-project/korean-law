import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.HousingLease

def termination : TransitionSpec where
  power := "RULE-HL-6_2-NOTICE"
  actor := "tenant"
  recipient := "landlord"
  objectId := "house"
  jurisdiction := "KR"
  act := "notify_lease_termination"
  exercise := "tenantSentTerminationNotice"
  event := "terminationNoticeReceiptDate"
  afterMonths := 3
  observed := "leaseEnded"

def terminatedLease : Judgment :=
  .institution "renewed_lease_terminated" [termination.actor,termination.recipient,termination.objectId]

def endedLease : ConditionExpr :=
  let direct := 사실 "leaseEnded" "임대차기간 만료·종료"
  .guarded [termination.event] (direct 또는 판단 terminatedLease) direct

end LexKernel.Laws.Statutes.HousingLease
