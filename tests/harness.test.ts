import assert from "node:assert/strict";
import { existsSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { lockVerbatimHashes, scaffoldNewLaw } from "../src/harness/port_law.ts";
import { runFullHarness } from "../src/harness/runner.ts";

test("v0.3 Law-Agnostic 7-Gate Verification Harness passes Gates 1-6 (incl. Expander, Implicit Conflicts & Lean4/TLA+ Zero-Drift)", () => {
  const report = runFullHarness({ strict: false, writeReports: true });
  assert.equal(report.overallPassed, true);
  assert.deepEqual(report.registeredLaws, [
    "statutes/civil_code",
    "statutes/housing_lease",
    "decrees/housing_lease_decree",
  ]);

  for (const gateId of [
    "GATE_1_PROVENANCE",
    "GATE_2_LINTER",
    "GATE_3_SEMANTIC_SCENARIOS",
    "GATE_4_TEMPORAL_MODEL_CHECK",
    "GATE_5_BACKTRANSLATION",
    "GATE_6_GRAPH_PROJECTION",
  ]) {
    const g = report.gates.find((x) => x.gate === gateId);
    assert.ok(g, `Missing gate ${gateId}`);
    assert.equal(g.status, "PASS", `Gate ${gateId} failed: ${g.summary}`);
  }

  const g6 = report.gates.find((x) => x.gate === "GATE_6_GRAPH_PROJECTION")!;
  const details = g6.details as { checkedArtifacts: number; driftedArtifacts: unknown[] };
  assert.ok(details.checkedArtifacts >= 15);
  assert.equal(details.driftedArtifacts.length, 0);
});

test("v0.3 Law-Porting CLI scaffolds modular SRP directory under official Korean hierarchy and locks SHA-256", () => {
  const tmpRoot = mkdtempSync(join(tmpdir(), "lexkernel-port-v3-"));
  try {
    const files = scaffoldNewLaw({
      tier: "statutes",
      lawSlug: "ecommerce_sample",
      statuteId: "KR-LAW-ECOMMERCE",
      title: "전자상거래 등에서의 소비자보호에 관한 법률",
      regime: "protectiveTeleological",
      projectRoot: tmpRoot,
    });
    assert.equal(files.length, 10);
    for (const f of files) {
      assert.equal(existsSync(f), true, `Expected scaffolded file: ${f}`);
    }
    const lockRes = lockVerbatimHashes("statutes/ecommerce_sample", tmpRoot);
    assert.equal(lockRes.updated, 0);
  } finally {
    rmSync(tmpRoot, { recursive: true, force: true });
  }
});
