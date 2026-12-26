import { test } from "node:test";
import assert from "node:assert/strict";
import { readdirSync } from "node:fs";
import { nativeSuite, testPlan, scenarioFiles } from "../scripts/verification.mjs";

const entries = readdirSync("tests");
test("CI runs the entire local test inventory exactly once", () => {
  const inputs = [...entries,"future-case.test.mjs","helper.mjs"];
  const plan = testPlan(inputs);
  const ids = plan.workers.map(w => w.id);
  const scenarios = ids.flatMap(id => scenarioFiles(plan, id));
  assert.equal(new Set(ids).size, ids.length);
  assert.ok(scenarios.includes("future-case.test.mjs"));
  assert.ok(!scenarios.includes("helper.mjs"));
  assert.deepEqual([...plan.architecture,...plan.native,...scenarios,...plan.harness].sort(),
    inputs.filter(name => name.endsWith(".test.mjs")).sort());
  assert.deepEqual(testPlan(inputs.reverse()), plan);
});

test("no worker can silently succeed with an invalid or missing suite", () => {
  const plan = testPlan(entries);
  assert.throws(() => scenarioFiles(plan,"absent"), /unknown/);
  assert.throws(() => scenarioFiles({workers:[{id:"empty",files:[]}]},"empty"), /empty/);
  assert.throws(() => testPlan([...entries,plan.all[0]]), /invalid/);
  for (const name of [...plan.architecture,...plan.native,...plan.harness])
    assert.throws(() => testPlan(entries.filter(x => x !== name)), /invalid/);
  assert.throws(() => testPlan([...plan.architecture,...plan.native,...plan.harness]), /no scenario/);
});

test("only an explicit native suite may build just the engines during verification", () => {
  assert.equal(nativeSuite([]), false);
  assert.equal(nativeSuite(["--native-suite"]), true);
  for (const args of [["--native"], ["--native-suite","--native-suite"],
    ["--scenario-suite"], ["--native-suite","suite-1"]]) {
    assert.throws(() => nativeSuite(args), /invalid test suite/);
  }
});
