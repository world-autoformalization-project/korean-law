import { test } from "node:test";
import { checkPaths } from "./check-judgment-paths.mjs";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync } from "node:fs";

const cleared = {
  "HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS":{kind:"disproved",std:"highProbability"},
  "HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS":{kind:"disproved",std:"highProbability"},
};

const ext = process.platform==="win32"?".exe":"";
const kernel="lean/.lake/build/bin/lexkernel"+ext;
const ctl="rust/target/debug/lexctl"+ext;
const batch=(cmd,args,requests)=>execFileSync(cmd,args,{
  input:requests.map(x=>JSON.stringify(x)).join("\n")+"\n",encoding:"utf8",maxBuffer:32*1024*1024
}).trim().split(/\r?\n/).map(s=>JSON.parse(s));
const evaluate=req=>batch(kernel,[],[req])[0];
const request=(facts={},events={},asOf="2026-06-01")=>({facts,timeline:{asOf,events}});
const judgment=(out,name)=>out.judgments.find(x=>x.key.op==="institution"&&x.key.args[0]===name);

const vectors=readdirSync("tests/vectors").flatMap(f=>JSON.parse(readFileSync("tests/vectors/"+f)));
// Each full-record response grows with the registry. Bound each invocation
// independently so adding a statute does not overflow a single fixture run.
const actual=[];
const batchSize=16;
for(let offset=0;offset<vectors.length;offset+=batchSize) {
  const chunk=vectors.slice(offset,offset+batchSize);
  const rows=batch(kernel,["--fixture"],chunk.map(v=>v.request));
  assert.equal(rows.length,chunk.length,"fixture response count at "+offset);
  actual.push(...rows);
}
test("preserved fixtures and unique identities",()=>{
  assert.ok(vectors.filter(v=>v.ruleId).length>=31);
  assert.ok(vectors.filter(v=>!v.ruleId).length>=5);
  assert.equal(new Set(vectors.map(v=>v.vectorId)).size,vectors.length);
  assert.equal(actual.length,vectors.length);
});
vectors.forEach(({vectorId,expected,ruleId},i)=>test(vectorId,()=>{
  const out=actual[i];
  assert.equal(out.error,undefined);
  const throughNorm=checkPaths(vectorId,out);
  if(vectorId==="AL_8_CURE") assert.ok(throughNorm>0,"the referral requires an explicit norm path");
  if (ruleId) {
    const r=out.rules[ruleId];
    assert.equal(r.epistemic,expected.epistemicTruth);
    assert.equal(r.adjudicative,expected.adjudicativeTruth);
    assert.equal(r.pleadingClosure==="true",expected.burdenResolvedActive);
  } else {
    for (const [layer,values] of Object.entries(expected)) {
      for (const [id,value] of Object.entries(values.rules)) assert.equal(out.rules[id][layer],value,id);
      for (const [id,value] of Object.entries(values.judgments)) {
        const [,name,args]=id.match(/^institutionalFact:([^(]+)\((.*)\)$/);
        const match=out.judgments.filter(x=>x.key.op==="institution"&&x.key.args[0]===name&&JSON.stringify(x.key.args[1])===JSON.stringify(args.split(",")));
        assert.equal(match.length,1,id);
        assert.equal(match[0][layer],value,id);
      }
    }
  }
}));

const deposit=(depositWon=100000000,region="seoul",earliestMortgageDate="2024-03-01",houseValueWon=400000000)=>
  request({depositWon,region,houseValueWon,hasOpposingPowerBeforeAuctionReg:true,subsequentToLeaseholdRegOrder:false,withinDecreeSmallTenantThreshold:true},{earliestMortgageDate});
for (const [region,oldLimit,oldCap,limit,cap] of [
  ["seoul",150,50,165,55],["metroOvercrowded",130,43,145,48],["metroCityEtc",70,23,85,28],["other",60,20,75,25]
]) for (const [date,year,threshold,protectedCap] of [["2023-02-20",2021,oldLimit,oldCap],["2023-02-21",2023,limit,cap]]) {
  test(region+" "+date+" exact cap and 1 won excess",()=>{
    const [ok,over]=batch(kernel,[],[0,1].map(x=>deposit(threshold*1e6+x,region,date)));
    const id="RULE-HL-DEC-10-11-"+year;
    assert.equal(ok.rules[id].computedValues.protectedAmountWon.value,protectedCap*1e6);
    assert.equal(over.rules[id].pleadingClosure,"false");
    assert.equal(over.rules["RULE-HL-8-1"].pleadingClosure,"false");
    assert.equal(judgment(over,"super_priority_eligible").pleadingClosure,"false");
  });
}
test("half-open version boundary and odd won rounding",()=>{
  const rule="RULE-HL-DEC-10-11-2021";
  assert.ok(!evaluate(deposit(1,"seoul","2021-05-10")).rules[rule]);
  assert.equal(evaluate(deposit(500,"seoul","2021-05-11",501)).rules[rule].computedValues.protectedAmountWon.value,250);
});
test("shared scope, excluded claimant, open roster and invalid groups",()=>{
  const relations=["A","B","C","D"].map(id=>({id,roleBindings:{tenant:id,auctionCourt:"court"},scope:id==="C"?"2":"1",...deposit(id==="D"?170000000:55000000,"seoul","2024-01-01",110000000)}));
  const closed=evaluate({relations,openWorld:false});
  assert.deepEqual(closed.conflicts,[]);
  assert.equal(closed.boundEffects.find(e=>e.relation==="A"&&e.rule==="RULE-HL-8-1").effect.actor,"A");
  assert.deepEqual(closed.allocations.map(v=>[v.lo,v.hi]),[[27500000,27500000],[27500000,27500000],[55000000,55000000],[0,0]]);
  assert.equal(evaluate({relations}).allocations[0].lo,0);
  assert.match(evaluate({relations:[relations[0],relations[0]]}).error,/duplicate/);
  relations[0].facts.houseValueWon=3000;
  assert.match(evaluate({relations}).error,/inconsistent/);
});
const rentSlot="HL-SLOT-7-1-INCREASE-FACTS";
const proved={kind:"proved",std:"highProbability"};
const rent=(currentRentWon,requestedRentWon,localOrdinanceCapBps)=>({...request({currentRentWon,requestedRentWon,monthsSinceLastIncrease:12,requestedIncreaseRatioPct:1,localOrdinanceCapBps}),slotInputs:{"HL-SLOT-7-1-INCREASE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-7-1",reason:"이 사례에서 다음 평가를 채택함. 부담의 증감이나 경제사정의 변동으로 약정 차임·보증금이 지나치게 낮아 증액이 필요함"},
    [rentSlot]:proved}});
