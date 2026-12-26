import LexKernel.Laws.Statutes.HousingLease.Scope
import LexKernel.Laws.Statutes.HousingLease.Transition
import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.HousingLease.Sources
import LexKernel.Laws.Statutes.HousingLease.Termination
import LexKernel.Laws.Statutes.HousingLease.Slots
import LexKernel.Laws.Statutes.HousingLease.Amounts

namespace LexKernel.Laws.Statutes.HousingLease

def RULE_HL_4_1 : 규범 where
  id := "RULE-HL-4-1"
  title := "최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항)"
  source := HL_ART_4_1
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 (.absent "contractTermMonths" 또는 .cmp (u := .months) .lt (.input "contractTermMonths") (.const 24))
  exc := some (.neg (.absent "contractTermMonths") 그리고 사실 "tenantClaimsShorterTermValid" "임차인이 2년 미만 기간의 유효함을 주장")
  primary := .position (.immunity "tenant" "landlord"
    { id := "minimum_two_year_lease_term" })
  temporal := some (.duration 24)
  references := ["RULE-CIVIL-618"]
  protectedParty := some "tenant"
  attribution := .legalFiction "기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다"
  interpretiveCommitments := [{ phrase := "기간을 정하지 아니하거나", choice := "명시적 null", rationale := "미입력과 기간 미정을 구별" }]

def RULE_HL_4_2 : 규범 where
  id := "RULE-HL-4-2"
  title := "임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항)"
  source := HL_ART_4_2
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 ((endedLease
    그리고 사실 "depositUnreturned" "보증금 미반환"))
  primary := .position (.immunity "tenant" "landlord"
    { id := "statutory_lease_continuation_until_deposit_return" })
  references := ["RULE-HL-4-1"]
  attribution := .legalFiction "임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다"

private def noTimelyNotice : ConditionExpr :=
  (.neg (.guarded ["landlordNoticeDate"]
      (.temporal (.window "leaseExpiryDate" "landlordNoticeDate" 6 2))
      (사실 "landlordNotifiedIn6To2Months" "임대인 만료 6~2개월 전 거절·변경 통지"))
    그리고 .neg (사실 "tenantNotifiedBefore2Months" "임차인 만료 2개월 전 통지"))

def RULE_HL_6_1 : 규범 where
  id := "RULE-HL-6-1"
  title := "묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항)"
  source := HL_ART_6_1_3
  anchor := Transition.agreement
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 (.guarded ["leaseExpiryDate"]
    (.temporal (.nextDay ["leaseExpiryDate"]) 그리고
     .temporal (.dayLE (.fixed HL_ART_6_1_3.startDate) (.event "leaseExpiryDate")) 그리고
     noTimelyNotice) noTimelyNotice)
  exc := some ((.cmp (u := .scalar) .ge (.input "rentPeriodsInArrearsAtExpiry") (.const 2)
      또는 (.both (.slot HL_SLOT_6_3_MATERIAL_BREACHFacts) (.slot HL_SLOT_6_3_MATERIAL_BREACH))))
  references := ["RULE-HL-4-1"]
  interpretiveCommitments := [
    { phrase := "2기의 차임액에 달하도록 연체", choice := "만료 당시 미납액이 약정상 두 지급기의 차임액에 도달했는지 비교"
      rationale := "달력상의 연체 기간 및 이미 해소된 연체 이력과 구별" },
    { phrase := "그 기간이 끝난 때", choice := "만료일이 있으면 다음 날부터, 없으면 통지기간 경과를 전제로 한 요약 입력 사용", rationale := "만료 전 의제와 시행 전에 이미 만료된 임대차에 대한 두 달 기한의 적용을 방지" }]
  attribution := .legalFiction "전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다"
  primary := Concepts.impliedRenewal.template
  coupledArticleJustification := some "제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외"

