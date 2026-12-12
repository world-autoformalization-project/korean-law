import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

test("a negated notice window stays inside the premise", () => {
  const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
  const data = JSON.parse(execFileSync(exe, ["export"], {maxBuffer: 16 * 1024 * 1024}));
  const rules = data.modules.flatMap(m => m.rules);
  const renewal = rules.find(r => r.id === "RULE-HL-6-1");
  const containsWindow = x => x?.op === "not" && JSON.stringify(x).includes("landlordNoticeDate") &&
    JSON.stringify(x).includes('"window"') || x?.args?.some(containsWindow);
  assert.ok(containsWindow(renewal.pre));
  assert.equal(renewal.temporal, null);
  assert.deepEqual(rules.find(r => r.id === "RULE-HL-6-2").temporal, {duration:{months:24}});
});
