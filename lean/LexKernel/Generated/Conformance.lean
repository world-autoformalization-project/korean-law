import LexKernel.Core
import LexKernel.Generated.CivilCode
import LexKernel.Generated.HousingLease
import LexKernel.Generated.HousingLeaseDecree

/-!
# LexKernel.Generated.Conformance — AUTO-GENERATED CROSS-BACKEND CONFORMANCE PROOFS (`TS ≡ Lean 4`)

Total kernel-verified conformance vectors: 30
Every theorem below is projected directly from TypeScript `evaluateRule` and verified by Lean 4 `by decide`.
DO NOT EDIT MANUALLY. Regenerate via `npm run sync-projections`.
-/

namespace LexKernel.Generated.Conformance

open LexKernel

private def conformanceSpan : SourceSpan := {
  statuteId     := "CONFORMANCE"
  articlePath   := "conformance"
  effectiveFrom := { year := 1970, month := 1, day := 1 }
  effectiveTo   := none
  verbatimHash  := ""
}

/-- CIVIL_618_ALL_PROVED (RULE-CIVIL-618): 사용·수익 약정과 차임 지급 약정 모두 충족 시 L1/L2 tTrue, L3 true -/
def vec_CIVIL_618_ALL_PROVED : LexKernel.Generated.CivilCode.Input_RULE_CIVIL_618 := {
  agreedRentPayment := .boolVal true
  agreedUseAndProfit := .boolVal true
}

theorem conformance_CIVIL_618_ALL_PROVED :
    LexKernel.Generated.CivilCode.evalEpistemic_RULE_CIVIL_618 vec_CIVIL_618_ALL_PROVED = .tTrue ∧
    LexKernel.Generated.CivilCode.evalAdjudicative_RULE_CIVIL_618 vec_CIVIL_618_ALL_PROVED = .tTrue ∧
    LexKernel.Generated.CivilCode.evalBurdenActive_RULE_CIVIL_618 vec_CIVIL_618_ALL_PROVED = true := by
  decide

/-- CIVIL_618_OMITTED_PRESERVES_UNKNOWN (RULE-CIVIL-618): 차임 지급 약정 미입력(undefined) 시 L1/L2 모두 tUnknown, L3 false -/
def vec_CIVIL_618_OMITTED_PRESERVES_UNKNOWN : LexKernel.Generated.CivilCode.Input_RULE_CIVIL_618 := {
  agreedRentPayment := .omitted
  agreedUseAndProfit := .boolVal true
}

theorem conformance_CIVIL_618_OMITTED_PRESERVES_UNKNOWN :
    LexKernel.Generated.CivilCode.evalEpistemic_RULE_CIVIL_618 vec_CIVIL_618_OMITTED_PRESERVES_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.CivilCode.evalAdjudicative_RULE_CIVIL_618 vec_CIVIL_618_OMITTED_PRESERVES_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.CivilCode.evalBurdenActive_RULE_CIVIL_618 vec_CIVIL_618_OMITTED_PRESERVES_UNKNOWN = false := by
  decide

/-- CIVIL_618_UNPROVEN_TENANT_NON_LIQUET (RULE-CIVIL-618): 임차인(proponent) 부담 요건이 명시적 unproven이면 L1 tUnknown, L2 tFalse, L3 false -/
def vec_CIVIL_618_UNPROVEN_TENANT_NON_LIQUET : LexKernel.Generated.CivilCode.Input_RULE_CIVIL_618 := {
  agreedRentPayment := .epistemic (.unproven "tenant" .highProbability)
  agreedUseAndProfit := .boolVal true
}

theorem conformance_CIVIL_618_UNPROVEN_TENANT_NON_LIQUET :
    LexKernel.Generated.CivilCode.evalEpistemic_RULE_CIVIL_618 vec_CIVIL_618_UNPROVEN_TENANT_NON_LIQUET = .tUnknown ∧
    LexKernel.Generated.CivilCode.evalAdjudicative_RULE_CIVIL_618 vec_CIVIL_618_UNPROVEN_TENANT_NON_LIQUET = .tFalse ∧
    LexKernel.Generated.CivilCode.evalBurdenActive_RULE_CIVIL_618 vec_CIVIL_618_UNPROVEN_TENANT_NON_LIQUET = false := by
  decide

