/**
 * LexKernel v0.3 Adversarial Legal Application & Jurisprudential Boundary Test Suite
 *
 * Verifies Republic of Korea Housing Lease Protection Act (주택임대차보호법),
 * its Presidential Decree (시행령 제10·11조), and Civil Code (민법 제157~161조·제618조)
 * against adversarial boundary cases agreed upon with jurisprudence_agent.
 */

import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import test from "node:test";
import {
  buildCrossDomainLicensingBundle,
  compileCoreProgramSlice,
  detectImplicitConflicts,
  evaluateLegalSystem,
  evaluateMultiRelationCase,
  evaluatePackage,
  evaluatePackageDetailed,
  evaluatePackageWithPlugin,
  evaluateRule,
  expandMutatisMutandis,
  generateBacktranslationAuditMarkdown,
  lintStatutePackage,
  projectConformanceToLean4,
  projectToLean4,
  solveJudgmentWFS,
  solveWellFoundedPackage,
  validateCaseInputs,
} from "../src/application/index.ts";
import {
  actionTerm,
  actValidityKey,
  calculateCivilCodePeriodEnd,
  canonicalJudgmentKey,
  computeBackwardMonthWindow,
  computeNextDayZeroHour,
  createEventTimeline,
  createHolidayPredicate,
  type LegalEntity,
  evalValueExpr,
  evalValueExprApprox,
  institutionalFactKey,
  isNextDayZeroHourReached,
  isPeriodElapsedCivilCode,
  isWithinBackwardMonthWindow,
  judgmentValuePresence,
  juralPositionKey,
  measureKey,
  normValidKey,
  type IsoDate,
  type StatutePackage,
  type StatutoryRule,
} from "../src/domain/index.ts";
import type { InterpretivePlugin } from "../src/ports/index.ts";
import { runFullHarness } from "../src/harness/runner.ts";
import { FsSourceRepository, sha256Verbatim } from "../src/infrastructure/fs_source_repository.ts";
import { loadAllLawModules } from "../src/laws/registry.ts";
import { HOUSING_LEASE_SLOTS as SLOTS } from "../src/laws/statutes/housing_lease/slots.ts";

const ROOT = resolve(process.cwd());
const repo = new FsSourceRepository(ROOT);
const modules = loadAllLawModules(repo);
const civilMod = modules.find((m) => m.lawPath === "statutes/civil_code")!;
const hlMod = modules.find((m) => m.lawPath === "statutes/housing_lease")!;
const decMod = modules.find((m) => m.lawPath === "decrees/housing_lease_decree")!;
const allPackages: ReadonlyArray<StatutePackage> = [civilMod.pkg, hlMod.pkg, decMod.pkg];

function makeTestRule(
  overrides: Partial<StatutoryRule> & { readonly id: string },
  sourceRecordId = "TEST-SRC-1",
): StatutoryRule {
  const verbatimText = "임대인은 정당한 사유 없이 계약을 해지하지 못한다.";
  return {
    title: `테스트 규범 ${overrides.id}`,
    rank: "statute",
    regime: "protectiveTeleological",
    source: {
      sourceRecordId,
      statuteId: "KR-TEST",
      articlePath: "제1조 제1항",
      effectiveFrom: "2020-01-01",
      effectiveTo: null,
      verbatimHash: sha256Verbatim(verbatimText),
    },
    delegatedFrom: null,
    mandatory: true,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "triggered", label: "요건 충족" },
    effect: {
      kind: "duty",
      bearer: "landlord",
      beneficiary: "tenant",
      action: actionTerm("test_action", "do", { label: "테스트 행위" }),
    },
    validityEffect: { kind: "valid" },
    koreanSummaryTemplate: "테스트 규범 요약",
    ...overrides,
  };
}

function makeTestPackage(rules: ReadonlyArray<StatutoryRule>): StatutePackage {
  const verbatimText = "임대인은 정당한 사유 없이 계약을 해지하지 못한다.";
  return {
    lawSlug: "adversarial_test",
    statuteId: "KR-TEST",
    title: "적대적 검증용 가상 법령",
    regime: "protectiveTeleological",
    sourceTexts: [
      {
        id: "TEST-SRC-1",
        statuteId: "KR-TEST",
        statuteTitle: "적대적 검증용 가상 법령",
        articlePath: "제1조 제1항",
        rank: "statute",
        effectiveFrom: "2020-01-01",
        effectiveTo: null,
        verbatimText,
        verbatimHash: sha256Verbatim(verbatimText),
      },
    ],
    rules,
  };
}

// ============================================================================
// Suite 1: 민법 제157~161조 기간 계산 및 주임법 기한 경계
// ============================================================================

test("1.1 Civil Code Art. 157: excludeStartDay default (초일 불산입) vs midnight proviso (오전 0시 시작 초일 산입)", () => {
  const excluded = calculateCivilCodePeriodEnd({
    startDate: "2025-03-01",
    amount: 10,
    unit: "days",
    excludeStartDay: true,
  });
  assert.equal(excluded.countingStartDate, "2025-03-02");
  assert.equal(excluded.expiryDate, "2025-03-11");
  assert.equal(excluded.elapsedFromDate, "2025-03-12");
  assert.equal(
    isPeriodElapsedCivilCode({ startDate: "2025-03-01", amount: 10, unit: "days", asOf: "2025-03-11" }),
    false,
  );
  assert.equal(
    isPeriodElapsedCivilCode({ startDate: "2025-03-01", amount: 10, unit: "days", asOf: "2025-03-12" }),
    true,
  );
  assert.equal(
    isPeriodElapsedCivilCode({
      startDate: "2025-03-01",
      amount: 10,
      unit: "days",
      asOf: "2025-03-11",
      inclusiveOfExpiryDay: true,
    }),
    true,
  );

  const includedMidnight = calculateCivilCodePeriodEnd({
    startDate: "2025-03-01",
    amount: 10,
    unit: "days",
    excludeStartDay: false,
  });
  assert.equal(includedMidnight.countingStartDate, "2025-03-01");
  assert.equal(includedMidnight.expiryDate, "2025-03-10");
  assert.equal(includedMidnight.elapsedFromDate, "2025-03-11");
});

test("1.2 Civil Code Art. 160(2) vs (3): leap/non-leap February month-end precision (2024-01-28 vs 2024-01-29)", () => {
  // 윤년 2024-01-28 도달 + 1개월 -> 초일 불산입 기산일 2024-01-29 -> 2월 29일 존재(제160조 제2항) -> 전일 2024-02-28 만료!
  const leapArt160_2 = calculateCivilCodePeriodEnd({
    startDate: "2024-01-28",
    amount: 1,
    unit: "months",
    excludeStartDay: true,
  });
  assert.equal(leapArt160_2.countingStartDate, "2024-01-29");
  assert.equal(leapArt160_2.expiryDate, "2024-02-28");
  assert.equal(leapArt160_2.elapsedFromDate, "2024-02-29");

  // 윤년 2024-01-29 도달 + 1개월 -> 기산일 2024-01-30 -> 2월 30일 부존재(제160조 제3항) -> 말일 2024-02-29 만료!
  const leapArt160_3 = calculateCivilCodePeriodEnd({
    startDate: "2024-01-29",
    amount: 1,
    unit: "months",
    excludeStartDay: true,
  });
  assert.equal(leapArt160_3.countingStartDate, "2024-01-30");
  assert.equal(leapArt160_3.expiryDate, "2024-02-29");
  assert.equal(leapArt160_3.elapsedFromDate, "2024-03-01");

  // 평년 2025-01-29 도달 + 1개월 -> 기산일 2025-01-30 -> 2월 30일 부존재 -> 2025-02-28 만료
  const nonLeapArt160_3 = calculateCivilCodePeriodEnd({
    startDate: "2025-01-29",
    amount: 1,
    unit: "months",
    excludeStartDay: true,
  });
  assert.equal(nonLeapArt160_3.expiryDate, "2025-02-28");
  assert.equal(nonLeapArt160_3.elapsedFromDate, "2025-03-01");

  // 초일 산입 기준 1월 31일 + 1개월 (평년 2월 28일 vs 윤년 2월 29일)
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2023-01-31", amount: 1, unit: "months", excludeStartDay: false }).expiryDate,
    "2023-02-28",
  );
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2024-01-31", amount: 1, unit: "months", excludeStartDay: false }).expiryDate,
    "2024-02-29",
  );
  // 초일 불산입 1월 31일 + 1개월 -> 기산일 2월 1일(월초) -> 2월 말일 (2023-02-28 / 2024-02-29)
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2023-01-31", amount: 1, unit: "months", excludeStartDay: true }).expiryDate,
    "2023-02-28",
  );
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2024-01-31", amount: 1, unit: "months", excludeStartDay: true }).expiryDate,
    "2024-02-29",
  );
  // 2025-03-31 + 1개월 -> 기산일 2025-04-01 -> 2025-04-30 만료
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2025-03-31", amount: 1, unit: "months", excludeStartDay: true }).expiryDate,
    "2025-04-30",
  );
});

test("1.3 Civil Code Art. 161: Saturday/Sunday/Public Holiday extension vs non-application on Art. 3(1) & backward window", () => {
  // 2025-02-28(금) + 1일(초일 불산입) -> rawExpiryDate 2025-03-01(토) -> 03-02(일) -> 03-03(대체공휴일 지정) -> 익영업일 2025-03-04(화)
  const holidays = createHolidayPredicate(["2025-03-03"]);
  const extended = calculateCivilCodePeriodEnd({
    startDate: "2025-02-28",
    amount: 1,
    unit: "days",
    excludeStartDay: true,
    adjustHoliday: true,
    isHoliday: holidays,
  });
  assert.equal(extended.rawExpiryDate, "2025-03-01");
  assert.equal(extended.holidayAdjusted, true);
  assert.equal(extended.expiryDate, "2025-03-04");
  assert.equal(extended.elapsedFromDate, "2025-03-05");

  // adjustHoliday: false이면 토요일 그대로 만료
  const unextended = calculateCivilCodePeriodEnd({
    startDate: "2025-02-28",
    amount: 1,
    unit: "days",
    excludeStartDay: true,
    adjustHoliday: false,
    isHoliday: holidays,
  });
  assert.equal(unextended.holidayAdjusted, false);
  assert.equal(unextended.expiryDate, "2025-03-01");

  // 주임법 제3조 제1항 익일 0시: 금요일(2025-02-28) 인도·전입 완료 시 토요일(2025-03-01) 0시 대항력 발생 (제161조 미적용!)
  assert.equal(computeNextDayZeroHour(["2025-02-28", "2025-02-28"]), "2025-03-01");
  assert.equal(isNextDayZeroHourReached(["2025-02-28", "2025-02-28"], "2025-03-01"), true);

  // 주임법 제6조의3 역산 마감일: E = 2024-08-31 -> windowEnd = 2024-06-30 (일요일) -> 2024-07-01(월요일) 연장 불가!
  const winSun = computeBackwardMonthWindow("2024-08-31", 6, 2);
  assert.equal(winSun.windowEnd, "2024-06-30");
  assert.equal(isWithinBackwardMonthWindow("2024-06-30", "2024-08-31", 6, 2), true);
  assert.equal(isWithinBackwardMonthWindow("2024-07-01", "2024-08-31", 6, 2), false);
});

test("1.4 Housing Lease Art. 3(1): asymmetric delivery vs registration dates -> max(dates)+1 day 0:00 & same-day mortgage race", () => {
  const rule3_1 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-3-1")!;

  // Case A: 인도 2025-03-05, 전입신고 2025-03-01 -> 늦은 날(03-05)의 익일 0시인 2025-03-06 발생 (03-02 아님!)
  const factsA = { housingDelivered: true, residentRegistrationFiled: true };
  const tlBefore = createEventTimeline("2025-03-02", {
    housingDeliveryDate: "2025-03-05",
    residentRegistrationDate: "2025-03-01",
  });
  const tlSameDay = createEventTimeline("2025-03-05", {
    housingDeliveryDate: "2025-03-05",
    residentRegistrationDate: "2025-03-01",
  });
  const tlNextDay = createEventTimeline("2025-03-06", {
    housingDeliveryDate: "2025-03-05",
    residentRegistrationDate: "2025-03-01",
  });

  assert.equal(evaluateRule(rule3_1, factsA, {}, { timeline: tlBefore }).finalEffective, false);
  assert.equal(evaluateRule(rule3_1, factsA, {}, { timeline: tlSameDay }).finalEffective, false);
  const resNextDay = evaluateRule(rule3_1, factsA, {}, { timeline: tlNextDay });
  assert.equal(resNextDay.finalEffective, true);
  assert.equal(resNextDay.temporalOutcome?.effectiveDate, "2025-03-06");

  // Case B: 인도 2024-03-01, 전입신고 2024-03-03 -> 익일 0시 2024-03-04 (당일 2024-03-03 근저당과 경합 시 당일은 대항력 미취득!)
  const tlSameDayMortgage = createEventTimeline("2024-03-03", {
    housingDeliveryDate: "2024-03-01",
    residentRegistrationDate: "2024-03-03",
  });
  const tlAfterMortgage = createEventTimeline("2024-03-04", {
    housingDeliveryDate: "2024-03-01",
    residentRegistrationDate: "2024-03-03",
  });
  assert.equal(evaluateRule(rule3_1, factsA, {}, { timeline: tlSameDayMortgage }).finalEffective, false);
  assert.equal(evaluateRule(rule3_1, factsA, {}, { timeline: tlAfterMortgage }).finalEffective, true);
});

test("1.5 Housing Lease Art. 6-2: exact 3-month termination boundary (calendar months, leap/non-leap month-ends, no 90-day approx)", () => {
  const rule6_2 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-6_2-1")!;
  const baseFacts = { renewedByImpliedRenewal: true, tenantSentTerminationNotice: true };

  // 2024-03-15 도달 -> 90일 후(2024-06-13) 미경과, 만료일(2024-06-15) 24:00 전 미경과, 2024-06-16 효력 발생!
  for (const [asOf, expected] of [
    ["2024-06-13", false],
    ["2024-06-15", false],
    ["2024-06-16", true],
  ] as const) {
    const res = evaluateRule(rule6_2, baseFacts, {}, {
      timeline: createEventTimeline(asOf, { terminationNoticeReceiptDate: "2024-03-15" }),
    });
    assert.equal(res.finalEffective, expected, `2024-03-15 + 3m on ${asOf}`);
    assert.equal(res.temporalOutcome?.periodResult?.expiryDate, "2024-06-15");
    assert.equal(res.temporalOutcome?.periodResult?.elapsedFromDate, "2024-06-16");
  }

  // 2025-01-31 도달 (월초 기산 02-01) -> 만료일 2025-04-30, 효력 발생일 2025-05-01
  assert.equal(
    evaluateRule(rule6_2, baseFacts, {}, {
      timeline: createEventTimeline("2025-04-30", { terminationNoticeReceiptDate: "2025-01-31" }),
    }).finalEffective,
    false,
  );
  assert.equal(
    evaluateRule(rule6_2, baseFacts, {}, {
      timeline: createEventTimeline("2025-05-01", { terminationNoticeReceiptDate: "2025-01-31" }),
    }).finalEffective,
    true,
  );

  // 2023-11-30 도달(윤년) -> 만료일 2024-02-29, 효력 발생 2024-03-01
  assert.equal(
    evaluateRule(rule6_2, baseFacts, {}, {
      timeline: createEventTimeline("2024-02-29", { terminationNoticeReceiptDate: "2023-11-30" }),
    }).finalEffective,
    false,
  );
  assert.equal(
    evaluateRule(rule6_2, baseFacts, {}, {
      timeline: createEventTimeline("2024-03-01", { terminationNoticeReceiptDate: "2023-11-30" }),
    }).finalEffective,
    true,
  );

  // 2024-11-30 도달(평년) -> 만료일 2025-02-28, 효력 발생 2025-03-01
  assert.equal(
    evaluateRule(rule6_2, baseFacts, {}, {
      timeline: createEventTimeline("2025-02-28", { terminationNoticeReceiptDate: "2024-11-30" }),
    }).finalEffective,
    false,
  );
  assert.equal(
    evaluateRule(rule6_2, baseFacts, {}, {
      timeline: createEventTimeline("2025-03-01", { terminationNoticeReceiptDate: "2024-11-30" }),
    }).finalEffective,
    true,
  );
});

test("1.6 Housing Lease Art. 6-3: exact 6-to-2 months backward renewal demand window boundaries", () => {
  const rule6_3 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-6_3-1")!;
  const baseFacts = { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0 };
  const cleanSlots = {
    [SLOTS.actualResidenceArt6_3_8.slotId]: { kind: "disproved" as const, std: "highProbability" as const },
    [SLOTS.seriousReasonArt6_3_9.slotId]: { kind: "disproved" as const, std: "highProbability" as const },
  };

  // E = 2026-08-31 -> windowStart = 2026-03-01, windowEnd = 2026-06-30
  for (const [demandDate, expected] of [
    ["2026-02-28", false], // 6개월 + 1일 전 (조기 불가)
    ["2026-03-01", true],  // 정확히 6개월 전 시작
    ["2026-06-30", true],  // 정확히 2개월 전 마감
    ["2026-07-01", false], // 2개월 미만 (도과 불가)
  ] as const) {
    const res = evaluateRule(rule6_3, baseFacts, cleanSlots, {
      timeline: createEventTimeline(demandDate, {
        leaseExpiryDate: "2026-08-31",
        renewalDemandDate: demandDate,
      }),
    });
    assert.equal(res.finalEffective, expected, `E=2026-08-31 demand=${demandDate}`);
  }

  // 윤년 vs 평년 2개월 전 마감 경계 (E = 2024-04-30 vs 2025-04-30)
  assert.equal(
    evaluateRule(rule6_3, baseFacts, cleanSlots, {
      timeline: createEventTimeline("2024-02-29", { leaseExpiryDate: "2024-04-30", renewalDemandDate: "2024-02-29" }),
    }).finalEffective,
    true,
  );
  assert.equal(
    evaluateRule(rule6_3, baseFacts, cleanSlots, {
      timeline: createEventTimeline("2024-03-01", { leaseExpiryDate: "2024-04-30", renewalDemandDate: "2024-03-01" }),
    }).finalEffective,
    false,
  );
  assert.equal(
    evaluateRule(rule6_3, baseFacts, cleanSlots, {
      timeline: createEventTimeline("2025-02-28", { leaseExpiryDate: "2025-04-30", renewalDemandDate: "2025-02-28" }),
    }).finalEffective,
    true,
  );
  assert.equal(
    evaluateRule(rule6_3, baseFacts, cleanSlots, {
      timeline: createEventTimeline("2025-03-01", { leaseExpiryDate: "2025-04-30", renewalDemandDate: "2025-03-01" }),
    }).finalEffective,
    false,
  );

  // 월중 만료 (E = 2026-08-15): windowStart = 2026-02-16, windowEnd = 2026-06-15
  for (const [demandDate, expected] of [
    ["2026-02-15", false],
    ["2026-02-16", true],
    ["2026-06-15", true],
    ["2026-06-16", false],
  ] as const) {
    assert.equal(
      evaluateRule(rule6_3, baseFacts, cleanSlots, {
        timeline: createEventTimeline(demandDate, { leaseExpiryDate: "2026-08-15", renewalDemandDate: demandDate }),
      }).finalEffective,
      expected,
      `E=2026-08-15 demand=${demandDate}`,
    );
  }
});

test("1.7 Housing Lease Art. 7(2): exact 1-year waiting boundary under Civil Code Art. 157 & 160", () => {
  const rule7_1 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-7-1")!;
  const rentFacts = { currentRentWon: 100_000_000, requestedRentWon: 105_000_000, localOrdinanceCapBps: null };
  const provedSlot = {
    [SLOTS.inappropriateRentArt7.slotId]: { kind: "proved" as const, std: "highProbability" as const },
  };

  // 계약/증액일 2024-03-15 -> 1년 만료일 2025-03-15(24:00) -> 2025-03-15은 1년 이내(불가), 2025-03-16부터 허용!
  const before = evaluateRule(rule7_1, rentFacts, provedSlot, {
    timeline: createEventTimeline("2025-03-15", { lastRentAgreementOrIncreaseDate: "2024-03-15" }),
  });
  assert.equal(before.finalEffective, false);

  const after = evaluateRule(rule7_1, rentFacts, provedSlot, {
    timeline: createEventTimeline("2025-03-16", { lastRentAgreementOrIncreaseDate: "2024-03-15" }),
  });
  assert.equal(after.finalEffective, true);
  assert.equal(after.computedValues.maxRentIncreaseWon?.value, 5_000_000);
  assert.equal(after.computedValues.maxRentAfterIncreaseWon?.value, 105_000_000);
});

// ============================================================================
// Suite 2: Bi-Temporal 경계 (시행령 제10·11조 소액임차인 기준 & 동일 사건 다중 시점)
// ============================================================================

test("2.1 Decree Bi-Temporal half-open boundary: 2023-02-20 (2021 decree) vs 2023-02-21 (2023 decree) & 2021-05-10/11", () => {
  const baseFacts = {
    hasOpposingPowerBeforeAuctionReg: true,
    subsequentToLeaseholdRegOrder: false,
    region: "seoul",
    depositWon: 150_000_000,
    houseValueWon: 400_000_000,
  };

  // 2021-05-10: 2021 시행령 시행 전 -> 두 규칙 모두 미선택
  const pre2021 = evaluatePackage(
    decMod.pkg,
    createEventTimeline("2026-06-01", { earliestMortgageDate: "2021-05-10" }),
    baseFacts,
  );
  assert.equal(pre2021.length, 0);

  // 2021-05-11: 2021 시행령 개시일
  const on2021Start = evaluatePackage(
    decMod.pkg,
    createEventTimeline("2026-06-01", { earliestMortgageDate: "2021-05-11" }),
    baseFacts,
  );
  assert.deepEqual(on2021Start.map((r) => r.ruleId), ["RULE-HL-DEC-10-11-2021"]);
  assert.equal(on2021Start[0]!.finalEffective, true);
  assert.equal(on2021Start[0]!.computedValues.protectedAmountWon?.value, 50_000_000);

  // 2023-02-20: 구 시행령 마지막 날 (서울 1.5억/5,000만)
  const on2023_02_20 = evaluatePackage(
    decMod.pkg,
    createEventTimeline("2026-06-01", { earliestMortgageDate: "2023-02-20" }),
    baseFacts,
  );
  assert.deepEqual(on2023_02_20.map((r) => r.ruleId), ["RULE-HL-DEC-10-11-2021"]);
  assert.equal(on2023_02_20[0]!.evaluatedAnchorKey, "earliestMortgageDate");
  assert.equal(on2023_02_20[0]!.evaluatedAnchorDate, "2023-02-20");
  assert.equal(on2023_02_20[0]!.computedValues.maxDepositThresholdWon?.value, 150_000_000);
  assert.equal(on2023_02_20[0]!.computedValues.protectedAmountWon?.value, 50_000_000);

  // 2023-02-21: 신 시행령 시행일 (서울 1.65억/5,500만) — 이중 적용/공백 없음
  const on2023_02_21 = evaluatePackage(
    decMod.pkg,
    createEventTimeline("2026-06-01", { earliestMortgageDate: "2023-02-21" }),
    baseFacts,
  );
  assert.deepEqual(on2023_02_21.map((r) => r.ruleId), ["RULE-HL-DEC-10-11-2023"]);
  assert.equal(on2023_02_21[0]!.evaluatedAnchorDate, "2023-02-21");
  assert.equal(on2023_02_21[0]!.computedValues.maxDepositThresholdWon?.value, 165_000_000);
  assert.equal(on2023_02_21[0]!.computedValues.protectedAmountWon?.value, 55_000_000);
});

test("2.2 Decree cliff boundaries (+1 KRW exclusion) across all 4 regions for both 2021 and 2023", () => {
  const expectedBrackets: ReadonlyArray<{
    readonly anchor: IsoDate;
    readonly ruleId: string;
    readonly region: string;
    readonly maxDeposit: number;
    readonly maxProtected: number;
  }> = [
    // 2021-05-11 ~ 2023-02-20 (4 regions)
    { anchor: "2023-02-20", ruleId: "RULE-HL-DEC-10-11-2021", region: "seoul", maxDeposit: 150_000_000, maxProtected: 50_000_000 },
    { anchor: "2023-02-20", ruleId: "RULE-HL-DEC-10-11-2021", region: "metroOvercrowded", maxDeposit: 130_000_000, maxProtected: 43_000_000 },
    { anchor: "2023-02-20", ruleId: "RULE-HL-DEC-10-11-2021", region: "metroCityEtc", maxDeposit: 70_000_000, maxProtected: 23_000_000 },
    { anchor: "2023-02-20", ruleId: "RULE-HL-DEC-10-11-2021", region: "other", maxDeposit: 60_000_000, maxProtected: 20_000_000 },
    // 2023-02-21 ~ current (4 regions)
    { anchor: "2023-02-21", ruleId: "RULE-HL-DEC-10-11-2023", region: "seoul", maxDeposit: 165_000_000, maxProtected: 55_000_000 },
    { anchor: "2023-02-21", ruleId: "RULE-HL-DEC-10-11-2023", region: "metroOvercrowded", maxDeposit: 145_000_000, maxProtected: 48_000_000 },
    { anchor: "2023-02-21", ruleId: "RULE-HL-DEC-10-11-2023", region: "metroCityEtc", maxDeposit: 85_000_000, maxProtected: 28_000_000 },
    { anchor: "2023-02-21", ruleId: "RULE-HL-DEC-10-11-2023", region: "other", maxDeposit: 75_000_000, maxProtected: 25_000_000 },
  ];

  for (const b of expectedBrackets) {
    const tl = createEventTimeline("2026-01-01", { earliestMortgageDate: b.anchor });

    // Exact upper threshold -> eligible & full regional protected cap
    const exactRes = evaluatePackage(decMod.pkg, tl, {
      hasOpposingPowerBeforeAuctionReg: true,
      subsequentToLeaseholdRegOrder: false,
      region: b.region,
      depositWon: b.maxDeposit,
      houseValueWon: 500_000_000,
    });
    assert.equal(exactRes.length, 1);
    assert.equal(exactRes[0]!.ruleId, b.ruleId);
    assert.equal(exactRes[0]!.finalEffective, true, `${b.anchor} ${b.region} exact maxDeposit`);
    assert.equal(exactRes[0]!.computedValues.protectedAmountWon?.value, b.maxProtected);

    // +1 KRW cliff -> completely excluded (finalEffective === false)
    const overBy1 = evaluatePackage(decMod.pkg, tl, {
      hasOpposingPowerBeforeAuctionReg: true,
      subsequentToLeaseholdRegOrder: false,
      region: b.region,
      depositWon: b.maxDeposit + 1,
      houseValueWon: 500_000_000,
    });
    assert.equal(overBy1.length, 1);
    assert.equal(overBy1[0]!.finalEffective, false, `${b.anchor} ${b.region} +1 KRW cliff must exclude`);
    assert.equal(overBy1[0]!.computedValues.protectedAmountWon, undefined);
  }
});

test("2.3 Bi-Temporal multi-anchor coexistence in a SINGLE legal case (2021 decree + 2024 statute simultaneously)", () => {
  // 동일 사건: 2022-06-01 근저당(구 시행령 서울 1.5억 한도) + 2024-03-01 계약 + 2024-09-01 평가 + 보증금 1억5,500만
  const timeline = createEventTimeline("2024-09-01", {
    earliestMortgageDate: "2022-06-01",
    contractDate: "2024-03-01",
    leaseExpiryDate: "2024-12-31",
    renewalDemandDate: "2024-09-01",
  });

  const sysReport = evaluateLegalSystem(
    allPackages,
    timeline,
    {
      hasOpposingPowerBeforeAuctionReg: true,
      subsequentToLeaseholdRegOrder: false,
      region: "seoul",
      depositWon: 155_000_000,
      houseValueWon: 400_000_000,
      renewalUsedCount: 0,
      tenantDemandedRenewal: true,
      overdueRentMonths: 0,
      renewedByDemand: false,
    },
    {
      [SLOTS.actualResidenceArt6_3_8.slotId]: { kind: "disproved", std: "highProbability" },
      [SLOTS.seriousReasonArt6_3_9.slotId]: { kind: "disproved", std: "highProbability" },
    },
  );

  // 시행령은 2021 버전만 선택되어 1.5억 초과로 비활성(0원)
  const dec2021 = sysReport.results.find((r) => r.ruleId === "RULE-HL-DEC-10-11-2021");
  const dec2023 = sysReport.results.find((r) => r.ruleId === "RULE-HL-DEC-10-11-2023");
  assert.ok(dec2021, "2021 decree rule must be selected via earliestMortgageDate");
  assert.equal(dec2023, undefined, "2023 decree rule must NOT be selected for 2022 mortgage");
  assert.equal(dec2021!.evaluatedAnchorDate, "2022-06-01");
  assert.equal(dec2021!.finalEffective, false);

  // 동시에 2024년 법률 조항(제6조의3)은 asOf=2024-09-01 기준으로 정상 평가·발동
  const art6_3 = sysReport.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!;
  assert.equal(art6_3.evaluatedAnchorDate, "2024-09-01");
  assert.equal(art6_3.finalEffective, true);
  assert.equal(sysReport.runtimeConflicts.length, 0);
});

// ============================================================================
// Suite 3: 정량 ValueExpr 경계 (1/2 상한, 5% 원단위 절사, 손해배상 3중 하한)
// ============================================================================

test("3.1 Decree Art. 10(2) half-house-value cap boundaries & odd-KRW floor truncation", () => {
  const tl = createEventTimeline("2026-01-01", { earliestMortgageDate: "2024-03-01" });

  const cases: ReadonlyArray<{
    readonly label: string;
    readonly depositWon: number;
    readonly houseValueWon: number;
    readonly expectedProtected: number;
    readonly expectedHalfCap: number;
  }> = [
    { label: "exact tie (1.1억 / 2 = 5,500만)", depositWon: 100_000_000, houseValueWon: 110_000_000, expectedProtected: 55_000_000, expectedHalfCap: 55_000_000 },
    { label: "1 KRW below tie (odd truncation)", depositWon: 100_000_000, houseValueWon: 109_999_999, expectedProtected: 54_999_999, expectedHalfCap: 54_999_999 },
    { label: "1 KRW above tie (regional cap governs)", depositWon: 100_000_000, houseValueWon: 110_000_001, expectedProtected: 55_000_000, expectedHalfCap: 55_000_000 },
    { label: "odd house value 80,000,001 -> floor 40,000,000", depositWon: 100_000_000, houseValueWon: 80_000_001, expectedProtected: 40_000_000, expectedHalfCap: 40_000_000 },
    { label: "deposit smaller than regional cap (3,000만)", depositWon: 30_000_000, houseValueWon: 200_000_000, expectedProtected: 30_000_000, expectedHalfCap: 100_000_000 },
  ];

  for (const c of cases) {
    const res = evaluatePackage(decMod.pkg, tl, {
      hasOpposingPowerBeforeAuctionReg: true,
      subsequentToLeaseholdRegOrder: false,
      region: "seoul",
      depositWon: c.depositWon,
      houseValueWon: c.houseValueWon,
    })[0]!;
    assert.equal(res.finalEffective, true, c.label);
    assert.equal(res.computedValues.halfHouseValueCapWon?.value, c.expectedHalfCap, c.label);
    assert.equal(res.computedValues.protectedAmountWon?.value, c.expectedProtected, c.label);
  }
});

test("3.2 Housing Lease Art. 7(2) 5% (1/20) cap with KRW floor truncation (100,000,010 / 100,000,019 / 19 / 20)", () => {
  const rule7_1 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-7-1")!;
  const tl = createEventTimeline("2026-06-01", { lastRentAgreementOrIncreaseDate: "2024-06-01" });
  const provedSlot = {
    [SLOTS.inappropriateRentArt7.slotId]: { kind: "proved" as const, std: "highProbability" as const },
  };

  const cases: ReadonlyArray<{ readonly current: number; readonly maxInc: number }> = [
    { current: 100_000_000, maxInc: 5_000_000 },
    { current: 100_000_010, maxInc: 5_000_000 }, // 5,000,000.5 -> floor 5,000,000
    { current: 100_000_019, maxInc: 5_000_000 }, // 5,000,000.95 -> floor 5,000,000
    { current: 19, maxInc: 0 },                  // 0.95 -> floor 0
    { current: 20, maxInc: 1 },                  // 1.00 -> 1
  ];

  for (const c of cases) {
    const maxAllowed = c.current + c.maxInc;

    const allowed = evaluateRule(
      rule7_1,
      { currentRentWon: c.current, requestedRentWon: maxAllowed, localOrdinanceCapBps: null },
      provedSlot,
      { timeline: tl },
    );
    assert.equal(allowed.finalEffective, true, `current=${c.current}, requested=${maxAllowed} must PASS`);
    assert.equal(allowed.computedValues.maxRentIncreaseWon?.value, c.maxInc);
    assert.equal(allowed.computedValues.maxRentAfterIncreaseWon?.value, maxAllowed);

    const rejected = evaluateRule(
      rule7_1,
      { currentRentWon: c.current, requestedRentWon: maxAllowed + 1, localOrdinanceCapBps: null },
      provedSlot,
      { timeline: tl },
    );
    assert.equal(rejected.finalEffective, false, `current=${c.current}, requested=${maxAllowed + 1} must FAIL`);
  }
});

