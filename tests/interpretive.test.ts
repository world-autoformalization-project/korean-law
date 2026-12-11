import assert from "node:assert/strict";
import { resolve } from "node:path";
import test from "node:test";
import {
  evaluatePackageWithPlugin,
  validatePlane2PluginCompatibility,
  validateSlotResolution,
} from "../src/application/index.ts";
import { createEventTimeline } from "../src/domain/index.ts";
import { FsSourceRepository } from "../src/infrastructure/fs_source_repository.ts";
import { housingLeasePrecedentPlugin } from "../src/interpretive/index.ts";
import { createHousingLeaseModule } from "../src/laws/statutes/housing_lease/index.ts";
import type { InterpretivePlugin, SlotResolution } from "../src/ports/index.ts";

const ROOT = resolve(import.meta.dirname, "..");
const repo = new FsSourceRepository(ROOT);
const hlMod = createHousingLeaseModule(repo);

test("Plane 2 InterpretivePlugin resolves Art. 6-3(1) item 8 actual residence via structured factors in exploratory mode without touching Plane 1", () => {
  const tl = createEventTimeline("2026-08-01", {
    leaseExpiryDate: "2026-12-31",
    renewalDemandDate: "2026-08-01",
  });
  const baseFacts = {
    renewalUsedCount: 0,
    tenantDemandedRenewal: true,
    overdueRentMonths: 0,
    renewedByDemand: false,
  };

  // Case 1: Concrete plan + objective need, no contradictory factors -> actualResidence PROVED -> renewal refused!
  const provedReport = evaluatePackageWithPlugin(
    hlMod.pkg,
    tl,
    {
      ...baseFacts,
      landlordConcreteResidencePlan: true,
      workplaceOrSchoolProximity: true,
    },
    housingLeasePrecedentPlugin,
    {},
    { executionMode: "exploratory" },
  );
  assert.equal(provedReport.executionMode, "exploratory");
  assert.equal(provedReport.compatibilityViolations.length, 0);
  assert.equal(provedReport.downgradedSlots.length, 0);
  assert.equal(provedReport.slotResolutions.length, 1);
  assert.equal(provedReport.slotResolutions[0]!.resolvedStatus.kind, "proved");
  assert.equal(provedReport.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!.finalEffective, false);

  // Case 2: Contradictory listing for sale/lease -> actualResidence DISPROVED -> renewal succeeds!
  const disprovedReport = evaluatePackageWithPlugin(
    hlMod.pkg,
    tl,
    {
      ...baseFacts,
      landlordConcreteResidencePlan: true,
      workplaceOrSchoolProximity: true,
      listedPropertyForSaleOrNewLease: true,
    },
    housingLeasePrecedentPlugin,
    {},
    { executionMode: "exploratory" },
  );
  assert.equal(disprovedReport.slotResolutions[0]!.resolvedStatus.kind, "disproved");
  assert.equal(disprovedReport.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!.finalEffective, true);

  // Case 3: Weak subjective assertion only -> Non Liquet (unproven, burdenBearer: landlord) -> renewal succeeds!
  const unprovenReport = evaluatePackageWithPlugin(
    hlMod.pkg,
    tl,
    {
      ...baseFacts,
      landlordConcreteResidencePlan: true,
    },
    housingLeasePrecedentPlugin,
    {},
    { executionMode: "exploratory" },
  );
  assert.equal(unprovenReport.slotResolutions[0]!.resolvedStatus.kind, "unproven");
  assert.equal(unprovenReport.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!.finalEffective, true);
});

test("evaluatePackageWithPlugin rejects Plane 2 plugins whose overlays violate Plane 1 regime or listNature guardrails", () => {
  const illegalPlugin: InterpretivePlugin = {
    pluginId: "illegal-e-contrario-plugin",
    name: "Invalid Overlay Test Plugin",
    targetLawSlug: "housing_lease",
    version: "0.1.0",
    resolveSlot: () => null,
    overlays: [
      {
        overlayId: "OV-BAD-TARGET",
        targetRuleId: "RULE-NON-EXISTENT",
        op: "eContrario",
        direction: "disadvantageous",
        sourceTier: "scholarlyCommentary",
        reasoningAuthority: "scholarlyDoctrine",
        citation: "test",
        rationale: "invalid target",
      },
    ],
  };

  assert.throws(
    () => evaluatePackageWithPlugin(hlMod.pkg, "2026-08-01", {}, illegalPlugin),
    /violates Plane 1 regime guardrails/,
  );
});

