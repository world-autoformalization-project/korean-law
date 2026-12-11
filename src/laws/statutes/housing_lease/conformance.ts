/**
 * Cross-Backend Conformance Vectors (`TS ≡ Lean 4`) — Housing Lease Protection Act (주택임대차보호법)
 * Covers Layers 1 (Epistemic K3), 2 (Adjudicative K3), and 3 (Civil Pleading Closure) across
 * temporal oracles, guardedFallback, ProofStandard thresholds, proponentParty, slots, and overrides.
 */

import { createEventTimeline } from "../../../domain/index.ts";
import type { ConformanceTestVector } from "../../../ports/index.ts";

const TL_NEXT_DAY_OK = createEventTimeline("2026-03-02", {
  housingDeliveryDate: "2026-03-01",
  residentRegistrationDate: "2026-03-01",
});
const TL_SAME_DAY_NOT_YET = createEventTimeline("2026-03-01", {
  housingDeliveryDate: "2026-03-01",
  residentRegistrationDate: "2026-03-01",
});
const TL_RENEWAL_IN_WINDOW = createEventTimeline("2026-08-01", {
  leaseExpiryDate: "2026-12-31",
  renewalDemandDate: "2026-08-01",
});
const TL_RENEWAL_EXPIRED = createEventTimeline("2026-11-15", {
  leaseExpiryDate: "2026-12-31",
  renewalDemandDate: "2026-11-15",
});
const TL_RENT_1YR_OK = createEventTimeline("2026-06-01", {
  lastRentAgreementOrIncreaseDate: "2025-05-01",
});

const NO_OTHER_REFUSAL_GROUNDS = {
  fraudulentLease: false,
  agreedCompensation: false,
  unauthorizedSublease: false,
  grossNegligenceDamage: false,
  housingDestroyed: false,
  demolitionOrReconstruction: false,
} as const;

export const housingLeaseConformanceVectors: ReadonlyArray<ConformanceTestVector> = Object.freeze<
  ReadonlyArray<ConformanceTestVector>