test("3.3 Housing Lease Art. 6-3(6) 3-formula statutory damages max (each formula winning + negative diff clamp)", () => {
  const rule6_3_5 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-6_3-5")!;
  const noJustCause = {
    [SLOTS.justCauseThirdPartyLeaseArt6_3_5.slotId]: { kind: "disproved" as const, std: "highProbability" as const },
  };
  const baseTrigger = { refusedUnderActualResidence: true, leasedToThirdPartyBefore2Years: true };

  // Formula 1 wins: 3 months converted rent (3,000,000 * 3 = 9,000,000)
  const f1 = evaluateRule(
    rule6_3_5,
    { ...baseTrigger, monthlyConvertedRentWon: 3_000_000, thirdPartyMonthlyRentDiffWon: 200_000, actualDamagesWon: 5_000_000 },
    noJustCause,
  );
  assert.equal(f1.finalEffective, true);
  assert.equal(f1.computedValues.statutoryDamagesWon?.value, 9_000_000);

  // Formula 2 wins: 24 months third-party diff (500,000 * 24 = 12,000,000)
  const f2 = evaluateRule(
    rule6_3_5,
    { ...baseTrigger, monthlyConvertedRentWon: 1_000_000, thirdPartyMonthlyRentDiffWon: 500_000, actualDamagesWon: 8_000_000 },
    noJustCause,
  );
  assert.equal(f2.finalEffective, true);
  assert.equal(f2.computedValues.statutoryDamagesWon?.value, 12_000_000);

  // Formula 3 wins: actual damages (15,000,000)
  const f3 = evaluateRule(
    rule6_3_5,
    { ...baseTrigger, monthlyConvertedRentWon: 1_000_000, thirdPartyMonthlyRentDiffWon: 100_000, actualDamagesWon: 15_000_000 },
    noJustCause,
  );
  assert.equal(f3.finalEffective, true);
  assert.equal(f3.computedValues.statutoryDamagesWon?.value, 15_000_000);

  // Negative third-party rent diff clamped to 0 (-200,000 -> 0; max(4,500,000, 0, 2,000,000) = 4,500,000)
  const negDiff = evaluateRule(
    rule6_3_5,
    { ...baseTrigger, monthlyConvertedRentWon: 1_500_000, thirdPartyMonthlyRentDiffWon: -200_000, actualDamagesWon: 2_000_000 },
    noJustCause,
  );
  assert.equal(negDiff.finalEffective, true);
  assert.equal(negDiff.computedValues.statutoryDamagesWon?.value, 4_500_000);

  // Negative actual damages also clamped to 0 (and missing fact never throws)
  const expr = rule6_3_5.quantitativeOutputs!.statutoryDamagesWon!.expr;
  const missingFact = evalValueExpr(expr, { monthlyConvertedRentWon: 1_000_000 });
  assert.equal(missingFact.ok, false);
  assert.equal(missingFact.value, null);
});

// ============================================================================
// Suite 4: 준용(MutatisMutandis) 자동 전개 검증 & 예외·순환 차단
// ============================================================================

test("4.1 MutatisMutandis expansion: Art. 6-3(4) derives Art. 6-2 3-month termination right without triggering raw Art. 6-2", () => {
  const expanded = expandMutatisMutandis(hlMod.pkg);
  assert.equal(expanded.cycles.length, 0);
  assert.equal(expanded.errors.length, 0);

  const derived = expanded.derivedRules.find((r) => r.id === "RULE-HL-6_3-4-DERIVED");
  assert.ok(derived, "RULE-HL-6_3-4-DERIVED must be automatically materialized");
  assert.equal(derived!.derivedFrom?.invokingRuleId, "RULE-HL-6_3-4");
  assert.equal(derived!.derivedFrom?.targetRuleId, "RULE-HL-6_2-1");

  const demandRenewalFacts = {
    renewedByImpliedRenewal: false,
    renewedByDemand: true,
    tenantSentTerminationNotice: true,
  };

  // 만료일 당일 (2025-01-31 도달 + 3개월 -> 2025-04-30): 미경과 -> 원규칙·파생규칙 모두 미발동
  const beforeElapsed = evaluateLegalSystem(
    allPackages,
    createEventTimeline("2025-04-30", { terminationNoticeReceiptDate: "2025-01-31" }),
    demandRenewalFacts,
  );
  assert.equal(beforeElapsed.results.find((r) => r.ruleId === "RULE-HL-6_2-1")!.finalEffective, false);
  assert.equal(beforeElapsed.results.find((r) => r.ruleId === "RULE-HL-6_3-4-DERIVED")!.finalEffective, false);

  // 경과일 (2025-05-01): 제6조의2 원규칙은 묵시적 갱신 부재로 미발동, 준용 파생규칙만 발동!
  const afterElapsed = evaluateLegalSystem(
    allPackages,
    createEventTimeline("2025-05-01", { terminationNoticeReceiptDate: "2025-01-31" }),
    demandRenewalFacts,
  );
  const raw6_2 = afterElapsed.results.find((r) => r.ruleId === "RULE-HL-6_2-1")!;
  const derived6_3_4 = afterElapsed.results.find((r) => r.ruleId === "RULE-HL-6_3-4-DERIVED")!;
  assert.equal(raw6_2.finalEffective, false, "Raw Art. 6-2 must NOT fire on Art. 6-3 demand renewal");
  assert.equal(derived6_3_4.finalEffective, true, "Derived Art. 6-3(4) rule MUST fire after 3 months");
  assert.equal(derived6_3_4.derivedFrom?.invokingRuleId, "RULE-HL-6_3-4");
  assert.equal(afterElapsed.runtimeConflicts.length, 0);
});

test("4.2 MutatisMutandis excludedClauses strips targeted clause & Gate 2 blocks broken excludedClauses and A->B->A cycles", () => {
  // 1) Valid excludedClauses strips targeted clause in derived rule
  const baseRule = makeTestRule({
    id: "RULE-MM-BASE",
    preconditions: {
      op: "and",
      args: [
        { op: "fact", key: "coreCond", label: "핵심 요건", clauseId: "clause_core" },
        { op: "fact", key: "optionalCond", label: "준용 배제 대상 요건", clauseId: "clause_exclude_me" },
      ],
    },
  });
  const invokingRule = makeTestRule({
    id: "RULE-MM-INVOKE",
    mutatisMutandis: {
      targetRuleId: "RULE-MM-BASE",
      derivedRuleId: "RULE-MM-DERIVED",
      termSubstitutions: [{ from: "핵심 요건", to: "준용 핵심 요건" }],
      excludedClauses: ["clause_exclude_me"],
    },
    effect: {
      kind: "power",
      holder: "tenant",
      subject: "landlord",
      legalChange: actionTerm("invoke_mm_test", "do"),
    },
  });
  const validPkg = makeTestPackage([baseRule, invokingRule]);
  const exp = expandMutatisMutandis(validPkg);
  assert.equal(exp.errors.length, 0);
  const derived = exp.derivedRules.find((r) => r.id === "RULE-MM-DERIVED")!;
  // With optionalCond=false, baseRule is false, but derived rule is TRUE because clause_exclude_me was stripped!
  assert.equal(evaluateRule(baseRule, { coreCond: true, optionalCond: false }).finalEffective, false);
  assert.equal(evaluateRule(derived, { coreCond: true, optionalCond: false }).finalEffective, true);

  // 2) Broken excludedClauses -> Gate 2 BROKEN_EXCLUDED_CLAUSE
  const brokenExclPkg = makeTestPackage([
    baseRule,
    makeTestRule({
      id: "RULE-MM-BAD-EXCL",
      mutatisMutandis: {
        targetRuleId: "RULE-MM-BASE",
        termSubstitutions: [],
        excludedClauses: ["non_existent_clause_999"],
      },
      effect: {
        kind: "power",
        holder: "tenant",
        subject: "landlord",
        legalChange: actionTerm("invoke_mm_bad", "do"),
      },
    }),
  ]);
  const badExclDiag = lintStatutePackage(brokenExclPkg);
  assert.ok(badExclDiag.some((d) => d.code === "BROKEN_EXCLUDED_CLAUSE"));

  // 3) Circular MutatisMutandis (A -> B -> A) -> Gate 2 MUTATIS_MUTANDIS_CYCLE
  const cycA = makeTestRule({
    id: "RULE-CYC-A",
    mutatisMutandis: { targetRuleId: "RULE-CYC-B", termSubstitutions: [], excludedClauses: [] },
    effect: { kind: "power", holder: "tenant", subject: "landlord", legalChange: actionTerm("cyc_a", "do") },
  });
  const cycB = makeTestRule({
    id: "RULE-CYC-B",
    mutatisMutandis: { targetRuleId: "RULE-CYC-A", termSubstitutions: [], excludedClauses: [] },
    effect: { kind: "power", holder: "tenant", subject: "landlord", legalChange: actionTerm("cyc_b", "do") },
  });
  const cycPkg = makeTestPackage([cycA, cycB]);
  assert.equal(expandMutatisMutandis(cycPkg).cycles.length, 1);
  assert.ok(lintStatutePackage(cycPkg).some((d) => d.code === "MUTATIS_MUTANDIS_CYCLE"));
});

// ============================================================================
// Suite 5: 1항=1원자규범 분리 검증 (제3조의3 제5항 vs 제6항, 제4조, 제10조)
// ============================================================================

