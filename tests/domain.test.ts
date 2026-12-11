import assert from "node:assert/strict";
import { mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import {
  backtranslateRuleKo,
  detectImplicitConflicts,
  evaluateLegalSystem,
  evaluateMultiRelationCase,
  evaluatePackage,
  evaluatePackageDetailed,
  evaluateRule,
  expandMutatisMutandis,
  lintStatutePackage,
  projectStatuteNormsToTla,
  projectToLean4,
  projectToTlaPlus,
  resolveGroundedOverrides,
  runModelCheck,
  validatePlane2PluginCompatibility,
  verifySourceProvenance,
} from "../src/application/index.ts";
import {
  APPROX_INT_TOP,
  actionTerm,
  allowEContrario,
  allowInterpretiveOp,
  approxBoolAnd,
  approxBoolLe,
  approxBoolNot,
  approxBoolOr,
  approxDateInterval,
  approxDateLeBound,
  approxDefinitelyErr,
  approxIntAdd,
  approxIntEq,
  approxIntExact,
  approxIntFdiv,
  approxIntIf,
  approxIntInterval,
  approxIntLe,
  approxIntLeBound,
  approxIntMax,
  approxIntMin,
  approxIntMul,
  approxIntSub,
  approxMayErr,
  approxOk,
  approxResultInfoLe,
  approxSetClosed,
  approxSetInfoLe,
  approxSetOpen,
  areHohfeldPositionsEquivalent,
  calculateCivilCodePeriodEnd,
  checkHohfeldContradiction,
  collectValueExprTableRefs,
  compileProtocolIRToModel,
  computeBackwardMonthWindow,
  computeNextDayZeroHour,
  createEventTimeline,
  createHolidayPredicate,
  createSourceSpan,
  evalConditionExpr3Val,
  evalProRataInterval,
  evalValueExpr,
  evaluateTemporalEffect,
  fdivBigInt,
  hohfeldCorrelative,
  hohfeldOpposite,
  intersectRequireEqualCaps,
  isPeriodElapsedCivilCode,
  isRebuttable,
  isWithinBackwardMonthWindow,
  k3And,
  k3Not,
  k3Or,
  meetsProofStandard,
  resolveEpistemic3Val,
  resolveEpistemicToBool,
  resolveUnprovenUnderBurden,
  type ApproxBool,
  type ApproxInt,
  type ApproxResult,
  type BiTemporalTable,
  type HohfeldPosition,
  type SourceTextRecord,
  type StatutePackage,
  type StatutoryRule,
  type TemporalProtocolIR,
  type ValueExpr,
} from "../src/domain/index.ts";
import { FsCodegenOutputAdapter } from "../src/infrastructure/codegen_writer.ts";
import { sha256Verbatim } from "../src/infrastructure/fs_source_repository.ts";
import type { InterpretivePlugin, SourceRepositoryPort } from "../src/ports/index.ts";

test("Hohfeld (1913) typed ActionTerm correlative & opposite are involutions and commute", () => {
  const actPay = actionTerm("pay_rent", "do", { label: "차임 지급" });
  const actStay = actionTerm("occupy_house", "do", { label: "주택 점유" });
  const actRenew = actionTerm("renew_lease", "do", { label: "계약 갱신" });
  const actWaive = actionTerm("waive_protection", "do", { label: "보호 포기" });

  const positions: HohfeldPosition[] = [
    { kind: "claim", holder: "landlord", counterparty: "tenant", action: actPay },
    { kind: "duty", bearer: "tenant", beneficiary: "landlord", action: actPay },
    { kind: "privilege", holder: "tenant", counterparty: "landlord", action: actStay },
    { kind: "noRight", bearer: "landlord", counterparty: "tenant", action: actStay },
    { kind: "power", holder: "tenant", subject: "landlord", legalChange: actRenew },
    { kind: "liability", bearer: "landlord", actor: "tenant", legalChange: actRenew },
    { kind: "immunity", holder: "tenant", counterparty: "landlord", protectedStatus: actWaive },
    { kind: "disability", bearer: "landlord", counterparty: "tenant", blockedChange: actWaive },
  ];

  for (const p of positions) {
    assert.deepEqual(hohfeldCorrelative(hohfeldCorrelative(p)), p);
    assert.deepEqual(hohfeldOpposite(hohfeldOpposite(p)), p);
    // Commutative Hohfeld Jural Square: correlative(opposite(p)) === opposite(correlative(p))
    assert.equal(
      areHohfeldPositionsEquivalent(
        hohfeldCorrelative(hohfeldOpposite(p)),
        hohfeldOpposite(hohfeldCorrelative(p)),
      ),
      true,
    );
  }

  // Exact Hohfeld (1913) Deontic Compatibility vs Contradiction
  const dutyDo = { kind: "duty", bearer: "tenant", beneficiary: "landlord", action: actionTerm("pay", "do") } as const;
  const privDo = { kind: "privilege", holder: "tenant", counterparty: "landlord", action: actionTerm("pay", "do") } as const;
  const privRefrain = { kind: "privilege", holder: "tenant", counterparty: "landlord", action: actionTerm("pay", "refrain") } as const;
  const dutyRefrain = { kind: "duty", bearer: "tenant", beneficiary: "landlord", action: actionTerm("pay", "refrain") } as const;

  assert.equal(checkHohfeldContradiction(dutyDo, privDo), null); // O(A) & P(A) compatible!
  assert.equal(checkHohfeldContradiction(privDo, privRefrain), null); // Bilateral liberty compatible!
  assert.equal(checkHohfeldContradiction(dutyDo, privRefrain), "DIRECT_OPPOSITE");
  assert.equal(checkHohfeldContradiction(dutyDo, dutyRefrain), "DEONTIC_POLARITY_CONFLICT");

  // Correlative-Opposite: Power(L -> T, Δ) vs Immunity(T vs L, Δ)
  const power = { kind: "power", holder: "landlord", subject: "tenant", legalChange: actWaive } as const;
  const immunity = { kind: "immunity", holder: "tenant", counterparty: "landlord", protectedStatus: actWaive } as const;
  assert.equal(checkHohfeldContradiction(power, immunity), "CORRELATIVE_OPPOSITE");
});

test("Korean InterpretationRegime & ListNature guardrails enforce strict vs flexible rules", () => {
  assert.equal(allowInterpretiveOp("criminalStrict", "analogy", "disadvantageous"), false);
  assert.equal(allowInterpretiveOp("criminalStrict", "analogy", "advantageous"), true);
  assert.equal(allowInterpretiveOp("taxStrict", "analogy", "disadvantageous"), false);
  assert.equal(allowInterpretiveOp("civilFlexible", "analogy", "disadvantageous"), true);
  assert.equal(allowEContrario("exhaustive"), true);
  assert.equal(allowEContrario("illustrative"), false);
});

test("EpistemicStatus distinguishes legalFiction, presumed, and Non Liquet unproven", () => {
  assert.equal(isRebuttable({ kind: "legalFiction", sourceRecordId: "A", statement: "간주" }), false);
  assert.equal(isRebuttable({ kind: "presumed", rebuttalBearer: "landlord", sourceRecordId: "A", statement: "추정" }), true);
  assert.equal(resolveEpistemicToBool({ kind: "legalFiction", sourceRecordId: "A", statement: "간주" }), true);
  assert.equal(resolveEpistemicToBool({ kind: "unproven", burdenBearer: "landlord", std: "highProbability" }), false);
});

test("ValueExpr & BiTemporalTable evaluate statutory arithmetic, floor truncation, clamps, and table lookups safely", () => {
  // Art. 7(2): current + floor(current / 20)
  const cap5PctExpr: ValueExpr = {
    op: "add",
    args: [
      { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 차임" },
      {
        op: "divFloor",
        numerator: { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 차임" },
        denominator: { op: "const", value: 20, label: "20분의 1" },
      },
    ],
  };
  assert.equal(evalValueExpr(cap5PctExpr, { currentRentWon: 100_000_010 }).value, 105_000_010);
  assert.equal(evalValueExpr(cap5PctExpr, { currentRentWon: 100_000_019 }).value, 105_000_019);

  // Art. 6-3(6): max(monthly * 3, max(0, diff) * 24, max(0, actual))
  const damagesExpr: ValueExpr = {
    op: "max",
    args: [
      { op: "mul", args: [{ op: "factNum", key: "monthlyRent", label: "환산월차임" }, { op: "const", value: 3 }] },
      {
        op: "mul",
        args: [
          { op: "max", args: [{ op: "const", value: 0 }, { op: "factNum", key: "rentDiff", label: "차액" }] },
          { op: "const", value: 24 },
        ],
      },
      { op: "max", args: [{ op: "const", value: 0 }, { op: "factNum", key: "actualDamages", label: "실제손해" }] },
    ],
  };
  assert.equal(
    evalValueExpr(damagesExpr, { monthlyRent: 1_000_000, rentDiff: -200_000, actualDamages: 2_000_000 }).value,
    3_000_000,
  );
  assert.equal(
    evalValueExpr(damagesExpr, { monthlyRent: 1_000_000, rentDiff: 500_000, actualDamages: 8_000_000 }).value,
    12_000_000,
  );

  // Bi-Temporal Table Lookup + 1/2 cap
  const table: BiTemporalTable = {
    tableId: "TEST-SUPER-PRIORITY",
    title: "소액임차인 기준표",
    temporalAnchorKey: "earliestMortgageDate",
    rows: [
      {
        sourceRecordId: "REC-2023",
        effectiveFrom: "2023-02-21",
        effectiveTo: null,
        matchKey: { region: "seoul" },
        values: { maxDepositWon: 165_000_000, maxProtectedWon: 55_000_000 },
      },
      {
        sourceRecordId: "REC-2021",
        effectiveFrom: "2021-05-11",
        effectiveTo: "2023-02-21",
        matchKey: { region: "seoul" },
        values: { maxDepositWon: 150_000_000, maxProtectedWon: 50_000_000 },
      },
    ],
  };

  const superPriorityExpr: ValueExpr = {
    op: "min",
    args: [
      { op: "factNum", key: "depositWon", label: "보증금" },
      {
        op: "tableLookup",
        tableId: "TEST-SUPER-PRIORITY",
        matchFactKeys: { region: "region" },
        valueColumn: "maxProtectedWon",
        label: "최우선변제 상한",
      },
      {
        op: "divFloor",
        numerator: { op: "factNum", key: "houseValueWon", label: "주택가액" },
        denominator: { op: "const", value: 2 },
      },
    ],
  };

  // Half-open boundary: 2023-02-20 uses 2021 row (50M), 2023-02-21 uses 2023 row (55M)
  const r2021 = evalValueExpr(superPriorityExpr, {
    facts: { region: "seoul", depositWon: 140_000_000, houseValueWon: 400_000_000 },
    timeline: createEventTimeline("2026-01-01", { earliestMortgageDate: "2023-02-20" }),
    tables: [table],
  });
  assert.equal(r2021.ok, true);
  assert.equal(r2021.value, 50_000_000);
  assert.deepEqual(r2021.matchedTableRecordIds, ["REC-2021"]);

  const r2023 = evalValueExpr(superPriorityExpr, {
    facts: { region: "seoul", depositWon: 140_000_000, houseValueWon: 109_999_999 },
    timeline: createEventTimeline("2026-01-01", { earliestMortgageDate: "2023-02-21" }),
    tables: [table],
  });
  assert.equal(r2023.ok, true);
  assert.equal(r2023.value, 54_999_999); // floor(109,999,999 / 2)
  assert.deepEqual(r2023.matchedTableRecordIds, ["REC-2023"]);

  // Missing numeric fact returns ok=false, value=null (never throws)
  const missing = evalValueExpr(cap5PctExpr, {});
  assert.equal(missing.ok, false);
  assert.equal(missing.value, null);

  // collectValueExprTableRefs recurses into `if.condition` cmpExpr tableLookup
  const condIfExpr: ValueExpr = {
    op: "if",
    condition: {
      op: "cmpExpr",
      left: { op: "factNum", key: "depositWon", label: "보증금" },
      comparator: "<=",
      right: {
        op: "tableLookup",
        tableId: "TEST-SUPER-PRIORITY",
        matchFactKeys: { region: "region" },
        valueColumn: "maxDepositWon",
        label: "보증금 상한",
      },
      label: "소액임차인 기준",
    },
    thenExpr: { op: "const", value: 1 },
    elseExpr: { op: "const", value: 0 },
  };
  const refs = collectValueExprTableRefs(condIfExpr);
  assert.equal(refs.length, 1);
  assert.equal(refs[0]!.tableId, "TEST-SUPER-PRIORITY");
  assert.equal(refs[0]!.valueColumn, "maxDepositWon");
});

test("Civil Code Art. 157-161 Period Calculator handles 초일 불산입, 역법 월말, 윤년, 공휴일 연장, 익일 0시, 역산 윈도우", () => {
  // Art. 157 + 160(2): 2024-03-15 + 3 months -> expiry 2024-06-15, elapsed 2024-06-16
  const p1 = calculateCivilCodePeriodEnd({ startDate: "2024-03-15", amount: 3, unit: "months" });
  assert.equal(p1.countingStartDate, "2024-03-16");
  assert.equal(p1.expiryDate, "2024-06-15");
  assert.equal(p1.elapsedFromDate, "2024-06-16");
  assert.equal(
    isPeriodElapsedCivilCode({ startDate: "2024-03-15", amount: 3, unit: "months", asOf: "2024-06-15" }),
    false,
  );
  assert.equal(
    isPeriodElapsedCivilCode({ startDate: "2024-03-15", amount: 3, unit: "months", asOf: "2024-06-16" }),
    true,
  );

  // Art. 160(1) month-start counting + leap year vs non-leap year
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2023-11-30", amount: 3, unit: "months" }).expiryDate,
    "2024-02-29",
  );
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2024-11-30", amount: 3, unit: "months" }).expiryDate,
    "2025-02-28",
  );
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2025-01-31", amount: 3, unit: "months" }).expiryDate,
    "2025-04-30",
  );

  // Art. 160(3) missing corresponding day in final month
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2024-01-29", amount: 1, unit: "months" }).expiryDate,
    "2024-02-29",
  );
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2025-01-29", amount: 1, unit: "months" }).expiryDate,
    "2025-02-28",
  );

  // Art. 157 proviso: 00:00 start includes start day
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2025-01-10", amount: 10, unit: "days", excludeStartDay: false }).expiryDate,
    "2025-01-19",
  );
  assert.equal(
    calculateCivilCodePeriodEnd({ startDate: "2025-01-10", amount: 10, unit: "days", excludeStartDay: true }).expiryDate,
    "2025-01-20",
  );

  // Art. 161: 2024-06-15 is Saturday -> extends to Monday 2024-06-17 (or Tuesday if Monday is holiday)
  const satAdjusted = calculateCivilCodePeriodEnd({
    startDate: "2024-03-15",
    amount: 3,
    unit: "months",
    adjustHoliday: true,
  });
  assert.equal(satAdjusted.holidayAdjusted, true);
  assert.equal(satAdjusted.expiryDate, "2024-06-17");

  const withCustomHoliday = calculateCivilCodePeriodEnd({
    startDate: "2024-03-15",
    amount: 3,
    unit: "months",
    adjustHoliday: true,
    isHoliday: createHolidayPredicate(["2024-06-17"]),
  });
  assert.equal(withCustomHoliday.expiryDate, "2024-06-18");

  // Art. 3(1) Next-day 00:00 (NEVER applies Art. 161 holiday extension even if Saturday/Sunday)
  assert.equal(computeNextDayZeroHour(["2024-06-14", "2024-06-12"]), "2024-06-15");

  // evaluateTemporalEffect afterPeriod aligns effectiveDate with elapsedFromDate (Art. 159)
  const teOutcome = evaluateTemporalEffect(
    { kind: "afterPeriod", anchorEventKey: "noticeDate", amount: 3, unit: "months", excludeStartDay: true },
    createEventTimeline("2025-05-01", { noticeDate: "2025-01-31" }),
  );
  assert.equal(teOutcome?.periodResult?.expiryDate, "2025-04-30");
  assert.equal(teOutcome?.effectiveDate, "2025-05-01");

  // Art. 6 & 6-3 Backward 6-to-2-month window
  const w1 = computeBackwardMonthWindow("2026-08-31", 6, 2);
  assert.equal(w1.windowStart, "2026-03-01");
  assert.equal(w1.windowEnd, "2026-06-30");
  assert.equal(isWithinBackwardMonthWindow("2026-02-28", "2026-08-31", 6, 2), false);
  assert.equal(isWithinBackwardMonthWindow("2026-03-01", "2026-08-31", 6, 2), true);
  assert.equal(isWithinBackwardMonthWindow("2026-06-30", "2026-08-31", 6, 2), true);
  assert.equal(isWithinBackwardMonthWindow("2026-07-01", "2026-08-31", 6, 2), false);

  const wLeap = computeBackwardMonthWindow("2024-04-30", 6, 2);
  assert.equal(wLeap.windowEnd, "2024-02-29");
  const wNonLeap = computeBackwardMonthWindow("2025-04-30", 6, 2);
  assert.equal(wNonLeap.windowEnd, "2025-02-28");

  const wMid = computeBackwardMonthWindow("2026-08-15", 6, 2);
  assert.equal(wMid.windowStart, "2026-02-16");
  assert.equal(wMid.windowEnd, "2026-06-15");
});

