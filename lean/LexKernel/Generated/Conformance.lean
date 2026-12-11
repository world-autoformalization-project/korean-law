import LexKernel.Core
import LexKernel.Semantics.Approx
import LexKernel.Semantics.JudgmentIR
import LexKernel.Semantics.RefEvaluator
import LexKernel.Generated.CivilCode
import LexKernel.Generated.HousingLease
import LexKernel.Generated.HousingLeaseDecree

/-!
# LexKernel.Generated.Conformance — AUTO-GENERATED CROSS-BACKEND CONFORMANCE PROOFS (`TS ≡ Lean 4`)

Total kernel-verified single-rule conformance vectors: 31
Total kernel-verified multi-rule CoreProgram WFS conformance vectors: 9
Every theorem below is projected directly from TypeScript (`evaluateRule` & `evaluatePackageDetailed`) and verified by Lean 4 `by decide`.
DO NOT EDIT MANUALLY. Regenerate via `npm run sync-projections`.
-/

namespace LexKernel.Generated.Conformance

open LexKernel
open LexKernel.Semantics

private def conformanceSpan : SourceSpan := {
  statuteId     := "CONFORMANCE"
  articlePath   := "conformance"
  effectiveFrom := { year := 1970, month := 1, day := 1 }
  effectiveTo   := none
  verbatimHash  := ""
}

/-! ## Part 1. Single-Rule 4-Layer Conformance Vectors (`evaluateRule` ≡ `eval*_<R>`) -/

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

/-- HL_7_1_MISSING_ORDINANCE_UNKNOWN (RULE-HL-7-1): 조례 상한 미입력(undefined)이고 5% 이내 요청 시 K3 불확실성 보존(L1/L2 tUnknown, L3 false) -/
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

/-- HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE (RULE-HL-7-1): v0.7 AFT 구간 정밀도: 조례 미입력(undefined)이어도 법정 5% 상한 초과(1,060,000원) 시 확정 거짓(L1/L2 tFalse, L3 false) -/
def vec_HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1 := {
  currentRentWon := .num (1000000 : Int)
  hasEvent_currentRentWon := true
  hasEvent_lastRentAgreementOrIncreaseDate := true
  hasEvent_requestedRentWon := true
  localOrdinanceCapBps := .missing
  monthsSinceLastIncrease := .missing
  requestedIncreaseRatioPct := .missing
  requestedRentWon := .num (1060000 : Int)
  slot_HL_SLOT_7_1_INAPPROPRIATE_RENT := .epistemic (.proved .highProbability)
  temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf := some true
}

theorem conformance_HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 vec_HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE = .tFalse ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_7_1 vec_HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 vec_HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE = false := by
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

def allConformanceVectorIds : List String := ["CIVIL_618_ALL_PROVED", "CIVIL_618_OMITTED_PRESERVES_UNKNOWN", "CIVIL_618_UNPROVEN_TENANT_NON_LIQUET", "CIVIL_618_DISPROVED_FALSE", "HL_3_1_NEXT_DAY_ACTIVE", "HL_3_1_SAME_DAY_INACTIVE", "HL_3_1_MISSING_DATE_UNKNOWN", "HL_3_3_1_ORDER_PRIMA_FACIE_PROVED", "HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS", "HL_3_3_1_APPLY_OMITTED_UNKNOWN", "HL_3_4_EFFECTIVE_CHAIN_ACTIVE", "HL_3_4_UNDECIDED_DEP_UNKNOWN", "HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE", "HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE", "HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED", "HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL", "HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK", "HL_7_1_ORDINANCE_CAP_MET", "HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED", "HL_7_1_MISSING_ORDINANCE_UNKNOWN", "HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE", "HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE", "HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS", "HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE", "HL_10_FAVORABLE_CLAUSE_INACTIVE", "HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE", "HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED", "HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED", "HL_DEC_2023_MISSING_REGION_UNKNOWN", "HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE", "HL_DEC_2021_SEOUL_150M_ACTIVE"]

theorem conformance_vector_count : allConformanceVectorIds.length = 31 := rfl