test("5.1 Art. 3-3(5) prior tenant preservation vs Art. 3-3(6) subsequent tenant exclusion operate without mutual interference", () => {
  const tl = createEventTimeline("2026-06-01", { earliestMortgageDate: "2024-03-01" });

  // Case A: 기존 임차인(임차권등기 완료 후 퇴거) -> 제3조의3 제5항 단서(PRESERVE) 활성, 신규취득(ACQUIRE)·제6항 비활성, 제8조·시행령 최우선변제 유지!
  const priorTenant = evaluateLegalSystem(allPackages, tl, {
    leaseholdRegistrationCompleted: true,
    isPriorRegisteredTenant: true,
    subsequentToLeaseholdRegOrder: false,
    hasOpposingPowerBeforeAuctionReg: true,
    withinDecreeSmallTenantThreshold: true,
    region: "seoul",
    depositWon: 100_000_000,
    houseValueWon: 300_000_000,
  });
  assert.equal(priorTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-5-PRESERVE")!.finalEffective, true);
  assert.equal(priorTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-5-ACQUIRE")!.finalEffective, false);
  assert.equal(priorTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-6")!.finalEffective, false);
  const priorArt8 = priorTenant.results.find((r) => r.ruleId === "RULE-HL-8-1")!;
  assert.equal(priorArt8.finalEffective, true, "Art. 3-3(6) must NOT interfere with prior tenant's Art. 8 right");
  assert.equal(priorArt8.overriddenBy.length, 0);
  const priorDec = priorTenant.results.find((r) => r.ruleId === "RULE-HL-DEC-10-11-2023")!;
  assert.equal(priorDec.finalEffective, true);
  assert.equal(priorDec.computedValues.protectedAmountWon?.value, 55_000_000);
  assert.equal(priorTenant.runtimeConflicts.length, 0);

  // Case A-2 (v0.4): 기존에 대항력·우선변제권이 없었던 임차인의 임차권등기 완료 -> 제3조의3 제5항 본문(ACQUIRE)으로 신규 취득!
  const newlyAcquiringTenant = evaluateLegalSystem(allPackages, tl, {
    leaseholdRegistrationCompleted: true,
    isPriorRegisteredTenant: false,
    subsequentToLeaseholdRegOrder: false,
  });
  assert.equal(newlyAcquiringTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-5-ACQUIRE")!.finalEffective, true);
  assert.equal(newlyAcquiringTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-5-PRESERVE")!.finalEffective, false);
  assert.equal(newlyAcquiringTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-6")!.finalEffective, false);

  // Case B: 후속 임차인(임차권등기 완료 주택을 이후에 임차) -> 제3조의3 제6항 활성, 제8조 lexSpecialis 배제, 시행령 배제!
  const subseqTenant = evaluateLegalSystem(allPackages, tl, {
    leaseholdRegistrationCompleted: true,
    isPriorRegisteredTenant: false,
    subsequentToLeaseholdRegOrder: true,
    hasOpposingPowerBeforeAuctionReg: true,
    withinDecreeSmallTenantThreshold: true,
    region: "seoul",
    depositWon: 100_000_000,
    houseValueWon: 300_000_000,
  });
  assert.equal(subseqTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-5-PRESERVE")!.finalEffective, false);
  assert.equal(subseqTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-5-ACQUIRE")!.finalEffective, false);
  assert.equal(subseqTenant.results.find((r) => r.ruleId === "RULE-HL-3_3-6")!.finalEffective, true);
  const subseqArt8 = subseqTenant.results.find((r) => r.ruleId === "RULE-HL-8-1")!;
  assert.equal(subseqArt8.burdenResolvedActive, true);
  assert.equal(subseqArt8.finalEffective, false);
  assert.ok(subseqArt8.overriddenBy.some((s) => s.includes("RULE-HL-3_3-6")));
  assert.equal(subseqTenant.results.find((r) => r.ruleId === "RULE-HL-DEC-10-11-2023")!.finalEffective, false);
  assert.equal(subseqTenant.runtimeConflicts.length, 0);
});

test("5.2 Art. 4(1) vs Art. 4(2) separation, Art. 10 partial voidness & cumulative Civil Code Art. 618", () => {
  // 1년 약정: 임대인 주장 시 2년 간주(RULE-HL-4-1 활성), 민법 제618조 임대차 성립도 누적 유지!
  const landlordClaim = evaluateLegalSystem(allPackages, "2026-06-01", {
    agreedUseAndProfit: true,
    agreedRentPayment: true,
    contractTermMonths: 12,
    tenantClaimsShorterTermValid: false,
  });
  assert.equal(landlordClaim.results.find((r) => r.ruleId === "RULE-HL-4-1")!.finalEffective, true);
  assert.equal(landlordClaim.results.find((r) => r.ruleId === "RULE-HL-4-2")!.finalEffective, false);
  assert.equal(landlordClaim.results.find((r) => r.ruleId === "RULE-CIVIL-618")!.finalEffective, true);

  const tenantShorterValid = evaluateLegalSystem(allPackages, "2026-06-01", {
    agreedUseAndProfit: true,
    agreedRentPayment: true,
    contractTermMonths: 12,
    tenantClaimsShorterTermValid: true,
  });
  assert.equal(tenantShorterValid.results.find((r) => r.ruleId === "RULE-HL-4-1")!.finalEffective, false);
  assert.equal(tenantShorterValid.results.find((r) => r.ruleId === "RULE-CIVIL-618")!.finalEffective, true);

  // 제4조 제2항 독립 발동 (임대차 종료 + 보증금 미반환)
  const holdoverDeposit = evaluateLegalSystem(allPackages, "2026-06-01", {
    contractTermMonths: 24,
    leaseEnded: true,
    depositUnreturned: true,
  });
  assert.equal(holdoverDeposit.results.find((r) => r.ruleId === "RULE-HL-4-1")!.finalEffective, false);
  assert.equal(holdoverDeposit.results.find((r) => r.ruleId === "RULE-HL-4-2")!.finalEffective, true);

  // 제10조 편면적 강행규정: 불리한 위법 약정만 부분 무효화하며 민법 제618조 임대차 성립 자체를 소멸시키지 않음
  const favorableClause = evaluateLegalSystem(allPackages, "2026-06-01", {
    agreedUseAndProfit: true,
    agreedRentPayment: true,
    clauseViolatesHousingLeaseAct: true,
    clauseUnfavorableToTenant: false,
  });
  assert.equal(favorableClause.results.find((r) => r.ruleId === "RULE-HL-10")!.finalEffective, false);
  assert.equal(favorableClause.results.find((r) => r.ruleId === "RULE-CIVIL-618")!.finalEffective, true);

  const unfavorableClause = evaluateLegalSystem(allPackages, "2026-06-01", {
    agreedUseAndProfit: true,
    agreedRentPayment: true,
    clauseViolatesHousingLeaseAct: true,
    clauseUnfavorableToTenant: true,
  });
  assert.equal(unfavorableClause.results.find((r) => r.ruleId === "RULE-HL-10")!.finalEffective, true);
  assert.equal(unfavorableClause.results.find((r) => r.ruleId === "RULE-CIVIL-618")!.finalEffective, true);
});

test("5.3 v0.4 Art. 7(1) rent reduction, Art. 7(2) municipal ordinance lower cap, and Art. 3-3(1) applicant vs court power separation", () => {
  const tl = createEventTimeline("2026-06-01", { lastRentAgreementOrIncreaseDate: "2025-01-01" });

  // 1) Art. 7(2) proviso: municipal ordinance sets 3% (300 bps) lower cap -> 100M * 3% = 3M cap
  const with3PctOrd = evaluateLegalSystem(
    allPackages,
    tl,
    {
      currentRentWon: 100_000_000,
      requestedRentWon: 103_000_000,
      localOrdinanceCapBps: 300,
    },
    { "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" } },
  );
  const r7OrdOk = with3PctOrd.results.find((r) => r.ruleId === "RULE-HL-7-1")!;
  assert.equal(r7OrdOk.finalEffective, true);
  assert.equal(r7OrdOk.computedValues.maxRentIncreaseWon?.value, 3_000_000);

  // Exceeding 3% municipal ordinance cap (requesting 4%) is rejected even though <= 5% national ceiling
  const exceed3PctOrd = evaluateLegalSystem(
    allPackages,
    tl,
    {
      currentRentWon: 100_000_000,
      requestedRentWon: 104_000_000,
      localOrdinanceCapBps: 300,
    },
    { "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" } },
  );
  assert.equal(exceed3PctOrd.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, false);

  // An ordinance attempting 8% (800 bps) is clamped to the statutory 5% ceiling ("본문의 범위에서")
  const illegal8PctOrd = evaluateLegalSystem(
    allPackages,
    tl,
    {
      currentRentWon: 100_000_000,
      requestedRentWon: 105_000_000,
      localOrdinanceCapBps: 800,
    },
    { "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" } },
  );
  assert.equal(
    illegal8PctOrd.results.find((r) => r.ruleId === "RULE-HL-7-1")!.computedValues.maxRentIncreaseWon?.value,
    5_000_000,
  );

  // 2) Art. 7(1) tenant rent reduction (RULE-HL-7-1-REDUCE): applies WITHOUT 1-year wait or 5% limit
  const reduceEval = evaluateLegalSystem(
    allPackages,
    createEventTimeline("2025-04-01", { lastRentAgreementOrIncreaseDate: "2025-01-01" }),
    { requestingRentReduction: true },
    { "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" } },
  );
  assert.equal(reduceEval.results.find((r) => r.ruleId === "RULE-HL-7-1-REDUCE")!.finalEffective, true);
  assert.equal(reduceEval.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, false);

  // 3) Art. 3-3(1)/(2) procedural power separation: tenant initiates proceeding; court issues order
  const applyRule = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-3_3-1-APPLY")!;
  const orderRule = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-3_3-1-ORDER")!;
  assert.equal(applyRule.effect.kind, "power");
  assert.equal(applyRule.effect.holder, "tenant");
  assert.equal(applyRule.effect.subject, "court");
  assert.equal(orderRule.effect.kind, "power");
  assert.equal(orderRule.effect.holder, "court");
  assert.equal(orderRule.effect.subject, "landlord");

  const procEval = evaluateLegalSystem(allPackages, tl, {
    leaseEnded: true,
    depositUnreturned: true,
    causePrimaFacieShown: { kind: "proved", std: "primaFacie" },
    leaseholdRegApplicationFiled: true,
  });
  assert.equal(procEval.results.find((r) => r.ruleId === "RULE-HL-3_3-1-APPLY")!.finalEffective, true);
  assert.equal(procEval.results.find((r) => r.ruleId === "RULE-HL-3_3-1-ORDER")!.finalEffective, true);

  // 4) Generalized ruleEffective chaining: Art. 3(1) activating automatically drives Art. 3(4) transferee succession
  //    & Art. 3-2(2) priority repayment WITHOUT manually setting `hasOpposingPower: true`!
  const chainedEval = evaluateLegalSystem(
    allPackages,
    createEventTimeline("2026-03-02", {
      housingDeliveryDate: "2026-03-01",
      residentRegistrationDate: "2026-03-01",
    }),
    {
      housingDelivered: true,
      residentRegistrationFiled: true,
      ownershipTransferred: true,
      hasFixedDate: true,
      auctionOrPublicSale: true,
    },
  );
  assert.equal(chainedEval.results.find((r) => r.ruleId === "RULE-HL-3-1")!.finalEffective, true);
  assert.equal(chainedEval.results.find((r) => r.ruleId === "RULE-HL-3-4")!.finalEffective, true);
  assert.equal(chainedEval.results.find((r) => r.ruleId === "RULE-HL-3_2-2")!.finalEffective, true);
});

// ============================================================================
// Suite 6: 숨은 규범 충돌(Implicit Conflict) 탐지 — 정탐 & 오탐 방지
// ============================================================================

test("6.1 Stripping lexSpecialis override from Art. 3-3(6) triggers UNRESOLVED DIRECT_OPPOSITE conflict in Gate 2", () => {
  // Original registered rules: conflict between RULE-HL-3_3-6 and RULE-HL-8-1 is RESOLVED_BY_OVERRIDE
  const origConflicts = detectImplicitConflicts(hlMod.pkg.rules);
  const resolvedPair = origConflicts.find(
    (c) =>
      (c.ruleAId === "RULE-HL-3_3-6" && c.ruleBId === "RULE-HL-8-1") ||
      (c.ruleAId === "RULE-HL-8-1" && c.ruleBId === "RULE-HL-3_3-6"),
  );
  assert.ok(resolvedPair, "Original rules must detect Claim↔NoRight pair between Art. 3-3(6) and Art. 8(1)");
  assert.equal(resolvedPair!.conflictType, "DIRECT_OPPOSITE");
  assert.equal(resolvedPair!.status, "RESOLVED_BY_OVERRIDE");
  assert.equal(resolvedPair!.resolvedBy?.reason, "lexSpecialis");

  // Mutated clone with overrides stripped from RULE-HL-3_3-6
  const strippedPkg: StatutePackage = {
    ...hlMod.pkg,
    rules: hlMod.pkg.rules.map((r) => (r.id === "RULE-HL-3_3-6" ? { ...r, overrides: [] } : r)),
  };
  const strippedConflicts = detectImplicitConflicts(strippedPkg.rules);
  assert.ok(
    strippedConflicts.some(
      (c) =>
        c.status === "UNRESOLVED" &&
        c.conflictType === "DIRECT_OPPOSITE" &&
        (c.ruleAId === "RULE-HL-3_3-6" || c.ruleBId === "RULE-HL-3_3-6"),
    ),
  );
  const lintDiags = lintStatutePackage(strippedPkg, [...civilMod.pkg.rules, ...decMod.pkg.rules]);
  assert.ok(lintDiags.some((d) => d.code === "IMPLICIT_HOHFELD_CONFLICT"));
});

test("6.2 Hohfeldian conflict detector: positive detections (opposite, deontic, correlative, validity) & negative false-positive guards", () => {
  // Positive 1: Duty(X, Y, do A) vs Privilege(X, Y, refrain A) -> DIRECT_OPPOSITE
  const dutyDo = makeTestRule({
    id: "R-DUTY-DO",
    effect: { kind: "duty", bearer: "landlord", beneficiary: "tenant", action: actionTerm("return_deposit", "do") },
  });
  const privRefrain = makeTestRule({
    id: "R-PRIV-REFRAIN",
    effect: { kind: "privilege", holder: "landlord", counterparty: "tenant", action: actionTerm("return_deposit", "refrain") },
  });
  const c1 = detectImplicitConflicts([dutyDo, privRefrain]);
  assert.equal(c1.length, 1);
  assert.equal(c1[0]!.conflictType, "DIRECT_OPPOSITE");
  assert.equal(c1[0]!.status, "UNRESOLVED");

  // Positive 2: Duty(X, Y, do A) vs Duty(X, Y, refrain A) -> DEONTIC_POLARITY_CONFLICT (O(A) ∧ O(¬A))
  const dutyRefrain = makeTestRule({
    id: "R-DUTY-REFRAIN",
    effect: { kind: "duty", bearer: "landlord", beneficiary: "tenant", action: actionTerm("return_deposit", "refrain") },
  });
  const c2 = detectImplicitConflicts([dutyDo, dutyRefrain]);
  assert.equal(c2.length, 1);
  assert.equal(c2[0]!.conflictType, "DEONTIC_POLARITY_CONFLICT");
  assert.equal(c2[0]!.status, "UNRESOLVED");

  // Positive 3: Power(landlord -> tenant, Δ) vs Immunity(tenant vs landlord, Δ) -> CORRELATIVE_OPPOSITE
  const powerRule = makeTestRule({
    id: "R-POWER",
    effect: { kind: "power", holder: "landlord", subject: "tenant", legalChange: actionTerm("waive_term", "do") },
  });
  const immunityRule = makeTestRule({
    id: "R-IMMUNITY",
    effect: { kind: "immunity", holder: "tenant", counterparty: "landlord", protectedStatus: actionTerm("waive_term", "do") },
  });
  const c3 = detectImplicitConflicts([powerRule, immunityRule]);
  assert.equal(c3.length, 1);
  assert.equal(c3[0]!.conflictType, "CORRELATIVE_OPPOSITE");
  assert.equal(c3[0]!.status, "UNRESOLVED");

  // Positive 4: Validity Lattice conflict (valid vs void on same actors & action)
  const validRule = makeTestRule({
    id: "R-VALID",
    effect: { kind: "power", holder: "landlord", subject: "tenant", legalChange: actionTerm("special_clause", "do") },
    validityEffect: { kind: "valid" },
  });
  const voidRule = makeTestRule({
    id: "R-VOID",
    effect: { kind: "power", holder: "landlord", subject: "tenant", legalChange: actionTerm("special_clause", "do") },
    validityEffect: { kind: "void", reason: "강행법규 위반" },
  });
  const c4 = detectImplicitConflicts([validRule, voidRule]);
  assert.equal(c4.length, 1);
  assert.equal(c4[0]!.conflictType, "VALIDITY_LATTICE_CONFLICT");
  assert.equal(c4[0]!.status, "UNRESOLVED");

  // Negative 1 (NO false positive): Duty(X, Y, do A) vs Privilege(X, Y, do A) -> compatible (O(A) -> P(A))
  const privDo = makeTestRule({
    id: "R-PRIV-DO",
    effect: { kind: "privilege", holder: "landlord", counterparty: "tenant", action: actionTerm("return_deposit", "do") },
  });
  assert.equal(detectImplicitConflicts([dutyDo, privDo]).length, 0);

  // Negative 2 (NO false positive): Privilege(X, Y, do A) vs Privilege(X, Y, refrain A) -> bilateral liberty
  assert.equal(detectImplicitConflicts([privDo, privRefrain]).length, 0);

  // Negative 3 (NO false positive): Non-overlapping Bi-Temporal ranges
  const oldRule = makeTestRule({
    id: "R-OLD",
    source: { ...dutyDo.source, effectiveFrom: "2021-05-11", effectiveTo: "2023-02-21" },
    effect: dutyDo.effect,
  });
  const newRule = makeTestRule({
    id: "R-NEW",
    source: { ...privRefrain.source, effectiveFrom: "2023-02-21", effectiveTo: null },
    effect: privRefrain.effect,
  });
  assert.equal(detectImplicitConflicts([oldRule, newRule]).length, 0);
});

// ============================================================================
// Suite 7: Plane 1 순수성, Linter 불변식, Non Liquet & Dispositive Cut-Set 복합
// ============================================================================

test("7.1 Art. 6-3(1) complex Dispositive Cut-Set & Non Liquet (both unproven, 8 proved -> 9 irrelevant, 1 overdue -> all irrelevant)", () => {
  const rule6_3 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-6_3-1")!;
  const tl = createEventTimeline("2026-04-01", { leaseExpiryDate: "2026-08-31", renewalDemandDate: "2026-04-01" });
  const insideFacts = { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0 };

  // Both 8호 & 9호 unproven (landlord bears burden) -> Non Liquet favors tenant; BOTH are CRITICAL!
  const bothUnproven = evaluateRule(
    rule6_3,
    insideFacts,
    {
      [SLOTS.actualResidenceArt6_3_8.slotId]: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
      [SLOTS.seriousReasonArt6_3_9.slotId]: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
    },
    { timeline: tl },
  );
  assert.equal(bothUnproven.burdenResolvedActive, true);
  assert.equal(bothUnproven.statusUnderOpenSlots, "CONTINGENT_ON_SLOTS");
  assert.deepEqual(
    bothUnproven.criticalSlots.map((c) => c.slot.slotId).sort(),
    [SLOTS.actualResidenceArt6_3_8.slotId, SLOTS.seriousReasonArt6_3_9.slotId].sort(),
  );

  // 8호 proved, 9호 undecided -> refusal already determined -> DETERMINED_INACTIVE & 9호 IRRELEVANT!
  const eightProved = evaluateRule(
    rule6_3,
    insideFacts,
    {
      [SLOTS.actualResidenceArt6_3_8.slotId]: { kind: "proved", std: "highProbability" },
      [SLOTS.seriousReasonArt6_3_9.slotId]: "undecided",
    },
    { timeline: tl },
  );
  assert.equal(eightProved.burdenResolvedActive, false);
  assert.equal(eightProved.statusUnderOpenSlots, "DETERMINED_INACTIVE");
  assert.equal(eightProved.criticalSlots.length, 0);
  assert.ok(eightProved.irrelevantSlots.some((s) => s.slot.slotId === SLOTS.seriousReasonArt6_3_9.slotId));

  // 1호 (2기 차임 연체) 성립 -> 8·9호 모두 undecided여도 DETERMINED_INACTIVE & criticalSlots 0건
  const overdueShortCircuit = evaluateRule(
    rule6_3,
    { ...insideFacts, overdueRentMonths: 2 },
    {},
    { timeline: tl },
  );
  assert.equal(overdueShortCircuit.statusUnderOpenSlots, "DETERMINED_INACTIVE");
  assert.equal(overdueShortCircuit.criticalSlots.length, 0);

  // 2기 미만(1.99기) 차임 연체는 1호 거절사유 미성립 -> 여전히 8·9호 슬롯에 종속(CONTINGENT_ON_SLOTS)
  const underTwoMonthsOverdue = evaluateRule(
    rule6_3,
    { ...insideFacts, overdueRentMonths: 1.99 },
    {},
    { timeline: tl },
  );
  assert.equal(underTwoMonthsOverdue.statusUnderOpenSlots, "CONTINGENT_ON_SLOTS");
  assert.equal(underTwoMonthsOverdue.criticalSlots.length, 2);

  // 2호~7호 정형 거절사유 각각 단독 성립 시 모두 DETERMINED_INACTIVE & 8·9호 IRRELEVANT
  for (const key of [
    "fraudulentLease",
    "agreedCompensation",
    "unauthorizedSublease",
    "grossNegligenceDamage",
    "housingDestroyed",
    "demolitionOrReconstruction",
  ] as const) {
    const res = evaluateRule(rule6_3, { ...insideFacts, [key]: true }, {}, { timeline: tl });
    assert.equal(res.statusUnderOpenSlots, "DETERMINED_INACTIVE", `Refusal ground ${key} must defeat renewal`);
    assert.equal(res.criticalSlots.length, 0, `Refusal ground ${key} makes slots irrelevant`);
  }
});

test("7.4 Cross-rule notwithstandingClause transitions: Art. 6-2 overrides Art. 6(2) after 3m & Art. 6-3 overrides Art. 6(1)", () => {
  // 1) 묵시적 갱신 해지 통지(2024-03-15): 만료일(06-15)에는 제6조 제2항(2년 존속) 유지, 경과일(06-16)에는 제6조의2가 override!
  const before3m = evaluateLegalSystem(
    allPackages,
    createEventTimeline("2024-06-15", { terminationNoticeReceiptDate: "2024-03-15" }),
    { renewedByImpliedRenewal: true, tenantSentTerminationNotice: true },
  );
  assert.equal(before3m.results.find((r) => r.ruleId === "RULE-HL-6-2")!.finalEffective, true);
  assert.equal(before3m.results.find((r) => r.ruleId === "RULE-HL-6_2-1")!.finalEffective, false);

  const after3m = evaluateLegalSystem(
    allPackages,
    createEventTimeline("2024-06-16", { terminationNoticeReceiptDate: "2024-03-15" }),
    { renewedByImpliedRenewal: true, tenantSentTerminationNotice: true },
  );
  const art6_2Term = after3m.results.find((r) => r.ruleId === "RULE-HL-6-2")!;
  const art6_2TermNotice = after3m.results.find((r) => r.ruleId === "RULE-HL-6_2-1")!;
  assert.equal(art6_2TermNotice.finalEffective, true);
  assert.equal(art6_2Term.finalEffective, false);
  assert.ok(art6_2Term.overriddenBy.some((s) => s.includes("RULE-HL-6_2-1")));

  // 2) 제6조의3 계약갱신요구권 발동 시 제6조 제1항(묵시적 갱신)을 notwithstandingClause로 override
  const renewalOverride = evaluateLegalSystem(
    allPackages,
    createEventTimeline("2026-04-01", { leaseExpiryDate: "2026-08-31", renewalDemandDate: "2026-04-01" }),
    {
      landlordNotifiedIn6To2Months: false,
      tenantNotifiedBefore2Months: false,
      renewalUsedCount: 0,
      tenantDemandedRenewal: true,
      overdueRentMonths: 0,
      renewedByDemand: false,
    },
    {
      [SLOTS.materialBreachArt6.slotId]: { kind: "disproved", std: "highProbability" },
      [SLOTS.actualResidenceArt6_3_8.slotId]: { kind: "disproved", std: "highProbability" },
      [SLOTS.seriousReasonArt6_3_9.slotId]: { kind: "disproved", std: "highProbability" },
    },
  );
  assert.equal(renewalOverride.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!.finalEffective, true);
  const art6_1 = renewalOverride.results.find((r) => r.ruleId === "RULE-HL-6-1")!;
  assert.equal(art6_1.finalEffective, false);
  assert.ok(art6_1.overriddenBy.some((s) => s.includes("RULE-HL-6_3-1")));
});

test("7.2 Non Liquet burden direction contrast: Art. 6-3(5) exception slot vs Art. 7(1) precondition slot", () => {
  const rule6_3_5 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-6_3-5")!;
  const dmgFacts = {
    refusedUnderActualResidence: true,
    leasedToThirdPartyBefore2Years: true,
    monthlyConvertedRentWon: 2_000_000,
    thirdPartyMonthlyRentDiffWon: 0,
    actualDamagesWon: 0,
  };
  // Exception slot unproven -> landlord fails to prove just cause -> landlord IS liable!
  const dmgUnproven = evaluateRule(rule6_3_5, dmgFacts, {
    [SLOTS.justCauseThirdPartyLeaseArt6_3_5.slotId]: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
  });
  assert.equal(dmgUnproven.burdenResolvedActive, true);
  assert.equal(dmgUnproven.computedValues.statutoryDamagesWon?.value, 6_000_000);
  // Exception slot proved -> landlord excused!
  const dmgProved = evaluateRule(rule6_3_5, dmgFacts, {
    [SLOTS.justCauseThirdPartyLeaseArt6_3_5.slotId]: { kind: "proved", std: "highProbability" },
  });
  assert.equal(dmgProved.burdenResolvedActive, false);

  const rule7_1 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-7-1")!;
  const rentFacts = { currentRentWon: 100_000_000, requestedRentWon: 105_000_000, localOrdinanceCapBps: null };
  const tl = createEventTimeline("2026-06-01", { lastRentAgreementOrIncreaseDate: "2024-06-01" });
  // Precondition slot unproven -> claimant fails to prove economic change -> rent increase DENIED!
  const rentUnproven = evaluateRule(
    rule7_1,
    rentFacts,
    { [SLOTS.inappropriateRentArt7.slotId]: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" } },
    { timeline: tl },
  );
  assert.equal(rentUnproven.burdenResolvedActive, false);
  assert.equal(rentUnproven.statusUnderOpenSlots, "CONTINGENT_ON_SLOTS");
  assert.deepEqual(rentUnproven.criticalSlots.map((c) => c.slot.slotId), [SLOTS.inappropriateRentArt7.slotId]);
});

test("7.3 Full-field Plane 1 purity & Gate 2 Linter invariants (case numbers, unused slots, epistemic, multi-paragraph, untyped action)", () => {
  // 1) Zero errors across ALL registered Korean law modules
  const allRules = modules.flatMap((m) => m.pkg.rules);
  const allTables = modules.flatMap((m) => m.pkg.tables ?? []);
  for (const mod of modules) {
    const extRules = allRules.filter((r) => !mod.pkg.rules.includes(r));
    const errors = lintStatutePackage(mod.pkg, extRules, { externalTables: allTables }).filter(
      (d) => d.severity === "error",
    );
    assert.equal(errors.length, 0, `${mod.lawPath} has unexpected Gate 2 errors: ${JSON.stringify(errors)}`);
  }

  // 2) Plane 1 leakage across title, koreanSummaryTemplate, condition.label, slot.label
  const leakyPkg = makeTestPackage([
    makeTestRule({
      id: "R-LEAK-TITLE",
      title: "대법원 2020다12345 판결 기준 적용",
      koreanSummaryTemplate: "헌재 결정 및 통설에 따라 해석한다.",
      preconditions: { op: "fact", key: "k", label: "판례상 정당한 사유" },
      effect: { kind: "duty", bearer: "a", beneficiary: "b", action: actionTerm("leak_check", "do") },
    }),
  ]);
  const leakDiags = lintStatutePackage(leakyPkg).filter((d) => d.code === "PLANE_2_INTERPRETIVE_LEAKAGE");
  assert.ok(leakDiags.length >= 4, `Expected >=4 leakage errors across fields, got ${leakDiags.length}`);

  // 3) UNUSED_DECLARED_SLOT, LEGAL_FICTION_WITH_REBUTTAL_BEARER, PRESUMPTION_MISSING_REBUTTAL_BEARER,
  //    MULTI_PARAGRAPH_AGGREGATION, UNTYPED_ACTION_TERM
  const badInvariantsPkg = makeTestPackage([
    makeTestRule({
      id: "R-BAD-1",
      source: { ...makeTestRule({ id: "tmp" }).source, articlePath: "제3조의3 제5항·제6항" },
      slots: [
        {
          slotId: "GHOST-SLOT",
          label: "미사용 유령 슬롯",
          slotKind: { kind: "normativeSlot", burdenBearer: "landlord" },
          sourceRecordId: "TEST-SRC-1",
          proofStandard: "highProbability",
        },
      ],
      epistemicDevice: { kind: "legalFiction", statement: "간주 규정", rebuttalBearer: "landlord" },
      effect: { kind: "duty", bearer: "a", beneficiary: "b", action: "raw_untyped_action_string" },
    }),
    makeTestRule({
      id: "R-BAD-2",
      epistemicDevice: { kind: "presumed", statement: "추정 규정" },
      effect: { kind: "claim", holder: "c", counterparty: "d", action: actionTerm("other_act", "do") },
    }),
  ]);
  const invCodes = new Set(lintStatutePackage(badInvariantsPkg).map((d) => d.code));
  assert.ok(invCodes.has("UNUSED_DECLARED_SLOT"));
  assert.ok(invCodes.has("LEGAL_FICTION_WITH_REBUTTAL_BEARER"));
  assert.ok(invCodes.has("PRESUMPTION_MISSING_REBUTTAL_BEARER"));
  assert.ok(invCodes.has("MULTI_PARAGRAPH_AGGREGATION"));
  assert.ok(invCodes.has("UNTYPED_ACTION_TERM"));
});

// ============================================================================
// Suite 8: Gate 5 역번역 & IR -> Lean 4 / TLA+ 동기화 감사
// ============================================================================

test("8.1 Gate 5 back-translation, Lean 4 / TLA+ single-source sync, and full 7-Gate Harness PASS", () => {
  const report = runFullHarness({ strict: false, writeReports: false, projectRoot: ROOT });
  assert.equal(report.overallPassed, true);
  for (const gateId of [
    "GATE_1_PROVENANCE",
    "GATE_2_LINTER",
    "GATE_3_SEMANTIC_SCENARIOS",
    "GATE_4_TEMPORAL_MODEL_CHECK",
    "GATE_5_BACKTRANSLATION",
    "GATE_6_GRAPH_PROJECTION",
  ]) {
    const g = report.gates.find((x) => x.gate === gateId);
    assert.equal(g?.status, "PASS", `${gateId} failed: ${g?.summary}`);
  }

  // Gate 5 back-translation includes ValueExpr, TemporalEffect, temporalAnchorKey, and MutatisMutandis derived rule
  const hlAudit = readFileSync(resolve(ROOT, "reports/housing_lease/backtranslation_audit.md"), "utf-8");
  assert.ok(hlAudit.includes("RULE-HL-6_3-4-DERIVED"), "Back-translation must include expanded Art. 6-3(4) rule");
  assert.ok(hlAudit.includes("정량 산정 수식(ValueExpr)"), "Back-translation must render ValueExpr formulas");
  assert.ok(hlAudit.includes("시간 효력(TemporalEffect)"), "Back-translation must render TemporalEffect");

  const decAudit = readFileSync(resolve(ROOT, "reports/housing_lease_decree/backtranslation_audit.md"), "utf-8");
  assert.ok(decAudit.includes("earliestMortgageDate"), "Decree audit must show temporalAnchorKey");
  assert.ok(decAudit.includes("region=metroCityEtc") && decAudit.includes("region=other"), "Decree audit must list all 4 regions");

  // Lean 4 generated decree contains all 8 Bi-Temporal rows (2021 + 2023 x 4 regions) & exact source hashes
  const leanDecree = readFileSync(resolve(ROOT, "lean/LexKernel/Generated/HousingLeaseDecree.lean"), "utf-8");
  for (const marker of ["seoul", "metroOvercrowded", "metroCityEtc", "other", "150000000", "165000000", "70000000", "60000000"]) {
    assert.ok(leanDecree.includes(marker), `Lean generated decree missing marker: ${marker}`);
  }
  for (const rec of decMod.pkg.sourceTexts) {
    assert.ok(leanDecree.includes(rec.verbatimHash), `Lean generated decree missing hash for ${rec.id}`);
  }

  // v0.6 P0-1: Generated Lean 4 modules include pruned 1:1 4-layer evaluators (`evalEpistemic_*`, `evalAdjudicative_*`, `evalBurdenActive_*`)
  const leanHL = readFileSync(resolve(ROOT, "lean/LexKernel/Generated/HousingLease.lean"), "utf-8");
  for (const marker of [
    "structure Input_RULE_HL_7_1",
    "def evalEpistemic_RULE_HL_7_1",
    "def evalAdjudicative_RULE_HL_7_1",
    "def evalBurdenActive_RULE_HL_7_1",
    "def evalEpistemic_RULE_HL_6_3_1",
    "def evalAdjudicative_RULE_HL_6_3_1",
    "evalGuardedFallback",
  ]) {
    assert.ok(leanHL.includes(marker), `Lean generated HousingLease missing 4-layer evaluator marker: ${marker}`);
  }
  assert.ok(leanDecree.includes("def evalEpistemic_RULE_HL_DEC_10_11_2023"));
  assert.ok(leanDecree.includes("def evalAdjudicative_RULE_HL_DEC_10_11_2023"));
  assert.ok(leanDecree.includes("def evalBurdenActive_RULE_HL_DEC_10_11_2023"));

  const leanConformance = readFileSync(resolve(ROOT, "lean/LexKernel/Generated/Conformance.lean"), "utf-8");
  assert.ok(leanConformance.includes("theorem conformance_CIVIL_618_UNPROVEN_TENANT_NON_LIQUET"));
  assert.ok(leanConformance.includes("theorem conformance_HL_3_3_1_ORDER_TENANT_UNPROVEN_FAILS"));
  assert.ok(leanConformance.includes("theorem conformance_HL_6_3_1_PRIMA_FACIE_RESIDENCE_UNDERPROVED"));
  assert.ok(leanConformance.includes("theorem conformance_HL_DEC_2023_SEOUL_CLIFF_PLUS_1_EXCLUDED"));
});

test("5.4 v0.5 P0-2: guardedFallback blocks ordinance & calendar bypasses, detects contradictory inputs, and Gate 2 flags unsafe OR", () => {
  const provedArt7 = { [SLOTS.inappropriateRentArt7.slotId]: { kind: "proved" as const, std: "highProbability" as const } };
  const validTl = createEventTimeline("2026-06-01", { lastRentAgreementOrIncreaseDate: "2025-05-01" });

  // 1) Bypass attack from v0.4 review: 3% ordinance cap + 4% requested amount + requestedIncreaseRatioPct: 4 -> MUST FAIL!
  const bypassAttempt = evaluatePackageDetailed(
    hlMod.pkg,
    validTl,
    {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_040_000,
      localOrdinanceCapBps: 300,
      requestedIncreaseRatioPct: 4,
    },
    provedArt7,
  );
  assert.equal(bypassAttempt.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, false);

  // 2) Partial-input bypass attack: ratio-only (no amounts) with 3% ordinance cap and 4% ratio -> MUST FAIL (400 bps > 300 bps)!
  const ratioOnlyExceed = evaluatePackageDetailed(
    hlMod.pkg,
    validTl,
    { localOrdinanceCapBps: 300, requestedIncreaseRatioPct: 4 },
    provedArt7,
  );
  assert.equal(ratioOnlyExceed.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, false);

  // Ratio-only within 3% ordinance cap -> MUST SUCCEED
  const ratioOnlyOk = evaluatePackageDetailed(
    hlMod.pkg,
    validTl,
    { localOrdinanceCapBps: 300, requestedIncreaseRatioPct: 3 },
    provedArt7,
  );
  assert.equal(ratioOnlyOk.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, true);

  // Ratio-only with omitted localOrdinanceCapBps (undefined) -> MUST stay K3 unknown & inactive
  const ratioOnlyUnknownOrd = evaluatePackageDetailed(
    hlMod.pkg,
    validTl,
    { requestedIncreaseRatioPct: 3 },
    provedArt7,
  );
  const r7UnkOrd = ratioOnlyUnknownOrd.results.find((r) => r.ruleId === "RULE-HL-7-1")!;
  assert.equal(r7UnkOrd.epistemicTruth, "unknown");
  assert.equal(r7UnkOrd.finalEffective, false);

  // 3) Negative increase blocked in both canonical and fallback paths
  const negCanonical = evaluatePackageDetailed(
    hlMod.pkg,
    validTl,
    { currentRentWon: 1_000_000, requestedRentWon: 900_000, localOrdinanceCapBps: null },
    provedArt7,
  );
  assert.equal(negCanonical.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, false);

  const negRatio = evaluatePackageDetailed(
    hlMod.pkg,
    validTl,
    { requestedIncreaseRatioPct: -5, localOrdinanceCapBps: null },
    provedArt7,
  );
  assert.equal(negRatio.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, false);

  // 4) Calendar fallback bypass blocked on Art. 7 (1-year wait) & Art. 6-3 (6~2m window)
  const earlyTl = createEventTimeline("2026-04-01", { lastRentAgreementOrIncreaseDate: "2025-05-01" });
  const art7CalBypass = evaluatePackageDetailed(
    hlMod.pkg,
    earlyTl,
    {
      currentRentWon: 1_000_000,
      requestedRentWon: 1_030_000,
      localOrdinanceCapBps: null,
      monthsSinceLastIncrease: 12,
    },
    provedArt7,
  );
  assert.equal(art7CalBypass.results.find((r) => r.ruleId === "RULE-HL-7-1")!.finalEffective, false);
  assert.ok(art7CalBypass.inputContradictions.some((c) => c.constraintId === "HL-IC-ART7-DATE-VS-MONTHS"));

  const expiredWindowTl = createEventTimeline("2026-07-01", {
    leaseExpiryDate: "2026-08-31",
    renewalDemandDate: "2026-07-01",
  });
  const art6_3CalBypass = evaluatePackageDetailed(
    hlMod.pkg,
    expiredWindowTl,
    { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0, monthsBeforeExpiry: 3 },
  );
  assert.equal(art6_3CalBypass.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!.finalEffective, false);
  assert.ok(art6_3CalBypass.inputContradictions.some((c) => c.constraintId === "HL-IC-ART6_3-DATE-VS-MONTHS"));

  // 5) Contradictory ratio & negative values detected by validateCaseInputs and rejected when requested
  const contradictions = validateCaseInputs(
    hlMod.pkg,
    { currentRentWon: 1_000_000, requestedRentWon: 1_050_000, requestedIncreaseRatioPct: 2 },
    validTl,
  );
  assert.ok(contradictions.some((c) => c.constraintId === "HL-IC-RENT-RATIO-CONSISTENCY" && c.severity === "error"));
  assert.throws(
    () =>
      evaluatePackageDetailed(
        hlMod.pkg,
        validTl,
        { currentRentWon: 1_000_000, requestedRentWon: 1_050_000, requestedIncreaseRatioPct: 2, localOrdinanceCapBps: null },
        provedArt7,
        { rejectContradictoryInputs: true },
      ),
    /Contradictory case inputs rejected/,
  );

  // 6) Gate 2 catches raw OR mixing temporal/cmpExpr with coarse cmp (UNSAFE_FALLBACK_OR) and empty canonicalKeys
  const baseRule = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-7-1")!;
  const unsafePkg = {
    ...hlMod.pkg,
    rules: [
      {
        ...baseRule,
        preconditions: {
          op: "or" as const,
          args: [
            {
              op: "temporal" as const,
              check: {
                kind: "periodElapsed" as const,
                fromEventKey: "lastRentAgreementOrIncreaseDate",
                amount: 1,
                unit: "years" as const,
                excludeStartDay: true,
                adjustHoliday: false,
                inclusiveOfExpiryDay: false,
              },
              label: "1년 경과",
            },
            { op: "cmp" as const, key: "monthsSinceLastIncrease", comparator: ">=" as const, value: 12, label: "12개월" },
          ],
        },
      },
      {
        ...baseRule,
        id: "RULE-BAD-GF",
        preconditions: {
          op: "guardedFallback" as const,
          canonicalKeys: [],
          primary: { op: "fact" as const, key: "a", label: "a" },
          fallback: { op: "fact" as const, key: "b", label: "b" },
          label: "empty canonicalKeys",
        },
      },
    ],
  };
  const unsafeDiags = lintStatutePackage(unsafePkg);
  assert.ok(unsafeDiags.some((d) => d.code === "UNSAFE_FALLBACK_OR"));
  assert.ok(unsafeDiags.some((d) => d.code === "INVALID_GUARDED_FALLBACK"));
});

test("5.5 v0.5 P1: RULE-HL-3_3-1-ORDER proponentParty='tenant' fixes court-vs-tenant Non Liquet inversion", () => {
  const orderRule = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-3_3-1-ORDER")!;
  assert.equal(orderRule.proponentParty, "tenant");

  // If tenant's prima facie showing is `unproven`, the court MUST NOT issue the leasehold registration order!
  const unprovenOrder = evaluateRule(orderRule, {
    leaseholdRegApplicationFiled: true,
    causePrimaFacieShown: { kind: "unproven", burdenBearer: "tenant", std: "primaFacie" },
  });
  assert.equal(unprovenOrder.epistemicTruth, "unknown");
  assert.equal(unprovenOrder.burdenResolvedActive, false);
  assert.equal(unprovenOrder.finalEffective, false);
  assert.equal(unprovenOrder.burdenResolutionTrace[0]!.beneficiaryActor, "tenant");
  assert.equal(unprovenOrder.burdenResolutionTrace[0]!.propositionRole, "constitutive");

  // When tenant shows prima facie proof, court order power activates cleanly
  const provedOrder = evaluateRule(orderRule, {
    leaseholdRegApplicationFiled: true,
    causePrimaFacieShown: { kind: "proved", std: "primaFacie" },
  });
  assert.equal(provedOrder.finalEffective, true);
});

test("5.6 v0.5 P1: Multi-entity & multi-property instantiation (evaluateMultiRelationCase) isolates distinct houses and detects same-house conflicts", () => {
  const entities = [
    { entityId: "ENT-LANDLORD-KIM", kind: "naturalPerson" as const, name: "임대인 김갑" },
    { entityId: "ENT-TENANT-A", kind: "naturalPerson" as const, name: "선행 임차인 을" },
    { entityId: "ENT-TENANT-B", kind: "naturalPerson" as const, name: "후속 임차인 병" },
    { entityId: "ENT-COURT-SEOUL", kind: "court" as const, name: "서울중앙지방법원 경매계" },
    { entityId: "PROP-APT-101", kind: "property" as const, name: "서울 강남구 아파트 101호" },
    { entityId: "PROP-APT-202", kind: "property" as const, name: "서울 강남구 아파트 202호" },
  ];

  // 1) Two tenants in the SAME house (101호): prior tenant A keeps Art. 8 super-priority, subsequent tenant B is excluded by Art. 3-3(6)
  const sameHouseReport = evaluateMultiRelationCase([hlMod.pkg], {
    entities,
    defaultTimeline: "2026-05-01",
    relations: [
      {
        binding: {
          relationId: "REL-PRIOR-A",
          roleBindings: {
            tenant: "ENT-TENANT-A",
            landlord: "ENT-LANDLORD-KIM",
            auctionCourt: "ENT-COURT-SEOUL",
          },
          objectBindings: { house: "PROP-APT-101" },
        },
        facts: {
          leaseholdRegistrationCompleted: true,
          isPriorRegisteredTenant: true,
          subsequentToLeaseholdRegOrder: false,
          hasOpposingPowerBeforeAuctionReg: true,
          withinDecreeSmallTenantThreshold: true,
        },
      },
      {
        binding: {
          relationId: "REL-SUBSEQ-B",
          roleBindings: {
            tenant: "ENT-TENANT-B",
            landlord: "ENT-LANDLORD-KIM",
            auctionCourt: "ENT-COURT-SEOUL",
          },
          objectBindings: { house: "PROP-APT-101" },
        },
        facts: {
          leaseholdRegistrationCompleted: true,
          subsequentToLeaseholdRegOrder: true,
          hasOpposingPowerBeforeAuctionReg: true,
          withinDecreeSmallTenantThreshold: true,
        },
      },
    ],
  });

  // Bound effects properly reference concrete entity IDs
  const aArt8 = sameHouseReport.effectsByEntity["ENT-TENANT-A"]?.find((e) => e.ruleId === "RULE-HL-8-1");
  const bArt3_3_6 = sameHouseReport.effectsByEntity["ENT-TENANT-B"]?.find((e) => e.ruleId === "RULE-HL-3_3-6");
  assert.ok(aArt8 && aArt8.boundEffect.kind === "claim" && aArt8.boundEffect.holder === "ENT-TENANT-A");
  assert.ok(bArt3_3_6 && bArt3_3_6.boundEffect.kind === "noRight" && bArt3_3_6.boundEffect.bearer === "ENT-TENANT-B");
  assert.ok((sameHouseReport.effectsByObject["PROP-APT-101"]?.length ?? 0) >= 2);
  // Distinct tenants on same property do NOT conflict with each other
  assert.equal(sameHouseReport.crossRelationConflicts.length, 0);

  // 2) Same tenant A with contradictory Art. 8 claim vs Art. 3-3(6) noRight on the SAME property -> conflict DETECTED!
  const samePropConflict = evaluateMultiRelationCase([hlMod.pkg], {
    entities,
    defaultTimeline: "2026-05-01",
    relations: [
      {
        binding: {
          relationId: "REL-CLAIM-A",
          roleBindings: { tenant: "ENT-TENANT-A", auctionCourt: "ENT-COURT-SEOUL" },
          objectBindings: { house: "PROP-APT-101" },
        },
        facts: {
          hasOpposingPowerBeforeAuctionReg: true,
          withinDecreeSmallTenantThreshold: true,
          leaseholdRegistrationCompleted: false,
        },
      },
      {
        binding: {
          relationId: "REL-NORIGHT-A",
          roleBindings: { tenant: "ENT-TENANT-A", auctionCourt: "ENT-COURT-SEOUL" },
          objectBindings: { house: "PROP-APT-101" },
        },
        facts: {
          leaseholdRegistrationCompleted: true,
          subsequentToLeaseholdRegOrder: true,
        },
      },
    ],
  });
  assert.equal(samePropConflict.crossRelationConflicts.length, 1);
  assert.equal(samePropConflict.crossRelationConflicts[0]!.conflictType, "DIRECT_OPPOSITE");
  assert.deepEqual(samePropConflict.crossRelationConflicts[0]!.sharedObjectIds, ["PROP-APT-101"]);

  // 3) Same tenant A on DIFFERENT properties (101호 vs 202호) -> ZERO cross-relation conflict!
  const diffPropNoConflict = evaluateMultiRelationCase([hlMod.pkg], {
    entities,
    defaultTimeline: "2026-05-01",
    relations: [
      {
        binding: {
          relationId: "REL-HOUSE-101",
          roleBindings: { tenant: "ENT-TENANT-A", auctionCourt: "ENT-COURT-SEOUL" },
          objectBindings: { house: "PROP-APT-101" },
        },
        facts: {
          hasOpposingPowerBeforeAuctionReg: true,
          withinDecreeSmallTenantThreshold: true,
          leaseholdRegistrationCompleted: false,
        },
      },
      {
        binding: {
          relationId: "REL-HOUSE-202",
          roleBindings: { tenant: "ENT-TENANT-A", auctionCourt: "ENT-COURT-SEOUL" },
          objectBindings: { house: "PROP-APT-202" },
        },
        facts: {
          leaseholdRegistrationCompleted: true,
          subsequentToLeaseholdRegOrder: true,
        },
      },
    ],
  });
  assert.equal(diffPropNoConflict.crossRelationConflicts.length, 0);
});

test("5.7 v0.6 P1-5: GlobalConstraintSpec executes Decree Art. 10(3) multi-tenant 1/2 pro-rata cap, BigInt precision, CAP_DISAGREEMENT, separate-house isolation & exclusivityMutex", () => {
  const tl = createEventTimeline("2026-05-01", { earliestMortgageDate: "2024-03-01" });
  const entities: ReadonlyArray<LegalEntity> = [
    { entityId: "ENT-T1", kind: "naturalPerson", name: "임차인 A" },
    { entityId: "ENT-T2", kind: "naturalPerson", name: "임차인 B" },
    { entityId: "ENT-T3", kind: "naturalPerson", name: "임차인 C" },
    { entityId: "ENT-COURT", kind: "stateOrgan", name: "경매법원" },
    { entityId: "PROP-HOUSE-A", kind: "property", name: "다가구 주택 A (가액 1억)" },
    { entityId: "PROP-HOUSE-B", kind: "property", name: "다가구 주택 B (가액 1억)" },
  ];

  // 1) 3 tenants sharing PROP-HOUSE-A (houseValue = 100M -> 1/2 cap = 50M), each deposit = 30M (raw sum = 90M > 50M)
  //    Exact BigInt floor pro-rata: floor(30,000,000 * 50,000,000 / 90,000,000) = 16,666,666 each (sum = 49,999,998 <= 50,000,000)!
  const threeTenants = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-T1", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-A" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-T2", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-A" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-T3", roleBindings: { tenant: "ENT-T3", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-A" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });
  assert.equal(threeTenants.globalConstraintViolations.length, 0);
  const gcRes = threeTenants.globalConstraintResults.find((g) => g.constraintId === "HL-DEC-10-3-HALF-HOUSE-CAP")!;
  assert.equal(gcRes.status, "PRO_RATA_REDUCED");
  assert.equal(gcRes.rawSum, 90_000_000);
  assert.equal(gcRes.effectiveCap, 50_000_000);
  assert.equal(gcRes.adjustedSum, 49_999_998);
  assert.equal(gcRes.adjustments.length, 3);
  for (const tid of ["ENT-T1", "ENT-T2", "ENT-T3"]) {
    const eff = threeTenants.effectsByEntity[tid]!.find((e) => e.ruleId === "RULE-HL-DEC-10-11-2023")!;
    assert.equal(eff.computedValues.protectedAmountWon?.value, 16_666_666, "effectsByEntity MUST reflect post-pro-rata value");
  }
  const objEffs = threeTenants.effectsByObject["PROP-HOUSE-A"]!;
  assert.equal(objEffs.reduce((s, e) => s + (e.computedValues.protectedAmountWon?.value ?? 0), 0), 49_999_998);

  // 2) Distinct houses (PROP-HOUSE-A vs PROP-HOUSE-B) are isolated -> ZERO pro-rata reduction!
  const separateHouses = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-A" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 40_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-B", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-B" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 40_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });
  assert.equal(separateHouses.globalConstraintResults.every((r) => r.status === "SATISFIED"), true);
  assert.equal(separateHouses.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon?.value, 40_000_000);
  assert.equal(separateHouses.effectsByEntity["ENT-T2"]![0]!.computedValues.protectedAmountWon?.value, 40_000_000);

  // 3) CAP_DISAGREEMENT: Two tenants on SAME house reporting inconsistent houseValueWon (100M vs 120M)
  const capDisagree = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-D1", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-A" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-D2", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-A" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 120_000_000 },
      },
    ],
  });
  assert.equal(capDisagree.globalConstraintViolations.length, 1);
  assert.equal(capDisagree.globalConstraintViolations[0]!.reason, "CAP_DISAGREEMENT");
  assert.equal(capDisagree.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon?.status, "unknown");
  assert.equal(capDisagree.effectsByEntity["ENT-T2"]![0]!.computedValues.protectedAmountWon?.status, "unknown");

  // 4) BigInt precision (alloc * cap > 2^53) + exclusivityMutex violation on synthetic law-agnostic package
  const syntheticRule = {
    ...decMod.pkg.rules[0]!,
    id: "RULE-SYN-ALLOC",
    preconditions: { op: "fact" as const, key: "ok", label: "ok" },
    exceptions: undefined,
    quantitativeOutputs: {
      alloc: { label: "배분액", unit: "KRW" as const, expr: { op: "factNum" as const, key: "claimWon", unit: "KRW" as const, label: "청구액" } },
    },
  };
  const synPkg = {
    ...decMod.pkg,
    lawSlug: "syn_global",
    rules: [syntheticRule],
    globalConstraints: [
      {
        kind: "proRataAggregateCap" as const,
        constraintId: "SYN-BIGINT-CAP",
        label: "대규모 자산 BigInt 비례배분",
        scopeObjectRole: "estate",
        targetRuleIds: ["RULE-SYN-ALLOC"],
        amountOutputKey: "alloc",
        capConstant: 100_000_000_001, // ~1e11; 200e9 * 100e9 = 2e22 > Number.MAX_SAFE_INTEGER (9e15)!
        rounding: "floor" as const,
      },
      {
        kind: "exclusivityMutex" as const,
        constraintId: "SYN-MUTEX",
        label: "배타적 단일 수급권",
        scopeObjectRole: "estate",
        targetRuleIds: ["RULE-SYN-ALLOC"],
        maxActive: 1,
      },
    ],
  };
  const synReport = evaluateMultiRelationCase([synPkg], {
    entities: [
      { entityId: "E1", kind: "naturalPerson", name: "채권자 1" },
      { entityId: "E2", kind: "naturalPerson", name: "채권자 2" },
      { entityId: "E-COURT", kind: "stateOrgan", name: "법원" },
      { entityId: "EST-1", kind: "property", name: "재단 1" },
    ],
    defaultTimeline: "2024-06-01",
    relations: [
      {
        binding: { relationId: "R1", roleBindings: { tenant: "E1", auctionCourt: "E-COURT" }, objectBindings: { estate: "EST-1" } },
        facts: { ok: true, claimWon: 100_000_000_000 },
      },
      {
        binding: { relationId: "R2", roleBindings: { tenant: "E2", auctionCourt: "E-COURT" }, objectBindings: { estate: "EST-1" } },
        facts: { ok: true, claimWon: 100_000_000_000 },
      },
    ],
  });
  const bigRes = synReport.globalConstraintResults.find((g) => g.constraintId === "SYN-BIGINT-CAP")!;
  assert.equal(bigRes.status, "PRO_RATA_REDUCED");
  // Exact BigInt floor((100_000_000_000 * 100_000_000_001) / 200_000_000_000) = 50_000_000_000 (no float rounding drift!)
  assert.equal(synReport.effectsByEntity["E1"]![0]!.computedValues.alloc?.value, 50_000_000_000);
  assert.equal(synReport.effectsByEntity["E2"]![0]!.computedValues.alloc?.value, 50_000_000_000);
  assert.ok(synReport.globalConstraintViolations.some((v) => v.reason === "EXCLUSIVITY_VIOLATED"));
});

