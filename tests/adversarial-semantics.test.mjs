import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const timeline = { asOf: "2026-06-01" };
const proved = { kind: "proved", std: "highProbability" };
function evaluate(input) {
  const result = JSON.parse(execFileSync(kernel, [], {
    input: JSON.stringify(input) + "\n", encoding: "utf8"
  }));
  assert.equal(result.error, undefined);
  return result;
}
function judgment(out, name) {
  return out.judgments.find(j => j.key.op === "institution" && j.key.args[0] === name).pleadingClosure;
}

test("a caller cannot shift the Civil Code Art. 618 formation burden to an invented party", () => {
  const unproven = { kind: "unproven", std: "highProbability", burdenBearer: "bogus" };
  for (const key of ["agreedUseAndProfit", "agreedRentPayment"]) {
    const facts = { agreedUseAndProfit: true, agreedRentPayment: true, [key]: unproven };
    const out = evaluate({ timeline, facts });
    const formation = out.rules["RULE-CIVIL-618"];
    assert.equal(formation.epistemic, "unknown", key);
    assert.equal(formation.adjudicative, "false", key);
    assert.equal(formation.pleadingClosure, "false", key);
    assert.equal(judgment(out, "lease_formed"), "false", key);
  }
});

test("termination requires the notice power at receipt and the full three-month delay", () => {
  const facts = {
    renewedByDemand: false, tenantDemandedRenewal: false, tenantSentTerminationNotice: true,
    landlordNotifiedIn6To2Months: false, tenantNotifiedBefore2Months: false, rentPeriodsInArrearsAtExpiry: 0
  };
  for (const [receipt, asOf, expected] of [
    ["2026-01-01", "2026-06-01", "false"],
    ["2026-05-31", "2026-09-02", "false"],
    ["2026-06-01", "2026-09-01", "false"],
    ["2026-06-01", "2026-09-02", "true"]
  ]) {
    const events = { leaseExpiryDate: "2026-05-31", terminationNoticeReceiptDate: receipt };
    const out = evaluate({ facts, timeline: { asOf, events } });
    const notice = out.rules["RULE-HL-6_2-NOTICE"];
    assert.equal(notice.pleadingClosure, "true");
    assert.equal(notice.effect.kind, "power");
    assert.equal(notice.effect.action, "notify_lease_termination");
    assert.deepEqual(notice.conclusions, [{ op: "position", args: [notice.effect] }]);
    assert.equal(judgment(out, "implied_lease_renewal"), "true");
    assert.equal(judgment(out, "renewed_lease_terminated"), expected, receipt + " / " + asOf);
    assert.equal(out.rules["RULE-HL-6_2-1"].pleadingClosure, expected);
    const institution = name => ({ op: "institution", args: [name, ["tenant", "landlord", "house"]] });
    assert.deepEqual(out.rules["RULE-HL-6-1"].conclusions, [institution("implied_lease_renewal")]);
    assert.deepEqual(out.rules["RULE-HL-6_2-1"].conclusions,
      expected === "true" ? [institution("renewed_lease_terminated")] : []);
    for (const id of ["RULE-HL-6-1", "RULE-HL-6_2-1", "RULE-HL-6_3-4-DERIVED"]) {
      assert.equal(out.rules[id].effect, null, id);
      assert.ok(!out.judgments.some(j => j.key.op === "position" && j.paths.some(p => p.rule === id)), id);
    }
  }
});

test("a negative stipulation blocks both consumers of opposing power", () => {
  // well-founded-semantics.md gives a false stipulation priority over competing support.
  const key = { kind: "institutionalFact", predicateId: "opposing_power", args: ["tenant", "house"] };
  const facts = { hasOpposingPower: true, ownershipTransferred: true, hasFixedDate: true, auctionOrPublicSale: true };
  const out = evaluate({ timeline, facts, stipulatedJudgments: [{ key, value: "false" }] });
  assert.equal(judgment(out, "opposing_power"), "false");
  assert.equal(out.rules["RULE-HL-3-4"].pleadingClosure, "false");
  assert.equal(out.rules["RULE-HL-3_2-2"].pleadingClosure, "false");
});