/-! ## Part 2. Multi-Rule `CoreProgram` + AFT Judgment-WFS Conformance (`evaluatePackageDetailed` ≡ `refEvalProgram`) -/

/-! ### CoreProgram Bundle: registered_korean_laws — Multi-Rule Registered Korean Statutes (`evaluatePackageDetailed` ≡ `refEvalProgram`) -/

def coreProg_registered_korean_laws_1 : CoreProgram := {
  rules := [
    {
      id          := "RULE-HL-3-1"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.atom (.fact "housingDelivered" none none)) (.cAnd (.atom (.fact "residentRegistrationFiled" none none)) (.atom (.fact "__pred:RULE-HL-3-1:pre_and2" none none))))
      exc         := none
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-3_3-5-ACQUIRE"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.atom (.fact "leaseholdRegistrationCompleted" none none)) (.cNot (.atom (.fact "isPriorRegisteredTenant" none none))))
      exc         := some (.atom (.fact "subsequentToLeaseholdRegOrder" none none))
      conclusions := [0, 1]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-3-4"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.cOr (.cAnd (.atom (.fact "__guard:RULE-HL-3-4:pre_and0" none none)) (.atom (.judgment 0))) (.cAnd (.cNot (.atom (.fact "__guard:RULE-HL-3-4:pre_and0" none none))) (.cOr (.atom (.judgment 0)) (.atom (.fact "hasOpposingPower" none none))))) (.atom (.fact "ownershipTransferred" none none)))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-3_2-2"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.cOr (.cAnd (.atom (.fact "__guard:RULE-HL-3_2-2:pre_and0" none none)) (.atom (.judgment 0))) (.cAnd (.cNot (.atom (.fact "__guard:RULE-HL-3_2-2:pre_and0" none none))) (.cOr (.atom (.judgment 0)) (.atom (.fact "hasOpposingPower" none none))))) (.cAnd (.atom (.fact "hasFixedDate" none none)) (.atom (.fact "auctionOrPublicSale" none none))))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    }
  ]
  judgments := [.institutionalFact "opposing_power" ["tenant", "house"], .institutionalFact "priority_repayment_qualification" ["tenant", "house"]]
}

/-- HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY: 제3조 제1항(당일 미도래 false) 비활성 시에도 제3조의3 제5항 임차권등기 신규 취득이 opposing_power·priority_repayment_qualification을 독립 도출하여 제3조 제4항·제3조의2 제2항 활성화 -/
def coreEnv_HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY : CaseEnv := {
  factVal := fun
    | "auctionOrPublicSale" => ApproxResult.ok .tTrue
    | "hasFixedDate" => ApproxResult.ok .tTrue
    | "housingDelivered" => ApproxResult.ok .tTrue
    | "isPriorRegisteredTenant" => ApproxResult.ok .tFalse
    | "leaseholdRegistrationCompleted" => ApproxResult.ok .tTrue
    | "ownershipTransferred" => ApproxResult.ok .tTrue
    | "residentRegistrationFiled" => ApproxResult.ok .tTrue
    | "subsequentToLeaseholdRegOrder" => ApproxResult.ok .tFalse
    | "__pred:RULE-HL-3-1:pre_and2" => (ApproxResult.ok .tFalse)
    | "__guard:RULE-HL-3-4:pre_and0" => ApproxResult.ok .tTrue
    | "__guard:RULE-HL-3_2-2:pre_and0" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun _ => none
}

theorem core_conformance_HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY :
    let resL1 := refEvalProgram coreProg_registered_korean_laws_1 coreEnv_HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY .epistemic
    let resL2 := refEvalProgram coreProg_registered_korean_laws_1 coreEnv_HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY .adjudicative
    let resL3 := refEvalProgram coreProg_registered_korean_laws_1 coreEnv_HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3] = [.tFalse, .tTrue, .tTrue, .tTrue] ∧
     [resL1.judgmentTruth coreProg_registered_korean_laws_1 0, resL1.judgmentTruth coreProg_registered_korean_laws_1 1] = [.tTrue, .tTrue] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3] = [.tFalse, .tTrue, .tTrue, .tTrue] ∧
     [resL2.judgmentTruth coreProg_registered_korean_laws_1 0, resL2.judgmentTruth coreProg_registered_korean_laws_1 1] = [.tTrue, .tTrue] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3] = [.tFalse, .tTrue, .tTrue, .tTrue] ∧
     [resL3.judgmentTruth coreProg_registered_korean_laws_1 0, resL3.judgmentTruth coreProg_registered_korean_laws_1 1] = [.tTrue, .tTrue]) := by
  decide