private def noPriorNotice : ConditionExpr :=
  .neg (.guarded ["landlordNoticeDate"]
    (.temporal (.window "leaseExpiryDate" "landlordNoticeDate" 6 1))
    (사실 "landlordNotifiedIn6To1Months" "임대인 만료 6~1개월 전 거절·변경 통지")) 그리고
    .neg (사실 "tenantNotifiedBefore1Month" "임차인 만료 1개월 전 통지")

def RULE_HL_6_1_PRIOR : 규범 := {RULE_HL_6_1 with
  id := "RULE-HL-6-1-PRIOR"
  source := HL_ART_6_1_3_PRIOR
  title := "종전 계약의 한 달 전 기한에 따른 묵시적 갱신"
  pre := Scope.applicable 그리고 (.guarded ["leaseExpiryDate"]
    (.temporal (.nextDay ["leaseExpiryDate"]) 그리고 noPriorNotice) noPriorNotice)
  references := ["RULE-HL-4-1",Transition.noticeReform.id]
  interpretiveCommitments := [
    {phrase := "1개월 전까지", choice := "시행 전 체결·갱신된 계약은 시행 후에도 종전 통지 기간을 적용함"
     rationale := "두 달 전 기준의 통지 유무로 한 달 전 기준의 통지 유무를 대체하지 않음"}] }

/-- A later review must not silently switch a past expiry to the new
    deadline. An agreement date, if available, always selects the ordinary
    edition. Before the reform the ordinary fallback already reads it. -/
def RULE_HL_6_1_PRIOR_EXPIRY : 규범 := {RULE_HL_6_1_PRIOR with
  id := "RULE-HL-6-1-PRIOR-EXPIRY"
  title := "체결·갱신일 미상인 시행 전 만료 계약의 묵시적 갱신"
  anchor := "leaseExpiryDate"
  pre := .guarded [Transition.agreement] (.cmp (u := .scalar) .eq (.const 1) (.const 0))
    (.temporal (.dayLE (.fixed HL_ART_6_1_3.startDate) .asOf) 그리고 RULE_HL_6_1_PRIOR.pre)
  interpretiveCommitments := [
    {phrase := "1개월 전까지", choice := "체결·갱신일이 없고 시행 전 만료가 확인되면 나중에 조회해도 종전 통지 기한으로 심사함"
     rationale := "만료된 임대차가 만료 후에 처음 체결되거나 갱신되었다고 볼 수 없음"}] }

private def impliedRenewal : ConditionExpr :=
  .guarded ["leaseExpiryDate","landlordNotifiedIn6To1Months","tenantNotifiedBefore1Month",HL_SLOT_6_3_MATERIAL_BREACHFacts.id,"landlordNoticeDate","landlordNotifiedIn6To2Months","tenantNotifiedBefore2Months","rentPeriodsInArrearsAtExpiry"]
    (판단 Concepts.impliedRenewal.template)
    ((판단 Concepts.impliedRenewal.template
      또는 사실 "renewedByImpliedRenewal" "제6조 제1항에 따른 묵시적 갱신 성립"))

def RULE_HL_6_2 : 규범 where
  id := "RULE-HL-6-2"
  title := "묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항)"
  source := HL_ART_6_2
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 (impliedRenewal)
  primary := .position (.immunity "tenant" "landlord"
    { id := "implied_renewal_two_year_term" })
  temporal := some (.duration 24)
  references := ["RULE-HL-6-1"]
  attribution := .legalFiction "제1항의 경우 임대차의 존속기간은 2년으로 본다"