test("EventTimeline & temporalAnchorKey select different Bi-Temporal versions simultaneously in one case", () => {
  const mkSpan = (id: string, from: `${number}-${number}-${number}`, to: `${number}-${number}-${number}` | null) => ({
    sourceRecordId: id,
    statuteId: "KR-TEST",
    articlePath: "제10조",
    effectiveFrom: from,
    effectiveTo: to,
    verbatimHash: sha256Verbatim(id),
  });

  const pkg: StatutePackage = {
    lawSlug: "bitemporal_test",
    statuteId: "KR-TEST",
    title: "다중시점 테스트",
    regime: "protectiveTeleological",
    sourceTexts: [],
    rules: [
      {
        id: "DEC-2021",
        title: "2021 시행령 기준",
        rank: "statute",
        regime: "protectiveTeleological",
        source: mkSpan("S2021", "2021-05-11", "2023-02-21"),
        delegatedFrom: null,
        mandatory: true,
        listNature: null,
        mutatisMutandis: null,
        overrides: [],
        references: [],
        slots: [],
        temporalAnchorKey: "earliestMortgageDate",
        preconditions: { op: "fact", key: "qualified", label: "요건 충족" },
        effect: { kind: "claim", holder: "tenant", counterparty: "court", action: actionTerm("super_priority_2021", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "2021 기준",
      },
      {
        id: "DEC-2023",
        title: "2023 시행령 기준",
        rank: "statute",
        regime: "protectiveTeleological",
        source: mkSpan("S2023", "2023-02-21", null),
        delegatedFrom: null,
        mandatory: true,
        listNature: null,
        mutatisMutandis: null,
        overrides: [],
        references: [],
        slots: [],
        temporalAnchorKey: "earliestMortgageDate",
        preconditions: { op: "fact", key: "qualified", label: "요건 충족" },
        effect: { kind: "claim", holder: "tenant", counterparty: "court", action: actionTerm("super_priority_2023", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "2023 기준",
      },
      {
        id: "STATUTE-2024",
        title: "2024 현행 법률 조항",
        rank: "statute",
        regime: "protectiveTeleological",
        source: mkSpan("S2024", "2024-01-01", null),
        delegatedFrom: null,
        mandatory: true,
        listNature: null,
        mutatisMutandis: null,
        overrides: [],
        references: [],
        slots: [],
        preconditions: { op: "fact", key: "qualified", label: "요건 충족" },
        effect: { kind: "power", holder: "tenant", subject: "landlord", legalChange: actionTerm("renew", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "2024 현행 법률",
      },
    ],
  };

  const timeline = createEventTimeline("2024-09-01", { earliestMortgageDate: "2022-06-01" });
  const results = evaluatePackage(pkg, timeline, { qualified: true });
  const ids = results.map((r) => r.ruleId);

  assert.deepEqual(ids, ["DEC-2021", "STATUTE-2024"]);
  assert.equal(results.find((r) => r.ruleId === "DEC-2021")!.evaluatedAnchorDate, "2022-06-01");
  assert.equal(results.find((r) => r.ruleId === "STATUTE-2024")!.evaluatedAnchorDate, "2024-09-01");
});

test("MutatisMutandisExpander clones AST, substitutes facts/terms, strips excludedClauses, and executes in evaluator", () => {
  const mkSpan = (id: string, path: string) => ({
    sourceRecordId: id,
    statuteId: "KR-MM",
    articlePath: path,
    effectiveFrom: "2020-07-31" as const,
    effectiveTo: null,
    verbatimHash: sha256Verbatim(path),
  });

  const pkg: StatutePackage = {
    lawSlug: "mm_test",
    statuteId: "KR-MM",
    title: "준용 전개 테스트",
    regime: "protectiveTeleological",
    sourceTexts: [],
    rules: [
      {
        id: "RULE-6_2",
        title: "묵시적 갱신 해지권",
        rank: "statute",
        regime: "protectiveTeleological",
        source: mkSpan("S-6_2", "제6조의2 제1항"),
        delegatedFrom: null,
        mandatory: true,
        listNature: null,
        mutatisMutandis: null,
        overrides: [{ targetRuleId: "RULE-6-2", reason: "notwithstandingClause" }],
        references: [],
        slots: [],
        preconditions: {
          op: "and",
          args: [
            { op: "fact", key: "renewedByImpliedRenewal", label: "제6조 제1항에 따라 갱신됨" },
            { op: "fact", key: "noticeDelivered", label: "임차인 해지 통지 도달" },
            { op: "fact", key: "excludedOnlyForImplied", label: "묵시적 갱신 전용 단서", clauseId: "CLAUSE-IMPLIED-ONLY" },
          ],
        },
        effect: { kind: "power", holder: "tenant", subject: "landlord", legalChange: actionTerm("terminate_renewed_lease", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "제6조 제1항에 따라 갱신된 임대차는 해지할 수 있다.",
      },
      {
        id: "RULE-6_3-4",
        title: "갱신요구권 임대차에 제6조의2 준용",
        rank: "statute",
        regime: "protectiveTeleological",
        source: mkSpan("S-6_3-4", "제6조의3 제4항"),
        delegatedFrom: null,
        mandatory: true,
        listNature: null,
        mutatisMutandis: {
          targetRuleId: "RULE-6_2",
          termSubstitutions: [{ from: "제6조 제1항", to: "제6조의3 제1항" }],
          factKeySubstitutions: [{ from: "renewedByImpliedRenewal", to: "renewedByDemandRight" }],
          overrideTargetSubstitutions: [{ from: "RULE-6-2", to: "RULE-6_3-1" }],
          excludedClauses: ["CLAUSE-IMPLIED-ONLY"],
          derivedRuleId: "RULE-6_3-4-DERIVED-TERMINATION",
        },
        overrides: [],
        references: ["RULE-6_2"],
        slots: [],
        preconditions: { op: "fact", key: "renewedByDemandRight", label: "제6조의3 제1항에 따라 갱신됨" },
        effect: { kind: "power", holder: "tenant", subject: "landlord", legalChange: actionTerm("invoke_mutatis_mutandis_6_2", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "갱신된 임대차의 해지에 관하여 제6조의2를 준용한다.",
      },
    ],
  };

  const expanded = expandMutatisMutandis(pkg);
  assert.equal(expanded.errors.length, 0);
  assert.equal(expanded.derivedRules.length, 1);
  const derived = expanded.derivedRules[0]!;
  assert.equal(derived.id, "RULE-6_3-4-DERIVED-TERMINATION");
  assert.equal(derived.derivedFrom?.invokingRuleId, "RULE-6_3-4");
  assert.equal(derived.derivedFrom?.targetRuleId, "RULE-6_2");
  assert.deepEqual(derived.overrides, [{ targetRuleId: "RULE-6_3-1", reason: "notwithstandingClause" }]);
  assert.ok(backtranslateRuleKo(derived).includes("준용 파생 출처"));

  // Under demand-right renewal (WITHOUT implied renewal & WITHOUT excludedOnlyForImplied):
  // Original RULE-6_2 is INACTIVE, while derived RULE-6_3-4-DERIVED-TERMINATION is ACTIVE!
  const evalResults = evaluatePackage(pkg, "2025-01-01", {
    renewedByImpliedRenewal: false,
    renewedByDemandRight: true,
    noticeDelivered: true,
    excludedOnlyForImplied: false,
  });
  assert.equal(evalResults.find((r) => r.ruleId === "RULE-6_2")!.finalEffective, false);
  assert.equal(evalResults.find((r) => r.ruleId === "RULE-6_3-4-DERIVED-TERMINATION")!.finalEffective, true);
});

test("ImplicitConflictDetector & Validator catch UNUSED_DECLARED_SLOT, MULTI_PARAGRAPH_AGGREGATION, IMPLICIT_HOHFELD_CONFLICT, case-number leakage, and cycles", () => {
  const text1 = "임대인은 정당한 사유 없이 거절하지 못한다.";
  const text2 = "후속 임차인은 최우선변제권을 취득하지 못한다.";
  const h1 = sha256Verbatim(text1);
  const h2 = sha256Verbatim(text2);

  const badPkg: StatutePackage = {
    lawSlug: "bad_sample",
    statuteId: "KR-BAD",
    title: "오류 테스트 법령",
    regime: "criminalStrict",
    sourceTexts: [
      {
        id: "S1",
        statuteId: "KR-BAD",
        statuteTitle: "오류 테스트",
        articlePath: "제1조 제1항·제2항",
        rank: "presidentialDecree",
        effectiveFrom: "2025-01-01",
        effectiveTo: null,
        verbatimText: text1,
        verbatimHash: "WRONG_HASH",
      },
      {
        id: "S2",
        statuteId: "KR-BAD",
        statuteTitle: "오류 테스트",
        articlePath: "제2조 제1항",
        rank: "statute",
        effectiveFrom: "2025-01-01",
        effectiveTo: null,
        verbatimText: text2,
        verbatimHash: h2,
      },
    ],
    rules: [
      {
        id: "R1",
        title: "위임 누락 시행령 (2020다12345 참조)",
        rank: "presidentialDecree",
        regime: "criminalStrict",
        source: {
          sourceRecordId: "S1",
          statuteId: "KR-BAD",
          articlePath: "제1조 제1항·제2항",
          effectiveFrom: "2025-01-01",
          effectiveTo: null,
          verbatimHash: h1,
        },
        delegatedFrom: null,
        mandatory: false,
        asymmetricProtection: { protectedParty: "tenant", invalidatesUnfavorableOnly: true },
        listNature: "illustrative",
        mutatisMutandis: { targetRuleId: "R2", termSubstitutions: [], excludedClauses: ["NO_SUCH_CLAUSE"] },
        overrides: [],
        references: ["NON_EXISTENT_RULE"],
        slots: [
          {
            slotId: "SLOT1",
            label: "대법원 판례상 정당한 사유",
            slotKind: { kind: "normativeSlot", burdenBearer: "prosecutor" },
            sourceRecordId: "S1",
            proofStandard: "beyondReasonableDoubt",
          },
          {
            slotId: "GHOST_SLOT",
            label: "미사용 유령 슬롯",
            slotKind: { kind: "normativeSlot", burdenBearer: "prosecutor" },
            sourceRecordId: "S1",
            proofStandard: "beyondReasonableDoubt",
          },
        ],
        preconditions: { op: "slot", slotId: "SLOT1", label: "정당한 사유" },
        epistemicDevice: { kind: "legalFiction", statement: "간주", rebuttalBearer: "wrong" },
        effect: { kind: "claim", holder: "tenant", counterparty: "court", action: actionTerm("super_priority", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "테스트",
      },
      {
        id: "R2",
        title: "숨은 충돌 규범 (Override 누락)",
        rank: "statute",
        regime: "protectiveTeleological",
        source: {
          sourceRecordId: "S2",
          statuteId: "KR-BAD",
          articlePath: "제2조 제1항",
          effectiveFrom: "2025-01-01",
          effectiveTo: null,
          verbatimHash: h2,
        },
        delegatedFrom: null,
        mandatory: true,
        listNature: null,
        mutatisMutandis: { targetRuleId: "R1", termSubstitutions: [], excludedClauses: [] },
        overrides: [],
        references: [],
        slots: [],
        preconditions: { op: "fact", key: "subsequentTenant", label: "후속 임차인" },
        effect: { kind: "noRight", bearer: "tenant", counterparty: "court", action: actionTerm("super_priority", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "후속 임차인은 최우선변제권이 없다.",
      },
    ],
  };

  const mockRepo: SourceRepositoryPort = {
    loadSourceTexts: () => badPkg.sourceTexts,
    computeHash: sha256Verbatim,
    readLeanSource: () => null,
  };

  const g1 = verifySourceProvenance(badPkg, mockRepo);
  assert.ok(g1.some((d) => d.code === "HASH_MISMATCH"));

  const g2 = lintStatutePackage(badPkg);
  assert.ok(g2.some((d) => d.code === "MISSING_STATUTORY_DELEGATION"));
  assert.ok(g2.some((d) => d.code === "BROKEN_REFERENCE"));
  assert.ok(g2.some((d) => d.code === "PLANE_2_INTERPRETIVE_LEAKAGE"));
  assert.ok(g2.some((d) => d.code === "UNUSED_DECLARED_SLOT"));
  assert.ok(g2.some((d) => d.code === "MULTI_PARAGRAPH_AGGREGATION" && d.severity === "error"));
  assert.ok(g2.some((d) => d.code === "IMPLICIT_HOHFELD_CONFLICT"));
  assert.ok(g2.some((d) => d.code === "MUTATIS_MUTANDIS_CYCLE"));
  assert.ok(g2.some((d) => d.code === "BROKEN_EXCLUDED_CLAUSE"));
  assert.ok(g2.some((d) => d.code === "LEGAL_FICTION_WITH_REBUTTAL_BEARER"));
  assert.ok(g2.some((d) => d.code === "ASYMMETRIC_PROTECTION_NOT_MANDATORY"));

  // Adding explicit one-way override resolves the implicit conflict
  const resolvedRules: StatutoryRule[] = [
    badPkg.rules[0]!,
    { ...badPkg.rules[1]!, overrides: [{ targetRuleId: "R1", reason: "lexSpecialis" }] },
  ];
  const resolvedConflicts = detectImplicitConflicts(resolvedRules);
  assert.equal(resolvedConflicts.length, 1);
  assert.equal(resolvedConflicts[0]!.status, "RESOLVED_BY_OVERRIDE");

  // Mutual / cyclic override (A overrides B AND B overrides A) remains UNRESOLVED
  const mutualOverrideRules: StatutoryRule[] = [
    { ...badPkg.rules[0]!, overrides: [{ targetRuleId: "R2", reason: "lexSpecialis" }] },
    { ...badPkg.rules[1]!, overrides: [{ targetRuleId: "R1", reason: "lexSpecialis" }] },
  ];
  const mutualConflicts = detectImplicitConflicts(mutualOverrideRules);
  assert.equal(mutualConflicts.length, 1);
  assert.equal(mutualConflicts[0]!.status, "UNRESOLVED");

  // Plane 2 compatibility check
  const badPlugin: InterpretivePlugin = {
    pluginId: "bad-plane2",
    name: "Bad Criminal Analogy Plugin",
    targetLawSlug: "bad_sample",
    version: "0.1.0",
    resolveSlot: () => null,
    overlays: [
      {
        overlayId: "OV1",
        targetRuleId: "R1",
        op: "analogy",
        direction: "disadvantageous",
        sourceTier: "scholarlyCommentary",
        reasoningAuthority: "scholarlyDoctrine",
        citation: "학설 테스트",
        rationale: "불리 유추 시도",
      },
      {
        overlayId: "OV2",
        targetRuleId: "R1",
        op: "eContrario",
        direction: "advantageous",
        sourceTier: "scholarlyCommentary",
        reasoningAuthority: "scholarlyDoctrine",
        citation: "학설 테스트",
        rationale: "예시열거 반대해석 시도",
      },
    ],
  };
  assert.equal(validatePlane2PluginCompatibility(badPkg, badPlugin).length, 2);
});

test("Codegen Projectors (Lean 4 & TLA+) and TemporalProtocolIR guarantee 0% drift", () => {
  const txt = "임차인이 인도와 주민등록을 마친 그 다음 날부터 제3자에 대하여 효력이 생긴다.";
  const hash = sha256Verbatim(txt);
  const pkg: StatutePackage = {
    lawSlug: "sample_lease",
    statuteId: "KR-SAMPLE",
    title: "샘플 임대차법",
    regime: "protectiveTeleological",
    sourceTexts: [
      {
        id: "S-1",
        statuteId: "KR-SAMPLE",
        statuteTitle: "샘플 임대차법",
        articlePath: "제1조 제1항",
        rank: "statute",
        effectiveFrom: "2023-02-21",
        effectiveTo: null,
        verbatimText: txt,
        verbatimHash: hash,
      },
    ],
    tables: [
      {
        tableId: "T-CAP",
        title: "상한표",
        temporalAnchorKey: "earliestMortgageDate",
        rows: [
          {
            sourceRecordId: "S-1",
            effectiveFrom: "2023-02-21",
            effectiveTo: null,
            matchKey: { region: "seoul" },
            values: { maxProtectedWon: 55_000_000 },
          },
        ],
      },
    ],
    rules: [
      {
        id: "R-1",
        title: "최우선변제",
        rank: "statute",
        regime: "protectiveTeleological",
        source: {
          sourceRecordId: "S-1",
          statuteId: "KR-SAMPLE",
          articlePath: "제1조 제1항",
          effectiveFrom: "2023-02-21",
          effectiveTo: null,
          verbatimHash: hash,
        },
        delegatedFrom: null,
        mandatory: true,
        listNature: null,
        mutatisMutandis: null,
        overrides: [],
        references: [],
        slots: [],
        preconditions: { op: "fact", key: "ok", label: "충족" },
        effect: { kind: "claim", holder: "tenant", counterparty: "court", action: actionTerm("repay", "do") },
        validityEffect: { kind: "valid" },
        koreanSummaryTemplate: "최우선변제",
        quantitativeOutputs: {
          protectedWon: {
            label: "최우선변제금",
            unit: "KRW",
            expr: {
              op: "min",
              args: [
                { op: "factNum", key: "depositWon", label: "보증금" },
                {
                  op: "tableLookup",
                  tableId: "T-CAP",
                  matchFactKeys: { region: "region" },
                  valueColumn: "maxProtectedWon",
                  label: "상한",
                },
              ],
            },
          },
        },
      },
    ],
  };

  // Lean 4 Projection
  const leanProj = projectToLean4(pkg);
  assert.equal(leanProj.artifact.relativePath, "lean/LexKernel/Generated/SampleLease.lean");
  assert.ok(leanProj.artifact.content.includes(hash));
  assert.ok(leanProj.artifact.content.includes("def table_T_CAP"));
  assert.ok(leanProj.artifact.content.includes("def calc_R_1_protectedWon"));
  assert.ok(leanProj.artifact.content.includes("theorem all_rules_hohfeld_correlative_involution"));

  // TLA+ Statute Norms Projection
  const normsTla = projectStatuteNormsToTla(pkg);
  assert.equal(normsTla.specArtifact.relativePath, "tla/generated/SampleLeaseNorms.tla");
  assert.ok(normsTla.specArtifact.content.includes("NoUnresolvedNormConflict"));

  // Declarative TemporalProtocolIR -> BOTH TS BFS Model Checker AND TLA+ Spec
  const raceIR: TemporalProtocolIR = {
    moduleName: "RaceDemoProtocol",
    description: "익일 0시 대항력 vs 당일 근저당 경합",
    sourceRuleIds: ["R-1"],
    expectedOutcome: "MUST_VIOLATE_INVARIANT",
    expectedViolatedInvariant: "NoRace",
    variables: [
      { name: "day", kind: "intRange", min: 1, max: 2, initial: 1 },
      { name: "regDay", kind: "intRange", min: -1, max: 2, initial: -1 },
      { name: "opposing", kind: "bool", initial: false },
      { name: "raceOccurred", kind: "bool", initial: false },
      { name: "done", kind: "bool", initial: false },
    ],
    terminalCondition: { op: "var", name: "done" },
    transitions: [
      {
        name: "TenantRegister",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "=", left: { op: "var", name: "regDay" }, right: { op: "const", value: -1 } },
          ],
        },
        updates: { regDay: { op: "var", name: "day" } },
      },
      {
        name: "LandlordMortgage",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "#", left: { op: "var", name: "regDay" }, right: { op: "const", value: -1 } },
            { op: "not", arg: { op: "var", name: "raceOccurred" } },
          ],
        },
        updates: { raceOccurred: { op: "not", arg: { op: "var", name: "opposing" } } },
      },
      {
        name: "AdvanceDay",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "<", left: { op: "var", name: "day" }, right: { op: "const", value: 2 } },
          ],
        },
        updates: {
          day: { op: "add", left: { op: "var", name: "day" }, right: { op: "const", value: 1 } },
          opposing: {
            op: "and",
            args: [
              { op: "cmp", comparator: "#", left: { op: "var", name: "regDay" }, right: { op: "const", value: -1 } },
              {
                op: "cmp",
                comparator: ">=",
                left: { op: "add", left: { op: "var", name: "day" }, right: { op: "const", value: 1 } },
                right: { op: "add", left: { op: "var", name: "regDay" }, right: { op: "const", value: 1 } },
              },
            ],
          },
        },
      },
      {
        name: "Finish",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "=", left: { op: "var", name: "day" }, right: { op: "const", value: 2 } },
          ],
        },
        updates: { done: { op: "const", value: true } },
      },
    ],
    invariants: [
      {
        name: "NoRace",
        description: "전입 후 당일 근저당 선순위 불가",
        expr: { op: "not", arg: { op: "var", name: "raceOccurred" } },
      },
    ],
  };

  const bfsRes = runModelCheck(compileProtocolIRToModel(raceIR));
  assert.equal(bfsRes.passed, false);
  assert.equal(bfsRes.violations[0]!.invariantName, "NoRace");

  const tlaProj = projectToTlaPlus(raceIR);
  assert.equal(tlaProj.specArtifact.relativePath, "tla/generated/RaceDemoProtocol.tla");
  assert.ok(tlaProj.specArtifact.content.includes("MODULE RaceDemoProtocol"));
  assert.ok(tlaProj.specArtifact.content.includes("NoRace =="));
  assert.ok(tlaProj.cfgArtifact.content.includes("INVARIANT NoRace"));

  // Codegen Writer & Drift Detector
  const tmpRoot = mkdtempSync(join(tmpdir(), "lexkernel-codegen-"));
  try {
    const adapter = new FsCodegenOutputAdapter(tmpRoot);
    assert.equal(adapter.checkArtifactSync(leanProj.artifact).inSync, false);
    adapter.writeArtifact(leanProj.artifact);
    assert.equal(adapter.checkArtifactSync(leanProj.artifact).inSync, true);

    // Tamper with generated file -> drift detected immediately
    writeFileSync(join(tmpRoot, leanProj.artifact.relativePath), "-- tampered\n", "utf-8");
    assert.equal(adapter.checkArtifactSync(leanProj.artifact).inSync, false);
  } finally {
    rmSync(tmpRoot, { recursive: true, force: true });
  }
});

test("InterpretiveCommitment renders in Gate 5 back-translation and is checked by Gate 2 purity linter", () => {
  const txt = "그 다음 날부터 효력이 생긴다.";
  const hash = sha256Verbatim(txt);
  const baseRule: StatutoryRule = {
    id: "RULE-IC-TEST",
    title: "해석 커밋먼트 테스트",
    rank: "statute",
    regime: "protectiveTeleological",
    source: {
      sourceRecordId: "SRC-IC-1",
      statuteId: "KR-TEST-IC",
      articlePath: "제1조 제1항",
      effectiveFrom: "2020-01-01",
      effectiveTo: null,
      verbatimHash: hash,
    },
    delegatedFrom: null,
    mandatory: true,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "completed", label: "요건 완료" },
    effect: {
      kind: "immunity",
      holder: "tenant",
      counterparty: "thirdParty",
      protectedStatus: actionTerm("opposing_power", "do", { label: "대항력" }),
    },
    validityEffect: null,
    interpretiveCommitments: [
      {
        id: "IC-1",
        statutoryPhrase: "그 다음 날부터",
        formalizationChoice: "익일 0시 기준 적용",
        rationale: "일자 경계 확정",
        status: "settledStatutory",
      },
    ],
    koreanSummaryTemplate: "요건 완료 익일 0시부터 효력 발생.",
  };

  const rendered = backtranslateRuleKo(baseRule);
  assert.ok(rendered.includes("명시적 기저 해석 커밋먼트(1개)"));
  assert.ok(rendered.includes("IC-1"));
  assert.ok(rendered.includes("익일 0시 기준 적용"));

  const cleanPkg: StatutePackage = {
    lawSlug: "test_ic",
    statuteId: "KR-TEST-IC",
    title: "커밋먼트 테스트법",
    regime: "protectiveTeleological",
    sourceTexts: [
      {
        id: "SRC-IC-1",
        statuteId: "KR-TEST-IC",
        statuteTitle: "커밋먼트 테스트법",
        articlePath: "제1조 제1항",
        rank: "statute",
        effectiveFrom: "2020-01-01",
        effectiveTo: null,
        verbatimText: txt,
        verbatimHash: hash,
      },
    ],
    rules: [baseRule],
  };
  assert.equal(
    lintStatutePackage(cleanPkg).filter((d) => d.severity === "error").length,
    0,
  );

  // Case-number leakage inside interpretiveCommitments rationale MUST be blocked by Gate 2
  const leakedRule: StatutoryRule = {
    ...baseRule,
    interpretiveCommitments: [
      {
        id: "IC-LEAK",
        statutoryPhrase: "그 다음 날부터",
        formalizationChoice: "익일 0시",
        rationale: "대법원 2020다12345 판례 기준",
        status: "settledStatutory",
      },
    ],
  };
  const leakedDiags = lintStatutePackage({ ...cleanPkg, rules: [leakedRule] });
  assert.ok(leakedDiags.some((d) => d.code === "PLANE_2_INTERPRETIVE_LEAKAGE"));
});

test("Kleene K3 3-valued logic prevents NOT(missing_fact) false positives and resolves Non Liquet by burdenBearer polarity", () => {
  // 1) Kleene K3 truth table checks
  assert.equal(k3Not("true"), "false");
  assert.equal(k3Not("false"), "true");
  assert.equal(k3Not("unknown"), "unknown");
  assert.equal(k3And(["false", "unknown"]), "false");
  assert.equal(k3And(["true", "unknown"]), "unknown");
  assert.equal(k3Or(["true", "unknown"]), "true");
  assert.equal(k3Or(["false", "unknown"]), "unknown");
  assert.equal(
    resolveEpistemic3Val({ kind: "unproven", burdenBearer: "landlord", std: "highProbability" }),
    "unknown",
  );

  // 2) Negated precondition with omitted fact MUST remain "unknown", NEVER activate rule
  const negExpr = {
    op: "and" as const,
    args: [
      { op: "not" as const, arg: { op: "fact" as const, key: "landlordNotified", label: "임대인 통지" } },
      { op: "not" as const, arg: { op: "fact" as const, key: "tenantNotified", label: "임차인 통지" } },
    ],
  };
  assert.equal(evalConditionExpr3Val(negExpr, {}, {}), "unknown");
  assert.equal(
    evalConditionExpr3Val(negExpr, { landlordNotified: false, tenantNotified: false }, {}),
    "true",
  );

  const rule: StatutoryRule = {
    id: "RULE-K3-IMPLIED",
    title: "묵시적 갱신 K3 테스트",
    rank: "statute",
    regime: "protectiveTeleological",
    source: {
      sourceRecordId: "SRC-K3",
      statuteId: "KR-TEST-K3",
      articlePath: "제6조 제1항",
      effectiveFrom: "2020-01-01",
      effectiveTo: null,
      verbatimHash: sha256Verbatim("test"),
    },
    delegatedFrom: null,
    mandatory: true,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: negExpr,
    effect: {
      kind: "claim",
      holder: "tenant",
      counterparty: "landlord",
      action: actionTerm("implied_renewal", "do", { label: "묵시적 갱신" }),
    },
    validityEffect: null,
    koreanSummaryTemplate: "양당사자 미통지 시 묵시적 갱신",
  };

  // Empty facts={} -> MUST NOT activate!
  const emptyRes = evaluateRule(rule, {});
  assert.equal(emptyRes.epistemicTruth, "unknown");
  assert.equal(emptyRes.burdenResolvedActive, false);
  assert.deepEqual([...emptyRes.missingPreconditionFacts].sort(), ["landlordNotified", "tenantNotified"]);

  // Explicit Non Liquet: landlord (opponent) fails to prove they sent notice -> resolves against landlord (rule activates!)
  const oppUnprovenRes = evaluateRule(rule, {
    landlordNotified: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
    tenantNotified: false,
  });
  assert.equal(oppUnprovenRes.epistemicTruth, "unknown");
  assert.equal(oppUnprovenRes.burdenResolvedActive, true);
  assert.equal(oppUnprovenRes.burdenResolutionTrace.length, 1);
  assert.equal(oppUnprovenRes.burdenResolutionTrace[0]!.resolvedTo, false);

  // Explicit Non Liquet: tenant (beneficiary) bears burden on negated precondition -> resolves against tenant (rule fails!)
  const benUnprovenRes = evaluateRule(rule, {
    landlordNotified: false,
    tenantNotified: { kind: "unproven", burdenBearer: "tenant", std: "highProbability" },
  });
  assert.equal(benUnprovenRes.epistemicTruth, "unknown");
  assert.equal(benUnprovenRes.burdenResolvedActive, false);
  assert.equal(benUnprovenRes.burdenResolutionTrace[0]!.resolvedTo, true);

  // Reversed burden polarity check helper
  assert.equal(resolveUnprovenUnderBurden("landlord", "tenant", "preconditions", false), true);
  assert.equal(resolveUnprovenUnderBurden("tenant", "tenant", "preconditions", false), false);
  assert.equal(resolveUnprovenUnderBurden("landlord", "tenant", "exceptions", false), false);
  assert.equal(resolveUnprovenUnderBurden("tenant", "tenant", "exceptions", false), true);
});

test("Dung Grounded Extension solver supports chained override reinstatement (C -> B -> A) and flags override cycles", () => {
  const hash = sha256Verbatim("override test");
  const mkRule = (id: string, overrides: StatutoryRule["overrides"]): StatutoryRule => ({
    id,
    title: id,
    rank: "statute",
    regime: "civilFlexible",
    source: {
      sourceRecordId: `SRC-${id}`,
      statuteId: "KR-TEST-OV",
      articlePath: "제1조 제1항",
      effectiveFrom: "2020-01-01",
      effectiveTo: null,
      verbatimHash: hash,
    },
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides,
    references: [],
    slots: [],
    preconditions: { op: "fact", key: `on_${id}`, label: id },
    effect: {
      kind: "claim",
      holder: "tenant",
      counterparty: "landlord",
      action: actionTerm(`act_${id}`, "do", { label: id }),
    },
    validityEffect: null,
    koreanSummaryTemplate: id,
  });

  // Chain: C -> B -> A
  const ruleA = mkRule("A", []);
  const ruleB = mkRule("B", [{ targetRuleId: "A", reason: "lexSpecialis" }]);
  const ruleC = mkRule("C", [{ targetRuleId: "B", reason: "notwithstandingClause" }]);

  const pkg: StatutePackage = {
    lawSlug: "override_chain",
    statuteId: "KR-TEST-OV",
    title: "연쇄 예외 테스트법",
    regime: "civilFlexible",
    sourceTexts: [],
    rules: [ruleA, ruleB, ruleC],
  };

  // When C, B, A are all active: C defeats B, so A is REINSTATED!
  const allActive = evaluatePackage(pkg, "2024-01-01", { on_A: true, on_B: true, on_C: true });
  const byId = new Map(allActive.map((r) => [r.ruleId, r]));
  assert.equal(byId.get("C")!.finalEffective, true);
  assert.equal(byId.get("C")!.overrideStatus, "ACCEPTED");
  assert.equal(byId.get("B")!.finalEffective, false);
  assert.equal(byId.get("B")!.overrideStatus, "OVERRIDDEN");
  assert.equal(byId.get("A")!.finalEffective, true);
  assert.equal(byId.get("A")!.overrideStatus, "ACCEPTED");

  // When C is inactive and B, A are active: B defeats A
  const bcOnly = evaluatePackage(pkg, "2024-01-01", { on_A: true, on_B: true, on_C: false });
  const byId2 = new Map(bcOnly.map((r) => [r.ruleId, r]));
  assert.equal(byId2.get("B")!.finalEffective, true);
  assert.equal(byId2.get("A")!.finalEffective, false);
  assert.equal(byId2.get("A")!.overrideStatus, "OVERRIDDEN");

  // Mutual override cycle: X <-> Y -> both marked CYCLE_UNDECIDED
  const ruleX = mkRule("X", [{ targetRuleId: "Y", reason: "lexSpecialis" }]);
  const ruleY = mkRule("Y", [{ targetRuleId: "X", reason: "lexSpecialis" }]);
  const cycleRes = resolveGroundedOverrides([ruleX, ruleY], new Set(["X", "Y"]));
  assert.equal(cycleRes.acceptedIds.size, 0);
  assert.deepEqual([...cycleRes.cycleUndecidedIds].sort(), ["X", "Y"]);

  const sysReport = evaluateLegalSystem(
    [{ ...pkg, rules: [ruleX, ruleY] }],
    "2024-01-01",
    { on_X: true, on_Y: true },
  );
  assert.deepEqual([...sysReport.overrideCycleRuleIds].sort(), ["X", "Y"]);
  assert.equal(sysReport.results.every((r) => !r.finalEffective && r.overrideStatus === "CYCLE_UNDECIDED"), true);

  // Projected TLA+ Norms spec uses GroundedIter fixed-point
  const tlaNorms = projectStatuteNormsToTla(pkg);
  assert.ok(tlaNorms.specArtifact.content.includes("RECURSIVE GroundedIter"));
  assert.ok(tlaNorms.specArtifact.content.includes("FinalEffectiveSet"));
});

test("Generalized engine primitives: ProofStandard thresholds, executable OverrideKind (modify/invalidate), and ruleEffective chaining", () => {
  // 1) ProofStandard hierarchy enforcement (primaFacie < highProbability < beyondReasonableDoubt)
  assert.equal(meetsProofStandard("primaFacie", "primaFacie"), true);
  assert.equal(meetsProofStandard("primaFacie", "highProbability"), false);
  assert.equal(meetsProofStandard("highProbability", "beyondReasonableDoubt"), false);
  assert.equal(meetsProofStandard("beyondReasonableDoubt", "primaFacie"), true);

  const hash = sha256Verbatim("generalized engine test");
  const criminalRule: StatutoryRule = {
    id: "RULE-GEN-CRIM",
    title: "형사 증명도 요건 테스트",
    rank: "statute",
    normCategory: "conduct",
    regime: "criminalStrict",
    source: {
      sourceRecordId: "SRC-CRIM",
      statuteId: "KR-TEST-GEN",
      articlePath: "제1조 제1항",
      effectiveFrom: "2020-01-01",
      effectiveTo: null,
      verbatimHash: hash,
    },
    delegatedFrom: null,
    mandatory: true,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [
      {
        slotId: "SLOT-CRIM-INTENT",
        label: "고의 유무",
        slotKind: { kind: "normativeSlot", burdenBearer: "$proponent" },
        sourceRecordId: "SRC-CRIM",
        proofStandard: "beyondReasonableDoubt",
      },
    ],
    preconditions: {
      op: "and",
      args: [
        { op: "fact", key: "actusReus", requiredProofStandard: "beyondReasonableDoubt", label: "구성요건 행위" },
        { op: "slot", slotId: "SLOT-CRIM-INTENT", label: "고의" },
      ],
    },
    effect: {
      kind: "power",
      holder: "prosecutor",
      subject: "defendant",
      legalChange: actionTerm("convict_offense", "do", { label: "유죄 성립" }),
    },
    validityEffect: null,
    koreanSummaryTemplate: "합리적 의심 없는 증명이 있을 때 유죄 성립",
  };

  // primaFacie / highProbability proofs MUST fail a beyondReasonableDoubt requirement!
  const weakProof = evaluateRule(
    criminalRule,
    { actusReus: { kind: "proved", std: "highProbability" } },
    { "SLOT-CRIM-INTENT": { kind: "proved", std: "primaFacie" } },
  );
  assert.equal(weakProof.epistemicTruth, "unknown");
  assert.equal(weakProof.burdenResolvedActive, false);

  // beyondReasonableDoubt passes both fact and slot
  const strongProof = evaluateRule(
    criminalRule,
    { actusReus: { kind: "proved", std: "beyondReasonableDoubt" } },
    { "SLOT-CRIM-INTENT": { kind: "proved", std: "beyondReasonableDoubt" } },
  );
  assert.equal(strongProof.epistemicTruth, "true");
  assert.equal(strongProof.burdenResolvedActive, true);

  // 2) Executable OverrideKind: `modify` is non-destructive (`modifiedBy`); `invalidate` sets `INVALIDATED`
  const mkSimple = (
    id: string,
    preconditions: StatutoryRule["preconditions"],
    overrides: StatutoryRule["overrides"] = [],
  ): StatutoryRule => ({
    id,
    title: id,
    rank: "statute",
    regime: "civilFlexible",
    source: {
      sourceRecordId: `SRC-${id}`,
      statuteId: "KR-TEST-GEN",
      articlePath: "제1조 제1항",
      effectiveFrom: "2020-01-01",
      effectiveTo: null,
      verbatimHash: hash,
    },
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides,
    references: [],
    slots: [],
    preconditions,
    effect: {
      kind: "claim",
      holder: "partyA",
      counterparty: "partyB",
      action: actionTerm(`act_${id}`, "do", { label: id }),
    },
    validityEffect: null,
    koreanSummaryTemplate: id,
  });

  const baseGeneral = mkSimple("GEN-BASE", { op: "fact", key: "baseOn", label: "기본" });
  const specialMod = mkSimple(
    "SPEC-MOD",
    { op: "fact", key: "modOn", label: "수정" },
    [{ targetRuleId: "GEN-BASE", reason: "lexSpecialis", kind: "modify" }],
  );
  const targetClause = mkSimple("CLAUSE-BAD", { op: "fact", key: "clauseOn", label: "약정" });
  const invalidator = mkSimple(
    "CONST-INVAL",
    { op: "fact", key: "invalOn", label: "위헌/무효" },
    [{ targetRuleId: "CLAUSE-BAD", reason: "lexSuperior", kind: "invalidate" }],
  );
  // 3) Generalized `ruleEffective` chaining: DOWNSTREAM fires automatically when GEN-BASE is finalEffective
  const downstream = mkSimple("DOWNSTREAM", {
    op: "and",
    args: [
      { op: "ruleEffective", ruleId: "GEN-BASE", label: "GEN-BASE 발동" },
      { op: "fact", key: "extraEvent", label: "후속 사실" },
    ],
  });

  const pkg: StatutePackage = {
    lawSlug: "gen_engine",
    statuteId: "KR-TEST-GEN",
    title: "범용 엔진 테스트법",
    regime: "civilFlexible",
    sourceTexts: [],
    rules: [baseGeneral, specialMod, targetClause, invalidator, downstream],
  };

  const results = evaluatePackage(pkg, "2024-01-01", {
    baseOn: true,
    modOn: true,
    clauseOn: true,
    invalOn: true,
    extraEvent: true,
  });
  const byId = new Map(results.map((r) => [r.ruleId, r]));

  // `modify` keeps GEN-BASE effective and records `modifiedBy`
  assert.equal(byId.get("GEN-BASE")!.finalEffective, true);
  assert.equal(byId.get("GEN-BASE")!.overrideStatus, "ACCEPTED");
  assert.deepEqual(byId.get("GEN-BASE")!.modifiedBy, ["SPEC-MOD(lexSpecialis:modify)"]);

  // `invalidate` marks CLAUSE-BAD as INVALIDATED (distinct from OVERRIDDEN)
  assert.equal(byId.get("CLAUSE-BAD")!.finalEffective, false);
  assert.equal(byId.get("CLAUSE-BAD")!.overrideStatus, "INVALIDATED");

  // `ruleEffective` propagated automatically from GEN-BASE -> DOWNSTREAM
  assert.equal(byId.get("DOWNSTREAM")!.finalEffective, true);

  // Broken `ruleEffective` ref caught by Gate 2 validator
  const brokenDownstream = mkSimple("BROKEN-DOWN", {
    op: "ruleEffective",
    ruleId: "DOES-NOT-EXIST",
    label: "없는 규칙",
  });
  const brokenDiags = lintStatutePackage({ ...pkg, rules: [brokenDownstream] });
  assert.ok(brokenDiags.some((d) => d.code === "BROKEN_RULE_EFFECTIVE_REF"));
});

test("Van Gelder WFS + Tarjan SCC detects oscillation (A active, B requires A and overrides A), unfounded self-loops, and UNDECIDED K3 propagation", () => {
  const hash = sha256Verbatim("wfs test");
  const mk = (
    id: string,
    preconditions: StatutoryRule["preconditions"],
    overrides: StatutoryRule["overrides"] = [],
  ): StatutoryRule => ({
    id,
    title: id,
    rank: "statute",
    regime: "civilFlexible",
    source: {
      sourceRecordId: `SRC-${id}`,
      statuteId: "KR-TEST-WFS",
      articlePath: "제1조 제1항",
      effectiveFrom: "2020-01-01",
      effectiveTo: null,
      verbatimHash: hash,
    },
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides,
    references: [],
    slots: [],
    preconditions,
    effect: {
      kind: "claim",
      holder: "partyA",
      counterparty: "partyB",
      action: actionTerm(`act_${id}`, "do", { label: id }),
    },
    validityEffect: null,
    koreanSummaryTemplate: id,
  });

  // 1) P0-1 canonical counterexample: A always active, B requires ruleEffective(A) & overrides A
  const ruleA = mk("A", { op: "fact", key: "on", label: "on" });
  const ruleB = mk(
    "B",
    { op: "ruleEffective", ruleId: "A", label: "A 발동" },
    [{ targetRuleId: "A", reason: "lexSpecialis", kind: "exclude" }],
  );
  // C depends on NOT(ruleEffective(A)) -> MUST stay unknown/inactive when A is UNDECIDED!
  const ruleC = mk("C", { op: "not", arg: { op: "ruleEffective", ruleId: "A", label: "A 미발동" } });

  const oscPkg: StatutePackage = {
    lawSlug: "wfs_osc",
    statuteId: "KR-TEST-WFS",
    title: "WFS 진동 테스트",
    regime: "civilFlexible",
    sourceTexts: [],
    rules: [ruleA, ruleB, ruleC],
  };

  const rep1 = evaluatePackageDetailed(oscPkg, "2024-01-01", { on: true });
  assert.equal(rep1.isStratified, false);
  assert.equal(rep1.convergenceStatus, "ODD_CYCLE_UNDECIDED");
  assert.ok(rep1.oddNegativeCycles.length >= 1);
  assert.ok(rep1.oscillatingCycles.length >= 1);
  assert.deepEqual([...rep1.undecidedRuleIds].sort(), ["A", "B", "C"]);
  assert.equal(rep1.results.find((r) => r.ruleId === "A")!.finalEffective, false);
  assert.equal(rep1.results.find((r) => r.ruleId === "B")!.finalEffective, false);
  assert.equal(rep1.results.find((r) => r.ruleId === "C")!.finalEffective, false);

  // Parity invariance: adding an unrelated rule D MUST NOT flip A or B!
  const ruleD = mk("D", { op: "fact", key: "on", label: "unrelated" });
  const rep2 = evaluatePackageDetailed({ ...oscPkg, rules: [ruleA, ruleB, ruleC, ruleD] }, "2024-01-01", { on: true });
  assert.equal(rep2.convergenceStatus, "ODD_CYCLE_UNDECIDED");
  assert.equal(rep2.results.find((r) => r.ruleId === "A")!.finalEffective, false);
  assert.equal(rep2.results.find((r) => r.ruleId === "B")!.finalEffective, false);
  assert.equal(rep2.results.find((r) => r.ruleId === "D")!.finalEffective, true);

  // 2) Positive unfounded self-loop: S :- ruleEffective(S) -> OUT (CONVERGED, not UNDECIDED!)
  const selfPos = mk("SELF-POS", { op: "ruleEffective", ruleId: "SELF-POS", label: "자기참조" });
  const selfRep = evaluatePackageDetailed({ ...oscPkg, rules: [selfPos] }, "2024-01-01", {});
  assert.equal(selfRep.convergenceStatus, "CONVERGED");
  assert.equal(selfRep.results[0]!.finalEffective, false);
  assert.equal(selfRep.results[0]!.overrideStatus, "INACTIVE");

  // 3) Asymmetric negative feedback: B requires NOT(ruleEffective(A)) & overrides A -> 2-neg-edge even cycle (WELL_FOUNDED_UNDECIDED, never biased to {B}!)
  const negB = mk(
    "NEG-B",
    { op: "not", arg: { op: "ruleEffective", ruleId: "A", label: "A 미발동" } },
    [{ targetRuleId: "A", reason: "lexSpecialis", kind: "exclude" }],
  );
  const negRep = evaluatePackageDetailed({ ...oscPkg, rules: [ruleA, negB] }, "2024-01-01", { on: true });
  assert.equal(negRep.convergenceStatus, "WELL_FOUNDED_UNDECIDED");
  assert.ok(negRep.evenNegativeCycles.length >= 1);
  assert.deepEqual([...negRep.undecidedRuleIds].sort(), ["A", "NEG-B"]);

  // 4) Pure override cycle X <-> Y -> WELL_FOUNDED_UNDECIDED (distinct from ruleEffective oscillation)
  const x = mk("X", { op: "fact", key: "on", label: "on" }, [{ targetRuleId: "Y", reason: "lexSpecialis" }]);
  const y = mk("Y", { op: "fact", key: "on", label: "on" }, [{ targetRuleId: "X", reason: "lexSpecialis" }]);
  const pureCycle = evaluatePackageDetailed({ ...oscPkg, rules: [x, y] }, "2024-01-01", { on: true });
  assert.equal(pureCycle.convergenceStatus, "WELL_FOUNDED_UNDECIDED");
  assert.equal(pureCycle.oscillatingCycles.length, 0);
  assert.ok(pureCycle.undecidedCycles.length >= 1);
});

test("K3 ValueExpr propagates unknownDependencies, performs Supervaluation on if(), and handles 0 bps vs null vs undefined", () => {
  // 1) Supervaluation: unknown condition where BOTH branches equal 500 -> known(500)
  const sameBranches: ValueExpr = {
    op: "if",
    label: "supervaluation same",
    condition: { op: "slot", slotId: "OPEN-SLOT", label: "미확정" },
    thenExpr: { op: "const", value: 500, unit: "KRW" },
    elseExpr: { op: "const", value: 500, unit: "KRW" },
  };
  const sameRes = evalValueExpr(sameBranches, { facts: {}, slotAssignment: { "OPEN-SLOT": "unknown" } });
  assert.equal(sameRes.status, "known");
  assert.equal(sameRes.value, 500);

  // 2) Divergent branches on unknown slot -> MUST stay unknown (NEVER collapse unknown slot to false!)
  const diffBranches: ValueExpr = {
    op: "if",
    label: "supervaluation diff",
    condition: { op: "slot", slotId: "OPEN-SLOT", label: "미확정" },
    thenExpr: { op: "const", value: 300, unit: "KRW" },
    elseExpr: { op: "const", value: 500, unit: "KRW" },
  };
  const diffRes = evalValueExpr(diffBranches, { facts: {}, slotAssignment: { "OPEN-SLOT": "unknown" } });
  assert.equal(diffRes.status, "unknown");
  assert.equal(diffRes.ok, false);
  assert.deepEqual(diffRes.unknownDependencies, ["OPEN-SLOT"]);

  // 3) 0 bps rent-freeze ordinance vs null (no ordinance) vs undefined (unknown ordinance)
  const capExpr: ValueExpr = {
    op: "if",
    label: "ordinance cap",
    condition: { op: "cmp", key: "localOrdinanceCapBps", comparator: "!=", value: null, label: "조례 제정" },
    thenExpr: {
      op: "min",
      label: "min(5%, ord)",
      args: [
        { op: "divFloor", numerator: { op: "factNum", key: "rent", unit: "KRW", label: "임대료" }, denominator: { op: "const", value: 20, unit: "SCALAR" } },
        {
          op: "divFloor",
          numerator: {
            op: "mul",
            args: [
              { op: "factNum", key: "rent", unit: "KRW", label: "임대료" },
              { op: "factNum", key: "localOrdinanceCapBps", unit: "RATIO_BPS", label: "조례상한" },
            ],
          },
          denominator: { op: "const", value: 10000, unit: "SCALAR" },
        },
      ],
    },
    elseExpr: { op: "divFloor", numerator: { op: "factNum", key: "rent", unit: "KRW", label: "임대료" }, denominator: { op: "const", value: 20, unit: "SCALAR" } },
  };

  // 0 bps freeze ordinance -> cap MUST be 0 (not 5%!)
  const freezeRes = evalValueExpr(capExpr, { rent: 100_000_000, localOrdinanceCapBps: 0 });
  assert.equal(freezeRes.status, "known");
  assert.equal(freezeRes.value, 0);

  // null (confirmed no ordinance) -> 5% statutory cap
  const noOrdRes = evalValueExpr(capExpr, { rent: 100_000_000, localOrdinanceCapBps: null });
  assert.equal(noOrdRes.status, "known");
  assert.equal(noOrdRes.value, 5_000_000);

  // undefined (unknown whether ordinance exists) -> MUST be unknown with dependency ["localOrdinanceCapBps"]
  const unkOrdRes = evalValueExpr(capExpr, { rent: 100_000_000 });
  assert.equal(unkOrdRes.status, "unknown");
  assert.ok(unkOrdRes.unknownDependencies.includes("localOrdinanceCapBps"));
});

test("v0.5 P1: Per-occurrence non-mutating BurdenOfProof prevents X v !X Non Liquet tautology and handles unproven cmp", () => {
  const txt = "테스트 규범";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-BOP",
    statuteId: "KR-BOP",
    statuteTitle: "증명책임 테스트법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);

  // Rule whose precondition is (X ∨ ¬X) — if unproven X were globally collapsed to boolean, X ∨ ¬X would tautologically evaluate to true!
  const tautRule: StatutoryRule = {
    id: "R-TAUT",
    title: "X 또는 ¬X 요건",
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: {
      op: "or",
      args: [
        { op: "fact", key: "disputedFact", label: "쟁점 사실 긍정" },
        { op: "not", arg: { op: "fact", key: "disputedFact", label: "쟁점 사실 부정" } },
      ],
    },
    effect: { kind: "claim", holder: "tenant", counterparty: "landlord", action: actionTerm("claim_relief") },
    validityEffect: null,
    koreanSummaryTemplate: "X 또는 ¬X",
  };

  const tautRes = evaluateRule(tautRule, {
    disputedFact: { kind: "unproven", burdenBearer: "tenant", std: "highProbability" },
  });
  assert.equal(tautRes.epistemicTruth, "unknown");
  assert.equal(tautRes.burdenResolvedActive, false, "Proponent MUST NOT win X ∨ ¬X via Non Liquet!");
  assert.equal(tautRes.burdenResolutionTrace.length, 2);
  assert.equal(tautRes.burdenResolutionTrace[0]!.negatedInBranch, false);
  assert.equal(tautRes.burdenResolutionTrace[1]!.negatedInBranch, true);

  // Unproven fact inside a numeric `cmp` resolves cleanly by burden without boolean-vs-number error
  const cmpRule: StatutoryRule = {
    ...tautRule,
    id: "R-CMP-BOP",
    preconditions: { op: "fact", key: "baseOk", label: "기본 요건" },
    exceptions: {
      op: "cmp",
      key: "overdueRentMonths",
      comparator: ">=",
      value: 2,
      burdenOfProof: { bearer: "landlord", role: "impeditive", standard: "highProbability" },
      label: "2기 차임 연체",
    },
  };
  const cmpRes = evaluateRule(cmpRule, {
    baseOk: true,
    overdueRentMonths: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
  });
  // Landlord bears impeditive burden on exception -> unproven exception fails -> tenant's rule ACTIVATES!
  assert.equal(cmpRes.burdenResolvedActive, true);
  assert.equal(cmpRes.burdenResolutionTrace[0]!.targetKind, "cmp");
  assert.equal(cmpRes.burdenResolutionTrace[0]!.propositionRole, "impeditive");
});

test("v0.5 P1: Executable OverrideKind (RuleModification capMin/replace/actionPatch, invalidationScope, conflict_detector & Gate 2)", () => {
  const txt = "수정·무효화 테스트 규범";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-MOD",
    statuteId: "KR-MOD",
    statuteTitle: "규범수정 테스트법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);

  const baseRule: StatutoryRule = {
    id: "R-BASE",
    title: "기본 상한 500만원",
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: true,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "ok", label: "기본 요건" },
    quantitativeOutputs: {
      maxCapWon: {
        label: "최대 상한액",
        unit: "KRW",
        expr: { op: "const", value: 5_000_000, unit: "KRW" },
      },
    },
    effect: {
      kind: "power",
      holder: "landlord",
      subject: "tenant",
      legalChange: actionTerm("increase_rent", "do", { qualifiers: { capPct: 5 } }),
    },
    validityEffect: null,
    koreanSummaryTemplate: "기본 상한",
  };

  const modCapRule: StatutoryRule = {
    ...baseRule,
    id: "R-MOD-CAP",
    title: "조례 하향 수정 (300만원 상한)",
    rank: "localOrdinance",
    delegatedFrom: "R-BASE",
    quantitativeOutputs: undefined,
    overrides: [
      {
        targetRuleId: "R-BASE",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          actionPatch: { qualifiersPatch: { capPct: 3 } },
          quantitativeMods: [{ outputKey: "maxCapWon", strategy: "capMin", constantValue: 3_000_000 }],
          note: "지역 조례 3% 하향 캡",
        },
      },
    ],
    effect: {
      kind: "power",
      holder: "municipality",
      subject: "landlord",
      legalChange: actionTerm("cap_rent_increase_ordinance"),
    },
  };

  const pkg: StatutePackage = {
    lawSlug: "mod_test",
    statuteId: "KR-MOD",
    title: "수정 테스트",
    regime: "civilFlexible",
    sourceTexts: [src],
    rules: [baseRule, modCapRule],
  };

  const report = evaluatePackageDetailed(pkg, "2026-06-01", { ok: true });
  const rBase = report.results.find((r) => r.ruleId === "R-BASE")!;
  assert.equal(rBase.finalEffective, true);
  assert.equal(rBase.computedValues.maxCapWon?.value, 3_000_000);
  assert.ok(rBase.effectiveModification);
  const effAct = rBase.effectiveModification!.effectiveActionSpec;
  assert.equal(typeof effAct === "object" ? effAct.qualifiers?.capPct : undefined, 3);

  // Equal-priority conflicting `replace` modifiers are explicitly flagged in `modificationConflicts`
  const repA: StatutoryRule = {
    ...baseRule,
    id: "R-REP-A",
    quantitativeOutputs: undefined,
    overrides: [
      {
        targetRuleId: "R-BASE",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { quantitativeMods: [{ outputKey: "maxCapWon", strategy: "replace", constantValue: 2_000_000 }] },
      },
    ],
    effect: { kind: "privilege", holder: "agencyA", counterparty: "landlord", action: actionTerm("mod_a") },
  };
  const repB: StatutoryRule = {
    ...repA,
    id: "R-REP-B",
    overrides: [
      {
        targetRuleId: "R-BASE",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { quantitativeMods: [{ outputKey: "maxCapWon", strategy: "replace", constantValue: 4_000_000 }] },
      },
    ],
    effect: { kind: "privilege", holder: "agencyB", counterparty: "landlord", action: actionTerm("mod_b") },
  };
  const repReport = evaluatePackageDetailed({ ...pkg, rules: [baseRule, repA, repB] }, "2026-06-01", { ok: true });
  const rBaseRep = repReport.results.find((r) => r.ruleId === "R-BASE")!;
  assert.equal(rBaseRep.modificationConflicts?.length, 1);

  // `invalidate` with `invalidationScope: "abInitio"` records scope
  const invRule: StatutoryRule = {
    ...baseRule,
    id: "R-INV",
    rank: "constitution",
    normCategory: "competence",
    quantitativeOutputs: undefined,
    overrides: [{ targetRuleId: "R-BASE", reason: "lexSuperior", kind: "invalidate", invalidationScope: "abInitio" }],
    effect: { kind: "power", holder: "constitutionalCourt", subject: "legislature", legalChange: actionTerm("strike_down") },
  };
  const invReport = evaluatePackageDetailed({ ...pkg, rules: [baseRule, invRule] }, "2026-06-01", { ok: true });
  const rBaseInv = invReport.results.find((r) => r.ruleId === "R-BASE")!;
  assert.equal(rBaseInv.overrideStatus, "INVALIDATED");
  assert.deepEqual(rBaseInv.invalidationScopes, ["abInitio"]);

  // `conflict_detector.ts` MUST NOT treat `kind: "modify"` as defeating/resolving a Hohfeld contradiction!
  const conflictingModifier: StatutoryRule = {
    ...baseRule,
    id: "R-CONFLICT-MOD",
    quantitativeOutputs: undefined,
    overrides: [{ targetRuleId: "R-BASE", reason: "lexSpecialis", kind: "modify" }],
    effect: {
      kind: "disability",
      bearer: "landlord",
      counterparty: "tenant",
      blockedChange: actionTerm("increase_rent", "do", { qualifiers: { capPct: 5 } }),
    },
  };
  const conflicts = detectImplicitConflicts([baseRule, conflictingModifier]);
  assert.equal(conflicts.length, 1);
  assert.equal(conflicts[0]!.status, "UNRESOLVED", "kind='modify' must NOT mask an unresolved Hohfeld conflict");

  // Gate 2 catches INVALID_RANK_FOR_INVALIDATION, INVALID_MODIFICATION_TARGET, and REBUT_WITHOUT_CONFLICT_USE_EXCLUDE
  const badModPkg: StatutePackage = {
    ...pkg,
    rules: [
      baseRule,
      {
        ...modCapRule,
        id: "R-BAD-INV",
        normCategory: "conduct",
        overrides: [
          { targetRuleId: "R-BASE", reason: "lexSpecialis", kind: "invalidate" },
          {
            targetRuleId: "R-BASE",
            reason: "lexSpecialis",
            kind: "modify",
            modification: { quantitativeMods: [{ outputKey: "nonExistentKey", strategy: "capMin", constantValue: 1 }] },
          },
          { targetRuleId: "R-BASE", reason: "lexSpecialis", kind: "rebut" },
        ],
      },
    ],
  };
  const diags = lintStatutePackage(badModPkg);
  assert.ok(diags.some((d) => d.code === "INVALID_RANK_FOR_INVALIDATION"));
  assert.ok(diags.some((d) => d.code === "INVALID_MODIFICATION_TARGET"));
  assert.ok(diags.some((d) => d.code === "REBUT_WITHOUT_CONFLICT_USE_EXCLUDE"));
});

