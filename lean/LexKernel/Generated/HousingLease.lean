import LexKernel.Core
import LexKernel.Semantics.Approx

/-!
# LexKernel.Generated.HousingLease — AUTO-GENERATED FROM PLANE 1 NORMATIVE IR

Statute: 주택임대차보호법 (`KR-LAW-HOUSING-LEASE`, slug: `housing_lease`)
DO NOT EDIT MANUALLY. Regenerate via LexKernel Codegen Projector (`projectToLean4`).
-/

namespace LexKernel.Generated.HousingLease

open LexKernel
open LexKernel.Semantics

/-! ## 1. Verbatim Source Spans (SHA-256 Locked) -/

def src_HL_ART_3_1 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제3조 제1항"
  effectiveFrom := { year := 2008, month := 3, day := 21 }
  effectiveTo   := none
  verbatimHash  := "92f0d69730fc45acc5b5e3f69b17bada54adf3223e5694331ddfeabd683f1495"
}

def src_HL_ART_3_4 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제3조 제4항"
  effectiveFrom := { year := 2013, month := 8, day := 13 }
  effectiveTo   := none
  verbatimHash  := "d01353ed5f2dceaafb5adfacd4be622745dcee25d62f6f412693b0c3755afaf8"
}

def src_HL_ART_3_2_2 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제3조의2 제2항"
  effectiveFrom := { year := 2013, month := 8, day := 13 }
  effectiveTo   := none
  verbatimHash  := "019df6f673a08a05989ebaead9e821602c9c5b1d9736197fc91624dd4dc2b67f"
}

def src_HL_ART_3_3_1_2 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제3조의3 제1항·제2항"
  effectiveFrom := { year := 2013, month := 8, day := 13 }
  effectiveTo   := none
  verbatimHash  := "afdf06f23dce7337665505404ef868a86b1ea28595f2a40ba1211c9fe2058bc1"
}

def src_HL_ART_3_3_5 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제3조의3 제5항"
  effectiveFrom := { year := 2013, month := 8, day := 13 }
  effectiveTo   := none
  verbatimHash  := "e2cb841ca46687d363ba9aebccd3c9a6bc565d8399ab1afe1d634cd96e2fbe10"
}

def src_HL_ART_3_3_6 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제3조의3 제6항"
  effectiveFrom := { year := 2013, month := 8, day := 13 }
  effectiveTo   := none
  verbatimHash  := "18205f176028a73aeab858879f6f88e86a3dc4f01b90eb3699a8b634421fa89c"
}

def src_HL_ART_4_1 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제4조 제1항"
  effectiveFrom := { year := 2008, month := 3, day := 21 }
  effectiveTo   := none
  verbatimHash  := "03393d7c2aa22bfc915630099e4dd3ec04392e5166f1345c65fe7615b04710a7"
}

def src_HL_ART_4_2 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제4조 제2항"
  effectiveFrom := { year := 2008, month := 3, day := 21 }
  effectiveTo   := none
  verbatimHash  := "5a6891f404e12c7440e80b636bc4d013c82b06db805f9ce9cf13a63588b96443"
}

def src_HL_ART_6_1_3 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제6조 제1항·제3항"
  effectiveFrom := { year := 2020, month := 12, day := 10 }
  effectiveTo   := none
  verbatimHash  := "1af50e519863c9ddcb3edaa16065aa49bfdf8560ab20a0bd43f45b35bf612dbf"
}

def src_HL_ART_6_2 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제6조 제2항"
  effectiveFrom := { year := 2020, month := 12, day := 10 }
  effectiveTo   := none
  verbatimHash  := "415aae597a1feef45cd367ebdf94d3f9b3f85da934a0ef37b1ce6c9682364df0"
}

def src_HL_ART_6_2_1_2 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제6조의2 제1항·제2항"
  effectiveFrom := { year := 2008, month := 3, day := 21 }
  effectiveTo   := none
  verbatimHash  := "8396a752d4d5d159db97c08f27de0d70e434c1c94020b1e012979974ceef14f1"
}

def src_HL_ART_6_3_1_2 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제6조의3 제1항·제2항"
  effectiveFrom := { year := 2020, month := 7, day := 31 }
  effectiveTo   := none
  verbatimHash  := "de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0"
}

def src_HL_ART_6_3_4 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제6조의3 제4항"
  effectiveFrom := { year := 2020, month := 7, day := 31 }
  effectiveTo   := none
  verbatimHash  := "c7de572979dc5a10d497e045b258372547e99f7b634dc503a06e8c718ac8c404"
}

def src_HL_ART_6_3_5_6 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제6조의3 제5항·제6항"
  effectiveFrom := { year := 2020, month := 7, day := 31 }
  effectiveTo   := none
  verbatimHash  := "cee6108bb9b2fe4e782b7775cf79e72b6bd79dbb15fd7ca285805347daf2f424"
}

def src_HL_ART_7_1_2 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제7조 제1항·제2항"
  effectiveFrom := { year := 2020, month := 7, day := 31 }
  effectiveTo   := none
  verbatimHash  := "20b17332af7eb65d7ffb97fa0f15e412f6402a86c0649751d6a8810f39745ee9"
}

def src_HL_ART_8_1_3 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제8조 제1항·제3항"
  effectiveFrom := { year := 2015, month := 1, day := 6 }
  effectiveTo   := none
  verbatimHash  := "61611c4b159c0ed174c7bbe5e98ac60dd46cefa0e7f611c9ae404d8e646abb6e"
}

def src_HL_ART_10 : SourceSpan := {
  statuteId     := "KR-LAW-HOUSING-LEASE"
  articlePath   := "제10조"
  effectiveFrom := { year := 2008, month := 3, day := 21 }
  effectiveTo   := none
  verbatimHash  := "31024732e84d0b5e335a91aee7511125f6c14095487ce8a93c046ce11e4cf6e4"
}

def allSourceSpans : List SourceSpan := [src_HL_ART_3_1, src_HL_ART_3_4, src_HL_ART_3_2_2, src_HL_ART_3_3_1_2, src_HL_ART_3_3_5, src_HL_ART_3_3_6, src_HL_ART_4_1, src_HL_ART_4_2, src_HL_ART_6_1_3, src_HL_ART_6_2, src_HL_ART_6_2_1_2, src_HL_ART_6_3_1_2, src_HL_ART_6_3_4, src_HL_ART_6_3_5_6, src_HL_ART_7_1_2, src_HL_ART_8_1_3, src_HL_ART_10]

/-! ## 2. Plane 1 Empty Statutory Slots -/

def slot_HL_SLOT_6_3_MATERIAL_BREACH : StatutorySlot := {
  slotId := "HL-SLOT-6-3-MATERIAL-BREACH"
  label  := "임차인으로서의 의무를 현저히 위반한 경우"
  kind   := .normativeSlot "landlord"
  source := src_HL_ART_6_1_3
}

def slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE : StatutorySlot := {
  slotId := "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE"
  label  := "임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우"
  kind   := .normativeSlot "landlord"
  source := src_HL_ART_6_3_1_2
}

def slot_HL_SLOT_6_3_1_9_SERIOUS_REASON : StatutorySlot := {
  slotId := "HL-SLOT-6_3-1-9-SERIOUS-REASON"
  label  := "임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유"
  kind   := .normativeSlot "landlord"
  source := src_HL_ART_6_3_1_2
}

def slot_HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY : StatutorySlot := {
  slotId := "HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY"
  label  := "실거주 거절 후 제3자 임대에 대한 정당한 사유"
  kind   := .normativeSlot "landlord"
  source := src_HL_ART_6_3_5_6
}

def slot_HL_SLOT_7_1_INAPPROPRIATE_RENT : StatutorySlot := {
  slotId := "HL-SLOT-7-1-INAPPROPRIATE-RENT"
  label  := "조세·공과금·경제사정 변동으로 약정 차임·보증금이 적절하지 아니하게 된 때"
  kind   := .empiricalSlot "economic_change_ratio"
  source := src_HL_ART_7_1_2
}

