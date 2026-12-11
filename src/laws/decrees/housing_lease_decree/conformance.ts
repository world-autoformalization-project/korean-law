/**
 * Cross-Backend Conformance Vectors (`TS ≡ Lean 4`) — Housing Lease Decree Art. 10–11 (시행령 제10·11조)
 */

import { createEventTimeline } from "../../../domain/index.ts";
import type { ConformanceTestVector } from "../../../ports/index.ts";

const TL_2023_DECREE = createEventTimeline("2026-05-01", { earliestMortgageDate: "2024-03-01" });
const TL_2021_DECREE = createEventTimeline("2026-05-01", { earliestMortgageDate: "2022-06-01" });

export const housingLeaseDecreeConformanceVectors: ReadonlyArray<ConformanceTestVector> =
  Object.freeze<ReadonlyArray<ConformanceTestVector>>([
    {
      vectorId: "HL_DEC_2023_SEOUL_BOUNDARY_ACTIVE",
      ruleId: "RULE-HL-DEC-10-11-2023",
      description: "2023 시행령 서울 165,000,000원 경계 충족 시 최우선변제 L1/L2 tTrue, L3 true",
      timeline: TL_2023_DECREE,
      facts: {
        hasOpposingPowerBeforeAuctionReg: true,
        subsequentToLeaseholdRegOrder: false,
        region: "seoul",
        depositWon: 165_000_000,
      },
      expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
    },
    {
      vectorId: "HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED",
      ruleId: "RULE-HL-DEC-10-11-2023",
      description: "2023 시행령 서울 165,000,001원(+1원 초과) 시 L1/L2 tFalse, L3 false",
      timeline: TL_2023_DECREE,
      facts: {
        hasOpposingPowerBeforeAuctionReg: true,
        subsequentToLeaseholdRegOrder: false,
        region: "seoul",
        depositWon: 165_000_001,
      },
      expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
    },
    {
      vectorId: "HL_DEC_2023_SUBSEQUENT_TENANT_EXCLUDED",
      ruleId: "RULE-HL-DEC-10-11-2023",
      description: "임차권등기 후속 임차인(subsequentToLeaseholdRegOrder=true) 배제 L1/L2 tFalse",
      timeline: TL_2023_DECREE,
      facts: {
        hasOpposingPowerBeforeAuctionReg: true,
        subsequentToLeaseholdRegOrder: true,
        region: "seoul",
        depositWon: 50_000_000,
      },
      expected: { epistemicTruth: "false", adjudicativeTruth: "false", burdenResolvedActive: false },
    },
    {
      vectorId: "HL_DEC_2023_MISSING_REGION_UNKNOWN",
      ruleId: "RULE-HL-DEC-10-11-2023",
      description: "지역(region) 미입력 시 Bi-Temporal 표 조회 미확정 -> L1/L2 tUnknown, L3 false",
      timeline: TL_2023_DECREE,
      facts: {
        hasOpposingPowerBeforeAuctionReg: true,
        subsequentToLeaseholdRegOrder: false,
        depositWon: 50_000_000,
      },
      expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: false },
    },
    {
      vectorId: "HL_DEC_2023_OMITTED_EXCEPTION_PLEADING_CLOSURE",
      ruleId: "RULE-HL-DEC-10-11-2023",
      description: "후속 임차인 예외 사실 미입력 시 L1/L2 tUnknown이나 L3 변론주의 종결(true) 성립",
      timeline: TL_2023_DECREE,
      facts: {
        hasOpposingPowerBeforeAuctionReg: true,
        region: "seoul",
        depositWon: 50_000_000,
      },
      expected: { epistemicTruth: "unknown", adjudicativeTruth: "unknown", burdenResolvedActive: true },
    },
    {
      vectorId: "HL_DEC_2021_SEOUL_150M_ACTIVE",
      ruleId: "RULE-HL-DEC-10-11-2021",
      description: "2021 시행령 기준일(2022-06-01) 서울 150,000,000원 충족 시 L1/L2 tTrue, L3 true",
      timeline: TL_2021_DECREE,
      facts: {
        hasOpposingPowerBeforeAuctionReg: true,
        subsequentToLeaseholdRegOrder: false,
        region: "seoul",
        depositWon: 150_000_000,
      },
      expected: { epistemicTruth: "true", adjudicativeTruth: "true", burdenResolvedActive: true },
    },
  ]);
