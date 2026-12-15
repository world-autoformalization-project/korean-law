import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const cleared = {
  "HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS":{kind:"disproved",std:"highProbability"},
};

const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
function evaluate(facts, asOf, events, options = {}) {
  const input = JSON.stringify({ facts, timeline: { asOf, events }, ...options }) + "\n";
  const result = JSON.parse(execFileSync(kernel, [], { input, encoding: "utf8" }));
  assert.equal(result.error, undefined);
  return result;
}

test("opposability starts on Saturday even if the filing came after delivery", () => {
  const facts = { housingDelivered: true, residentRegistrationFiled: true,
    leaseholdRegistrationCompleted: false, ownershipTransferred: true,
    hasOpposingPower: true, hasFixedDate: true, auctionOrPublicSale: true };
  const events = { housingDeliveryDate: "2025-02-26", residentRegistrationDate: "2025-02-28" };
  for (const [date, expected] of [["2025-02-28", "false"], ["2025-03-01", "true"]]) {
    const { rules } = evaluate(facts, date, events);
    for (const id of ["RULE-HL-3-1", "RULE-HL-3-4", "RULE-HL-3_2-2"]) {
      assert.equal(rules[id].pleadingClosure, expected, id + " " + date);
    }
  }
});

test("three calendar months include the last day before termination defeats the term", () => {
  const facts = { renewedByImpliedRenewal: true, renewedByDemand: false, tenantSentTerminationNotice: true };
  for (const [receipt, last, first] of [
    ["2023-11-30", "2024-02-29", "2024-03-01"],
    ["2024-11-30", "2025-02-28", "2025-03-01"],
    ["2024-03-15", "2024-06-15", "2024-06-16"]
  ]) {
    const events = { terminationNoticeReceiptDate: receipt };
    const before = evaluate(facts, last, events).rules;
    const after = evaluate(facts, first, events).rules;
    assert.equal(before["RULE-HL-6_2-1"].pleadingClosure, "false");
    assert.equal(before["RULE-HL-6-2"].pleadingClosure, "true");
    assert.equal(after["RULE-HL-6_2-1"].pleadingClosure, "true");
    assert.deepEqual(after["RULE-HL-6-2"].defeatedBy, ["RULE-HL-6_2-1"]);
    assert.equal(after["RULE-HL-6-2"].normValid, "true");
  }
});

test("the Sunday renewal deadline does not roll forward to Monday", () => {
  const facts = { tenantDemandedRenewal: true, renewalUsedCount: 0, maxRentPeriodsInArrearsByDemand: 0,
    renewedByDemand: false, monthsBeforeExpiry: 3 };
  for (const [renewalDemandDate, expected] of [["2024-06-30", "true"], ["2024-07-01", "false"]]) {
    const { rules } = evaluate(facts, "2024-07-02", { renewalDemandDate, leaseExpiryDate: "2024-08-31", leaseAgreementOrRenewalDate:"2022-08-31" });
    assert.equal(rules["RULE-HL-6_3-1"].pleadingClosure, expected);
  }
});

test("unproven refusal grounds remain individually decisive until one is proved", () => {
  const sensitivity = "RULE-HL-6_3-1";
  const residence = "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE";
  const reason = "HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS";
  const unproven = { kind: "unproven", std: "highProbability", burdenBearer: "landlord" };
  const run = evidence => evaluate({
    tenantDemandedRenewal: true, renewalUsedCount: 0, maxRentPeriodsInArrearsByDemand: 0, renewedByDemand: false
  }, "2026-04-01", { leaseExpiryDate: "2026-08-31", renewalDemandDate: "2026-04-01" },
  { sensitivity, slotInputs: { ...cleared,
    "HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-6_3-1-POWER",reason:"이 사례에서 다음 평가를 채택함. 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유"},
    [residence]: evidence, [reason]: unproven } });
  const open = run(unproven);
  assert.equal(open.rules[sensitivity].pleadingClosure, "true");
  assert.deepEqual(open.sensitivity.critical.sort(), [residence,reason]);
  const closed = run({ kind: "proved", std: "highProbability" });
  assert.equal(closed.rules[sensitivity].pleadingClosure, "false");
  assert.deepEqual(closed.sensitivity.critical, []);
});
