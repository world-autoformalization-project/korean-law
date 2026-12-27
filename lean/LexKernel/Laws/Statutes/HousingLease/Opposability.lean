import LexKernel.Laws.Statutes.HousingLease.Scope
import LexKernel.Laws.Statutes.HousingLease.Observations
import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.HousingLease.Sources
import LexKernel.Laws.Statutes.HousingLease.Termination
import LexKernel.Laws.Statutes.HousingLease.Slots
import LexKernel.Laws.Statutes.HousingLease.Amounts

namespace LexKernel.Laws.Statutes.HousingLease

def RULE_HL_3_1 : 규범 where
  id := "RULE-HL-3-1"
  title := "대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력)"
  source := HL_ART_3_1
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 ((사실 "housingDelivered" "주택 인도 완료"
    그리고 사실 "residentRegistrationFiled" "전입신고 완료 (주민등록 간주)"
    그리고 .temporal (.nextDay ["housingDeliveryDate", "residentRegistrationDate"])))
  primary := .position (.immunity "tenant" "thirdParty"
    { id := "opposing_power_against_third_party" })
  references := ["RULE-CIVIL-618"]
  attribution := .legalFiction "전입신고를 한 때에 주민등록이 된 것으로 본다"
  additional := [Concepts.opposingPower.template]
  interpretiveCommitments := [
    { phrase := "그 다음 날부터 제삼자에 대하여 효력이 생긴다"
      choice := "주택 인도일과 전입신고일 중 늦은 날의 익일 0시 효력 발생(민법 제161조 공휴일 연장 미적용)"
      rationale := "대항력 발생 시점을 일자 경계(익일 0시)로 확정하여 당일 설정 담보물권과의 시간 경합을 모델링하기 위한 기저 형식화 선택" }]

def RULE_HL_3_4 : 규범 where
  id := "RULE-HL-3-4"
  title := "양수인의 임대인 지위 당연 승계 (간주)"
  source := HL_ART_3_4
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 ((.guarded ["housingDelivered","residentRegistrationFiled","housingDeliveryDate","residentRegistrationDate","leaseholdRegistrationCompleted","registrationNamesTenant"]
      (판단 Concepts.opposingPower.template)
      ((판단 Concepts.opposingPower.template
        또는 Observations.opposition))
    그리고 사실 "ownershipTransferred" "임차주택 양도"))
  primary := .position (.duty "transferee" "tenant"
    { id := "assume_landlord_position_and_return_deposit" })
  references := ["RULE-HL-3-1"]
  attribution := .legalFiction "임차주택의 양수인은 임대인의 지위를 승계한 것으로 본다"

def RULE_HL_3_2_2 : 규범 where
  id := "RULE-HL-3_2-2"
  title := "확정일자부 우선변제권"
  source := HL_ART_3_2_2
  rank := .statute
  regime := .protectiveTeleological
  category := .conduct
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 ((.guarded ["housingDelivered","residentRegistrationFiled","housingDeliveryDate","residentRegistrationDate","leaseholdRegistrationCompleted","registrationNamesTenant"]
      (판단 Concepts.opposingPower.template)
      ((판단 Concepts.opposingPower.template
        또는 Observations.opposition))
    그리고 사실 "hasFixedDate" "임대차계약증서 확정일자 구비"
    그리고 사실 "auctionOrPublicSale" "경매 또는 공매 개시"))
  primary := .position (.claim "tenant" "auctionCourt"
    { id := "priority_deposit_repayment_over_junior_creditors" })
  references := ["RULE-HL-3-1"]

def RULE_HL_3_3_1_APPLY : 규범 where
  id := "RULE-HL-3_3-1-APPLY"
  title := "임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준)"
  source := HL_ART_3_3_1_2
  rank := .statute
  regime := .protectiveTeleological
  category := .competence
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 ((endedLease
    그리고 사실 "depositUnreturned" "보증금 미반환"
    그리고 Observations.registrationCause))
  primary := .position (.power "tenant" "court"
    { id := "initiate_leasehold_registration_proceeding" })
  references := ["RULE-HL-3-1","RULE-HL-3_2-2"]
  coupledArticleJustification := some "제3조의3 제1항(임차인의 신청권)과 제2항(신청 이유·원인사실 소명 요건)은 단일 절차적 신청 권능의 불가분 요건"