test("v0.5/v0.6 P0-3: housingLeasePrecedentPlugin separates orthogonal SourceTier and ReasoningAuthority", () => {
  assert.equal(validatePlane2PluginCompatibility(hlMod.pkg, housingLeasePrecedentPlugin).length, 0);

  const tl = createEventTimeline("2026-08-01", {
    leaseExpiryDate: "2026-12-31",
    renewalDemandDate: "2026-08-01",
  });
  const report = evaluatePackageWithPlugin(
    hlMod.pkg,
    tl,
    {
      renewalUsedCount: 0,
      tenantDemandedRenewal: true,
      overdueRentMonths: 0,
      renewedByDemand: false,
      landlordConcreteResidencePlan: true,
      priorFalseRefusalHistory: true,
      cpiOrTaxChangePct: 4,
    },
    housingLeasePrecedentPlugin,
    {},
    { executionMode: "exploratory" },
  );

  const residenceRes = report.slotResolutions.find((r) => r.slotId === "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE")!;
  assert.equal(residenceRes.sourceTier, "pluginInternal");
  assert.equal(residenceRes.effectiveAuthority, "experimentalHeuristic");
  // When `priorFalseRefusalHistory` (modelingAssumption factor) participates, factorAuthority MUST lower to modelingAssumption!
  assert.equal(residenceRes.factorAuthority, "modelingAssumption");
  assert.equal(residenceRes.aggregationAuthority, "experimentalHeuristic");
  assert.equal(residenceRes.aggregationMethod, "countScorecard");
  assert.ok(residenceRes.heuristicWarning);
  const judicialFactor = residenceRes.evaluatedFactors!.find((f) => f.name.includes("구체적 입주"));
  const assumptionFactor = residenceRes.evaluatedFactors!.find((f) => f.name.includes("허위 거절 전력"));
  assert.equal(judicialFactor?.factorAuthority, "judicialHolding");
  assert.equal(assumptionFactor?.factorAuthority, "modelingAssumption");

  const rentRes = report.slotResolutions.find((r) => r.slotId === "HL-SLOT-7-1-INAPPROPRIATE-RENT")!;
  assert.equal(rentRes.sourceTier, "pluginInternal");
  assert.equal(rentRes.effectiveAuthority, "experimentalHeuristic");
  assert.equal(rentRes.factorAuthority, "modelingAssumption");
  assert.equal(rentRes.aggregationAuthority, "experimentalHeuristic");
  assert.equal(rentRes.aggregationMethod, "deterministicThreshold");

  const overlay = housingLeasePrecedentPlugin.overlays.find((o) => o.overlayId === "OV-HL-6_3-1-ECONTRARIO")!;
  assert.equal(overlay.sourceTier, "statute");
  assert.equal(overlay.reasoningAuthority, "statutoryText");
});