>([
  // Art. 3(1) Opposing Power
  {
    vectorId: "HL_3_1_NEXT_DAY_ACTIVE",
    ruleId: "RULE-HL-3-1",
    description: "인도·전입신고 완료 익일 0시 도래 시 대항력 L1/L2 tTrue, L3 true",
    timeline: TL_NEXT_DAY_OK,
    facts: { housingDelivered: true, residentRegistrationFiled: true },
    expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_3_1_SAME_DAY_INACTIVE",
    ruleId: "RULE-HL-3-1",
    description: "인도·전입신고 당일에는 익일 0시 미도래로 L1/L2 tFalse, L3 false",
    timeline: TL_SAME_DAY_NOT_YET,
    facts: { housingDelivered: true, residentRegistrationFiled: true },
    expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
  },
  {
    vectorId: "HL_3_1_MISSING_DATE_UNKNOWN",
    ruleId: "RULE-HL-3-1",
    description: "인도·전입일자 미입력 시 시간 조건 미확정(L1/L2 tUnknown, L3 false)",
    facts: { housingDelivered: true, residentRegistrationFiled: true },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: false },
  },

  // Art. 3-3(1) Applicant vs Court Power + proponentParty + primaFacie ProofStandard
  {
    vectorId: "HL_3_3_1_ORDER_PRIMA_FACIE_PROVED",
    ruleId: "RULE-HL-3_3-1-ORDER",
    description: "소명(primaFacie) 충족 시 법원 발령 권한 L1/L2 tTrue, L3 true",
    facts: {
      leaseholdRegApplicationFiled: true,
      causePrimaFacieShown: { kind: "proved", std: "primaFacie" },
    },
    expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS",
    ruleId: "RULE-HL-3_3-1-ORDER",
    description: "proponentParty='tenant' 하에서 임차인 소명 unproven 시 L1 tUnknown, L2 tFalse, L3 false",
    facts: {
      leaseholdRegApplicationFiled: true,
      causePrimaFacieShown: { kind: "unproven", burdenBearer: "tenant", std: "primaFacie" },
    },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "false", burdenResolvedActive: false },
  },
  {
    vectorId: "HL_3_3_1_APPLY_OMITTED_UNKNOWN",
    ruleId: "RULE-HL-3_3-1-APPLY",
    description: "소명 사실 미입력(omitted) 시 L1/L2 모두 tUnknown, L3 false",
    facts: { leaseEnded: true, depositUnreturned: true },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: false },
  },

  // Art. 3-4 Typed Judgment (`opposing_power`) dependency
  {
    vectorId: "HL_3_4_EFFECTIVE_CHAIN_ACTIVE",
    ruleId: "RULE-HL-3-4",
    description: "대항력 명제(opposing_power) 성립 및 소유권 이전 시 양수인 지위 승계 L1/L2 tTrue",
    facts: { ownershipTransferred: true },
    judgmentTruths: { "institutionalFact:opposing_power(tenant,house)": "true" },
    expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_3_4_UNDECIDED_DEP_UNKNOWN",
    ruleId: "RULE-HL-3-4",
    description: "대항력 명제(opposing_power) 미확정이고 직접 대항력 사실 미입력 시 L1/L2 tUnknown",
    facts: { ownershipTransferred: true },
    judgmentTruths: { "institutionalFact:opposing_power(tenant,house)": "unknown" },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: false },
  },

  // Art. 6-3(1) Renewal Demand — L1 vs L2 vs L3 Divergence + Slot ProofStandard + guardedFallback
  {
    vectorId: "HL_6_3_1_OPEN_SLOTS_PLEADING_CLOSURE",
    ruleId: "RULE-HL-6_3-1",
    description: "예외 슬롯 undecided 시 L1/L2 tUnknown이나 L3 민사 변론주의 종결(true) 성립",
    timeline: TL_RENEWAL_IN_WINDOW,
    facts: { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0 },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_6_3_1_UNPROVEN_RESIDENCE_ADJUDICATIVE_TRUE",
    ruleId: "RULE-HL-6_3-1",
    description: "1~7호 거절사유 부존재 + 임대인(opponent) 실거주·중대사유 모두 unproven 시 L1 tUnknown, L2 tTrue, L3 true",
    timeline: TL_RENEWAL_IN_WINDOW,
    facts: {
      renewalUsedCount: 0,
      tenantDemandedRenewal: true,
      overdueRentMonths: 0,
      ...NO_OTHER_REFUSAL_GROUNDS,
    },
    slotInputs: {
      "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE": { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
      "HL-SLOT-6_3-1-9-SERIOUS-REASON": { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
    },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED",
    ruleId: "RULE-HL-6_3-1",
    description: "1~7호 거절사유 부존재 + highProbability 요건 슬롯에 primaFacie만 제출 시 증명도 미달 -> L1 tUnknown, L2 tTrue, L3 true",
    timeline: TL_RENEWAL_IN_WINDOW,
    facts: {
      renewalUsedCount: 0,
      tenantDemandedRenewal: true,
      overdueRentMonths: 0,
      ...NO_OTHER_REFUSAL_GROUNDS,
    },
    slotInputs: {
      "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE": { kind: "proved", std: "primaFacie" },
      "HL-SLOT-6_3-1-9-SERIOUS-REASON": { kind: "disproved", std: "highProbability" },
    },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_6_3_1_PROVED_RESIDENCE_DEFEATS_RENEWAL",
    ruleId: "RULE-HL-6_3-1",
    description: "임대인 실거주 highProbability 입증 시 예외 성립 -> L1/L2 tFalse, L3 false",
    timeline: TL_RENEWAL_IN_WINDOW,
    facts: { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0 },
    slotInputs: {
      "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE": { kind: "proved", std: "highProbability" },
    },
    expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
  },
  {
    vectorId: "HL_6_3_1_EXPIRED_WINDOW_BLOCKS_FALLBACK",
    ruleId: "RULE-HL-6_3-1",
    description: "정규 만료일 도과 시 근사 monthsBeforeExpiry=4로 우회 불가(L1/L2 tFalse)",
    timeline: TL_RENEWAL_EXPIRED,
    facts: {
      renewalUsedCount: 0,
      tenantDemandedRenewal: true,
      overdueRentMonths: 0,
      monthsBeforeExpiry: 4,
    },
    expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
  },

  // Art. 7(1) Rent Increase — Ordinance Cap, Ratio Bypass Blocked, Unknown vs Null Ordinance, Precondition Slot
  {
    vectorId: "HL_7_1_ORDINANCE_CAP_MET",
    ruleId: "RULE-HL-7-1",
    description: "조례 상한 300bps(3%) 이내 요청 + 부적절 슬롯 입증 시 L1/L2 tTrue, L3 true",
    timeline: TL_RENT_1YR_OK,
    facts: {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_030_000,
      localOrdinanceCapBps: 300,
    },
    slotInputs: {
      "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" },
    },
    expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_7_1_ORDINANCE_EXCEEDED_RATIO_BYPASS_BLOCKED",
    ruleId: "RULE-HL-7-1",
    description: "조례 3% 초과(1,040,000원) 시 보조 증액률 4%로 우회 불가(L1/L2 tFalse)",
    timeline: TL_RENT_1YR_OK,
    facts: {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_040_000,
      localOrdinanceCapBps: 300,
      requestedIncreaseRatioPct: 4,
    },
    slotInputs: {
      "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" },
    },
    expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
  },
  {
    vectorId: "HL_7_1_MISSING_ORDINANCE_UNKNOWN",
    ruleId: "RULE-HL-7-1",
    description: "조례 상한 미입력(undefined) 시 K3 불확실성 보존(L1/L2 tUnknown, L3 false)",
    timeline: TL_RENT_1YR_OK,
    facts: {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_030_000,
    },
    slotInputs: {
      "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" },
    },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: false },
  },
  {
    vectorId: "HL_7_1_NULL_ORDINANCE_5PCT_CAP_ACTIVE",
    ruleId: "RULE-HL-7-1",
    description: "조례 부존재 확정(null) 시 법정 5% 상한 적용으로 L1/L2 tTrue, L3 true",
    timeline: TL_RENT_1YR_OK,
    facts: {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_050_000,
      localOrdinanceCapBps: null,
    },
    slotInputs: {
      "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" },
    },
    expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_7_1_UNPROVEN_SLOT_PROPONENT_FAILS",
    ruleId: "RULE-HL-7-1",
    description: "증액 부적절성 슬롯 unproven(부담: $proponent) 시 L1 tUnknown, L2 tFalse, L3 false",
    timeline: TL_RENT_1YR_OK,
    facts: {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_030_000,
      localOrdinanceCapBps: null,
    },
    slotInputs: {
      "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
    },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "false", burdenResolvedActive: false },
  },

  // Art. 10 Mandatory Asymmetric Protection
  {
    vectorId: "HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE",
    ruleId: "RULE-HL-10",
    description: "법 위반 및 임차인 불리 약정 시 강행무효 규범 L1/L2 tTrue, L3 true",
    facts: { clauseViolatesHousingLeaseAct: true, clauseUnfavorableToTenant: true },
    expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "HL_10_FAVORABLE_CLAUSE_INACTIVE",
    ruleId: "RULE-HL-10",
    description: "임차인에게 유리한 약정 시 제10조 무효 규범 미적용(L1/L2 tFalse)",
    facts: { clauseViolatesHousingLeaseAct: true, clauseUnfavorableToTenant: false },
    expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
  },
]);
