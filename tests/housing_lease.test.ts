import assert from "node:assert/strict";
import test from "node:test";
import {
  detectImplicitConflicts,
  evaluateLegalSystem,
  evaluatePackage,
  evaluateRule,
  expandMutatisMutandis,
} from "../src/application/index.ts";
import { createEventTimeline } from "../src/domain/index.ts";
import { FsSourceRepository } from "../src/infrastructure/fs_source_repository.ts";
import { loadAllLawModules } from "../src/laws/registry.ts";
import { HOUSING_LEASE_SLOTS as SLOTS } from "../src/laws/statutes/housing_lease/slots.ts";

const repo = new FsSourceRepository();
const allModules = loadAllLawModules(repo);
const hlMod = allModules.find((m) => m.lawPath === "statutes/housing_lease")!;
const civilMod = allModules.find((m) => m.lawPath === "statutes/civil_code")!;
const decreeMod = allModules.find((m) => m.lawPath === "decrees/housing_lease_decree")!;

test("Art. 6-3 Dispositive Cut-Set & Calendar Window: actualResidence is CRITICAL inside window, IRRELEVANT if used, overdue, or outside window", () => {
  const rule = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-6_3-1")!;

  const inside = evaluateRule(
    rule,
    { renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 0 },
    {
      [SLOTS.actualResidenceArt6_3_8.slotId]: { kind: "unproven", burdenBearer: "landlord", std: "highProbability" },
      [SLOTS.seriousReasonArt6_3_9.slotId]: { kind: "disproved", std: "highProbability" },
    },
    {
      timeline: createEventTimeline("2026-06-30", {
        leaseExpiryDate: "2026-08-31",
        renewalDemandDate: "2026-06-30",
      }),
    },
  );
  assert.equal(inside.burdenResolvedActive, true);
  assert.equal(inside.statusUnderOpenSlots, "CONTINGENT_ON_SLOTS");
  assert.deepEqual(
    inside.criticalSlots.map((c) => c.slot.slotId),
    [SLOTS.actualResidenceArt6_3_8.slotId],
  );

  const alreadyUsed = evaluateRule(
    rule,
    { monthsBeforeExpiry: 3, renewalUsedCount: 1, tenantDemandedRenewal: true, overdueRentMonths: 0 },
    {},
  );
  assert.equal(alreadyUsed.statusUnderOpenSlots, "DETERMINED_INACTIVE");
  assert.equal(alreadyUsed.criticalSlots.length, 0);

  const overdue = evaluateRule(
    rule,
    { monthsBeforeExpiry: 3, renewalUsedCount: 0, tenantDemandedRenewal: true, overdueRentMonths: 2 },
    {},
  );
  assert.equal(overdue.statusUnderOpenSlots, "DETERMINED_INACTIVE");
  assert.equal(overdue.criticalSlots.length, 0);
});

test("Housing Lease Decree Bi-Temporal EventTimeline + ValueExpr Super-Priority & 1/2 cap (zero calculators.ts)", () => {
  // 2023-02-20: 2021 시행령 (서울 1.5억/5,000만) -> 1.55억 제외, 1.5억 인정
  const res2021Excluded = evaluatePackage(
    decreeMod.pkg,
    createEventTimeline("2026-12-11", { earliestMortgageDate: "2023-02-20" }),
    {
      hasOpposingPowerBeforeAuctionReg: true,
      subsequentToLeaseholdRegOrder: false,
      region: "seoul",
      depositWon: 155_000_000,
      houseValueWon: 400_000_000,
    },
  );
  assert.equal(res2021Excluded.length, 1);
  assert.equal(res2021Excluded[0]!.ruleId, "RULE-HL-DEC-10-11-2021");
  assert.equal(res2021Excluded[0]!.finalEffective, false);

  // 2023-02-21: 2023 시행령 (서울 1.65억/5,500만) -> 1.55억 인정 (5,500만원)
  const res2023Included = evaluatePackage(
    decreeMod.pkg,
    createEventTimeline("2026-12-11", { earliestMortgageDate: "2023-02-21" }),
    {
      hasOpposingPowerBeforeAuctionReg: true,
      subsequentToLeaseholdRegOrder: false,
      region: "seoul",
      depositWon: 155_000_000,
      houseValueWon: 400_000_000,
    },
  );
  assert.equal(res2023Included.length, 1);
  assert.equal(res2023Included[0]!.ruleId, "RULE-HL-DEC-10-11-2023");
  assert.equal(res2023Included[0]!.finalEffective, true);
  assert.equal(res2023Included[0]!.computedValues.protectedAmountWon?.value, 55_000_000);

  // 주택가액 80,000,001원 -> 1/2 원단위 절사 = 40,000,000원 상한
  const resCapped = evaluatePackage(
    decreeMod.pkg,
    createEventTimeline("2026-12-11", { earliestMortgageDate: "2024-03-01" }),
    {
      hasOpposingPowerBeforeAuctionReg: true,
      subsequentToLeaseholdRegOrder: false,
      region: "seoul",
      depositWon: 100_000_000,
      houseValueWon: 80_000_001,
    },
  );
  assert.equal(resCapped[0]!.finalEffective, true);
  assert.equal(resCapped[0]!.computedValues.protectedAmountWon?.value, 40_000_000);
});

