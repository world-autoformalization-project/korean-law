import { test } from "node:test";
import assert from "node:assert/strict";
import { readdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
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

test("scenario scheduling separates expensive files and includes new files", () => {
  const fixed = ["architecture", "cli", "verification-plan", "adversarial-semantics", "kernel"];
  const heavy = ["relational-refinement", "slot-analysis", "constitutional-review", "civil-cancellation"];
  const names = [...fixed, ...heavy, "a-new-scenario"].map(name => name + ".test.mjs");
  const plan = testPlan(names);
  assert.equal(plan.workers.length, 4);
  assert.deepEqual(plan.workers.map(w => w.files[0]), heavy.map(n => n + ".test.mjs"));
  assert.deepEqual(plan.workers.at(-1).files, ["civil-cancellation.test.mjs", "a-new-scenario.test.mjs"]);
  assert.deepEqual(testPlan(names.reverse()), plan);
  const small = testPlan([...fixed, "only"].map(name => name + ".test.mjs"));
  assert.deepEqual(small.workers, [{id:"suite-1", files:["only.test.mjs"]}]);
});

test("the ordered runner reports every file and propagates failures", t => {
  const dir = mkdtempSync(join(tmpdir(), "lex-schedule-"));
  t.after(() => rmSync(dir, {recursive:true, force:true}));
  const files = ["z", "a", "bad"].map(name => {
    const path = join(dir, name + ".test.mjs");
    const body = name === "bad" ? "throw Error(\"broken\")" : "";
    writeFileSync(path, 'import {test} from "node:test"; test("sample-' + name + '", () => {' + body + '});\n');
    return path;
  });
  const env = {...process.env};
  delete env.NODE_TEST_CONTEXT;
  const launch = args => spawnSync(process.execPath, ["scripts/ordered-tests.mjs", ...args],
    {encoding:"utf8", env, windowsHide:true});
  const pass = launch(files.slice(0,2));
  assert.equal(pass.status, 0, pass.stderr + pass.stdout);
  assert.match(pass.stdout, /sample-z[\s\S]*sample-a/);
  const fail = launch(files);
  assert.equal(fail.status, 1);
  assert.match(fail.stdout, /sample-bad/);
  assert.equal(launch([files[0],join(dir,"missing.test.mjs")]).status, 1);
  assert.equal(launch([]).status, 1);
  assert.equal(launch([files[0],files[0]]).status, 1);
});
