import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const evaluate = request => JSON.parse(execFileSync(kernel, {
  input: JSON.stringify(request) + "\n", encoding: "utf8"
}));
const implied = "RULE-HL-6_2-1";
const demand = "RULE-HL-6_3-4-DERIVED";
const downstream = ["RULE-HL-4-2", "RULE-HL-3_3-1-APPLY", "RULE-HL-3_3-1-ORDER"];
const request = (asOf, facts = {}, events = {}) => ({
  timeline: { asOf, events: { terminationNoticeReceiptDate: "2026-01-31", ...events } },
  facts: { tenantSentTerminationNotice: true, renewedByImpliedRenewal: true, renewedByDemand: false,
    depositUnreturned: true, leaseholdRegApplicationFiled: true,
    causePrimaFacieShown: { kind: "proved", std: "primaFacie" }, ...facts }
});
function transition(out, rule) {
  assert.equal(out.error, undefined);
  return out.transitions.find(t => t.rule === rule);
}

for (const [id, facts, producer] of [
  [implied, {}, "RULE-HL-6_2-NOTICE"],
  [demand, { renewedByDemand: true, renewedByImpliedRenewal: false }, "RULE-HL-6_3-4"]
]) {
  test(id + " supports downstream judgments only after the delay", () => {
    for (const [asOf, effective] of [["2026-04-30", "false"], ["2026-05-01", "true"]]) {
      const out = evaluate(request(asOf, facts));
      const t = transition(out, id);
      assert.equal(t.spec.power, producer);
      assert.deepEqual([t.power, t.exercise, t.valid, t.lawful], ["true", "true", "true", "unknown"]);
      assert.equal(t.scheduledFrom, "2026-05-01");
      assert.equal(t.effective, effective);
      assert.equal(t.state, effective === "true" ? "true" : "unknown");
      for (const rule of downstream) assert.equal(out.rules[rule].pleadingClosure, t.state, rule);
    }
  });
}
test("an earlier receipt cannot borrow a power acquired later", () => {
  const facts = { landlordNotifiedIn6To2Months: false, tenantNotifiedBefore2Months: false,
    tenantDemandedRenewal: false, rentPeriodsInArrearsAtExpiry: 0 };
  const out = evaluate(request("2026-09-01", facts, { leaseExpiryDate: "2026-02-01" }));
  assert.equal(out.rules["RULE-HL-6_2-NOTICE"].pleadingClosure, "true");
  const t = transition(out, implied);
  assert.deepEqual([t.power, t.exercise, t.valid, t.effective], ["false", "true", "false", "false"]);
  const beforeEnactment = evaluate(request("2026-09-01", { renewedByDemand: true },
    { terminationNoticeReceiptDate: "2019-02-01" }));
  assert.equal(beforeEnactment.error, undefined);
  assert.ok(!beforeEnactment.rules[demand]);
});
test("power alone and an independently established end of lease stay distinct", () => {
  const out = evaluate(request("2026-05-01", { tenantSentTerminationNotice: false, leaseEnded: true }));
  const t = transition(out, implied);
  assert.deepEqual([t.power, t.exercise, t.valid, t.effective, t.state], ["true", "false", "false", "false", "true"]);
  assert.equal(out.rules[downstream[0]].pleadingClosure, "true");
  const missing = evaluate(request("2026-05-01", {}, { terminationNoticeReceiptDate: undefined }));
  assert.equal(transition(missing, implied).valid, "unknown");
  assert.equal(missing.rules[downstream[0]].pleadingClosure, "unknown");
});
test("a denied end conflicts only with an established transition, including in a distribution", () => {
  const row = request("2026-05-01", { leaseEnded: false });
  assert.match(evaluate(row).error, /contradicts established transition/);
  assert.match(evaluate({ relations: [{ id: "A", scope: "house", ...row }] }).error, /contradicts established transition/);
  const early = evaluate(request("2026-04-30", { leaseEnded: false }));
  assert.equal(early.rules[downstream[0]].pleadingClosure, "false");
});
test("termination remains local even for a shared property and identical role bindings", () => {
  const relations = ["A", "B"].map(id => ({
    id, scope: "home", roleBindings: { tenant: "T", landlord: "L" },
    ...request("2026-05-01", { tenantSentTerminationNotice: id === "A", houseValueWon: 1000 })
  }));
  const out = evaluate({ relations, openWorld: false });
  assert.equal(out.error, undefined);
  for (const rule of downstream) {
    assert.deepEqual(out.boundEffects.filter(e => e.rule === rule).map(e => e.relation), ["A"], rule);
  }
});

test("an adapted notice uses the grant available on receipt", () => {
  for (const [date,power] of [["2026-04-01","false"],["2026-01-31","true"],["2026-01-30","true"]]) {
    const out = evaluate(request("2026-09-01",
      { renewedByDemand:true, renewedByImpliedRenewal:false },
      { renewalDemandDate:date, leaseExpiryDate:"2026-08-31" }));
    assert.equal(out.rules["RULE-HL-6_3-4"].pleadingClosure,"true");
    const act = transition(out,demand);
    assert.deepEqual([act.power,act.valid,act.effective],[power,power,power]);
    assert.equal(out.rules["RULE-HL-4-2"].pleadingClosure,power === "true" ? "true" : "unknown");
  }
});
