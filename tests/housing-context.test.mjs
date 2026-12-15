import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { test } from "node:test";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const proved = {kind:"proved",std:"highProbability"};
const disproved = {...proved,kind:"disproved"};
const increase = "HL-SLOT-7-1-INCREASE-FACTS";
const reduction = "HL-SLOT-7-1-REDUCTION-FACTS";
const price = {monthsSinceLastIncrease:13,requestedIncreaseRatioPct:2,
  localOrdinanceCapBps:null,requestingRentReduction:true};

function evaluate(facts, slotInputs = {}, mode = "strict") {
  const input = JSON.stringify({timeline:{asOf:"2026-06-01"},facts,slotInputs}) + "\n";
  const result = JSON.parse(execFileSync(cli,["eval","--mode",mode],{input,encoding:"utf8"}));
  assert.equal(result.error,undefined);
  const rule = id => result.rules["RULE-HL-"+id];
  const path = id => result.judgments.flatMap(j=>j.paths).find(p=>p.rule==="RULE-HL-"+id);
  const status = (...ids) => ids.map(id=>rule(id).pleadingClosure);
  return {rule,path,status,review:result.interpretation};
}

test("a registration on the same property cannot grant the prior tenant's rights to a later one", () => {
  const facts = {housingDelivered:false,ownershipTransferred:true,leaseholdRegistrationCompleted:true};
  for (const prior of [false,true]) {
    const route = prior ? "3_3-5-PRESERVE" : "3_3-5-ACQUIRE";
    const record = {...facts,isPriorRegisteredTenant:prior,subsequentToLeaseholdRegOrder:false};
    assert.deepEqual(evaluate(record).status(route,"3-4"),["unknown","unknown"]);
    for (const registrationNamesTenant of [true,false]) {
      const named = {...record,registrationNamesTenant};
      const expected = registrationNamesTenant ? "true" : "false";
      assert.deepEqual(evaluate(named).status(route,"3-4"),[expected,expected]);
      const later = evaluate({...named,subsequentToLeaseholdRegOrder:true});
      assert.deepEqual(later.status(route,"3-4","3_3-6"),["false","false","true"]);
    }
  }
});

test("expiry arrears and the earlier maximum are separate observations in rent units", () => {
  const facts = {tenantDemandedRenewal:true,renewedByDemand:false,renewalUsedCount:0,monthsBeforeExpiry:3,
    landlordNotifiedIn6To2Months:false,tenantNotifiedBefore2Months:false};
  const run = more => evaluate({...facts,...more}).status("6_3-1","6-1");
  assert.deepEqual(run({maxRentPeriodsInArrearsByDemand:2,rentPeriodsInArrearsAtExpiry:0}),
    ["false","true"]);
  const partial = evaluate({...facts,maxRentPeriodsInArrearsByDemand:2}).rule("6-1");
  assert.equal(partial.adjudicative,"unknown");
  assert.equal(partial.pleadingClosure,"true");
  assert.deepEqual(run({maxRentPeriodsInArrearsByDemand:1,rentPeriodsInArrearsAtExpiry:2}),
    ["true","false"]);
  const expiryOnly = evaluate({...facts,rentPeriodsInArrearsAtExpiry:0}).rule("6_3-1");
  assert.equal(expiryOnly.epistemic,"unknown");
});

test("directional assessments do not supply each other or share a bearer", () => {
  for (const [key,id,bearer,other] of [[increase,"7-1","landlord","7-1-REDUCE"],
    [reduction,"7-1-REDUCE","tenant","7-1"]]) {
    assert.deepEqual(evaluate(price,{[key]:proved}).status(id,other),["unknown","unknown"]);
    assert.deepEqual(evaluate(price,{[key]:proved,[key.replace(/-FACTS$/,"-ASSESSMENT")]:{kind:"assessment",value:true,basis:"주택임대차보호법 제7조",reason:"해당 방향의 조정 필요를 인정함"}}).status(id,other),["true","unknown"]);
    const failed = evaluate(price,{[key]:{...proved,kind:"unproven",burdenBearer:"outsider"}});
    assert.equal(failed.rule(id).epistemic,"unknown");
    assert.deepEqual(failed.status(id,other),["false","unknown"]);
    const ref = failed.path(id).evidenceReferences.find(e=>e.reference.key===key).reference;
    assert.equal(ref.riskFallsOn,bearer);
  }
});