def RULE_HL_3_3_1_ORDER : 규범 where
  id := "RULE-HL-3_3-1-ORDER"
  title := "관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항)"
  source := HL_ART_3_3_1_2
  rank := .statute
  regime := .protectiveTeleological
  category := .competence
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 ((.guarded ["leaseEnded","depositUnreturned",termination.event]
      (endedLease 그리고 사실 "depositUnreturned" "보증금 미반환" 그리고
       사실 "leaseholdRegApplicationFiled" "임차인의 임차권등기명령 신청 접수")
      (사실 "leaseholdRegApplicationFiled" "임차인의 임차권등기명령 신청 접수")
    그리고 Observations.registrationCause))
  primary := .position (.power "court" "landlord"
    { id := "issue_leasehold_registration_order" })
  references := ["RULE-HL-3_3-1-APPLY"]
  interpretiveCommitments := [{ phrase := "소명하여야 한다", choice := "종료·미반환·해지 통지 도달일 자료가 모두 생략된 경우 접수 및 소명 판단 사용", rationale := "명시된 요건 사실과 요약 입력의 충돌 방지" }]
  coupledArticleJustification := some "제3조의3 제1·2항에 따른 임차인의 적법한 신청과 소명 확인 시 관할 법원이 가지는 재판·발령 권한을 임차인의 신청권과 분리 모델링"

private def registrationScope : List Commitment := [
  { phrase := "임차권등기를 마치면", choice := "해당 임대차의 등기 명의인을 확인하고 같은 등기에 대한 후속 임차인은 제외"
    rationale := "전 임차인에 관한 등기가 후속 임차인에게 대항력이나 우선변제권을 부여하지 않도록 구분" },
  { phrase := "이미 대항력이나 우선변제권을 취득한 경우", choice := "양쪽 모두 기취득하거나 어느 쪽도 취득하지 않은 경우만 함께 심사"
    rationale := "하나만 취득한 경우는 묶음 판단을 입력하지 않고 각 권리의 취득 시점을 별도 검토" }]

def RULE_HL_3_3_5_ACQUIRE : 규범 where
  id := "RULE-HL-3_3-5-ACQUIRE"
  title := "임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문)"
  source := HL_ART_3_3_5
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 (Observations.registration 그리고 Observations.namedTenant 그리고 .neg Observations.priorRights)
  exc := some Observations.subsequentTenant
  interpretiveCommitments := registrationScope
  primary := .position (.immunity "tenant" "thirdParty"
    { id := "acquire_opposing_and_priority_via_registration" })
  references := ["RULE-HL-3_3-1-ORDER","RULE-HL-3-1","RULE-HL-3_2-2"]
  additional := [Concepts.opposingPower.template, Concepts.priorityRepayment.template]

def RULE_HL_3_3_5_PRESERVE : 규범 where
  id := "RULE-HL-3_3-5-PRESERVE"
  title := "임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서)"
  source := HL_ART_3_3_5
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := Scope.applicable 그리고 (Observations.registration 그리고 Observations.namedTenant 그리고 Observations.priorRights)
  exc := some Observations.subsequentTenant
  interpretiveCommitments := registrationScope
  primary := .position (.immunity "tenant" "thirdParty"
    { id := "preserve_opposing_and_priority_after_move_out" })
  references := ["RULE-HL-3_3-1-ORDER","RULE-HL-3-1","RULE-HL-3_2-2"]
  additional := [Concepts.opposingPower.template, Concepts.priorityRepayment.template]

def RULE_HL_3_3_6 : 규범 where
  id := "RULE-HL-3_3-6"
  title := "임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)"
  source := HL_ART_3_3_6
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "auctionCourt"
  pre := Scope.applicable 그리고 ((Observations.registration
    그리고 Observations.subsequentTenant))
  primary := .position (.noRight "tenant" "auctionCourt"
    { id := "super_priority_deposit_repayment" })
  references := ["RULE-HL-3_3-5-ACQUIRE","RULE-HL-3_3-5-PRESERVE","RULE-HL-8-1"]
  overrides := [⟨"RULE-HL-8-1", .exclude, .lexSpecialis⟩]
  rebuts := [Concepts.superPriorityEligible.template]

end LexKernel.Laws.Statutes.HousingLease