def coreProg_registered_korean_laws_2 : CoreProgram := {
  rules := [
    {
      id          := "RULE-HL-3_3-6"
      rankLevel   := 5
      proponent   := "auctionCourt"
      pre         := (.cAnd (.atom (.fact "leaseholdRegistrationCompleted" none none)) (.atom (.fact "subsequentToLeaseholdRegOrder" none none)))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := [0]
    },
    {
      id          := "RULE-HL-DEC-10-11-2023"
      rankLevel   := 4
      proponent   := "tenant"
      pre         := (.cAnd (.atom (.fact "hasOpposingPowerBeforeAuctionReg" none none)) (.atom (.fact "__pred:RULE-HL-DEC-10-11-2023:pre_and1" none none)))
      exc         := some (.atom (.fact "subsequentToLeaseholdRegOrder" none none))
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    }
  ]
  judgments := [.institutionalFact "super_priority_eligible" ["tenant", "house"]]
}

/-- HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY: 법률(rank 5) 제3조의3 제6항이 시행령(rank 4) 제10·11조 및 직접 전제(stipulated true)의 super_priority_eligible 명제를 전 계층에서 반박(rebut) -/
def coreEnv_HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY : CaseEnv := {
  factVal := fun
    | "hasOpposingPowerBeforeAuctionReg" => ApproxResult.ok .tTrue
    | "leaseholdRegistrationCompleted" => ApproxResult.ok .tTrue
    | "subsequentToLeaseholdRegOrder" => ApproxResult.ok .tTrue
    | "__pred:RULE-HL-DEC-10-11-2023:pre_and1" => (ApproxResult.ok .tTrue)
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun
    | 0 => some (ApproxResult.ok .tTrue)
    | _ => none
}

theorem core_conformance_HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY :
    let resL1 := refEvalProgram coreProg_registered_korean_laws_2 coreEnv_HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY .epistemic
    let resL2 := refEvalProgram coreProg_registered_korean_laws_2 coreEnv_HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY .adjudicative
    let resL3 := refEvalProgram coreProg_registered_korean_laws_2 coreEnv_HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1] = [.tTrue, .tFalse] ∧
     [resL1.judgmentTruth coreProg_registered_korean_laws_2 0] = [.tFalse] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1] = [.tTrue, .tFalse] ∧
     [resL2.judgmentTruth coreProg_registered_korean_laws_2 0] = [.tFalse] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1] = [.tTrue, .tFalse] ∧
     [resL3.judgmentTruth coreProg_registered_korean_laws_2 0] = [.tFalse]) := by
  decide