test("exploration abstains on mixed signs and only nominates the matching direction", () => {
  for (const [a,b,expected] of [[3,0,[increase]],[-1,-5,[reduction]],
    [0,0,[]],[9,-1,[]],[-3,7,[]]]) {
    const signals = {...price,cpiOrTaxChangePct:a,marketRentDivergencePct:b};
    const out = evaluate(signals,{},"exploratory");
    assert.deepEqual(out.review.applied,expected);
    assert.deepEqual(out.status("7-1","7-1-REDUCE"),
      ["unknown","unknown"]);
    assert.deepEqual(evaluate(signals).status("7-1","7-1-REDUCE"),["unknown","unknown"]);
  }
});

test("each refusal ground is evaluated for the landlord in its own context", () => {
  const facts = {tenantDemandedRenewal:true,renewalUsedCount:0,monthsBeforeExpiry:3,
    maxRentPeriodsInArrearsByDemand:1};
  const id = "6_3-1";
  const refs = evaluate(facts).path(id).evidenceReferences
    .filter(e=>e.reference.kind==="slot").map(e=>e.reference.key);
  assert.equal(new Set(refs).size,8);
  for (const key of refs) {
    const inputs = {[key]:proved};
    if (key.endsWith("-FACTS")) {
      assert.equal(evaluate(facts,inputs).rule(id).pleadingClosure,"unknown",key);
      inputs[key.replace(/-FACTS$/,"-ASSESSMENT")] = {
        kind:"assessment",value:true,basis:"주택임대차보호법 제6조의3 제1항",
        reason:"이 사례에서는 해당 사실이 그 호의 거절 기준에 해당한다고 가정한다."
      };
    }
    const out = evaluate(facts,inputs);
    assert.equal(out.rule(id).pleadingClosure,"false",key);
    const ref = out.path(id).evidenceReferences.find(e=>e.reference.key===key);
    assert.equal(ref.negative,true);
    assert.equal(ref.reference.party,"landlord");
  }
});

test("Art. 10 separates a legal conflict from the actual disadvantage", () => {
  const contrary = "HL-SLOT-10-CONTRARY";
  const unfavorable = "HL-SLOT-10-UNFAVORABLE-FACTS";
  const conflict = {"kind":"assessment","value":true,"basis":"주택임대차보호법 제4조 제1항","reason":"임차인의 주장과 무관하게 임대인이 2년 미만의 기간을 강제하는 약정"};
  const compatible = {...conflict,value:false, reason:"임차인이 단기 유효를 주장할 수 있도록 하는 약정"};
  assert.deepEqual(evaluate({},{[contrary]:conflict}).status("10"),["unknown"]);
  assert.deepEqual(evaluate({},{[unfavorable]:proved}).status("10"),["unknown"]);
  assert.deepEqual(evaluate({},{[contrary]:compatible,[unfavorable]:proved}).status("10"),["false"]);
  assert.deepEqual(evaluate({},{[contrary]:conflict,[unfavorable]:disproved}).status("10"),["false"]);
  assert.deepEqual(evaluate({},{[contrary]:conflict,[unfavorable]:proved,"HL-SLOT-10-UNFAVORABLE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-10",reason:"이 사례에서 다음 평가를 채택함. 해당 약정이 임차인에게 불리함"},}).status("10"),["true"]);
  for (const slotInputs of [{[contrary]:proved},{[contrary]:{...conflict,basis:""}},{[unfavorable]:conflict}]) {
    const input=JSON.stringify({timeline:{asOf:"2026-06-01"},facts:{},slotInputs})+"\n";
    const out=JSON.parse(execFileSync(cli,["eval"],{input,encoding:"utf8"}));
    assert.ok(out.error);
  }
});

test("a retired housing assertion cannot silently change its meaning", () => {
  const binary = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
  const keys = ["overdueRentMonths","fraudulentLease","agreedCompensation","unauthorizedSublease","grossNegligenceDamage","housingDestroyed","demolitionOrReconstruction","clauseViolatesHousingLeaseAct","clauseUnfavorableToTenant"];
  const input = keys.map(k => JSON.stringify({timeline:{asOf:"2026-05-01"},facts:{[k]:false}})).join("\n")+"\n";
  execFileSync(binary, [], {input,encoding:"utf8"}).trim().split("\n").forEach((row,i) => {
    assert.ok(JSON.parse(row).error.includes("retired fact: " + keys[i]));
  });
});
