import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

test("a registered assessment cannot be resubmitted as a factual observation", () => {
  const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
  const key = "CIVIL-SLOT-MATERIAL-MISTAKE";
  const rows = [{}, {[key]: "undecided"}, {[key]: {kind:"proved",std:"highProbability"}}];
  for (const slotInputs of rows) {
    const input = JSON.stringify({timeline:{asOf:"2026-06-01"},facts:{[key]:true},slotInputs}) + "\n";
    const reply = JSON.parse(execFileSync(exe, [], {input}));
    assert.match(reply.error, /slot supplied as fact: CIVIL-SLOT-MATERIAL-MISTAKE/);
  }
});