/-! ## 4. Atomic Statutory Rules -/

/-- 제3조 제1항: 대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력) -/
def rule_RULE_HL_3_1 : StatutoryRule String String := {
  id              := "RULE-HL-3-1"
  title           := "대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_1
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .immunity "tenant" "thirdParty" "do:opposing_power_against_third_party"
  validityEffect  := some (.relativeValid true)
}

/-- 제3조 제4항: 양수인의 임대인 지위 당연 승계 (간주) -/
def rule_RULE_HL_3_4 : StatutoryRule String String := {
  id              := "RULE-HL-3-4"
  title           := "양수인의 임대인 지위 당연 승계 (간주)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_4
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .duty "transferee" "tenant" "do:assume_landlord_position_and_return_deposit"
  validityEffect  := none
}

/-- 제3조의2 제2항: 확정일자부 우선변제권 -/
def rule_RULE_HL_3_2_2 : StatutoryRule String String := {
  id              := "RULE-HL-3_2-2"
  title           := "확정일자부 우선변제권"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_2_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .claim "tenant" "auctionCourt" "do:priority_deposit_repayment_over_junior_creditors"
  validityEffect  := none
}

/-- 제3조의3 제1항·제2항: 임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준) -/
def rule_RULE_HL_3_3_1_APPLY : StatutoryRule String String := {
  id              := "RULE-HL-3_3-1-APPLY"
  title           := "임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_3_1_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .power "tenant" "court" "do:initiate_leasehold_registration_proceeding"
  validityEffect  := none
}

/-- 제3조의3 제1항·제2항: 관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항) -/
def rule_RULE_HL_3_3_1_ORDER : StatutoryRule String String := {
  id              := "RULE-HL-3_3-1-ORDER"
  title           := "관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_3_1_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .power "court" "landlord" "do:issue_leasehold_registration_order"
  validityEffect  := none
}

/-- 제3조의3 제5항: 임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문) -/
def rule_RULE_HL_3_3_5_ACQUIRE : StatutoryRule String String := {
  id              := "RULE-HL-3_3-5-ACQUIRE"
  title           := "임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_3_5
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .immunity "tenant" "thirdParty" "do:acquire_opposing_and_priority_via_registration"
  validityEffect  := some (.relativeValid true)
}

/-- 제3조의3 제5항: 임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서) -/
def rule_RULE_HL_3_3_5_PRESERVE : StatutoryRule String String := {
  id              := "RULE-HL-3_3-5-PRESERVE"
  title           := "임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_3_5
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .immunity "tenant" "thirdParty" "do:preserve_opposing_and_priority_after_move_out"
  validityEffect  := none
}

/-- 제3조의3 제6항: 임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항) -/
def rule_RULE_HL_3_3_6 : StatutoryRule String String := {
  id              := "RULE-HL-3_3-6"
  title           := "임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_3_3_6
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := [("RULE-HL-8-1", .lexSpecialis)]
  slots           := []
  effect          := .noRight "tenant" "auctionCourt" "do:super_priority_deposit_repayment"
  validityEffect  := none
}

/-- 제4조 제1항: 최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항) -/
def rule_RULE_HL_4_1 : StatutoryRule String String := {
  id              := "RULE-HL-4-1"
  title           := "최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_4_1
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .immunity "tenant" "landlord" "do:minimum_two_year_lease_term"
  validityEffect  := none
}

/-- 제4조 제2항: 임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항) -/
def rule_RULE_HL_4_2 : StatutoryRule String String := {
  id              := "RULE-HL-4-2"
  title           := "임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_4_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .immunity "tenant" "landlord" "do:statutory_lease_continuation_until_deposit_return"
  validityEffect  := none
}

/-- 제6조 제1항·제3항: 묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항) -/
def rule_RULE_HL_6_1 : StatutoryRule String String := {
  id              := "RULE-HL-6-1"
  title           := "묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_6_1_3
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := [slot_HL_SLOT_6_3_MATERIAL_BREACH]
  effect          := .claim "tenant" "landlord" "do:implied_lease_renewal"
  validityEffect  := none
}

/-- 제6조 제2항: 묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항) -/
def rule_RULE_HL_6_2 : StatutoryRule String String := {
  id              := "RULE-HL-6-2"
  title           := "묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_6_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .immunity "tenant" "landlord" "do:implied_renewal_two_year_term"
  validityEffect  := none
}

/-- 제6조의2 제1항·제2항: 묵시적 갱신 후 임차인의 해지 통지권 (도달 후 3개월 경과 효력) -/
def rule_RULE_HL_6_2_1 : StatutoryRule String String := {
  id              := "RULE-HL-6_2-1"
  title           := "묵시적 갱신 후 임차인의 해지 통지권 (도달 후 3개월 경과 효력)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_6_2_1_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := [("RULE-HL-6-2", .notwithstandingClause)]
  slots           := []
  effect          := .power "tenant" "landlord" "do:terminate_renewed_lease_after_3_months[waitMonths=3]"
  validityEffect  := none
}

/-- 제6조의3 제1항·제2항: 계약갱신요구권 (1회 한정 형성권 + 9개 한정열거 거절사유 단서) -/
def rule_RULE_HL_6_3_1 : StatutoryRule String String := {
  id              := "RULE-HL-6_3-1"
  title           := "계약갱신요구권 (1회 한정 형성권 + 9개 한정열거 거절사유 단서)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_6_3_1_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := some .exhaustive
  mutatisMutandis := none
  overrides       := [("RULE-HL-6-1", .notwithstandingClause)]
  slots           := [slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE, slot_HL_SLOT_6_3_1_9_SERIOUS_REASON]
  effect          := .power "tenant" "landlord" "do:renew_lease_for_two_years_once[durationYears=2,maxUses=1]"
  validityEffect  := none
}

/-- 제6조의3 제4항: 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항) -/
def rule_RULE_HL_6_3_4 : StatutoryRule String String := {
  id              := "RULE-HL-6_3-4"
  title           := "계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_6_3_4
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := some { targetRuleId := "RULE-HL-6_2-1", termSubstitutions := [("제6조 제1항에 따른 묵시적 갱신", "제6조의3 제1항에 따른 계약갱신요구 갱신"), ("제6조 제2항", "제6조의3 제2항"), ("묵시적 갱신", "계약갱신요구 갱신")], excludedClauses := ["art6_1_implied_renewal_judgment"] }
  overrides       := []
  slots           := []
  effect          := .power "tenant" "landlord" "do:invoke_art6_2_termination_mutatis_mutandis"
  validityEffect  := none
}

/-- 제6조의3 제5항·제6항: 실거주 허위 거절 후 제3자 임대 시 법정 손해배상 책임 및 3중 하한 산정 -/
def rule_RULE_HL_6_3_5 : StatutoryRule String String := {
  id              := "RULE-HL-6_3-5"
  title           := "실거주 허위 거절 후 제3자 임대 시 법정 손해배상 책임 및 3중 하한 산정"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_6_3_5_6
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := [slot_HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY]
  effect          := .duty "landlord" "tenant" "do:pay_statutory_max_three_formula_damages"
  validityEffect  := none
}

/-- 제7조 제1항·제2항: 차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한) -/
def rule_RULE_HL_7_1 : StatutoryRule String String := {
  id              := "RULE-HL-7-1"
  title           := "차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_7_1_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := [slot_HL_SLOT_7_1_INAPPROPRIATE_RENT]
  effect          := .power "landlord" "tenant" "do:increase_rent_within_5_percent_cap[maxFractionDenominator=20,waitYears=1]"
  validityEffect  := none
}