test("5.8 v0.6 P1-5 Adversarial Regression (C3/H2/H3/H4/H5/M3/L1): strict integer discipline, missing scope fail-closed, permutation-invariant overlapping caps, capExpr full context, error vs unknown, Gate 2 & backtranslator", () => {
  const tl = createEventTimeline("2026-05-01", { earliestMortgageDate: "2024-03-01" });
  const entities: ReadonlyArray<LegalEntity> = [
    { entityId: "E1", kind: "naturalPerson", name: "임차인 1" },
    { entityId: "E2", kind: "naturalPerson", name: "임차인 2" },
    { entityId: "EC", kind: "stateOrgan", name: "법원" },
    { entityId: "H1", kind: "property", name: "주택 1" },
  ];
  const baseRule = decMod.pkg.rules[0]!;

  // C3 + M3: Non-integer float (100.6 + 100.6 vs cap 201) & NaN/Infinity & upstream DIVISION_BY_ZERO & negative -> status "ERROR", NEVER silent truncation or crash!
  const floatRule = {
    ...baseRule,
    id: "R-FLT",
    overrides: [],
    slots: [],
    preconditions: { op: "fact" as const, key: "ok", label: "ok" },
    exceptions: undefined,
    quantitativeOutputs: {
      alloc: { label: "배분액", unit: "KRW" as const, expr: { op: "factNum" as const, key: "amt", unit: "KRW" as const, label: "금액" } },
      divErr: {
        label: "나눗셈",
        unit: "KRW" as const,
        expr: {
          op: "divFloor" as const,
          numerator: { op: "const" as const, value: 100, unit: "KRW" as const, label: "100" },
          denominator: { op: "factNum" as const, key: "den", unit: "COUNT" as const, label: "분모" },
        },
      },
    },
  };
  const floatPkg = {
    ...decMod.pkg,
    lawSlug: "syn_float",
    rules: [floatRule],
    globalConstraints: [
      {
        kind: "proRataAggregateCap" as const,
        constraintId: "GC-FLT",
        label: "비정수 거부 검증",
        scopeObjectRole: "house",
        targetRuleIds: ["R-FLT"],
        amountOutputKey: "alloc",
        capConstant: 201,
        rounding: "floor" as const,
      },
      {
        kind: "proRataAggregateCap" as const,
        constraintId: "GC-DIVERR",
        label: "상류 오류 보존 검증",
        scopeObjectRole: "house",
        targetRuleIds: ["R-FLT"],
        amountOutputKey: "divErr",
        capConstant: 100,
        rounding: "floor" as const,
      },
    ],
  };
  const floatRep = evaluateMultiRelationCase([floatPkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      { binding: { relationId: "R1", roleBindings: { tenant: "E1", auctionCourt: "EC" }, objectBindings: { house: "H1" } }, facts: { ok: true, amt: 100.6, den: 0 } },
      { binding: { relationId: "R2", roleBindings: { tenant: "E2", auctionCourt: "EC" }, objectBindings: { house: "H1" } }, facts: { ok: true, amt: 100.6, den: 0 } },
    ],
  });
  const fltGc = floatRep.globalConstraintResults.find((g) => g.constraintId === "GC-FLT")!;
  assert.equal(fltGc.status, "ERROR", "C3: non-integer float MUST NOT silently truncate to SATISFIED");
  assert.ok(floatRep.globalConstraintViolations.some((v) => v.constraintId === "GC-FLT" && v.reason === "INVALID_VALUE"));
  assert.equal(floatRep.instantiatedEffects[0]!.computedValues.alloc?.status, "error");
  // M3: Upstream DIVISION_BY_ZERO stays ERROR (not overwritten to UNKNOWN_DEPENDENCIES!)
  const divGc = floatRep.globalConstraintResults.find((g) => g.constraintId === "GC-DIVERR")!;
  assert.equal(divGc.status, "ERROR");
  assert.equal(floatRep.instantiatedEffects[0]!.computedValues.divErr?.status, "error");

  // C3: NaN capConstant never throws RangeError
  const nanPkg = {
    ...floatPkg,
    globalConstraints: [
      { ...floatPkg.globalConstraints[0]!, constraintId: "GC-NAN", capConstant: Number.NaN },
    ],
  };
  const nanRep = evaluateMultiRelationCase([nanPkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      { binding: { relationId: "R1", roleBindings: { tenant: "E1", auctionCourt: "EC" }, objectBindings: { house: "H1" } }, facts: { ok: true, amt: 100, den: 1 } },
    ],
  });
  assert.equal(nanRep.globalConstraintResults[0]!.status, "ERROR");

  // M3: Negative value emits status "ERROR" + violation reason "NEGATIVE_VALUE"
  const negRep = evaluateMultiRelationCase([floatPkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      { binding: { relationId: "R1", roleBindings: { tenant: "E1", auctionCourt: "EC" }, objectBindings: { house: "H1" } }, facts: { ok: true, amt: -50, den: 1 } },
    ],
  });
  assert.equal(negRep.globalConstraintResults.find((g) => g.constraintId === "GC-FLT")!.status, "ERROR");
  assert.ok(negRep.globalConstraintViolations.some((v) => v.constraintId === "GC-FLT" && v.reason === "NEGATIVE_VALUE"));

  // H2: Missing objectBindings[scopeObjectRole] fails closed (MISSING_OBJECT_SCOPE) instead of silently bypassing!
  const missingScopeRep = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-MISS-1", roleBindings: { tenant: "E1", auctionCourt: "EC" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 50_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-MISS-2", roleBindings: { tenant: "E2", auctionCourt: "EC" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 50_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });
  assert.ok(missingScopeRep.globalConstraintViolations.some((v) => v.reason === "MISSING_OBJECT_SCOPE"));
  assert.equal(missingScopeRep.instantiatedEffects[0]!.computedValues.protectedAmountWon?.status, "unknown");

  // H3: Overlapping proRataAggregateCap constraints MUST be 100% permutation-invariant ([C1, C2] === [C2, C1])!
  const rA = {
    ...floatRule,
    id: "R-A",
    quantitativeOutputs: { alloc: { label: "A", unit: "KRW" as const, expr: { op: "factNum" as const, key: "amtA", unit: "KRW" as const, label: "A" } } },
  };
  const rB = {
    ...floatRule,
    id: "R-B",
    quantitativeOutputs: { alloc: { label: "B", unit: "KRW" as const, expr: { op: "factNum" as const, key: "amtB", unit: "KRW" as const, label: "B" } } },
  };
  const c1 = {
    kind: "proRataAggregateCap" as const,
    constraintId: "C1",
    label: "부분 상한",
    scopeObjectRole: "house",
    targetRuleIds: ["R-A"],
    amountOutputKey: "alloc",
    capConstant: 10,
    rounding: "floor" as const,
  };
  const c2 = {
    kind: "proRataAggregateCap" as const,
    constraintId: "C2",
    label: "전체 상한",
    scopeObjectRole: "house",
    targetRuleIds: ["R-A", "R-B"],
    amountOutputKey: "alloc",
    capConstant: 15,
    rounding: "floor" as const,
  };
  const overlapCase = {
    entities,
    defaultTimeline: tl,
    relations: [
      { binding: { relationId: "R1", roleBindings: { tenant: "E1", auctionCourt: "EC" }, objectBindings: { house: "H1" } }, facts: { ok: true, amtA: 20, amtB: 20 } },
      { binding: { relationId: "R2", roleBindings: { tenant: "E2", auctionCourt: "EC" }, objectBindings: { house: "H1" } }, facts: { ok: true, amtA: 10, amtB: 10 } },
    ],
  };
  const order12 = evaluateMultiRelationCase([{ ...floatPkg, rules: [rA, rB], globalConstraints: [c1, c2] }], overlapCase);
  const order21 = evaluateMultiRelationCase([{ ...floatPkg, rules: [rA, rB], globalConstraints: [c2, c1] }], overlapCase);
  const extractVals = (rep: typeof order12) =>
    rep.instantiatedEffects.map((e) => `${e.relationId}/${e.ruleId}=${e.computedValues.alloc?.value}`);
  assert.deepEqual(extractVals(order12), extractVals(order21), "H3: overlapping caps MUST be permutation-invariant");

  // H4: `capExpr` resolves `ruleEffective` and `slot` from relation context!
  const capSlot = {
    slotId: "SLOT-CAP-BOOST",
    label: "상한 가중 사유",
    sourceRecordId: baseRule.source.sourceRecordId,
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
    proofStandard: "highProbability" as const,
  };
  const rCap = {
    ...rA,
    slots: [capSlot],
    preconditions: {
      op: "and" as const,
      args: [
        { op: "fact" as const, key: "ok", label: "ok" },
        { op: "or" as const, args: [{ op: "slot" as const, slotId: "SLOT-CAP-BOOST", label: "상한 가중 사유" }, { op: "fact" as const, key: "ok", label: "ok" }] },
      ],
    },
  };
  const capExprPkg = {
    ...floatPkg,
    rules: [rCap],
    globalConstraints: [
      {
        kind: "proRataAggregateCap" as const,
        constraintId: "GC-CAPEXPR",
        label: "규범/슬롯 의존 상한",
        scopeObjectRole: "house",
        targetRuleIds: ["R-A"],
        amountOutputKey: "alloc",
        capExpr: {
          op: "if" as const,
          condition: {
            op: "and" as const,
            args: [
              { op: "ruleEffective" as const, ruleId: "R-A", label: "R-A 활성" },
              { op: "slot" as const, slotId: "SLOT-CAP-BOOST", label: "상한 가중 사유" },
            ],
          },
          thenExpr: { op: "const" as const, value: 25, unit: "KRW" as const, label: "25" },
          elseExpr: { op: "const" as const, value: 10, unit: "KRW" as const, label: "10" },
        },
        rounding: "floor" as const,
      },
    ],
  };
  const capExprRep = evaluateMultiRelationCase([capExprPkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "R1", roleBindings: { tenant: "E1", auctionCourt: "EC" }, objectBindings: { house: "H1" } },
        facts: { ok: true, amtA: 20 },
        slotInputs: { "SLOT-CAP-BOOST": { kind: "proved", std: "highProbability" } },
      },
      {
        binding: { relationId: "R2", roleBindings: { tenant: "E2", auctionCourt: "EC" }, objectBindings: { house: "H1" } },
        facts: { ok: true, amtA: 20 },
        slotInputs: { "SLOT-CAP-BOOST": { kind: "proved", std: "highProbability" } },
      },
    ],
  });
  const capExprRes = capExprRep.globalConstraintResults[0]!;
  assert.equal(capExprRes.status, "PRO_RATA_REDUCED");
  assert.equal(capExprRes.effectiveCap, 25, "H4: capExpr MUST evaluate ruleEffective & slot from relation context");

  // H5: Gate 2 catches duplicate constraintId, missing amountOutputKey/capOutputKey, >1 cap source, NaN maxActive, broken capExpr refs & Plane 2 leakage!
  const badGcPkg = {
    ...decMod.pkg,
    rules: [rA],
    globalConstraints: [
      {
        kind: "proRataAggregateCap" as const,
        constraintId: "DUP-GC",
        label: "대법원 2022다279795 판결 기준",
        scopeObjectRole: "house",
        targetRuleIds: ["R-A"],
        amountOutputKey: "NON_EXISTENT_AMT",
        capOutputKey: "NON_EXISTENT_CAP",
        capConstant: 100,
        capExpr: {
          op: "if" as const,
          condition: { op: "ruleEffective" as const, ruleId: "GHOST-RULE", label: "유령 규칙" },
          thenExpr: { op: "param" as const, key: "UNDECLARED_PARAM", label: "미선언 파라미터" },
          elseExpr: {
            op: "tableLookup" as const,
            tableId: decMod.pkg.tables![0]!.tableId,
            temporalAnchorKey: "earliestMortgageDate" as const,
            matchFactKeys: { region: "region" },
            valueColumn: "NO_SUCH_COLUMN",
            label: "대법원 2022다279795 판결",
          },
        },
        rounding: "floor" as const,
      },
      {
        kind: "exclusivityMutex" as const,
        constraintId: "DUP-GC",
        label: "잘못된 뮤텍스",
        scopeObjectRole: "house",
        targetRuleIds: ["R-A"],
        maxActive: Number.NaN,
      },
    ],
  };
  const g2Diags = lintStatutePackage(badGcPkg);
  const g2Codes = new Set(g2Diags.map((d) => d.code));
  assert.ok(g2Codes.has("DUPLICATE_GLOBAL_CONSTRAINT_ID"));
  assert.ok(g2Codes.has("INVALID_GLOBAL_CONSTRAINT"));
  assert.ok(g2Codes.has("BROKEN_TABLE_COLUMN"));
  assert.ok(g2Codes.has("BROKEN_RULE_EFFECTIVE_REF"));
  assert.ok(g2Codes.has("UNDECLARED_PARAM_REFERENCE"));
  assert.ok(g2Codes.has("PLANE_2_INTERPRETIVE_LEAKAGE"));

  // L1: Deduplicated participatingRelationIds on same-relation 2-rule mutex + Gate 5 backtranslator renders globalConstraints
  const sameRelMutexPkg = {
    ...floatPkg,
    rules: [rA, rB],
    globalConstraints: [
      {
        kind: "exclusivityMutex" as const,
        constraintId: "SAME-REL-MUTEX",
        label: "단일 관계 동시 활성 배제",
        scopeObjectRole: "house",
        targetRuleIds: ["R-A", "R-B"],
        maxActive: 1,
      },
    ],
  };
  const sameRelRep = evaluateMultiRelationCase([sameRelMutexPkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      { binding: { relationId: "REL-1", roleBindings: { tenant: "E1", auctionCourt: "EC" }, objectBindings: { house: "H1" } }, facts: { ok: true, amtA: 10, amtB: 10 } },
    ],
  });
  assert.deepEqual(sameRelRep.globalConstraintResults[0]!.participatingRelationIds, ["REL-1"]);
  const auditMd = generateBacktranslationAuditMarkdown(decMod.pkg);
  assert.ok(auditMd.includes("HL-DEC-10-3-HALF-HOUSE-CAP"), "L1: Gate 5 backtranslator MUST render pkg.globalConstraints");
});

test("5.9 v0.6 P0-1: projectConformanceToLean4 enforces strict integer discipline, unique vectorIds, valid ruleIds, and deterministic output", () => {
  const art1 = projectConformanceToLean4([civilMod, hlMod, decMod]);
  const art2 = projectConformanceToLean4([civilMod, hlMod, decMod]);
  assert.equal(art1.content, art2.content, "Conformance projection MUST be 100% deterministic");
  assert.ok(art1.content.includes("theorem conformance_HL_10_UNFAVORABLE_CLAUSE_VOID_ACTIVE"));
  assert.ok(art1.content.includes("Total kernel-verified single-rule conformance vectors: 31"));
  assert.ok(art1.content.includes("Total kernel-verified multi-rule CoreProgram WFS conformance vectors: 9"));

  // Reject non-integer floats (backend-conformance.md §4.1)
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...hlMod,
          conformanceVectors: [
            {
              vectorId: "BAD_FLOAT_VEC",
              ruleId: "RULE-HL-7-1",
              description: "non-integer float must be rejected",
              facts: { currentRentWon: 1_000_000.5, requestedRentWon: 1_030_000 },
            },
          ],
        },
      ]),
    /non-safe-integer/,
  );

  // Reject duplicate or Lean-ident-colliding vectorId
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...civilMod,
          conformanceVectors: [
            { vectorId: "DUP_VEC", ruleId: "RULE-CIVIL-618", description: "a", facts: {} },
            { vectorId: "DUP-VEC", ruleId: "RULE-CIVIL-618", description: "b", facts: {} },
          ],
        },
      ]),
    /Duplicate\/colliding ConformanceTestVector identifier/,
  );

  // Reject unknown ruleId
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...civilMod,
          conformanceVectors: [
            { vectorId: "GHOST_RULE_VEC", ruleId: "RULE-NO-SUCH-RULE", description: "ghost", facts: {} },
          ],
        },
      ]),
    /unknown rule/,
  );

  // HIGH-1: Reject oracle mismatch before emitting Lean
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...civilMod,
          conformanceVectors: [
            {
              vectorId: "ORACLE_MISMATCH_VEC",
              ruleId: "RULE-CIVIL-618",
              description: "deliberate oracle mismatch",
              facts: { agreedUseAndProfit: true, agreedRentPayment: true },
              expected: { epistemicTruth: "false" },
            },
          ],
        },
      ]),
    /oracle mismatch/,
  );

  // MEDIUM-1: Reject unknown slotId in vec.slotInputs
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...hlMod,
          conformanceVectors: [
            {
              vectorId: "BAD_SLOT_VEC",
              ruleId: "RULE-HL-6_3-1",
              description: "typo in slotId",
              facts: {},
              slotInputs: { "HL-SLOT-NON-EXISTENT": { kind: "proved", std: "highProbability" } },
            },
          ],
        },
      ]),
    /undeclared slot/,
  );

  // CRITICAL-1: Reject cross-type primitive coercion on epistemicInput / nullableInt / stringFact
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...civilMod,
          conformanceVectors: [
            {
              vectorId: "CROSS_TYPE_BOOL_VEC",
              ruleId: "RULE-CIVIL-618",
              description: "string passed to boolean fact",
              facts: { agreedUseAndProfit: "yes", agreedRentPayment: true },
            },
          ],
        },
      ]),
    /expects boolean\/EpistemicStatus/,
  );
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...hlMod,
          conformanceVectors: [
            {
              vectorId: "CROSS_TYPE_INT_VEC",
              ruleId: "RULE-HL-4-1",
              description: "boolean passed to numeric fact",
              facts: { contractTermMonths: true },
            },
          ],
        },
      ]),
    /expects numeric\/null\/EpistemicStatus/,
  );
  assert.throws(
    () =>
      projectConformanceToLean4([
        {
          ...decMod,
          conformanceVectors: [
            {
              vectorId: "CROSS_TYPE_STR_VEC",
              ruleId: "RULE-HL-DEC-10-11-2023",
              description: "number passed to string tableLookup fact",
              facts: { region: 123, depositWon: 50_000_000, hasOpposingPowerBeforeAuctionReg: true },
            },
          ],
        },
      ]),
    /expects string\/EpistemicStatus/,
  );
  assert.ok(art1.content.includes("theorem conformance_vector_count : allConformanceVectorIds.length = 31 := rfl"));
  assert.ok(art1.content.includes("theorem core_conformance_vector_count : allCoreConformanceVectorIds.length = 9 := rfl"));
});

test("5.10 v0.6 Round 1 Adversarial Hardening: strict Lean projector & Gate 2 AST invariants (CRITICAL-2..4, HIGH-2..5, MEDIUM-2)", () => {
  const basePkg = civilMod.pkg;

  // CRITICAL-2: Mixed fact-key primitive types rejected by BOTH Gate 2 and projectToLean4
  const mixedTypeRule = makeTestRule({
    id: "RULE-MIXED-KEY",
    preconditions: {
      op: "and",
      args: [
        { op: "fact", key: "k", label: "bool usage" },
        { op: "cmp", key: "k", comparator: ">=", value: 1, label: "int usage" },
      ],
    },
  });
  const mixedPkg: StatutePackage = { ...basePkg, rules: [mixedTypeRule] };
  assert.ok(
    lintStatutePackage(mixedPkg).some((d) => d.code === "INCOMPATIBLE_FACT_KEY_TYPES"),
    "Gate 2 MUST emit INCOMPATIBLE_FACT_KEY_TYPES",
  );
  assert.throws(() => projectToLean4(mixedPkg), /Input schema conflict/);

  // CRITICAL-3: divRatio and non-safe-integer constants rejected by projectToLean4
  const divRatioRule = makeTestRule({
    id: "RULE-DIV-RATIO",
    preconditions: {
      op: "cmpExpr",
      left: { op: "divRatio", numerator: { op: "const", value: 1 }, denominator: { op: "const", value: 2 } },
      comparator: ">=",
      right: { op: "const", value: 0 },
      label: "ratio",
    },
  });
  assert.throws(() => projectToLean4({ ...basePkg, rules: [divRatioRule] }), /divRatio/);

  const floatConstRule = makeTestRule({
    id: "RULE-FLOAT-CONST",
    preconditions: {
      op: "cmp",
      key: "x",
      comparator: "<=",
      value: 1.5,
      label: "float",
    },
  });
  assert.throws(() => projectToLean4({ ...basePkg, rules: [floatConstRule] }), /safe integers/);

  // CRITICAL-4: String & boolean relational cmp emit full 6-op CmpOp (.lt / .ge), never collapsed to !=
  const relCmpRule = makeTestRule({
    id: "RULE-REL-CMP",
    preconditions: {
      op: "and",
      args: [
        { op: "cmp", key: "grade", comparator: "<", value: "B", label: "str <" },
        { op: "cmp", key: "flag", comparator: ">=", value: false, label: "bool >=" },
      ],
    },
  });
  const relLean = projectToLean4({ ...basePkg, rules: [relCmpRule] }).artifact.content;
  assert.ok(relLean.includes('evalCmpStrEpistemic none .lt "B"'));
  assert.ok(relLean.includes("evalCmpBoolEpistemic none .ge false"));

  // HIGH-4 & MEDIUM-2: Gate 2 catches PARAM_CROSS_REFERENCE and INVALID_NULL_RELATIONAL_CMP
  const paramRefRule = makeTestRule({
    id: "RULE-PARAM-XREF",
    parameters: {
      a: { op: "const", value: 10 },
      b: { op: "param", key: "a", label: "cross ref" },
    },
    preconditions: {
      op: "cmp",
      key: "nullableAmt",
      comparator: "<",
      value: null,
      label: "invalid null rel cmp",
    },
  });
  const paramDiags = lintStatutePackage({ ...basePkg, rules: [paramRefRule] });
  assert.ok(paramDiags.some((d) => d.code === "PARAM_CROSS_REFERENCE"));
  assert.ok(paramDiags.some((d) => d.code === "INVALID_NULL_RELATIONAL_CMP"));

  // HIGH-5: Gate 2 catches non-string BiTemporalTableRow.matchKey
  const badTablePkg: StatutePackage = {
    ...decMod.pkg,
    tables: [
      {
        tableId: "BAD-TBL",
        title: "Non-string key table",
        temporalAnchorKey: "asOf",
        rows: [
          {
            sourceRecordId: decMod.pkg.sourceTexts[0]!.id,
            effectiveFrom: "2020-01-01",
            effectiveTo: null,
            matchKey: { tier: 1 },
            values: { cap: 100 },
          },
        ],
      },
    ],
  };
  assert.ok(lintStatutePackage(badTablePkg).some((d) => d.code === "INVALID_TABLE_MATCH_KEY"));
  assert.throws(() => projectToLean4(badTablePkg), /string BiTemporalTableRow\.matchKey/);

  // Round 2 LOW-1 & LOW-2: cyclic param in quantitativeOutputs & module-level Lean ident collision
  const cyclicQuantRule = makeTestRule({
    id: "RULE-CYCLIC-QUANT",
    parameters: {
      a: { op: "param", key: "b", label: "a->b" },
      b: { op: "param", key: "a", label: "b->a" },
    },
    quantitativeOutputs: {
      amt: { label: "금액", unit: "KRW", expr: { op: "param", key: "a", label: "a" } },
    },
  });
  assert.throws(() => projectToLean4({ ...basePkg, rules: [cyclicQuantRule] }), /Cyclic ValueExpr\.param/);

  const collidingRulesPkg: StatutePackage = {
    ...basePkg,
    rules: [makeTestRule({ id: "RULE-DUP-1" }), makeTestRule({ id: "RULE_DUP_1" })],
  };
  assert.throws(() => projectToLean4(collidingRulesPkg), /module identifier collision/);
});

test("5.11 v0.7 S1A: Decree Art. 10(3) AFT interval allocation closes v0.6 undecided-tenant & open-world premature-fixation bug", () => {
  const tl = createEventTimeline("2026-05-01", { earliestMortgageDate: "2024-03-01" });
  const entities: ReadonlyArray<LegalEntity> = [
    { entityId: "ENT-T1", kind: "naturalPerson", name: "임차인 A (확정)" },
    { entityId: "ENT-T2", kind: "naturalPerson", name: "임차인 B (확정)" },
    { entityId: "ENT-T3", kind: "naturalPerson", name: "임차인 C (미확정)" },
    { entityId: "ENT-COURT", kind: "stateOrgan", name: "집행법원" },
    { entityId: "PROP-HOUSE-1", kind: "property", name: "다가구주택 1" },
  ];

  // 1) Closed world: A (IN, 30M) + B (IN, 30M) + C (UNDECIDED: omitted hasOpposingPowerBeforeAuctionReg, 30M), house 100M (cap 50M)
  //    v0.6 BUG prematurely fixed A & B at 25,000,000!
  //    v0.7 S1A MUST emit status "INTERVAL_BOUNDED", A & B interval [16_666_666n, 25_000_000n], C (may) [0n, 16_666_666n]!
  const closedUndecided = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-B", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-C", roleBindings: { tenant: "ENT-T3", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });

  // Verify C is indeed EPISTEMICALLY_UNDECIDED (NOT falsely IN or OUT)
  assert.ok(closedUndecided.perRelationReports["REL-C"]!.undecidedRuleIds.includes("RULE-HL-DEC-10-11-2023"));
  const gcClosed = closedUndecided.globalConstraintResults.find((g) => g.constraintId === "HL-DEC-10-3-HALF-HOUSE-CAP")!;
  assert.equal(gcClosed.status, "INTERVAL_BOUNDED");
  assert.deepEqual(gcClosed.undecidedRelationIds, ["REL-C"]);
  assert.equal(gcClosed.mustAllocLoSum, 33_333_332n);
  assert.ok(gcClosed.mustAllocLoSum! <= 50_000_000n);

  for (const tid of ["ENT-T1", "ENT-T2"]) {
    const eff = closedUndecided.effectsByEntity[tid]!.find((e) => e.ruleId === "RULE-HL-DEC-10-11-2023")!;
    assert.equal(eff.computedValues.protectedAmountWon?.status, "unknown");
    assert.equal(eff.computedValues.protectedAmountWon?.value, null);
    assert.deepEqual(eff.computedValues.protectedAmountWon?.interval, { lo: 16_666_666n, hi: 25_000_000n });
  }
  const mayBoundC = gcClosed.intervalBounds!.find((b) => b.relationId === "REL-C")!;
  assert.equal(mayBoundC.membership, "may");
  assert.deepEqual(mayBoundC.allocation.val, { lo: 0n, hi: 16_666_666n });

  // 2) Open world (`objectScopeCompleteness: { "PROP-HOUSE-1": "open" }`):
  //    Even with only A & B known, unseen tenants may exist -> interval [0n, 25_000_000n]!
  const openWorldCase = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    objectScopeCompleteness: { "PROP-HOUSE-1": "open" },
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-B", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });
  const gcOpen = openWorldCase.globalConstraintResults.find((g) => g.constraintId === "HL-DEC-10-3-HALF-HOUSE-CAP")!;
  assert.equal(gcOpen.status, "INTERVAL_BOUNDED");
  assert.equal(gcOpen.openWorld, true);
  const effAOpen = openWorldCase.effectsByEntity["ENT-T1"]!.find((e) => e.ruleId === "RULE-HL-DEC-10-11-2023")!;
  assert.deepEqual(effAOpen.computedValues.protectedAmountWon?.interval, { lo: 0n, hi: 25_000_000n });

  // 3) Closed world non-binding cap: A(10M) + B(10M) + C_undecided(10M) = 30M <= 50M -> A & B remain EXACT 10,000,000 (`SATISFIED`)!
  const lowClaims = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 10_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-B", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 10_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-C", roleBindings: { tenant: "ENT-T3", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 10_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });
  const gcLow = lowClaims.globalConstraintResults.find((g) => g.constraintId === "HL-DEC-10-3-HALF-HOUSE-CAP")!;
  assert.equal(gcLow.status, "SATISFIED");
  assert.equal(lowClaims.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon?.status, "known");
  assert.equal(lowClaims.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon?.value, 10_000_000);

  // 4) `exclusivityMutex` under undecided (`may`) participant & open world -> `"INTERVAL_BOUNDED"` (never falsely `"SATISFIED"`)
  const mutexRule = {
    ...decMod.pkg.rules[0]!,
    id: "RULE-MUTEX-S1A",
    preconditions: { op: "fact" as const, key: "eligible", label: "적격" },
    exceptions: undefined,
    overrides: [],
    slots: [],
  };
  const mutexPkg: StatutePackage = {
    ...decMod.pkg,
    lawSlug: "syn_mutex_s1a",
    rules: [mutexRule],
    globalConstraints: [
      {
        kind: "exclusivityMutex",
        constraintId: "SYN-MUTEX-S1A",
        label: "단일 배타권",
        scopeObjectRole: "house",
        targetRuleIds: ["RULE-MUTEX-S1A"],
        maxActive: 1,
      },
    ],
  };
  const mutexUndecided = evaluateMultiRelationCase([mutexPkg], {
    entities,
    defaultTimeline: "2024-06-01",
    relations: [
      {
        binding: { relationId: "REL-M1", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: { eligible: true },
      },
      {
        binding: { relationId: "REL-M2", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-HOUSE-1" } },
        facts: {},
      },
    ],
  });
  const mRes = mutexUndecided.globalConstraintResults.find((g) => g.constraintId === "SYN-MUTEX-S1A")!;
  assert.equal(mRes.status, "INTERVAL_BOUNDED");
  assert.deepEqual(mRes.undecidedRelationIds, ["REL-M2"]);
});

test("5.12 v0.7 S1A Adversarial Round 1 Regressions (CRITICAL-2, HIGH-1..3, MEDIUM-1..3): modifiers on UNDECIDED, may unknown canErr, missing-scope sibling protection, & may-only cap hulls", () => {
  const tl = createEventTimeline("2026-05-01", { earliestMortgageDate: "2024-03-01" });
  const entities: ReadonlyArray<LegalEntity> = [
    { entityId: "ENT-T1", kind: "naturalPerson", name: "임차인 A" },
    { entityId: "ENT-T2", kind: "naturalPerson", name: "임차인 B" },
    { entityId: "ENT-T3", kind: "naturalPerson", name: "임차인 C" },
    { entityId: "ENT-COURT", kind: "stateOrgan", name: "집행법원" },
    { entityId: "PROP-H1", kind: "property", name: "주택 1" },
  ];
  const baseRule = decMod.pkg.rules[0]!;

  // CRITICAL-2: IN preActivation.parameterMods & postActivation.quantitativeMods MUST apply to UNDECIDED rules!
  const targetRule = {
    ...baseRule,
    id: "RULE-PARAM-TARGET",
    preconditions: { op: "fact" as const, key: "ok", label: "적격" },
    exceptions: undefined,
    overrides: [],
    slots: [],
    parameters: {
      baseCap: { op: "const" as const, value: 10_000_000, unit: "KRW" as const },
    },
    quantitativeOutputs: {
      protectedAmountWon: { label: "보호액", unit: "KRW" as const, expr: { op: "param" as const, key: "baseCap", label: "기본상한" } },
      halfHouseValueCapWon: { label: "1/2 상한", unit: "KRW" as const, expr: { op: "const" as const, value: 50_000_000, unit: "KRW" as const } },
    },
  };
  const raisePreModRule = {
    ...baseRule,
    id: "RULE-MOD-RAISE-PRE",
    preconditions: { op: "fact" as const, key: "modOn", label: "수정 활성" },
    exceptions: undefined,
    slots: [],
    parameters: undefined,
    quantitativeOutputs: undefined,
    overrides: [
      {
        targetRuleId: "RULE-PARAM-TARGET",
        reason: "lexSpecialis" as const,
        kind: "modify" as const,
        modification: {
          preActivation: {
            parameterMods: [{ outputKey: "baseCap", strategy: "replace" as const, constantValue: 90_000_000 }],
          },
        },
      },
    ],
  };
  const crit2Pkg: StatutePackage = {
    ...decMod.pkg,
    lawSlug: "syn_crit2",
    rules: [targetRule, raisePreModRule],
    globalConstraints: [
      {
        kind: "proRataAggregateCap",
        constraintId: "CRIT2-CAP",
        label: "수정규범 반영 상한",
        scopeObjectRole: "house",
        targetRuleIds: ["RULE-PARAM-TARGET"],
        amountOutputKey: "protectedAmountWon",
        capOutputKey: "halfHouseValueCapWon",
        rounding: "floor",
      },
    ],
  };
  const crit2Rep = evaluateMultiRelationCase([crit2Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { ok: true, modOn: false },
      },
      {
        binding: { relationId: "REL-C", roleBindings: { tenant: "ENT-T3", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { modOn: true }, // ok omitted -> UNDECIDED, but IN preActivation raises its claim to 90M!
      },
    ],
  });
  const crit2Gc = crit2Rep.globalConstraintResults.find((g) => g.constraintId === "CRIT2-CAP")!;
  assert.equal(crit2Gc.status, "INTERVAL_BOUNDED", "CRITICAL-2: MUST NOT prematurely fix at 10M when UNDECIDED rule has 90M pre-mod!");
  const effACrit2 = crit2Rep.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon!;
  assert.equal(effACrit2.status, "unknown");
  assert.deepEqual(effACrit2.interval, { lo: 5_000_000n, hi: 10_000_000n });

  // CRITICAL-2b: UNDECIDED modifier targeting an IN rule MUST widen its output instead of prematurely fixing!
  const crit2UndMod = evaluateMultiRelationCase([crit2Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { ok: true }, // modOn omitted -> modifier is UNDECIDED!
      },
    ],
  });
  const effAUndMod = crit2UndMod.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon!;
  assert.equal(effAUndMod.status, "unknown");
  assert.equal(effAUndMod.canErr, true);
  assert.deepEqual(effAUndMod.interval, { lo: 0n, hi: 50_000_000n });

  // HIGH-1 & HIGH-3: `may` participant with unknown claim sets `canErr = true` & preserves `possibleErrors` on ComputedValueResult
  const high1Rep = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 10_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-C", roleBindings: { tenant: "ENT-T3", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        // `hasOpposingPowerBeforeAuctionReg` AND `region` omitted -> `may` with unknown claim
        facts: { subsequentToLeaseholdRegOrder: false, depositWon: 10_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });
  const h1Gc = high1Rep.globalConstraintResults.find((g) => g.constraintId === "HL-DEC-10-3-HALF-HOUSE-CAP")!;
  assert.equal(h1Gc.status, "INTERVAL_BOUNDED");
  assert.equal(h1Gc.intervalBounds![0]!.allocation.canErr, true, "HIGH-1: unknown may claim MUST set canErr = true for precision monotonicity");
  const effAH1 = high1Rep.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon!;
  assert.equal(effAH1.canErr, true, "HIGH-3: ComputedValueResult MUST preserve canErr");
  assert.ok((effAH1.possibleErrors?.length ?? 0) > 0, "HIGH-3: ComputedValueResult MUST preserve possibleErrors");

  // HIGH-2: Missing `objectBindings[house]` on an UNDECIDED (`may`) participant MUST prevent premature fixation on sibling `PROP-H1`!
  const high2Rep = evaluateMultiRelationCase([decMod.pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-B", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
      {
        binding: { relationId: "REL-C-NOSCOPE", roleBindings: { tenant: "ENT-T3", auctionCourt: "ENT-COURT" } }, // missing house binding!
        facts: { subsequentToLeaseholdRegOrder: false, region: "seoul", depositWon: 30_000_000, houseValueWon: 100_000_000 },
      },
    ],
  });
  const h2H1 = high2Rep.globalConstraintResults.find((g) => g.objectId === "PROP-H1")!;
  assert.equal(h2H1.status, "INTERVAL_BOUNDED", "HIGH-2: sibling bucket MUST NOT prematurely fix when a missing-scope participant exists");
  assert.equal(h2H1.openWorld, true);
  assert.deepEqual(high2Rep.effectsByEntity["ENT-T1"]![0]!.computedValues.protectedAmountWon?.interval, { lo: 0n, hi: 25_000_000n });

  // MEDIUM-1 & MEDIUM-2: `may`-only `min` cap hull ignores `definitelyErr` sibling for `hi` (stays 50, not +∞) and `may`-only failing cap returns `mayErr(0n)`
  const m1Rule = {
    ...targetRule,
    id: "RULE-M1",
    parameters: undefined,
    quantitativeOutputs: {
      amt: { label: "금액", unit: "KRW" as const, expr: { op: "factNum" as const, key: "amt", unit: "KRW" as const, label: "금액" } },
      cap: { label: "상한", unit: "KRW" as const, expr: { op: "factNum" as const, key: "cap", unit: "KRW" as const, label: "상한" } },
    },
  };
  const m1Pkg: StatutePackage = {
    ...decMod.pkg,
    lawSlug: "syn_m1_m2",
    rules: [m1Rule],
    globalConstraints: [
      {
        kind: "proRataAggregateCap",
        constraintId: "M1-MIN-CAP",
        label: "may-only min cap",
        scopeObjectRole: "house",
        targetRuleIds: ["RULE-M1"],
        amountOutputKey: "amt",
        capOutputKey: "cap",
        capAggregation: "min",
        rounding: "floor",
      },
    ],
  };
  const m1Rep = evaluateMultiRelationCase([m1Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-M1", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { amt: 100, cap: 50 }, // ok omitted -> may
      },
      {
        binding: { relationId: "REL-M2", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { amt: 100, cap: -10 }, // ok omitted -> may with negative cap
      },
    ],
  });
  const m1Gc = m1Rep.globalConstraintResults.find((g) => g.constraintId === "M1-MIN-CAP")!;
  assert.equal(m1Gc.status, "INTERVAL_BOUNDED");
  assert.deepEqual(m1Gc.intervalBounds![0]!.allocation.val, { lo: 0n, hi: 50n }, "MEDIUM-1: valid cap 50 MUST bound allocHi to 50 (not 100)");
  assert.equal(m1Gc.intervalBounds![0]!.allocation.canErr, true);
  assert.ok((m1Gc.possibleErrors?.length ?? 0) > 0);

  // MEDIUM-2: single `may` with negative cap still admits P = ∅ -> `mayErr([0n, 0n])`, NOT `definitelyErr` (`val: null`)
  const m2Rep = evaluateMultiRelationCase([m1Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-M-ONLY", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { amt: 100, cap: -10 },
      },
    ],
  });
  const m2Gc = m2Rep.globalConstraintResults.find((g) => g.constraintId === "M1-MIN-CAP")!;
  assert.deepEqual(m2Gc.intervalBounds![0]!.allocation.val, { lo: 0n, hi: 0n }, "MEDIUM-2: P = ∅ yields 0n");
  assert.equal(m2Gc.intervalBounds![0]!.allocation.canErr, true);
});