/-- CIVIL_618_DISPROVED_FALSE (RULE-CIVIL-618): 차임 약정 반증(disproved) 시 L1/L2 모두 tFalse, L3 false -/
def vec_CIVIL_618_DISPROVED_FALSE : LexKernel.Generated.CivilCode.Input_RULE_CIVIL_618 := {
  agreedRentPayment := .epistemic (.disproved .highProbability)
  agreedUseAndProfit := .boolVal true
}

theorem conformance_CIVIL_618_DISPROVED_FALSE :
    LexKernel.Generated.CivilCode.evalEpistemic_RULE_CIVIL_618 vec_CIVIL_618_DISPROVED_FALSE = .tFalse ∧
    LexKernel.Generated.CivilCode.evalAdjudicative_RULE_CIVIL_618 vec_CIVIL_618_DISPROVED_FALSE = .tFalse ∧
    LexKernel.Generated.CivilCode.evalBurdenActive_RULE_CIVIL_618 vec_CIVIL_618_DISPROVED_FALSE = false := by
  decide

/-- HL_3_1_NEXT_DAY_ACTIVE (RULE-HL-3-1): 인도·전입신고 완료 익일 0시 도래 시 대항력 L1/L2 tTrue, L3 true -/
def vec_HL_3_1_NEXT_DAY_ACTIVE : LexKernel.Generated.HousingLease.Input_RULE_HL_3_1 := {
  housingDelivered := .boolVal true
  residentRegistrationFiled := .boolVal true
  temporal_nextDay_housingDeliveryDate_residentRegistrationDate_asOf_asOf := some true
}

theorem conformance_HL_3_1_NEXT_DAY_ACTIVE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_1 vec_HL_3_1_NEXT_DAY_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_1 vec_HL_3_1_NEXT_DAY_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_1 vec_HL_3_1_NEXT_DAY_ACTIVE = true := by
  decide

/-- HL_3_1_SAME_DAY_INACTIVE (RULE-HL-3-1): 인도·전입신고 당일에는 익일 0시 미도래로 L1/L2 tFalse, L3 false -/
def vec_HL_3_1_SAME_DAY_INACTIVE : LexKernel.Generated.HousingLease.Input_RULE_HL_3_1 := {
  housingDelivered := .boolVal true
  residentRegistrationFiled := .boolVal true
  temporal_nextDay_housingDeliveryDate_residentRegistrationDate_asOf_asOf := some false
}

theorem conformance_HL_3_1_SAME_DAY_INACTIVE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_1 vec_HL_3_1_SAME_DAY_INACTIVE = .tFalse ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_1 vec_HL_3_1_SAME_DAY_INACTIVE = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_1 vec_HL_3_1_SAME_DAY_INACTIVE = false := by
  decide

/-- HL_3_1_MISSING_DATE_UNKNOWN (RULE-HL-3-1): 인도·전입일자 미입력 시 시간 조건 미확정(L1/L2 tUnknown, L3 false) -/
def vec_HL_3_1_MISSING_DATE_UNKNOWN : LexKernel.Generated.HousingLease.Input_RULE_HL_3_1 := {
  housingDelivered := .boolVal true
  residentRegistrationFiled := .boolVal true
  temporal_nextDay_housingDeliveryDate_residentRegistrationDate_asOf_asOf := none
}

theorem conformance_HL_3_1_MISSING_DATE_UNKNOWN :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_1 vec_HL_3_1_MISSING_DATE_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_1 vec_HL_3_1_MISSING_DATE_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_1 vec_HL_3_1_MISSING_DATE_UNKNOWN = false := by
  decide

/-- HL_3_3_1_ORDER_PRIMA_FACIE_PROVED (RULE-HL-3_3-1-ORDER): 소명(primaFacie) 충족 시 법원 발령 권한 L1/L2 tTrue, L3 true -/
def vec_HL_3_3_1_ORDER_PRIMA_FACIE_PROVED : LexKernel.Generated.HousingLease.Input_RULE_HL_3_3_1_ORDER := {
  causePrimaFacieShown := .epistemic (.proved .primaFacie)
  leaseholdRegApplicationFiled := .boolVal true
}

theorem conformance_HL_3_3_1_ORDER_PRIMA_FACIE_PROVED :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_3_1_ORDER vec_HL_3_3_1_ORDER_PRIMA_FACIE_PROVED = .tTrue ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_3_1_ORDER vec_HL_3_3_1_ORDER_PRIMA_FACIE_PROVED = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_3_1_ORDER vec_HL_3_3_1_ORDER_PRIMA_FACIE_PROVED = true := by
  decide