test("v0.6 P0-2: 3-valued WFS preserves EPISTEMICALLY_UNDECIDED on missing facts and supports all 5 NormDependency modes", () => {
  const txt = "3치 WFS 테스트 규범";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-WFS3",
    statuteId: "KR-WFS3",
    statuteTitle: "3치 WFS 테스트법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);
  const mk = (
    id: string,
    preconditions: StatutoryRule["preconditions"],
    overrides: StatutoryRule["overrides"] = [],
    extra: Partial<StatutoryRule> = {},
  ): StatutoryRule => ({
    id,
    title: id,
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides,
    references: [],
    slots: [],
    preconditions,
    effect: {
      kind: "claim",
      holder: "partyA",
      counterparty: "partyB",
      action: actionTerm(`act_${id}`, "do", { label: id }),
    },
    validityEffect: null,
    koreanSummaryTemplate: id,
    ...extra,
  });

  // 1) Missing fact Q on B MUST keep B and C := NOT ruleEffective(B) EPISTEMICALLY_UNDECIDED (never OUT->IN!)
  //    While false fact P on A makes A INACTIVE and D := NOT ruleEffective(A) ACCEPTED!
  const ruleA = mk("A", { op: "fact", key: "factP", label: "P" });
  const ruleB = mk("B", { op: "fact", key: "factQ", label: "Q" });
  const ruleC = mk("C", { op: "not", arg: { op: "ruleEffective", ruleId: "B", label: "NOT B" } });
  const ruleD = mk("D", { op: "not", arg: { op: "ruleEffective", ruleId: "A", label: "NOT A" } });

  const pkg: StatutePackage = {
    lawSlug: "wfs3_test",
    statuteId: "KR-WFS3",
    title: "3치 WFS",
    regime: "civilFlexible",
    sourceTexts: [src],
    rules: [ruleA, ruleB, ruleC, ruleD],
  };

  const rep = evaluatePackageDetailed(pkg, "2024-01-01", { factP: false });
  assert.equal(rep.convergenceStatus, "EPISTEMICALLY_UNDECIDED");
  assert.equal(rep.oddNegativeCycles.length, 0);
  assert.equal(rep.evenNegativeCycles.length, 0);
  assert.equal(rep.results.find((r) => r.ruleId === "A")!.overrideStatus, "INACTIVE");
  assert.equal(rep.results.find((r) => r.ruleId === "D")!.overrideStatus, "ACCEPTED");
  assert.equal(rep.results.find((r) => r.ruleId === "B")!.overrideStatus, "EPISTEMICALLY_UNDECIDED");
  assert.equal(rep.results.find((r) => r.ruleId === "C")!.overrideStatus, "EPISTEMICALLY_UNDECIDED");
  assert.equal(rep.results.find((r) => r.ruleId === "C")!.finalEffective, false);

  // 2) Isolation of cycle-affected undecided rules vs purely epistemic missing-fact rules
  const cycX = mk("CYC-X", { op: "fact", key: "on", label: "on" });
  const cycY = mk(
    "CYC-Y",
    { op: "ruleEffective", ruleId: "CYC-X", label: "X" },
    [{ targetRuleId: "CYC-X", reason: "lexSpecialis", kind: "exclude" }],
  );
  const unrelatedZ = mk("UNRELATED-Z", { op: "fact", key: "missingZ", label: "missingZ" });
  const mixedRep = evaluatePackageDetailed(
    { ...pkg, rules: [cycX, cycY, unrelatedZ] },
    "2024-01-01",
    { on: true },
  );
  assert.equal(mixedRep.convergenceStatus, "ODD_CYCLE_UNDECIDED");
  assert.equal(mixedRep.results.find((r) => r.ruleId === "CYC-X")!.overrideStatus, "CYCLE_UNDECIDED");
  assert.equal(mixedRep.results.find((r) => r.ruleId === "UNRELATED-Z")!.overrideStatus, "EPISTEMICALLY_UNDECIDED");

  // 3) Typed NormDependency: procedurallyEstablished breaks A-cycle when R-EXCL checks R-BASE's raw body while overriding R-BASE
  const rBase = mk("R-BASE", { op: "fact", key: "baseFact", label: "base" });
  const rExcl = mk(
    "R-EXCL",
    {
      op: "and",
      args: [
        { op: "ruleEffective", ruleId: "R-BASE", dependency: "procedurallyEstablished", label: "R-BASE 절차 충족" },
        { op: "fact", key: "specialFlag", label: "특별사유" },
      ],
    },
    [{ targetRuleId: "R-BASE", reason: "lexSpecialis", kind: "exclude" }],
  );
  const rValidCheck = mk("R-VALID", {
    op: "ruleEffective",
    ruleId: "R-BASE",
    dependency: "normValid",
    label: "R-BASE 규범 유효",
  });
  const rCondCheck = mk("R-COND", {
    op: "ruleEffective",
    ruleId: "R-BASE",
    dependency: "conditionsSatisfied",
    label: "R-BASE 순수 요건 충족",
  });
  const depRep = evaluatePackageDetailed(
    { ...pkg, rules: [rBase, rExcl, rValidCheck, rCondCheck] },
    "2024-01-01",
    { baseFact: true, specialFlag: true },
  );
  assert.equal(depRep.convergenceStatus, "CONVERGED");
  assert.equal(depRep.results.find((r) => r.ruleId === "R-EXCL")!.overrideStatus, "ACCEPTED");
  assert.equal(depRep.results.find((r) => r.ruleId === "R-BASE")!.overrideStatus, "OVERRIDDEN");
  assert.equal(depRep.results.find((r) => r.ruleId === "R-VALID")!.overrideStatus, "ACCEPTED");
  assert.equal(depRep.results.find((r) => r.ruleId === "R-COND")!.overrideStatus, "ACCEPTED");

  // 4) normValid becomes false when invalidated, and legalEffectObtained becomes false when postActivation voids target
  const rVoidTarget = mk("R-VT", { op: "fact", key: "on", label: "on" });
  const rPostVoidMod = mk(
    "R-PVM",
    { op: "fact", key: "voidIt", label: "voidIt" },
    [
      {
        targetRuleId: "R-VT",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          postActivation: { validityOverride: { kind: "void", reason: "사후 무효" } },
        },
      },
    ],
  );
  const rNeedsEffect = mk("R-EFF", {
    op: "ruleEffective",
    ruleId: "R-VT",
    dependency: "legalEffectObtained",
    label: "R-VT 법적효과 발생",
  });
  const effRep = evaluatePackageDetailed(
    { ...pkg, rules: [rVoidTarget, rPostVoidMod, rNeedsEffect] },
    "2024-01-01",
    { on: true, voidIt: true },
  );
  assert.equal(effRep.results.find((r) => r.ruleId === "R-VT")!.overrideStatus, "ACCEPTED");
  assert.equal(effRep.results.find((r) => r.ruleId === "R-EFF")!.overrideStatus, "INACTIVE");
});