test("5.13 v0.7 S1A Adversarial Round 2 Regressions (HIGH-1..3, LOW-1): transitive param mods, signed TOP, must-interval/unknown continuity, and unbounded-below caps", () => {
  const tl = createEventTimeline("2026-05-01", { earliestMortgageDate: "2024-03-01" });
  const entities: ReadonlyArray<LegalEntity> = [
    { entityId: "ENT-T1", kind: "naturalPerson", name: "임차인 A" },
    { entityId: "ENT-T2", kind: "naturalPerson", name: "임차인 B" },
    { entityId: "ENT-COURT", kind: "stateOrgan", name: "집행법원" },
    { entityId: "PROP-H1", kind: "property", name: "주택 1" },
  ];
  const baseRule = decMod.pkg.rules[0]!;

  // HIGH-1a (PROBE2a): Transitive param read inside IN postActivation.quantitativeMods + HIGH-1b (PROBE2b): signed negative output widens to APPROX_INT_TOP
  const p2Tgt = {
    ...baseRule,
    id: "RULE-P2-TGT",
    preconditions: { op: "fact" as const, key: "ok", label: "ok" },
    exceptions: undefined,
    overrides: [],
    slots: [],
    parameters: { rate: { op: "const" as const, value: 10, unit: "KRW" as const } },
    quantitativeOutputs: {
      amt: { label: "금액", unit: "KRW" as const, expr: { op: "const" as const, value: 100, unit: "KRW" as const } },
      subAmt: { label: "차액", unit: "KRW" as const, expr: { op: "const" as const, value: 50, unit: "KRW" as const } },
    },
  };
  const p2In = {
    ...baseRule,
    id: "RULE-P2-IN",
    preconditions: { op: "fact" as const, key: "inMod", label: "inMod" },
    exceptions: undefined,
    slots: [],
    parameters: undefined,
    quantitativeOutputs: undefined,
    overrides: [
      {
        targetRuleId: "RULE-P2-TGT",
        reason: "lexSpecialis" as const,
        kind: "modify" as const,
        modification: {
          postActivation: {
            quantitativeMods: [{ outputKey: "amt", strategy: "replace" as const, expr: { op: "param" as const, key: "rate", label: "요율" } }],
          },
        },
      },
    ],
  };
  const p2Und = {
    ...baseRule,
    id: "RULE-P2-UND",
    preconditions: { op: "fact" as const, key: "undMod", label: "undMod" },
    exceptions: undefined,
    slots: [],
    parameters: undefined,
    quantitativeOutputs: undefined,
    overrides: [
      {
        targetRuleId: "RULE-P2-TGT",
        reason: "lexSpecialis" as const,
        kind: "modify" as const,
        modification: {
          preActivation: {
            parameterMods: [{ outputKey: "rate", strategy: "replace" as const, constantValue: 999 }],
          },
          postActivation: {
            quantitativeMods: [{ outputKey: "subAmt", strategy: "replace" as const, constantValue: -100 }],
          },
        },
      },
    ],
  };
  const p2Pkg: StatutePackage = { ...decMod.pkg, lawSlug: "syn_p2", rules: [p2Tgt, p2In, p2Und], globalConstraints: [] };
  const p2Rep = evaluateMultiRelationCase([p2Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "R1", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { ok: true, inMod: true }, // undMod omitted -> UNDECIDED!
      },
    ],
  });
  const p2Eff = p2Rep.effectsByEntity["ENT-T1"]![0]!;
  assert.equal(p2Eff.computedValues.amt?.status, "unknown", "HIGH-1a: transitive param read in IN post-mod MUST widen amt");
  assert.deepEqual(p2Eff.computedValues.amt?.interval, { lo: null, hi: null });
  assert.equal(p2Eff.computedValues.subAmt?.status, "unknown");
  assert.deepEqual(p2Eff.computedValues.subAmt?.interval, { lo: null, hi: null }, "HIGH-1b: signed outputs MUST widen to APPROX_INT_TOP (lo: null)");

  // HIGH-2 (PROBE1 & PROBE1B): Refining `may` -> `must` with unknown claim or interval cap MUST stay `INTERVAL_BOUNDED` & preserve `interval` + `canErr`!
  const p1Rule = {
    ...baseRule,
    id: "RULE-P1",
    preconditions: { op: "fact" as const, key: "ok", label: "ok" },
    exceptions: undefined,
    overrides: [],
    slots: [],
    parameters: undefined,
    quantitativeOutputs: {
      amt: { label: "청구", unit: "KRW" as const, expr: { op: "factNum" as const, key: "amt", unit: "KRW" as const, label: "청구" } },
      cap: { label: "상한", unit: "KRW" as const, expr: { op: "factNum" as const, key: "cap", unit: "KRW" as const, label: "상한" } },
    },
  };
  const p1Pkg: StatutePackage = {
    ...decMod.pkg,
    lawSlug: "syn_p1",
    rules: [p1Rule],
    globalConstraints: [
      {
        kind: "proRataAggregateCap",
        constraintId: "P1-CAP",
        label: "must unknown continuity",
        scopeObjectRole: "house",
        targetRuleIds: ["RULE-P1"],
        amountOutputKey: "amt",
        capOutputKey: "cap",
        rounding: "floor",
      },
    ],
  };
  const p1Rep = evaluateMultiRelationCase([p1Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-B", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { ok: true, amt: 30_000_000, cap: 50_000_000 },
      },
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { ok: true, cap: 50_000_000 }, // must with unknown amt!
      },
    ],
  });
  const p1Gc = p1Rep.globalConstraintResults.find((g) => g.constraintId === "P1-CAP")!;
  assert.equal(p1Gc.status, "INTERVAL_BOUNDED", "HIGH-2: must unknown claim MUST keep INTERVAL_BOUNDED");
  const effBP1 = p1Rep.effectsByEntity["ENT-T1"]![0]!.computedValues.amt!;
  assert.deepEqual(effBP1.interval, { lo: 0n, hi: 30_000_000n });
  assert.equal(effBP1.canErr, true);

  // HIGH-3 (PROBE3 & PROBE3B): Unbounded-below `may` cap (`lo: null`, e.g. from undecided cap modifier) under `min` MUST NOT be skipped!
  const p3CapMod = {
    ...baseRule,
    id: "RULE-P3-CAPMOD",
    preconditions: { op: "fact" as const, key: "capModOn", label: "capModOn" },
    exceptions: undefined,
    slots: [],
    parameters: undefined,
    quantitativeOutputs: undefined,
    overrides: [
      {
        targetRuleId: "RULE-P1",
        reason: "lexSpecialis" as const,
        kind: "modify" as const,
        modification: {
          postActivation: {
            quantitativeMods: [{ outputKey: "cap", strategy: "replace" as const, constantValue: 0 }],
          },
        },
      },
    ],
  };
  const p3Pkg: StatutePackage = {
    ...p1Pkg,
    lawSlug: "syn_p3",
    rules: [p1Rule, p3CapMod],
    globalConstraints: [
      {
        kind: "proRataAggregateCap",
        constraintId: "P3-MIN",
        label: "unbounded-below may cap",
        scopeObjectRole: "house",
        targetRuleIds: ["RULE-P1"],
        amountOutputKey: "amt",
        capOutputKey: "cap",
        capAggregation: "min",
        rounding: "floor",
      },
    ],
  };
  const p3Rep = evaluateMultiRelationCase([p3Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-MUST", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { ok: true, capModOn: false, amt: 30, cap: 50 },
      },
      {
        binding: { relationId: "REL-MAY", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { amt: 0, cap: 40 }, // ok omitted (may) AND capModOn omitted (cap widened to APPROX_INT_TOP {lo:null,hi:null})!
      },
    ],
  });
  const p3Gc = p3Rep.globalConstraintResults.find((g) => g.constraintId === "P3-MIN")!;
  assert.equal(p3Gc.status, "INTERVAL_BOUNDED", "HIGH-3: unbounded-below may cap under min MUST NOT return SATISFIED");
  const effMustP3 = p3Rep.effectsByEntity["ENT-T1"]![0]!.computedValues.amt!;
  assert.deepEqual(effMustP3.interval, { lo: 0n, hi: 30n });
  assert.equal(effMustP3.canErr, true);

  // Round 3 HIGH: non-exact capInterval [40n, 50n] with exact must allocation (30 <= 40) MUST NOT crash BigInt(undefined)!
  const r3NonExactCap = evaluateMultiRelationCase([p3Pkg], {
    entities,
    defaultTimeline: tl,
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { tenant: "ENT-T1", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { ok: true, capModOn: false, amt: 30, cap: 50 },
      },
      {
        binding: { relationId: "REL-B", roleBindings: { tenant: "ENT-T2", auctionCourt: "ENT-COURT" }, objectBindings: { house: "PROP-H1" } },
        facts: { capModOn: false, amt: 5, cap: 40 }, // ok omitted (may), cap=40 -> capInterval = [40n, 50n], must alloc exact 30!
      },
    ],
  });
  const r3Gc = r3NonExactCap.globalConstraintResults.find((g) => g.constraintId === "P3-MIN")!;
  assert.equal(r3Gc.status, "INTERVAL_BOUNDED");
  assert.equal(r3NonExactCap.effectsByEntity["ENT-T1"]![0]!.computedValues.amt?.status, "known");
  assert.equal(r3NonExactCap.effectsByEntity["ENT-T1"]![0]!.computedValues.amt?.value, 30);
});

test("5.14 v0.7 S1B: Typed Judgment plug-in (Civil Code Art. 621 zero-kernel-edit), dual Art. 3-3(5) conclusions, Art. 3-3(6) rebuts & rank discipline", () => {
  const opposingKey = institutionalFactKey("opposing_power", ["tenant", "house"]);
  const opposingCk = canonicalJudgmentKey(opposingKey);
  const priorityQualKey = institutionalFactKey("priority_repayment_qualification", ["tenant", "house"]);
  const priorityQualCk = canonicalJudgmentKey(priorityQualKey);
  const superPriorityKey = institutionalFactKey("super_priority_eligible", ["tenant", "house"]);
  const superPriorityCk = canonicalJudgmentKey(superPriorityKey);

  // 1) Civil Code Art. 621 lease registration fixture plugs into Housing Lease Art. 3(4) & 3-2(2) with ZERO edits!
  const civil621Rule = makeTestRule({
    id: "RULE-CIVIL-621-OPPOSING",
    title: "민법 제621조 임대차 등기에 의한 대항력 취득",
    rank: "statute",
    normCategory: "constitutive",
    preconditions: { op: "fact", key: "leaseRegisteredUnderCivil621", label: "민법 제621조 임대차 등기 완료" },
    effect: {
      kind: "immunity",
      holder: "tenant",
      counterparty: "thirdParty",
      protectedStatus: actionTerm("civil621_opposing_power", "do", {
        verb: "assert_opposing_power",
        object: "registered_lease",
        label: "등기 임차권 대항력",
      }),
    },
    conclusions: [opposingKey],
  });
  const civil621Pkg: StatutePackage = {
    lawSlug: "syn_civil_621",
    statuteId: "KR-CIVIL-621-SYN",
    title: "민법 제621조 픽스처",
    regime: "civilFlexible",
    sourceTexts: [],
    rules: [civil621Rule],
  };

  const plugInRep = evaluateLegalSystem(
    [hlMod.pkg, civil621Pkg],
    "2026-06-01",
    {
      housingDelivered: false,
      residentRegistrationFiled: false,
      leaseholdRegistrationCompleted: false,
      leaseRegisteredUnderCivil621: true,
      ownershipTransferred: true,
      hasFixedDate: true,
      auctionOrPublicSale: true,
    },
  );
  assert.equal(plugInRep.results.find((r) => r.ruleId === "RULE-HL-3-1")!.finalEffective, false);
  assert.equal(plugInRep.results.find((r) => r.ruleId === "RULE-CIVIL-621-OPPOSING")!.finalEffective, true);
  assert.equal(plugInRep.results.find((r) => r.ruleId === "RULE-HL-3-4")!.finalEffective, true);
  assert.equal(plugInRep.results.find((r) => r.ruleId === "RULE-HL-3_2-2")!.finalEffective, true);
  const opState = plugInRep.judgments!.get(opposingCk)!;
  assert.equal(judgmentValuePresence(opState.epistemic).val, "true");
  assert.equal(judgmentValuePresence(opState.adjudicative).val, "true");
  assert.equal(judgmentValuePresence(opState.pleadingClosure).val, "true");
  assert.ok(opState.derivations.some((d) => d.derivingRuleId === "RULE-CIVIL-621-OPPOSING" && d.defeatStatus === "active"));

  // 2) Multi-path preservation under `exclude`: excluding RULE-HL-3-1 preserves `opposing_power` via Civil Code Art. 621!
  const excluderRule = makeTestRule({
    id: "RULE-SYN-EXCLUDE-HL-3-1",
    overrides: [{ targetRuleId: "RULE-HL-3-1", reason: "lexSpecialis", kind: "exclude" }],
    preconditions: { op: "fact", key: "excludeArt3", label: "제3조 제1항 적용 배제" },
  });
  const tlNextDay = createEventTimeline("2026-06-02", {
    housingDeliveryDate: "2026-06-01",
    residentRegistrationDate: "2026-06-01",
  });
  const multiPathRep = evaluateLegalSystem(
    [hlMod.pkg, { ...civil621Pkg, rules: [civil621Rule, excluderRule] }],
    tlNextDay,
    {
      housingDelivered: true,
      residentRegistrationFiled: true,
      leaseRegisteredUnderCivil621: true,
      excludeArt3: true,
      ownershipTransferred: true,
    },
  );
  assert.equal(multiPathRep.results.find((r) => r.ruleId === "RULE-HL-3-1")!.overrideStatus, "OVERRIDDEN");
  assert.equal(multiPathRep.results.find((r) => r.ruleId === "RULE-HL-3-4")!.finalEffective, true);
  const mpOp = multiPathRep.judgments!.get(opposingCk)!;
  assert.equal(judgmentValuePresence(mpOp.epistemic).val, "true");
  assert.ok(mpOp.derivations.some((d) => d.derivingRuleId === "RULE-HL-3-1" && d.defeatStatus === "excluded"));
  assert.ok(mpOp.derivations.some((d) => d.derivingRuleId === "RULE-CIVIL-621-OPPOSING" && d.defeatStatus === "active"));

  // 3) Dual Art. 3-3(5) conclusions (`opposing_power` + `priority_repayment_qualification`) & `effectiveFrom` ApproxDate hull
  const regAcquireRep = evaluateLegalSystem([hlMod.pkg], "2026-06-05", {
    leaseholdRegistrationCompleted: true,
    isPriorRegisteredTenant: false,
    subsequentToLeaseholdRegOrder: false,
    ownershipTransferred: true,
  });
  assert.equal(judgmentValuePresence(regAcquireRep.judgments!.get(opposingCk)!.epistemic).val, "true");
  assert.equal(judgmentValuePresence(regAcquireRep.judgments!.get(priorityQualCk)!.epistemic).val, "true");
  assert.equal(regAcquireRep.results.find((r) => r.ruleId === "RULE-HL-3-4")!.finalEffective, true);

  const effDateRep = evaluateLegalSystem([hlMod.pkg], tlNextDay, {
    housingDelivered: true,
    residentRegistrationFiled: true,
  });
  assert.deepEqual(effDateRep.judgments!.get(opposingCk)!.effectiveFrom, {
    earliest: "2026-06-02",
    latest: "2026-06-02",
  });

  // 4) `RULE-HL-3_3-6` rebuts `super_priority_eligible` across a brand-new `DEC-2026` with ZERO duplicated `exceptions`!
  const dec2026NoExceptions = makeTestRule({
    id: "RULE-HL-DEC-10-11-2026",
    title: "가상 2026 시행령 최우선변제 (예외 중복 없음)",
    rank: "presidentialDecree",
    preconditions: { op: "fact", key: "smallTenantQualified", label: "소액임차인 기준 충족" },
    conclusions: [superPriorityKey],
  });
  const dec2026Pkg: StatutePackage = {
    lawSlug: "syn_dec_2026",
    statuteId: "KR-DEC-2026-SYN",
    title: "가상 2026 시행령",
    regime: "protectiveTeleological",
    sourceTexts: [],
    rules: [dec2026NoExceptions],
  };
  const rebutRep = evaluateLegalSystem([hlMod.pkg, dec2026Pkg], "2026-06-01", {
    leaseholdRegistrationCompleted: true,
    subsequentToLeaseholdRegOrder: true,
    hasOpposingPowerBeforeAuctionReg: true,
    withinDecreeSmallTenantThreshold: true,
    smallTenantQualified: true,
  });
  const spState = rebutRep.judgments!.get(superPriorityCk)!;
  assert.equal(judgmentValuePresence(spState.epistemic).val, "false");
  assert.equal(judgmentValuePresence(spState.adjudicative).val, "false");
  assert.equal(judgmentValuePresence(spState.pleadingClosure).val, "false");
  assert.ok(spState.rebuttedBy.includes("RULE-HL-3_3-6"));
  assert.ok(spState.derivations.some((d) => d.derivingRuleId === "RULE-HL-DEC-10-11-2026" && d.defeatStatus === "rebutted"));

  // 5) Rank discipline: a lower-rank `localOrdinance` rebutter CANNOT defeat a `statute` producer!
  const ordRebutter = makeTestRule({
    id: "RULE-ORD-REBUT-OP",
    rank: "localOrdinance",
    preconditions: { op: "fact", key: "ordActive", label: "조례 발동" },
    rebuts: [opposingKey],
  });
  const rankRep = evaluateLegalSystem(
    [civil621Pkg, { ...dec2026Pkg, rules: [ordRebutter] }],
    "2026-06-01",
    { leaseRegisteredUnderCivil621: true, ordActive: true },
  );
  assert.equal(judgmentValuePresence(rankRep.judgments!.get(opposingCk)!.pleadingClosure).val, "true");
});

test("5.15 v0.7 S1B: Epistemic Laundering blocked (L1 ⊑ L2 ⊑ L3), stipulatedJudgments canonical guard, lossless DerivationRef authority, MutatisMutandis & Gate 2 lints", () => {
  const jKey = institutionalFactKey("claim_prerequisite", ["tenant"]);
  const jCk = canonicalJudgmentKey(jKey);

  // 1) Epistemic Laundering check: L1 (unknown) ⊑ L2 (true via explicit unproven) ⊑ L3 (true via omitted exception)
  const producer = makeTestRule({
    id: "RULE-EL-PROD",
    preconditions: { op: "fact", key: "baseFact", label: "기초사실" },
    exceptions: {
      op: "fact",
      key: "excFact",
      burdenOfProof: { bearer: "landlord", role: "impeditive", standard: "highProbability", legalBasis: "test" },
      label: "상대방 항변 사실",
    },
    conclusions: [jKey],
  });
  const consumer = makeTestRule({
    id: "RULE-EL-CONS",
    preconditions: { op: "judgment", key: jKey, label: "선행 명제 성립" },
  });
  const elPkg: StatutePackage = {
    lawSlug: "syn_el",
    statuteId: "KR-EL-SYN",
    title: "Epistemic Laundering 테스트",
    regime: "civilFlexible",
    sourceTexts: [],
    rules: [producer, consumer],
  };

  // Case A: explicit unproven on opponent's exception -> L1 MUST stay unknown (NO laundering!), L2 & L3 become true
  const repUnproven = evaluatePackageDetailed(elPkg, "2026-06-01", {
    baseFact: true,
    excFact: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
  });
  const jStateA = repUnproven.judgments!.get(jCk)!;
  assert.equal(judgmentValuePresence(jStateA.epistemic).val, "unknown", "L1 MUST NOT launder L2 burden resolution");
  assert.equal(judgmentValuePresence(jStateA.adjudicative).val, "true");
  assert.equal(judgmentValuePresence(jStateA.pleadingClosure).val, "true");
  const consA = repUnproven.results.find((r) => r.ruleId === "RULE-EL-CONS")!;
  assert.equal(consA.epistemicTruth, "unknown", "Downstream rule L1 MUST stay unknown");
  assert.equal(consA.adjudicativeTruth, "true");

  // Case B: omitted exception -> L1 unknown, L2 unknown, L3 pleadingClosure true!
  const repOmitted = evaluatePackageDetailed(elPkg, "2026-06-01", { baseFact: true });
  const jStateB = repOmitted.judgments!.get(jCk)!;
  assert.equal(judgmentValuePresence(jStateB.epistemic).val, "unknown");
  assert.equal(judgmentValuePresence(jStateB.adjudicative).val, "unknown");
  assert.equal(judgmentValuePresence(jStateB.pleadingClosure).val, "true");

  // 2) `stipulatedJudgments` + `canonicalGuardKeys` bypass prevention
  const opposingKey = institutionalFactKey("opposing_power", ["tenant", "house"]);
  const stipAllowed = evaluateLegalSystem(
    [hlMod.pkg],
    "2026-06-01",
    { ownershipTransferred: true },
    {},
    {
      stipulatedJudgments: [
        {
          key: opposingKey,
          value: "true",
          canonicalGuardKeys: ["housingDeliveryDate", "residentRegistrationDate"],
        },
      ],
    },
  );
  assert.equal(stipAllowed.results.find((r) => r.ruleId === "RULE-HL-3-4")!.finalEffective, true);
  assert.equal(stipAllowed.judgments!.get(canonicalJudgmentKey(opposingKey))!.stipulated, true);

  const stipBlocked = evaluateLegalSystem(
    [hlMod.pkg],
    createEventTimeline("2026-06-01", { housingDeliveryDate: "2026-06-01", residentRegistrationDate: "2026-06-01" }),
    { housingDelivered: true, residentRegistrationFiled: true, ownershipTransferred: true },
    {},
    {
      stipulatedJudgments: [
        {
          key: opposingKey,
          value: "true",
          canonicalGuardKeys: ["housingDeliveryDate", "residentRegistrationDate"],
        },
      ],
    },
  );
  // Same-day delivery/registration -> nextDayZeroHour NOT reached, and canonicalGuardKeys BLOCKED the coarse stipulation!
  assert.equal(stipBlocked.results.find((r) => r.ruleId === "RULE-HL-3-4")!.finalEffective, false);
  assert.ok(stipBlocked.inputContradictions.some((w) => w.constraintId.startsWith("STIPULATION_CANONICAL_GUARD:")));

  // 3) Lossless `DerivationRef[]` preserves pure statutoryText path alongside experimentalHeuristic path
  const heurSlot = {
    slotId: "SYN_HEUR_SLOT",
    label: "임시 평가 슬롯",
    sourceRecordId: "TEST-SRC-1",
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
    proofStandard: "highProbability" as const,
  };
  const purePath = makeTestRule({
    id: "RULE-PURE-PATH",
    preconditions: { op: "fact", key: "pureOk", label: "순수 성문 요건" },
    conclusions: [jKey],
  });
  const heurPath = makeTestRule({
    id: "RULE-HEUR-PATH",
    slots: [heurSlot],
    preconditions: { op: "slot", slotId: heurSlot.slotId, label: heurSlot.label },
    conclusions: [jKey],
  });
  const dualPathPkg: StatutePackage = { ...elPkg, rules: [purePath, heurPath] };
  const fakePlugin: InterpretivePlugin = {
    pluginId: "syn-heur-plugin",
    name: "Test Heuristic Plugin",
    version: "1.0.0",
    targetLawSlug: "syn_el",
    overlays: [],
    resolveSlot: (slot) =>
      slot.slotId === heurSlot.slotId
        ? {
            slotId: slot.slotId,
            resolvedStatus: { kind: "proved", std: "highProbability" },
            sourceTier: "pluginInternal",
            factorAuthority: "experimentalHeuristic",
            aggregationAuthority: "experimentalHeuristic",
            effectiveAuthority: "experimentalHeuristic",
            aggregationMethod: "countScorecard",
            citations: ["test"],
            rationale: "experimental",
          }
        : null,
  };
  const plugRep = evaluatePackageWithPlugin(
    dualPathPkg,
    "2026-06-01",
    { pureOk: true },
    fakePlugin,
    {},
    { executionMode: "exploratory" },
  );
  const dualState = plugRep.judgments!.get(jCk)!;
  assert.equal(
    dualState.derivations.find((d) => d.derivingRuleId === "RULE-PURE-PATH")!.authorityCeiling,
    "statutoryText",
  );
  assert.equal(
    dualState.derivations.find((d) => d.derivingRuleId === "RULE-HEUR-PATH")!.authorityCeiling,
    "experimentalHeuristic",
  );

  // 4) `MutatisMutandisExpander` substitutes `op: "judgment"`, `conclusions`, and `rebuts`
  const mmTarget = makeTestRule({
    id: "RULE-MM-TARGET",
    preconditions: {
      op: "judgment",
      key: institutionalFactKey("original_status", ["tenant", "house"]),
      label: "원래 지위",
    },
    conclusions: [institutionalFactKey("original_effect", ["tenant"])],
    rebuts: [institutionalFactKey("original_bar", ["tenant"])],
  });
  const mmInvoker = makeTestRule({
    id: "RULE-MM-INVOKER",
    mutatisMutandis: {
      targetRuleId: "RULE-MM-TARGET",
      derivedRuleId: "RULE-MM-DERIVED",
      termSubstitutions: [{ from: "tenant", to: "subtenant" }],
      factKeySubstitutions: [
        { from: "original_status", to: "sublease_status" },
        { from: "original_effect", to: "sublease_effect" },
        { from: "original_bar", to: "sublease_bar" },
      ],
      excludedClauses: [],
    },
  });
  const mmExp = expandMutatisMutandis({ ...elPkg, rules: [mmTarget, mmInvoker] });
  const derived = mmExp.derivedRules.find((r) => r.id === "RULE-MM-DERIVED")!;
  assert.equal(derived.preconditions.op, "judgment");
  assert.equal(
    canonicalJudgmentKey(derived.preconditions.key),
    "institutionalFact:sublease_status(subtenant,house)",
  );
  const derivedConcl0 = derived.conclusions![0]!;
  assert.equal(derivedConcl0.kind, "institutionalFact");
  assert.equal(canonicalJudgmentKey(derivedConcl0), "institutionalFact:sublease_effect(subtenant)");
  assert.equal(canonicalJudgmentKey(derived.rebuts![0]!), "institutionalFact:sublease_bar(subtenant)");

  // 5) Gate 2 lints (`NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR`, `SELF_REBUTTING_JUDGMENT_CYCLE`) + WFS defense-in-depth
  const badValExprRule = makeTestRule({
    id: "RULE-BAD-J-VAL",
    preconditions: {
      op: "cmpExpr",
      left: {
        op: "if",
        condition: { op: "judgment", key: jKey, label: "불법 중첩 명제" },
        thenExpr: { op: "const", value: 1 },
        elseExpr: { op: "const", value: 0 },
      },
      comparator: ">=",
      right: { op: "const", value: 1 },
      label: "비단조 수식",
    },
  });
  const selfRebutRule = makeTestRule({
    id: "RULE-SELF-REBUT",
    preconditions: { op: "judgment", key: jKey, label: "자가 반박 전제" },
    rebuts: [jKey],
  });
  const lintDiags = lintStatutePackage({ ...elPkg, rules: [badValExprRule, selfRebutRule] });
  assert.ok(lintDiags.some((d) => d.code === "NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR" && d.ruleId === "RULE-BAD-J-VAL"));
  assert.ok(lintDiags.some((d) => d.code === "SELF_REBUTTING_JUDGMENT_CYCLE" && d.ruleId === "RULE-SELF-REBUT"));
  assert.throws(
    () =>
      solveWellFoundedPackage(
        [
          {
            rule: badValExprRule,
            rawFacts: {},
            rawSlotInputs: {},
            proponentActor: "tenant",
            slotsById: new Map(),
            burdenAssignment: {},
          },
        ],
        {},
      ),
    /NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR/,
  );

  // 6) `measure` (`capMin`) and `actValidity` JudgmentValues
  const capKey = measureKey("rent_cap", ["lease"], "KRW", "capMin");
  const actKey = actValidityKey("clause_X");
  const m1 = makeTestRule({
    id: "RULE-M1",
    preconditions: { op: "fact", key: "go", label: "go" },
    conclusions: [
      { kind: "measure", measureId: "rent_cap", args: ["lease"], unit: "KRW", aggregation: "capMin", expr: { op: "const", value: 50_000 } },
      { kind: "actValidity", targetAct: "clause_X", validity: { kind: "valid" } },
    ],
  });
  const m2 = makeTestRule({
    id: "RULE-M2",
    preconditions: { op: "fact", key: "go", label: "go" },
    conclusions: [
      { kind: "measure", measureId: "rent_cap", args: ["lease"], unit: "KRW", aggregation: "capMin", expr: { op: "const", value: 30_000 } },
      { kind: "actValidity", targetAct: "clause_X", validity: { kind: "void", reason: "강행법규 위반" } },
    ],
  });
  const maRep = evaluatePackageDetailed({ ...elPkg, rules: [m1, m2] }, "2026-06-01", { go: true });
  const capState = maRep.judgments!.get(canonicalJudgmentKey(capKey))!;
  assert.equal(capState.epistemic.kind, "measure");
  assert.deepEqual(capState.epistemic.amount.val, { lo: 30_000n, hi: 30_000n });
  const actState = maRep.judgments!.get(canonicalJudgmentKey(actKey))!;
  assert.equal(actState.epistemic.kind, "actValidity");
  assert.equal(actState.epistemic.conflicted, true);
});