test("Art. 6(3) breach prevents a coarse renewal flag from granting a term or termination", () => {
  const slotInputs = { "HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-6-1-PRIOR",reason:"이 사례에서 다음 평가를 채택함. 임차인으로서의 의무를 현저히 위반한 경우"},
    "HL-SLOT-6-3-MATERIAL-BREACH-FACTS": proved };
  for (const sent of [false, true]) {
    const facts = { renewedByImpliedRenewal: true, tenantSentTerminationNotice: sent, renewedByDemand: false };
    const events = sent ? { terminationNoticeReceiptDate: "2026-01-01" } : {};
    const out = evaluate({ timeline: { ...timeline, events }, facts, slotInputs });
    assert.equal(judgment(out, "implied_lease_renewal"), "false");
    for (const id of ["RULE-HL-6-2", "RULE-HL-6_2-NOTICE", "RULE-HL-6_2-1"]) {
      assert.equal(out.rules[id].pleadingClosure, "false", id);
    }
    assert.equal(judgment(out, "renewed_lease_terminated"), "false");
  }
});

test("an in-window renewal demand takes effect no earlier than the demand date", () => {
  const facts = { tenantDemandedRenewal: true, renewalUsedCount: 0, renewedByDemand: false, monthsBeforeExpiry: 3 };
  const events = { renewalDemandDate: "2026-08-01", leaseExpiryDate: "2026-10-01" };
  const result = asOf => evaluate({ timeline: { asOf, events }, facts }).rules["RULE-HL-6_3-1"];
  assert.equal(result("2026-07-31").pleadingClosure, "false");
  assert.equal(result("2026-08-01").pleadingClosure, "true");
});

test("Art. 4(1) permits asserting a shorter term only when a term was set", () => {
  const result = contractTermMonths => evaluate({
    timeline, facts: { contractTermMonths, tenantClaimsShorterTermValid: true }, procedure: "openRecord"
  }).rules["RULE-HL-4-1"];
  assert.equal(result(null).pleadingClosure, "true");
  assert.equal(result(12).pleadingClosure, "false");
  assert.equal(result(undefined).pleadingClosure, "unknown");
});

test("filing and prima facie proof cannot undo a negated Art. 3-3(1) prerequisite", () => {
  for (const key of ["leaseEnded", "depositUnreturned"]) {
    const facts = { leaseEnded: true, depositUnreturned: true, leaseholdRegApplicationFiled: true,
      causePrimaFacieShown: { kind: "proved", std: "primaFacie" }, [key]: false };
    const { rules } = evaluate({ timeline, facts });
    assert.equal(rules["RULE-HL-3_3-1-APPLY"].pleadingClosure, "false", key);
    assert.equal(rules["RULE-HL-3_3-1-ORDER"].pleadingClosure, "false", key);
  }
});

test("open-record uncertainty in Art. 6-3(5) liability withholds the paragraph 6 award", () => {
  const facts = { refusedUnderActualResidence: true, leasedToThirdPartyBefore2Years: true,
    damagesAgreedAtRefusal: false, monthlyConvertedRentWon: 100, thirdPartyMonthlyRentDiffWon: 10, actualDamagesWon: 0 };
  const out = evaluate({ timeline, facts, procedure: "openRecord" });
  assert.equal(judgment(out, "damages_liability"), "unknown");
  const remedy = out.rules["RULE-HL-6_3-6"];
  assert.equal(remedy.pleadingClosure, "unknown");
  assert.equal(remedy.effect, null);
  assert.deepEqual(remedy.computedValues, {});
});