test("v0.6 P0-3: Two-phase RuleModification evaluates preActivation parameterMods inside WFS with interval monotonicity", () => {
  const txt = "2단계 규범수정 테스트";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-2P",
    statuteId: "KR-2P",
    statuteTitle: "2단계 수정법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);

  const baseCapRule: StatutoryRule = {
    id: "R-RENT-BASE",
    title: "기본 5% 상한 증액권",
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: true,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    parameters: {
      maxCapBps: { op: "const", value: 500, unit: "RATIO_BPS", label: "법정 5% 상한" },
    },
    preconditions: {
      op: "cmpExpr",
      left: { op: "factNum", key: "requestedBps", unit: "RATIO_BPS", label: "요청 증액률(bps)" },
      comparator: "<=",
      right: { op: "param", key: "maxCapBps", unit: "RATIO_BPS", label: "적용 상한(bps)" },
      label: "요청 증액률이 적용 상한 이하",
    },
    quantitativeOutputs: {
      appliedCapBps: {
        label: "적용 상한(bps)",
        unit: "RATIO_BPS",
        expr: { op: "param", key: "maxCapBps", unit: "RATIO_BPS", label: "적용 상한(bps)" },
      },
    },
    effect: { kind: "power", holder: "landlord", subject: "tenant", legalChange: actionTerm("increase_rent") },
    validityEffect: null,
    koreanSummaryTemplate: "기본 증액권",
  };

  const ordLowerCapRule: StatutoryRule = {
    ...baseCapRule,
    id: "R-ORD-3PCT",
    title: "조례 3% 하향 수정",
    rank: "localOrdinance",
    delegatedFrom: "R-RENT-BASE",
    parameters: undefined,
    quantitativeOutputs: undefined,
    preconditions: { op: "fact", key: "ordinanceApplies", label: "3% 조례 지역" },
    overrides: [
      {
        targetRuleId: "R-RENT-BASE",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          preActivation: {
            parameterMods: [{ outputKey: "maxCapBps", strategy: "capMin", constantValue: 300 }],
          },
          note: "조례로 활성화 전 상한을 300bps로 하향",
        },
      },
    ],
    effect: { kind: "power", holder: "municipality", subject: "landlord", legalChange: actionTerm("lower_rent_cap") },
  };

  const pkg: StatutePackage = {
    lawSlug: "two_phase_mod",
    statuteId: "KR-2P",
    title: "2단계 수정",
    regime: "civilFlexible",
    sourceTexts: [src],
    rules: [baseCapRule, ordLowerCapRule],
  };

  // 1) Active 3% ordinance with 4% request -> target MUST NOT activate! (Fixes v0.5 P0-3!)
  const blocked = evaluatePackageDetailed(pkg, "2026-01-01", { ordinanceApplies: true, requestedBps: 400 });
  const rBlocked = blocked.results.find((r) => r.ruleId === "R-RENT-BASE")!;
  assert.equal(rBlocked.finalEffective, false);
  assert.equal(rBlocked.overrideStatus, "INACTIVE");

  // 2) Active 3% ordinance with 2.5% request -> target ACTIVATES with resolved param = 300 bps
  const allowed = evaluatePackageDetailed(pkg, "2026-01-01", { ordinanceApplies: true, requestedBps: 250 });
  const rAllowed = allowed.results.find((r) => r.ruleId === "R-RENT-BASE")!;
  assert.equal(rAllowed.finalEffective, true);
  assert.equal(rAllowed.computedValues.appliedCapBps?.value, 300);

  // 3) Undecided ordinance modifier (ordinanceApplies omitted):
  //    - requestedBps = 400 holds for 500 but fails for 300 -> EPISTEMICALLY_UNDECIDED
  const unkMid = evaluatePackageDetailed(pkg, "2026-01-01", { requestedBps: 400 });
  assert.equal(unkMid.results.find((r) => r.ruleId === "R-RENT-BASE")!.overrideStatus, "EPISTEMICALLY_UNDECIDED");
  //    - requestedBps = 200 holds for BOTH 500 and 300 -> ACCEPTED (interval-monotonic!)
  const unkLow = evaluatePackageDetailed(pkg, "2026-01-01", { requestedBps: 200 });
  assert.equal(unkLow.results.find((r) => r.ruleId === "R-RENT-BASE")!.overrideStatus, "ACCEPTED");
});