test("5.16 v0.7 S1B Round 1 Adversarial Regressions (Epistemic/Authority Laundering, AFT measure, C-vs-A parity, actValidity, guardedFallback, normValid, stipulations, error parity, Gate 2)", () => {
  const baseSourceTexts = [
    {
      id: "TEST-SRC-1",
      statuteId: "KR-TEST",
      statuteTitle: "테스트 법률",
      articlePath: "제1조 제1항",
      rank: "statute" as const,
      effectiveFrom: "2020-01-01" as const,
      effectiveTo: null,
      verbatimText: "임대인은 정당한 사유 없이 계약을 해지하지 못한다.",
      verbatimHash: sha256Verbatim("임대인은 정당한 사유 없이 계약을 해지하지 못한다."),
    },
  ];
  const makePkg = (rules: ReadonlyArray<StatutoryRule>, slug = "syn_r1"): StatutePackage => ({
    lawSlug: slug,
    statuteId: "KR-TEST",
    title: "Round 1 적대적 회귀 테스트 법령",
    regime: "protectiveTeleological",
    sourceTexts: baseSourceTexts,
    rules,
  });

  // 1) [C1 / C2] Epistemic Laundering via `preActivation` guard & parameter modifiers
  //    Modifier M has an unpleaded exception (`mExc` omitted): L1(M) = unknown, L3(M) = true!
  //    Target T has `pre = true` and M adds `additionalPreconditions: { fact: "extraGate" }` (false).
  //    L3(T) = false (because L3 activates M), BUT L1(T) MUST stay `"unknown"` (never laundered to `"false"`)!
  const jTarget = institutionalFactKey("target_ok", ["t"]);
  const modGuardRule = makeTestRule({
    id: "RULE-MOD-GUARD",
    preconditions: { op: "fact", key: "mPre", label: "수정 전제" },
    exceptions: { op: "fact", key: "mExc", label: "수정 예외" },
    overrides: [
      {
        targetRuleId: "RULE-TARGET-GUARD",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          preActivation: {
            additionalPreconditions: { op: "fact", key: "extraGate", label: "추가 관문" },
          },
        },
      },
    ],
  });
  const targetGuardRule = makeTestRule({
    id: "RULE-TARGET-GUARD",
    preconditions: { op: "fact", key: "tPre", label: "대상 전제" },
    conclusions: [jTarget],
  });
  const guardRep = evaluatePackageDetailed(
    makePkg([modGuardRule, targetGuardRule]),
    "2026-06-01",
    { mPre: true, tPre: true, extraGate: false },
  );
  const tRes = guardRep.results.find((r) => r.ruleId === "RULE-TARGET-GUARD")!;
  assert.equal(tRes.epistemicTruth, "unknown", "L3 preActivation guard MUST NOT launder into L1 epistemicTruth");
  assert.equal(tRes.finalEffective, false, "At L3 pleadingClosure M is active and extraGate=false blocks T");
  const jTargetState = guardRep.judgments!.get(canonicalJudgmentKey(jTarget))!;
  assert.equal(judgmentValuePresence(jTargetState.epistemic).val, "unknown");
  assert.equal(judgmentValuePresence(jTargetState.pleadingClosure).val, "false");

  // 2) [C2] Anti-Authority-Laundering across `op: "judgment"` and `rebuts` (with untainted multi-path preservation)
  const hSlot = {
    slotId: "R1_HEUR_SLOT",
    label: "휴리스틱 슬롯",
    sourceRecordId: "TEST-SRC-1",
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
    proofStandard: "highProbability" as const,
  };
  const jAuth = institutionalFactKey("auth_status", ["x"]);
  const rHeurProd = makeTestRule({
    id: "RULE-HEUR-PROD",
    slots: [hSlot],
    preconditions: { op: "slot", slotId: hSlot.slotId, label: hSlot.label },
    conclusions: [jAuth],
  });
  const rPureProd = makeTestRule({
    id: "RULE-PURE-PROD",
    preconditions: { op: "fact", key: "pureOk", label: "순수 성문" },
    conclusions: [jAuth],
  });
  const rConsumer = makeTestRule({
    id: "RULE-J-CONSUMER",
    preconditions: { op: "judgment", key: jAuth, label: "명제 소비자" },
  });
  const rHeurReb = makeTestRule({
    id: "RULE-HEUR-REB",
    slots: [hSlot],
    preconditions: { op: "slot", slotId: hSlot.slotId, label: hSlot.label },
    rebuts: [jAuth],
  });
  const rNegConsumer = makeTestRule({
    id: "RULE-J-NEG-CONSUMER",
    preconditions: { op: "not", arg: { op: "judgment", key: jAuth, label: "명제 부정 소비자" } },
  });
  const r1Plugin: InterpretivePlugin = {
    pluginId: "r1-heur-plugin",
    name: "R1 Heuristic Plugin",
    version: "1.0.0",
    targetLawSlug: "syn_r1",
    overlays: [],
    resolveSlot: (slot) =>
      slot.slotId === hSlot.slotId
        ? {
            slotId: slot.slotId,
            resolvedStatus: { kind: "proved", std: "highProbability" },
            sourceTier: "pluginInternal",
            factorAuthority: "experimentalHeuristic",
            aggregationAuthority: "experimentalHeuristic",
            effectiveAuthority: "experimentalHeuristic",
            aggregationMethod: "countScorecard",
            citations: ["test"],
            rationale: "experimental",
          }
        : null,
  };
  // 2a) Single heuristic producer -> consumer MUST be tainted
  const singleHeurRep = evaluatePackageWithPlugin(
    makePkg([rHeurProd, rConsumer]),
    "2026-06-01",
    {},
    r1Plugin,
    {},
    { executionMode: "exploratory" },
  );
  const consSingle = singleHeurRep.results.find((r) => r.ruleId === "RULE-J-CONSUMER")!;
  assert.equal(consSingle.effectiveAuthorityCeiling, "experimentalHeuristic");
  assert.equal(consSingle.heuristicDependent, true);
  // 2b) Heuristic rebutter defeating pure producer -> negative consumer MUST be tainted
  const rebHeurRep = evaluatePackageWithPlugin(
    makePkg([rPureProd, rHeurReb, rNegConsumer]),
    "2026-06-01",
    { pureOk: true },
    r1Plugin,
    {},
    { executionMode: "exploratory" },
  );
  const consReb = rebHeurRep.results.find((r) => r.ruleId === "RULE-J-NEG-CONSUMER")!;
  assert.equal(consReb.effectiveAuthorityCeiling, "experimentalHeuristic");
  assert.equal(consReb.heuristicDependent, true);
  // 2c) Dual active path (pure statutory + heuristic) -> untainted statutory path preserved!
  const dualActiveRep = evaluatePackageWithPlugin(
    makePkg([rPureProd, rHeurProd, rConsumer]),
    "2026-06-01",
    { pureOk: true },
    r1Plugin,
    {},
    { executionMode: "exploratory" },
  );
  const consDual = dualActiveRep.results.find((r) => r.ruleId === "RULE-J-CONSUMER")!;
  assert.equal(consDual.effectiveAuthorityCeiling, "statutoryText");
  assert.equal(consDual.heuristicDependent, false);

  // 3) [H4 / C3] `measure` AFT γ-soundness: mixed-sign `sum`, intermediate-rank `uniqueOrPriority`, equal-rank conflict, unknown `canErr`
  const sumKey = measureKey("net_adj", ["lease"], "KRW", "sum");
  const priKey = measureKey("rate_cap", ["lease"], "KRW", "uniqueOrPriority");
  const unkKey = measureKey("unk_amt", ["lease"], "KRW", "sum");
  const mRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "RULE-SUM-BASE",
        preconditions: { op: "fact", key: "go", label: "go" },
        conclusions: [{ kind: "measure", measureId: "net_adj", args: ["lease"], unit: "KRW", aggregation: "sum", expr: { op: "const", value: 50 } }],
      }),
      makeTestRule({
        id: "RULE-SUM-POS-MAY",
        preconditions: { op: "fact", key: "optPos", label: "optPos" },
        conclusions: [{ kind: "measure", measureId: "net_adj", args: ["lease"], unit: "KRW", aggregation: "sum", expr: { op: "const", value: 100 } }],
      }),
      makeTestRule({
        id: "RULE-SUM-NEG-MAY",
        preconditions: { op: "fact", key: "optNeg", label: "optNeg" },
        conclusions: [{ kind: "measure", measureId: "net_adj", args: ["lease"], unit: "KRW", aggregation: "sum", expr: { op: "const", value: -200 } }],
      }),
      makeTestRule({
        id: "RULE-PRI-ORD",
        rank: "localOrdinance",
        preconditions: { op: "fact", key: "go", label: "go" },
        conclusions: [{ kind: "measure", measureId: "rate_cap", args: ["lease"], unit: "KRW", aggregation: "uniqueOrPriority", expr: { op: "const", value: 100 } }],
      }),
      makeTestRule({
        id: "RULE-PRI-DEC-MAY",
        rank: "presidentialDecree",
        preconditions: { op: "fact", key: "decMay", label: "decMay" },
        conclusions: [{ kind: "measure", measureId: "rate_cap", args: ["lease"], unit: "KRW", aggregation: "uniqueOrPriority", expr: { op: "const", value: 200 } }],
      }),
      makeTestRule({
        id: "RULE-PRI-STAT-MAY",
        rank: "statute",
        preconditions: { op: "fact", key: "statMay", label: "statMay" },
        conclusions: [{ kind: "measure", measureId: "rate_cap", args: ["lease"], unit: "KRW", aggregation: "uniqueOrPriority", expr: { op: "const", value: 120 } }],
      }),
      makeTestRule({
        id: "RULE-UNK-MAY",
        preconditions: { op: "fact", key: "unkMay", label: "unkMay" },
        conclusions: [
          {
            kind: "measure",
            measureId: "unk_amt",
            args: ["lease"],
            unit: "KRW",
            aggregation: "sum",
            expr: { op: "divFloor", numerator: { op: "const", value: 100 }, denominator: { op: "factNum", key: "missingDiv", label: "누락 제수" } },
          },
        ],
      }),
    ]),
    "2026-06-01",
    { go: true },
  );
  const sumSt = mRep.judgments!.get(canonicalJudgmentKey(sumKey))!;
  assert.equal(sumSt.epistemic.kind, "measure");
  assert.deepEqual(sumSt.epistemic.amount.val, { lo: -150n, hi: 150n });
  const priSt = mRep.judgments!.get(canonicalJudgmentKey(priKey))!;
  assert.equal(priSt.epistemic.kind, "measure");
  assert.deepEqual(priSt.epistemic.amount.val, { lo: 100n, hi: 200n }, "Intermediate-rank may producer (200) MUST be included in hull");
  const unkSt = mRep.judgments!.get(canonicalJudgmentKey(unkKey))!;
  assert.equal(unkSt.epistemic.kind, "measure");
  assert.equal(unkSt.epistemic.amount.canErr, true, "mayOnly unknown/div-by-missing producer MUST preserve canErr=true");

  // 4) [H3 / C4] Dual-solver C-vs-A parity: excluded producer MUST NOT satisfy consumer `op: "judgment"` in L1 or L3
  const jExcl = institutionalFactKey("excl_status", ["x"]);
  const exclRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "RULE-EXCL-PROD",
        preconditions: { op: "fact", key: "go", label: "go" },
        conclusions: [jExcl],
      }),
      makeTestRule({
        id: "RULE-EXCL-KILLER",
        preconditions: { op: "fact", key: "go", label: "go" },
        overrides: [{ targetRuleId: "RULE-EXCL-PROD", reason: "lexSpecialis", kind: "exclude" }],
      }),
      makeTestRule({
        id: "RULE-EXCL-CONS",
        preconditions: { op: "judgment", key: jExcl, label: "배제된 명제" },
      }),
    ]),
    "2026-06-01",
    { go: true },
  );
  const exclCons = exclRep.results.find((r) => r.ruleId === "RULE-EXCL-CONS")!;
  assert.equal(exclCons.epistemicTruth, "false");
  assert.equal(exclCons.finalEffective, false);
  assert.equal(exclRep.ruleDependencyTruths!.get("RULE-EXCL-CONS")!.conditionsSatisfied, "false");

  // 5) [C4 / M3] Rebutted-only producer excluded from GlobalConstraintSpec + `judgmentsByRelation` exposed
  const jAlloc = institutionalFactKey("alloc_eligible", ["t"]);
  const allocPkg: StatutePackage = {
    ...makePkg([
      makeTestRule({
        id: "RULE-ALLOC-CLAIM",
        preconditions: { op: "fact", key: "claimOk", label: "청구 요건" },
        conclusions: [jAlloc],
        quantitativeOutputs: {
          payout: { label: "배당액", unit: "KRW", expr: { op: "factNum", key: "amt", label: "배당액" } },
        },
      }),
      makeTestRule({
        id: "RULE-ALLOC-REBUT",
        preconditions: { op: "fact", key: "barred", label: "배당 배제 사유" },
        rebuts: [jAlloc],
      }),
    ]),
    globalConstraints: [
      {
        kind: "proRataAggregateCap",
        constraintId: "GC-REBUT-TEST",
        label: "공동 상한",
        scopeObjectRole: "pool",
        targetRuleIds: ["RULE-ALLOC-CLAIM"],
        amountOutputKey: "payout",
        capConstant: 50_000,
        rounding: "floor",
      },
    ],
  };
  const mrRebut = evaluateMultiRelationCase([allocPkg], {
    entities: [
      { entityId: "E-A", kind: "naturalPerson", name: "A" },
      { entityId: "E-B", kind: "naturalPerson", name: "B" },
      { entityId: "E-P", kind: "property", name: "Pool" },
    ],
    defaultTimeline: "2026-06-01",
    relations: [
      {
        binding: { relationId: "REL-A", roleBindings: { landlord: "E-A", tenant: "E-A" }, objectBindings: { pool: "E-P" } },
        facts: { claimOk: true, barred: false, amt: 30_000 },
      },
      {
        binding: { relationId: "REL-B", roleBindings: { landlord: "E-B", tenant: "E-B" }, objectBindings: { pool: "E-P" } },
        facts: { claimOk: true, barred: true, amt: 30_000 },
      },
    ],
  });
  assert.ok(mrRebut.judgmentsByRelation["REL-B"]!.has(canonicalJudgmentKey(jAlloc)));
  const relAEff = mrRebut.instantiatedEffects.find((e) => e.relationId === "REL-A" && e.ruleId === "RULE-ALLOC-CLAIM")!;
  assert.equal(relAEff.computedValues.payout?.value, 30_000, "Rebutted REL-B MUST NOT dilute REL-A's 30,000 allocation");

  // 6) [H1] `actValidity` `expectedValidityKind` separates `void` from `valid` + tracks `mayValidities`/`mayConflicted`
  const actK = actValidityKey("clause_Z");
  const avRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "RULE-AV-VOID",
        preconditions: { op: "fact", key: "go", label: "go" },
        conclusions: [{ kind: "actValidity", targetAct: "clause_Z", validity: { kind: "void", reason: "무효" } }],
      }),
      makeTestRule({
        id: "RULE-AV-VALID-MAY",
        preconditions: { op: "fact", key: "maybeValid", label: "미확정 유효" },
        conclusions: [{ kind: "actValidity", targetAct: "clause_Z", validity: { kind: "valid" } }],
      }),
      makeTestRule({
        id: "RULE-NEEDS-VALID",
        preconditions: { op: "judgment", key: actK, expectedValidityKind: "valid", label: "유효 필요" },
      }),
      makeTestRule({
        id: "RULE-NEEDS-VOID",
        preconditions: { op: "judgment", key: actK, expectedValidityKind: "void", label: "무효 필요" },
      }),
    ]),
    "2026-06-01",
    { go: true },
  );
  assert.equal(avRep.results.find((r) => r.ruleId === "RULE-NEEDS-VALID")!.finalEffective, false);
  assert.equal(avRep.results.find((r) => r.ruleId === "RULE-NEEDS-VOID")!.finalEffective, true);
  const avSt = avRep.judgments!.get(canonicalJudgmentKey(actK))!;
  assert.equal(avSt.epistemic.kind, "actValidity");
  assert.equal(avSt.epistemic.mayValidities?.length, 1);
  assert.equal(avSt.epistemic.mayConflicted, true);

  // 7) [H2] `RULE-HL-3-4` & `RULE-HL-3_2-2` block stale `hasOpposingPower: true` when canonical delivery/reg inputs exist
  const sameDayTl = createEventTimeline("2026-06-01", {
    housingDeliveryDate: "2026-06-01",
    residentRegistrationDate: "2026-06-01",
  });
  const bypassRep = evaluatePackageDetailed(hlMod.pkg, sameDayTl, {
    housingDelivered: true,
    residentRegistrationFiled: true,
    hasOpposingPower: true,
    ownershipTransferred: true,
    hasFixedDate: true,
    auctionOrPublicSale: true,
  });
  assert.equal(bypassRep.results.find((r) => r.ruleId === "RULE-HL-3-1")!.finalEffective, false);
  assert.equal(bypassRep.results.find((r) => r.ruleId === "RULE-HL-3-4")!.finalEffective, false);
  assert.equal(bypassRep.results.find((r) => r.ruleId === "RULE-HL-3_2-2")!.finalEffective, false);

  // 8) [H3] `normValid` parity for unknown/repealed norm IDs (`false` in both solvers)
  const nvRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "RULE-CHECK-REPEALED",
        preconditions: { op: "judgment", key: normValidKey("RULE-REPEALED-999"), label: "폐지 규범 효력" },
      }),
    ]),
    "2026-06-01",
    {},
  );
  assert.equal(nvRep.results[0]!.epistemicTruth, "false");
  assert.equal(nvRep.results[0]!.finalEffective, false);
  assert.equal(
    judgmentValuePresence(nvRep.judgments!.get("normValid:RULE-REPEALED-999")!.pleadingClosure).val,
    "false",
  );

  // 9) [M7 / H4] `stipulatedJudgments` `value: "false"`, statutory `rebut` dominance, & empty-context canonical guard
  const jStip = institutionalFactKey("stip_fact", ["x"]);
  const stipFalseRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "RULE-STIP-PROD",
        preconditions: { op: "fact", key: "go", label: "go" },
        conclusions: [jStip],
      }),
    ]),
    "2026-06-01",
    { go: true },
    {},
    {
      stipulatedJudgments: [
        { key: jStip, value: "false", effectiveFrom: { earliest: "2026-06-01", latest: "2026-06-01" } },
      ],
    },
  );
  const stipFalseSt = stipFalseRep.judgments!.get(canonicalJudgmentKey(jStip))!;
  assert.equal(judgmentValuePresence(stipFalseSt.pleadingClosure).val, "false");
  assert.equal(stipFalseSt.effectiveFrom, undefined, "stipulated=false MUST NOT contribute effectiveFrom");

  const stipRebutRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "RULE-STIP-REBUTTER",
        preconditions: { op: "fact", key: "reb", label: "반박" },
        rebuts: [jStip],
      }),
    ]),
    "2026-06-01",
    { reb: true },
    {},
    { stipulatedJudgments: [{ key: jStip, value: "true" }] },
  );
  assert.equal(
    judgmentValuePresence(stipRebutRep.judgments!.get(canonicalJudgmentKey(jStip))!.pleadingClosure).val,
    "false",
    "Statutory rebut MUST defeat stipulated=true",
  );

  const emptyCtxStip = solveJudgmentWFS([], {}, {
    rawFacts: { housingDelivered: true },
    stipulatedJudgments: [{ key: jStip, value: "true", canonicalGuardKeys: ["housingDelivered"] }],
  });
  assert.equal(emptyCtxStip.stipulationWarnings.length, 1);
  assert.equal(judgmentValuePresence(emptyCtxStip.judgments.get(canonicalJudgmentKey(jStip))!.pleadingClosure).val, "false");

  // 10) [M6] `DIVISION_BY_ZERO` error inside `exceptions` fails closed across ALL layers (incl. L3 pleadingClosure)
  const divErrRule = makeTestRule({
    id: "RULE-DIV-ZERO-EXC",
    preconditions: { op: "fact", key: "go", label: "go" },
    exceptions: {
      op: "cmpExpr",
      left: { op: "divFloor", numerator: { op: "const", value: 100 }, denominator: { op: "const", value: 0 } },
      comparator: ">=",
      right: { op: "const", value: 1 },
      label: "0 나눗셈 예외",
    },
    conclusions: [institutionalFactKey("div_err_out", ["x"])],
  });
  const divErrRep = evaluatePackageDetailed(makePkg([divErrRule]), "2026-06-01", { go: true });
  assert.equal(divErrRep.results[0]!.finalEffective, false);
  assert.equal(
    judgmentValuePresence(divErrRep.judgments!.get("institutionalFact:div_err_out(x)")!.pleadingClosure).val,
    "false",
  );

  // 11) [M1 / M4] Gate 2 (`INCOMPATIBLE_MEASURE_SPEC`, `BROKEN_JUDGMENT_NORM_REF`, conclusions leakage, exception self-rebut) & `MutatisMutandis` `subRuleId` on `parameters`
  const gate2Diags = lintStatutePackage(
    makePkg([
      makeTestRule({
        id: "RULE-G2-M1",
        conclusions: [
          { kind: "measure", measureId: "cap_x", args: ["a"], unit: "KRW", aggregation: "capMin", expr: { op: "const", value: 10 }, label: "대법원 2022다279795 기준" },
        ],
      }),
      makeTestRule({
        id: "RULE-G2-M2",
        preconditions: { op: "judgment", key: normValidKey("RULE-GHOST-404"), label: "없는 규범" },
        exceptions: { op: "not", arg: { op: "judgment", key: jStip, label: "예외 내 부정 참조" } },
        rebuts: [jStip],
        conclusions: [
          { kind: "measure", measureId: "cap_x", args: ["a"], unit: "KRW", aggregation: "sum", expr: { op: "const", value: 20 } },
        ],
      }),
    ]),
  );
  assert.ok(gate2Diags.some((d) => d.code === "INCOMPATIBLE_MEASURE_SPEC"));
  assert.ok(gate2Diags.some((d) => d.code === "BROKEN_JUDGMENT_NORM_REF"));
  assert.ok(gate2Diags.some((d) => d.code === "PLANE_2_INTERPRETIVE_LEAKAGE"));
  assert.ok(gate2Diags.some((d) => d.code === "SELF_REBUTTING_JUDGMENT_CYCLE"));

  const mmParamTarget = makeTestRule({
    id: "RULE-MMP-TGT",
    parameters: {
      p: {
        op: "if",
        condition: { op: "ruleEffective", ruleId: "RULE-OLD", label: "old" },
        thenExpr: { op: "const", value: 1 },
        elseExpr: { op: "const", value: 2 },
      },
    },
  });
  const mmParamInv = makeTestRule({
    id: "RULE-MMP-INV",
    mutatisMutandis: {
      targetRuleId: "RULE-MMP-TGT",
      derivedRuleId: "RULE-MMP-DER",
      termSubstitutions: [],
      overrideTargetSubstitutions: [{ from: "RULE-OLD", to: "RULE-NEW" }],
      excludedClauses: [],
    },
  });
  const mmParamExp = expandMutatisMutandis(makePkg([mmParamTarget, mmParamInv]));
  const derParamP = mmParamExp.derivedRules.find((r) => r.id === "RULE-MMP-DER")!.parameters!.p!;
  assert.equal(derParamP.op, "if");
  assert.equal(derParamP.condition.op, "ruleEffective");
  assert.equal(derParamP.condition.ruleId, "RULE-NEW");
});

test("5.17 v0.7 S1B Round 2 Adversarial Regressions (PROBE 1A/1B, 2A/2B, 3, 4A/4B, 5, Authority H1, actValidity H2, NormDep H4, Rebut H5, Stip M1, Gate 2 M2)", () => {
  const baseSourceTexts = [
    {
      id: "TEST-SRC-1",
      statuteId: "KR-TEST",
      statuteTitle: "테스트 법률",
      articlePath: "제1조 제1항",
      rank: "statute" as const,
      effectiveFrom: "2020-01-01" as const,
      effectiveTo: null,
      verbatimText: "임대인은 정당한 사유 없이 계약을 해지하지 못한다.",
      verbatimHash: sha256Verbatim("임대인은 정당한 사유 없이 계약을 해지하지 못한다."),
    },
  ];
  const makePkg = (rules: ReadonlyArray<StatutoryRule>, slug = "syn_r2"): StatutePackage => ({
    lawSlug: slug,
    statuteId: "KR-TEST",
    title: "Round 2 적대적 회귀 테스트 법령",
    regime: "protectiveTeleological",
    sourceTexts: baseSourceTexts,
    rules,
  });

  // 1) [PROBE 1A & 1B] `uniqueOrPriority` `measure` `canErr` precision monotonicity (never jumps false -> true!)
  const priK = measureKey("cap_r2", ["a"], "KRW", "uniqueOrPriority");
  const p1 = makeTestRule({
    id: "RULE-P1A-MUST",
    preconditions: { op: "fact", key: "go", label: "go" },
    conclusions: [{ kind: "measure", measureId: "cap_r2", args: ["a"], unit: "KRW", aggregation: "uniqueOrPriority", expr: { op: "const", value: 100 } }],
  });
  const p2 = makeTestRule({
    id: "RULE-P1A-MAY",
    preconditions: { op: "fact", key: "opt", label: "opt" },
    conclusions: [{ kind: "measure", measureId: "cap_r2", args: ["a"], unit: "KRW", aggregation: "uniqueOrPriority", expr: { op: "const", value: 200 } }],
  });
  const p1aPartial = evaluatePackageDetailed(makePkg([p1, p2]), "2026-06-01", { go: true });
  const p1aSt = p1aPartial.judgments!.get(canonicalJudgmentKey(priK))!;
  assert.equal(p1aSt.epistemic.kind, "measure");
  assert.deepEqual(p1aSt.epistemic.amount.val, { lo: 100n, hi: 200n });
  assert.equal(p1aSt.epistemic.amount.canErr, true, "PROBE 1A: equal-rank may conflict MUST set canErr=true");
  assert.equal(p1aSt.epistemic.conflicted, undefined);
  assert.equal(p1aSt.epistemic.mayConflicted, true);

  // PROBE 1B: both `may` (activeItems = [])
  const p1bPartial = evaluatePackageDetailed(makePkg([p1, p2]), "2026-06-01", {});
  const p1bSt = p1bPartial.judgments!.get(canonicalJudgmentKey(priK))!;
  assert.equal(p1bSt.epistemic.kind, "measure");
  assert.equal(p1bSt.epistemic.amount.canErr, true, "PROBE 1B: may-only equal-rank conflict MUST set canErr=true");

  // 2) [PROBE 2A & 2B] Kleene ApproxBool error parity (`unknown || ⊥_err = mayErr true`, `unknown && ⊥_err = mayErr false`)
  const divZeroCmp = {
    op: "cmpExpr" as const,
    left: { op: "divFloor" as const, numerator: { op: "const" as const, value: 100 }, denominator: { op: "const" as const, value: 0 } },
    comparator: ">=" as const,
    right: { op: "const" as const, value: 1 },
    label: "0 나눗셈",
  };
  const j2a = institutionalFactKey("j_2a", ["x"]);
  const r2a = makeTestRule({
    id: "RULE-P2A",
    preconditions: { op: "or", args: [{ op: "fact", key: "mPre", label: "mPre" }, divZeroCmp] },
    conclusions: [j2a],
  });
  const r2aPartial = evaluatePackageDetailed(makePkg([r2a]), "2026-06-01", {});
  assert.equal(r2aPartial.results[0]!.epistemicTruth, "unknown", "PROBE 2A: (unknown || err) MUST be unknown, never false");
  assert.equal(judgmentValuePresence(r2aPartial.judgments!.get(canonicalJudgmentKey(j2a))!.epistemic).val, "unknown");
  const r2aRefined = evaluatePackageDetailed(makePkg([r2a]), "2026-06-01", { mPre: true });
  assert.equal(r2aRefined.results[0]!.epistemicTruth, "true");
  assert.equal(r2aRefined.results[0]!.finalEffective, true);

  const j2b = institutionalFactKey("j_2b", ["x"]);
  const r2b = makeTestRule({
    id: "RULE-P2B",
    preconditions: { op: "fact", key: "go", label: "go" },
    exceptions: { op: "and", args: [{ op: "fact", key: "mExc", label: "mExc" }, divZeroCmp] },
    conclusions: [j2b],
  });
  const r2bPartial = evaluatePackageDetailed(makePkg([r2b]), "2026-06-01", { go: true });
  assert.equal(r2bPartial.results[0]!.epistemicTruth, "unknown", "PROBE 2B: L1 exc=(unknown && err) MUST be unknown");
  assert.equal(r2bPartial.results[0]!.finalEffective, true, "PROBE 2B: L3 pleadingClosure exc=(unknown && err) admits false");
  assert.equal(judgmentValuePresence(r2bPartial.judgments!.get(canonicalJudgmentKey(j2b))!.pleadingClosure).val, "true");

  // 3) [PROBE 3 & PROBE 5 & M1] Split-polarity `stipulated: "unknown"` / `"false"` parity across `wfs_solver` & `judgment_wfs`
  const jStip3 = institutionalFactKey("stip_3", ["x"]);
  const jConcl3 = institutionalFactKey("concl_3", ["x"]);
  const r3 = makeTestRule({
    id: "RULE-P3-EXC",
    preconditions: { op: "fact", key: "go", label: "go" },
    exceptions: { op: "judgment", key: jStip3, label: "미확정 지정 예외" },
    conclusions: [jConcl3],
  });
  const p3Rep = evaluatePackageDetailed(makePkg([r3]), "2026-06-01", { go: true }, {}, {
    stipulatedJudgments: [{ key: jStip3, value: "unknown" }],
  });
  assert.equal(p3Rep.results[0]!.finalEffective, false, "PROBE 3: wfs_solver MUST NOT accept rule with unknown stipulated exception");
  assert.equal(p3Rep.results[0]!.overrideStatus, "EPISTEMICALLY_UNDECIDED");
  assert.equal(judgmentValuePresence(p3Rep.judgments!.get(canonicalJudgmentKey(jConcl3))!.pleadingClosure).val, "unknown");

  // Stipulated `"unknown"` with active statutory producer stays `"unknown"` in BOTH solvers
  const r3Prod = makeTestRule({
    id: "RULE-P3-PROD",
    preconditions: { op: "fact", key: "go", label: "go" },
    conclusions: [jStip3],
  });
  const r3Cons = makeTestRule({
    id: "RULE-P3-CONS",
    preconditions: { op: "judgment", key: jStip3, label: "지정 명제 소비" },
  });
  const p3ProdRep = evaluatePackageDetailed(makePkg([r3Prod, r3Cons]), "2026-06-01", { go: true }, {}, {
    stipulatedJudgments: [{ key: jStip3, value: "unknown" }],
  });
  assert.equal(p3ProdRep.results.find((r) => r.ruleId === "RULE-P3-CONS")!.finalEffective, false);
  assert.equal(judgmentValuePresence(p3ProdRep.judgments!.get(canonicalJudgmentKey(jStip3))!.pleadingClosure).val, "unknown");

  // PROBE 5 & M1: `stipulated: "false"` suppresses `expectedValidityKind`, `validities`, and `measure.amount`
  const actS = actValidityKey("act_s");
  const r5Void = makeTestRule({
    id: "RULE-P5-VOID",
    preconditions: { op: "fact", key: "go", label: "go" },
    conclusions: [
      { kind: "actValidity", targetAct: "act_s", validity: { kind: "void", reason: "무효" } },
      { kind: "measure", measureId: "cap_r2", args: ["a"], unit: "KRW", aggregation: "uniqueOrPriority", expr: { op: "const", value: 999 } },
    ],
  });
  const r5Cons = makeTestRule({
    id: "RULE-P5-CONS",
    preconditions: { op: "judgment", key: actS, expectedValidityKind: "void", label: "무효 소비" },
  });
  const p5Rep = evaluatePackageDetailed(makePkg([r5Void, r5Cons]), "2026-06-01", { go: true }, {}, {
    stipulatedJudgments: [
      { key: actS, value: "false" },
      { key: priK, value: "false" },
    ],
  });
  assert.equal(p5Rep.results.find((r) => r.ruleId === "RULE-P5-CONS")!.finalEffective, false, "PROBE 5: stipulated=false MUST block expectedValidityKind");
  const actSSt = p5Rep.judgments!.get(canonicalJudgmentKey(actS))!;
  assert.equal(actSSt.pleadingClosure.kind, "actValidity");
  assert.equal(actSSt.pleadingClosure.validities.length, 0, "M1: stipulated=false MUST suppress validities");
  const priFalseSt = p5Rep.judgments!.get(canonicalJudgmentKey(priK))!;
  assert.equal(priFalseSt.pleadingClosure.kind, "measure");
  assert.deepEqual(priFalseSt.pleadingClosure.amount.val, { lo: null, hi: null }, "M1: stipulated=false MUST suppress measure amount");

  // 4) [H2 & PROBE 4A] Unproduced `expectedValidityKind` resolves to `"false"` inside `evaluateRule` (quantitativeOutputs + Cut-Set),
  //    AND `actValidityTruths`/`judgmentTruths` propagate into `ValueExpr.if`!
  const actQ = actValidityKey("act_q");
  const qSlot = {
    slotId: "R2_Q_SLOT",
    label: "열린 슬롯",
    sourceRecordId: "TEST-SRC-1",
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
    proofStandard: "highProbability" as const,
  };
  const r4aVoid = makeTestRule({
    id: "RULE-P4A-VOID",
    preconditions: { op: "fact", key: "go", label: "go" },
    conclusions: [{ kind: "actValidity", targetAct: "act_q", validity: { kind: "void", reason: "무효" } }],
  });
  const r4aNotValid = makeTestRule({
    id: "RULE-P4A-NOT-VALID",
    slots: [qSlot],
    preconditions: {
      op: "and",
      args: [
        { op: "not", arg: { op: "judgment", key: actQ, expectedValidityKind: "valid", label: "유효 부존재" } },
        { op: "slot", slotId: qSlot.slotId, label: qSlot.label },
      ],
    },
    quantitativeOutputs: {
      damages: {
        label: "손해배상",
        unit: "KRW",
        expr: {
          op: "if",
          condition: { op: "judgment", key: actQ, expectedValidityKind: "void", label: "무효 분기" },
          thenExpr: { op: "const", value: 100_000 },
          elseExpr: { op: "const", value: 0 },
        },
      },
    },
  });
  const p4aRep = evaluatePackageDetailed(
    makePkg([r4aVoid, r4aNotValid]),
    "2026-06-01",
    { go: true },
    { [qSlot.slotId]: { kind: "proved", std: "highProbability" } },
  );
  const r4aRes = p4aRep.results.find((r) => r.ruleId === "RULE-P4A-NOT-VALID")!;
  assert.equal(r4aRes.finalEffective, true);
  assert.equal(r4aRes.computedValues.damages?.value, 100_000, "H2 & PROBE 4A: unproduced valid=false & ValueExpr.if actValidityTruths=100,000");

  // 5) [PROBE 4B & H4] `ruleDependencyTruths.conditionsSatisfied` isolated from L3 guard laundering + `procedurallyEstablished` parity
  const r4bGuard = makeTestRule({
    id: "RULE-P4B-GUARD",
    preconditions: { op: "fact", key: "mPre", label: "mPre" },
    exceptions: { op: "fact", key: "mExc", label: "mExc" },
    overrides: [
      {
        targetRuleId: "RULE-P4B-TGT",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { preActivation: { additionalPreconditions: { op: "fact", key: "extra", label: "extra" } } },
      },
    ],
  });
  const r4bTgt = makeTestRule({
    id: "RULE-P4B-TGT",
    preconditions: { op: "fact", key: "tPre", label: "tPre" },
  });
  const p4bRep = evaluatePackageDetailed(
    makePkg([r4bGuard, r4bTgt]),
    "2026-06-01",
    { mPre: true, tPre: true, extra: false },
  );
  assert.equal(p4bRep.results.find((r) => r.ruleId === "RULE-P4B-TGT")!.epistemicTruth, "unknown");
  assert.equal(p4bRep.ruleDependencyTruths!.get("RULE-P4B-TGT")!.conditionsSatisfied, "unknown", "PROBE 4B: C MUST match epistemicTruth");

  // 6) [H1] Authority Laundering: L3-masking blocked, `expectedValidityKind` filtered, & rank-inferior rebutter does NOT over-taint
  const hSlot2 = {
    slotId: "R2_HEUR_SLOT",
    label: "휴리스틱",
    sourceRecordId: "TEST-SRC-1",
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
    proofStandard: "highProbability" as const,
  };
  const r2Plugin: InterpretivePlugin = {
    pluginId: "r2-heur-plugin",
    name: "R2 Heuristic Plugin",
    version: "1.0.0",
    targetLawSlug: "syn_r2",
    overlays: [],
    resolveSlot: (slot) =>
      slot.slotId === hSlot2.slotId
        ? {
            slotId: slot.slotId,
            resolvedStatus: { kind: "proved", std: "highProbability" },
            sourceTier: "pluginInternal",
            factorAuthority: "experimentalHeuristic",
            aggregationAuthority: "experimentalHeuristic",
            effectiveAuthority: "experimentalHeuristic",
            aggregationMethod: "countScorecard",
            citations: ["test"],
            rationale: "experimental",
          }
        : null,
  };
  const jMask = institutionalFactKey("l3_mask", ["x"]);
  const maskRep = evaluatePackageWithPlugin(
    makePkg([
      makeTestRule({
        id: "RULE-STAT-L3-ONLY",
        preconditions: { op: "fact", key: "go", label: "go" },
        exceptions: { op: "fact", key: "omittedExc", label: "미제출 예외" },
        conclusions: [jMask],
      }),
      makeTestRule({
        id: "RULE-HEUR-ALL-LAYERS",
        slots: [hSlot2],
        preconditions: { op: "slot", slotId: hSlot2.slotId, label: hSlot2.label },
        conclusions: [jMask],
      }),
      makeTestRule({
        id: "RULE-MASK-CONS",
        preconditions: { op: "judgment", key: jMask, label: "소비자" },
      }),
    ]),
    "2026-06-01",
    { go: true },
    r2Plugin,
    {},
    { executionMode: "exploratory" },
  );
  assert.equal(
    maskRep.results.find((r) => r.ruleId === "RULE-MASK-CONS")!.effectiveAuthorityCeiling,
    "experimentalHeuristic",
    "H1 Defect 1: L3-only statutory derivation MUST NOT mask L1/L2 heuristic dependence",
  );

  // H1 Defect 2: `actValidity` `expectedValidityKind` authority separation
  const actH1 = actValidityKey("clause_h1");
  const avAuthRep = evaluatePackageWithPlugin(
    makePkg([
      makeTestRule({
        id: "RULE-AV-PURE-VOID",
        preconditions: { op: "fact", key: "go", label: "go" },
        conclusions: [{ kind: "actValidity", targetAct: "clause_h1", validity: { kind: "void", reason: "무효" } }],
      }),
      makeTestRule({
        id: "RULE-AV-HEUR-VALID",
        slots: [hSlot2],
        preconditions: { op: "slot", slotId: hSlot2.slotId, label: hSlot2.label },
        conclusions: [{ kind: "actValidity", targetAct: "clause_h1", validity: { kind: "valid" } }],
      }),
      makeTestRule({
        id: "RULE-AV-NEED-VALID",
        preconditions: { op: "judgment", key: actH1, expectedValidityKind: "valid", label: "유효 필요" },
      }),
    ]),
    "2026-06-01",
    { go: true },
    r2Plugin,
    {},
    { executionMode: "exploratory" },
  );
  assert.equal(
    avAuthRep.results.find((r) => r.ruleId === "RULE-AV-NEED-VALID")!.effectiveAuthorityCeiling,
    "experimentalHeuristic",
    "H1 Defect 2: pure void producer MUST NOT launder heuristic valid consumer",
  );

  // H1 Defect 3: rank-inferior heuristic rebutter MUST NOT over-taint statute consumer
  const jRankSafe = institutionalFactKey("rank_safe", ["x"]);
  const rankAuthRep = evaluatePackageWithPlugin(
    makePkg([
      makeTestRule({
        id: "RULE-STAT-PROD",
        rank: "statute",
        preconditions: { op: "fact", key: "go", label: "go" },
        conclusions: [jRankSafe],
      }),
      makeTestRule({
        id: "RULE-ORD-HEUR-REB",
        rank: "localOrdinance",
        slots: [hSlot2],
        preconditions: { op: "slot", slotId: hSlot2.slotId, label: hSlot2.label },
        rebuts: [jRankSafe],
      }),
      makeTestRule({
        id: "RULE-STAT-CONS",
        preconditions: { op: "judgment", key: jRankSafe, label: "상위법 소비" },
      }),
    ]),
    "2026-06-01",
    { go: true },
    r2Plugin,
    {},
    { executionMode: "exploratory" },
  );
  assert.equal(
    rankAuthRep.results.find((r) => r.ruleId === "RULE-STAT-CONS")!.effectiveAuthorityCeiling,
    "statutoryText",
    "H1 Defect 3: rank-inferior localOrdinance rebutter MUST NOT over-taint statute consumer",
  );

  // 7) [H5] Pure `rebuts: [juralPositionKey(claim)]` resolves Gate 2 & Gate 3 conflicts AND excludes rebutted claimant from GlobalConstraintSpec
  const claimEff = {
    kind: "claim" as const,
    holder: "tenant",
    counterparty: "auctionCourt",
    action: actionTerm("r2_payout_claim", "do", { label: "배당 청구" }),
  };
  const noRightEff = {
    kind: "noRight" as const,
    bearer: "tenant",
    counterparty: "auctionCourt",
    action: actionTerm("r2_payout_claim", "do", { label: "배당 청구 불가" }),
  };
  const pureRebutPkg: StatutePackage = {
    ...makePkg([
      makeTestRule({
        id: "RULE-PURE-CLAIM",
        preconditions: { op: "fact", key: "ok", label: "ok" },
        effect: claimEff,
        quantitativeOutputs: { amt: { label: "금액", unit: "KRW", expr: { op: "const", value: 30_000 } } },
      }),
      makeTestRule({
        id: "RULE-PURE-REBUTTER",
        preconditions: { op: "fact", key: "barred", label: "barred" },
        effect: noRightEff,
        rebuts: [juralPositionKey(claimEff)],
      }),
    ]),
    globalConstraints: [
      {
        kind: "proRataAggregateCap",
        constraintId: "GC-PURE-REBUT",
        label: "공동 상한",
        scopeObjectRole: "pool",
        targetRuleIds: ["RULE-PURE-CLAIM"],
        amountOutputKey: "amt",
        capConstant: 50_000,
        rounding: "floor",
      },
    ],
  };
  assert.equal(
    detectImplicitConflicts(pureRebutPkg.rules).filter((c) => c.status === "UNRESOLVED").length,
    0,
    "H5: pure S2 rebuts MUST resolve Gate 2 Hohfeld conflict",
  );
  const sysPureRebut = evaluateLegalSystem([pureRebutPkg], "2026-06-01", { ok: true, barred: true });
  assert.equal(sysPureRebut.runtimeConflicts.length, 0, "H5: pure S2 rebuts MUST resolve Gate 3 runtimeConflicts");
  const mrPureRebut = evaluateMultiRelationCase([pureRebutPkg], {
    entities: [
      { entityId: "E1", kind: "naturalPerson", name: "T1" },
      { entityId: "E2", kind: "naturalPerson", name: "T2" },
      { entityId: "EC", kind: "stateOrgan", name: "Court" },
      { entityId: "EP", kind: "property", name: "Pool" },
    ],
    defaultTimeline: "2026-06-01",
    relations: [
      { binding: { relationId: "R1", roleBindings: { tenant: "E1", auctionCourt: "EC" }, objectBindings: { pool: "EP" } }, facts: { ok: true, barred: false } },
      { binding: { relationId: "R2", roleBindings: { tenant: "E2", auctionCourt: "EC" }, objectBindings: { pool: "EP" } }, facts: { ok: true, barred: true } },
    ],
  });
  assert.equal(
    mrPureRebut.instantiatedEffects.find((e) => e.relationId === "R1" && e.ruleId === "RULE-PURE-CLAIM")!.computedValues.amt?.value,
    30_000,
    "H5: implicit juralPosition rebut MUST exclude R2 from GlobalConstraintSpec",
  );

  // 8) [M2] Gate 2 catches `NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR` on `postActivation.quantitativeMods` & `INCOMPATIBLE_MEASURE_SPEC` on `targetJudgmentKey`
  const r2M2Tgt = makeTestRule({
    id: "RULE-M2-TGT",
    quantitativeOutputs: { q: { label: "q", unit: "KRW", expr: { op: "const", value: 1 } } },
    conclusions: [{ kind: "measure", measureId: "m2_cap", args: ["a"], unit: "KRW", aggregation: "capMin", expr: { op: "const", value: 10 } }],
  });
  const r2M2Mod = makeTestRule({
    id: "RULE-M2-MOD",
    overrides: [
      {
        targetRuleId: "RULE-M2-TGT",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          postActivation: {
            quantitativeMods: [
              {
                outputKey: "q",
                strategy: "replace",
                expr: {
                  op: "if",
                  condition: { op: "judgment", key: jStip3, label: "불법 중첩" },
                  thenExpr: { op: "const", value: 1 },
                  elseExpr: { op: "const", value: 2 },
                },
              },
            ],
          },
        },
      },
    ],
  });
  const r2M2Reb = makeTestRule({
    id: "RULE-M2-REB",
    overrides: [
      {
        targetRuleId: "RULE-M2-TGT",
        reason: "lexSpecialis",
        kind: "rebut",
        targetJudgmentKey: measureKey("m2_cap", ["a"], "KRW", "sum"),
      },
    ],
  });
  const m2Diags = lintStatutePackage(makePkg([r2M2Tgt, r2M2Mod, r2M2Reb]));
  assert.ok(m2Diags.some((d) => d.code === "NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR" && d.ruleId === "RULE-M2-MOD"));
  assert.ok(m2Diags.some((d) => d.code === "INCOMPATIBLE_MEASURE_SPEC"));
});