test("a decree amount is guaranteed only if the parent Art. 8 claim survives exclusion", () => {
  // The closed roster fixes the competitors. Each claimant still needs an established right.
  const events = { earliestMortgageDate: "2025-01-01" };
  for (const [later, status, lo, hi] of [
    [false, "true", 10000, 10000], [true, "false", 0, 0], [undefined, "unknown", 0, 10000]
  ]) {
    const facts = { hasOpposingPowerBeforeAuctionReg: true, depositWon: 10000, region: "seoul",
      houseValueWon: 1000000, leaseholdRegistrationCompleted: true, subsequentToLeaseholdRegOrder: later };
    const request = { timeline: { ...timeline, events }, facts };
    const out = evaluate(request);
    assert.equal(out.rules["RULE-HL-8-1"].pleadingClosure, status);
    assert.equal(judgment(out, "super_priority_eligible"), status);
    const eligible = out.judgments.find(j => j.key.args[0] === "super_priority_eligible");
    assert.equal(eligible.paths.find(p => p.rule === "RULE-HL-8-1").supportTruth, status);
    const relations = [{ id: "A", scope: "home", ...request }];
    const distribution = evaluate({ relations, openWorld: false });
    assert.deepEqual(distribution.allocations, [{ id: "A", lo, hi }]);
    assert.equal(distribution.boundEffects.some(e => e.rule === "RULE-HL-DEC-10-11-2023"), status === "true");
  }
});

test("Art. 3(4) reports the guard change that retracts a provisional summary", () => {
  const facts = {hasOpposingPower:true, ownershipTransferred:true};
  const run = (extra, stipulatedJudgments = []) => {
    const out = evaluate({timeline, facts:{...facts,...extra}, stipulatedJudgments});
    const path = out.judgments.flatMap(j => j.paths).find(p => p.rule === "RULE-HL-3-4");
    return [out.rules[path.rule].epistemic, path.guardSelections.find(g => g.keys.includes("housingDelivered"))];
  };
  const [base, summary] = run({});
  assert.deepEqual([base, summary.branch, summary.present], ["true", "fallback", []]);
  const [next, detail] = run({housingDelivered:true});
  assert.deepEqual([next, detail.branch, detail.present], ["unknown", "detailed", ["housingDelivered"]]);
  const key = {kind:"institutionalFact", predicateId:"opposing_power", args:["tenant","house"]};
  const [agreed, explicit] = run({housingDelivered:true}, [{key,value:"true"}]);
  assert.deepEqual([agreed, explicit.branch, explicit.stipulations[0].args[0]], ["true", "detailed", "opposing_power"]);
});

test("opposability on either legal ground leaves the validity of the lease open", () => {
  const delivery = "RULE-HL-3-1", entry = "RULE-HL-3_3-5-ACQUIRE";
  const events = { housingDeliveryDate: "2026-05-30", residentRegistrationDate: "2026-05-31" };
  for (const [asOf, registered, expected] of [
    ["2026-05-31", false, "false"], ["2026-06-01", false, "true"],
    ["2026-05-31", true, "true"], ["2026-06-01", true, "true"]
  ]) {
    const out = evaluate({timeline: {asOf, events}, facts: {
      housingDelivered: true, residentRegistrationFiled: true,
      leaseholdRegistrationCompleted: registered, registrationNamesTenant: true,
      isPriorRegisteredTenant: false, subsequentToLeaseholdRegOrder: false
    }});
    assert.equal(judgment(out, "opposing_power"), expected);
    for (const id of [delivery, entry]) {
      const row = out.rules[id];
      const adopted = id === delivery ? asOf === "2026-06-01" : registered;
      assert.equal(row.pleadingClosure, String(adopted));
      assert.equal(row.validity, null);
      assert.ok(row.conclusions.every(c => c.op !== "validity"));
      if (adopted) {
        assert.ok(row.conclusions.some(c => c.op === "institution" && c.args[0] === "opposing_power"));
        assert.equal(row.effect.kind, "immunity");
      }
    }
    assert.ok(!out.judgments.some(j => j.key.op === "validity" && j.key.args[0] === "lease"));
  }
});