test("v0.6 P1-4: Unified highest-priority-wins across all 6 ActionTermModification fields + post-modification conflict detection", () => {
  const txt = "수정 우선순위 및 수정 후 충돌 테스트";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-P14",
    statuteId: "KR-P14",
    statuteTitle: "수정충돌법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);

  const rTarget: StatutoryRule = {
    id: "R-T",
    title: "기본 행위 의무",
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: true,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "on", label: "on" },
    effect: {
      kind: "duty",
      bearer: "landlord",
      beneficiary: "tenant",
      action: actionTerm("deliver_house", "do", { verb: "deliver", object: "house", label: "주택 인도" }),
    },
    validityEffect: null,
    koreanSummaryTemplate: "주택 인도 의무",
  };

  // Higher-rank statute modifier sets polarity="refrain" + all 6 fields
  const rHighMod: StatutoryRule = {
    ...rTarget,
    id: "R-MOD-HIGH",
    rank: "constitution",
    overrides: [
      {
        targetRuleId: "R-T",
        reason: "lexSuperior",
        kind: "modify",
        modification: {
          postActivation: {
            actionPatch: {
              actionId: "deliver_house",
              polarity: "refrain",
              verb: "forbid_deliver",
              object: "restricted_house",
              label: "헌법상 인도 금지",
              qualifiersPatch: { scope: "national" },
            },
          },
        },
      },
    ],
    effect: { kind: "power", holder: "state", subject: "landlord", legalChange: actionTerm("restrict_delivery") },
  };

  // Lower-rank localOrdinance tries to flip polarity back to "do" and overwrite all 6 fields -> MUST NOT override constitution!
  const rLowMod: StatutoryRule = {
    ...rTarget,
    id: "R-MOD-LOW",
    rank: "localOrdinance",
    delegatedFrom: "R-T",
    overrides: [
      {
        targetRuleId: "R-T",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          postActivation: {
            actionPatch: {
              actionId: "low_action",
              polarity: "do",
              verb: "low_verb",
              object: "low_object",
              label: "조례상 허용",
              qualifiersPatch: { scope: "local" },
            },
          },
        },
      },
    ],
    effect: { kind: "power", holder: "municipality", subject: "landlord", legalChange: actionTerm("allow_delivery") },
  };

  // Peer rule R-PEER also has Duty(landlord->tenant, do deliver_house): NO conflict originally with R-T,
  // but AFTER R-MOD-HIGH flips R-T to refrain deliver_house, runtimeConflicts & multi-relation MUST detect DEONTIC_POLARITY_CONFLICT!
  const rPeer: StatutoryRule = {
    ...rTarget,
    id: "R-PEER",
    title: "동일 인도 의무(충돌 검출 대상)",
    effect: {
      kind: "duty",
      bearer: "landlord",
      beneficiary: "tenant",
      action: actionTerm("deliver_house", "do", {
        verb: "deliver",
        object: "house",
        qualifiers: { scope: "national" },
        label: "주택 인도",
      }),
    },
  };

  const pkg: StatutePackage = {
    lawSlug: "mod_priority_conflict",
    statuteId: "KR-P14",
    title: "수정 우선순위",
    regime: "civilFlexible",
    sourceTexts: [src],
    rules: [rTarget, rHighMod, rLowMod, rPeer],
  };

  const sysReport = evaluateLegalSystem([pkg], "2026-01-01", { on: true });
  const rTRes = sysReport.results.find((r) => r.ruleId === "R-T")!;
  assert.equal(rTRes.finalEffective, true);
  const effAct = rTRes.effectiveModification!.effectiveActionSpec;
  assert.ok(typeof effAct === "object");
  assert.equal(effAct.actionId, "deliver_house", "Higher-rank statute actionId must win");
  assert.equal(effAct.polarity, "refrain", "Higher-rank statute polarity must win over lower-rank ordinance");
  assert.equal(effAct.verb, "forbid_deliver");
  assert.equal(effAct.object, "restricted_house");
  assert.equal(effAct.label, "헌법상 인도 금지");
  assert.equal(effAct.qualifiers?.scope, "national");

  // Post-modification runtime conflict detection in evaluateLegalSystem!
  assert.ok(
    sysReport.runtimeConflicts.some(
      (c) =>
        c.conflictType === "DEONTIC_POLARITY_CONFLICT" &&
        ((c.ruleAId === "R-T" && c.ruleBId === "R-PEER") || (c.ruleAId === "R-PEER" && c.ruleBId === "R-T")),
    ),
    "evaluateLegalSystem MUST detect Hohfeld conflict introduced by post-activation ActionTermModification",
  );

  // Post-modification conflict detection in evaluateMultiRelationCase (across REL-1 and REL-2 on same house)!
  const multiReport = evaluateMultiRelationCase([pkg], {
    defaultTimeline: "2026-01-01",
    entities: [
      { entityId: "E-LL", kind: "naturalPerson", name: "임대인" },
      { entityId: "E-TN", kind: "naturalPerson", name: "임차인" },
      { entityId: "E-ST", kind: "stateOrgan", name: "국가" },
      { entityId: "E-MU", kind: "stateOrgan", name: "지자체" },
      { entityId: "E-HOUSE", kind: "property", name: "대상 주택" },
    ],
    relations: [
      {
        binding: {
          relationId: "REL-1",
          roleBindings: { landlord: "E-LL", tenant: "E-TN", state: "E-ST", municipality: "E-MU" },
          objectBindings: { house: "E-HOUSE" },
        },
        facts: { on: true },
      },
      {
        binding: {
          relationId: "REL-2",
          roleBindings: { landlord: "E-LL", tenant: "E-TN", state: "E-ST", municipality: "E-MU" },
          objectBindings: { house: "E-HOUSE" },
        },
        facts: { on: true },
      },
    ],
  });
  assert.ok(
    multiReport.crossRelationConflicts.some((c) => c.conflictType === "DEONTIC_POLARITY_CONFLICT"),
    "evaluateMultiRelationCase MUST bind post-modification effective Hohfeld positions and detect cross-relation conflicts",
  );
});

