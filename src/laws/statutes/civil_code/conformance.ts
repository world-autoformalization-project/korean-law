/**
 * Cross-Backend Conformance Vectors (`TS ≡ Lean 4`) — Civil Code Art. 618 (민법 제618조)
 */

import type { ConformanceTestVector } from "../../../ports/index.ts";

export const civilCodeConformanceVectors: ReadonlyArray<ConformanceTestVector> = Object.freeze<
  ReadonlyArray<ConformanceTestVector>
>([
  {
    vectorId: "CIVIL_618_ALL_PROVED",
    ruleId: "RULE-CIVIL-618",
    description: "사용·수익 약정과 차임 지급 약정 모두 충족 시 L1/L2 tTrue, L3 true",
    facts: { agreedUseAndProfit: true, agreedRentPayment: true },
    expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
  },
  {
    vectorId: "CIVIL_618_OMITTED_PRESERVES_UNKNOWN",
    ruleId: "RULE-CIVIL-618",
    description: "차임 지급 약정 미입력(undefined) 시 L1/L2 모두 tUnknown, L3 false",
    facts: { agreedUseAndProfit: true },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: false },
  },
  {
    vectorId: "CIVIL_618_UNPROVEN_TENANT_NON_LIQUET",
    ruleId: "RULE-CIVIL-618",
    description: "임차인(proponent) 부담 요건이 명시적 unproven이면 L1 tUnknown, L2 tFalse, L3 false",
    facts: {
      agreedUseAndProfit: true,
      agreedRentPayment: { kind: "unproven", burdenBearer: "tenant", std: "highProbability" },
    },
    expected: { epistemicTruth: "unknown", adjudicativeTruth: "false", burdenResolvedActive: false },
  },
  {
    vectorId: "CIVIL_618_DISPROVED_FALSE",
    ruleId: "RULE-CIVIL-618",
    description: "차임 약정 반증(disproved) 시 L1/L2 모두 tFalse, L3 false",
    facts: {
      agreedUseAndProfit: true,
      agreedRentPayment: { kind: "disproved", std: "highProbability" },
    },
    expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
  },
]);
