/**
 * Cross-Backend Conformance Vectors (`TS ≡ Lean 4`) — Housing Lease Protection Act (주택임대차보호법)
 * Covers Layers 1 (Epistemic K3), 2 (Adjudicative K3), and 3 (Civil Pleading Closure) across
 * temporal oracles, guardedFallback, ProofStandard thresholds, proponentParty, slots, and overrides.
 */

import {
  canonicalJudgmentKey,
  createEventTimeline,
  institutionalFactKey,
} from "../../../domain/index.ts";
import type {
  ConformanceTestVector,
  CoreProgramConformanceVector,
} from "../../../ports/index.ts";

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
    description: "조례 상한 미입력(undefined)이고 5% 이내 요청 시 K3 불확실성 보존(L1/L2 tUnknown, L3 false)",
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
    vectorId: "HL_7_1_EXCEEDING_5PCT_MISSING_ORDINANCE_FALSE",
    ruleId: "RULE-HL-7-1",
    description: "v0.7 AFT 구간 정밀도: 조례 미입력(undefined)이어도 법정 5% 상한 초과(1,060,000원) 시 확정 거짓(L1/L2 tFalse, L3 false)",
    timeline: TL_RENT_1YR_OK,
    facts: {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_060_000,
    },
    slotInputs: {
      "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" },
    },
    expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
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

const OPPOSING_POWER_KEY = institutionalFactKey("opposing_power", ["tenant", "house"]);
const PRIORITY_QUAL_KEY = institutionalFactKey("priority_repayment_qualification", ["tenant", "house"]);
const SUPER_PRIORITY_KEY = institutionalFactKey("super_priority_eligible", ["tenant", "house"]);
const IMPLIED_RENEWAL_KEY = institutionalFactKey("implied_lease_renewal", ["tenant", "landlord", "house"]);

const TL_TERMINATION_3M_ELAPSED = createEventTimeline("2026-08-01", {
  leaseExpiryDate: "2026-01-31",
  terminationNoticeReceiptDate: "2026-04-01",
});

const TL_SUPER_PRIORITY_2024 = createEventTimeline("2026-06-01", {
  earliestMortgageDate: "2024-03-01",
});

/**
 * v0.7 (S6): Multi-rule `CoreProgram` + AFT Judgment-WFS Conformance Vectors (`TS ≡ Lean 4`)
 * Verified end-to-end across ALL 3 layers (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`)
 * via Lean 4 `LexKernel.Semantics.refEvalProgram` (`by decide`).
 */
export const housingLeaseCoreProgramVectors: ReadonlyArray<CoreProgramConformanceVector> = Object.freeze<
  ReadonlyArray<CoreProgramConformanceVector>