test("v0.6 Unified evalConditionCore: ProofStandard alignment, static slot burden precedence, undecided preservation & Gate 2 checks", () => {
  const txt = "통합 평가기 및 Gate 2 검증";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-CORE",
    statuteId: "KR-CORE",
    statuteTitle: "통합 테스트법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);

  // 1) ProofStandard declared only in burdenOfProof.standard MUST ALSO apply to Layer 1 epistemicTruth!
  const stdRule: StatutoryRule = {
    id: "R-STD",
    title: "증명도 정합성",
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [
      {
        slotId: "SLOT-LANDLORD-EXC",
        label: "임대인 거절사유",
        slotKind: { kind: "normativeSlot", burdenBearer: "landlord" },
        sourceRecordId: src.id,
        proofStandard: "highProbability",
      },
    ],
    preconditions: {
      op: "fact",
      key: "strictFact",
      burdenOfProof: { bearer: "tenant", role: "constitutive", standard: "beyondReasonableDoubt" },
      label: "엄격 증명 사실",
    },
    exceptions: {
      op: "slot",
      slotId: "SLOT-LANDLORD-EXC",
      label: "임대인 거절사유",
    },
    effect: { kind: "claim", holder: "tenant", counterparty: "landlord", action: actionTerm("claim_x") },
    validityEffect: null,
    koreanSummaryTemplate: "증명도 테스트",
  };

  // Under-proved fact (primaFacie < beyondReasonableDoubt): Layer 1 epistemic MUST be "unknown" (NOT "true"!)
  const underRes = evaluateRule(stdRule, {
    strictFact: { kind: "proved", std: "primaFacie" },
  });
  assert.equal(underRes.epistemicTruth, "unknown");
  assert.equal(underRes.adjudicativeTruth, "false");
  assert.equal(underRes.burdenResolvedActive, false);

  // 2) Static Plane 1 slot.slotKind.burdenBearer ("landlord") MUST beat caller inp.burdenBearer ("tenant")!
  const hijackRes = evaluateRule(
    stdRule,
    { strictFact: { kind: "proved", std: "beyondReasonableDoubt" } },
    { "SLOT-LANDLORD-EXC": { kind: "unproven", burdenBearer: "tenant", std: "highProbability" } },
  );
  // Landlord bears statutory burden on exception -> unproven exception resolves to FALSE -> tenant's rule ACTIVATES!
  assert.equal(hijackRes.adjudicativeTruth, "true");
  assert.equal(hijackRes.burdenResolvedActive, true);
  assert.equal(hijackRes.burdenResolutionTrace[0]!.burdenBearer, "landlord");

  // 3) "undecided" slot MUST remain "unknown" in both Layer 1 (epistemicTruth) and Layer 2 (adjudicativeTruth)!
  const undecidedRes = evaluateRule(
    stdRule,
    { strictFact: { kind: "proved", std: "beyondReasonableDoubt" } },
    { "SLOT-LANDLORD-EXC": "undecided" },
  );
  assert.equal(undecidedRes.epistemicTruth, "unknown");
  assert.equal(undecidedRes.adjudicativeTruth, "unknown");
  assert.equal(undecidedRes.burdenResolvedActive, true, "Layer 3 civil pleading closure preserves unpleaded exception");

  // 4) Gate 2 catches CONFLICTING_PROOF_STANDARD, INCONSISTENT_BURDEN_OF_PROOF_SPEC,
  //    CONFLICTING_OVERRIDE_KINDS, UNDECLARED_PARAM_REFERENCE, and invalid preActivation.parameterMods
  const targetRule: StatutoryRule = {
    ...stdRule,
    id: "R-TARGET",
    slots: [],
    preconditions: { op: "fact", key: "ok", label: "ok" },
    exceptions: undefined,
  };
  const badGate2Rule: StatutoryRule = {
    ...stdRule,
    id: "R-BAD-G2",
    slots: [],
    overrides: [
      { targetRuleId: "R-TARGET", reason: "lexSpecialis", kind: "exclude" },
      {
        targetRuleId: "R-TARGET",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          preActivation: {
            parameterMods: [{ outputKey: "missingParam", strategy: "capMin", constantValue: 100 }],
          },
        },
      },
    ],
    preconditions: {
      op: "and",
      args: [
        {
          op: "fact",
          key: "f1",
          requiredProofStandard: "primaFacie",
          burdenOfProof: { bearer: "landlord", role: "constitutive", standard: "highProbability" },
          label: "충돌 증명도+모순 증명책임",
        },
        {
          op: "cmpExpr",
          left: { op: "param", key: "undeclaredP", label: "미선언 파라미터" },
          comparator: "<=",
          right: { op: "const", value: 10 },
          label: "미선언 파라미터 참조",
        },
      ],
    },
    exceptions: undefined,
  };
  const g2Diags = lintStatutePackage({
    lawSlug: "g2_v06",
    statuteId: "KR-CORE",
    title: "Gate2 v0.6",
    regime: "civilFlexible",
    sourceTexts: [src],
    rules: [targetRule, badGate2Rule],
  });
  assert.ok(g2Diags.some((d) => d.code === "CONFLICTING_PROOF_STANDARD"));
  assert.ok(g2Diags.some((d) => d.code === "INCONSISTENT_BURDEN_OF_PROOF_SPEC"));
  assert.ok(g2Diags.some((d) => d.code === "CONFLICTING_OVERRIDE_KINDS"));
  assert.ok(g2Diags.some((d) => d.code === "UNDECLARED_PARAM_REFERENCE"));
  assert.ok(g2Diags.some((d) => d.code === "INVALID_MODIFICATION_TARGET"));
});

test("v0.6 Adversarial Round 1 Regressions (CE1-CE13): WFS interval monotonicity on E, component-indexed SCC, priority/conflict invariance, expander & Gate 2", () => {
  const txt = "적대적 회귀 테스트";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-ADV",
    statuteId: "KR-ADV",
    statuteTitle: "적대적 테스트법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);
  const mk = (id: string, partial: Partial<StatutoryRule>): StatutoryRule => ({
    id,
    title: id,
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "on", label: "on" },
    effect: { kind: "claim", holder: "tenant", counterparty: "landlord", action: actionTerm(`act_${id}`) },
    validityEffect: null,
    koreanSummaryTemplate: id,
    ...partial,
  });

  // CE1 (CRITICAL): Undecided parameter modifier causing div-by-zero in quantitativeOutputs MUST keep
  // D := legalEffectObtained(R) and X := NOT(D) UNDECIDED (NEVER both ACCEPTED!)
  const rDiv = mk("R-DIV", {
    parameters: { d: { op: "const", value: 1, unit: "SCALAR" } },
    quantitativeOutputs: {
      q: {
        label: "100/d",
        unit: "SCALAR",
        expr: { op: "divFloor", numerator: { op: "const", value: 100 }, denominator: { op: "param", key: "d", label: "d" } },
      },
    },
  });
  const mZero = mk("M-ZERO", {
    preconditions: { op: "fact", key: "unk_fact", label: "미확인 사실" },
    overrides: [
      {
        targetRuleId: "R-DIV",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { preActivation: { parameterMods: [{ outputKey: "d", strategy: "replace", constantValue: 0 }] } },
      },
    ],
  });
  const dEff = mk("D-EFF", {
    preconditions: { op: "ruleEffective", ruleId: "R-DIV", dependency: "legalEffectObtained", label: "효과 발생" },
  });
  const xNotD = mk("X-NOT-D", {
    preconditions: { op: "not", arg: { op: "ruleEffective", ruleId: "D-EFF", dependency: "normAccepted", label: "D 미발동" } },
  });
  const ce1Rep = evaluatePackageDetailed(
    { lawSlug: "ce1", statuteId: "KR-ADV", title: "CE1", regime: "civilFlexible", sourceTexts: [src], rules: [rDiv, mZero, dEff, xNotD] },
    "2024-01-01",
    { on: true },
  );
  assert.equal(ce1Rep.results.find((r) => r.ruleId === "D-EFF")!.overrideStatus, "EPISTEMICALLY_UNDECIDED");
  assert.equal(ce1Rep.results.find((r) => r.ruleId === "X-NOT-D")!.overrideStatus, "EPISTEMICALLY_UNDECIDED");

  // CE2a/CE2b: R-EXCL reads procedurallyEstablished(R-BASE) & overrides R-BASE -> stratified!
  // With baseFact omitted, MUST be EPISTEMICALLY_UNDECIDED (NOT ODD_CYCLE_UNDECIDED!)
  const rB = mk("R-B", { preconditions: { op: "fact", key: "baseFact", label: "base" } });
  const rE = mk("R-E", {
    preconditions: {
      op: "and",
      args: [
        { op: "ruleEffective", ruleId: "R-B", dependency: "procedurallyEstablished", label: "R-B 절차" },
        { op: "fact", key: "sp", label: "sp" },
      ],
    },
    overrides: [{ targetRuleId: "R-B", reason: "lexSpecialis", kind: "exclude" }],
  });
  const ce2a = evaluatePackageDetailed(
    { lawSlug: "ce2", statuteId: "KR-ADV", title: "CE2", regime: "civilFlexible", sourceTexts: [src], rules: [rB, rE] },
    "2024-01-01",
    { baseFact: true, sp: true },
  );
  assert.equal(ce2a.isStratified, true, "P(R-B) -> A(R-E) -> A(R-B) is stratified across components");
  const ce2b = evaluatePackageDetailed(
    { lawSlug: "ce2", statuteId: "KR-ADV", title: "CE2", regime: "civilFlexible", sourceTexts: [src], rules: [rB, rE] },
    "2024-01-01",
    { sp: true },
  );
  assert.equal(ce2b.convergenceStatus, "EPISTEMICALLY_UNDECIDED");
  assert.equal(ce2b.oddNegativeCycles.length, 0);

  // CE3: normValid self-cycle when target X-OUT is INACTIVE -> MUST detect ODD_CYCLE_UNDECIDED!
  const xOut = mk("X-OUT", { preconditions: { op: "fact", key: "xOn", label: "xOn" } });
  const iSelf = mk("I-SELF", {
    rank: "constitution",
    normCategory: "competence",
    preconditions: { op: "ruleEffective", ruleId: "X-OUT", dependency: "normValid", label: "X-OUT 유효" },
    overrides: [{ targetRuleId: "X-OUT", reason: "lexSuperior", kind: "invalidate" }],
  });
  const ce3 = evaluatePackageDetailed(
    { lawSlug: "ce3", statuteId: "KR-ADV", title: "CE3", regime: "civilFlexible", sourceTexts: [src], rules: [xOut, iSelf] },
    "2024-01-01",
    { xOn: false },
  );
  assert.equal(ce3.convergenceStatus, "ODD_CYCLE_UNDECIDED");
  assert.ok(ce3.oddNegativeCycles.length >= 1);
  assert.equal(ce3.results.find((r) => r.ruleId === "I-SELF")!.overrideStatus, "CYCLE_UNDECIDED");

  // CE5 + CE7: Lower-rank unknown replace MUST NOT clobber higher-rank known replace; higher-rank valid beats lower-rank void for legalEffectObtained
  const rQuant = mk("R-Q", {
    quantitativeOutputs: { amt: { label: "금액", unit: "KRW", expr: { op: "const", value: 100 } } },
  });
  const mConst = mk("M-CONST", {
    rank: "constitution",
    overrides: [
      {
        targetRuleId: "R-Q",
        reason: "lexSuperior",
        kind: "modify",
        modification: {
          postActivation: {
            validityOverride: { kind: "valid" },
            quantitativeMods: [{ outputKey: "amt", strategy: "replace", constantValue: 500 }],
          },
        },
      },
    ],
  });
  const mOrd = mk("M-ORD", {
    rank: "localOrdinance",
    delegatedFrom: "R-Q",
    overrides: [
      {
        targetRuleId: "R-Q",
        reason: "lexSpecialis",
        kind: "modify",
        modification: {
          postActivation: {
            validityOverride: { kind: "void", reason: "하위 조례 무효" },
            quantitativeMods: [{ outputKey: "amt", strategy: "replace", expr: { op: "factNum", key: "missingAmt", label: "누락액" } }],
          },
        },
      },
    ],
  });
  const rUsesQ = mk("R-USES-Q", {
    preconditions: { op: "ruleEffective", ruleId: "R-Q", dependency: "legalEffectObtained", label: "R-Q 효과" },
  });
  const ce57 = evaluatePackageDetailed(
    { lawSlug: "ce57", statuteId: "KR-ADV", title: "CE57", regime: "civilFlexible", sourceTexts: [src], rules: [rQuant, mConst, mOrd, rUsesQ] },
    "2024-01-01",
    { on: true },
  );
  const rQRes = ce57.results.find((r) => r.ruleId === "R-Q")!;
  assert.equal(rQRes.computedValues.amt?.value, 500, "Lower-priority unknown replace MUST NOT clobber constitution replace=500");
  assert.equal(ce57.results.find((r) => r.ruleId === "R-USES-Q")!.finalEffective, true, "Constitution valid beats ordinance void in legalEffectObtained");

  // CE6: Target blocked by preActivation.additionalPreconditions MUST reflect adjudicativeTruth='false', burdenResolvedActive=false, computedValues={}
  const rB6 = mk("R-B6", {
    quantitativeOutputs: { q: { label: "q", unit: "KRW", expr: { op: "const", value: 777 } } },
  });
  const m6 = mk("M-6", {
    overrides: [
      {
        targetRuleId: "R-B6",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { preActivation: { additionalPreconditions: { op: "fact", key: "extraOk", label: "추가요건" } } },
      },
    ],
  });
  const ce6 = evaluatePackageDetailed(
    { lawSlug: "ce6", statuteId: "KR-ADV", title: "CE6", regime: "civilFlexible", sourceTexts: [src], rules: [rB6, m6] },
    "2024-01-01",
    { on: true, extraOk: false },
  );
  const rB6Res = ce6.results.find((r) => r.ruleId === "R-B6")!;
  assert.equal(rB6Res.finalEffective, false);
  assert.equal(rB6Res.adjudicativeTruth, "false");
  assert.equal(rB6Res.burdenResolvedActive, false);
  assert.equal(rB6Res.computedValues.q, undefined);
  assert.ok(rB6Res.modifiedBy.some((m) => m.includes("M-6")));

  // CE4: op:"slot" with occurrence burdenOfProof.standard > slot.proofStandard preserves evalEpistemic <= evalAdjudicative!
  const rCe4 = mk("R-CE4", {
    slots: [
      {
        slotId: "S-LOW",
        label: "슬롯",
        slotKind: { kind: "normativeSlot", burdenBearer: "tenant" },
        sourceRecordId: src.id,
        proofStandard: "primaFacie",
      },
    ],
    preconditions: {
      op: "slot",
      slotId: "S-LOW",
      burdenOfProof: { bearer: "tenant", role: "constitutive", standard: "beyondReasonableDoubt" },
      label: "엄격 증명 슬롯",
    },
  });
  const ce4Res = evaluateRule(rCe4, {}, { "S-LOW": { kind: "proved", std: "primaFacie" } });
  assert.equal(ce4Res.epistemicTruth, "unknown");
  assert.equal(ce4Res.adjudicativeTruth, "false");

  // CE11: Equal-priority conflicting actionPatch polarity MUST be permutation-invariant (never depend on alphabetical rule ID!)
  const makeCe11 = (idRefrain: string, idDo: string) => {
    const base = mk("R-BASE11", {
      effect: { kind: "duty", bearer: "landlord", beneficiary: "tenant", action: actionTerm("deliver_x", "do") },
    });
    const peer = mk("R-PEER11", {
      effect: { kind: "duty", bearer: "landlord", beneficiary: "tenant", action: actionTerm("deliver_x", "do") },
    });
    const modRef = mk(idRefrain, {
      overrides: [{ targetRuleId: "R-BASE11", reason: "lexSpecialis", kind: "modify", modification: { postActivation: { actionPatch: { polarity: "refrain" } } } }],
    });
    const modDo = mk(idDo, {
      overrides: [{ targetRuleId: "R-BASE11", reason: "lexSpecialis", kind: "modify", modification: { postActivation: { actionPatch: { polarity: "do" } } } }],
    });
    return evaluateLegalSystem(
      [{ lawSlug: "ce11", statuteId: "KR-ADV", title: "CE11", regime: "civilFlexible", sourceTexts: [src], rules: [base, peer, modRef, modDo] }],
      "2024-01-01",
      { on: true },
    );
  };
  const ce11OrderA = makeCe11("A-REFRAIN", "Z-DO");
  const ce11OrderB = makeCe11("Z-REFRAIN", "A-DO");
  assert.equal(ce11OrderA.runtimeConflicts.length, ce11OrderB.runtimeConflicts.length);
  assert.equal(ce11OrderA.results.find((r) => r.ruleId === "R-BASE11")!.modificationConflicts?.length, 1);
  assert.equal(ce11OrderB.results.find((r) => r.ruleId === "R-BASE11")!.modificationConflicts?.length, 1);

  // CE9: MutatisMutandisExpander preserves parameters, proponentParty, normCategory, and substitutes burdenOfProof.bearer
  const mmTarget = mk("MM-T", {
    normCategory: "competence",
    proponentParty: "tenant",
    parameters: { cap: { op: "const", value: 100 } },
    preconditions: {
      op: "fact",
      key: "f1",
      burdenOfProof: { bearer: "tenant", role: "constitutive", standard: "highProbability" },
      label: "임차인 사실",
    },
  });
  const mmInvoker = mk("MM-INV", {
    mutatisMutandis: {
      targetRuleId: "MM-T",
      derivedRuleId: "MM-DERIVED",
      termSubstitutions: [{ from: "tenant", to: "sublessee" }],
      excludedClauses: [],
    },
  });
  const expanded = expandMutatisMutandis(
    { lawSlug: "ce9", statuteId: "KR-ADV", title: "CE9", regime: "civilFlexible", sourceTexts: [src], rules: [mmTarget, mmInvoker] },
    [],
  );
  const derived = expanded.derivedRules.find((r) => r.id === "MM-DERIVED")!;
  assert.ok(derived.parameters?.cap);
  assert.equal(derived.proponentParty, "sublessee");
  assert.equal(derived.normCategory, "competence");
  assert.equal(derived.preconditions.op === "fact" ? derived.preconditions.burdenOfProof?.bearer : undefined, "sublessee");

  // CE10: Symbolic "$proponent" bearer is accepted by Gate 2 (no false INCONSISTENT_BURDEN_OF_PROOF_SPEC)
  const symRule = mk("R-SYM", {
    preconditions: {
      op: "fact",
      key: "ok",
      burdenOfProof: { bearer: "$proponent", role: "constitutive", standard: "highProbability" },
      label: "상징적 주장자",
    },
  });
  const symDiags = lintStatutePackage({ lawSlug: "ce10", statuteId: "KR-ADV", title: "CE10", regime: "civilFlexible", sourceTexts: [src], rules: [symRule] });
  assert.equal(symDiags.filter((d) => d.code === "INCONSISTENT_BURDEN_OF_PROOF_SPEC").length, 0);

  // CE13: Lean projector emits distinct fields for different NormDependency modes on same target rule
  const depRule = mk("R-DEP-LEAN", {
    preconditions: {
      op: "and",
      args: [
        { op: "ruleEffective", ruleId: "R-B", dependency: "normValid", label: "유효" },
        { op: "not", arg: { op: "ruleEffective", ruleId: "R-B", dependency: "normAccepted", label: "미수용" } },
      ],
    },
  });
  const leanOut = projectToLean4({
    lawSlug: "ce13",
    statuteId: "KR-ADV",
    title: "CE13",
    regime: "civilFlexible",
    sourceTexts: [src],
    rules: [rB, depRule],
  });
  assert.ok(leanOut.artifact.content.includes("eff_R_B_normValid"));
  assert.ok(leanOut.artifact.content.includes("inp.eff_R_B)"));
});