for (const [base,delta,rate] of [[100000019,5000000,null],[19,0,null],[20,1,null],[1000,30,300],[1000,50,900]]) {
  test("rent cap "+base+" / "+rate,()=>{
    const id="RULE-HL-7-1";
    const out=evaluate(rent(base,base+delta,rate)).rules[id];
    assert.equal(out.computedValues.maxRentIncreaseWon.value,delta);
    assert.equal(evaluate(rent(base,base+delta+1,rate)).rules[id].epistemic,"false");
  });
}
test("zero ordinance cap binds both amount and percentage routes", () => {
  const amount = rent(1000,1000,0);
  const excess = rent(1000,1001,0);
  excess.facts.requestedIncreaseRatioPct = 0;
  const percent = rate => ({...amount, facts: {monthsSinceLastIncrease:12,
    requestedIncreaseRatioPct: rate, localOrdinanceCapBps:0}});
  for (const [exe,args] of [[kernel,[]],[ctl,["eval"]]]) {
    const outcomes = batch(exe,args,[amount,excess,percent(0),percent(1),
      rent(1000,1001,null),rent(1000,1001,undefined)]);
    const results = outcomes.map(x => x.rules["RULE-HL-7-1"]);
    assert.equal(results[0].computedValues.maxRentIncreaseWon.value,0);
    assert.equal(results[0].computedValues.maxRentAfterIncreaseWon.value,1000);
    for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
      assert.deepEqual(results.map(r => r[layer]),["true","false","true","false","true","unknown"]);
    }
  }
});
test("omitted ordinance and explicit absence differ",()=>{
  const id="RULE-HL-7-1";
  assert.equal(evaluate(rent(100,105)).rules[id].epistemic,"unknown");
  assert.equal(evaluate(rent(100,106)).rules[id].epistemic,"false");
  const term=v=>evaluate(request({contractTermMonths:v,tenantClaimsShorterTermValid:false})).rules["RULE-HL-4-1"].epistemic;
  assert.equal(term(null),"true");
  assert.equal(term(undefined),"unknown");
  assert.equal(term(24),"false");
});
test("actual loss, difference, minimum and agreed damages",()=>{
  for (const [diff,loss,agreed,expected] of [[10,10,false,300],[100,400,false,2400],[-50,400,false,400],[100,400,true,undefined],[100,400,undefined,undefined]]) {
    const out=evaluate(request({refusedUnderActualResidence:true,leasedToThirdPartyBefore2Years:true,monthlyConvertedRentWon:100,thirdPartyMonthlyRentDiffWon:diff,actualDamagesWon:loss,damagesAgreedAtRefusal:agreed}));
    assert.equal(out.rules["RULE-HL-6_3-5"].pleadingClosure,"true");
    assert.equal(out.rules["RULE-HL-6_3-6"].computedValues.statutoryDamagesWon?.value,expected);
  }
});
test("termination power, delayed effect and mutatis clause replacement",()=>{
  for (const [renewal,id] of [["renewedByDemand","RULE-HL-6_3-4-DERIVED"],["renewedByImpliedRenewal","RULE-HL-6_2-1"]]) {
    const [early,late]=batch(kernel,[],["2026-04-30","2026-05-01"].map(d=>request({[renewal]:true,tenantSentTerminationNotice:true},{terminationNoticeReceiptDate:"2026-01-31"},d)));
    assert.equal(early.rules[id].pleadingClosure,"false");
    assert.equal(late.rules[id].pleadingClosure,"true");
    if (renewal==="renewedByImpliedRenewal") assert.equal(early.rules["RULE-HL-6_2-NOTICE"].pleadingClosure,"true");
  }
});
const renewal=request({renewedByDemand:false,monthsBeforeExpiry:3,renewalUsedCount:0,maxRentPeriodsInArrearsByDemand:0,tenantDemandedRenewal:true});
renewal.slotInputs={...cleared,
  "HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-6_3-1-POWER",reason:"이 사례에서 다음 평가를 채택함. 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유"},
};
const renewalId="RULE-HL-6_3-1";
test("civil default, open record, forced exception and sensitivity",()=>{
  const r=evaluate({...renewal,sensitivity:renewalId});
  assert.equal(r.rules[renewalId].pleadingClosure,"true");
  assert.deepEqual(r.sensitivity.critical.sort(),[
    "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE","HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS"
  ]);
  assert.equal(evaluate({...renewal,procedure:"openRecord"}).rules[renewalId].pleadingClosure,"unknown");
  const overdue={...renewal,facts:{...renewal.facts,maxRentPeriodsInArrearsByDemand:2},sensitivity:renewalId};
  assert.deepEqual(evaluate(overdue).sensitivity.critical,[]);
});
test("strict, exploratory, and caller asserted evidence",()=>{
  const facts={...renewal.facts,landlordConcreteResidencePlan:true,familyCareOrHealthNeed:true};
  const input=request(facts);
  const strict=batch(ctl,["eval"],[input])[0];
  const id="HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE";
  const [explore,manual]=batch(ctl,["eval","--explore"],[input,{...input,slotInputs:{[id]:"undecided"}}]);
  assert.equal(strict.rules[renewalId].pleadingClosure,"true");
  assert.deepEqual(strict.interpretation.applied,[]);
  assert.equal(explore.rules[renewalId].pleadingClosure,"false");
  assert.deepEqual(explore.interpretation.applied,[id]);
  assert.equal(explore.rules[renewalId].changedByExploration,true);
  assert.equal(explore.rules[renewalId].strictBaseline.pleadingClosure,strict.rules[renewalId].pleadingClosure);
  assert.equal(explore.rules["RULE-HL-6-1"].heuristicDependent,true);
  assert.equal(explore.rules["RULE-CIVIL-618"].heuristicDependent,false);
  assert.deepEqual(manual.interpretation.applied,[]);
});
test("invalid inputs and attempts to bypass public evaluator",()=>{
  for (const req of [request({depositWon:-1}),request({},{},"2025-02-29"),{...renewal,ruleIds:[renewalId]},{...renewal,slotInputs:{bogus:proved}},{...deposit(),stipulatedJudgments:[{key:{kind:"institutionalFact",predicateId:"decree_threshold_met",args:["tenant","house"]},value:"true"}]}]) assert.ok(evaluate(req).error);
});

