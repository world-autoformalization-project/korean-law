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
});
test("the current referral cannot establish authority at a pre-enactment receipt", () => {
  for (const impliedRenewal of [false,true]) {
    const out = evaluate(request("2026-09-01", {
      renewedByDemand: true, renewedByImpliedRenewal: impliedRenewal
    }, { terminationNoticeReceiptDate: "2019-02-01" }));
    const t = transition(out, demand);
    assert.equal(out.rules[demand].anchorDefaulted, false);
    assert.equal(out.rules[demand].pleadingClosure, "unknown");
    assert.deepEqual([t.power, t.exercise, t.valid, t.effective],
      ["unknown", "unknown", "unknown", "unknown"]);
    // The same state can have an independent ground in the older provision.
    assert.equal(t.state, impliedRenewal ? "true" : "unknown");
  }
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
      { renewalDemandDate:date, leaseExpiryDate:"2026-07-30" }));
    assert.equal(out.rules["RULE-HL-6_3-4"].pleadingClosure,"true");
    const act = transition(out,demand);
    assert.deepEqual([act.power,act.valid,act.effective],[power,power,power]);
    assert.equal(out.rules["RULE-HL-4-2"].pleadingClosure,power === "true" ? "true" : "unknown");
  }
});

test("a grounded state keeps its ordered participants without changing either statutory grant", () => {
  const grounded = (tenant, landlord, house, adapted, asOf = "2026-05-01") => ({
    ...request(asOf, {renewedByDemand:adapted,renewedByImpliedRenewal:!adapted}),
    grounding: {profile:"lease", scope:"case/T", bindings:[
      {role:"house",kind:"asset",id:house}, {role:"landlord",kind:"party",id:landlord},
      {role:"tenant",kind:"party",id:tenant}]}
  });
  for (const [exe,args] of [[kernel,[]],["rust/target/debug/lexctl"+(process.platform==="win32"?".exe":""),["eval"]]]) {
    const assess = row => JSON.parse(execFileSync(exe,args,{input:JSON.stringify(row)+"\n",encoding:"utf8"}));
    for (const adapted of [true,false]) {
      const id=adapted?demand:implied;
      const before=transition(assess(grounded("T","L","H",adapted,"2026-04-30")),id);
      assert.equal(before.effective,"false");
      const current=assess(grounded("T","L","H",adapted));
      const record=transition(current,id);
      assert.deepEqual(record.stateIdentity,{actor:"T",recipient:"L",objectId:"H"});
      assert.equal(record.spec.actor,"tenant");
      assert.equal(record.spec.recipient,"landlord");
      assert.equal(record.spec.objectId,"house");
      assert.equal(record.spec.power,adapted?"RULE-HL-6_3-4":"RULE-HL-6_2-NOTICE");
      assert.deepEqual([record.power,record.effective,record.state],["true","true","true"]);
      assert.ok(current.transitions.every(x=>x.stateIdentity.recipient==="L" && x.state==="true"));
      assert.equal(current.rules["RULE-HL-4-2"].pleadingClosure,"true");
      for (const [a,b,h] of [["L","T","H"],["T","other","H"],["T","L","other"]]) {
        const other=transition(assess(grounded(a,b,h,adapted)),id);
        assert.notDeepEqual(record.result,other.result);
        assert.deepEqual(other.stateIdentity,{actor:a,recipient:b,objectId:h});
      }
    }
    const plain=transition(assess(request("2026-05-01")),implied);
    assert.deepEqual(plain.stateIdentity,{actor:"tenant",recipient:"landlord",objectId:"house"});
  }
});

test("invalid observations cannot change an earlier grant or a restricted transition", () => {
  const events = {terminationNoticeReceiptDate:"2019-01-31"};
  for (const asOf of ["2019-08-01","2026-08-01"]) {
    const bad = request(asOf,{landlordNotifiedIn6To1Months:7},events);
    assert.match(evaluate(bad).error,/expected boolean evidence: landlordNotifiedIn6To1Months/);
  }
  const slice = {...request("2026-08-01",{leaseEnded:4}),ruleIds:["RULE-HL-6_2-NOTICE",implied]};
  const out = JSON.parse(execFileSync(kernel,["--fixture"],{
    input:JSON.stringify(slice)+"\n",encoding:"utf8"
  }));
  assert.match(out.error,/expected boolean evidence: leaseEnded/);
});

test("the report of a failed proof is checked on the original and replayed exercise", () => {
  const events = {terminationNoticeReceiptDate:"2019-01-31"};
  for (const asOf of ["2019-08-01","2026-08-01"]) {
    const report = {kind:"unproven",std:"highProbability",burdenBearer:"intruder"};
    const bad = request(asOf,{landlordNotifiedIn6To1Months:report},events);
    assert.match(evaluate(bad).error,/unknown burden bearer: landlordNotifiedIn6To1Months/);
    const good = {...report,burdenBearer:"$opponent"};
    assert.equal(evaluate(request(asOf,{landlordNotifiedIn6To1Months:good},events)).error,undefined);
  }
});
