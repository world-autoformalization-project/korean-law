import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const power = "RULE-HL-6_3-1-POWER";
const exercise = "RULE-HL-6_3-1";
const term = "RULE-HL-6_3-2";
const notice = "RULE-HL-6_3-4";
function evaluate(facts, events) {
  const request = { timeline: { asOf: "2026-06-01", events }, facts: {
    renewalUsedCount:0, maxRentPeriodsInArrearsByDemand:0,
    monthsBeforeExpiry:3, tenantSentTerminationNotice:false, ...facts
  }};
  const result = JSON.parse(execFileSync(exe, [], {input:JSON.stringify(request)+"\n", maxBuffer:8e6}));
  assert.equal(result.error,undefined);
  return { status:[power,exercise,term,notice].map(id=>result.rules[id].pleadingClosure),
    diagnostics:result.inputDiagnostics.filter(d=>d.kind==="redundant").map(d=>d.id) };
}

test("authority can precede exercise and does not renew a lease by itself", () => {
  assert.deepEqual(evaluate({tenantDemandedRenewal:false}).status,["true","false","false","false"]);
  assert.deepEqual(evaluate({tenantDemandedRenewal:true}).status,["true","true","true","true"]);
  assert.deepEqual(evaluate({tenantDemandedRenewal:true,renewalUsedCount:1}).status,
    ["false","false","false","false"]);
});

test("separate observations preserve the exercise finding and flag the need to align dates", () => {
  const denied = evaluate({tenantDemandedRenewal:true, renewedByDemand:false});
  assert.deepEqual(denied.status,["true","true","false","false"]);
  assert.ok(denied.diagnostics.includes("HL-IC-ART6_3-CHECK-OBSERVATION-DATES"));
  for (const facts of [{tenantDemandedRenewal:false},{renewalUsedCount:1},{monthsBeforeExpiry:7}]) {
    assert.deepEqual(evaluate({...facts,renewedByDemand:true}).status.slice(2),["false","false"]);
  }
  const dates = {renewalDemandDate:"2026-01-01",leaseExpiryDate:"2026-12-31"};
  assert.deepEqual(evaluate({renewedByDemand:true},dates).status.slice(2),["false","false"]);
  assert.deepEqual(evaluate({renewedByDemand:true,renewalUsedCount:undefined,monthsBeforeExpiry:undefined})
    .status.slice(2),["true","true"]);
});