test("unresolved later termination and norm validity stay distinct",()=>{
  const out=evaluate(request({...renewal.facts,renewedByDemand:undefined}));
  assert.equal(out.rules[renewalId].pleadingClosure,"true");
  const rule=out.rules["RULE-HL-6_3-2"];
  assert.equal(rule.pleadingClosure,"unknown");
  assert.equal(rule.normValid,"true");
  assert.equal(rule.procedurallyEstablished,"true");
  assert.deepEqual(rule.possibleDefeaters,["RULE-HL-6_3-4-DERIVED"]);
  assert.equal(out.convergence,"UNRESOLVED");
  assert.equal(out.cycleDiagnostics.structural.legacyStatus,"EPISTEMICALLY_UNDECIDED");
  const [strict,explore]=[["eval"],["eval","--explore"]].map(args=>
    batch(ctl,args,[request({...renewal.facts,renewedByDemand:undefined})])[0]);
  for(const report of [strict,explore]) {
    assert.equal(report.convergence,out.convergence);
    assert.deepEqual(report.cycleDiagnostics,out.cycleDiagnostics);
    assert.equal(report.strictCycleDiagnostics,undefined);
  }
});
test("insufficient information does not grant a monetary benefit",()=>{
  const q=deposit();
  delete q.timeline.events.earliestMortgageDate;
  const out=evaluate(q);
  assert.equal(out.rules["RULE-HL-DEC-10-11-2023"].anchorDefaulted,true);
  assert.equal(judgment(out,"super_priority_eligible").pleadingClosure,"unknown");
  assert.match(evaluate(deposit(10,"invalid")).error,/table key/);
  const partial=deposit();
  delete partial.facts.houseValueWon;
  const r=evaluate(partial).rules["RULE-HL-DEC-10-11-2023"];
  assert.equal(r.effectFullyDetermined,"unknown");
  assert.equal(r.computedValues.protectedAmountWon.hi,55000000);
});
test("lease formation, continuation and partial voidness coexist",()=>{
  const facts={agreedUseAndProfit:true,agreedRentPayment:true,leaseEnded:true,depositUnreturned:true};
  const out=evaluate({...request(facts),slotInputs:{
    "HL-SLOT-10-CONTRARY":{kind:"assessment",value:true,basis:"주택임대차보호법 제4조 제1항",
      reason:"임차인의 주장과 무관하게 임대인이 2년 미만의 기간을 강제하는 약정"},
    "HL-SLOT-10-UNFAVORABLE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-10",reason:"이 사례에서 다음 평가를 채택함. 해당 약정이 임차인에게 불리함"},
    "HL-SLOT-10-UNFAVORABLE-FACTS":proved
  }});
  assert.equal(judgment(out,"lease_formed").pleadingClosure,"true");
  assert.ok(out.rules["RULE-HL-4-2"].fiction);
  assert.equal(out.rules["RULE-CIVIL-618"].validity,null);
  const invalid=out.judgments.find(j=>j.key.op==="validity" && j.key.args[0]==="tenant_unfavorable_waiver");
  assert.deepEqual(invalid.key.args,["tenant_unfavorable_waiver","void"]);
  assert.equal(invalid.pleadingClosure,"true");
});
test("independent grounds for application and court order",()=>{
  const facts={leaseEnded:true,depositUnreturned:true,leaseholdRegApplicationFiled:false,causePrimaFacieShown:{kind:"proved",std:"primaFacie"}};
  const r=evaluate(request(facts)).rules;
  assert.equal(r["RULE-HL-3_3-1-APPLY"].effect.actor,"tenant");
  assert.equal(r["RULE-HL-3_3-1-ORDER"].pleadingClosure,"false");
  const ordinary=evaluate(request({...facts,leaseholdRegApplicationFiled:true,causePrimaFacieShown:{kind:"unproven",burdenBearer:"landlord",std:"primaFacie"}})).rules["RULE-HL-3_3-1-ORDER"];
  assert.equal(ordinary.epistemic,"unknown");
  assert.equal(ordinary.adjudicative,"false");
});
test("calendar inputs prevent fallback and report coexisting approximations",()=>{
  for(const [d,value] of [["2026-02-28","false"],["2026-03-01","true"],["2026-07-01","true"],["2026-07-02","false"]]){
    const out=evaluate(request(renewal.facts,{renewalDemandDate:d,leaseExpiryDate:"2026-09-01",leaseAgreementOrRenewalDate:"2024-09-01"},"2026-08-01"));
    assert.equal(out.rules[renewalId].pleadingClosure,value,d);
    const id="HL-IC-ART6_3-DATE-VS-MONTHS";
    assert.ok(out.inputDiagnostics.some(d=>d.kind==="redundant"&&d.id===id));
    assert.ok(!out.inputContradictions.includes(id));
  }
  const r=rent(1000,1050,null);
  r.timeline.events={lastRentAgreementOrIncreaseDate:"2025-06-01"};
  const out=evaluate(r);
  assert.equal(out.rules["RULE-HL-7-1"].pleadingClosure,"false");
  assert.ok(out.inputDiagnostics.some(d=>d.kind==="redundant"&&d.id==="HL-IC-ART7-DATE-VS-MONTHS"));
  assert.ok(out.inputDiagnostics.some(d=>d.kind==="ratioMismatch"&&d.id==="HL-IC-RENT-RATIO-CONSISTENCY"));
  assert.deepEqual(out.inputContradictions,["HL-IC-RENT-RATIO-CONSISTENCY"]);
  r.timeline.asOf="2026-06-02";
  assert.equal(evaluate(r).rules["RULE-HL-7-1"].pleadingClosure,"true");
});
test("an undefined ratio and a comparison within tolerance are not contradictions",()=>{
  const zero=evaluate(rent(0,0,null));
  assert.deepEqual(zero.inputDiagnostics,[{kind:"undefinedRatio",id:"HL-IC-RENT-RATIO-CONSISTENCY"}]);
  assert.deepEqual(zero.inputContradictions,[]);
  const boundary=evaluate(rent(1000,1015,null));
  assert.deepEqual(boundary.inputDiagnostics,[]);
  assert.deepEqual(boundary.inputContradictions,[]);
});
test("later delivery controls effect and a separate path can survive",()=>{
  const facts={housingDelivered:true,residentRegistrationFiled:true,leaseholdRegistrationCompleted:true,registrationNamesTenant:true,isPriorRegisteredTenant:false,subsequentToLeaseholdRegOrder:false};
  const r=evaluate(request(facts,{housingDeliveryDate:"2026-06-01",residentRegistrationDate:"2026-05-27"}));
  assert.equal(r.rules["RULE-HL-3-1"].epistemic,"false");
  const j=judgment(r,"opposing_power");
  assert.equal(j.pleadingClosure,"true");
  assert.ok(j.paths.some(path=>path.rule==="RULE-HL-3_3-5-ACQUIRE"&&path.ruleTruth==="true"));
});
test("a later tenant is excluded without invalidating the parent statute",()=>{
  const q=deposit();
  Object.assign(q.facts,{leaseholdRegistrationCompleted:true,subsequentToLeaseholdRegOrder:true});
  const r=evaluate(q);
  const candidate=r.normativeConflicts.find(({left,right})=>
    [left.rule,right.rule].includes("RULE-HL-8-1") && [left.rule,right.rule].includes("RULE-HL-3_3-6"));
  assert.ok(candidate);
  assert.equal(candidate.sameScope,"true");
  for(const layer of ["epistemic","adjudicative","pleadingClosure"]) assert.equal(candidate[layer],"false");
  const sides=Object.fromEntries([candidate.left,candidate.right].map(side=>[side.rule,side]));
  assert.deepEqual(sides["RULE-HL-3_3-6"].attacksOther,["exclude"]);
  assert.equal(sides["RULE-HL-3_3-6"].supportTruth,"true");
  assert.equal(sides["RULE-HL-8-1"].supportTruth,"false");
  assert.deepEqual(r.rules["RULE-HL-8-1"].defeatedBy,["RULE-HL-3_3-6"]);
  assert.equal(r.rules["RULE-HL-8-1"].normValid,"true");
  assert.equal(judgment(r,"super_priority_eligible").pleadingClosure,"false");
});
test("reduction operates independently of the waiting period",()=>{
  const q=rent(1000,800,null);
  q.slotInputs={"HL-SLOT-7-1-REDUCTION-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-7-1-REDUCE",reason:"이 사례에서 다음 평가를 채택함. 부담의 증감이나 경제사정의 변동으로 약정 차임·보증금이 지나치게 높아 감액이 필요함"},
    "HL-SLOT-7-1-REDUCTION-FACTS":proved};
  Object.assign(q.facts,{monthsSinceLastIncrease:2,requestingRentReduction:true});
  const out=evaluate(q);
  assert.equal(out.rules["RULE-HL-7-1-REDUCE"].pleadingClosure,"true");
  assert.equal(out.rules["RULE-HL-7-1"].pleadingClosure,"false");
});

