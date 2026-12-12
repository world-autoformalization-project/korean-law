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
  pre := (사실 "housingDelivered" "주택 인도 완료"
    그리고 사실 "residentRegistrationFiled" "전입신고 완료 (주민등록 간주)"
    그리고 .temporal (.nextDay ["housingDeliveryDate", "residentRegistrationDate"]))
  primary := .position (.immunity "tenant" "thirdParty"
    { id := "opposing_power_against_third_party" })
  references := ["RULE-CIVIL-618"]
  fiction := some "전입신고를 한 때에 주민등록이 된 것으로 본다"
  additional := [.validity "lease" (.relativeValid true), .institution "opposing_power" ["tenant","house"]]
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
  pre := (.guarded ["housingDelivered","residentRegistrationFiled","housingDeliveryDate","residentRegistrationDate","leaseholdRegistrationCompleted"]
      (판단 (.institution "opposing_power" ["tenant","house"]))
      ((판단 (.institution "opposing_power" ["tenant","house"])
        또는 사실 "hasOpposingPower" "대항력 구비"))
    그리고 사실 "ownershipTransferred" "임차주택 양도")
  primary := .position (.duty "transferee" "tenant"
    { id := "assume_landlord_position_and_return_deposit" })
  references := ["RULE-HL-3-1"]
  fiction := some "임차주택의 양수인은 임대인의 지위를 승계한 것으로 본다"

def RULE_HL_3_2_2 : 규범 where
  id := "RULE-HL-3_2-2"
  title := "확정일자부 우선변제권"
  source := HL_ART_3_2_2
  rank := .statute
  regime := .protectiveTeleological
  category := .conduct
  mandatory := true
  proponent := "tenant"
  pre := (.guarded ["housingDelivered","residentRegistrationFiled","housingDeliveryDate","residentRegistrationDate","leaseholdRegistrationCompleted"]
      (판단 (.institution "opposing_power" ["tenant","house"]))
      ((판단 (.institution "opposing_power" ["tenant","house"])
        또는 사실 "hasOpposingPower" "제3조 제1항 대항요건 구비"))
    그리고 사실 "hasFixedDate" "임대차계약증서 확정일자 구비"
    그리고 사실 "auctionOrPublicSale" "경매 또는 공매 개시")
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
  pre := (endedLease
    그리고 사실 "depositUnreturned" "보증금 미반환"
    그리고 .fact "causePrimaFacieShown" "신청 이유 및 원인 사실 소명 (PrimaFacie)" (some .primaFacie) (some "tenant") (some .constitutive))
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
  pre := (.guarded ["leaseEnded","depositUnreturned",termination.event]
      (endedLease 그리고 사실 "depositUnreturned" "보증금 미반환" 그리고
       사실 "leaseholdRegApplicationFiled" "임차인의 임차권등기명령 신청 접수")
      (사실 "leaseholdRegApplicationFiled" "임차인의 임차권등기명령 신청 접수")
    그리고 .fact "causePrimaFacieShown" "신청 이유 및 원인 사실 소명 확인 (PrimaFacie)" (some .primaFacie) (some "tenant") (some .constitutive))
  primary := .position (.power "court" "landlord"
    { id := "issue_leasehold_registration_order" })
  references := ["RULE-HL-3_3-1-APPLY"]
  interpretiveCommitments := [{ phrase := "소명하여야 한다", choice := "종료·미반환·해지 통지 도달일 자료가 모두 생략된 경우 접수 및 소명 판단 사용", rationale := "명시된 요건 사실과 요약 입력의 충돌 방지" }]
  coupledArticleJustification := some "제3조의3 제1·2항에 따른 임차인의 적법한 신청과 소명 확인 시 관할 법원이 가지는 재판·발령 권한을 임차인의 신청권과 분리 모델링"

def RULE_HL_3_3_5_ACQUIRE : 규범 where
  id := "RULE-HL-3_3-5-ACQUIRE"
  title := "임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문)"
  source := HL_ART_3_3_5
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := (사실 "leaseholdRegistrationCompleted" "임차권등기명령 집행에 따른 임차권등기 완료"
    그리고 .neg (사실 "isPriorRegisteredTenant" "임차권등기 이전 대항력·우선변제권 기취득 여부"))
  exc := some (사실 "subsequentToLeaseholdRegOrder" "임차권등기 완료 이후 해당 주택을 임차한 후속 임차인")
  primary := .position (.immunity "tenant" "thirdParty"
    { id := "acquire_opposing_and_priority_via_registration" })
  references := ["RULE-HL-3_3-1-ORDER","RULE-HL-3-1","RULE-HL-3_2-2"]
  additional := [.validity "lease" (.relativeValid true), .institution "opposing_power" ["tenant","house"], .institution "priority_repayment_qualification" ["tenant","house"]]

def RULE_HL_3_3_5_PRESERVE : 규범 where
  id := "RULE-HL-3_3-5-PRESERVE"
  title := "임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서)"
  source := HL_ART_3_3_5
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := (사실 "leaseholdRegistrationCompleted" "임차권등기명령 집행 완료"
    그리고 사실 "isPriorRegisteredTenant" "임차권등기 이전 이미 대항력·우선변제권을 취득한 임차인")
  primary := .position (.immunity "tenant" "thirdParty"
    { id := "preserve_opposing_and_priority_after_move_out" })
  references := ["RULE-HL-3_3-1-ORDER","RULE-HL-3-1","RULE-HL-3_2-2"]
  additional := [.institution "opposing_power" ["tenant","house"], .institution "priority_repayment_qualification" ["tenant","house"]]

def RULE_HL_3_3_6 : 규범 where
  id := "RULE-HL-3_3-6"
  title := "임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)"
  source := HL_ART_3_3_6
  rank := .statute
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "auctionCourt"
  pre := (사실 "leaseholdRegistrationCompleted" "임차권등기명령 집행 완료 주택"
    그리고 사실 "subsequentToLeaseholdRegOrder" "임차권등기 완료 이후 임차한 후속 임차인")
  primary := .position (.noRight "tenant" "auctionCourt"
    { id := "super_priority_deposit_repayment" })
  references := ["RULE-HL-3_3-5-ACQUIRE","RULE-HL-3_3-5-PRESERVE","RULE-HL-8-1"]
  overrides := [⟨"RULE-HL-8-1", .exclude, .lexSpecialis⟩]
  rebuts := [.institution "super_priority_eligible" ["tenant","house"]]

end LexKernel.Laws.Statutes.HousingLease