/-- 제7조 제1항·제2항: 차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용) -/
def rule_RULE_HL_7_1_REDUCE : StatutoryRule String String := {
  id              := "RULE-HL-7-1-REDUCE"
  title           := "차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_7_1_2
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := [slot_HL_SLOT_7_1_INAPPROPRIATE_RENT]
  effect          := .power "tenant" "landlord" "do:reduce_rent_or_deposit"
  validityEffect  := none
}

/-- 제8조 제1항·제3항: 소액임차인 최우선변제권 (대통령령 위임 근거 조항) -/
def rule_RULE_HL_8_1 : StatutoryRule String String := {
  id              := "RULE-HL-8-1"
  title           := "소액임차인 최우선변제권 (대통령령 위임 근거 조항)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_8_1_3
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .claim "tenant" "auctionCourt" "do:super_priority_deposit_repayment"
  validityEffect  := none
}

/-- 제10조: 편면적 강행규정 (임차인 불리 위법 약정 부분 무효) -/
def rule_RULE_HL_10 : StatutoryRule String String := {
  id              := "RULE-HL-10"
  title           := "편면적 강행규정 (임차인 불리 위법 약정 부분 무효)"
  rank            := .statute
  regime          := .protectiveTeleological
  source          := src_HL_ART_10
  delegatedFrom   := none
  mandatory       := true
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .disability "landlord" "tenant" "do:enforce_tenant_unfavorable_waiver"
  validityEffect  := some .void
}

def allRules : List (StatutoryRule String String) := [rule_RULE_HL_3_1, rule_RULE_HL_3_4, rule_RULE_HL_3_2_2, rule_RULE_HL_3_3_1_APPLY, rule_RULE_HL_3_3_1_ORDER, rule_RULE_HL_3_3_5_ACQUIRE, rule_RULE_HL_3_3_5_PRESERVE, rule_RULE_HL_3_3_6, rule_RULE_HL_4_1, rule_RULE_HL_4_2, rule_RULE_HL_6_1, rule_RULE_HL_6_2, rule_RULE_HL_6_2_1, rule_RULE_HL_6_3_1, rule_RULE_HL_6_3_4, rule_RULE_HL_6_3_5, rule_RULE_HL_7_1, rule_RULE_HL_7_1_REDUCE, rule_RULE_HL_8_1, rule_RULE_HL_10]

/-! ## 5. Declarative Quantitative Formulas (ValueExpr) -/

/-- RULE-HL-6_3-5 (제6조의3 제5항·제6항): 제6조의3 제6항 법정 손해배상액 (1·2·3호 중 최댓값) [KRW] -/
def calc_RULE_HL_6_3_5_statutoryDamagesWon (actualDamagesWon : Int) (monthlyConvertedRentWon : Int) (thirdPartyMonthlyRentDiffWon : Int) : Int :=
  (intMax (intMax (monthlyConvertedRentWon * (3 : Int)) ((intMax (0 : Int) thirdPartyMonthlyRentDiffWon) * (24 : Int))) (intMax (0 : Int) actualDamagesWon))

/-- RULE-HL-7-1 (제7조 제1항·제2항): 제7조 제2항 최대 증액 가능액 (법정 5% 및 시·도 조례 상한 중 최소, 원단위 절사) [KRW] -/
def calc_RULE_HL_7_1_maxRentIncreaseWon (currentRentWon : Int) (localOrdinanceCapBps : Int) : Int :=
  (if (localOrdinanceCapBps >= (0 : Int)) then (intMin (intFloorDiv currentRentWon (20 : Int)) (intFloorDiv (currentRentWon * localOrdinanceCapBps) (10000 : Int))) else (intFloorDiv currentRentWon (20 : Int)))

/-- RULE-HL-7-1 (제7조 제1항·제2항): 제7조 제2항 증액 후 최대 차임·보증금 (원단위 절사) [KRW] -/
def calc_RULE_HL_7_1_maxRentAfterIncreaseWon (currentRentWon : Int) (localOrdinanceCapBps : Int) : Int :=
  (currentRentWon + (if (localOrdinanceCapBps >= (0 : Int)) then (intMin (intFloorDiv currentRentWon (20 : Int)) (intFloorDiv (currentRentWon * localOrdinanceCapBps) (10000 : Int))) else (intFloorDiv currentRentWon (20 : Int))))

/-! ## 5b. Projected 4-Layer Rule Evaluators (End-to-End Rule Semantics) -/

/-- RULE-HL-3-1 (제3조 제1항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_3_1 where
  housingDelivered : EpistemicInput := .omitted
  residentRegistrationFiled : EpistemicInput := .omitted
  temporal_nextDay_housingDeliveryDate_residentRegistrationDate_asOf_asOf : Option Bool := none
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_1 (inp : Input_RULE_HL_3_1) : Truth3 :=
  (k3And [(inp.housingDelivered.evalEpistemic none), (inp.residentRegistrationFiled.evalEpistemic none), (optBoolToTruth3 inp.temporal_nextDay_housingDeliveryDate_residentRegistrationDate_asOf_asOf)])

def evalExceptionsEpistemic_RULE_HL_3_1 (_ : Input_RULE_HL_3_1) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_3_1 (inp : Input_RULE_HL_3_1) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_1 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_1 inp))

def evalPreconditionsAdjudicative_RULE_HL_3_1 (inp : Input_RULE_HL_3_1) : Truth3 :=
  (k3And [(inp.housingDelivered.evalAdjudicative none none "tenant" .preconditions false none), (inp.residentRegistrationFiled.evalAdjudicative none none "tenant" .preconditions false none), (optBoolToTruth3 inp.temporal_nextDay_housingDeliveryDate_residentRegistrationDate_asOf_asOf)])

def evalExceptionsAdjudicative_RULE_HL_3_1 (_ : Input_RULE_HL_3_1) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_3_1 (inp : Input_RULE_HL_3_1) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_1 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_1 inp))

def evalBurdenActive_RULE_HL_3_1 (inp : Input_RULE_HL_3_1) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_1 inp) (evalExceptionsAdjudicative_RULE_HL_3_1 inp)

/-- RULE-HL-3-4 (제3조 제4항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_3_4 where
  hasEvent_housingDelivered : Bool := false
  hasEvent_housingDeliveryDate : Bool := false
  hasEvent_leaseholdRegistrationCompleted : Bool := false
  hasEvent_residentRegistrationDate : Bool := false
  hasEvent_residentRegistrationFiled : Bool := false
  hasOpposingPower : EpistemicInput := .omitted
  j_institutionalFact_opposing_power_tenant_house_ : Truth3 := .tUnknown
  ownershipTransferred : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_4 (inp : Input_RULE_HL_3_4) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_housingDelivered || inp.hasEvent_residentRegistrationFiled || inp.hasEvent_housingDeliveryDate || inp.hasEvent_residentRegistrationDate || inp.hasEvent_leaseholdRegistrationCompleted) inp.j_institutionalFact_opposing_power_tenant_house_ (k3Or [inp.j_institutionalFact_opposing_power_tenant_house_, (inp.hasOpposingPower.evalEpistemic none)])), (inp.ownershipTransferred.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_3_4 (_ : Input_RULE_HL_3_4) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_3_4 (inp : Input_RULE_HL_3_4) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_4 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_4 inp))

def evalPreconditionsAdjudicative_RULE_HL_3_4 (inp : Input_RULE_HL_3_4) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_housingDelivered || inp.hasEvent_residentRegistrationFiled || inp.hasEvent_housingDeliveryDate || inp.hasEvent_residentRegistrationDate || inp.hasEvent_leaseholdRegistrationCompleted) inp.j_institutionalFact_opposing_power_tenant_house_ (k3Or [inp.j_institutionalFact_opposing_power_tenant_house_, (inp.hasOpposingPower.evalAdjudicative none none "tenant" .preconditions false none)])), (inp.ownershipTransferred.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_3_4 (_ : Input_RULE_HL_3_4) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_3_4 (inp : Input_RULE_HL_3_4) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_4 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_4 inp))

