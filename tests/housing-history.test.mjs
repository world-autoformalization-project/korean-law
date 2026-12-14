import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
function review(renewalDemandDate, leaseExpiryDate, leaseAgreementOrRenewalDate, facts = {}, asOf = "2026-12-01") {
  const request = {
    timeline: { asOf, events: { renewalDemandDate, leaseExpiryDate, leaseAgreementOrRenewalDate } },
    facts: { tenantDemandedRenewal: true, renewalUsedCount: 0, tenantSentTerminationNotice: false,
      maxRentPeriodsInArrearsByDemand: 0, ...facts }
  };
  const result = JSON.parse(execFileSync(exe, [], { input: JSON.stringify(request) + "\n", maxBuffer: 8e6 }));
  assert.equal(result.error, undefined);
  return id => result.rules["RULE-HL-" + id]?.pleadingClosure;
}

test("a demand before enactment is not revived by a later query", () => {
  const before = review("2020-07-30", "2020-11-30", undefined, {renewedByDemand:true});
  assert.equal(before("6_3-1"), undefined);
  assert.equal(before("6_3-4"), "false");
  assert.equal(review("2020-07-31","2020-11-30")("6_3-1"),"true");
});

test("the last month follows the current term, not a later query date", () => {
  for (const asOf of ["2020-11-16","2026-12-01"]) {
    assert.equal(review("2020-11-15","2020-12-31",undefined,{},asOf)("6_3-1"),"true");
  }
  const run = date => review("2021-11-15","2021-12-31",date);
  assert.equal(run("2020-12-09")("6_3-1"),"true");
  assert.equal(run("2020-12-10")("6_3-1"),"false");
  assert.equal(run(undefined)("6_3-1"),"unknown");
  assert.equal(review("2021-12-01","2021-12-31","2020-12-09")("6_3-1"),"false");
  assert.equal(review("2021-11-30","2021-12-31","2020-12-09")("6_3-1"),"true");
});

test("both pre-enactment acts are needed to exclude an ongoing lease", () => {
  for (const [thirdPartyLeaseBefore17470,expected] of [[true,"false"],[false,"true"],[undefined,"unknown"]]) {
    const result = review("2020-08-15","2020-11-30","2019-11-30",
      {landlordRefusedBefore17470:true,thirdPartyLeaseBefore17470});
    assert.equal(result("ADD-17470-2-1"),expected);
    assert.equal(result("6_3-1"),expected);
  }
});

test("prior tacit renewal uses the earlier pair of notice observations", () => {
  const facts = {tenantDemandedRenewal:false,landlordNotifiedIn6To1Months:false,
    tenantNotifiedBefore1Month:false,rentPeriodsInArrearsAtExpiry:0};
  const result = review(undefined,"2021-12-31","2020-12-09",facts);
  assert.equal(result("6-1-PRIOR"),"true");
  assert.equal(result("6-1"),undefined);
  assert.equal(result("6-2"),"true");
  const notified = review(undefined,"2021-12-31","2020-12-09",{...facts, tenantNotifiedBefore1Month:true});
  assert.equal(notified("6-1-PRIOR"),"false");
});