/-- HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS (RULE-HL-3_3-1-ORDER): proponentParty='tenant' 하에서 임차인 소명 unproven 시 L1 tUnknown, L2 tFalse, L3 false -/
def vec_HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS : LexKernel.Generated.HousingLease.Input_RULE_HL_3_3_1_ORDER := {
  causePrimaFacieShown := .epistemic (.unproven "tenant" .primaFacie)
  leaseholdRegApplicationFiled := .boolVal true
}

theorem conformance_HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_3_1_ORDER vec_HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_3_1_ORDER vec_HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_3_1_ORDER vec_HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS = false := by
  decide

/-- HL_3_3_1_APPLY_OMITTED_UNKNOWN (RULE-HL-3_3-1-APPLY): 소명 사실 미입력(omitted) 시 L1/L2 모두 tUnknown, L3 false -/
def vec_HL_3_3_1_APPLY_OMITTED_UNKNOWN : LexKernel.Generated.HousingLease.Input_RULE_HL_3_3_1_APPLY := {
  causePrimaFacieShown := .omitted
  depositUnreturned := .boolVal true
  leaseEnded := .boolVal true
}

theorem conformance_HL_3_3_1_APPLY_OMITTED_UNKNOWN :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_3_1_APPLY vec_HL_3_3_1_APPLY_OMITTED_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_3_1_APPLY vec_HL_3_3_1_APPLY_OMITTED_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_3_1_APPLY vec_HL_3_3_1_APPLY_OMITTED_UNKNOWN = false := by
  decide

/-- HL_3_4_EFFECTIVE_CHAIN_ACTIVE (RULE-HL-3-4): 대항력 명제(opposing_power) 성립 및 소유권 이전 시 양수인 지위 승계 L1/L2 tTrue -/
def vec_HL_3_4_EFFECTIVE_CHAIN_ACTIVE : LexKernel.Generated.HousingLease.Input_RULE_HL_3_4 := {
  hasEvent_housingDelivered := false
  hasEvent_housingDeliveryDate := false
  hasEvent_leaseholdRegistrationCompleted := false
  hasEvent_residentRegistrationDate := false
  hasEvent_residentRegistrationFiled := false
  hasOpposingPower := .omitted
  j_institutionalFact_opposing_power_tenant_house_ := .tTrue
  ownershipTransferred := .boolVal true
}

theorem conformance_HL_3_4_EFFECTIVE_CHAIN_ACTIVE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_4 vec_HL_3_4_EFFECTIVE_CHAIN_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_4 vec_HL_3_4_EFFECTIVE_CHAIN_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_4 vec_HL_3_4_EFFECTIVE_CHAIN_ACTIVE = true := by
  decide

/-- HL_3_4_UNDECIDED_DEP_UNKNOWN (RULE-HL-3-4): 대항력 명제(opposing_power) 미확정이고 직접 대항력 사실 미입력 시 L1/L2 tUnknown -/
def vec_HL_3_4_UNDECIDED_DEP_UNKNOWN : LexKernel.Generated.HousingLease.Input_RULE_HL_3_4 := {
  hasEvent_housingDelivered := false
  hasEvent_housingDeliveryDate := false
  hasEvent_leaseholdRegistrationCompleted := false
  hasEvent_residentRegistrationDate := false
  hasEvent_residentRegistrationFiled := false
  hasOpposingPower := .omitted
  j_institutionalFact_opposing_power_tenant_house_ := .tUnknown
  ownershipTransferred := .boolVal true
}

theorem conformance_HL_3_4_UNDECIDED_DEP_UNKNOWN :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_3_4 vec_HL_3_4_UNDECIDED_DEP_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_4 vec_HL_3_4_UNDECIDED_DEP_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_4 vec_HL_3_4_UNDECIDED_DEP_UNKNOWN = false := by
  decide