def RULE_HL_6_2_1 : 규범 where
  id := "RULE-HL-6_2-1"
  title := "묵시적 갱신 후 해지 효력 발생"
  source := HL_ART_6_2_1_2
  rank := .statute
  regime := .protectiveTeleological
  mandatory := true
  proponent := "tenant"
  transition := some termination
  anchor := termination.event
  pre := termination.condition (.clause "renewal" (.guarded ["leaseExpiryDate"]
      (termination.authorization 그리고 .temporal (.nextDay ["leaseExpiryDate"] (some termination.event)))
      termination.authorization)) "임차인의 계약해지 통지 임대인 도달"
  category := .constitutive
  primary := terminatedLease
  references := ["RULE-HL-6-1","RULE-HL-6-2",termination.power]
  overrides := [⟨"RULE-HL-6-2", .exclude, .notwithstandingClause⟩]
  coupledArticleJustification := some "제6조의2 제1항(묵시적 갱신 임차인의 계약해지 통지권)과 제2항(도달 후 3개월 경과 효력 발생)은 단일 해지 형성권의 행사와 시간적 효력 발생 시점"
  interpretiveCommitments := [
    { phrase := "통지를 받은 날부터", choice := "해지 효력 규칙은 도달일에 시행 중인 조문을 적용", rationale := "도달 후 시행된 권능을 앞선 통지에 소급 적용하지 않음" },
    { phrase := "해지", choice := "당사자와 목적 주택이 같은 임대차의 종료 근거로만 사용", rationale := "같은 사건의 종료 요건을 연결하고 별도 원인으로 끝난 경우도 보존" },
    { phrase := "계약이 갱신된 경우", choice := "묵시적 갱신의 만료일이 주어지면 도달일에 갱신이 이미 성립해야 함", rationale := "통지 권능과 행사 결과의 시점 구별" },
    { phrase := "통지를 받은 날부터 3개월이 지나면"
      choice := "민법 제157조(초일 불산입)·제160조(역법 월 계산) 적용, 제161조 공휴일 연장 미적용"
      rationale := "90일 근사 대신 민법 일반 기간 계산 규정을 적용한 기저 형식화 선택" }]

def RULE_HL_6_2_NOTICE : 규범 where
  id := "RULE-HL-6_2-NOTICE"
  title := "묵시적 갱신 임차인의 계약해지 통지 권능"
  source := HL_ART_6_2_1_2
  category := .competence
  proponent := "tenant"
  pre := Scope.applicable 그리고 (impliedRenewal)
  primary := .position (.power "tenant" "landlord" { id := "notify_lease_termination" })
  coupledArticleJustification := some "공통 원문 중 제1항 통지 권능. 효력 발생은 별도 요건"

def demandConditions (act : ConditionExpr) : ConditionExpr :=
  (Transition.demandContext 그리고 Transition.demandWindow) 그리고
    .cmp (u := .scalar) .lt (.input "renewalUsedCount") (.const 1) 그리고 act

def RULE_HL_6_3_1 : 규범 where
  id := "RULE-HL-6_3-1"
  title := "적법한 계약갱신요구의 도달과 임대인의 거절 금지"
  source := HL_ART_6_3_1_2
  rank := .statute
  regime := .protectiveTeleological
  category := .conduct
  mandatory := true
  proponent := "tenant"
  anchor := Transition.demand
  closedHistory := true
  pre := demandConditions (사실 "tenantDemandedRenewal" "임차인의 갱신요구가 임대인에게 도달함")
  exc := some ((.cmp (u := .scalar) .ge (.input "maxRentPeriodsInArrearsByDemand") (.const 2)
      또는 (.both (.slot dishonestLeaseFacts) (.slot dishonestLease))
      또는 (.both (.slot adequateCompensationFacts) (.slot adequateCompensation))
      또는 (.both (.slot subleaseWithoutConsentFacts) (.slot subleaseWithoutConsent))
      또는 (.both (.slot culpableDamageFacts) (.slot culpableDamage))
      또는 (.both (.slot purposeDefeatedByLossFacts) (.slot purposeDefeatedByLoss))
      또는 (.both (.slot recoveryForRebuildingFacts) (.slot recoveryForRebuilding))
      또는 .slot HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE
      또는 (.both (.slot HL_SLOT_6_3_1_9_SERIOUS_REASONFacts) (.slot HL_SLOT_6_3_1_9_SERIOUS_REASON))))
  primary := .position (.duty "landlord" "tenant" {id := "refuse_lease_renewal", refrain := true})
  additional := [Concepts.demandExercised.template]
  references := ["RULE-HL-6-1",RULE_HL_6_1_PRIOR.id,RULE_HL_6_1_PRIOR_EXPIRY.id,"RULE-HL-7-1",Transition.ongoing.id,Transition.noticeReform.id]
  overrides := [⟨"RULE-HL-6-1", .exclude, .notwithstandingClause⟩,
    ⟨RULE_HL_6_1_PRIOR.id, .exclude, .notwithstandingClause⟩,
    ⟨RULE_HL_6_1_PRIOR_EXPIRY.id, .exclude, .notwithstandingClause⟩]
  enumeration := some .exhaustive
  interpretiveCommitments := [
    { phrase := "제6조제1항 전단의 기간", choice := "요구 도달일에 시행 중인 규정과 대상 계약의 체결·갱신일을 기준으로 한 달 또는 두 달 전까지로 판단함"
      rationale := "신설 전 요구는 제외함. 개월 수만 주어지면 조회일 기준의 요약 자료로 봄" },
    { phrase := "차임을 연체한 사실이 있는 경우", choice := "갱신요구일까지 연체액이 약정상 두 지급기의 차임액에 도달한 적이 있는지 비교"
      rationale := "각 시점의 차임액을 기준으로 하며 완납 후에도 과거 도달 사실은 별도 확인" },
    { phrase := "다음 각 호의 어느 하나", choice := "제2호부터 제9호까지 호별 요건 전체의 평가를 임대인 측 슬롯으로 구분"
      rationale := "단순 합의나 파손·멸실·철거 계획만으로 각 호 요건을 충족시키지 않음", status := .openForPlane2 }]
  coupledArticleJustification := some "제6조의3 제1항(계약갱신요구권·9개 한정열거 거절사유)과 제2항(1회 행사 한도)의 공통 원문. 행사 전 권능과 갱신 후 존속기간은 별도 규칙"