test("5.18 v0.7 S1B Round 3 Adversarial Regressions (TEST A/B/C, ATTACK 1A/1B, HIGH-1/2, MEDIUM-1, LOW-1/2)", () => {
  const baseSourceTexts = [
    {
      id: "TEST-SRC-1",
      statuteId: "KR-TEST",
      statuteTitle: "테스트 법률",
      articlePath: "제1조 제1항",
      rank: "statute" as const,
      effectiveFrom: "2020-01-01" as const,
      effectiveTo: null,
      verbatimText: "임대인은 정당한 사유 없이 계약을 해지하지 못한다.",
      verbatimHash: sha256Verbatim("임대인은 정당한 사유 없이 계약을 해지하지 못한다."),
    },
  ];
  const makePkg = (rules: ReadonlyArray<StatutoryRule>, slug = "syn_r3"): StatutePackage => ({
    lawSlug: slug,
    statuteId: "KR-TEST",
    title: "Round 3 적대적 회귀 테스트 법령",
    regime: "protectiveTeleological",
    sourceTexts: baseSourceTexts,
    rules,
  });

  // 1) [TEST A & A1 — CRITICAL] Unfounded positive cycle `R-CYC-A ↔ R-CYC-B` settles to FALSE (NOT UNKNOWN),
  //    and non-monotonic `judgment` inside `rule.parameters` is rejected fail-closed at runtime (Gate 2 parity)!
  const jTrue = institutionalFactKey("j_true_r3", ["x"]);
  assert.throws(
    () =>
      evaluatePackageDetailed(
        makePkg([
          makeTestRule({
            id: "R-T1",
            preconditions: { op: "fact", key: "go", label: "go" },
            conclusions: [jTrue],
          }),
          makeTestRule({
            id: "R-T2",
            parameters: {
              p: {
                op: "if",
                condition: { op: "judgment", key: jTrue, label: "jTrue" },
                thenExpr: { op: "const", value: 10 },
                elseExpr: { op: "const", value: 0 },
              },
            },
            preconditions: {
              op: "not",
              arg: {
                op: "cmpExpr",
                left: { op: "param", key: "p", label: "p" },
                comparator: "==",
                right: { op: "const", value: 10 },
                label: "p == 10",
              },
            },
          }),
        ]),
        "2026-06-01",
        { go: true },
      ),
    /NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR/,
  );
  const testAPkg = makePkg([
    makeTestRule({
      id: "R-T1",
      preconditions: { op: "fact", key: "go", label: "go" },
      conclusions: [jTrue],
    }),
    makeTestRule({
      id: "R-T2",
      preconditions: {
        op: "not",
        arg: { op: "judgment", key: jTrue, label: "jTrue" },
      },
    }),
    makeTestRule({
      id: "R-CYC-A",
      preconditions: {
        op: "or",
        args: [
          { op: "ruleEffective", ruleId: "R-CYC-B", label: "B" },
          { op: "ruleEffective", ruleId: "R-T2", label: "T2" },
        ],
      },
    }),
    makeTestRule({
      id: "R-CYC-B",
      preconditions: { op: "ruleEffective", ruleId: "R-CYC-A", label: "A" },
    }),
  ]);
  const testARep = evaluatePackageDetailed(testAPkg, "2026-06-01", { go: true });
  assert.equal(testARep.results.find((r) => r.ruleId === "R-T1")!.finalEffective, true);
  assert.equal(testARep.results.find((r) => r.ruleId === "R-T2")!.finalEffective, false);
  assert.equal(testARep.results.find((r) => r.ruleId === "R-CYC-A")!.finalEffective, false);
  assert.equal(testARep.results.find((r) => r.ruleId === "R-CYC-B")!.finalEffective, false);
  assert.equal(testARep.results.find((r) => r.ruleId === "R-CYC-A")!.epistemicTruth, "false");
  assert.equal(testARep.results.find((r) => r.ruleId === "R-CYC-B")!.epistemicTruth, "false");

  // 2) [TEST B — HIGH] `procedurallyEstablished` (`P`) parity between `wfs_solver` & `judgment_wfs` (raw body without preActivation guards)
  const jConsP = institutionalFactKey("cons_p_ok", ["x"]);
  const testBRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "R-TGT-P",
        preconditions: { op: "fact", key: "go", label: "go" },
      }),
      makeTestRule({
        id: "R-MOD-P",
        preconditions: { op: "fact", key: "go", label: "go" },
        overrides: [
          {
            targetRuleId: "R-TGT-P",
            reason: "lexSpecialis",
            kind: "modify",
            modification: { preActivation: { additionalPreconditions: { op: "fact", key: "extra", label: "extra" } } },
          },
        ],
      }),
      makeTestRule({
        id: "R-CONS-P",
        preconditions: { op: "ruleEffective", ruleId: "R-TGT-P", dependency: "procedurallyEstablished", label: "P" },
        conclusions: [jConsP],
      }),
    ]),
    "2026-06-01",
    { go: true, extra: false },
  );
  assert.equal(testBRep.results.find((r) => r.ruleId === "R-CONS-P")!.finalEffective, true);
  assert.equal(judgmentValuePresence(testBRep.judgments!.get(canonicalJudgmentKey(jConsP))!.pleadingClosure).val, "true");

  // 3) [ATTACK 1A / 1B & HIGH-1] `conditionsSatisfied` (`C`) ZERO L3->L1 Epistemic Laundering via `op: "judgment"` or L3-defeated guards
  const jUnp = institutionalFactKey("unpleaded_j", ["x"]);
  const jGuardOut = institutionalFactKey("guard_out", ["x"]);
  const atk1aRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "P-UNPLEADED",
        preconditions: { op: "fact", key: "go", label: "go" },
        exceptions: { op: "fact", key: "pExc", label: "미제출 예외" },
        conclusions: [jUnp],
      }),
      makeTestRule({
        id: "T-VIA-J",
        preconditions: { op: "judgment", key: jUnp, label: "명제 경유" },
      }),
      makeTestRule({
        id: "G-VIA-C",
        preconditions: { op: "ruleEffective", ruleId: "T-VIA-J", dependency: "conditionsSatisfied", label: "C 참조" },
        conclusions: [jGuardOut],
      }),
    ]),
    "2026-06-01",
    { go: true },
  );
  assert.equal(atk1aRep.results.find((r) => r.ruleId === "T-VIA-J")!.epistemicTruth, "unknown");
  assert.equal(atk1aRep.ruleDependencyTruths!.get("T-VIA-J")!.conditionsSatisfied, "unknown");
  assert.equal(atk1aRep.results.find((r) => r.ruleId === "G-VIA-C")!.finalEffective, false);
  assert.equal(judgmentValuePresence(atk1aRep.judgments!.get(canonicalJudgmentKey(jGuardOut))!.pleadingClosure).val, "unknown");

  // ATTACK 1B: L3-only killer excludes guard modifier -> T-GUARDED stays `"unknown"` in `conditionsSatisfied`
  const atk1bRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "K-KILLER",
        preconditions: { op: "fact", key: "go", label: "go" },
        exceptions: { op: "fact", key: "kExc", label: "미제출 예외" },
        overrides: [{ targetRuleId: "M-GUARD", reason: "lexSpecialis", kind: "exclude" }],
      }),
      makeTestRule({
        id: "M-GUARD",
        preconditions: { op: "fact", key: "go", label: "go" },
        overrides: [
          {
            targetRuleId: "T-GUARDED",
            reason: "lexSpecialis",
            kind: "modify",
            modification: { preActivation: { additionalPreconditions: { op: "fact", key: "extraGate", label: "gate" } } },
          },
        ],
      }),
      makeTestRule({
        id: "T-GUARDED",
        preconditions: { op: "fact", key: "go", label: "go" },
      }),
    ]),
    "2026-06-01",
    { go: true, extraGate: false },
  );
  assert.equal(atk1bRep.results.find((r) => r.ruleId === "T-GUARDED")!.epistemicTruth, "unknown");
  assert.equal(atk1bRep.ruleDependencyTruths!.get("T-GUARDED")!.conditionsSatisfied, "unknown");

  // 4) [HIGH-2] `legalEffectObtained` preserves `L1 ⊑_p L2 ⊑_p L3` when postActivation `validityOverride: void` blocks `E`
  const jD = institutionalFactKey("j_e_mono", ["x"]);
  const eMonoRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "R-BASE-E",
        preconditions: { op: "fact", key: "go", label: "go" },
      }),
      makeTestRule({
        id: "R-POST-VOID",
        preconditions: { op: "fact", key: "go", label: "go" },
        overrides: [
          {
            targetRuleId: "R-BASE-E",
            reason: "mandatoryProvision",
            kind: "modify",
            modification: { postActivation: { validityOverride: { kind: "void", reason: "강행 무효" } } },
          },
        ],
      }),
      makeTestRule({
        id: "R-DEP-E",
        preconditions: { op: "ruleEffective", ruleId: "R-BASE-E", dependency: "legalEffectObtained", label: "E" },
        conclusions: [jD],
      }),
    ]),
    "2026-06-01",
    { go: true },
  );
  const jDSt = eMonoRep.judgments!.get(canonicalJudgmentKey(jD))!;
  assert.notEqual(judgmentValuePresence(jDSt.epistemic).val, "true", "L1 MUST NOT be true when L3 is false");
  assert.equal(judgmentValuePresence(jDSt.pleadingClosure).val, "false");
  assert.equal(eMonoRep.results.find((r) => r.ruleId === "R-DEP-E")!.finalEffective, false);

  // 5) [TEST C — MEDIUM] `finalDepOpts` includes `judgmentTruths` so post-WFS `computedValues` resolve judgment-conditional outputs
  const jQ = institutionalFactKey("j_q_r3", ["x"]);
  const testCRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({ id: "R-Q1", preconditions: { op: "fact", key: "go", label: "go" }, conclusions: [jQ] }),
      makeTestRule({
        id: "R-Q2",
        preconditions: { op: "fact", key: "go", label: "go" },
        quantitativeOutputs: {
          amt: {
            label: "금액",
            unit: "KRW",
            expr: {
              op: "if",
              condition: { op: "judgment", key: jQ, label: "jQ" },
              thenExpr: { op: "const", value: 500 },
              elseExpr: { op: "const", value: 0 },
            },
          },
        },
      }),
    ]),
    "2026-06-01",
    { go: true },
  );
  assert.equal(testCRep.results.find((r) => r.ruleId === "R-Q2")!.computedValues.amt?.value, 500);

  // 6) [MEDIUM-1] `stipulated: "unknown"` on `actValidity` keeps unproduced `expectedValidityKind`s `"unknown"` (never simultaneously `"false"`)
  const actUnk = actValidityKey("clause_unk_r3");
  const avUnkRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "R-NOT-VOID",
        preconditions: { op: "not", arg: { op: "judgment", key: actUnk, expectedValidityKind: "void", label: "무효 아님" } },
      }),
      makeTestRule({
        id: "R-NOT-VALID",
        preconditions: { op: "not", arg: { op: "judgment", key: actUnk, expectedValidityKind: "valid", label: "유효 아님" } },
      }),
    ]),
    "2026-06-01",
    {},
    {},
    { stipulatedJudgments: [{ key: actUnk, value: "unknown" }] },
  );
  assert.equal(avUnkRep.results.find((r) => r.ruleId === "R-NOT-VOID")!.finalEffective, false);
  assert.equal(avUnkRep.results.find((r) => r.ruleId === "R-NOT-VALID")!.finalEffective, false);

  // 7) [LOW-1] `computeEffectiveFromHull` suppresses producer `temporalEffect` dates when stipulated `"false"`
  const jTemp = institutionalFactKey("temp_stip_false", ["x"]);
  const low1Rep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({
        id: "R-TEMP-PROD",
        preconditions: { op: "fact", key: "go", label: "go" },
        temporalEffect: { kind: "nextDayZeroHour", anchorEventKeys: ["evDate"], label: "익일 0시" },
        conclusions: [jTemp],
      }),
    ]),
    createEventTimeline("2026-06-05", { evDate: "2026-06-01" }),
    { go: true },
    {},
    { stipulatedJudgments: [{ key: jTemp, value: "false" }] },
  );
  assert.equal(low1Rep.judgments!.get(canonicalJudgmentKey(jTemp))!.effectiveFrom, undefined);

  // 8) [LOW-2] Gate 2 runs `validateValueExprAst` on `conclusions` (`kind: "measure"`) catching undeclared `param`
  const low2Diags = lintStatutePackage(
    makePkg([
      makeTestRule({
        id: "R-MEAS-UNDECL-PARAM",
        conclusions: [
          {
            kind: "measure",
            measureId: "bad_m",
            args: ["x"],
            unit: "KRW",
            aggregation: "sum",
            expr: { op: "param", key: "ghostParam", label: "미선언 파라미터" },
          },
        ],
      }),
    ]),
  );
  assert.ok(low2Diags.some((d) => d.code === "UNDECLARED_PARAM_REFERENCE" && d.ruleId === "R-MEAS-UNDECL-PARAM"));
});

test("5.19 v0.7 S1B Round 4 Adversarial Regressions (param ruleEffective K3 interval & epistemic-WFS mutual fixed-point)", () => {
  const baseSourceTexts = [
    {
      id: "TEST-SRC-1",
      statuteId: "KR-TEST",
      statuteTitle: "테스트 법률",
      articlePath: "제1조 제1항",
      rank: "statute" as const,
      effectiveFrom: "2020-01-01" as const,
      effectiveTo: null,
      verbatimText: "임대인은 정당한 사유 없이 계약을 해지하지 못한다.",
      verbatimHash: sha256Verbatim("임대인은 정당한 사유 없이 계약을 해지하지 못한다."),
    },
  ];
  const makePkg = (rules: ReadonlyArray<StatutoryRule>, slug = "syn_r4"): StatutePackage => ({
    lawSlug: slug,
    statuteId: "KR-TEST",
    title: "Round 4 적대적 회귀 테스트 법령",
    regime: "protectiveTeleological",
    sourceTexts: baseSourceTexts,
    rules,
  });

  // 1-2) [6960c3af HIGH-3] `ValueExpr.if` inside `rule.parameters` embedding `ruleEffective` is rejected
  //      fail-closed at runtime in both `wfs_solver` and `judgment_wfs` (matching Gate 2 validator.ts:828-830)!
  const jParamTrue = institutionalFactKey("j_param_true_r4", ["x"]);
  assert.throws(
    () =>
      evaluatePackageDetailed(
        makePkg([
          makeTestRule({ id: "R-TRUE", preconditions: { op: "fact", key: "go", label: "go" } }),
          makeTestRule({
            id: "R-PARAM-TRUE",
            parameters: {
              p: {
                op: "if",
                condition: { op: "ruleEffective", ruleId: "R-TRUE", label: "R-TRUE 활성" },
                thenExpr: { op: "const", value: 10 },
                elseExpr: { op: "const", value: 0 },
              },
            },
            preconditions: {
              op: "cmpExpr",
              left: { op: "param", key: "p", label: "p" },
              comparator: "==",
              right: { op: "const", value: 10 },
              label: "p == 10",
            },
            conclusions: [jParamTrue],
          }),
        ]),
        "2026-06-01",
        { go: true },
      ),
    /NON_MONOTONIC_RULE_EFFECTIVE_IN_VALUE_EXPR/,
    "Runtime WFS must enforce Gate 2 invariant rejecting ruleEffective inside rule.parameters",
  );

  // 3) [5416a25d Counterexample 1 & 2] Mutual fixed-point between epistemic `C` and WFS `E` (`legalEffectObtained -> conditionsSatisfied`)
  const jChain = institutionalFactKey("j_chain_r4", ["x"]);
  const mKey = measureKey("q_amt_r4", ["x"], "KRW", "sum");
  const ifCondExpr = {
    op: "if" as const,
    condition: { op: "ruleEffective" as const, ruleId: "R-DEP-E", dependency: "conditionsSatisfied" as const, label: "R-DEP-E C" },
    thenExpr: { op: "const" as const, value: 100 },
    elseExpr: { op: "const" as const, value: 0 },
  };
  const cxRep = evaluatePackageDetailed(
    makePkg([
      makeTestRule({ id: "R-BASE-E", preconditions: { op: "fact", key: "go", label: "go" } }),
      makeTestRule({
        id: "R-POST-VOID",
        preconditions: { op: "fact", key: "go", label: "go" },
        overrides: [
          {
            targetRuleId: "R-BASE-E",
            reason: "mandatoryProvision",
            kind: "modify",
            modification: { postActivation: { validityOverride: { kind: "void", reason: "강행 무효" } } },
          },
        ],
      }),
      makeTestRule({
        id: "R-DEP-E",
        preconditions: { op: "ruleEffective", ruleId: "R-BASE-E", dependency: "legalEffectObtained", label: "R-BASE-E E" },
      }),
      makeTestRule({
        id: "R-CHAIN-C",
        preconditions: { op: "ruleEffective", ruleId: "R-DEP-E", dependency: "conditionsSatisfied", label: "R-DEP-E C" },
        conclusions: [jChain],
      }),
      makeTestRule({
        id: "R-Q",
        preconditions: { op: "fact", key: "go", label: "go" },
        quantitativeOutputs: { amt: { label: "금액", unit: "KRW", expr: ifCondExpr } },
        conclusions: [
          {
            kind: "measure",
            measureId: "q_amt_r4",
            args: ["x"],
            unit: "KRW",
            aggregation: "sum",
            expr: ifCondExpr,
          },
        ],
      }),
    ]),
    "2026-06-01",
    { go: true },
  );
  const rChain = cxRep.results.find((r) => r.ruleId === "R-CHAIN-C")!;
  assert.equal(cxRep.ruleDependencyTruths!.get("R-DEP-E")!.conditionsSatisfied, "unknown");
  assert.equal(rChain.finalEffective, false, "Counterexample 1: R-CHAIN-C must NOT fire on stale pre-void C");
  assert.equal(rChain.overrideStatus, "EPISTEMICALLY_UNDECIDED");
  assert.equal(rChain.epistemicTruth, "unknown");
  assert.equal(
    judgmentValuePresence(cxRep.judgments!.get(canonicalJudgmentKey(jChain))!.pleadingClosure).val,
    "unknown",
    "Counterexample 1: jChain pleadingClosure must agree with R-CHAIN-C",
  );
  const rQ = cxRep.results.find((r) => r.ruleId === "R-Q")!;
  assert.equal(rQ.computedValues.amt?.status, "unknown", "Counterexample 2: computedValues.amt must be unknown");
  const mState = cxRep.judgments!.get(canonicalJudgmentKey(mKey))!;
  assert.equal(mState.pleadingClosure.kind, "measure");
  if (mState.pleadingClosure.kind === "measure") {
    assert.deepEqual(
      mState.pleadingClosure.amount.val,
      { lo: 0n, hi: 100n },
      "Counterexample 2: measure conclusion must preserve exact AFT interval [0, 100] from if(unknown, 100, 0)",
    );
    assert.equal(mState.pleadingClosure.amount.canErr, false);
  }
});

test("5.20 v0.7 S1C: CoreProgram multi-rule conformance, AFT cmpExpr interval precision, RULE-HL-6-2 Judgment migration & Gate 2 legacy lint", () => {
  // 1) AFT `evalValueExprApprox` in `cmpExpr`: 6% rent increase with missing ordinance (`undefined`) is DEFINITELY FALSE
  //    (exceeds 5% statutory ceiling regardless of unknown ordinance), while 3% remains UNKNOWN!
  const tlRent = createEventTimeline("2026-06-01", { lastRentAgreementOrIncreaseDate: "2025-05-01" });
  const r7_1 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-7-1")!;
  const res6Pct = evaluateRule(
    r7_1,
    { currentRentWon: 1_000_000, requestedRentWon: 1_060_000 },
    { "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" } },
    { timeline: tlRent, tables: hlMod.pkg.tables },
  );
  const res3Pct = evaluateRule(
    r7_1,
    { currentRentWon: 1_000_000, requestedRentWon: 1_030_000 },
    { "HL-SLOT-7-1-INAPPROPRIATE-RENT": { kind: "proved", std: "highProbability" } },
    { timeline: tlRent, tables: hlMod.pkg.tables },
  );
  assert.equal(res6Pct.epistemicTruth, "false", "AFT interval cap [−∞, 1,050,000] must refute 1,060,000 even with missing ordinance");
  assert.equal(res6Pct.adjudicativeTruth, "false");
  assert.equal(res6Pct.burdenResolvedActive, false);
  assert.equal(res3Pct.epistemicTruth, "unknown", "3% within statutory 5% must remain unknown when ordinance is missing");

  // 2) Zero legacy `op: "ruleEffective"` in ALL registered Korean laws (`RULE-HL-6-2` migrated to Typed Judgment `implied_lease_renewal`)
  const allRegistered = [civilMod, hlMod, decMod];
  const allRules = allRegistered.flatMap((m) => m.pkg.rules);
  for (const mod of allRegistered) {
    const legacyWarnings = lintStatutePackage(
      mod.pkg,
      allRules.filter((r) => !mod.pkg.rules.includes(r)),
    ).filter((d) => d.code === "LEGACY_RULE_EFFECTIVE_DEPENDENCY");
    assert.equal(
      legacyWarnings.length,
      0,
      `Registered law '${mod.lawSlug}' must have 0 LEGACY_RULE_EFFECTIVE_DEPENDENCY warnings`,
    );
  }
  const impliedRep = evaluatePackageDetailed(
    hlMod.pkg,
    createEventTimeline("2026-06-01", { leaseExpiryDate: "2026-01-31" }),
    {
      landlordNotifiedIn6To2Months: false,
      tenantNotifiedBefore2Months: false,
      overdueRentMonths: 0,
      renewedByImpliedRenewal: false,
      tenantDemandedRenewal: false,
      tenantSentTerminationNotice: false,
    },
    { "HL-SLOT-6-3-MATERIAL-BREACH": { kind: "disproved", std: "highProbability" } },
  );
  const impliedKey = canonicalJudgmentKey(
    institutionalFactKey("implied_lease_renewal", ["tenant", "landlord", "house"]),
  );
  assert.equal(judgmentValuePresence(impliedRep.judgments!.get(impliedKey)!.epistemic).val, "true");
  assert.equal(impliedRep.results.find((r) => r.ruleId === "RULE-HL-6-2")!.finalEffective, true);

  // Gate 2 emits `LEGACY_RULE_EFFECTIVE_DEPENDENCY` warning on a synthetic legacy rule
  const legacyRulePkg: StatutePackage = {
    lawSlug: "syn_legacy_warn",
    statuteId: "SYN-LEG",
    title: "레거시 경고 테스트",
    regime: "civilFlexible",
    sourceTexts: civilMod.pkg.sourceTexts,
    rules: [
      makeTestRule({ id: "R-LEG-1", source: civilMod.pkg.rules[0]!.source }),
      makeTestRule({
        id: "R-LEG-2",
        source: civilMod.pkg.rules[0]!.source,
        preconditions: { op: "ruleEffective", ruleId: "R-LEG-1", label: "레거시 참조" },
      }),
    ],
  };
  assert.ok(
    lintStatutePackage(legacyRulePkg).some(
      (d) => d.code === "LEGACY_RULE_EFFECTIVE_DEPENDENCY" && d.severity === "warning" && d.ruleId === "R-LEG-2",
    ),
  );

  // 3) Multi-rule `CoreProgram` projector emits ZERO legacy `EvalInt`/`CondEval` and shares ONE CoreProgram across all 4 cross-domain vectors
  const confArt = projectConformanceToLean4(allRegistered);
  assert.ok(!confArt.content.includes("EvalInt") && !confArt.content.includes("CondEval"));
  const hlLean = projectToLean4(hlMod.pkg).artifact.content;
  assert.ok(!hlLean.includes("EvalInt") && !hlLean.includes("CondEval") && hlLean.includes("import LexKernel.Semantics.Approx"));
  assert.ok(confArt.content.includes("def coreProg_cross_domain_licensing_6"));
  assert.ok(!confArt.content.includes("def coreProg_cross_domain_licensing_7"), "All 4 cross-domain vectors must share one statute-level CoreProgram");
  assert.ok(confArt.content.includes("core_conformance_HL_CORE_MULTIPATH_OPPOSING_POWER_AND_PRIORITY"));
  assert.ok(confArt.content.includes("core_conformance_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER"));

  // 4) `CoreProgram` projector fail-closed guards (unknown rule, duplicate rule, in-slice modify, legacy ruleEffective, oracle mismatch)
  assert.throws(
    () =>
      projectConformanceToLean4(allRegistered, {
        includeCrossDomainFixture: false,
        extraCoreBundles: [
          {
            bundleId: "bad_unknown",
            description: "unknown rule",
            packages: [hlMod.pkg],
            vectors: [{ vectorId: "V_BAD_UNK", description: "bad", ruleIds: ["RULE-GHOST"], facts: {} }],
          },
        ],
      }),
    /Unknown ruleId/,
  );
  assert.throws(
    () =>
      projectConformanceToLean4(allRegistered, {
        includeCrossDomainFixture: false,
        extraCoreBundles: [
          {
            bundleId: "bad_legacy",
            description: "legacy ruleEffective rejected",
            packages: [legacyRulePkg],
            vectors: [
              { vectorId: "V_BAD_LEG", description: "bad", ruleIds: ["R-LEG-1", "R-LEG-2"], facts: {} },
            ],
          },
        ],
      }),
    /forbids legacy op:"ruleEffective"/,
  );
  const licBundle = buildCrossDomainLicensingBundle();
  assert.throws(
    () =>
      projectConformanceToLean4([], {
        includeCrossDomainFixture: false,
        extraCoreBundles: [
          {
            ...licBundle,
            vectors: [
              {
                ...licBundle.vectors[0]!,
                vectorId: "V_BAD_ORACLE",
                expected: { epistemic: { rules: { "RULE-LIC-OPERATE": "true" } } },
              },
            ],
          },
        ],
      }),
    /oracle mismatch/,
  );
});