test("an explicit negative stipulation cannot erase established support",()=>{
  const c=request({housingDelivered:true,residentRegistrationFiled:true},{housingDeliveryDate:"2026-02-01",residentRegistrationDate:"2026-02-28"});
  c.stipulatedJudgments=[{key:{kind:"institutionalFact",predicateId:"opposing_power",args:["tenant","house"]},value:"false"}];
  assert.match(evaluate(c).error,/contradicts/);
});
test("prior tenant preservation is distinct from new acquisition",()=>{
  const r=evaluate(request({leaseholdRegistrationCompleted:true,registrationNamesTenant:true,isPriorRegisteredTenant:true,subsequentToLeaseholdRegOrder:false}));
  assert.equal(r.rules["RULE-HL-3_3-5-PRESERVE"].pleadingClosure,"true");
  assert.equal(r.rules["RULE-HL-3_3-5-ACQUIRE"].pleadingClosure,"false");
  assert.equal(judgment(r,"priority_repayment_qualification").pleadingClosure,"true");
});
test("authority to invoke an analogous provision precedes actual termination",()=>{
  const r=evaluate(request({renewedByDemand:true,tenantSentTerminationNotice:false}));
  assert.equal(r.rules["RULE-HL-6_3-4"].pleadingClosure,"true");
  assert.equal(r.rules["RULE-HL-6_3-4-DERIVED"].pleadingClosure,"false");
});
test("evidence metadata cannot launder heuristic provenance",()=>{
  for(const e of [{...proved,reasoningAuthority:"judicialHolding"},{...proved,aggregationMethod:"countScorecard"},{...proved,evidenceRef:"plane2:heuristic-economic-threshold"},{kind:"unproven",std:"highProbability",burdenBearer:" "}]) {
    const c={...rent(100,101,null),slotInputs:{"HL-SLOT-7-1-INCREASE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-7-1",reason:"이 사례에서 다음 평가를 채택함. 부담의 증감이나 경제사정의 변동으로 약정 차임·보증금이 지나치게 낮아 증액이 필요함"},
    [rentSlot]:e}};
    assert.ok(evaluate(c).error);
    assert.ok(batch(ctl,["eval"],[c])[0].error);
  }
});