test("ValueExpr IR formulas: Art. 7 5% KRW floor cap & Art. 6-3(6) 3-formula damages with negative clamp", () => {
  const rule7 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-7-1")!;
  const okRent = evaluateRule(
    rule7,
    { currentRentWon: 100_000_010, requestedRentWon: 105_000_010, localOrdinanceCapBps: null },
    { [SLOTS.inappropriateRentArt7.slotId]: { kind: "proved", std: "highProbability" } },
    { timeline: createEventTimeline("2026-03-02", { lastRentAgreementOrIncreaseDate: "2025-03-01" }) },
  );
  assert.equal(okRent.burdenResolvedActive, true);
  assert.equal(okRent.computedValues.maxRentIncreaseWon?.value, 5_000_000);
  assert.equal(okRent.computedValues.maxRentAfterIncreaseWon?.value, 105_000_010);

  const overBy1Won = evaluateRule(
    rule7,
    { currentRentWon: 100_000_010, requestedRentWon: 105_000_011, localOrdinanceCapBps: null },
    { [SLOTS.inappropriateRentArt7.slotId]: { kind: "proved", std: "highProbability" } },
    { timeline: createEventTimeline("2026-03-02", { lastRentAgreementOrIncreaseDate: "2025-03-01" }) },
  );
  assert.equal(overBy1Won.burdenResolvedActive, false);

  const rule6_3_5 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-6_3-5")!;
  const dmgDiffWins = evaluateRule(
    rule6_3_5,
    {
      refusedUnderActualResidence: true,
      leasedToThirdPartyBefore2Years: true,
      monthlyConvertedRentWon: 2_000_000,
      thirdPartyMonthlyRentDiffWon: 500_000,
      actualDamagesWon: 8_000_000,
    },
    { [SLOTS.justCauseThirdPartyLeaseArt6_3_5.slotId]: { kind: "disproved", std: "highProbability" } },
  );
  assert.equal(dmgDiffWins.computedValues.statutoryDamagesWon?.value, 12_000_000);

  const dmgNegativeDiffClamped = evaluateRule(
    rule6_3_5,
    {
      refusedUnderActualResidence: true,
      leasedToThirdPartyBefore2Years: true,
      monthlyConvertedRentWon: 1_000_000,
      thirdPartyMonthlyRentDiffWon: -500_000,
      actualDamagesWon: 0,
    },
    { [SLOTS.justCauseThirdPartyLeaseArt6_3_5.slotId]: { kind: "disproved", std: "highProbability" } },
  );
  assert.equal(dmgNegativeDiffClamped.computedValues.statutoryDamagesWon?.value, 3_000_000);
});

