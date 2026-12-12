import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { test } from "node:test";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
function run(asOf, recorded, occurred = "2026-01-31") {
  const input = JSON.stringify({
    facts: { tenantSentTerminationNotice: true, renewedByImpliedRenewal: true, renewedByDemand: false,
      depositUnreturned: true },
    timeline: { asOf, events: { terminationNoticeReceiptDate: occurred ?? undefined },
      recorded: { terminationNoticeReceiptDate: recorded } }
  }) + "\n";
  return JSON.parse(execFileSync(exe, [], { input, encoding: "utf8" }));
}

test("a delayed record gates the change and dependent judgments at the same cutoff", () => {
  for (const [day, expected] of [["2026-06-01", "unknown"], ["2026-06-02", "true"]]) {
    const result = run(day, "2026-06-02");
    const act = result.transitions.find(t => t.rule === "RULE-HL-6_2-1");
    assert.equal(act.occurred, expected === "true" ? "2026-01-31" : null);
    if (expected === "unknown") assert.equal(act.scheduledFrom, null);
    assert.equal(act.knownFrom, expected === "true" ? "2026-06-02" : null);
    assert.equal(act.effective, expected);
    assert.equal(result.rules[act.rule].pleadingClosure, expected);
    assert.equal(result.rules["RULE-HL-4-2"].pleadingClosure, expected === "true" ? "true" : "unknown");
  }
  assert.match(run("2026-06-01", "2026-01-01").error, /before event/);
  assert.deepEqual(run("2026-06-01", "2026-06-03", "2026-06-02"), run("2026-06-01", undefined, null));
});

test("later observations cannot create authority at the earlier receipt", () => {
  for (const [key, date] of [["evidenceFrom", "2026-02-01"], ["disclosed", "2026-06-03"]]) {
    const input = JSON.stringify({
      facts: { tenantSentTerminationNotice: true, renewedByDemand: true },
      timeline: { asOf: "2026-06-01", events: { terminationNoticeReceiptDate: "2026-01-31" },
        [key]: { renewedByDemand: date } }
    }) + "\n";
    const out = JSON.parse(execFileSync(exe, [], { input, encoding: "utf8" }));
    const t = out.transitions.find(r => r.rule === "RULE-HL-6_3-4-DERIVED");
    assert.equal(t.power, "unknown");
    assert.equal(out.rules["RULE-HL-6_3-4"].pleadingClosure, key === "disclosed" ? "unknown" : "true");
    assert.equal(out.rules[t.rule].pleadingClosure, "unknown");
  }
});

test("exercise must already be supported at receipt", () => {
  const input = JSON.stringify({
    facts: { tenantSentTerminationNotice: true, renewedByDemand: true },
    timeline: { asOf: "2026-06-01", events: { terminationNoticeReceiptDate: "2026-01-31" },
      evidenceFrom: { tenantSentTerminationNotice: "2026-02-01" } }
  }) + "\n";
  const out = JSON.parse(execFileSync(exe, [], { input, encoding: "utf8" }));
  const t = out.transitions.find(r => r.rule === "RULE-HL-6_3-4-DERIVED");
  assert.equal(t.exercise, "unknown");
  assert.equal(t.effective, "unknown");
  assert.equal(out.rules[t.rule].pleadingClosure, "unknown");
});

test("recorded hides ordinary events from cancellation and its retrospective projection", () => {
  const { request } = JSON.parse(readFileSync("tests/vectors/civil_code.json", "utf8"))
    .find(v => v.vectorId === "CIVIL_THIRD_PARTY_FRAUD");
  const effectQuery = { legalDate: "2026-04-01", person: "declarant", objectId: "civilAct", jurisdiction: "KR" };
  for (const [asOf,expected] of [["2026-06-15","unknown"],["2026-06-16","true"]]) {
    const timeline = { ...request.timeline, asOf, recorded: { cancellationReceiptDate: "2026-06-16" } };
    const input = JSON.stringify({ ...request, timeline, effectQuery }) + "\n";
    const out = JSON.parse(execFileSync(exe, [], { input, encoding: "utf8" }));
    const rule = out.rules["RULE-CIVIL-141"];
    assert.equal(rule.pleadingClosure, expected);
    assert.equal(rule.scopedEffect.applies, expected);
    assert.equal(rule.scopedEffect.occurred, expected === "true" ? "2026-06-15" : null);
  }
});

test("a hidden event cannot select a different guard", () => {
  const request = timeline => {
    const facts = { hasOpposingPower: true, ownershipTransferred: true };
    const input = JSON.stringify({ facts, timeline: { asOf: "2026-03-01", ...timeline } }) + "\n";
    return JSON.parse(execFileSync(exe, [], { input, encoding: "utf8" }));
  };
  const hidden = request({ events: { housingDeliveryDate: "2026-01-01" },
    recorded: { housingDeliveryDate: "2026-06-01" } });
  assert.equal(hidden.rules["RULE-HL-3-4"].pleadingClosure, "true");
  assert.deepEqual(hidden, request({}));
});