>([
  {
    vectorId: "HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY",
    description:
      "제3조 제1항(당일 미도래 false) 비활성 시에도 제3조의3 제5항 임차권등기 신규 취득이 opposing_power·priority_repayment_qualification을 독립 도출하여 제3조 제4항·제3조의2 제2항 활성화",
    ruleIds: [
      "RULE-HL-3-1",
      "RULE-HL-3_3-5-ACQUIRE",
      "RULE-HL-3-4",
      "RULE-HL-3_2-2",
    ],
    timeline: TL_SAME_DAY_NOT_YET,
    facts: {
      housingDelivered: true,
      residentRegistrationFiled: true,
      leaseholdRegistrationCompleted: true,
      isPriorRegisteredTenant: false,
      subsequentToLeaseholdRegOrder: false,
      ownershipTransferred: true,
      hasFixedDate: true,
      auctionOrPublicSale: true,
    },
    expected: {
      epistemic: {
        rules: {
          "RULE-HL-3-1": "false",
          "RULE-HL-3_3-5-ACQUIRE": "true",
          "RULE-HL-3-4": "true",
          "RULE-HL-3_2-2": "true",
        },
        judgments: {
          [canonicalJudgmentKey(OPPOSING_POWER_KEY)]: "true",
          [canonicalJudgmentKey(PRIORITY_QUAL_KEY)]: "true",
        },
      },
      adjudicative: {
        rules: {
          "RULE-HL-3-1": "false",
          "RULE-HL-3_3-5-ACQUIRE": "true",
          "RULE-HL-3-4": "true",
          "RULE-HL-3_2-2": "true",
        },
        judgments: {
          [canonicalJudgmentKey(OPPOSING_POWER_KEY)]: "true",
          [canonicalJudgmentKey(PRIORITY_QUAL_KEY)]: "true",
        },
      },
      pleadingClosure: {
        rules: {
          "RULE-HL-3-1": "false",
          "RULE-HL-3_3-5-ACQUIRE": "true",
          "RULE-HL-3-4": "true",
          "RULE-HL-3_2-2": "true",
        },
        judgments: {
          [canonicalJudgmentKey(OPPOSING_POWER_KEY)]: "true",
          [canonicalJudgmentKey(PRIORITY_QUAL_KEY)]: "true",
        },
      },
    },
  },
  {
    vectorId: "HL_CORE_ART3_3_6_REBUTS_DECREE_SUPER_PRIORITY",
    description:
      "법률(rank 5) 제3조의3 제6항이 시행령(rank 4) 제10·11조 및 직접 전제(stipulated true)의 super_priority_eligible 명제를 전 계층에서 반박(rebut)",
    ruleIds: ["RULE-HL-3_3-6", "RULE-HL-DEC-10-11-2023"],
    timeline: TL_SUPER_PRIORITY_2024,
    facts: {
      leaseholdRegistrationCompleted: true,
      subsequentToLeaseholdRegOrder: true,
      hasOpposingPowerBeforeAuctionReg: true,
      region: "seoul",
      depositWon: 100_000_000,
    },
    stipulatedJudgments: [{ key: SUPER_PRIORITY_KEY, value: "true" }],
    expected: {
      epistemic: {
        rules: {
          "RULE-HL-3_3-6": "true",
          "RULE-HL-DEC-10-11-2023": "false",
        },
        judgments: { [canonicalJudgmentKey(SUPER_PRIORITY_KEY)]: "false" },
      },
      adjudicative: {
        rules: {
          "RULE-HL-3_3-6": "true",
          "RULE-HL-DEC-10-11-2023": "false",
        },
        judgments: { [canonicalJudgmentKey(SUPER_PRIORITY_KEY)]: "false" },
      },
      pleadingClosure: {
        rules: {
          "RULE-HL-3_3-6": "true",
          "RULE-HL-DEC-10-11-2023": "false",
        },
        judgments: { [canonicalJudgmentKey(SUPER_PRIORITY_KEY)]: "false" },
      },
    },
  },
  {
    vectorId: "HL_CORE_ART6_3_EXCLUDES_ART6_1_L1_L2_L3_DIVERGENCE",
    description:
      "임대인 실거주·중대사유 unproven 시 제6조의3 제1항의 제6조 제1항 exclude가 L1 unknown / L2 true(제6조1항·제6조2항 false) / L3 true로 보조 사실 없이 정확히 분기",
    ruleIds: ["RULE-HL-6_3-1", "RULE-HL-6-1", "RULE-HL-6-2"],
    timeline: TL_RENEWAL_IN_WINDOW,
    facts: {
      renewalUsedCount: 0,
      tenantDemandedRenewal: true,
      overdueRentMonths: 0,
      ...NO_OTHER_REFUSAL_GROUNDS,
      landlordNotifiedIn6To2Months: false,
      tenantNotifiedBefore2Months: false,
    },
    slotInputs: {
      "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE": { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
      "HL-SLOT-6_3-1-9-SERIOUS-REASON": { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
      "HL-SLOT-6-3-MATERIAL-BREACH": { kind: "disproved", std: "highProbability" },
    },
    expected: {
      epistemic: {
        rules: {
          "RULE-HL-6_3-1": "unknown",
          "RULE-HL-6-1": "unknown",
          "RULE-HL-6-2": "unknown",
        },
        judgments: {
          [canonicalJudgmentKey(IMPLIED_RENEWAL_KEY)]: "unknown",
        },
      },
      adjudicative: {
        rules: {
          "RULE-HL-6_3-1": "true",
          "RULE-HL-6-1": "false",
          "RULE-HL-6-2": "false",
        },
        judgments: {
          [canonicalJudgmentKey(IMPLIED_RENEWAL_KEY)]: "false",
        },
      },
      pleadingClosure: {
        rules: {
          "RULE-HL-6_3-1": "true",
          "RULE-HL-6-1": "false",
          "RULE-HL-6-2": "false",
        },
        judgments: {
          [canonicalJudgmentKey(IMPLIED_RENEWAL_KEY)]: "false",
        },
      },
    },
  },
  {
    vectorId: "HL_CORE_IMPLIED_RENEWAL_CHAIN_AND_ART6_2_EXCLUDE",
    description:
      "제6조 제1항 -> implied_lease_renewal 명제 -> 제6조 제2항 및 제6조의2 3개월 경과 해지권(exclude) 연쇄가 보조 사실 없이 전 계층 정합",
    ruleIds: ["RULE-HL-6-1", "RULE-HL-6-2", "RULE-HL-6_2-1"],
    timeline: TL_TERMINATION_3M_ELAPSED,
    facts: {
      landlordNotifiedIn6To2Months: false,
      tenantNotifiedBefore2Months: false,
      overdueRentMonths: 0,
      tenantSentTerminationNotice: true,
    },
    slotInputs: {
      "HL-SLOT-6-3-MATERIAL-BREACH": { kind: "disproved", std: "highProbability" },
    },
    expected: {
      epistemic: {
        rules: {
          "RULE-HL-6-1": "true",
          "RULE-HL-6-2": "false",
          "RULE-HL-6_2-1": "true",
        },
        judgments: { [canonicalJudgmentKey(IMPLIED_RENEWAL_KEY)]: "true" },
      },
      adjudicative: {
        rules: {
          "RULE-HL-6-1": "true",
          "RULE-HL-6-2": "false",
          "RULE-HL-6_2-1": "true",
        },
        judgments: { [canonicalJudgmentKey(IMPLIED_RENEWAL_KEY)]: "true" },
      },
      pleadingClosure: {
        rules: {
          "RULE-HL-6-1": "true",
          "RULE-HL-6-2": "false",
          "RULE-HL-6_2-1": "true",
        },
        judgments: { [canonicalJudgmentKey(IMPLIED_RENEWAL_KEY)]: "true" },
      },
    },
  },
  {
    vectorId: "HL_CORE_STIPULATED_OPPOSING_POWER_DRIVES_ART3_4",
    description:
      "상위 인도·전입 사실 없이 stipulatedJudgments(opposing_power=true)로 제3조 제4항 양수인 지위 승계 전 계층 활성화",
    ruleIds: ["RULE-HL-3-1", "RULE-HL-3-4"],
    timeline: TL_NEXT_DAY_OK,
    facts: {
      housingDelivered: false,
      residentRegistrationFiled: false,
      ownershipTransferred: true,
    },
    stipulatedJudgments: [{ key: OPPOSING_POWER_KEY, value: "true" }],
    expected: {
      epistemic: {
        rules: { "RULE-HL-3-1": "false", "RULE-HL-3-4": "true" },
        judgments: { [canonicalJudgmentKey(OPPOSING_POWER_KEY)]: "true" },
      },
      adjudicative: {
        rules: { "RULE-HL-3-1": "false", "RULE-HL-3-4": "true" },
        judgments: { [canonicalJudgmentKey(OPPOSING_POWER_KEY)]: "true" },
      },
      pleadingClosure: {
        rules: { "RULE-HL-3-1": "false", "RULE-HL-3-4": "true" },
        judgments: { [canonicalJudgmentKey(OPPOSING_POWER_KEY)]: "true" },
      },
    },
  },
]);