test("v0.5/v0.6 P0-3: anti-authority-laundering validator rejects ceiling breaches, heuristic judicial claims, and missing case citations", () => {
  // 1) Heuristic countScorecard attempting to launder itself as supremeCourtPanel / judicialHolding
  const launderedResolution: SlotResolution = {
    slotId: "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE",
    resolvedStatus: { kind: "proved", std: "highProbability" },
    sourceTier: "supremeCourtPanel",
    factorAuthority: "judicialHolding",
    aggregationAuthority: "judicialHolding",
    effectiveAuthority: "judicialHolding",
    aggregationMethod: "countScorecard",
    citations: ["대법원 2022다279795 판결"],
    rationale: "laundered scorecard",
  };
  const violations = validateSlotResolution(launderedResolution);
  assert.ok(violations.length >= 2);
  assert.ok(violations.some((v) => v.includes("Authority Laundering")));

  // 2) Ceiling breach: effectiveAuthority > min(factorAuthority, aggregationAuthority)
  const ceilingBreach: SlotResolution = {
    slotId: "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE",
    resolvedStatus: { kind: "proved", std: "highProbability" },
    sourceTier: "pluginInternal",
    factorAuthority: "judicialHolding",
    aggregationAuthority: "experimentalHeuristic",
    effectiveAuthority: "judicialHolding",
    aggregationMethod: "countScorecard",
    citations: ["대법원 2022다279795 판결"],
    rationale: "ceiling breach",
  };
  assert.ok(validateSlotResolution(ceilingBreach).some((v) => v.includes("초과합니다")));

  // 3) Runtime enforcement in evaluatePackageWithPlugin rejects laundered plugin
  const launderingPlugin: InterpretivePlugin = {
    pluginId: "laundering-plugin",
    name: "Laundering Test Plugin",
    targetLawSlug: "housing_lease",
    version: "0.1.0",
    resolveSlot: (slot) =>
      slot.slotId === "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE" ? launderedResolution : null,
    overlays: [],
  };
  assert.throws(
    () => evaluatePackageWithPlugin(hlMod.pkg, "2026-08-01", {}, launderingPlugin),
    /authority integrity guardrails/,
  );

  // 4) Judicial overlay claiming supremeCourtPanel without a Korean court case number is rejected
  const uncitedJudicialOverlayPlugin: InterpretivePlugin = {
    pluginId: "uncited-judicial-overlay",
    name: "Uncited Judicial Overlay Plugin",
    targetLawSlug: "housing_lease",
    version: "0.1.0",
    resolveSlot: () => null,
    overlays: [
      {
        overlayId: "OV-UNCITED",
        targetRuleId: "RULE-HL-6_3-1",
        op: "eContrario",
        direction: "advantageous",
        sourceTier: "supremeCourtPanel",
        reasoningAuthority: "judicialHolding",
        citation: "주택임대차보호법 제6조의3 제1항 단서",
        rationale: "사건번호 없이 판례 권위 주장",
      },
    ],
  };
  const overlayViolations = validatePlane2PluginCompatibility(hlMod.pkg, uncitedJudicialOverlayPlugin);
  assert.ok(overlayViolations.some((v) => v.includes("판결 사건번호")));
});

