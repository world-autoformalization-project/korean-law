import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const proved = {kind:"proved",std:"highProbability"};
const disproved = {...proved,kind:"disproved"};
const ready = {
  housingDelivered:true,residentRegistrationFiled:true,contractTermMonths:null,
  renewalUsedCount:0,tenantDemandedRenewal:true,monthsBeforeExpiry:3,
  maxRentPeriodsInArrearsByDemand:0,tenantSentTerminationNotice:false,
  hasOpposingPowerBeforeAuctionReg:true,subsequentToLeaseholdRegOrder:false,
  depositWon:1000,region:"seoul",houseValueWon:1000000
};
function evaluate(facts,slotInputs={},events={}) {
  const request = { timeline: { asOf:"2026-06-01", events:{
    housingDeliveryDate:"2025-01-01",residentRegistrationDate:"2025-01-01",
    earliestMortgageDate:"2025-01-01",...events
  }},facts:{...ready,...facts},slotInputs };
  const out=JSON.parse(execFileSync(exe,[],{input:JSON.stringify(request)+"\n",maxBuffer:8e6}));
  assert.equal(out.error,undefined);
  return {status:id=>out.rules["RULE-HL-"+id].pleadingClosure, out};
}

test("a refusal record cannot establish damages for a denied or pre-enactment demand",()=>{
  const facts={refusedUnderActualResidence:true,leasedToThirdPartyBefore2Years:true,
    damagesAgreedAtRefusal:false};
  const denied=evaluate({...facts,tenantDemandedRenewal:false});
  const before=evaluate(facts,{}, {renewalDemandDate:"2020-07-30",leaseExpiryDate:"2020-11-30"});
  for(const result of [denied,before]){
    assert.equal(result.status("6_3-5"),"false");
    assert.equal(result.status("6_3-6"),"false");
  }
});

const protections=["3-1","4-1","6_3-1-POWER","6_3-1","6_3-2","6_3-4","DEC-10-11-2023"];
function expect(result,value){
  for(const id of protections)assert.equal(result.status(id),value,id);
}

test("the housing API keeps its premise until evidence puts formation in issue",()=>{
  const legacy=evaluate({});
  expect(legacy,"true");
  assert.equal(legacy.status("2"),"unknown");
  const direct={agreedUseAndProfit:true,agreedRentPayment:true};
  const formed=evaluate(direct);
  expect(formed,"true");
  const path=formed.out.judgments.flatMap(j=>j.paths).find(p=>p.rule==="RULE-HL-2");
  assert.ok(path.premises.some(p=>p.key.args[0]==="lease_formed"));
  for(const key of Object.keys(direct)){
    const denied={...direct,[key]:false};
    expect(evaluate(denied),"false");
    expect(evaluate({...direct,[key]:undefined}),"unknown");
    const existing=evaluate({...denied,existingHousingLease:true});
    expect(existing,"true");
    assert.ok(existing.out.inputContradictions.includes("HL-IC-ART2-CHECK-LEASE-BASIS"));
  }
  expect(evaluate({existingHousingLease:false}),"false");
});

test("established civil lease status cannot cure non-residential or manifestly temporary use",()=>{
  const facts={existingHousingLease:true};
  const use="HL-SLOT-2-RESIDENTIAL", temporary="HL-SLOT-11-TEMPORARY";
  expect(evaluate(facts,{[use]:disproved}),"false");
  expect(evaluate(facts,{[temporary]:proved}),"false");
  expect(evaluate(facts,{[use]:proved,[temporary]:disproved}),"true");
  const disputed={...facts,housingUseDisputed:true};
  expect(evaluate(disputed,{[use]:"undecided"}),"unknown");
  expect(evaluate(disputed,{[use]:proved,[temporary]:disproved}),"true");
  expect(evaluate(disputed,{[use]:proved}),"unknown");
  expect(evaluate(disputed,{[temporary]:disproved}),"unknown");
});
