import LexKernel.Laws.Statutes.HousingLease.Scope
import LexKernel.Laws.Statutes.HousingLease.Observations
import LexKernel.Laws.Statutes.HousingLease.Transition
import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.HousingLease.Sources
import LexKernel.Laws.Statutes.HousingLease.Slots
import LexKernel.Laws.Statutes.HousingLease.Amounts

namespace LexKernel.Laws.Statutes.HousingLease

def RULE_HL_7_1 : 규범 where
  id := "RULE-HL-7-1"
  title := "차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한)"
  source := HL_ART_7_1_2
  rank := .statute
  regime := .protectiveTeleological
  category := .competence
  mandatory := true
  proponent := "landlord"
  pre := ((.both (.slot increaseJustifiedFacts) (.slot increaseJustified))
    그리고 .guarded ["lastRentAgreementOrIncreaseDate"]
      (.temporal (.elapsed "lastRentAgreementOrIncreaseDate" 12))
      (.cmp (u := .months) .ge (.input "monthsSinceLastIncrease") (.const 12))) 그리고
    rentLimit 그리고 Transition.amendmentApplies
  primary := .position (.power "landlord" "tenant"
    { id := "increase_rent_within_5_percent_cap", qualifiers := [("maxFractionDenominator", "20"), ("waitYears", "1")] })
  coupledArticleJustification := some "제7조 제1항(증액청구권·1년 제한)과 제2항(20분의 1 법정 상한 및 시·도 조례 하향 상한)은 단일 증액 형성권의 요건과 정량 한도"
  outputs := [("maxRentIncreaseWon", effectiveIncrease), ("maxRentAfterIncreaseWon", maximumRent)]
  interpretiveCommitments := [
    { phrase := "적절하지 아니하게 된 때", choice := "증액 방향의 부적정성은 임대인의 별도 평가 슬롯으로 심사"
      rationale := "감액 근거의 확정을 증액의 근거로 사용하지 않음", status := .openForPlane2 },
    { phrase := "약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다"
      choice := "원 단위 미만 버림(divFloor)을 상한으로 채택하고, 시·도 조례 상한(bps)이 있으면 법정 5% 범위 내에서 하향 캡 적용"
      rationale := "상한 '초과 금지' 문언과 제2항 단서('본문의 범위에서 조례로 달리 정할 수 있다')를 정수 연산으로 정확히 반영" }]

def RULE_HL_7_1_REDUCE : 규범 where
  id := "RULE-HL-7-1-REDUCE"
  title := "차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용)"
  source := HL_ART_7_1_2
  rank := .statute
  regime := .protectiveTeleological
  category := .competence
  mandatory := true
  proponent := "tenant"
  pre := Transition.amendmentApplies 그리고 ((.both (.slot reductionJustifiedFacts) (.slot reductionJustified))
    그리고 사실 "requestingRentReduction" "장래 차임·보증금 감액 청구 의사표시")
  primary := .position (.power "tenant" "landlord"
    { id := "reduce_rent_or_deposit" })
  references := ["RULE-HL-7-1"]
  interpretiveCommitments := [
    { phrase := "적절하지 아니하게 된 때", choice := "감액 방향의 부적정성은 임차인의 별도 평가 슬롯으로 심사"
      rationale := "증액의 근거나 청구 의사만으로 감액 필요성을 확정하지 않음", status := .openForPlane2 }]
  coupledArticleJustification := some "제7조 제1항 전단의 양당사자 증감청구권 중 제1항 후단(1년 제한)과 제2항(5% 상한)이 적용되지 않는 감액청구권을 증액청구권과 분리 모델링"

def RULE_HL_8_1 : 규범 where
  id := "RULE-HL-8-1"
  title := "소액임차인 최우선변제권 (대통령령 위임 근거 조항)"
  source := HL_ART_8_1_3
  rank := .statute
  regime := .protectiveTeleological
  category := .conduct
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 (사실 "hasOpposingPowerBeforeAuctionReg" "경매신청 등기 전 대항요건 구비" 그리고
    .guarded ["depositWon", "region", "earliestMortgageDate"]
      (판단 Concepts.decreeThresholdMet.template)
      (사실 "withinDecreeSmallTenantThreshold" "정량 입력 부재 시에만 제공된 기준 판단 사용"))
  exc := some Observations.subsequentTenant
  primary := .position (.claim "tenant" "auctionCourt"
    { id := "super_priority_deposit_repayment" })
  references := ["RULE-HL-3-1"]
  additional := [Concepts.superPriorityEligible.template]
  coupledArticleJustification := some "제8조 제1항(소액임차인 최우선변제권)과 제3항(범위·기준 대통령령 위임 근거)은 단일 모법 수권 규범"
  authorizes := ["smallTenantDeposit"]

def RULE_HL_10 : 규범 where
  id := "RULE-HL-10"
  title := "편면적 강행규정 (임차인 불리 위법 약정 부분 무효)"
  source := HL_ART_10
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 (.slot contraryClause 그리고 (.both (.slot unfavorableClauseFacts) (.slot unfavorableClause)))
  interpretiveCommitments := [
    { phrase := "임차인에게 불리한 것", choice := "적용 조항 위반은 근거와 이유가 있는 법률 판단으로, 임차인에게 불리한 결과는 별도의 사실 평가로 심사"
      rationale := "한 판단으로 다른 판단을 대신하지 않음", status := .openForPlane2 }]
  primary := .position (.disability "landlord" "tenant"
    { id := "enforce_tenant_unfavorable_waiver" })
  additional := [.validity "tenant_unfavorable_waiver" .void]
  references := ["RULE-CIVIL-618"]
  protectedParty := some "tenant"

end LexKernel.Laws.Statutes.HousingLease