/-- HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE (RULE-HL-6_3-1): 예외 슬롯 undecided 시 L1/L2 tUnknown이나 L3 민사 변론주의 종결(true) 성립 -/
def vec_HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1 := {
  agreedCompensation := .omitted
  demolitionOrReconstruction := .omitted
  fraudulentLease := .omitted
  grossNegligenceDamage := .omitted
  hasEvent_leaseExpiryDate := true
  hasEvent_renewalDemandDate := true
  housingDestroyed := .omitted
  monthsBeforeExpiry := .missing
  overdueRentMonths := .num (0 : Int)
  renewalUsedCount := .num (0 : Int)
  slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE := .undecided
  slot_HL_SLOT_6_3_1_9_SERIOUS_REASON := .undecided
  temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 := some true
  tenantDemandedRenewal := .boolVal true
  unauthorizedSublease := .omitted
}

theorem conformance_HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 vec_HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1 vec_HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1 vec_HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE = true := by
  decide

/-- HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE (RULE-HL-6_3-1): 1~7호 거절사유 부존재 + 임대인(opponent) 실거주·중대사유 모두 unproven 시 L1 tUnknown, L2 tTrue, L3 true -/
def vec_HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1 := {
  agreedCompensation := .boolVal false
  demolitionOrReconstruction := .boolVal false
  fraudulentLease := .boolVal false
  grossNegligenceDamage := .boolVal false
  hasEvent_leaseExpiryDate := true
  hasEvent_renewalDemandDate := true
  housingDestroyed := .boolVal false
  monthsBeforeExpiry := .missing
  overdueRentMonths := .num (0 : Int)
  renewalUsedCount := .num (0 : Int)
  slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE := .epistemic (.unproven "landlord" .highProbability)
  slot_HL_SLOT_6_3_1_9_SERIOUS_REASON := .epistemic (.unproven "landlord" .highProbability)
  temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 := some true
  tenantDemandedRenewal := .boolVal true
  unauthorizedSublease := .boolVal false
}

theorem conformance_HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 vec_HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1 vec_HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1 vec_HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE = true := by
  decide

/-- HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED (RULE-HL-6_3-1): 1~7호 거절사유 부존재 + highProbability 요건 슬롯에 primaFacie만 제출 시 증명도 미달 -> L1 tUnknown, L2 tTrue, L3 true -/
def vec_HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1 := {
  agreedCompensation := .boolVal false
  demolitionOrReconstruction := .boolVal false
  fraudulentLease := .boolVal false
  grossNegligenceDamage := .boolVal false
  hasEvent_leaseExpiryDate := true
  hasEvent_renewalDemandDate := true
  housingDestroyed := .boolVal false
  monthsBeforeExpiry := .missing
  overdueRentMonths := .num (0 : Int)
  renewalUsedCount := .num (0 : Int)
  slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE := .epistemic (.proved .primaFacie)
  slot_HL_SLOT_6_3_1_9_SERIOUS_REASON := .epistemic (.disproved .highProbability)
  temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 := some true
  tenantDemandedRenewal := .boolVal true
  unauthorizedSublease := .boolVal false
}

theorem conformance_HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 vec_HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1 vec_HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1 vec_HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED = true := by
  decide

/-- HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL (RULE-HL-6_3-1): 임대인 실거주 highProbability 입증 시 예외 성립 -> L1/L2 tFalse, L3 false -/
def vec_HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1 := {
  agreedCompensation := .omitted
  demolitionOrReconstruction := .omitted
  fraudulentLease := .omitted
  grossNegligenceDamage := .omitted
  hasEvent_leaseExpiryDate := true
  hasEvent_renewalDemandDate := true
  housingDestroyed := .omitted
  monthsBeforeExpiry := .missing
  overdueRentMonths := .num (0 : Int)
  renewalUsedCount := .num (0 : Int)
  slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE := .epistemic (.proved .highProbability)
  slot_HL_SLOT_6_3_1_9_SERIOUS_REASON := .undecided
  temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 := some true
  tenantDemandedRenewal := .boolVal true
  unauthorizedSublease := .omitted
}

theorem conformance_HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 vec_HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL = .tFalse ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1 vec_HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1 vec_HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL = false := by
  decide

/-- HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK (RULE-HL-6_3-1): 정규 만료일 도과 시 근사 monthsBeforeExpiry=4로 우회 불가(L1/L2 tFalse) -/
def vec_HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1 := {
  agreedCompensation := .omitted
  demolitionOrReconstruction := .omitted
  fraudulentLease := .omitted
  grossNegligenceDamage := .omitted
  hasEvent_leaseExpiryDate := true
  hasEvent_renewalDemandDate := true
  housingDestroyed := .omitted
  monthsBeforeExpiry := .num (4 : Int)
  overdueRentMonths := .num (0 : Int)
  renewalUsedCount := .num (0 : Int)
  slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE := .undecided
  slot_HL_SLOT_6_3_1_9_SERIOUS_REASON := .undecided
  temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 := some false
  tenantDemandedRenewal := .boolVal true
  unauthorizedSublease := .omitted
}

