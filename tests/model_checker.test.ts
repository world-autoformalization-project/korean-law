import assert from "node:assert/strict";
import test from "node:test";
import {
  checkProtocolExpectation,
  projectToTlaPlus,
  runModelCheck,
} from "../src/application/index.ts";
import { FsSourceRepository } from "../src/infrastructure/fs_source_repository.ts";
import { loadAllLawModules } from "../src/laws/registry.ts";

test("All registered temporal protocols match formal safety/counterexample expectations and project cleanly to TLA+", () => {
  const repo = new FsSourceRepository();
  const modules = loadAllLawModules(repo);
  const allProtocols = modules.flatMap((m) => m.protocols);
  const allDeclarative = modules.flatMap((m) => m.declarativeProtocols ?? []);
  assert.ok(allProtocols.length >= 3);
  assert.ok(allDeclarative.length >= 3);

  for (const proto of allProtocols) {
    const res = runModelCheck(proto);
    const verdict = checkProtocolExpectation(proto, res);
    assert.equal(verdict.matchedExpectation, true, verdict.summary);
  }

  for (const ir of allDeclarative) {
    const projected = projectToTlaPlus(ir);
    assert.ok(projected.specArtifact.content.includes(`MODULE ${ir.moduleName}`));
    assert.ok(projected.cfgArtifact.content.includes("SPECIFICATION Spec"));
    for (const inv of ir.invariants) {
      assert.ok(projected.cfgArtifact.content.includes(`INVARIANT ${inv.name}`));
    }
  }
});
