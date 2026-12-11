import { evaluateRule } from "../../../application/evaluator.ts";
import type { SemanticVerificationScenario } from "../../../ports/index.ts";

export const civilCodeScenarios: ReadonlyArray<SemanticVerificationScenario> = Object.freeze([
  {
    id: "CIVIL-618-BASIC-FORMATION",
    description: "민법 제618조: 사용·수익 약정과 차임 약정이 모두 있을 때만 임대차 성립",
    run: (pkg) => {
      const rule = pkg.rules.find((r) => r.id === "RULE-CIVIL-618")!;
      const valid = evaluateRule(rule, { agreedUseAndProfit: true, agreedRentPayment: true });
      const missingRent = evaluateRule(rule, { agreedUseAndProfit: true, agreedRentPayment: false });
      return {
        scenarioId: "CIVIL-618-BASIC-FORMATION",
        description: "민법 제618조 쌍무·낙성 계약 성립 검증",
        passed: valid.burdenResolvedActive === true && missingRent.burdenResolvedActive === false,
      };
    },
  },
]);