test("a named procedural party cannot supply an unallocated burden", () => {
  const facts = burdenBearer => request({leaseEnded:{kind:"unproven",std:"highProbability",burdenBearer}, depositUnreturned:true});
  assert.match(evaluate(facts("bogus")).error, /unknown burden bearer/);
  assert.equal(evaluate(facts("$proponent")).rules["RULE-HL-4-2"].adjudicative,"unknown");
  assert.equal(evaluate(facts("$opponent")).rules["RULE-HL-4-2"].adjudicative,"unknown");
});

test("implied renewal and its notice power begin after the last lease day",()=>{
  const facts={landlordNotifiedIn6To2Months:false,tenantNotifiedBefore2Months:false,rentPeriodsInArrearsAtExpiry:0,renewedByImpliedRenewal:true,renewedByDemand:false,tenantDemandedRenewal:false,tenantSentTerminationNotice:false};
  for(const [day,expected] of [["2026-06-01","false"],["2026-12-31","false"],["2027-01-01","true"]]) {
    const out=evaluate(request(facts,{leaseExpiryDate:"2026-12-31"},day));
    for (const id of ["RULE-HL-6-1","RULE-HL-6-2","RULE-HL-6_2-NOTICE"]) assert.equal(out.rules[id].pleadingClosure,expected,id+" "+day);
  }
});