test("v0.6 Adversarial Round 2 Regressions (R2-1 to R2-4): mutual parameterMods convergence, upper E interval duality, commutative tier mods, and L1/L2 preActivation alignment", () => {
  const txt = "적대적 2라운드 회귀 테스트";
  const hash = sha256Verbatim(txt);
  const src: SourceTextRecord = {
    id: "S-ADV2",
    statuteId: "KR-ADV2",
    statuteTitle: "적대적 2라운드법",
    articlePath: "제1조 제1항",
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: txt,
    verbatimHash: hash,
  };
  const span = createSourceSpan(src);
  const mk = (id: string, partial: Partial<StatutoryRule>): StatutoryRule => ({
    id,
    title: id,
    rank: "statute",
    regime: "civilFlexible",
    source: span,
    delegatedFrom: null,
    mandatory: false,
    listNature: null,
    mutatisMutandis: null,
    overrides: [],
    references: [],
    slots: [],
    preconditions: { op: "fact", key: "on", label: "on" },
    effect: { kind: "claim", holder: "tenant", counterparty: "landlord", action: actionTerm(`act_${id}`) },
    validityEffect: null,
    koreanSummaryTemplate: id,
    ...partial,
  });

  // R2-1 (CRITICAL): Mutual parameterMods between two IN rules MUST converge cleanly to {R1, R2} ACCEPTED!
  const r1 = mk("R1", {
    parameters: { p1: { op: "const", value: 100 } },
    preconditions: {
      op: "cmpExpr",
      left: { op: "param", key: "p1", label: "p1" },
      comparator: ">=",
      right: { op: "const", value: 100 },
      label: "p1 >= 100",
    },
    overrides: [
      {
        targetRuleId: "R2",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { preActivation: { parameterMods: [{ outputKey: "p2", strategy: "replace", constantValue: 200 }] } },
      },
    ],
  });
  const r2 = mk("R2", {
    parameters: { p2: { op: "const", value: 100 } },
    preconditions: {
      op: "cmpExpr",
      left: { op: "param", key: "p2", label: "p2" },
      comparator: ">=",
      right: { op: "const", value: 100 },
      label: "p2 >= 100",
    },
    overrides: [
      {
        targetRuleId: "R1",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { preActivation: { parameterMods: [{ outputKey: "p1", strategy: "replace", constantValue: 200 }] } },
      },
    ],
  });
  const r21 = evaluatePackageDetailed(
    { lawSlug: "r21", statuteId: "KR-ADV2", title: "R2-1", regime: "civilFlexible", sourceTexts: [src], rules: [r1, r2] },
    "2024-01-01",
    {},
  );
  assert.equal(r21.convergenceStatus, "CONVERGED");
  assert.equal(r21.results.find((r) => r.ruleId === "R1")!.overrideStatus, "ACCEPTED");
  assert.equal(r21.results.find((r) => r.ruleId === "R2")!.overrideStatus, "ACCEPTED");

  // R2-2A (CRITICAL): ValueExpr.if(NOT ruleEffective(RZ2), 10, 1/0) MUST be phase-invariant under unrelated rules!
  const makeR22A = (extraCount: number) => {
    const rb = mk("RB", {
      quantitativeOutputs: {
        q: {
          label: "q",
          unit: "SCALAR",
          expr: {
            op: "if",
            label: "cond",
            condition: { op: "not", arg: { op: "ruleEffective", ruleId: "RZ2", label: "NOT RZ2" } },
            thenExpr: { op: "const", value: 10 },
            elseExpr: { op: "divFloor", numerator: { op: "const", value: 1 }, denominator: { op: "const", value: 0 } },
          },
        },
      },
    });
    const rz1 = mk("RZ1", {
      preconditions: { op: "ruleEffective", ruleId: "RB", dependency: "legalEffectObtained", label: "RB.E" },
    });
    const rz2 = mk("RZ2", {
      preconditions: { op: "ruleEffective", ruleId: "RZ1", dependency: "normAccepted", label: "RZ1.A" },
    });
    const extras = Array.from({ length: extraCount }, (_, i) => mk(`UNREL_${i}`, {}));
    return evaluatePackageDetailed(
      { lawSlug: "r22a", statuteId: "KR-ADV2", title: "R2-2A", regime: "civilFlexible", sourceTexts: [src], rules: [rb, rz1, rz2, ...extras] },
      "2024-01-01",
      { on: true },
    );
  };
  const r22a0 = makeR22A(0);
  const r22a1 = makeR22A(1);
  const r22a2 = makeR22A(2);
  assert.equal(r22a0.convergenceStatus, "ODD_CYCLE_UNDECIDED");
  assert.equal(r22a1.convergenceStatus, "ODD_CYCLE_UNDECIDED");
  assert.equal(r22a2.convergenceStatus, "ODD_CYCLE_UNDECIDED");
  assert.equal(r22a0.results.find((r) => r.ruleId === "RZ1")!.overrideStatus, "CYCLE_UNDECIDED");
  assert.equal(r22a1.results.find((r) => r.ruleId === "RZ1")!.overrideStatus, "CYCLE_UNDECIDED");
  assert.equal(r22a2.results.find((r) => r.ruleId === "RZ1")!.overrideStatus, "CYCLE_UNDECIDED");

  // R2-2B (CRITICAL): Symmetric 2-cycle via RB.E MUST be WELL_FOUNDED_UNDECIDED (never biased to CONVERGED!)
  const rzOn = mk("RZ_ON", {});
  const rbSym = mk("RB_SYM", {
    quantitativeOutputs: {
      q: {
        label: "q",
        unit: "SCALAR",
        expr: {
          op: "if",
          label: "cond",
          condition: { op: "ruleEffective", ruleId: "RZ_ON", label: "RZ_ON" },
          thenExpr: { op: "const", value: 10 },
          elseExpr: { op: "divFloor", numerator: { op: "const", value: 1 }, denominator: { op: "const", value: 0 } },
        },
      },
    },
  });
  const rDep = mk("RDEP", {
    preconditions: { op: "ruleEffective", ruleId: "RB_SYM", dependency: "legalEffectObtained", label: "RB_SYM.E" },
  });
  const rNotDepAtk = mk("R_NOT_DEP_ATK", {
    preconditions: { op: "not", arg: { op: "ruleEffective", ruleId: "RDEP", label: "NOT RDEP" } },
    overrides: [{ targetRuleId: "RZ_ON", reason: "lexSpecialis", kind: "exclude" }],
  });
  const r22b = evaluatePackageDetailed(
    { lawSlug: "r22b", statuteId: "KR-ADV2", title: "R2-2B", regime: "civilFlexible", sourceTexts: [src], rules: [rzOn, rbSym, rDep, rNotDepAtk] },
    "2024-01-01",
    { on: true },
  );
  assert.equal(r22b.results.find((r) => r.ruleId === "RZ_ON")!.overrideStatus, "CYCLE_UNDECIDED");
  assert.equal(r22b.results.find((r) => r.ruleId === "R_NOT_DEP_ATK")!.overrideStatus, "CYCLE_UNDECIDED");

  // R2-3 (HIGH): Equal-priority mixed replace+capMin and floorMax>capMin MUST be 100% permutation-invariant!
  const runTierPerm = (idA: string, idB: string, modA: StatutoryRule["overrides"][number]["modification"], modB: StatutoryRule["overrides"][number]["modification"]) => {
    const t = mk("T-TIER", {
      quantitativeOutputs: { v: { label: "v", unit: "KRW", expr: { op: "const", value: 500 } } },
    });
    const mA = mk(idA, { overrides: [{ targetRuleId: "T-TIER", reason: "lexSpecialis", kind: "modify", modification: modA }] });
    const mB = mk(idB, { overrides: [{ targetRuleId: "T-TIER", reason: "lexSpecialis", kind: "modify", modification: modB }] });
    return evaluatePackageDetailed(
      { lawSlug: "r23", statuteId: "KR-ADV2", title: "R2-3", regime: "civilFlexible", sourceTexts: [src], rules: [t, mA, mB] },
      "2024-01-01",
      { on: true },
    ).results.find((r) => r.ruleId === "T-TIER")!;
  };
  const repCap1 = runTierPerm(
    "A_REP",
    "Z_CAP",
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "replace", constantValue: 200 }] } },
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "capMin", constantValue: 100 }] } },
  );
  const repCap2 = runTierPerm(
    "Z_REP",
    "A_CAP",
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "replace", constantValue: 200 }] } },
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "capMin", constantValue: 100 }] } },
  );
  assert.equal(repCap1.computedValues.v?.value, 100);
  assert.equal(repCap2.computedValues.v?.value, 100);

  const flrCap1 = runTierPerm(
    "A_FLR",
    "Z_CAP",
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "floorMax", constantValue: 1000 }] } },
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "capMin", constantValue: 300 }] } },
  );
  const flrCap2 = runTierPerm(
    "Z_FLR",
    "A_CAP",
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "floorMax", constantValue: 1000 }] } },
    { postActivation: { quantitativeMods: [{ outputKey: "v", strategy: "capMin", constantValue: 300 }] } },
  );
  assert.equal(flrCap1.computedValues.v?.status, "unknown");
  assert.equal(flrCap2.computedValues.v?.status, "unknown");
  assert.equal(flrCap1.modificationConflicts?.length, 1);
  assert.equal(flrCap2.modificationConflicts?.length, 1);

  // R2-4 (MEDIUM): Under active preActivation.parameterMods, epistemicTruth === adjudicativeTruth === "false" (no t !<= f violation!)
  const rP = mk("R-P", {
    parameters: { cap: { op: "const", value: 500 } },
    preconditions: {
      op: "cmpExpr",
      left: { op: "factNum", key: "req", label: "req" },
      comparator: "<=",
      right: { op: "param", key: "cap", label: "cap" },
      label: "req <= cap",
    },
  });
  const mP = mk("M-P", {
    overrides: [
      {
        targetRuleId: "R-P",
        reason: "lexSpecialis",
        kind: "modify",
        modification: { preActivation: { parameterMods: [{ outputKey: "cap", strategy: "replace", constantValue: 300 }] } },
      },
    ],
  });
  const r24 = evaluatePackageDetailed(
    { lawSlug: "r24", statuteId: "KR-ADV2", title: "R2-4", regime: "civilFlexible", sourceTexts: [src], rules: [rP, mP] },
    "2024-01-01",
    { on: true, req: 400 },
  );
  const rPRes = r24.results.find((r) => r.ruleId === "R-P")!;
  assert.equal(rPRes.epistemicTruth, "false");
  assert.equal(rPRes.adjudicativeTruth, "false");

  // R3-1 (HIGH): Deterministic IN quantConflict rejects legalEffectObtained cleanly (CONVERGED/INACTIVE, not EPISTEMICALLY_UNDECIDED),
  //              and identical unknown replaces do NOT emit a spurious ModificationConflict!
  const tConf = mk("T_CONF", {
    quantitativeOutputs: { amt: { label: "amt", unit: "KRW", expr: { op: "const", value: 500 } } },
  });
  const m1 = mk("M1", {
    overrides: [{ targetRuleId: "T_CONF", reason: "lexSpecialis", kind: "modify", modification: { postActivation: { quantitativeMods: [{ outputKey: "amt", strategy: "replace", constantValue: 100 }] } } }],
  });
  const m2 = mk("M2", {
    overrides: [{ targetRuleId: "T_CONF", reason: "lexSpecialis", kind: "modify", modification: { postActivation: { quantitativeMods: [{ outputKey: "amt", strategy: "replace", constantValue: 200 }] } } }],
  });
  const rAfter = mk("R_AFTER", {
    preconditions: { op: "ruleEffective", ruleId: "T_CONF", dependency: "legalEffectObtained", label: "T_CONF.E" },
  });
  const r31a = evaluatePackageDetailed(
    { lawSlug: "r31a", statuteId: "KR-ADV2", title: "R3-1A", regime: "civilFlexible", sourceTexts: [src], rules: [tConf, m1, m2, rAfter] },
    "2024-01-01",
    { on: true },
  );
  assert.equal(r31a.convergenceStatus, "CONVERGED");
  assert.equal(r31a.results.find((r) => r.ruleId === "R_AFTER")!.overrideStatus, "INACTIVE");

  const mu1 = mk("MU1", {
    overrides: [{ targetRuleId: "T_CONF", reason: "lexSpecialis", kind: "modify", modification: { postActivation: { quantitativeMods: [{ outputKey: "amt", strategy: "replace", expr: { op: "factNum", key: "missingX", label: "x" } }] } } }],
  });
  const mu2 = mk("MU2", {
    overrides: [{ targetRuleId: "T_CONF", reason: "lexSpecialis", kind: "modify", modification: { postActivation: { quantitativeMods: [{ outputKey: "amt", strategy: "replace", expr: { op: "factNum", key: "missingX", label: "x" } }] } } }],
  });
  const r31b = evaluatePackageDetailed(
    { lawSlug: "r31b", statuteId: "KR-ADV2", title: "R3-1B", regime: "civilFlexible", sourceTexts: [src], rules: [tConf, mu1, mu2] },
    "2024-01-01",
    { on: true },
  );
  const tConfUnk = r31b.results.find((r) => r.ruleId === "T_CONF")!;
  assert.equal(tConfUnk.modificationConflicts ?? undefined, undefined, "Identical unknown replaces MUST NOT emit spurious conflict");
  assert.deepEqual(tConfUnk.computedValues.amt?.unknownDependencies, ["missingX"]);

  // R3-2 (MEDIUM): Higher-rank constitutional capMin(300) MUST NOT be bypassed by lower-rank localOrdinance replace(1000)!
  const tHier = mk("T_HIER", {
    quantitativeOutputs: { amt: { label: "amt", unit: "KRW", expr: { op: "const", value: 200 } } },
  });
  const mConstCap = mk("M_CONST_CAP", {
    rank: "constitution",
    overrides: [{ targetRuleId: "T_HIER", reason: "lexSuperior", kind: "modify", modification: { postActivation: { quantitativeMods: [{ outputKey: "amt", strategy: "capMin", constantValue: 300 }] } } }],
  });
  const mOrdRep = mk("M_ORD_REP", {
    rank: "localOrdinance",
    delegatedFrom: "T_HIER",
    overrides: [{ targetRuleId: "T_HIER", reason: "lexSpecialis", kind: "modify", modification: { postActivation: { quantitativeMods: [{ outputKey: "amt", strategy: "replace", constantValue: 1000 }] } } }],
  });
  const r32 = evaluatePackageDetailed(
    { lawSlug: "r32", statuteId: "KR-ADV2", title: "R3-2", regime: "civilFlexible", sourceTexts: [src], rules: [tHier, mConstCap, mOrdRep] },
    "2024-01-01",
    { on: true },
  );
  assert.equal(r32.results.find((r) => r.ruleId === "T_HIER")!.computedValues.amt?.value, 300);

  // R3-3 (Defense-in-depth): Un-linted cmpExpr embedding ruleEffective throws explicit NON_MONOTONIC_RULE_EFFECTIVE_IN_VALUE_EXPR
  const rBadCmp = mk("R_BAD_CMP", {
    preconditions: {
      op: "cmpExpr",
      left: {
        op: "if",
        label: "bad",
        condition: { op: "ruleEffective", ruleId: "T_HIER", label: "ref" },
        thenExpr: { op: "const", value: 100 },
        elseExpr: { op: "const", value: 10 },
      },
      comparator: ">=",
      right: { op: "const", value: 50 },
      label: "non-monotonic",
    },
  });
  assert.throws(
    () =>
      evaluatePackageDetailed(
        { lawSlug: "r33", statuteId: "KR-ADV2", title: "R3-3", regime: "civilFlexible", sourceTexts: [src], rules: [tHier, rBadCmp] },
        "2024-01-01",
        { on: true },
      ),
    /NON_MONOTONIC_RULE_EFFECTIVE_IN_VALUE_EXPR/,
  );
});