test("5.21 v0.7 S1C Round 1 Adversarial Regressions (CoreProgram Hohfeld/rebut/guardedFallback/ProofStd/stip, AFT param & overflow, Art 6 chain)", () => {
  const mkSrc = (id: string, text: string) => ({
    id,
    statuteId: "KR-R1-TEST",
    statuteTitle: "S1C Round 1 회귀 법령",
    articlePath: "제1조",
    rank: "statute" as const,
    effectiveFrom: "2020-01-01" as const,
    effectiveTo: null,
    verbatimText: text,
    verbatimHash: sha256Verbatim(text),
  });
  const baseSrc = mkSrc("R1-SRC-1", "테스트 조문 원문");
  const baseSpan = {
    sourceRecordId: baseSrc.id,
    statuteId: baseSrc.statuteId,
    articlePath: baseSrc.articlePath,
    effectiveFrom: baseSrc.effectiveFrom,
    effectiveTo: baseSrc.effectiveTo,
    verbatimHash: baseSrc.verbatimHash,
  };
  const mkRule = (over: Partial<StatutoryRule> & { id: string }): StatutoryRule => ({
    title: over.id,
    rank: "statute",
    regime: "civilFlexible",
    source: baseSpan,
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "go", label: "go" },
    effect: { kind: "claim", holder: "tenant", counterparty: "landlord", action: actionTerm("pay_fee", "do") },
    validityEffect: null,
    koreanSummaryTemplate: over.id,
    ...over,
  });
  const mkPkg = (rules: ReadonlyArray<StatutoryRule>, slug = "r1_reg"): StatutePackage => ({
    lawSlug: slug,
    statuteId: "KR-R1-TEST",
    title: "S1C Round 1 회귀",
    regime: "civilFlexible",
    sourceTexts: [baseSrc],
    rules,
  });

  // 1) [CRITICAL-1 & HIGH-3] Hohfeld opposite `noRight` rebutting `claim` emits BOTH indices in CoreProgram,
  //    and legacy rule-targeted `ov.kind === "rebut"` without targetJudgmentKey lowers to `excludes`!
  const claimEffect = {
    kind: "claim" as const,
    holder: "tenant",
    counterparty: "landlord",
    action: actionTerm("pay_fee", "do"),
  };
  const noRightEffect = {
    kind: "noRight" as const,
    bearer: "tenant",
    counterparty: "landlord",
    action: actionTerm("pay_fee", "do"),
  };
  const hohfeldPkg = mkPkg([
    mkRule({ id: "R-CLAIM", effect: claimEffect, conclusions: [juralPositionKey(claimEffect)] }),
    mkRule({ id: "R-NORIGHT", effect: noRightEffect, rebuts: [juralPositionKey(noRightEffect)] }),
    mkRule({
      id: "R-LEGACY-REB",
      rank: "presidentialDecree",
      overrides: [{ targetRuleId: "R-CLAIM", reason: "lexSpecialis", kind: "rebut" }],
    }),
  ]);
  const compiledHohfeld = compileCoreProgramSlice("testHohfeld", [hohfeldPkg], ["R-CLAIM", "R-NORIGHT", "R-LEGACY-REB"]);
  const claimJIdx = compiledHohfeld.judgmentIndexByKey.get(canonicalJudgmentKey(juralPositionKey(claimEffect)));
  assert.notEqual(claimJIdx, undefined, "claim juralPosition must be indexed");
  assert.ok(
    compiledHohfeld.leanProgramDef.includes(`rebuts      := [${claimJIdx},`) ||
      compiledHohfeld.leanProgramDef.includes(`rebuts      := [${claimJIdx}]`) ||
      compiledHohfeld.leanProgramDef.includes(`, ${claimJIdx}]`),
    "R-NORIGHT rebutting noRight MUST emit contradicting claim jIdx into CoreProgram rebuts",
  );
  assert.ok(
    compiledHohfeld.leanProgramDef.includes("excludes    := [0]"),
    "Legacy rule-targeted ov.kind==='rebut' without targetJudgmentKey MUST lower to excludes (rank-ignoring defeat)",
  );

  // 2) [CRITICAL-2 & HIGH-4] cmpExpr with slot (direct or via param) fails closed; pure-param cmpExpr projects cleanly;
  //    non-dynamic guardedFallback ALWAYS lowers structurally (preserving inner burdenOfProof)!
  const slotDef = {
    slotId: "R1-SLOT",
    label: "슬롯",
    sourceRecordId: baseSrc.id,
    proofStandard: "highProbability" as const,
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
  };
  const badCmpSlotPkg = mkPkg([
    mkRule({
      id: "R-CMP-SLOT",
      slots: [slotDef],
      preconditions: {
        op: "cmpExpr",
        left: {
          op: "if",
          condition: { op: "slot", slotId: "R1-SLOT", label: "s" },
          thenExpr: { op: "const", value: 1 },
          elseExpr: { op: "const", value: 0 },
        },
        comparator: "==",
        right: { op: "const", value: 1 },
        label: "slot in cmpExpr",
      },
    }),
  ]);
  assert.throws(
    () => compileCoreProgramSlice("badSlot", [badCmpSlotPkg], ["R-CMP-SLOT"]),
    /dynamic judgment\/slot\/ruleEffective/,
  );

  const guardedWithBurdenPkg = mkPkg([
    mkRule({
      id: "R-GF-BURDEN",
      parameters: { cap: { op: "const", value: 100 } },
      preconditions: {
        op: "and",
        args: [
          {
            op: "guardedFallback",
            label: "gf with burden",
            canonicalKeys: ["canon"],
            disablePolicy: "anyPresentDisablesFallback",
            primary: {
              op: "fact",
              key: "canon",
              label: "canon",
              burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "highProbability" },
            },
            fallback: { op: "fact", key: "fb", label: "fb" },
          },
          {
            op: "cmpExpr",
            left: { op: "factNum", key: "req", label: "req" },
            comparator: "<=",
            right: { op: "param", key: "cap", label: "cap" },
            label: "req <= cap",
          },
        ],
      },
    }),
  ]);
  const compiledGf = compileCoreProgramSlice("testGf", [guardedWithBurdenPkg], ["R-GF-BURDEN"]);
  assert.ok(
    compiledGf.leanProgramDef.includes("__guard:R-GF-BURDEN:") &&
      compiledGf.leanProgramDef.includes('(.atom (.fact "canon" (some "tenant") (some .constitutive)))'),
    "Non-dynamic guardedFallback MUST lower structurally to preserve inner burdenOfProof",
  );
  const gfProj = projectConformanceToLean4([], {
    includeCrossDomainFixture: false,
    extraCoreBundles: [
      {
        bundleId: "gf_param",
        description: "guardedFallback burden + pure param cmpExpr",
        packages: [guardedWithBurdenPkg],
        vectors: [
          {
            vectorId: "V_GF_PARAM_OK",
            description: "unproven canon fails L2/L3 while req<=param(cap) holds",
            ruleIds: ["R-GF-BURDEN"],
            facts: { canon: { kind: "unproven", burdenBearer: "tenant", std: "highProbability" }, req: 80 },
            expected: {
              epistemic: { rules: { "R-GF-BURDEN": "unknown" } },
              adjudicative: { rules: { "R-GF-BURDEN": "false" } },
              pleadingClosure: { rules: { "R-GF-BURDEN": "false" } },
            },
          },
        ],
      },
    ],
  });
  assert.ok(gfProj.content.includes("core_conformance_V_GF_PARAM_OK"));

  // 3) [HIGH-1 & LOW-1] Shared fact & slot with differing per-occurrence ProofStandards get scoped envKeys!
  const multiStdPkg = mkPkg([
    mkRule({
      id: "R-STD-LOW",
      slots: [slotDef],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "sharedEv", label: "ev", requiredProofStandard: "primaFacie", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "primaFacie" } },
          { op: "slot", slotId: "R1-SLOT", label: "s", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "primaFacie" } },
        ],
      },
    }),
    mkRule({
      id: "R-STD-HIGH",
      slots: [slotDef],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "sharedEv", label: "ev", requiredProofStandard: "beyondReasonableDoubt", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "beyondReasonableDoubt" } },
          { op: "slot", slotId: "R1-SLOT", label: "s", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "beyondReasonableDoubt" } },
        ],
      },
    }),
  ]);
  const multiStdProj = projectConformanceToLean4([], {
    includeCrossDomainFixture: false,
    extraCoreBundles: [
      {
        bundleId: "multi_std",
        description: "shared fact & slot differing ProofStandards",
        packages: [multiStdPkg],
        vectors: [
          {
            vectorId: "V_MULTI_STD",
            description: "primaFacie satisfies R-STD-LOW but fails R-STD-HIGH",
            ruleIds: ["R-STD-LOW", "R-STD-HIGH"],
            facts: { sharedEv: { kind: "proved", std: "primaFacie" } },
            slotInputs: { "R1-SLOT": { kind: "proved", std: "primaFacie" } },
            expected: {
              epistemic: { rules: { "R-STD-LOW": "true", "R-STD-HIGH": "unknown" } },
              adjudicative: { rules: { "R-STD-LOW": "true", "R-STD-HIGH": "false" } },
              pleadingClosure: { rules: { "R-STD-LOW": "true", "R-STD-HIGH": "false" } },
            },
          },
        ],
      },
    ],
  });
  assert.ok(multiStdProj.content.includes('"sharedEv@primaFacie"'));
  assert.ok(multiStdProj.content.includes('"sharedEv@beyondReasonableDoubt"'));
  assert.ok(multiStdProj.content.includes('"R1-SLOT@primaFacie"'));
  assert.ok(multiStdProj.content.includes('"R1-SLOT@beyondReasonableDoubt"'));

  // 4) [HIGH-2] stipulatedJudgments canonicalGuardKeys respected in CaseEnv.stipulated & normValid stipulation rejected!
  const jStip = institutionalFactKey("stip_target", ["x"]);
  const stipPkg = mkPkg([
    mkRule({ id: "R-STIP-PROD", preconditions: { op: "fact", key: "canonKey", label: "canon" }, conclusions: [jStip] }),
    mkRule({ id: "R-STIP-CONS", preconditions: { op: "judgment", key: jStip, label: "jStip" } }),
  ]);
  const stipProj = projectConformanceToLean4([], {
    includeCrossDomainFixture: false,
    extraCoreBundles: [
      {
        bundleId: "stip_guard",
        description: "canonicalGuardKeys blocks stipulation in Lean CaseEnv",
        packages: [stipPkg],
        vectors: [
          {
            vectorId: "V_STIP_GUARD_BLOCKED",
            description: "canonKey=false disables stipulation jStip=true",
            ruleIds: ["R-STIP-PROD", "R-STIP-CONS"],
            facts: { canonKey: false },
            stipulatedJudgments: [{ key: jStip, value: "true", canonicalGuardKeys: ["canonKey"] }],
            expected: {
              epistemic: { rules: { "R-STIP-PROD": "false", "R-STIP-CONS": "false" } },
              adjudicative: { rules: { "R-STIP-PROD": "false", "R-STIP-CONS": "false" } },
              pleadingClosure: { rules: { "R-STIP-PROD": "false", "R-STIP-CONS": "false" } },
            },
          },
        ],
      },
    ],
  });
  assert.ok(stipProj.content.includes("stipulated := fun _ => none"), "Blocked stipulation must NOT be emitted into Lean CaseEnv.stipulated");
  assert.throws(
    () =>
      projectConformanceToLean4([], {
        includeCrossDomainFixture: false,
        extraCoreBundles: [
          {
            bundleId: "bad_normvalid_stip",
            description: "normValid stipulation rejected",
            packages: [stipPkg],
            vectors: [
              {
                vectorId: "V_BAD_NV_STIP",
                description: "forbids stipulating normValid",
                ruleIds: ["R-STIP-PROD"],
                facts: { canonKey: true },
                stipulatedJudgments: [{ key: normValidKey("R-STIP-PROD"), value: "false" }],
              },
            ],
          },
        ],
      }),
    /forbids stipulating normValid/,
  );

  // 5) [CRITICAL-3 & MEDIUM-1] Unified AFT `ApproxResult<ApproxInt>` across `rule.parameters`, `if(mayErr)`, & `SAFE_INT_OVERFLOW`
  const paramAftPkg = mkPkg([
    mkRule({
      id: "R-PARAM-AFT",
      parameters: {
        zeroMul: { op: "mul", args: [{ op: "const", value: 0 }, { op: "factNum", key: "unkX", label: "unkX" }] },
        boundedIf: {
          op: "if",
          condition: { op: "fact", key: "unkCond", label: "unkCond" },
          thenExpr: { op: "const", value: 5 },
          elseExpr: { op: "const", value: 10 },
        },
      },
      preconditions: {
        op: "and",
        args: [
          { op: "cmpExpr", left: { op: "param", key: "zeroMul", label: "0*x" }, comparator: "==", right: { op: "const", value: 0 }, label: "0*x == 0" },
          { op: "cmpExpr", left: { op: "param", key: "boundedIf", label: "[5,10]" }, comparator: "<=", right: { op: "const", value: 12 }, label: "[5,10] <= 12" },
        ],
      },
      quantitativeOutputs: {
        hugeProd: {
          label: "safe int overflow check",
          unit: "KRW",
          expr: { op: "mul", args: [{ op: "const", value: 1_000_000_001 }, { op: "const", value: 100_000_001 }] },
        },
      },
    }),
  ]);
  const paramAftRep = evaluatePackageDetailed(paramAftPkg, "2026-06-01", {});
  const rParamAft = paramAftRep.results.find((r) => r.ruleId === "R-PARAM-AFT")!;
  assert.equal(rParamAft.epistemicTruth, "true", "0*unknown==0 AND [5,10]<=12 via rule.parameters MUST be true (1:1 with Lean)");
  assert.equal(rParamAft.finalEffective, true);
  assert.equal(rParamAft.computedValues.hugeProd?.status, "error", "Exact BigInt product > MAX_SAFE_INTEGER MUST fail closed with SAFE_INT_OVERFLOW");
  assert.equal(rParamAft.computedValues.hugeProd?.error, "SAFE_INT_OVERFLOW");

  const mayErrIfExpr = {
    op: "if" as const,
    condition: {
      op: "cmpExpr" as const,
      left: { op: "divFloor" as const, numerator: { op: "const" as const, value: 10 }, denominator: { op: "factNum" as const, key: "x", label: "x" } },
      comparator: "<=" as const,
      right: { op: "const" as const, value: 5 },
      label: "10/x <= 5",
    },
    thenExpr: { op: "const" as const, value: 10 },
    elseExpr: { op: "const" as const, value: 10 },
  };
  const mayErrApprox = evalValueExprApprox(mayErrIfExpr, { facts: {} });
  assert.deepEqual(mayErrApprox.approx.val, { lo: 10n, hi: 10n });
  assert.equal(mayErrApprox.approx.canErr, true);
  const mayErrScalar = evalValueExpr(mayErrIfExpr, { facts: {} });
  assert.equal(mayErrScalar.status, "unknown", "mayErr if-expr MUST be status:'unknown' (NOT definitelyErr 'error' or unsound 'known')");
  assert.equal(mayErrScalar.approx?.canErr, true);
  assert.deepEqual(mayErrScalar.approx?.val, { lo: 10n, hi: 10n });

  // 6) [5416a25d HIGH-1] Housing Lease Art. 6(1)->6(2)->6-2 Judgment chain blocks coarse bypass & Gate 2 UNSAFE_FALLBACK_OR
  const art6BypassRep = evaluatePackageDetailed(
    hlMod.pkg,
    createEventTimeline("2026-08-01", { leaseExpiryDate: "2026-01-31", terminationNoticeReceiptDate: "2026-04-01" }),
    {
      landlordNotifiedIn6To2Months: true, // Art. 6(1) definitively FALSE!
      tenantNotifiedBefore2Months: false,
      overdueRentMonths: 0,
      renewedByImpliedRenewal: true, // coarse bypass attempt MUST be blocked by guardedFallback!
      tenantSentTerminationNotice: true,
    },
  );
  assert.equal(art6BypassRep.results.find((r) => r.ruleId === "RULE-HL-6-1")!.finalEffective, false);
  assert.equal(art6BypassRep.results.find((r) => r.ruleId === "RULE-HL-6-2")!.finalEffective, false, "Art. 6(2) MUST block renewedByImpliedRenewal bypass");
  assert.equal(art6BypassRep.results.find((r) => r.ruleId === "RULE-HL-6_2-1")!.finalEffective, false, "Art. 6-2 MUST block renewedByImpliedRenewal bypass");

  const unsafeOrPkg = mkPkg([
    mkRule({
      id: "R-UNSAFE-OR",
      preconditions: {
        op: "or",
        args: [
          { op: "judgment", key: jStip, label: "jStip" },
          { op: "fact", key: "coarseFallback", label: "coarse" },
        ],
      },
    }),
  ]);
  const lintUnsafe = lintStatutePackage(unsafeOrPkg);
  assert.ok(
    lintUnsafe.some((d) => d.code === "UNSAFE_FALLBACK_OR" && d.ruleId === "R-UNSAFE-OR"),
    "Gate 2 must flag bare op:'or' mixing judgment and coarse fact outside guardedFallback",
  );
});

test("5.22 v0.7 S1C Round 2 Adversarial Regressions (AFT parameterMods canErr/intervals, chained rule.parameters, @-collision-free CoreProgram, ComputedValueResult.interval)", () => {
  const mkSrc = (id: string, rank: StatutoryRule["rank"] = "statute") => ({
    id,
    statuteId: "KR-R2-TEST",
    statuteTitle: "S1C Round 2 회귀 법령",
    articlePath: "제1조",
    rank,
    effectiveFrom: "2020-01-01" as const,
    effectiveTo: null,
    verbatimText: "테스트 조문 원문",
    verbatimHash: sha256Verbatim("테스트 조문 원문"),
  });
  const baseSrc = mkSrc("R2-SRC-1");
  const constSrc = mkSrc("R2-SRC-CONST", "constitution");
  const spanOf = (s: ReturnType<typeof mkSrc>) => ({
    sourceRecordId: s.id,
    statuteId: s.statuteId,
    articlePath: s.articlePath,
    effectiveFrom: s.effectiveFrom,
    effectiveTo: s.effectiveTo,
    verbatimHash: s.verbatimHash,
  });
  const mkRule = (over: Partial<StatutoryRule> & { id: string }): StatutoryRule => ({
    title: over.id,
    rank: "statute",
    regime: "civilFlexible",
    source: spanOf(over.rank === "constitution" ? constSrc : baseSrc),
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "go", label: "go" },
    effect: { kind: "claim", holder: "tenant", counterparty: "landlord", action: actionTerm("pay_r2", "do") },
    validityEffect: null,
    koreanSummaryTemplate: over.id,
    ...over,
  });
  const mkPkg = (rules: ReadonlyArray<StatutoryRule>, slug = "r2_reg"): StatutePackage => ({
    lawSlug: slug,
    statuteId: "KR-R2-TEST",
    title: "S1C Round 2 회귀",
    regime: "civilFlexible",
    sourceTexts: [baseSrc, constSrc],
    rules,
  });

  // 1) [HIGH-1 & MEDIUM-1] preActivation replace & capMin MUST preserve `canErr` (no true->false precision flip) & tight intervals!
  const divExpr = {
    op: "divFloor" as const,
    numerator: { op: "const" as const, value: 10 },
    denominator: { op: "factNum" as const, key: "x", label: "x" },
  };
  const zeroMulDivExpr = {
    op: "mul" as const,
    args: [{ op: "const" as const, value: 0 }, divExpr],
  };
  const mayErrCapExpr = {
    op: "if" as const,
    condition: {
      op: "cmpExpr" as const,
      left: divExpr,
      comparator: ">" as const,
      right: { op: "const" as const, value: 0 },
      label: "10/x > 0",
    },
    thenExpr: { op: "const" as const, value: 10 },
    elseExpr: { op: "const" as const, value: 10 },
  };
  const modCanErrPkg = mkPkg([
    mkRule({
      id: "R-TGT-REP",
      parameters: { p: { op: "const", value: 1 } },
      preconditions: {
        op: "cmpExpr",
        left: { op: "mul", args: [{ op: "const", value: 0 }, { op: "param", key: "p", label: "p" }] },
        comparator: "==",
        right: { op: "const", value: 0 },
        label: "0*p == 0",
      },
    }),
    mkRule({
      id: "R-MOD-REP",
      overrides: [
        {
          targetRuleId: "R-TGT-REP",
          reason: "lexSpecialis",
          kind: "modify",
          modification: { preActivation: { parameterMods: [{ outputKey: "p", strategy: "replace", expr: zeroMulDivExpr }] } },
        },
      ],
    }),
    mkRule({
      id: "R-TGT-CAP",
      parameters: { p: { op: "const", value: 1 } },
      preconditions: {
        op: "cmpExpr",
        left: { op: "mul", args: [{ op: "const", value: 0 }, { op: "param", key: "p", label: "p" }] },
        comparator: "==",
        right: { op: "const", value: 0 },
        label: "0*p == 0",
      },
    }),
    mkRule({
      id: "R-MOD-CAP",
      overrides: [
        {
          targetRuleId: "R-TGT-CAP",
          reason: "lexSpecialis",
          kind: "modify",
          modification: { preActivation: { parameterMods: [{ outputKey: "p", strategy: "capMin", expr: mayErrCapExpr }] } },
        },
      ],
    }),
  ]);
  const partialErrRep = evaluatePackageDetailed(modCanErrPkg, "2026-06-01", { go: true });
  const refinedErrRep = evaluatePackageDetailed(modCanErrPkg, "2026-06-01", { go: true, x: 0 });
  for (const rId of ["R-TGT-REP", "R-TGT-CAP"]) {
    assert.equal(partialErrRep.results.find((r) => r.ruleId === rId)!.epistemicTruth, "unknown", `${rId} must stay unknown when x omitted`);
    assert.equal(partialErrRep.results.find((r) => r.ruleId === rId)!.finalEffective, false, `${rId} must not be finalEffective when canErr`);
    assert.equal(refinedErrRep.results.find((r) => r.ruleId === rId)!.epistemicTruth, "false", `${rId} refines monotonically unknown -> false on x=0`);
  }

  // Tight intervals & cross-tier constitutional floorMax preserved under unknown lower-tier capMin
  const intervalModsPkg = mkPkg([
    mkRule({
      id: "R-INT-REP",
      parameters: { p: { op: "const", value: 1 } },
      preconditions: { op: "cmpExpr", left: { op: "param", key: "p", label: "p" }, comparator: ">=", right: { op: "const", value: 5 }, label: "p >= 5" },
    }),
    mkRule({
      id: "R-MOD-IF",
      overrides: [
        {
          targetRuleId: "R-INT-REP",
          reason: "lexSpecialis",
          kind: "modify",
          modification: {
            preActivation: {
              parameterMods: [
                {
                  outputKey: "p",
                  strategy: "replace",
                  expr: { op: "if", condition: { op: "fact", key: "unkFlag", label: "f" }, thenExpr: { op: "const", value: 5 }, elseExpr: { op: "const", value: 10 } },
                },
              ],
            },
          },
        },
      ],
    }),
    mkRule({
      id: "R-INT-TIER",
      parameters: { p: { op: "const", value: 120 } },
      preconditions: { op: "cmpExpr", left: { op: "param", key: "p", label: "p" }, comparator: ">=", right: { op: "const", value: 100 }, label: "p >= 100" },
      quantitativeOutputs: {
        outAmt: {
          label: "구간 출력",
          unit: "KRW",
          expr: { op: "if", condition: { op: "fact", key: "unkFlag", label: "f" }, thenExpr: { op: "const", value: 50 }, elseExpr: { op: "const", value: 120 } },
        },
      },
    }),
    mkRule({
      id: "R-CONST-FLOOR",
      rank: "constitution",
      overrides: [
        {
          targetRuleId: "R-INT-TIER",
          reason: "lexSuperior",
          kind: "modify",
          modification: {
            preActivation: { parameterMods: [{ outputKey: "p", strategy: "floorMax", constantValue: 100 }] },
            postActivation: { quantitativeMods: [{ outputKey: "outAmt", strategy: "floorMax", constantValue: 80 }] },
          },
        },
      ],
    }),
    mkRule({
      id: "R-STAT-UNKCAP",
      overrides: [
        {
          targetRuleId: "R-INT-TIER",
          reason: "lexSpecialis",
          kind: "modify",
          modification: {
            preActivation: { parameterMods: [{ outputKey: "p", strategy: "capMin", expr: { op: "factNum", key: "unkU", label: "u" } }] },
          },
        },
      ],
    }),
  ]);
  const intModsRep = evaluatePackageDetailed(intervalModsPkg, "2026-06-01", { go: true });
  assert.equal(intModsRep.results.find((r) => r.ruleId === "R-INT-REP")!.epistemicTruth, "true", "replace(if(unk,5,10)) >= 5 MUST be true");
  const rTier = intModsRep.results.find((r) => r.ruleId === "R-INT-TIER")!;
  assert.equal(rTier.epistemicTruth, "true", "Constitutional floorMax(100) MUST NOT be erased by lower-tier unknown capMin");
  assert.deepEqual(rTier.computedValues.outAmt?.interval, { lo: 80n, hi: 120n }, "LOW-1: ComputedValueResult.interval MUST preserve postActivation floorMax(80) on [50,120]");

  // 2) [HIGH-2] Chained `rule.parameters` (`b -> param("a")`, even in reverse declaration order) match Lean 1:1 across evaluateRule, WFS, & CoreProgram
  const chainedParamPkg = mkPkg([
    mkRule({
      id: "R-CHAIN",
      parameters: {
        b: { op: "add", args: [{ op: "param", key: "a", label: "a" }, { op: "const", value: 3 }] },
        a: { op: "const", value: 5 },
      },
      preconditions: {
        op: "cmpExpr",
        left: { op: "param", key: "b", label: "b" },
        comparator: "==",
        right: { op: "const", value: 8 },
        label: "b == 8",
      },
    }),
  ]);
  assert.equal(evaluateRule(chainedParamPkg.rules[0]!, {}).epistemicTruth, "true");
  const chainWfs = evaluatePackageDetailed(chainedParamPkg, "2026-06-01", {});
  assert.equal(chainWfs.results.find((r) => r.ruleId === "R-CHAIN")!.epistemicTruth, "true");
  const chainCoreProj = projectConformanceToLean4([], {
    includeCrossDomainFixture: false,
    extraCoreBundles: [
      {
        bundleId: "chained_param",
        description: "chained rule.parameters",
        packages: [chainedParamPkg],
        vectors: [
          {
            vectorId: "V_CHAIN_PARAM",
            description: "b = a + 3 == 8",
            ruleIds: ["R-CHAIN"],
            facts: {},
            expected: {
              epistemic: { rules: { "R-CHAIN": "true" } },
              adjudicative: { rules: { "R-CHAIN": "true" } },
              pleadingClosure: { rules: { "R-CHAIN": "true" } },
            },
          },
        ],
      },
    ],
  });
  assert.ok(chainCoreProj.content.includes("core_conformance_V_CHAIN_PARAM"));

  // 3) [MEDIUM-1] Collision-free multi-standard `@` scoping when literal fact/slot keys contain `@`
  const slotA = {
    slotId: "s",
    label: "s",
    sourceRecordId: baseSrc.id,
    proofStandard: "highProbability" as const,
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
  };
  const slotAt = {
    slotId: "s@primaFacie",
    label: "s@primaFacie",
    sourceRecordId: baseSrc.id,
    proofStandard: "highProbability" as const,
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
  };
  const atCollisionPkg = mkPkg([
    mkRule({
      id: "R-AT-1",
      slots: [slotA],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "a", label: "a", requiredProofStandard: "primaFacie", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "primaFacie" } },
          { op: "slot", slotId: "s", label: "s", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "primaFacie" } },
        ],
      },
    }),
    mkRule({
      id: "R-AT-2",
      slots: [slotA],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "a", label: "a", requiredProofStandard: "highProbability", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "highProbability" } },
          { op: "slot", slotId: "s", label: "s", burdenOfProof: { role: "constitutive", bearer: "tenant", standard: "highProbability" } },
        ],
      },
    }),
    mkRule({
      id: "R-AT-3",
      slots: [slotAt],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "a@primaFacie", label: "lit@" },
          { op: "slot", slotId: "s@primaFacie", label: "litS@" },
        ],
      },
    }),
  ]);
  const atCompiled = compileCoreProgramSlice("testAtCollision", [atCollisionPkg], ["R-AT-1", "R-AT-2", "R-AT-3"]);
  const factEnvKeys = atCompiled.factBindings.map((b) => b.envKey);
  const slotEnvKeys = atCompiled.slotBindings.map((b) => b.envKey);
  assert.equal(new Set(factEnvKeys).size, factEnvKeys.length, "All fact envKeys MUST be strictly unique (zero @ collisions)");
  assert.equal(new Set(slotEnvKeys).size, slotEnvKeys.length, "All slot envKeys MUST be strictly unique (zero @ collisions)");
  const atProj = projectConformanceToLean4([], {
    includeCrossDomainFixture: false,
    extraCoreBundles: [
      {
        bundleId: "at_collision",
        description: "collision-free @ scoping",
        packages: [atCollisionPkg],
        vectors: [
          {
            vectorId: "V_AT_COLLISION",
            description: "literal a@primaFacie=false & s@primaFacie=unproven do NOT collide with a@primaFacie scoped key",
            ruleIds: ["R-AT-1", "R-AT-2", "R-AT-3"],
            facts: { a: true, "a@primaFacie": false },
            slotInputs: {
              s: { kind: "proved", std: "highProbability" },
              "s@primaFacie": { kind: "unproven", burdenBearer: "tenant", std: "highProbability" },
            },
            expected: {
              epistemic: { rules: { "R-AT-1": "true", "R-AT-2": "true", "R-AT-3": "false" } },
              adjudicative: { rules: { "R-AT-1": "true", "R-AT-2": "true", "R-AT-3": "false" } },
              pleadingClosure: { rules: { "R-AT-1": "true", "R-AT-2": "true", "R-AT-3": "false" } },
            },
          },
        ],
      },
    ],
  });
  assert.ok(atProj.content.includes('"__std:a@primaFacie#1"'));
  assert.ok(atProj.content.includes('"__std:s@primaFacie#1"'));

  // 4) [Round 3 HIGH-1 & HIGH-2] Same-tier interval `floorMax > capMin` conflict monotonicity & float `capMin` (`divRatio`)
  const sameTierConflictPkg = mkPkg([
    mkRule({
      id: "R-TGT-50",
      parameters: { p: { op: "const", value: 10 } },
      preconditions: { op: "cmpExpr", left: { op: "param", key: "p", label: "p" }, comparator: ">=", right: { op: "const", value: 50 }, label: "p >= 50" },
    }),
    mkRule({
      id: "R-MOD-FL50",
      overrides: [
        {
          targetRuleId: "R-TGT-50",
          reason: "lexSpecialis",
          kind: "modify",
          modification: {
            preActivation: {
              parameterMods: [
                {
                  outputKey: "p",
                  strategy: "floorMax",
                  expr: { op: "if", condition: { op: "fact", key: "f", label: "f" }, thenExpr: { op: "const", value: 50 }, elseExpr: { op: "const", value: 100 } },
                },
              ],
            },
          },
        },
      ],
    }),
    mkRule({
      id: "R-MOD-CAP20",
      overrides: [
        {
          targetRuleId: "R-TGT-50",
          reason: "lexSpecialis",
          kind: "modify",
          modification: { preActivation: { parameterMods: [{ outputKey: "p", strategy: "capMin", constantValue: 20 }] } },
        },
      ],
    }),
  ]);
  const stPartial = evaluatePackageDetailed(sameTierConflictPkg, "2026-06-01", { go: true });
  const stRefined = evaluatePackageDetailed(sameTierConflictPkg, "2026-06-01", { go: true, f: true });
  assert.equal(stPartial.results.find((r) => r.ruleId === "R-TGT-50")!.epistemicTruth, "unknown", "Same-tier [50,100] > 20 conflict MUST be unknown on omitted f");
  assert.equal(stRefined.results.find((r) => r.ruleId === "R-TGT-50")!.epistemicTruth, "unknown", "Refining f=true stays unknown monotonically (no true->unknown flip)");

  const floatCapPkg = mkPkg([
    mkRule({
      id: "R-TGT-FCAP",
      parameters: { p: { op: "const", value: 10 } },
      preconditions: { op: "cmpExpr", left: { op: "param", key: "p", label: "p" }, comparator: "<=", right: { op: "const", value: 5 }, label: "p <= 5" },
      quantitativeOutputs: { q: { label: "q", unit: "SCALAR", expr: { op: "const", value: 10 } } },
    }),
    mkRule({
      id: "R-MOD-FCAP",
      overrides: [
        {
          targetRuleId: "R-TGT-FCAP",
          reason: "lexSpecialis",
          kind: "modify",
          modification: {
            preActivation: {
              parameterMods: [
                { outputKey: "p", strategy: "capMin", expr: { op: "divRatio", numerator: { op: "const", value: 3 }, denominator: { op: "const", value: 2 } } },
              ],
            },
            postActivation: {
              quantitativeMods: [
                { outputKey: "q", strategy: "capMin", expr: { op: "divRatio", numerator: { op: "const", value: 3 }, denominator: { op: "const", value: 2 } } },
              ],
            },
          },
        },
      ],
    }),
  ]);
  const fcapRep = evaluatePackageDetailed(floatCapPkg, "2026-06-01", { go: true });
  const rFcap = fcapRep.results.find((r) => r.ruleId === "R-TGT-FCAP")!;
  assert.equal(rFcap.epistemicTruth, "true", "Float capMin(1.5) MUST clamp p=10 to 1.5 <= 5");
  assert.equal(rFcap.finalEffective, true);
  assert.equal(rFcap.computedValues.q?.value, 1.5, "Float postActivation capMin(1.5) MUST clamp q=10 to 1.5");
  assert.equal(rFcap.computedValues.q?.interval, undefined, "Non-integer float result MUST NOT carry stale integer interval");
});