def evalBurdenActive_RULE_HL_3_4 (inp : Input_RULE_HL_3_4) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_4 inp) (evalExceptionsAdjudicative_RULE_HL_3_4 inp)

/-- RULE-HL-3_2-2 (제3조의2 제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_3_2_2 where
  auctionOrPublicSale : EpistemicInput := .omitted
  hasEvent_housingDelivered : Bool := false
  hasEvent_housingDeliveryDate : Bool := false
  hasEvent_leaseholdRegistrationCompleted : Bool := false
  hasEvent_residentRegistrationDate : Bool := false
  hasEvent_residentRegistrationFiled : Bool := false
  hasFixedDate : EpistemicInput := .omitted
  hasOpposingPower : EpistemicInput := .omitted
  j_institutionalFact_opposing_power_tenant_house_ : Truth3 := .tUnknown
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_2_2 (inp : Input_RULE_HL_3_2_2) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_housingDelivered || inp.hasEvent_residentRegistrationFiled || inp.hasEvent_housingDeliveryDate || inp.hasEvent_residentRegistrationDate || inp.hasEvent_leaseholdRegistrationCompleted) inp.j_institutionalFact_opposing_power_tenant_house_ (k3Or [inp.j_institutionalFact_opposing_power_tenant_house_, (inp.hasOpposingPower.evalEpistemic none)])), (inp.hasFixedDate.evalEpistemic none), (inp.auctionOrPublicSale.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_3_2_2 (_ : Input_RULE_HL_3_2_2) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_3_2_2 (inp : Input_RULE_HL_3_2_2) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_2_2 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_2_2 inp))

def evalPreconditionsAdjudicative_RULE_HL_3_2_2 (inp : Input_RULE_HL_3_2_2) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_housingDelivered || inp.hasEvent_residentRegistrationFiled || inp.hasEvent_housingDeliveryDate || inp.hasEvent_residentRegistrationDate || inp.hasEvent_leaseholdRegistrationCompleted) inp.j_institutionalFact_opposing_power_tenant_house_ (k3Or [inp.j_institutionalFact_opposing_power_tenant_house_, (inp.hasOpposingPower.evalAdjudicative none none "tenant" .preconditions false none)])), (inp.hasFixedDate.evalAdjudicative none none "tenant" .preconditions false none), (inp.auctionOrPublicSale.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_3_2_2 (_ : Input_RULE_HL_3_2_2) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_3_2_2 (inp : Input_RULE_HL_3_2_2) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_2_2 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_2_2 inp))

def evalBurdenActive_RULE_HL_3_2_2 (inp : Input_RULE_HL_3_2_2) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_2_2 inp) (evalExceptionsAdjudicative_RULE_HL_3_2_2 inp)

/-- RULE-HL-3_3-1-APPLY (제3조의3 제1항·제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_3_3_1_APPLY where
  causePrimaFacieShown : EpistemicInput := .omitted
  depositUnreturned : EpistemicInput := .omitted
  leaseEnded : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_3_1_APPLY (inp : Input_RULE_HL_3_3_1_APPLY) : Truth3 :=
  (k3And [(inp.leaseEnded.evalEpistemic none), (inp.depositUnreturned.evalEpistemic none), (inp.causePrimaFacieShown.evalEpistemic (some .primaFacie))])

def evalExceptionsEpistemic_RULE_HL_3_3_1_APPLY (_ : Input_RULE_HL_3_3_1_APPLY) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_3_3_1_APPLY (inp : Input_RULE_HL_3_3_1_APPLY) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_3_1_APPLY inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_3_1_APPLY inp))

def evalPreconditionsAdjudicative_RULE_HL_3_3_1_APPLY (inp : Input_RULE_HL_3_3_1_APPLY) : Truth3 :=
  (k3And [(inp.leaseEnded.evalAdjudicative none none "tenant" .preconditions false none), (inp.depositUnreturned.evalAdjudicative none none "tenant" .preconditions false none), (inp.causePrimaFacieShown.evalAdjudicative (some .primaFacie) (some "tenant") "tenant" .preconditions false (some .proponent))])

def evalExceptionsAdjudicative_RULE_HL_3_3_1_APPLY (_ : Input_RULE_HL_3_3_1_APPLY) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_3_3_1_APPLY (inp : Input_RULE_HL_3_3_1_APPLY) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_3_1_APPLY inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_3_1_APPLY inp))

def evalBurdenActive_RULE_HL_3_3_1_APPLY (inp : Input_RULE_HL_3_3_1_APPLY) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_3_1_APPLY inp) (evalExceptionsAdjudicative_RULE_HL_3_3_1_APPLY inp)

/-- RULE-HL-3_3-1-ORDER (제3조의3 제1항·제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_3_3_1_ORDER where
  causePrimaFacieShown : EpistemicInput := .omitted
  leaseholdRegApplicationFiled : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_3_1_ORDER (inp : Input_RULE_HL_3_3_1_ORDER) : Truth3 :=
  (k3And [(inp.leaseholdRegApplicationFiled.evalEpistemic none), (inp.causePrimaFacieShown.evalEpistemic (some .primaFacie))])

def evalExceptionsEpistemic_RULE_HL_3_3_1_ORDER (_ : Input_RULE_HL_3_3_1_ORDER) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_3_3_1_ORDER (inp : Input_RULE_HL_3_3_1_ORDER) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_3_1_ORDER inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_3_1_ORDER inp))

def evalPreconditionsAdjudicative_RULE_HL_3_3_1_ORDER (inp : Input_RULE_HL_3_3_1_ORDER) : Truth3 :=
  (k3And [(inp.leaseholdRegApplicationFiled.evalAdjudicative none none "tenant" .preconditions false none), (inp.causePrimaFacieShown.evalAdjudicative (some .primaFacie) (some "tenant") "tenant" .preconditions false (some .proponent))])

def evalExceptionsAdjudicative_RULE_HL_3_3_1_ORDER (_ : Input_RULE_HL_3_3_1_ORDER) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_3_3_1_ORDER (inp : Input_RULE_HL_3_3_1_ORDER) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_3_1_ORDER inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_3_1_ORDER inp))

def evalBurdenActive_RULE_HL_3_3_1_ORDER (inp : Input_RULE_HL_3_3_1_ORDER) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_3_1_ORDER inp) (evalExceptionsAdjudicative_RULE_HL_3_3_1_ORDER inp)

/-- RULE-HL-3_3-5-ACQUIRE (제3조의3 제5항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_3_3_5_ACQUIRE where
  isPriorRegisteredTenant : EpistemicInput := .omitted
  leaseholdRegistrationCompleted : EpistemicInput := .omitted
  subsequentToLeaseholdRegOrder : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_3_5_ACQUIRE (inp : Input_RULE_HL_3_3_5_ACQUIRE) : Truth3 :=
  (k3And [(inp.leaseholdRegistrationCompleted.evalEpistemic none), (k3Not (inp.isPriorRegisteredTenant.evalEpistemic none))])

def evalExceptionsEpistemic_RULE_HL_3_3_5_ACQUIRE (inp : Input_RULE_HL_3_3_5_ACQUIRE) : Truth3 :=
  (inp.subsequentToLeaseholdRegOrder.evalEpistemic none)

def evalEpistemic_RULE_HL_3_3_5_ACQUIRE (inp : Input_RULE_HL_3_3_5_ACQUIRE) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_3_5_ACQUIRE inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_3_5_ACQUIRE inp))

def evalPreconditionsAdjudicative_RULE_HL_3_3_5_ACQUIRE (inp : Input_RULE_HL_3_3_5_ACQUIRE) : Truth3 :=
  (k3And [(inp.leaseholdRegistrationCompleted.evalAdjudicative none none "tenant" .preconditions false none), (k3Not (inp.isPriorRegisteredTenant.evalAdjudicative none none "tenant" .preconditions true none))])