test("v0.7 S1A: AFT ApproxResult / ApproxBool / ApproxInt / ApproxDate / ApproxSet monotonicity, exactness & BigInt precision", () => {
  // 1) Exhaustive 8-element ApproxResult<ApproxBool> truth table & precision monotonicity
  const allAB: ApproxResult<ApproxBool>[] = [
    { val: null, canErr: false },
    { val: null, canErr: true },
    { val: "true", canErr: false },
    { val: "true", canErr: true },
    { val: "false", canErr: false },
    { val: "false", canErr: true },
    { val: "unknown", canErr: false },
    { val: "unknown", canErr: true },
  ];

  // Kleene strict-false annihilation with error: `false && ⊥_err = (false, false)`, `unknown && ⊥_err = (false, true)`
  const errOnly = approxDefinitelyErr<ApproxBool>(["DIV0"]);
  const fAndErr = approxBoolAnd(approxOk("false"), errOnly);
  assert.equal(fAndErr.val, "false");
  assert.equal(fAndErr.canErr, false);
  const uAndErr = approxBoolAnd(approxOk("unknown"), errOnly);
  assert.equal(uAndErr.val, "false");
  assert.equal(uAndErr.canErr, true);
  const tOrErr = approxBoolOr(approxOk("true"), errOnly);
  assert.equal(tOrErr.val, "true");
  assert.equal(tOrErr.canErr, false);
  const uOrErr = approxBoolOr(approxOk("unknown"), errOnly);
  assert.equal(uOrErr.val, "true");
  assert.equal(uOrErr.canErr, true);

  // Exhaustive monotonicity check across all 8^4 = 4096 quadruples for `and` and `or` + all 64 pairs for `not`!
  const abLe = (x: ApproxResult<ApproxBool>, y: ApproxResult<ApproxBool>) =>
    approxResultInfoLe(approxBoolLe, x, y);
  for (const a1 of allAB) {
    for (const a2 of allAB) {
      if (!abLe(a1, a2)) continue;
      assert.equal(abLe(approxBoolNot(a1), approxBoolNot(a2)), true, "approxBoolNot MUST be info-monotone");
      for (const b1 of allAB) {
        for (const b2 of allAB) {
          if (!abLe(b1, b2)) continue;
          assert.equal(
            abLe(approxBoolAnd(a1, b1), approxBoolAnd(a2, b2)),
            true,
            "approxBoolAnd MUST be info-monotone across full 8-element lattice",
          );
          assert.equal(
            abLe(approxBoolOr(a1, b1), approxBoolOr(a2, b2)),
            true,
            "approxBoolOr MUST be info-monotone across full 8-element lattice",
          );
        }
      }
    }
  }

  // 2) ApproxInt BigInt overflow immunity, negative fdiv, zero-straddling monotonicity, 0 * top = 0, if-join
  assert.equal(fdivBigInt(-7n, 2n), -4n);
  assert.equal(fdivBigInt(7n, -2n), -4n);
  assert.equal(fdivBigInt(-7n, -2n), 3n);
  assert.equal(fdivBigInt(7n, 2n), 3n);

  const divStraddle = approxIntFdiv(approxOk(approxIntExact(10n)), approxOk(approxIntInterval(-1n, 1n)));
  assert.deepEqual(divStraddle.val, { lo: -10n, hi: 10n });
  assert.equal(divStraddle.canErr, true);
  // Monotonic refinements: refining divisor to [1,1] or [0,0] refines the result monotonically!
  const divOne = approxIntFdiv(approxOk(approxIntExact(10n)), approxOk(approxIntExact(1n)));
  const divZero = approxIntFdiv(approxOk(approxIntExact(10n)), approxOk(approxIntExact(0n)));
  assert.equal(approxResultInfoLe(approxIntLeBound, divStraddle, divOne), true);
  assert.equal(approxResultInfoLe(approxIntLeBound, divStraddle, divZero), true);
  assert.deepEqual(divOne.val, { lo: 10n, hi: 10n });
  assert.equal(divZero.val, null);
  assert.equal(divZero.canErr, true);

  // Zero annihilates unbounded TOP: `[0, 0] * [-∞, +∞] = [0, 0]`
  const zeroTop = approxIntMul(approxOk(approxIntExact(0n)), approxOk(APPROX_INT_TOP));
  assert.deepEqual(zeroTop.val, { lo: 0n, hi: 0n });
  assert.equal(zeroTop.canErr, false);

  // Huge BigInt arithmetic (> Number.MAX_SAFE_INTEGER) has ZERO IEEE-754 drift
  const bigA = approxOk(approxIntExact(100_000_000_000n));
  const bigB = approxOk(approxIntExact(100_000_000_001n));
  const bigProd = approxIntMul(bigA, bigB);
  assert.equal(bigProd.val?.lo, 10_000_000_000_100_000_000_000n);
  assert.equal(bigProd.val?.hi, 10_000_000_000_100_000_000_000n);

  // ApproxInt add/sub/min/max/le/eq/if
  assert.deepEqual(approxIntAdd(approxOk(approxIntInterval(1n, 5n)), approxOk(approxIntInterval(2n, 3n))).val, { lo: 3n, hi: 8n });
  assert.deepEqual(approxIntSub(approxOk(approxIntInterval(10n, 20n)), approxOk(approxIntInterval(1n, 4n))).val, { lo: 6n, hi: 19n });
  assert.deepEqual(approxIntMin(approxOk(approxIntInterval(5n, 15n)), approxOk(approxIntInterval(10n, 12n))).val, { lo: 5n, hi: 12n });
  assert.deepEqual(approxIntMax(approxOk(approxIntInterval(5n, 15n)), approxOk(approxIntInterval(10n, 12n))).val, { lo: 10n, hi: 15n });
  assert.equal(approxIntLe(approxOk(approxIntInterval(1n, 5n)), approxOk(approxIntInterval(5n, 10n))).val, "true");
  assert.equal(approxIntLe(approxOk(approxIntInterval(6n, 10n)), approxOk(approxIntInterval(1n, 5n))).val, "false");
  assert.equal(approxIntLe(approxOk(approxIntInterval(1n, 6n)), approxOk(approxIntInterval(5n, 10n))).val, "unknown");
  assert.equal(approxIntEq(approxOk(approxIntExact(5n)), approxOk(approxIntExact(5n))).val, "true");
  assert.equal(approxIntEq(approxOk(approxIntInterval(1n, 3n)), approxOk(approxIntInterval(4n, 6n))).val, "false");
  assert.equal(approxIntEq(approxOk(approxIntInterval(1n, 4n)), approxOk(approxIntInterval(4n, 6n))).val, "unknown");

  // `if(unknown, 10, 10) = [10, 10]`, `if(unknown, 10, 20) = [10, 20]`
  assert.deepEqual(
    approxIntIf(approxOk("unknown"), approxOk(approxIntExact(10n)), approxOk(approxIntExact(10n))).val,
    { lo: 10n, hi: 10n },
  );
  assert.deepEqual(
    approxIntIf(approxOk("unknown"), approxOk(approxIntExact(10n)), approxOk(approxIntExact(20n))).val,
    { lo: 10n, hi: 20n },
  );

  // 3) ApproxDate & ApproxSet closed/open world antisymmetry & monotonicity
  const dWide = approxDateInterval("2024-01-01", "2024-12-31");
  const dNarrow = approxDateInterval("2024-03-01", "2024-06-01");
  assert.equal(approxDateLeBound(dWide, dNarrow), true);
  assert.equal(approxDateLeBound(dNarrow, dWide), false);

  const sOpen = approxSetOpen(["A"]);
  const sClosed = approxSetClosed(["A"], ["A", "B"]);
  const sExact = approxSetClosed(["A", "B"], ["A", "B"]);
  assert.equal(approxSetInfoLe(sOpen, sClosed), true);
  assert.equal(approxSetInfoLe(sClosed, sExact), true);
  assert.equal(approxSetInfoLe(sClosed, sOpen), false);
  // Antisymmetry: `s1 ⊑_p s2` and `s2 ⊑_p s1` iff identical `(must, may)`
  assert.equal(approxSetInfoLe(sClosed, approxSetClosed(["A"], ["A", "B"])), true);
  assert.equal(approxSetInfoLe(sOpen, approxSetOpen(["A"])), true);
});

test("v0.7 S1A: evalProRataInterval satisfies all 5 adversarial counterexamples (A-E) & cap intersection", () => {
  // Counterexample A: `S_min <= cap` -> NO pro-rata dilution, upper bound capped at `a_i` (NOT `cap`)
  const ceA = evalProRataInterval(
    [
      { id: "A", membership: "must", claim: approxOk(approxIntExact(10n)) },
      { id: "B", membership: "must", claim: approxOk(approxIntExact(10n)) },
      { id: "C", membership: "may", claim: approxOk(approxIntExact(10n)) },
    ],
    approxOk(approxIntExact(50n)),
    false,
  );
  assert.deepEqual(ceA.bounds[0]!.allocation.val, { lo: 10n, hi: 10n });
  assert.deepEqual(ceA.bounds[1]!.allocation.val, { lo: 10n, hi: 10n });
  assert.deepEqual(ceA.bounds[2]!.allocation.val, { lo: 0n, hi: 10n });
  assert.equal(ceA.mustAllocLoSum, 20n);

  // Counterexample B: Interval `a_i ∈ [10, 50]` with `b = 50`, `cap = 50` uses `S_{-i}` (NOT total `S`):
  //   min(a_i / (a_i + b) * cap) at a_i=10 -> floor(10*50/60) = 8
  //   max(a_i / (a_i + b) * cap) at a_i=50 -> floor(50*50/100) = 25
  const ceB = evalProRataInterval(
    [
      { id: "A", membership: "must", claim: approxOk(approxIntInterval(10n, 50n)) },
      { id: "B", membership: "must", claim: approxOk(approxIntExact(50n)) },
    ],
    approxOk(approxIntExact(50n)),
    false,
  );
  assert.deepEqual(ceB.bounds[0]!.allocation.val, { lo: 8n, hi: 25n });
  assert.deepEqual(ceB.bounds[1]!.allocation.val, { lo: 25n, hi: 41n });
  assert.ok(ceB.mustAllocLoSum! <= 50n, "mustAllocLoSum MUST be <= capLo");

  // Counterexample C: `a_i = 0, S_{-i} = 0` -> `[0, 0]`, ZERO division-by-zero error
  const ceC = evalProRataInterval(
    [{ id: "ZERO", membership: "must", claim: approxOk(approxIntExact(0n)) }],
    approxOk(approxIntExact(50n)),
    false,
  );
  assert.deepEqual(ceC.bounds[0]!.allocation.val, { lo: 0n, hi: 0n });
  assert.equal(ceC.bounds[0]!.allocation.canErr, false);

  // Counterexample D & E: 2 must (30M each) + 1 may (30M), cap 50M
  //   Closed world: must ∈ [16_666_666, 25_000_000], may ∈ [0, 16_666_666], mustAllocLoSum = 33_333_332 <= 50M
  const ceD = evalProRataInterval(
    [
      { id: "T1", membership: "must", claim: approxOk(approxIntExact(30_000_000n)) },
      { id: "T2", membership: "must", claim: approxOk(approxIntExact(30_000_000n)) },
      { id: "T3", membership: "may", claim: approxOk(approxIntExact(30_000_000n)) },
    ],
    approxOk(approxIntExact(50_000_000n)),
    false,
  );
  assert.deepEqual(ceD.bounds[0]!.allocation.val, { lo: 16_666_666n, hi: 25_000_000n });
  assert.deepEqual(ceD.bounds[1]!.allocation.val, { lo: 16_666_666n, hi: 25_000_000n });
  assert.deepEqual(ceD.bounds[2]!.allocation.val, { lo: 0n, hi: 16_666_666n });
  assert.equal(ceD.mustAllocLoSum, 33_333_332n);

  // Open world: must lower bound drops to 0n (unseen tenants could dilute arbitrarily), upper bound stays 25M
  const ceOpen = evalProRataInterval(
    [
      { id: "T1", membership: "must", claim: approxOk(approxIntExact(30_000_000n)) },
      { id: "T2", membership: "must", claim: approxOk(approxIntExact(30_000_000n)) },
    ],
    approxOk(approxIntExact(50_000_000n)),
    true,
  );
  assert.deepEqual(ceOpen.bounds[0]!.allocation.val, { lo: 0n, hi: 25_000_000n });
  assert.equal(ceOpen.mustAllocLoSum, 0n);

  // Counterexample E (requireEqual cap intervals): disjoint -> definitelyErr, overlapping -> mayErr(intersection)
  const capDisjoint = intersectRequireEqualCaps([
    approxOk(approxIntInterval(10n, 20n)),
    approxOk(approxIntInterval(30n, 40n)),
  ]);
  assert.equal(capDisjoint.val, null);
  assert.equal(capDisjoint.canErr, true);
  assert.ok(capDisjoint.errReasons?.includes("CAP_DISAGREEMENT"));

  const capOverlap = intersectRequireEqualCaps([
    approxOk(approxIntInterval(10n, 30n)),
    approxOk(approxIntInterval(20n, 40n)),
  ]);
  assert.deepEqual(capOverlap.val, { lo: 20n, hi: 30n });
  assert.equal(capOverlap.canErr, true);
  assert.ok(capOverlap.errReasons?.includes("POSSIBLE_CAP_DISAGREEMENT"));

  const capExact = intersectRequireEqualCaps([
    approxOk(approxIntExact(50n)),
    approxOk(approxIntExact(50n)),
  ]);
  assert.deepEqual(capExact.val, { lo: 50n, hi: 50n });
  assert.equal(capExact.canErr, false);
});