theorem conformance_HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 vec_HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK = .tFalse ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1 vec_HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1 vec_HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK = false := by
  decide

/-- HL_7_1_ORDINANCE_CAP_MET (RULE-HL-7-1): 조례 상한 300bps(3%) 이내 요청 + 부적절 슬롯 입증 시 L1/L2 tTrue, L3 true -/
def vec_HL_7_1_ORDINANCE_CAP_MET : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1 := {
  currentRentWon := .num (1000000 : Int)
  hasEvent_currentRentWon := true
  hasEvent_lastRentAgreementOrIncreaseDate := true
  hasEvent_requestedRentWon := true
  localOrdinanceCapBps := .num (300 : Int)
  monthsSinceLastIncrease := .missing
  requestedIncreaseRatioPct := .missing
  requestedRentWon := .num (1030000 : Int)
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT := .epistemic (.proved .highProbability)
  temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf := some true
}

theorem conformance_HL_7_1_ORDINANCE_CAP_MET :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 vec_HL_7_1_ORDINANCE_CAP_MET = .tTrue ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_7_1 vec_HL_7_1_ORDINANCE_CAP_MET = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 vec_HL_7_1_ORDINANCE_CAP_MET = true := by
  decide

/-- HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED (RULE-HL-7-1): 조례 3% 초과(1,040,000원) 시 보조 증액률 4%로 우회 불가(L1/L2 tFalse) -/
def vec_HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1 := {
  currentRentWon := .num (1000000 : Int)
  hasEvent_currentRentWon := true
  hasEvent_lastRentAgreementOrIncreaseDate := true
  hasEvent_requestedRentWon := true
  localOrdinanceCapBps := .num (300 : Int)
  monthsSinceLastIncrease := .missing
  requestedIncreaseRatioPct := .num (4 : Int)
  requestedRentWon := .num (1040000 : Int)
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT := .epistemic (.proved .highProbability)
  temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf := some true
}

theorem conformance_HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 vec_HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED = .tFalse ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_7_1 vec_HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 vec_HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED = false := by
  decide

/-- HL_7_1_MISSING_ORDINANCE_UNKNOWN (RULE-HL-7-1): 조례 상한 미입력(undefined) 시 K3 불확실성 보존(L1/L2 tUnknown, L3 false) -/
def vec_HL_7_1_MISSING_ORDINANCE_UNKNOWN : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1 := {
  currentRentWon := .num (1000000 : Int)
  hasEvent_currentRentWon := true
  hasEvent_lastRentAgreementOrIncreaseDate := true
  hasEvent_requestedRentWon := true
  localOrdinanceCapBps := .missing
  monthsSinceLastIncrease := .missing
  requestedIncreaseRatioPct := .missing
  requestedRentWon := .num (1030000 : Int)
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT := .epistemic (.proved .highProbability)
  temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf := some true
}

theorem conformance_HL_7_1_MISSING_ORDINANCE_UNKNOWN :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 vec_HL_7_1_MISSING_ORDINANCE_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_7_1 vec_HL_7_1_MISSING_ORDINANCE_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 vec_HL_7_1_MISSING_ORDINANCE_UNKNOWN = false := by
  decide

/-- HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE (RULE-HL-7-1): 조례 부존재 확정(null) 시 법정 5% 상한 적용으로 L1/L2 tTrue, L3 true -/
def vec_HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1 := {
  currentRentWon := .num (1000000 : Int)
  hasEvent_currentRentWon := true
  hasEvent_lastRentAgreementOrIncreaseDate := true
  hasEvent_requestedRentWon := true
  localOrdinanceCapBps := .nullVal
  monthsSinceLastIncrease := .missing
  requestedIncreaseRatioPct := .missing
  requestedRentWon := .num (1050000 : Int)
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT := .epistemic (.proved .highProbability)
  temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf := some true
}

theorem conformance_HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 vec_HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_7_1 vec_HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 vec_HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE = true := by
  decide

