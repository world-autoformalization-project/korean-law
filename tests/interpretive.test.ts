import assert from "node:assert/strict";
import { resolve } from "node:path";
import test from "node:test";
import { evaluatePackageWithPlugin, validatePlane2PluginCompatibility, validateSlotResolution } from "../src/application/index.ts";
import { createEventTimeline } from "../src/domain/index.ts";
import { FsSourceRepository } from "../src/infrastructure/fs_source_repository.ts";
import { housingLeasePrecedentPlugin } from "../src/interpretive/index.ts";
import { createHousingLeaseModule } from "../src/laws/statutes/housing_lease/index.ts";
import type { InterpretivePlugin, SlotResolution } from "../src/ports/index.ts";

const ROOT = resolve(import.meta.dirname, "..");
const repo = new FsSourceRepository(ROOT);
const hlMod = createHousingLeaseModule(repo);

test("Plane 2 InterpretivePlugin resolves Art. 6-3(1) item 8 actual residence via structured factors without touching Plane 1", () => {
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
  );
  assert.equal(provedReport.compatibilityViolations.length, 0);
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
        authority: "scholarlyDoctrine",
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

test("v0.5 P0-3: housingLeasePrecedentPlugin separates judicial factors from experimentalHeuristic aggregation", () => {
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
      landlordConcreteResidencePlan: true,
      priorFalseRefusalHistory: true,
      cpiOrTaxChangePct: 4,
    },
    housingLeasePrecedentPlugin,
  );

  const residenceRes = report.slotResolutions.find((r) => r.slotId === "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE")!;
  assert.equal(residenceRes.authority, "experimentalHeuristic");
  assert.equal(residenceRes.factorAuthority, "judicialHolding");
  assert.equal(residenceRes.aggregationAuthority, "experimentalHeuristic");
  assert.equal(residenceRes.aggregationMethod, "countScorecard");
  assert.ok(residenceRes.heuristicWarning);
  const judicialFactor = residenceRes.evaluatedFactors!.find((f) => f.name.includes("구체적 입주"));
  const assumptionFactor = residenceRes.evaluatedFactors!.find((f) => f.name.includes("허위 거절 전력"));
  assert.equal(judicialFactor?.factorAuthority, "judicialHolding");
  assert.equal(assumptionFactor?.factorAuthority, "modelingAssumption");

  const rentRes = report.slotResolutions.find((r) => r.slotId === "HL-SLOT-7-1-INAPPROPRIATE-RENT")!;
  assert.equal(rentRes.authority, "experimentalHeuristic");
  assert.equal(rentRes.factorAuthority, "modelingAssumption");
  assert.equal(rentRes.aggregationAuthority, "experimentalHeuristic");
  assert.equal(rentRes.aggregationMethod, "deterministicThreshold");

  const overlay = housingLeasePrecedentPlugin.overlays.find((o) => o.overlayId === "OV-HL-6_3-1-ECONTRARIO")!;
  assert.equal(overlay.authority, "statutoryText");
  assert.equal(overlay.reasoningAuthority, "statutoryText");
});

test("v0.5 P0-3: anti-authority-laundering validator rejects heuristic scorecards claiming judicial authority or missing case citations", () => {
  // 1) Heuristic countScorecard attempting to launder itself as supremeCourtPanel / judicialHolding
  const launderedResolution: SlotResolution = {
    slotId: "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE",
    resolvedStatus: { kind: "proved", std: "highProbability" },
    authority: "supremeCourtPanel",
    factorAuthority: "judicialHolding",
    aggregationAuthority: "judicialHolding",
    aggregationMethod: "countScorecard",
    citations: ["대법원 2022다279795 판결"],
    rationale: "laundered scorecard",
  };
  const violations = validateSlotResolution(launderedResolution);
  assert.ok(violations.length >= 2);
  assert.ok(violations.some((v) => v.includes("Authority Laundering")));

  // 2) Runtime enforcement in evaluatePackageWithPlugin rejects laundered plugin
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

  // 3) Judicial overlay claiming supremeCourtPanel without a Korean court case number is rejected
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
        authority: "supremeCourtPanel",
        citation: "주택임대차보호법 제6조의3 제1항 단서",
        rationale: "사건번호 없이 판례 권위 주장",
      },
    ],
  };
  const overlayViolations = validatePlane2PluginCompatibility(hlMod.pkg, uncitedJudicialOverlayPlugin);
  assert.ok(overlayViolations.some((v) => v.includes("판결 사건번호")));
});