def evalExceptionsAdjudicative_RULE_HL_3_3_5_ACQUIRE (inp : Input_RULE_HL_3_3_5_ACQUIRE) : Truth3 :=
  (inp.subsequentToLeaseholdRegOrder.evalAdjudicative none none "tenant" .exceptions false none)

def evalAdjudicative_RULE_HL_3_3_5_ACQUIRE (inp : Input_RULE_HL_3_3_5_ACQUIRE) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_3_5_ACQUIRE inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_3_5_ACQUIRE inp))

def evalBurdenActive_RULE_HL_3_3_5_ACQUIRE (inp : Input_RULE_HL_3_3_5_ACQUIRE) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_3_5_ACQUIRE inp) (evalExceptionsAdjudicative_RULE_HL_3_3_5_ACQUIRE inp)

/-- RULE-HL-3_3-5-PRESERVE (제3조의3 제5항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_3_3_5_PRESERVE where
  isPriorRegisteredTenant : EpistemicInput := .omitted
  leaseholdRegistrationCompleted : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_3_5_PRESERVE (inp : Input_RULE_HL_3_3_5_PRESERVE) : Truth3 :=
  (k3And [(inp.leaseholdRegistrationCompleted.evalEpistemic none), (inp.isPriorRegisteredTenant.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_3_3_5_PRESERVE (_ : Input_RULE_HL_3_3_5_PRESERVE) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_3_3_5_PRESERVE (inp : Input_RULE_HL_3_3_5_PRESERVE) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_3_5_PRESERVE inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_3_5_PRESERVE inp))

def evalPreconditionsAdjudicative_RULE_HL_3_3_5_PRESERVE (inp : Input_RULE_HL_3_3_5_PRESERVE) : Truth3 :=
  (k3And [(inp.leaseholdRegistrationCompleted.evalAdjudicative none none "tenant" .preconditions false none), (inp.isPriorRegisteredTenant.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_3_3_5_PRESERVE (_ : Input_RULE_HL_3_3_5_PRESERVE) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_3_3_5_PRESERVE (inp : Input_RULE_HL_3_3_5_PRESERVE) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_3_5_PRESERVE inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_3_5_PRESERVE inp))

def evalBurdenActive_RULE_HL_3_3_5_PRESERVE (inp : Input_RULE_HL_3_3_5_PRESERVE) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_3_5_PRESERVE inp) (evalExceptionsAdjudicative_RULE_HL_3_3_5_PRESERVE inp)

/-- RULE-HL-3_3-6 (제3조의3 제6항): Projected 4-Layer Rule Input (proponent: auctionCourt) -/
structure Input_RULE_HL_3_3_6 where
  leaseholdRegistrationCompleted : EpistemicInput := .omitted
  subsequentToLeaseholdRegOrder : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_3_3_6 (inp : Input_RULE_HL_3_3_6) : Truth3 :=
  (k3And [(inp.leaseholdRegistrationCompleted.evalEpistemic none), (inp.subsequentToLeaseholdRegOrder.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_3_3_6 (_ : Input_RULE_HL_3_3_6) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_3_3_6 (inp : Input_RULE_HL_3_3_6) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_3_3_6 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_3_3_6 inp))

def evalPreconditionsAdjudicative_RULE_HL_3_3_6 (inp : Input_RULE_HL_3_3_6) : Truth3 :=
  (k3And [(inp.leaseholdRegistrationCompleted.evalAdjudicative none none "auctionCourt" .preconditions false none), (inp.subsequentToLeaseholdRegOrder.evalAdjudicative none none "auctionCourt" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_3_3_6 (_ : Input_RULE_HL_3_3_6) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_3_3_6 (inp : Input_RULE_HL_3_3_6) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_3_3_6 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_3_3_6 inp))

def evalBurdenActive_RULE_HL_3_3_6 (inp : Input_RULE_HL_3_3_6) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_3_3_6 inp) (evalExceptionsAdjudicative_RULE_HL_3_3_6 inp)

/-- RULE-HL-4-1 (제4조 제1항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_4_1 where
  contractTermMonths : NullableInt := .missing
  tenantClaimsShorterTermValid : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_4_1 (inp : Input_RULE_HL_4_1) : Truth3 :=
  (inp.contractTermMonths.evalIntCmpEpistemic none .lt (24 : Int))

def evalExceptionsEpistemic_RULE_HL_4_1 (inp : Input_RULE_HL_4_1) : Truth3 :=
  (inp.tenantClaimsShorterTermValid.evalEpistemic none)

def evalEpistemic_RULE_HL_4_1 (inp : Input_RULE_HL_4_1) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_4_1 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_4_1 inp))

def evalPreconditionsAdjudicative_RULE_HL_4_1 (inp : Input_RULE_HL_4_1) : Truth3 :=
  (inp.contractTermMonths.evalIntCmpAdjudicative none .lt (24 : Int) none "tenant" .preconditions false none)

def evalExceptionsAdjudicative_RULE_HL_4_1 (inp : Input_RULE_HL_4_1) : Truth3 :=
  (inp.tenantClaimsShorterTermValid.evalAdjudicative none none "tenant" .exceptions false none)

def evalAdjudicative_RULE_HL_4_1 (inp : Input_RULE_HL_4_1) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_4_1 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_4_1 inp))

def evalBurdenActive_RULE_HL_4_1 (inp : Input_RULE_HL_4_1) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_4_1 inp) (evalExceptionsAdjudicative_RULE_HL_4_1 inp)

/-- RULE-HL-4-2 (제4조 제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_4_2 where
  depositUnreturned : EpistemicInput := .omitted
  leaseEnded : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_4_2 (inp : Input_RULE_HL_4_2) : Truth3 :=
  (k3And [(inp.leaseEnded.evalEpistemic none), (inp.depositUnreturned.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_4_2 (_ : Input_RULE_HL_4_2) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_4_2 (inp : Input_RULE_HL_4_2) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_4_2 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_4_2 inp))

def evalPreconditionsAdjudicative_RULE_HL_4_2 (inp : Input_RULE_HL_4_2) : Truth3 :=
  (k3And [(inp.leaseEnded.evalAdjudicative none none "tenant" .preconditions false none), (inp.depositUnreturned.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_4_2 (_ : Input_RULE_HL_4_2) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_4_2 (inp : Input_RULE_HL_4_2) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_4_2 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_4_2 inp))

def evalBurdenActive_RULE_HL_4_2 (inp : Input_RULE_HL_4_2) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_4_2 inp) (evalExceptionsAdjudicative_RULE_HL_4_2 inp)

/-- RULE-HL-6-1 (제6조 제1항·제3항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_6_1 where
  landlordNotifiedIn6To2Months : EpistemicInput := .omitted
  overdueRentMonths : NullableInt := .missing
  slot_HL_SLOT_6_3_MATERIAL_BREACH : SlotInput := .undecided
  tenantNotifiedBefore2Months : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_6_1 (inp : Input_RULE_HL_6_1) : Truth3 :=
  (k3And [(k3Not (inp.landlordNotifiedIn6To2Months.evalEpistemic none)), (k3Not (inp.tenantNotifiedBefore2Months.evalEpistemic none))])

def evalExceptionsEpistemic_RULE_HL_6_1 (inp : Input_RULE_HL_6_1) : Truth3 :=
  (k3Or [(inp.overdueRentMonths.evalIntCmpEpistemic none .ge (2 : Int)), (inp.slot_HL_SLOT_6_3_MATERIAL_BREACH.evalEpistemic (some .highProbability))])

def evalEpistemic_RULE_HL_6_1 (inp : Input_RULE_HL_6_1) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_6_1 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_6_1 inp))

def evalPreconditionsAdjudicative_RULE_HL_6_1 (inp : Input_RULE_HL_6_1) : Truth3 :=
  (k3And [(k3Not (inp.landlordNotifiedIn6To2Months.evalAdjudicative none none "tenant" .preconditions true none)), (k3Not (inp.tenantNotifiedBefore2Months.evalAdjudicative none none "tenant" .preconditions true none))])

def evalExceptionsAdjudicative_RULE_HL_6_1 (inp : Input_RULE_HL_6_1) : Truth3 :=
  (k3Or [(inp.overdueRentMonths.evalIntCmpAdjudicative none .ge (2 : Int) none "tenant" .exceptions false none), (inp.slot_HL_SLOT_6_3_MATERIAL_BREACH.evalAdjudicative (some .highProbability) (some "landlord") "tenant" .exceptions false none)])

def evalAdjudicative_RULE_HL_6_1 (inp : Input_RULE_HL_6_1) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_6_1 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_6_1 inp))