def coreProg_registered_korean_laws_3 : CoreProgram := {
  rules := [
    {
      id          := "RULE-HL-6_3-1"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.cOr (.cAnd (.atom (.fact "__guard:RULE-HL-6_3-1:pre_and0" none none)) (.atom (.fact "__pred:RULE-HL-6_3-1:pre_and0_pri" none none))) (.cAnd (.cNot (.atom (.fact "__guard:RULE-HL-6_3-1:pre_and0" none none))) (.cAnd (.atom (.fact "__pred:RULE-HL-6_3-1:pre_and0_fb_and0" none none)) (.atom (.fact "__pred:RULE-HL-6_3-1:pre_and0_fb_and1" none none))))) (.cAnd (.atom (.fact "__pred:RULE-HL-6_3-1:pre_and1" none none)) (.atom (.fact "tenantDemandedRenewal" none none))))
      exc         := some (.cOr (.atom (.fact "__pred:RULE-HL-6_3-1:exc_or0" none none)) (.cOr (.atom (.fact "fraudulentLease" none none)) (.cOr (.atom (.fact "agreedCompensation" none none)) (.cOr (.atom (.fact "unauthorizedSublease" none none)) (.cOr (.atom (.fact "grossNegligenceDamage" none none)) (.cOr (.atom (.fact "housingDestroyed" none none)) (.cOr (.atom (.fact "demolitionOrReconstruction" none none)) (.cOr (.atom (.slot "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE" .highProbability "landlord" none)) (.atom (.slot "HL-SLOT-6_3-1-9-SERIOUS-REASON" .highProbability "landlord" none))))))))))
      conclusions := []
      excludes    := [1]
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-6-1"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.cNot (.atom (.fact "landlordNotifiedIn6To2Months" none none))) (.cNot (.atom (.fact "tenantNotifiedBefore2Months" none none))))
      exc         := some (.cOr (.atom (.fact "__pred:RULE-HL-6-1:exc_or0" none none)) (.atom (.slot "HL-SLOT-6-3-MATERIAL-BREACH" .highProbability "landlord" none)))
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-6-2"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cOr (.cAnd (.atom (.fact "__guard:RULE-HL-6-2:pre" none none)) (.atom (.judgment 0))) (.cAnd (.cNot (.atom (.fact "__guard:RULE-HL-6-2:pre" none none))) (.cOr (.atom (.judgment 0)) (.atom (.fact "renewedByImpliedRenewal" none none)))))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    }
  ]
  judgments := [.institutionalFact "implied_lease_renewal" ["tenant", "landlord", "house"]]
}

/-- HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE: 임대인 실거주·중대사유 unproven 시 제6조의3 제1항의 제6조 제1항 exclude가 L1 unknown / L2 true(제6조1항·제6조2항 false) / L3 true로 보조 사실 없이 정확히 분기 -/
def coreEnv_HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE : CaseEnv := {
  factVal := fun
    | "agreedCompensation" => ApproxResult.ok .tFalse
    | "demolitionOrReconstruction" => ApproxResult.ok .tFalse
    | "fraudulentLease" => ApproxResult.ok .tFalse
    | "grossNegligenceDamage" => ApproxResult.ok .tFalse
    | "housingDestroyed" => ApproxResult.ok .tFalse
    | "landlordNotifiedIn6To2Months" => ApproxResult.ok .tFalse
    | "tenantDemandedRenewal" => ApproxResult.ok .tTrue
    | "tenantNotifiedBefore2Months" => ApproxResult.ok .tFalse
    | "unauthorizedSublease" => ApproxResult.ok .tFalse
    | "__guard:RULE-HL-6_3-1:pre_and0" => ApproxResult.ok .tTrue
    | "__pred:RULE-HL-6_3-1:pre_and0_pri" => (ApproxResult.ok .tTrue)
    | "__pred:RULE-HL-6_3-1:pre_and0_fb_and0" => (ApproxResult.ok .tUnknown)
    | "__pred:RULE-HL-6_3-1:pre_and0_fb_and1" => (ApproxResult.ok .tUnknown)
    | "__pred:RULE-HL-6_3-1:pre_and1" => (ApproxResult.ok .tTrue)
    | "__pred:RULE-HL-6_3-1:exc_or0" => (ApproxResult.ok .tFalse)
    | "__pred:RULE-HL-6-1:exc_or0" => (ApproxResult.ok .tFalse)
    | "__guard:RULE-HL-6-2:pre" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun
    | "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE" => ApproxResult.ok .tUnknown
    | "HL-SLOT-6_3-1-9-SERIOUS-REASON" => ApproxResult.ok .tUnknown
    | "HL-SLOT-6-3-MATERIAL-BREACH" => ApproxResult.ok .tFalse
    | _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun
    | "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE" => true
    | "HL-SLOT-6_3-1-9-SERIOUS-REASON" => true
    | _ => false
  stipulated := fun _ => none
}