/-- HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS (RULE-HL-7-1): 증액 부적절성 슬롯 unproven(부담: $proponent) 시 L1 tUnknown, L2 tFalse, L3 false -/
def vec_HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1 := {
  currentRentWon := .num (1000000 : Int)
  hasEvent_currentRentWon := true
  hasEvent_lastRentAgreementOrIncreaseDate := true
  hasEvent_requestedRentWon := true
  localOrdinanceCapBps := .nullVal
  monthsSinceLastIncrease := .missing
  requestedIncreaseRatioPct := .missing
  requestedRentWon := .num (1030000 : Int)
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT := .epistemic (.unproven "landlord" .highProbability)
  temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf := some true
}

theorem conformance_HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 vec_HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_7_1 vec_HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 vec_HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS = false := by
  decide

/-- HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE (RULE-HL-10): 법 위반 및 임차인 불리 약정 시 강행무효 규범 L1/L2 tTrue, L3 true -/
def vec_HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE : LexKernel.Generated.HousingLease.Input_RULE_HL_10 := {
  clauseUnfavorableToTenant := .boolVal true
  clauseViolatesHousingLeaseAct := .boolVal true
}

theorem conformance_HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_10 vec_HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_10 vec_HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_10 vec_HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE = true := by
  decide

/-- HL_10_FAVORABLE_CLAUSE_INACTIVE (RULE-HL-10): 임차인에게 유리한 약정 시 제10조 무효 규범 미적용(L1/L2 tFalse) -/
def vec_HL_10_FAVORABLE_CLAUSE_INACTIVE : LexKernel.Generated.HousingLease.Input_RULE_HL_10 := {
  clauseUnfavorableToTenant := .boolVal false
  clauseViolatesHousingLeaseAct := .boolVal true
}

theorem conformance_HL_10_FAVORABLE_CLAUSE_INACTIVE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_10 vec_HL_10_FAVORABLE_CLAUSE_INACTIVE = .tFalse ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_10 vec_HL_10_FAVORABLE_CLAUSE_INACTIVE = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_10 vec_HL_10_FAVORABLE_CLAUSE_INACTIVE = false := by
  decide

/-- HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE (RULE-HL-DEC-10-11-2023): 2023 시행령 서울 165,000,000원 경계 충족 시 최우선변제 L1/L2 tTrue, L3 true -/
def vec_HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE : LexKernel.Generated.HousingLeaseDecree.Input_RULE_HL_DEC_10_11_2023 := {
  anchorDate_earliestMortgageDate := { year := 2024, month := 3, day := 1 }
  depositWon := .num (165000000 : Int)
  hasOpposingPowerBeforeAuctionReg := .boolVal true
  region := .strVal "seoul"
  subsequentToLeaseholdRegOrder := .boolVal false
}

theorem conformance_HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE :
    LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE = true := by
  decide

/-- HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED (RULE-HL-DEC-10-11-2023): 2023 시행령 서울 165,000,001원(+1원 초과) 시 L1/L2 tFalse, L3 false -/
def vec_HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED : LexKernel.Generated.HousingLeaseDecree.Input_RULE_HL_DEC_10_11_2023 := {
  anchorDate_earliestMortgageDate := { year := 2024, month := 3, day := 1 }
  depositWon := .num (165000001 : Int)
  hasOpposingPowerBeforeAuctionReg := .boolVal true
  region := .strVal "seoul"
  subsequentToLeaseholdRegOrder := .boolVal false
}

theorem conformance_HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED :
    LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED = .tFalse ∧
    LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED = .tFalse ∧
    LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED = false := by
  decide

/-- HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED (RULE-HL-DEC-10-11-2023): 임차권등기 후속 임차인(subsequentToLeaseholdRegOrder=true) 배제 L1/L2 tFalse -/
def vec_HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED : LexKernel.Generated.HousingLeaseDecree.Input_RULE_HL_DEC_10_11_2023 := {
  anchorDate_earliestMortgageDate := { year := 2024, month := 3, day := 1 }
  depositWon := .num (50000000 : Int)
  hasOpposingPowerBeforeAuctionReg := .boolVal true
  region := .strVal "seoul"
  subsequentToLeaseholdRegOrder := .boolVal true
}

theorem conformance_HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED :
    LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED = .tFalse ∧
    LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED = .tFalse ∧
    LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED = false := by
  decide

