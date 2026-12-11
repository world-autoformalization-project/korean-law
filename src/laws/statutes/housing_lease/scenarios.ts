/**
 * 주택임대차보호법 Gate 3 자체 시맨틱·Cut-Set·ValueExpr·EventTimeline·MutatisMutandis·분리규범 검증 시나리오
 */

import { evaluatePackage, evaluateRule } from "../../../application/evaluator.ts";
import { createEventTimeline } from "../../../domain/index.ts";
import type { SemanticVerificationScenario } from "../../../ports/index.ts";
import { HOUSING_LEASE_SLOTS as SLOTS } from "./slots.ts";

export const housingLeaseScenarios: ReadonlyArray<SemanticVerificationScenario> = Object.freeze([
  {
    id: "HL-6_3-CUTSET-AND-NON-LIQUET",
    description:
      "제6조의3: 역법 6~2개월 전 기간 내 실거주 입증부족(Non Liquet) 시 임차인 승 + CRITICAL 슬롯 식별; 기간 도과 시 IRRELEVANT 판별",
    run: (pkg) => {
      const rule6_3 = pkg.rules.find((r) => r.id === "RULE-HL-6_3-1")!;
      const inside = evaluateRule(
        rule6_3,
        { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0 },
        {
          [SLOTS.actualResidenceArt6_3_8.slotId]: {
            kind: "unproven",
            burdenBearer: "landlord",
            std: "highProbability",
          },
          [SLOTS.seriousReasonArt6_3_9.slotId]: { kind: "disproved", std: "highProbability" },
        },
        {
          timeline: createEventTimeline("2026-05-15", {
            leaseExpiryDate: "2026-08-31",
            renewalDemandDate: "2026-05-15",
          }),
        },
      );
      const outside = evaluateRule(
        rule6_3,
        { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0 },
        {},
        {
          timeline: createEventTimeline("2026-07-01", {
            leaseExpiryDate: "2026-08-31",
            renewalDemandDate: "2026-07-01",
          }),
        },
      );
      return {
        scenarioId: "HL-6_3-CUTSET-AND-NON-LIQUET",
        description: "제6조의3 역법 윈도우 + Cut-Set + 입증책임(Non Liquet) 검증",
        passed:
          inside.burdenResolvedActive === true &&
          inside.criticalSlots.some((c) => c.slot.slotId === SLOTS.actualResidenceArt6_3_8.slotId) &&
          outside.statusUnderOpenSlots === "DETERMINED_INACTIVE" &&
          outside.criticalSlots.length === 0,
        details: {
          insideCritical: inside.criticalSlots.map((c) => c.slot.slotId),
          outsideStatus: outside.statusUnderOpenSlots,
        },
      };
    },
  },
  {
    id: "HL-7-AND-6_3-6-VALUE-EXPR",
    description: "제7조 5%(원단위 절사) 증액 상한 및 제6조의3 제6항 손해배상 3중 하한 ValueExpr IR 평가 검증",
    run: (pkg) => {
      const rule7 = pkg.rules.find((r) => r.id === "RULE-HL-7-1")!;
      const rule6_3_5 = pkg.rules.find((r) => r.id === "RULE-HL-6_3-5")!;

      const rentOk = evaluateRule(
        rule7,
        { currentRentWon: 100_000_019, requestedRentWon: 105_000_019, localOrdinanceCapBps: null },
        { [SLOTS.inappropriateRentArt7.slotId]: { kind: "proved", std: "highProbability" } },
        {
          timeline: createEventTimeline("2026-03-02", {
            lastRentAgreementOrIncreaseDate: "2025-03-01",
          }),
        },
      );
      const rentExceededBy1Won = evaluateRule(
        rule7,
        { currentRentWon: 100_000_019, requestedRentWon: 105_000_020, localOrdinanceCapBps: null },
        { [SLOTS.inappropriateRentArt7.slotId]: { kind: "proved", std: "highProbability" } },
        {
          timeline: createEventTimeline("2026-03-02", {
            lastRentAgreementOrIncreaseDate: "2025-03-01",
          }),
        },
      );
      const dmg = evaluateRule(
        rule6_3_5,
        {
          refusedUnderActualResidence: true,
          leasedToThirdPartyBefore2Years: true,
          monthlyConvertedRentWon: 1_500_000,
          thirdPartyMonthlyRentDiffWon: 400_000,
          actualDamagesWon: 5_000_000,
        },
        { [SLOTS.justCauseThirdPartyLeaseArt6_3_5.slotId]: { kind: "disproved", std: "highProbability" } },
      );

      return {
        scenarioId: "HL-7-AND-6_3-6-VALUE-EXPR",
        description: "제7조 5% 원단위 절사 상한 및 제6조의3 제6항 손해배상 ValueExpr 검증",
        passed:
          rentOk.burdenResolvedActive === true &&
          rentOk.computedValues.maxRentAfterIncreaseWon?.value === 105_000_019 &&
          rentExceededBy1Won.burdenResolvedActive === false &&
          dmg.burdenResolvedActive === true &&
          dmg.computedValues.statutoryDamagesWon?.value === 9_600_000,
        details: {
          maxRentAfterIncreaseWon: rentOk.computedValues.maxRentAfterIncreaseWon?.value,
          rentExceededBy1WonActive: rentExceededBy1Won.burdenResolvedActive,
          statutoryDamagesWon: dmg.computedValues.statutoryDamagesWon?.value,
        },
      };
    },
  },
  {
    id: "HL-3-1-NEXT-DAY-ZERO-HOUR-AND-6_3-4-MUTATIS-MUTANDIS",
    description:
      "제3조 제1항 익일 0시 EventTimeline 자동 판별 + 제6조의3 제4항 준용 자동 전개 + 제3조의3 제5/6항 분리 검증",
    run: (pkg) => {
      // 1. 제3조 제1항: 당일(2026-03-01)은 비활성, 익일(2026-03-02)은 활성
      const sameDay = evaluatePackage(
        pkg,
        createEventTimeline("2026-03-01", {
          housingDeliveryDate: "2026-03-01",
          residentRegistrationDate: "2026-03-01",
        }),
        { housingDelivered: true, residentRegistrationFiled: true },
      );
      const nextDay = evaluatePackage(
        pkg,
        createEventTimeline("2026-03-02", {
          housingDeliveryDate: "2026-03-01",
          residentRegistrationDate: "2026-03-01",
        }),
        { housingDelivered: true, residentRegistrationFiled: true },
      );
      const art3SameDay = sameDay.find((r) => r.ruleId === "RULE-HL-3-1")!;
      const art3NextDay = nextDay.find((r) => r.ruleId === "RULE-HL-3-1")!;

      // 2. 제6조의3 제4항 준용 전개: renewedByDemand=true일 때 원규칙(6_2-1)은 비활성, 파생규칙(6_3-4-DERIVED)은 3개월 경과 후 활성
      const mmEval = evaluatePackage(
        pkg,
        createEventTimeline("2026-03-01", { terminationNoticeReceiptDate: "2025-11-30" }),
        {
          renewedByImpliedRenewal: false,
          renewedByDemand: true,
          tenantSentTerminationNotice: true,
        },
      );
      const art6_2 = mmEval.find((r) => r.ruleId === "RULE-HL-6_2-1")!;
      const derived6_3_4 = mmEval.find((r) => r.ruleId === "RULE-HL-6_3-4-DERIVED")!;

      // 3. 제3조의3 제5항(신규취득 vs 기존유지) 및 제6항(후속 임차인) 분리: 기존 임차인 평가 시 제8조가 override되지 않음
      const priorTenant = evaluatePackage(pkg, "2026-05-01", {
        leaseholdRegistrationCompleted: true,
        isPriorRegisteredTenant: true,
        subsequentToLeaseholdRegOrder: false,
        hasOpposingPowerBeforeAuctionReg: true,
        withinDecreeSmallTenantThreshold: true,
      });
      const r3_3_5Acquire = priorTenant.find((r) => r.ruleId === "RULE-HL-3_3-5-ACQUIRE")!;
      const r3_3_5Preserve = priorTenant.find((r) => r.ruleId === "RULE-HL-3_3-5-PRESERVE")!;
      const r3_3_6 = priorTenant.find((r) => r.ruleId === "RULE-HL-3_3-6")!;
      const r8_1 = priorTenant.find((r) => r.ruleId === "RULE-HL-8-1")!;

      return {
        scenarioId: "HL-3-1-NEXT-DAY-ZERO-HOUR-AND-6_3-4-MUTATIS-MUTANDIS",
        description: "익일 0시 EventTimeline, 제6조의3 제4항 준용 전개, 제3조의3 제5·6항 분리 검증",
        passed:
          art3SameDay.finalEffective === false &&
          art3NextDay.finalEffective === true &&
          art3NextDay.temporalOutcome?.effectiveDate === "2026-03-02" &&
          art6_2.finalEffective === false &&
          derived6_3_4?.finalEffective === true &&
          derived6_3_4.derivedFrom?.invokingRuleId === "RULE-HL-6_3-4" &&
          r3_3_5Acquire.finalEffective === false &&
          r3_3_5Preserve.finalEffective === true &&
          r3_3_6.finalEffective === false &&
          r8_1.finalEffective === true,
        details: {
          art3EffectiveDate: art3NextDay.temporalOutcome?.effectiveDate,
          derivedRuleActive: derived6_3_4?.finalEffective,
          priorTenantArt8Effective: r8_1.finalEffective,
        },
      };
    },
  },
]);