theorem core_conformance_HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE :
    let resL1 := refEvalProgram coreProg_registered_korean_laws_3 coreEnv_HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE .epistemic
    let resL2 := refEvalProgram coreProg_registered_korean_laws_3 coreEnv_HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE .adjudicative
    let resL3 := refEvalProgram coreProg_registered_korean_laws_3 coreEnv_HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2] = [.tUnknown, .tUnknown, .tUnknown] ∧
     [resL1.judgmentTruth coreProg_registered_korean_laws_3 0] = [.tUnknown] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2] = [.tTrue, .tFalse, .tFalse] ∧
     [resL2.judgmentTruth coreProg_registered_korean_laws_3 0] = [.tFalse] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2] = [.tTrue, .tFalse, .tFalse] ∧
     [resL3.judgmentTruth coreProg_registered_korean_laws_3 0] = [.tFalse]) := by
  decide

def coreProg_registered_korean_laws_4 : CoreProgram := {
  rules := [
    {
      id          := "RULE-HL-6-1"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.cNot (.atom (.fact "landlordNotifiedIn6To2Months" none none))) (.cNot (.atom (.fact "tenantNotifiedBefore2Months" none none))))
      exc         := some (.cOr (.atom (.fact "__pred:RULE-HL-6-1:exc_or0" none none)) (.atom (.slot "HL-SLOT-6-3-MATERIAL-BREACH" .highProbability "landlord" none)))
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-6-2"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cOr (.cAnd (.atom (.fact "__guard:RULE-HL-6-2:pre" none none)) (.atom (.judgment 0))) (.cAnd (.cNot (.atom (.fact "__guard:RULE-HL-6-2:pre" none none))) (.cOr (.atom (.judgment 0)) (.atom (.fact "renewedByImpliedRenewal" none none)))))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-6_2-1"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.cOr (.cAnd (.atom (.fact "__guard:RULE-HL-6_2-1:pre_and0" none none)) (.atom (.judgment 0))) (.cAnd (.cNot (.atom (.fact "__guard:RULE-HL-6_2-1:pre_and0" none none))) (.cOr (.atom (.judgment 0)) (.atom (.fact "renewedByImpliedRenewal" none none))))) (.cAnd (.atom (.fact "tenantSentTerminationNotice" none none)) (.atom (.fact "__pred:RULE-HL-6_2-1:pre_and2" none none))))
      exc         := none
      conclusions := []
      excludes    := [1]
      invalidates := []
      rebuts      := []
    }
  ]
  judgments := [.institutionalFact "implied_lease_renewal" ["tenant", "landlord", "house"]]
}

/-- HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE: 제6조 제1항 -> implied_lease_renewal 명제 -> 제6조 제2항 및 제6조의2 3개월 경과 해지권(exclude) 연쇄가 보조 사실 없이 전 계층 정합 -/
def coreEnv_HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE : CaseEnv := {
  factVal := fun
    | "landlordNotifiedIn6To2Months" => ApproxResult.ok .tFalse
    | "tenantNotifiedBefore2Months" => ApproxResult.ok .tFalse
    | "tenantSentTerminationNotice" => ApproxResult.ok .tTrue
    | "__pred:RULE-HL-6-1:exc_or0" => (ApproxResult.ok .tFalse)
    | "__guard:RULE-HL-6-2:pre" => ApproxResult.ok .tTrue
    | "__guard:RULE-HL-6_2-1:pre_and0" => ApproxResult.ok .tTrue
    | "__pred:RULE-HL-6_2-1:pre_and2" => (ApproxResult.ok .tTrue)
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun
    | "HL-SLOT-6-3-MATERIAL-BREACH" => ApproxResult.ok .tFalse
    | _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun _ => none
}

theorem core_conformance_HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE :
    let resL1 := refEvalProgram coreProg_registered_korean_laws_4 coreEnv_HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE .epistemic
    let resL2 := refEvalProgram coreProg_registered_korean_laws_4 coreEnv_HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE .adjudicative
    let resL3 := refEvalProgram coreProg_registered_korean_laws_4 coreEnv_HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2] = [.tTrue, .tFalse, .tTrue] ∧
     [resL1.judgmentTruth coreProg_registered_korean_laws_4 0] = [.tTrue] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2] = [.tTrue, .tFalse, .tTrue] ∧
     [resL2.judgmentTruth coreProg_registered_korean_laws_4 0] = [.tTrue] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2] = [.tTrue, .tFalse, .tTrue] ∧
     [resL3.judgmentTruth coreProg_registered_korean_laws_4 0] = [.tTrue]) := by
  decide

