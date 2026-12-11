import { evaluatePackage } from "../../../application/evaluator.ts";
import { createEventTimeline } from "../../../domain/index.ts";
import type { SemanticVerificationScenario } from "../../../ports/index.ts";

export const housingLeaseDecreeScenarios: ReadonlyArray<SemanticVerificationScenario> = Object.freeze([
  {
    id: "HL-DEC-BI-TEMPORAL-SUPER-PRIORITY",
    description:
      "시행령 제10·11조 Bi-Temporal + ValueExpr: 2022년 담보물권(구 시행령 1.5억) vs 2024년 담보물권(신 시행령 1.65억) 및 1/2 상한을 IR 평가기로 직접 검증",
    run: (pkg) => {
      // 1. 2022-06-01 담보물권 (2021 시행령: 서울 1.5억 상한) -> 보증금 1.55억은 대상 제외
      const res2022 = evaluatePackage(
        pkg,
        createEventTimeline("2026-12-11", { earliestMortgageDate: "2022-06-01" }),
        {
          hasOpposingPowerBeforeAuctionReg: true,
          subsequentToLeaseholdRegOrder: false,
          region: "seoul",
          depositWon: 155_000_000,
          houseValueWon: 300_000_000,
        },
      );
      const r2021 = res2022.find((r) => r.ruleId === "RULE-HL-DEC-10-11-2021");

      // 2. 2024-06-01 담보물권 (2023 시행령: 서울 1.65억/5,500만) -> 보증금 1.55억 => 5,500만원
      const res2024 = evaluatePackage(
        pkg,
        createEventTimeline("2026-12-11", { earliestMortgageDate: "2024-06-01" }),
        {
          hasOpposingPowerBeforeAuctionReg: true,
          subsequentToLeaseholdRegOrder: false,
          region: "seoul",
          depositWon: 155_000_000,
          houseValueWon: 300_000_000,
        },
      );
      const r2023 = res2024.find((r) => r.ruleId === "RULE-HL-DEC-10-11-2023");

      // 3. 주택가액 80,000,001원 홀수 1/2 절사 => 40,000,000원
      const resCapped = evaluatePackage(
        pkg,
        createEventTimeline("2026-12-11", { earliestMortgageDate: "2024-06-01" }),
        {
          hasOpposingPowerBeforeAuctionReg: true,
          subsequentToLeaseholdRegOrder: false,
          region: "seoul",
          depositWon: 100_000_000,
          houseValueWon: 80_000_001,
        },
      );
      const rCapped = resCapped.find((r) => r.ruleId === "RULE-HL-DEC-10-11-2023");

      return {
        scenarioId: "HL-DEC-BI-TEMPORAL-SUPER-PRIORITY",
        description: "시행령 Bi-Temporal 및 주택가액 1/2 상한 IR 평가 검증",
        passed:
          res2022.length === 1 &&
          r2021?.finalEffective === false &&
          res2024.length === 1 &&
          r2023?.finalEffective === true &&
          r2023.computedValues.protectedAmountWon?.value === 55_000_000 &&
          rCapped?.finalEffective === true &&
          rCapped.computedValues.protectedAmountWon?.value === 40_000_000,
        details: {
          sp2022Active: r2021?.finalEffective,
          sp2024Won: r2023?.computedValues.protectedAmountWon?.value,
          halfCappedWon: rCapped?.computedValues.protectedAmountWon?.value,
        },
      };
    },
  },
]);