def evalBurdenActive_RULE_HL_6_1 (inp : Input_RULE_HL_6_1) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_6_1 inp) (evalExceptionsAdjudicative_RULE_HL_6_1 inp)

/-- RULE-HL-6-2 (제6조 제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_6_2 where
  hasEvent_landlordNotifiedIn6To2Months : Bool := false
  hasEvent_overdueRentMonths : Bool := false
  hasEvent_tenantNotifiedBefore2Months : Bool := false
  j_institutionalFact_implied_lease_renewal_tenant_landlord_house_ : Truth3 := .tUnknown
  renewedByImpliedRenewal : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_6_2 (inp : Input_RULE_HL_6_2) : Truth3 :=
  (evalGuardedFallback (inp.hasEvent_landlordNotifiedIn6To2Months || inp.hasEvent_tenantNotifiedBefore2Months || inp.hasEvent_overdueRentMonths) inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_ (k3Or [inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_, (inp.renewedByImpliedRenewal.evalEpistemic none)]))

def evalExceptionsEpistemic_RULE_HL_6_2 (_ : Input_RULE_HL_6_2) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_6_2 (inp : Input_RULE_HL_6_2) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_6_2 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_6_2 inp))

def evalPreconditionsAdjudicative_RULE_HL_6_2 (inp : Input_RULE_HL_6_2) : Truth3 :=
  (evalGuardedFallback (inp.hasEvent_landlordNotifiedIn6To2Months || inp.hasEvent_tenantNotifiedBefore2Months || inp.hasEvent_overdueRentMonths) inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_ (k3Or [inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_, (inp.renewedByImpliedRenewal.evalAdjudicative none none "tenant" .preconditions false none)]))

def evalExceptionsAdjudicative_RULE_HL_6_2 (_ : Input_RULE_HL_6_2) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_6_2 (inp : Input_RULE_HL_6_2) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_6_2 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_6_2 inp))

def evalBurdenActive_RULE_HL_6_2 (inp : Input_RULE_HL_6_2) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_6_2 inp) (evalExceptionsAdjudicative_RULE_HL_6_2 inp)

/-- RULE-HL-6_2-1 (제6조의2 제1항·제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_6_2_1 where
  hasEvent_landlordNotifiedIn6To2Months : Bool := false
  hasEvent_overdueRentMonths : Bool := false
  hasEvent_tenantNotifiedBefore2Months : Bool := false
  j_institutionalFact_implied_lease_renewal_tenant_landlord_house_ : Truth3 := .tUnknown
  renewedByImpliedRenewal : EpistemicInput := .omitted
  temporal_periodElapsed_terminationNoticeReceiptDate_n_3_months_excStart_noHol_excExp_asOf_asOf : Option Bool := none
  tenantSentTerminationNotice : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_6_2_1 (inp : Input_RULE_HL_6_2_1) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_landlordNotifiedIn6To2Months || inp.hasEvent_tenantNotifiedBefore2Months || inp.hasEvent_overdueRentMonths) inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_ (k3Or [inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_, (inp.renewedByImpliedRenewal.evalEpistemic none)])), (inp.tenantSentTerminationNotice.evalEpistemic none), (optBoolToTruth3 inp.temporal_periodElapsed_terminationNoticeReceiptDate_n_3_months_excStart_noHol_excExp_asOf_asOf)])

def evalExceptionsEpistemic_RULE_HL_6_2_1 (_ : Input_RULE_HL_6_2_1) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_6_2_1 (inp : Input_RULE_HL_6_2_1) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_6_2_1 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_6_2_1 inp))

def evalPreconditionsAdjudicative_RULE_HL_6_2_1 (inp : Input_RULE_HL_6_2_1) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_landlordNotifiedIn6To2Months || inp.hasEvent_tenantNotifiedBefore2Months || inp.hasEvent_overdueRentMonths) inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_ (k3Or [inp.j_institutionalFact_implied_lease_renewal_tenant_landlord_house_, (inp.renewedByImpliedRenewal.evalAdjudicative none none "tenant" .preconditions false none)])), (inp.tenantSentTerminationNotice.evalAdjudicative none none "tenant" .preconditions false none), (optBoolToTruth3 inp.temporal_periodElapsed_terminationNoticeReceiptDate_n_3_months_excStart_noHol_excExp_asOf_asOf)])

def evalExceptionsAdjudicative_RULE_HL_6_2_1 (_ : Input_RULE_HL_6_2_1) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_6_2_1 (inp : Input_RULE_HL_6_2_1) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_6_2_1 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_6_2_1 inp))

def evalBurdenActive_RULE_HL_6_2_1 (inp : Input_RULE_HL_6_2_1) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_6_2_1 inp) (evalExceptionsAdjudicative_RULE_HL_6_2_1 inp)

/-- RULE-HL-6_3-1 (제6조의3 제1항·제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_6_3_1 where
  agreedCompensation : EpistemicInput := .omitted
  demolitionOrReconstruction : EpistemicInput := .omitted
  fraudulentLease : EpistemicInput := .omitted
  grossNegligenceDamage : EpistemicInput := .omitted
  hasEvent_leaseExpiryDate : Bool := false
  hasEvent_renewalDemandDate : Bool := false
  housingDestroyed : EpistemicInput := .omitted
  monthsBeforeExpiry : NullableInt := .missing
  overdueRentMonths : NullableInt := .missing
  renewalUsedCount : NullableInt := .missing
  slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE : SlotInput := .undecided
  slot_HL_SLOT_6_3_1_9_SERIOUS_REASON : SlotInput := .undecided
  temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 : Option Bool := none
  tenantDemandedRenewal : EpistemicInput := .omitted
  unauthorizedSublease : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_6_3_1 (inp : Input_RULE_HL_6_3_1) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_leaseExpiryDate || inp.hasEvent_renewalDemandDate) (optBoolToTruth3 inp.temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2) (k3And [(inp.monthsBeforeExpiry.evalIntCmpEpistemic none .ge (2 : Int)), (inp.monthsBeforeExpiry.evalIntCmpEpistemic none .le (6 : Int))])), (inp.renewalUsedCount.evalIntCmpEpistemic none .lt (1 : Int)), (inp.tenantDemandedRenewal.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_6_3_1 (inp : Input_RULE_HL_6_3_1) : Truth3 :=
  (k3Or [(inp.overdueRentMonths.evalIntCmpEpistemic none .ge (2 : Int)), (inp.fraudulentLease.evalEpistemic none), (inp.agreedCompensation.evalEpistemic none), (inp.unauthorizedSublease.evalEpistemic none), (inp.grossNegligenceDamage.evalEpistemic none), (inp.housingDestroyed.evalEpistemic none), (inp.demolitionOrReconstruction.evalEpistemic none), (inp.slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE.evalEpistemic (some .highProbability)), (inp.slot_HL_SLOT_6_3_1_9_SERIOUS_REASON.evalEpistemic (some .highProbability))])

def evalEpistemic_RULE_HL_6_3_1 (inp : Input_RULE_HL_6_3_1) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_6_3_1 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_6_3_1 inp))

