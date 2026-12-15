import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

test("a registered assessment cannot be resubmitted as a factual observation", () => {
  const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
  const key = "CIVIL-SLOT-MATERIAL-MISTAKE-FACTS";
  const rows = [{}, {[key]: "undecided"}, {[key]: {kind:"proved",std:"highProbability"}}];
  for (const slotInputs of rows) {
    const input = JSON.stringify({timeline:{asOf:"2026-06-01"},facts:{[key]:true},slotInputs}) + "\n";
    const reply = JSON.parse(execFileSync(exe, [], {input}));
    assert.match(reply.error, /slot supplied as fact: CIVIL-SLOT-MATERIAL-MISTAKE/);
  }
});

for (const [path, args] of [["lean/.lake/build/bin/lexkernel", []], ["rust/target/debug/lexctl", ["eval"]]]) {
  const exe = path + (process.platform === "win32" ? ".exe" : "");
  const base = { timeline: { asOf: "2026-06-01" }, facts: { renewedByImpliedRenewal: true } };
  function run(facts = {}, timeline = {}, changes = {}) {
    const input = JSON.stringify({ timeline: { ...base.timeline, ...timeline },
      facts: { ...base.facts, ...facts }, ...changes }) + "\n";
    return JSON.parse(execFileSync(exe, args, {input, encoding:"utf8", maxBuffer: 8e6}));
  }

  test(exe + " distinguishes a wrong observation channel from an unsettled statutory question", () => {
    const id = "RULE-HL-6_2-NOTICE";
    assert.equal(run().rules[id].epistemic, "true");
    assert.equal(run({}, {events: {leaseExpiryDate:"2026-03-01"}}).rules[id].epistemic, "unknown");
    for (const input of [
      run({ leaseExpiryDate: true }),
      run({ leaseExpiryDate: false }, { disclosed: { leaseExpiryDate: "2027-01-01" } }),
      run({}, { events: { tenantNotifiedBefore2Months:"2025-10-01" } }),
      run({}, { events: { depositWon:"2026-01-01" }, recorded: { depositWon:"2027-01-01" } }),
      run({}, { events: { region:"2025-10-01" } }),
      run({}, { events: { "CIVIL-SLOT-MATERIAL-MISTAKE-FACTS":"2025-10-01" } }),
      run({}, {}, { slotInputs: {leaseExpiryDate:"undecided"} })
    ]) {
      assert.match(input.error, /supplied as|unknown slot/);
      assert.equal(input.rules, undefined);
    }
  });

  test(exe + " rejects legal answers to evidentiary questions even before disclosure", () => {
    const key = "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE";
    const answer = {kind:"assessment", value:false, basis:"scope", reason:"distinct acts"};
    for (const timeline of [{}, {disclosed:{[key]:"2027-01-01"}}]) {
      const reply = run({}, timeline, {slotInputs:{[key]:answer}});
      assert.match(reply.error, /wrong slot input kind/);
      assert.equal(reply.rules, undefined);
    }
  });

  test(exe + " catches ambiguous auxiliary names and misspelled visibility fields", () => {
    assert.match(run({auxiliaryObservation:true}, {events:{auxiliaryObservation:"2026-01-01"}}).error,
      /ambiguous observation name/);
    assert.match(run({}, {disclose:{renewedByImpliedRenewal:"2027-01-01"}}).error, /timeline/);
    assert.match(run({asOf: true}).error, /reserved/);
    assert.equal(run({auxiliaryObservation:true}).error, undefined);
    assert.equal(run({}, {disclosed:{renewedByImpliedRenewal:"2027-01-01"}})
      .rules["RULE-HL-6_2-NOTICE"].epistemic, "unknown");
  });
}