def coreProg_registered_korean_laws_5 : CoreProgram := {
  rules := [
    {
      id          := "RULE-HL-3-1"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.atom (.fact "housingDelivered" none none)) (.cAnd (.atom (.fact "residentRegistrationFiled" none none)) (.atom (.fact "__pred:RULE-HL-3-1:pre_and2" none none))))
      exc         := none
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-HL-3-4"
      rankLevel   := 5
      proponent   := "tenant"
      pre         := (.cAnd (.cOr (.cAnd (.atom (.fact "__guard:RULE-HL-3-4:pre_and0" none none)) (.atom (.judgment 0))) (.cAnd (.cNot (.atom (.fact "__guard:RULE-HL-3-4:pre_and0" none none))) (.cOr (.atom (.judgment 0)) (.atom (.fact "hasOpposingPower" none none))))) (.atom (.fact "ownershipTransferred" none none)))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    }
  ]
  judgments := [.institutionalFact "opposing_power" ["tenant", "house"]]
}

/-- HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4: 상위 인도·전입 사실 없이 stipulatedJudgments(opposing_power=true)로 제3조 제4항 양수인 지위 승계 전 계층 활성화 -/
def coreEnv_HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4 : CaseEnv := {
  factVal := fun
    | "housingDelivered" => ApproxResult.ok .tFalse
    | "ownershipTransferred" => ApproxResult.ok .tTrue
    | "residentRegistrationFiled" => ApproxResult.ok .tFalse
    | "__pred:RULE-HL-3-1:pre_and2" => (ApproxResult.ok .tTrue)
    | "__guard:RULE-HL-3-4:pre_and0" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun
    | 0 => some (ApproxResult.ok .tTrue)
    | _ => none
}

theorem core_conformance_HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4 :
    let resL1 := refEvalProgram coreProg_registered_korean_laws_5 coreEnv_HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4 .epistemic
    let resL2 := refEvalProgram coreProg_registered_korean_laws_5 coreEnv_HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4 .adjudicative
    let resL3 := refEvalProgram coreProg_registered_korean_laws_5 coreEnv_HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4 .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1] = [.tFalse, .tTrue] ∧
     [resL1.judgmentTruth coreProg_registered_korean_laws_5 0] = [.tTrue] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1] = [.tFalse, .tTrue] ∧
     [resL2.judgmentTruth coreProg_registered_korean_laws_5 0] = [.tTrue] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1] = [.tFalse, .tTrue] ∧
     [resL3.judgmentTruth coreProg_registered_korean_laws_5 0] = [.tTrue]) := by
  decide

/-! ### CoreProgram Bundle: cross_domain_licensing — Non-Lease Administrative Licensing Cross-Domain CoreProgram Fixture (Zero Kernel Edits) -/

def coreProg_cross_domain_licensing_6 : CoreProgram := {
  rules := [
    {
      id          := "RULE-LIC-GRANT-EXAM"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.atom (.fact "passedQualificationExam" none none))
      exc         := none
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-GRANT-ACCREDITED"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.atom (.fact "accreditedByBoard" none none))
      exc         := none
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-EXAM-EXPIRED"
      rankLevel   := 5
      proponent   := "agency"
      pre         := (.atom (.fact "examValidityExpired" none none))
      exc         := none
      conclusions := []
      excludes    := [0]
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-DISQUALIFY"
      rankLevel   := 5
      proponent   := "agency"
      pre         := (.atom (.fact "hasStatutoryDisqualification" none none))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := [0]
    },
    {
      id          := "RULE-LIC-OPERATE"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.atom (.judgment 0))
      exc         := some (.atom (.slot "LIC-SLOT-5-SAFETY-DEFECT" .highProbability "agency" none))
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-REVOKE-NORM"
      rankLevel   := 5
      proponent   := "court"
      pre         := (.atom (.fact "examStatuteInvalidated" none none))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := [0]
      rebuts      := []
    },
    {
      id          := "RULE-LIC-AUDIT-VALID"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.cAnd (.atom (.normValid 0)) (.atom (.fact "annualAuditWindowOpen" none none)))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    }
  ]
  judgments := [.institutionalFact "licensed_operator" ["applicant", "facility"]]
}