test("Art. 6-3(4) MutatisMutandisExpander automatically derives 3-month termination right for demand-renewed leases", () => {
  const expanded = expandMutatisMutandis(hlMod.pkg);
  assert.equal(expanded.cycles.length, 0);
  assert.equal(expanded.errors.length, 0);
  const derivedRule = expanded.derivedRules.find((r) => r.id === "RULE-HL-6_3-4-DERIVED");
  assert.ok(derivedRule);
  assert.deepEqual(
    derivedRule.overrides.map((o) => o.targetRuleId),
    ["RULE-HL-6_3-1"],
  );

  // Before 3 calendar months (2025-11-30 receipt -> expires 2026-02-28 24:00 -> elapsed from 2026-03-01)
  const beforeElapsed = evaluatePackage(
    hlMod.pkg,
    createEventTimeline("2026-02-28", { terminationNoticeReceiptDate: "2025-11-30" }),
    { renewedByImpliedRenewal: false, renewedByDemand: true, tenantSentTerminationNotice: true },
  );
  assert.equal(beforeElapsed.find((r) => r.ruleId === "RULE-HL-6_2-1")!.finalEffective, false);
  assert.equal(beforeElapsed.find((r) => r.ruleId === "RULE-HL-6_3-4-DERIVED")!.finalEffective, false);

  const afterElapsed = evaluatePackage(
    hlMod.pkg,
    createEventTimeline("2026-03-01", { terminationNoticeReceiptDate: "2025-11-30" }),
    { renewedByImpliedRenewal: false, renewedByDemand: true, tenantSentTerminationNotice: true },
  );
  assert.equal(afterElapsed.find((r) => r.ruleId === "RULE-HL-6_2-1")!.finalEffective, false);
  assert.equal(afterElapsed.find((r) => r.ruleId === "RULE-HL-6_3-4-DERIVED")!.finalEffective, true);
});

test("Art. 3-3(5) vs Art. 3-3(6) separation, Hohfeld Claim/NoRight conflict detection, and Unified Legal System evaluation", () => {
  // Removing override from RULE-HL-3_3-6 exposes an UNRESOLVED Hohfeld DIRECT_OPPOSITE conflict with RULE-HL-8-1
  const r3_3_6 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-3_3-6")!;
  const r8_1 = hlMod.pkg.rules.find((r) => r.id === "RULE-HL-8-1")!;
  const resolved = detectImplicitConflicts([r3_3_6, r8_1]);
  assert.equal(resolved.length, 1);
  assert.equal(resolved[0]!.status, "RESOLVED_BY_OVERRIDE");
  assert.equal(resolved[0]!.conflictType, "DIRECT_OPPOSITE");

  const withoutOverride = detectImplicitConflicts([{ ...r3_3_6, overrides: [] }, r8_1]);
  assert.equal(withoutOverride.length, 1);
  assert.equal(withoutOverride[0]!.status, "UNRESOLVED");

  // Unified Legal System evaluation across Civil Code + Housing Lease + Decree
  const report = evaluateLegalSystem(
    [civilMod.pkg, hlMod.pkg, decreeMod.pkg],
    createEventTimeline("2026-12-11", {
      earliestMortgageDate: "2022-06-01",
      housingDeliveryDate: "2026-01-10",
      residentRegistrationDate: "2026-01-10",
    }),
    {
      agreedUseAndProfit: true,
      agreedRentPayment: true,
      clauseViolatesHousingLeaseAct: true,
      clauseUnfavorableToTenant: true,
      housingDelivered: true,
      residentRegistrationFiled: true,
      leaseholdRegistrationCompleted: true,
      subsequentToLeaseholdRegOrder: true,
      hasOpposingPowerBeforeAuctionReg: true,
      withinDecreeSmallTenantThreshold: true,
      region: "seoul",
      depositWon: 140_000_000,
      houseValueWon: 300_000_000,
    },
  );
  assert.equal(report.runtimeConflicts.length, 0);
  const art10 = report.results.find((r) => r.ruleId === "RULE-HL-10")!;
  const art3_1 = report.results.find((r) => r.ruleId === "RULE-HL-3-1")!;
  const civil618 = report.results.find((r) => r.ruleId === "RULE-CIVIL-618")!;
  const art3_3_6 = report.results.find((r) => r.ruleId === "RULE-HL-3_3-6")!;
  const art8_1 = report.results.find((r) => r.ruleId === "RULE-HL-8-1")!;
  assert.equal(art10.finalEffective, true);
  assert.equal(art3_1.finalEffective, true);
  // v0.4: Civil Code Art. 618 (lease formation) applies cumulatively with Housing Lease Art. 3(1) & Art. 10 (partial clause void)
  assert.equal(civil618.finalEffective, true);
  assert.equal(civil618.overriddenBy.length, 0);
  assert.equal(art3_3_6.finalEffective, true);
  assert.equal(art8_1.finalEffective, false);
  assert.ok(art8_1.overriddenBy.some((s) => s.includes("RULE-HL-3_3-6")));
});