test("v0.6 P1-6: ExecutionMode (strict default / interpretive / exploratory) enforces admissibility and propagates transitive heuristic taint", () => {
  const tl = createEventTimeline("2026-08-01", {
    leaseExpiryDate: "2026-12-31",
    renewalDemandDate: "2026-08-01",
  });
  const facts = {
    renewalUsedCount: 0,
    tenantDemandedRenewal: true,
    overdueRentMonths: 0,
    renewedByDemand: false,
    landlordConcreteResidencePlan: true,
    workplaceOrSchoolProximity: true,
  };

  // 1) Default ExecutionMode is `"strict"` (fail-closed): countScorecard heuristic MUST be downgraded to `"undecided"`!
  const strictReport = evaluatePackageWithPlugin(hlMod.pkg, tl, facts, housingLeasePrecedentPlugin);
  assert.equal(strictReport.executionMode, "strict");
  assert.deepEqual(strictReport.downgradedSlotIds, ["HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE"]);
  const strict6_3 = strictReport.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!;
  // Downgraded slot stays `"undecided"` -> adjudicativeTruth stays `"unknown"` (NOT false from proved heuristic!)
  assert.equal(strict6_3.adjudicativeTruth, "unknown");
  assert.equal(strict6_3.heuristicDependent, false);
  assert.equal(strict6_3.effectiveAuthorityCeiling, "statutoryText");

  // 2) `"interpretive"` mode STILL downgrades `pluginInternal`/`countScorecard` heuristics,
  //    while accepting `scholarlyCommentary` + `scholarlyDoctrine` + `directRule`!
  const mixedPlugin: InterpretivePlugin = {
    pluginId: "mixed-authority-plugin",
    name: "Mixed Authority Test Plugin",
    targetLawSlug: "housing_lease",
    version: "0.1.0",
    resolveSlot(slot, f) {
      if (slot.slotId === "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE") {
        return housingLeasePrecedentPlugin.resolveSlot(slot, f);
      }
      if (slot.slotId === "HL-SLOT-7-1-INAPPROPRIATE-RENT") {
        return {
          slotId: slot.slotId,
          resolvedStatus: { kind: "proved", std: "highProbability" },
          sourceTier: "scholarlyCommentary",
          factorAuthority: "scholarlyDoctrine",
          aggregationAuthority: "scholarlyDoctrine",
          effectiveAuthority: "scholarlyDoctrine",
          aggregationMethod: "directRule",
          citations: ["주석 민법 채권각칙 (주택임대차보호법 제7조)"],
          rationale: "통설상 직접 기준 충족",
        };
      }
      return null;
    },
    overlays: [],
  };
  const interpReport = evaluatePackageWithPlugin(
    hlMod.pkg,
    tl,
    facts,
    mixedPlugin,
    {},
    { executionMode: "interpretive" },
  );
  assert.deepEqual(interpReport.downgradedSlotIds, ["HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE"]);
  const interpArt7 = interpReport.results.find((r) => r.ruleId === "RULE-HL-7-1")!;
  assert.equal(interpArt7.effectiveAuthorityCeiling, "scholarlyDoctrine");
  assert.equal(interpArt7.heuristicDependent, false);

  // Strict mode rejects `scholarlyDoctrine` too!
  const strictMixed = evaluatePackageWithPlugin(hlMod.pkg, tl, facts, mixedPlugin, {}, { executionMode: "strict" });
  assert.deepEqual(
    [...strictMixed.downgradedSlotIds].sort(),
    ["HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE", "HL-SLOT-7-1-INAPPROPRIATE-RENT"],
  );

  // 3) `"exploratory"` mode accepts heuristics AND transitively propagates taint across overrides & ruleEffective:
  //    HL-SLOT-6_3-1-8 -> RULE-HL-6_3-1 --override--> RULE-HL-6-1 --ruleEffective--> RULE-HL-6-2!
  const expReport = evaluatePackageWithPlugin(
    hlMod.pkg,
    tl,
    facts,
    housingLeasePrecedentPlugin,
    {},
    { executionMode: "exploratory" },
  );
  const exp6_3 = expReport.results.find((r) => r.ruleId === "RULE-HL-6_3-1")!;
  const exp6_1 = expReport.results.find((r) => r.ruleId === "RULE-HL-6-1")!;
  const exp6_2 = expReport.results.find((r) => r.ruleId === "RULE-HL-6-2")!;
  const exp3_1 = expReport.results.find((r) => r.ruleId === "RULE-HL-3-1")!;
  assert.equal(exp6_3.effectiveAuthorityCeiling, "experimentalHeuristic");
  assert.equal(exp6_3.heuristicDependent, true);
  assert.equal(exp6_1.effectiveAuthorityCeiling, "experimentalHeuristic", "Override target inherits attacker heuristic taint");
  assert.equal(exp6_1.heuristicDependent, true);
  assert.equal(exp6_2.effectiveAuthorityCeiling, "experimentalHeuristic", "Downstream ruleEffective rule inherits transitive taint");
  assert.equal(exp6_2.heuristicDependent, true);
  assert.equal(exp3_1.effectiveAuthorityCeiling, "statutoryText", "Unrelated rule MUST NOT be tainted");
  assert.equal(exp3_1.heuristicDependent, false);
});