/-- HL_DEC_2023_MISSING_REGION_UNKNOWN (RULE-HL-DEC-10-11-2023): 지역(region) 미입력 시 Bi-Temporal 표 조회 미확정 -> L1/L2 tUnknown, L3 false -/
def vec_HL_DEC_2023_MISSING_REGION_UNKNOWN : LexKernel.Generated.HousingLeaseDecree.Input_RULE_HL_DEC_10_11_2023 := {
  anchorDate_earliestMortgageDate := { year := 2024, month := 3, day := 1 }
  depositWon := .num (50000000 : Int)
  hasOpposingPowerBeforeAuctionReg := .boolVal true
  region := .omitted
  subsequentToLeaseholdRegOrder := .boolVal false
}

theorem conformance_HL_DEC_2023_MISSING_REGION_UNKNOWN :
    LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_MISSING_REGION_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_MISSING_REGION_UNKNOWN = .tUnknown ∧
    LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_MISSING_REGION_UNKNOWN = false := by
  decide

/-- HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE (RULE-HL-DEC-10-11-2023): 후속 임차인 예외 사실 미입력 시 L1/L2 tUnknown이나 L3 변론주의 종결(true) 성립 -/
def vec_HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE : LexKernel.Generated.HousingLeaseDecree.Input_RULE_HL_DEC_10_11_2023 := {
  anchorDate_earliestMortgageDate := { year := 2024, month := 3, day := 1 }
  depositWon := .num (50000000 : Int)
  hasOpposingPowerBeforeAuctionReg := .boolVal true
  region := .strVal "seoul"
  subsequentToLeaseholdRegOrder := .omitted
}

theorem conformance_HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE :
    LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE = .tUnknown ∧
    LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE = .tUnknown ∧
    LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2023 vec_HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE = true := by
  decide

/-- HL_DEC_2021_SEOUL_150M_ACTIVE (RULE-HL-DEC-10-11-2021): 2021 시행령 기준일(2022-06-01) 서울 150,000,000원 충족 시 L1/L2 tTrue, L3 true -/
def vec_HL_DEC_2021_SEOUL_150M_ACTIVE : LexKernel.Generated.HousingLeaseDecree.Input_RULE_HL_DEC_10_11_2021 := {
  anchorDate_earliestMortgageDate := { year := 2022, month := 6, day := 1 }
  depositWon := .num (150000000 : Int)
  hasOpposingPowerBeforeAuctionReg := .boolVal true
  region := .strVal "seoul"
  subsequentToLeaseholdRegOrder := .boolVal false
}

theorem conformance_HL_DEC_2021_SEOUL_150M_ACTIVE :
    LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2021 vec_HL_DEC_2021_SEOUL_150M_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2021 vec_HL_DEC_2021_SEOUL_150M_ACTIVE = .tTrue ∧
    LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2021 vec_HL_DEC_2021_SEOUL_150M_ACTIVE = true := by
  decide

def allConformanceVectorIds : List String := ["CIVIL_618_ALL_PROVED", "CIVIL_618_OMITTED_PRESERVES_UNKNOWN", "CIVIL_618_UNPROVEN_TENANT_NON_LIQUET", "CIVIL_618_DISPROVED_FALSE", "HL_3_1_NEXT_DAY_ACTIVE", "HL_3_1_SAME_DAY_INACTIVE", "HL_3_1_MISSING_DATE_UNKNOWN", "HL_3_3_1_ORDER_PRIMA_FACIE_PROVED", "HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS", "HL_3_3_1_APPLY_OMITTED_UNKNOWN", "HL_3_4_EFFECTIVE_CHAIN_ACTIVE", "HL_3_4_UNDECIDED_DEP_UNKNOWN", "HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE", "HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE", "HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED", "HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL", "HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK", "HL_7_1_ORDINANCE_CAP_MET", "HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED", "HL_7_1_MISSING_ORDINANCE_UNKNOWN", "HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE", "HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS", "HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE", "HL_10_FAVORABLE_CLAUSE_INACTIVE", "HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE", "HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED", "HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED", "HL_DEC_2023_MISSING_REGION_UNKNOWN", "HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE", "HL_DEC_2021_SEOUL_150M_ACTIVE"]

theorem conformance_vector_count : allConformanceVectorIds.length = 30 := rfl

end LexKernel.Generated.Conformance
