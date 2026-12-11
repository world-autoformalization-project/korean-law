import assert from "node:assert/strict";
import { resolve } from "node:path";
import test from "node:test";
import { evaluatePackageWithPlugin } from "../src/application/index.ts";
import { createEventTimeline } from "../src/domain/index.ts";
import { FsSourceRepository } from "../src/infrastructure/fs_source_repository.ts";
import { housingLeasePrecedentPlugin } from "../src/interpretive/index.ts";
import { createHousingLeaseModule } from "../src/laws/statutes/housing_lease/index.ts";
import type { InterpretivePlugin } from "../src/ports/index.ts";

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