def evalPreconditionsAdjudicative_RULE_HL_6_3_1 (inp : Input_RULE_HL_6_3_1) : Truth3 :=
  (k3And [(evalGuardedFallback (inp.hasEvent_leaseExpiryDate || inp.hasEvent_renewalDemandDate) (optBoolToTruth3 inp.temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2) (k3And [(inp.monthsBeforeExpiry.evalIntCmpAdjudicative none .ge (2 : Int) none "tenant" .preconditions false none), (inp.monthsBeforeExpiry.evalIntCmpAdjudicative none .le (6 : Int) none "tenant" .preconditions false none)])), (inp.renewalUsedCount.evalIntCmpAdjudicative none .lt (1 : Int) none "tenant" .preconditions false none), (inp.tenantDemandedRenewal.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_6_3_1 (inp : Input_RULE_HL_6_3_1) : Truth3 :=
  (k3Or [(inp.overdueRentMonths.evalIntCmpAdjudicative none .ge (2 : Int) none "tenant" .exceptions false none), (inp.fraudulentLease.evalAdjudicative none none "tenant" .exceptions false none), (inp.agreedCompensation.evalAdjudicative none none "tenant" .exceptions false none), (inp.unauthorizedSublease.evalAdjudicative none none "tenant" .exceptions false none), (inp.grossNegligenceDamage.evalAdjudicative none none "tenant" .exceptions false none), (inp.housingDestroyed.evalAdjudicative none none "tenant" .exceptions false none), (inp.demolitionOrReconstruction.evalAdjudicative none none "tenant" .exceptions false none), (inp.slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE.evalAdjudicative (some .highProbability) (some "landlord") "tenant" .exceptions false none), (inp.slot_HL_SLOT_6_3_1_9_SERIOUS_REASON.evalAdjudicative (some .highProbability) (some "landlord") "tenant" .exceptions false none)])

def evalAdjudicative_RULE_HL_6_3_1 (inp : Input_RULE_HL_6_3_1) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_6_3_1 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_6_3_1 inp))

def evalBurdenActive_RULE_HL_6_3_1 (inp : Input_RULE_HL_6_3_1) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_6_3_1 inp) (evalExceptionsAdjudicative_RULE_HL_6_3_1 inp)

/-- RULE-HL-6_3-4 (제6조의3 제4항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_6_3_4 where
  renewedByDemand : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_6_3_4 (inp : Input_RULE_HL_6_3_4) : Truth3 :=
  (inp.renewedByDemand.evalEpistemic none)

def evalExceptionsEpistemic_RULE_HL_6_3_4 (_ : Input_RULE_HL_6_3_4) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_6_3_4 (inp : Input_RULE_HL_6_3_4) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_6_3_4 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_6_3_4 inp))

def evalPreconditionsAdjudicative_RULE_HL_6_3_4 (inp : Input_RULE_HL_6_3_4) : Truth3 :=
  (inp.renewedByDemand.evalAdjudicative none none "tenant" .preconditions false none)

def evalExceptionsAdjudicative_RULE_HL_6_3_4 (_ : Input_RULE_HL_6_3_4) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_6_3_4 (inp : Input_RULE_HL_6_3_4) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_6_3_4 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_6_3_4 inp))

def evalBurdenActive_RULE_HL_6_3_4 (inp : Input_RULE_HL_6_3_4) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_6_3_4 inp) (evalExceptionsAdjudicative_RULE_HL_6_3_4 inp)

/-- RULE-HL-6_3-5 (제6조의3 제5항·제6항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_6_3_5 where
  leasedToThirdPartyBefore2Years : EpistemicInput := .omitted
  refusedUnderActualResidence : EpistemicInput := .omitted
  slot_HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY : SlotInput := .undecided
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_6_3_5 (inp : Input_RULE_HL_6_3_5) : Truth3 :=
  (k3And [(inp.refusedUnderActualResidence.evalEpistemic none), (inp.leasedToThirdPartyBefore2Years.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_6_3_5 (inp : Input_RULE_HL_6_3_5) : Truth3 :=
  (inp.slot_HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY.evalEpistemic (some .highProbability))

def evalEpistemic_RULE_HL_6_3_5 (inp : Input_RULE_HL_6_3_5) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_6_3_5 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_6_3_5 inp))

def evalPreconditionsAdjudicative_RULE_HL_6_3_5 (inp : Input_RULE_HL_6_3_5) : Truth3 :=
  (k3And [(inp.refusedUnderActualResidence.evalAdjudicative none none "tenant" .preconditions false none), (inp.leasedToThirdPartyBefore2Years.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_6_3_5 (inp : Input_RULE_HL_6_3_5) : Truth3 :=
  (inp.slot_HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY.evalAdjudicative (some .highProbability) (some "landlord") "tenant" .exceptions false none)

def evalAdjudicative_RULE_HL_6_3_5 (inp : Input_RULE_HL_6_3_5) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_6_3_5 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_6_3_5 inp))

def evalBurdenActive_RULE_HL_6_3_5 (inp : Input_RULE_HL_6_3_5) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_6_3_5 inp) (evalExceptionsAdjudicative_RULE_HL_6_3_5 inp)

/-- RULE-HL-7-1 (제7조 제1항·제2항): Projected 4-Layer Rule Input (proponent: landlord) -/
structure Input_RULE_HL_7_1 where
  currentRentWon : NullableInt := .missing
  hasEvent_currentRentWon : Bool := false
  hasEvent_lastRentAgreementOrIncreaseDate : Bool := false
  hasEvent_requestedRentWon : Bool := false
  localOrdinanceCapBps : NullableInt := .missing
  monthsSinceLastIncrease : NullableInt := .missing
  requestedIncreaseRatioPct : NullableInt := .missing
  requestedRentWon : NullableInt := .missing
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT : SlotInput := .undecided
  temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf : Option Bool := none
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_7_1 (inp : Input_RULE_HL_7_1) : Truth3 :=
  (k3And [(inp.slot_HL_SLOT_7_1_INAPPROPRIATE_RENT.evalEpistemic (some .highProbability)), (evalGuardedFallback (inp.hasEvent_lastRentAgreementOrIncreaseDate) (optBoolToTruth3 inp.temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf) (inp.monthsSinceLastIncrease.evalIntCmpEpistemic none .ge (12 : Int))), (evalGuardedFallback ((inp.currentRentWon.isPresent || inp.hasEvent_currentRentWon) || (inp.requestedRentWon.isPresent || inp.hasEvent_requestedRentWon)) (k3And [(approxBoolToTruth3 (aiGe inp.requestedRentWon.toApproxInt inp.currentRentWon.toApproxInt)), (approxBoolToTruth3 (aiLe inp.requestedRentWon.toApproxInt (aiAdd inp.currentRentWon.toApproxInt (aiIf (inp.localOrdinanceCapBps.evalNullCmpEpistemicApprox none .ne) (aiMin (aiFdiv inp.currentRentWon.toApproxInt (ApproxResult.ok (ApproxInt.exact (20 : Int)))) (aiFdiv (aiMul inp.currentRentWon.toApproxInt inp.localOrdinanceCapBps.toApproxInt) (ApproxResult.ok (ApproxInt.exact (10000 : Int))))) (aiFdiv inp.currentRentWon.toApproxInt (ApproxResult.ok (ApproxInt.exact (20 : Int))))))))]) (k3And [(inp.requestedIncreaseRatioPct.evalIntCmpEpistemic none .ge (0 : Int)), (approxBoolToTruth3 (aiLe (aiMul inp.requestedIncreaseRatioPct.toApproxInt (ApproxResult.ok (ApproxInt.exact (100 : Int)))) (aiIf (inp.localOrdinanceCapBps.evalNullCmpEpistemicApprox none .ne) (aiMin (ApproxResult.ok (ApproxInt.exact (500 : Int))) inp.localOrdinanceCapBps.toApproxInt) (ApproxResult.ok (ApproxInt.exact (500 : Int))))))]))])

def evalExceptionsEpistemic_RULE_HL_7_1 (_ : Input_RULE_HL_7_1) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_7_1 (inp : Input_RULE_HL_7_1) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_7_1 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_7_1 inp))