private def yes := ConditionExpr.cmp (u := .scalar) .eq (.const 1) (.const 1)

/-- Authority is evaluated for a candidate demand date. Its availability
    neither proves actual receipt nor displaces a tacit renewal. -/
def RULE_HL_6_3_1_POWER : 규범 := {RULE_HL_6_3_1 with
  id := "RULE-HL-6_3-1-POWER"
  title := "해당 시점에 행사 가능한 1회 계약갱신요구권"
  category := .competence
  pre := demandConditions yes
  primary := .position (.power "tenant" "landlord"
    {id := "demand_lease_renewal", qualifiers := [("maxUses","1")]})
  additional := []
  overrides := []
  coupledArticleJustification := some "제1항의 시기와 거절 사유 및 제2항의 행사 횟수에 따른 갱신요구권. 행사 사실과 구별" }

private def compatibleDemand : ConditionExpr :=
  Transition.demandContext 그리고
  .guarded ["tenantDemandedRenewal"] (사실 "tenantDemandedRenewal" "임차인의 갱신요구가 임대인에게 도달함") yes 그리고
  .guarded ["renewalUsedCount"] (.cmp (u := .scalar) .lt (.input "renewalUsedCount") (.const 1)) yes 그리고
  .guarded [Transition.demand]
    (.temporal (.dayLE (.fixed HL_ART_6_3_1_2.startDate) (.event Transition.demand)) 그리고
     .temporal (.dayLE (.event Transition.demand) .asOf))
    (.guarded ["leaseExpiryDate"]
      (.temporal (.dayLE (.fixed HL_ART_6_3_1_2.startDate) (.event "leaseExpiryDate"))) yes) 그리고
  Transition.compatibleWindow

private def observation : ConditionExpr :=
  사실 "renewedByDemand" "제6조의3 제1항에 따른 갱신 성립을 별도로 확인함" 그리고 compatibleDemand

private def renewedOnDemand : ConditionExpr :=
  .guarded ["renewedByDemand"] observation (판단 Concepts.demandExercised.template)

private def demandCommitment : Commitment :=
  {phrase := "갱신되는 임대차"
   choice := "갱신 성립의 독립 관찰이 있으면 그 기록과 도달·횟수·기간 자료의 양립 여부를 확인함. 없으면 거절 사유 없는 적법한 요구의 도달로 갱신을 인정함"
   rationale := "행사 전 권능과 행사 결과를 분리하고 갱신의 명시적 부인을 추론으로 덮지 않음"}