test("v0.6 P1-6 Adversarial Regression (C1/C2/H1/M1/M2): evaluatedFactors ceiling, SourceTier×Authority matrix, ov.modification taint, Bi-Temporal filtering, & slot spoofing", () => {
  // C1: evaluatedFactors authority laundering MUST be rejected (cannot smuggle experimentalHeuristic factor under judicialHolding)
  const smuggledFactorRes: SlotResolution = {
    slotId: "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE",
    resolvedStatus: { kind: "proved", std: "highProbability" },
    sourceTier: "supremeCourtPanel",
    factorAuthority: "judicialHolding",
    aggregationAuthority: "judicialHolding",
    effectiveAuthority: "judicialHolding",
    aggregationMethod: "directRule",
    citations: ["대법원 2022다279795 판결"],
    evaluatedFactors: [
      {
        name: "임의 휴리스틱 요소",
        polarity: "pro",
        citation: "internal heuristic",
        factorAuthority: "experimentalHeuristic",
      },
    ],
    rationale: "smuggled heuristic factor",
  };
  const c1Violations = validateSlotResolution(smuggledFactorRes);
  assert.ok(c1Violations.some((v) => v.includes("evaluatedFactors")));
  assert.ok(c1Violations.some((v) => v.includes("허용 상한")));

  // C2: Cross-axis SourceTier × ReasoningAuthority compatibility matrix rejects all invalid pairings
  const badCrossPairs: ReadonlyArray<[SlotResolution["sourceTier"], SlotResolution["effectiveAuthority"]]> = [
    ["pluginInternal", "statutoryText"],
    ["statute", "judicialHolding"],
    ["supremeCourtPanel", "statutoryText"],
    ["lowerCourt", "statutoryText"],
    ["scholarlyCommentary", "judicialHolding"],
    ["scholarlyCommentary", "statutoryText"],
    ["agencyRuling", "judicialHolding"],
  ];
  for (const [tier, auth] of badCrossPairs) {
    const res: SlotResolution = {
      slotId: "S-CROSS",
      resolvedStatus: { kind: "proved", std: "highProbability" },
      sourceTier: tier,
      factorAuthority: auth,
      aggregationAuthority: auth,
      effectiveAuthority: auth,
      aggregationMethod: "directRule",
      citations: ["대법원 2022다279795 판결"],
      rationale: "cross-axis laundering test",
    };
    assert.ok(
      validateSlotResolution(res).some((v) => v.includes("교차 축")),
      `Expected cross-axis violation for (${tier}, ${auth})`,
    );
  }

  // C2 on InterpretiveOverlay: statute+experimentalHeuristic, supremeCourtPanel+experimentalHeuristic, lowerCourt+statutoryText
  const badOverlaysPlugin: InterpretivePlugin = {
    pluginId: "bad-overlay-matrix",
    name: "Bad Overlay Matrix",
    targetLawSlug: "housing_lease",
    version: "0.1.0",
    resolveSlot: () => null,
    overlays: [
      {
        overlayId: "OV-1",
        targetRuleId: "RULE-HL-6_3-1",
        op: "eContrario",
        direction: "advantageous",
        sourceTier: "statute",
        reasoningAuthority: "experimentalHeuristic",
        citation: "법 조문",
        rationale: "bad",
      },
      {
        overlayId: "OV-2",
        targetRuleId: "RULE-HL-6_3-1",
        op: "eContrario",
        direction: "advantageous",
        sourceTier: "supremeCourtPanel",
        reasoningAuthority: "experimentalHeuristic",
        citation: "대법원 2022다279795 판결",
        rationale: "bad",
      },
      {
        overlayId: "OV-3",
        targetRuleId: "RULE-HL-6_3-1",
        op: "eContrario",
        direction: "advantageous",
        sourceTier: "lowerCourt",
        reasoningAuthority: "statutoryText",
        citation: "서울중앙지방법원 2023가단12345 판결",
        rationale: "bad",
      },
    ],
  };
  const ovViolations = validatePlane2PluginCompatibility(hlMod.pkg, badOverlaysPlugin);
  assert.equal(ovViolations.filter((v) => v.includes("교차 축")).length, 3);

  // H1 + M1: `ov.modification` heuristic slot MUST taint target rule, while Bi-Temporally EXPIRED rule MUST NOT taint!
  const baseRule = hlMod.pkg.rules[0]!;
  const modSlot = {
    slotId: "SLOT-MOD-H",
    label: "수정 슬롯",
    sourceRecordId: baseRule.source.sourceRecordId,
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
    proofStandard: "highProbability" as const,
  };
  const expiredSlot = {
    slotId: "SLOT-EXPIRED-H",
    label: "만료 슬롯",
    sourceRecordId: baseRule.source.sourceRecordId,
    slotKind: { kind: "normativeSlot" as const, burdenBearer: "tenant" },
    proofStandard: "highProbability" as const,
  };
  const synPkg = {
    ...hlMod.pkg,
    rules: [
      {
        ...baseRule,
        id: "R-TARGET",
        overrides: [],
        slots: [modSlot],
        preconditions: { op: "fact" as const, key: "ok", label: "ok" },
        exceptions: undefined,
      },
      {
        ...baseRule,
        id: "R-MOD",
        slots: [],
        preconditions: { op: "fact" as const, key: "ok", label: "ok" },
        exceptions: undefined,
        overrides: [
          {
            targetRuleId: "R-TARGET",
            reason: "lexSpecialis" as const,
            kind: "modify" as const,
            modification: {
              preActivation: {
                additionalPreconditions: { op: "slot" as const, slotId: "SLOT-MOD-H", label: "수정 슬롯" },
              },
            },
          },
        ],
      },
      {
        ...baseRule,
        id: "R-EXPIRED",
        source: { ...baseRule.source, effectiveFrom: "2020-01-01" as const, effectiveTo: "2022-01-01" as const },
        slots: [expiredSlot],
        preconditions: { op: "slot" as const, slotId: "SLOT-EXPIRED-H", label: "만료 슬롯" },
        exceptions: undefined,
        overrides: [{ targetRuleId: "R-VICTIM", reason: "lexSpecialis" as const, kind: "exclude" as const }],
      },
      {
        ...baseRule,
        id: "R-VICTIM",
        overrides: [],
        slots: [],
        preconditions: { op: "fact" as const, key: "ok", label: "ok" },
        exceptions: undefined,
      },
    ],
  };
  const modHeuristicPlugin: InterpretivePlugin = {
    pluginId: "mod-taint-plugin",
    name: "Mod Taint Plugin",
    targetLawSlug: "housing_lease",
    version: "0.1.0",
    resolveSlot: (slot) => ({
      slotId: slot.slotId,
      resolvedStatus: { kind: "proved", std: "highProbability" },
      sourceTier: "pluginInternal",
      factorAuthority: "experimentalHeuristic",
      aggregationAuthority: "experimentalHeuristic",
      effectiveAuthority: "experimentalHeuristic",
      aggregationMethod: "countScorecard",
      citations: ["internal"],
      rationale: "heuristic",
    }),
    overlays: [],
  };
  const h1m1Report = evaluatePackageWithPlugin(
    synPkg,
    "2026-01-01",
    { ok: true },
    modHeuristicPlugin,
    {},
    { executionMode: "exploratory" },
  );
  const rTarget = h1m1Report.results.find((r) => r.ruleId === "R-TARGET")!;
  const rVictim = h1m1Report.results.find((r) => r.ruleId === "R-VICTIM")!;
  assert.equal(rTarget.effectiveAuthorityCeiling, "experimentalHeuristic", "H1: ov.modification slot MUST taint target");
  assert.equal(rTarget.heuristicDependent, true);
  assert.equal(rVictim.effectiveAuthorityCeiling, "statutoryText", "M1: expired rule MUST NOT taint active rule");
  assert.equal(rVictim.heuristicDependent, false);
  assert.equal(
    h1m1Report.slotResolutions.some((s) => s.slotId === "SLOT-EXPIRED-H"),
    false,
    "M1: expired rule's slot MUST NOT even be resolved",
  );

  // M2: Slot spoofing (`resolved.slotId !== slot.slotId`) MUST be rejected!
  const spoofPlugin: InterpretivePlugin = {
    pluginId: "spoof-slot-plugin",
    name: "Spoof Slot Plugin",
    targetLawSlug: "housing_lease",
    version: "0.1.0",
    resolveSlot: () => ({
      slotId: "FAKE-SPOOFED-SLOT-ID",
      resolvedStatus: { kind: "proved", std: "highProbability" },
      sourceTier: "pluginInternal",
      factorAuthority: "experimentalHeuristic",
      aggregationAuthority: "experimentalHeuristic",
      effectiveAuthority: "experimentalHeuristic",
      aggregationMethod: "countScorecard",
      citations: ["internal"],
      rationale: "spoofed",
    }),
    overlays: [],
  };
  assert.throws(
    () => evaluatePackageWithPlugin(hlMod.pkg, "2026-08-01", {}, spoofPlugin),
    /Slot Spoofing/,
  );
  const allowSpoofReport = evaluatePackageWithPlugin(
    hlMod.pkg,
    "2026-08-01",
    {},
    spoofPlugin,
    {},
    { allowIncompatiblePlugin: true, executionMode: "strict" },
  );
  assert.ok(allowSpoofReport.compatibilityViolations.some((v) => v.includes("Slot Spoofing")));
  assert.ok(allowSpoofReport.downgradedSlotIds.every((id) => id !== "FAKE-SPOOFED-SLOT-ID"));
});
