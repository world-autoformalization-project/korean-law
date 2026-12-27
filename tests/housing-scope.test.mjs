import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const dwelling=value=>({kind:"assessment",value,basis:"주택임대차보호법 제2조",
  reason:value?"일부 업무 이용에도 불구하고 주된 거주 목적을 인정했다.":"목적물 전부가 업무용이고 주거 부분이 없다고 보았다."});
const shortUse=value=>({kind:"assessment",value,basis:"주택임대차보호법 제11조",
  reason:value?"특정 행사에 한정한 숙소 제공이라는 계약의 목적이 명백하다고 보았다.":"계약기간 외에는 일시 사용을 뒷받침할 사정이 없다고 보았다."});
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
    assert.ok(existing.out.inputDiagnostics.some(d=>d.kind==="redundant"&&d.id==="HL-IC-ART2-CHECK-LEASE-BASIS"));
  }
  expect(evaluate({existingHousingLease:false}),"false");
});

test("established civil lease status cannot cure non-residential or manifestly temporary use",()=>{
  const facts={existingHousingLease:true,housingUseDisputed:true};
  const use="HL-SLOT-2-RESIDENTIAL", temporary="HL-SLOT-11-TEMPORARY";
  expect(evaluate(facts,{[use]:dwelling(false)}),"false");
  expect(evaluate(facts,{[temporary]:shortUse(true)}),"false");
  expect(evaluate(facts,{[use]:dwelling(true),[temporary]:shortUse(false)}),"true");
  const disputed=facts;
  expect(evaluate(disputed,{[use]:"undecided"}),"unknown");
  expect(evaluate(disputed,{[use]:dwelling(true),[temporary]:shortUse(false)}),"true");
  expect(evaluate(disputed,{[use]:dwelling(true)}),"unknown");
  expect(evaluate(disputed,{[temporary]:shortUse(false)}),"unknown");
});

test("a grade of evidence cannot decide either statutory scope question",()=>{
  for(const key of ["HL-SLOT-2-RESIDENTIAL","HL-SLOT-11-TEMPORARY"]) {
    const req={timeline:{asOf:"2026-06-01"},facts:{existingHousingLease:true,housingUseDisputed:true},
      slotInputs:{[key]:{kind:"proved",std:"beyondReasonableDoubt"}}};
    const out=JSON.parse(execFileSync(exe,[],{input:JSON.stringify(req)+"\n",maxBuffer:8e6}));
    assert.equal(out.error,"wrong slot input kind: "+key);
  }
});

test("an assessment alone cannot select the hearing of tenancy scope",()=>{
  for (const facts of [{}, {housingUseDisputed:false}]) {
    const req={timeline:{asOf:"2026-06-01"},facts,
      slotInputs:{"HL-SLOT-11-TEMPORARY":shortUse(true)}};
    const out=JSON.parse(execFileSync(exe,[],{input:JSON.stringify(req)+"\n",maxBuffer:8e6}));
    assert.match(out.error,/requires explicit context: housingUseDisputed/);
  }
});