def RULE_HL_6_3_2 : 규범 where
  id := "RULE-HL-6_3-2"
  title := "갱신요구에 따라 갱신된 임대차의 2년 존속기간"
  source := HL_ART_6_3_1_2
  category := .constitutive
  proponent := "tenant"
  pre := renewedOnDemand
  primary := .position (.immunity "tenant" "landlord" {id := "demand_renewal_two_year_term"})
  temporal := some (.duration 24)
  references := [RULE_HL_6_3_1.id]
  interpretiveCommitments := [demandCommitment]
  coupledArticleJustification := some "공통 원문 중 제2항 후문의 갱신 후 존속기간만 규율"

def RULE_HL_6_3_4 : 규범 where
  id := "RULE-HL-6_3-4"
  title := "계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항)"
  source := HL_ART_6_3_4
  rank := .statute
  regime := .protectiveTeleological
  category := .competence
  mandatory := true
  proponent := "tenant"
  pre := renewedOnDemand
  primary := .position (.power "tenant" "landlord"
    { id := "notify_lease_termination" })
  references := ["RULE-HL-6_3-1","RULE-HL-6_2-1"]
  adaptedGrantEvent := some "renewalDemandDate"
  interpretiveCommitments := [demandCommitment,
    { phrase := "제1항에 따라 갱신되는 임대차"
      choice := "갱신요구일이 명시되면 그날부터 도달한 해지 통지만 허용하고, 없으면 갱신 관찰에 의존"
      rationale := "일 단위 입력에서 후발 요구를 앞선 통지의 근거로 삼지 않음" }]
  mutatis := some ⟨"RULE-HL-6_2-1", "RULE-HL-6_3-4-DERIVED", "renewal", "RULE-HL-6_3-2"⟩

def RULE_HL_6_3_5 : 규범 where
  id := "RULE-HL-6_3-5"
  title := "제3자 임대에 따른 손해배상 책임"
  source := HL_ART_6_3_5_6
  rank := .statute
  regime := .protectiveTeleological
  category := .conduct
  mandatory := true
  proponent := "tenant"
  pre := (사실 "refusedUnderActualResidence" "제6조의3 제1항 제8호 실거주 사유로 거절"
    그리고 compatibleDemand 그리고 사실 "leasedToThirdPartyBefore2Years" "갱신되었을 2년 기간 만료 전 제3자 임대")
  exc := some ((.both (.slot HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTYFacts) (.slot HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY)))
  primary := .position (.duty "landlord" "tenant"
    { id := "pay_renewal_refusal_damages" })
  references := ["RULE-HL-6_3-1"]
  coupledArticleJustification := some "제5항 책임과 제6항 산정의 공통 원문 레코드. 산정은 별도 규칙으로 분리"
  additional := [Concepts.damagesLiability.template]

def RULE_HL_6_3_6 : 규범 where
  id := "RULE-HL-6_3-6"
  title := "손해배상액 예정 합의 부재 시 법정 산정"
  source := HL_ART_6_3_5_6
  category := .constitutive
  proponent := "tenant"
  pre := 판단 (Concepts.damagesLiability.template) 그리고
    .neg (사실 "damagesAgreedAtRefusal" "거절 당시 손해배상액의 예정에 관한 합의")
  primary := .position (.claim "tenant" "landlord" { id := "pay_statutory_max_three_formula_damages" })
  outputs := [("statutoryDamagesWon", statutoryDamages)]
  references := ["RULE-HL-6_3-5"]
  coupledArticleJustification := some "공통 원문 중 제6항의 금액 결정만 담당"
  interpretiveCommitments := [{ phrase := "합의가 이루어지지 않는 한", choice := "합의 부재 확인 시 법정 산식 적용", rationale := "책임 성립과 액수 산정 분리" }]

end LexKernel.Laws.Statutes.HousingLease