/-- XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION: 시험 경로가 exclude되더라도 공인 인증 대체 경로가 licensed_operator를 보존하며, 행정청 안전결함 unproven 시 L1 unknown / L2 true / L3 true 분리 -/
def coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tTrue
    | "annualAuditWindowOpen" => ApproxResult.ok .tTrue
    | "examStatuteInvalidated" => ApproxResult.ok .tFalse
    | "examValidityExpired" => ApproxResult.ok .tTrue
    | "hasStatutoryDisqualification" => ApproxResult.ok .tFalse
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun
    | "LIC-SLOT-5-SAFETY-DEFECT" => ApproxResult.ok .tUnknown
    | _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun
    | "LIC-SLOT-5-SAFETY-DEFECT" => true
    | _ => false
  stipulated := fun _ => none
}

theorem core_conformance_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tFalse, .tTrue, .tTrue, .tFalse, .tUnknown, .tFalse, .tTrue] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tFalse, .tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tTrue] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tFalse, .tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tTrue] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue]) := by
  decide

/-- XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE: 안전결함 슬롯 미제출(undecided) 시 L1/L2 모두 unknown을 보존하되 L3 변론주의 종결에서만 RULE-LIC-OPERATE true -/
def coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tFalse
    | "annualAuditWindowOpen" => ApproxResult.ok .tFalse
    | "examStatuteInvalidated" => ApproxResult.ok .tFalse
    | "examValidityExpired" => ApproxResult.ok .tFalse
    | "hasStatutoryDisqualification" => ApproxResult.ok .tFalse
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun _ => none
}

theorem core_conformance_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tTrue, .tFalse, .tFalse, .tFalse, .tUnknown, .tFalse, .tFalse] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tTrue, .tFalse, .tFalse, .tFalse, .tUnknown, .tFalse, .tFalse] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tTrue, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse, .tFalse] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue]) := by
  decide

/-- XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION: 법정 결격사유(rebut)가 시험·공인인증 양 경로 및 직접 전제(stipulated true)의 licensed_operator를 모두 반박 -/
def coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tTrue
    | "annualAuditWindowOpen" => ApproxResult.ok .tFalse
    | "examStatuteInvalidated" => ApproxResult.ok .tFalse
    | "examValidityExpired" => ApproxResult.ok .tFalse
    | "hasStatutoryDisqualification" => ApproxResult.ok .tTrue
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun
    | 0 => some (ApproxResult.ok .tTrue)
    | _ => none
}

theorem core_conformance_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tFalse, .tFalse] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tFalse, .tFalse] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tFalse, .tFalse] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse]) := by
  decide

/-- XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER: 시험 허가 규범 무효화(invalidate) 시 RULE-LIC-GRANT-EXAM과 normValid 소비 규범 RULE-LIC-AUDIT-VALID 모두 전 계층 false -/
def coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tFalse
    | "annualAuditWindowOpen" => ApproxResult.ok .tTrue
    | "examStatuteInvalidated" => ApproxResult.ok .tTrue
    | "examValidityExpired" => ApproxResult.ok .tFalse
    | "hasStatutoryDisqualification" => ApproxResult.ok .tFalse
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun _ => none
}

theorem core_conformance_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tFalse, .tFalse, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tFalse, .tFalse, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tFalse, .tFalse, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse]) := by
  decide

def allCoreConformanceVectorIds : List String := ["HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY", "HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY", "HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE", "HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE", "HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4", "XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION", "XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE", "XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION", "XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER"]

theorem core_conformance_vector_count : allCoreConformanceVectorIds.length = 9 := rfl

end LexKernel.Generated.Conformance