def evalPreconditionsAdjudicative_RULE_HL_7_1 (inp : Input_RULE_HL_7_1) : Truth3 :=
  (k3And [(inp.slot_HL_SLOT_7_1_INAPPROPRIATE_RENT.evalAdjudicative (some .highProbability) none "landlord" .preconditions false none), (evalGuardedFallback (inp.hasEvent_lastRentAgreementOrIncreaseDate) (optBoolToTruth3 inp.temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf) (inp.monthsSinceLastIncrease.evalIntCmpAdjudicative none .ge (12 : Int) none "landlord" .preconditions false none)), (evalGuardedFallback ((inp.currentRentWon.isPresent || inp.hasEvent_currentRentWon) || (inp.requestedRentWon.isPresent || inp.hasEvent_requestedRentWon)) (k3And [(approxBoolToTruth3 (aiGe inp.requestedRentWon.toApproxInt inp.currentRentWon.toApproxInt)), (approxBoolToTruth3 (aiLe inp.requestedRentWon.toApproxInt (aiAdd inp.currentRentWon.toApproxInt (aiIf (inp.localOrdinanceCapBps.evalNullCmpEpistemicApprox none .ne) (aiMin (aiFdiv inp.currentRentWon.toApproxInt (ApproxResult.ok (ApproxInt.exact (20 : Int)))) (aiFdiv (aiMul inp.currentRentWon.toApproxInt inp.localOrdinanceCapBps.toApproxInt) (ApproxResult.ok (ApproxInt.exact (10000 : Int))))) (aiFdiv inp.currentRentWon.toApproxInt (ApproxResult.ok (ApproxInt.exact (20 : Int))))))))]) (k3And [(inp.requestedIncreaseRatioPct.evalIntCmpAdjudicative none .ge (0 : Int) none "landlord" .preconditions false none), (approxBoolToTruth3 (aiLe (aiMul inp.requestedIncreaseRatioPct.toApproxInt (ApproxResult.ok (ApproxInt.exact (100 : Int)))) (aiIf (inp.localOrdinanceCapBps.evalNullCmpEpistemicApprox none .ne) (aiMin (ApproxResult.ok (ApproxInt.exact (500 : Int))) inp.localOrdinanceCapBps.toApproxInt) (ApproxResult.ok (ApproxInt.exact (500 : Int))))))]))])

def evalExceptionsAdjudicative_RULE_HL_7_1 (_ : Input_RULE_HL_7_1) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_7_1 (inp : Input_RULE_HL_7_1) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_7_1 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_7_1 inp))

def evalBurdenActive_RULE_HL_7_1 (inp : Input_RULE_HL_7_1) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_7_1 inp) (evalExceptionsAdjudicative_RULE_HL_7_1 inp)

/-- RULE-HL-7-1-REDUCE (제7조 제1항·제2항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_7_1_REDUCE where
  requestingRentReduction : EpistemicInput := .omitted
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT : SlotInput := .undecided
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_7_1_REDUCE (inp : Input_RULE_HL_7_1_REDUCE) : Truth3 :=
  (k3And [(inp.slot_HL_SLOT_7_1_INAPPROPRIATE_RENT.evalEpistemic (some .highProbability)), (inp.requestingRentReduction.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_7_1_REDUCE (_ : Input_RULE_HL_7_1_REDUCE) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_7_1_REDUCE (inp : Input_RULE_HL_7_1_REDUCE) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_7_1_REDUCE inp) (k3Not (evalExceptionsEpistemic_RULE_HL_7_1_REDUCE inp))

def evalPreconditionsAdjudicative_RULE_HL_7_1_REDUCE (inp : Input_RULE_HL_7_1_REDUCE) : Truth3 :=
  (k3And [(inp.slot_HL_SLOT_7_1_INAPPROPRIATE_RENT.evalAdjudicative (some .highProbability) none "tenant" .preconditions false none), (inp.requestingRentReduction.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_7_1_REDUCE (_ : Input_RULE_HL_7_1_REDUCE) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_7_1_REDUCE (inp : Input_RULE_HL_7_1_REDUCE) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_7_1_REDUCE inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_7_1_REDUCE inp))

def evalBurdenActive_RULE_HL_7_1_REDUCE (inp : Input_RULE_HL_7_1_REDUCE) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_7_1_REDUCE inp) (evalExceptionsAdjudicative_RULE_HL_7_1_REDUCE inp)

/-- RULE-HL-8-1 (제8조 제1항·제3항): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_8_1 where
  hasOpposingPowerBeforeAuctionReg : EpistemicInput := .omitted
  withinDecreeSmallTenantThreshold : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_8_1 (inp : Input_RULE_HL_8_1) : Truth3 :=
  (k3And [(inp.hasOpposingPowerBeforeAuctionReg.evalEpistemic none), (inp.withinDecreeSmallTenantThreshold.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_8_1 (_ : Input_RULE_HL_8_1) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_8_1 (inp : Input_RULE_HL_8_1) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_8_1 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_8_1 inp))

def evalPreconditionsAdjudicative_RULE_HL_8_1 (inp : Input_RULE_HL_8_1) : Truth3 :=
  (k3And [(inp.hasOpposingPowerBeforeAuctionReg.evalAdjudicative none none "tenant" .preconditions false none), (inp.withinDecreeSmallTenantThreshold.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_8_1 (_ : Input_RULE_HL_8_1) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_8_1 (inp : Input_RULE_HL_8_1) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_8_1 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_8_1 inp))

def evalBurdenActive_RULE_HL_8_1 (inp : Input_RULE_HL_8_1) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_8_1 inp) (evalExceptionsAdjudicative_RULE_HL_8_1 inp)

/-- RULE-HL-10 (제10조): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_10 where
  clauseUnfavorableToTenant : EpistemicInput := .omitted
  clauseViolatesHousingLeaseAct : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_10 (inp : Input_RULE_HL_10) : Truth3 :=
  (k3And [(inp.clauseViolatesHousingLeaseAct.evalEpistemic none), (inp.clauseUnfavorableToTenant.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_HL_10 (_ : Input_RULE_HL_10) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_HL_10 (inp : Input_RULE_HL_10) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_10 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_10 inp))

def evalPreconditionsAdjudicative_RULE_HL_10 (inp : Input_RULE_HL_10) : Truth3 :=
  (k3And [(inp.clauseViolatesHousingLeaseAct.evalAdjudicative none none "tenant" .preconditions false none), (inp.clauseUnfavorableToTenant.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_HL_10 (_ : Input_RULE_HL_10) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_HL_10 (inp : Input_RULE_HL_10) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_10 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_10 inp))

def evalBurdenActive_RULE_HL_10 (inp : Input_RULE_HL_10) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_10 inp) (evalExceptionsAdjudicative_RULE_HL_10 inp)

/-! ## 6. Auto-Generated Kernel Verification Theorems -/

theorem generated_rules_count : allRules.length = 20 := rfl

theorem generated_source_spans_count : allSourceSpans.length = 17 := rfl

theorem all_rules_hohfeld_correlative_involution :
    allRules.all (fun r => r.effect.correlative.correlative == r.effect) = true := by
  decide

theorem all_rules_hohfeld_opposite_involution :
    allRules.all (fun r => r.effect.opposite.opposite == r.effect) = true := by
  decide

end LexKernel.Generated.HousingLease
