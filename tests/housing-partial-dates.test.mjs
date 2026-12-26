import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const no = {kind:"disproved",std:"highProbability"};
function evaluate(events, facts, asOf="2026-06-01"){
  const request={timeline:{asOf,events},facts,slotInputs:{
    "HL-SLOT-6-3-MATERIAL-BREACH-FACTS":no,
    "HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY-FACTS":no
  }};
  const out=JSON.parse(execFileSync(exe,[],{input:JSON.stringify(request)+"\n",maxBuffer:8e6}));
  assert.equal(out.error,undefined);
  return {status:id=>out.rules["RULE-HL-"+id]?.pleadingClosure,
    warnings:out.inputDiagnostics.filter(d=>d.kind==="redundant").map(d=>d.id)};
}

const notices={tenantDemandedRenewal:false,rentPeriodsInArrearsAtExpiry:0,
  tenantNotifiedBefore1Month:false,tenantNotifiedBefore2Months:false,tenantSentTerminationNotice:false};

test("a known pre-reform expiry rules out the two-month notice deadline on later review",()=>{
  for(const [landlordNoticeDate,expected] of [["2020-09-15","false"],["2020-10-01","true"]]){
    const events={leaseExpiryDate:"2020-10-31",landlordNoticeDate};
    const initial=evaluate(events,notices,"2020-11-01");
    const later=evaluate(events,notices);
    assert.equal(initial.status("6-1-PRIOR"),expected);
    assert.equal(later.status("6-1"),"false");
    assert.equal(later.status("6-1-PRIOR-EXPIRY"),expected);
    for(const result of [initial,later])assert.equal(result.status("6-2"),expected);
  }
});

test("expiry fallback respects the reform day and never replaces a known agreement",()=>{
  const facts={...notices,landlordNotifiedIn6To1Months:true,landlordNotifiedIn6To2Months:false};
  const before=evaluate({leaseExpiryDate:"2020-12-09"},facts);
  assert.equal(before.status("6-2"),"false");
  const at=evaluate({leaseExpiryDate:"2020-12-10",leaseAgreementOrRenewalDate:"2020-12-09"},facts);
  assert.equal(at.status("6-1-PRIOR"),"false");
  assert.equal(at.status("6-1"),undefined);
  const modern=evaluate({leaseExpiryDate:"2021-12-10",leaseAgreementOrRenewalDate:"2020-12-10"},facts);
  assert.equal(modern.status("6-1"),"true");
  assert.equal(evaluate({},facts).status("6-1"),"true");
});

const results={refusedUnderActualResidence:true,leasedToThirdPartyBefore2Years:true,
  renewedByDemand:true,damagesAgreedAtRefusal:false,tenantSentTerminationNotice:false};
const effects=["6_3-2","6_3-4","6_3-5","6_3-6"];
test("partial dates cannot conceal an impossible demand in independent records",()=>{
  for(const events of [{},{renewalDemandDate:"2026-01-01"},{leaseExpiryDate:"2026-06-01"}]){
    for(const [monthsBeforeExpiry,expected] of [[0,"false"],[7,"false"],[6,"true"],[2,"true"],[1,"unknown"]]){
      const out=evaluate(events,{...results,monthsBeforeExpiry});
      for(const id of effects)assert.equal(out.status(id),expected,id+" "+monthsBeforeExpiry);
    }
  }
  const full=evaluate({renewalDemandDate:"2026-01-01",leaseExpiryDate:"2026-06-01"},
    {...results,monthsBeforeExpiry:7});
  assert.equal(full.status("6_3-4"),"true");
  assert.ok(full.warnings.includes("HL-IC-ART6_3-DATE-VS-MONTHS"));
  const past=evaluate({renewalDemandDate:"2020-08-15"},{...results,monthsBeforeExpiry:1});
  assert.equal(past.status("6_3-4"),"true");
  const expired=evaluate({leaseExpiryDate:"2020-11-30"},{...results,monthsBeforeExpiry:1});
  assert.equal(expired.status("6_3-4"),"true");
  const impossible=evaluate({leaseExpiryDate:"2020-11-30",leaseAgreementOrRenewalDate:"2021-01-01"},
    {...results,monthsBeforeExpiry:3});
  assert.equal(impossible.status("6_3-4"),"false");
});

test("an express denial of survival cannot be displaced by an expected expiry",()=>{
  const facts={leaseContinuingAt17470:false,landlordRefusedBefore17470:false,
    thirdPartyLeaseBefore17470:false,tenantDemandedRenewal:true,renewalUsedCount:0,maxRentPeriodsInArrearsByDemand:0};
  for(const leaseExpiryDate of [undefined,"2020-11-30"]){
    const events={leaseAgreementOrRenewalDate:"2019-01-01",renewalDemandDate:"2020-08-15",leaseExpiryDate};
    const out=evaluate(events,facts,"2020-08-16");
    assert.equal(out.status("ADD-17470-2-1"),"false");
    assert.equal(out.status("6_3-1"),"false");
    assert.equal(out.warnings.includes("HL-IC-17470-CHECK-CONTINUATION"),!!leaseExpiryDate);
    assert.equal(evaluate(events,{...facts,leaseContinuingAt17470:true},"2020-08-16")
      .status("ADD-17470-2-1"),"true");
  }
});

test("co-recorded refusal and renewal call for chronology and causation review",()=>{
  const out=evaluate({},results);
  assert.ok(out.warnings.includes("HL-IC-ART6_3-CHECK-REFUSAL-AND-RENEWAL"));
  assert.ok(!evaluate({},{...results,renewedByDemand:undefined}).warnings
    .includes("HL-IC-ART6_3-CHECK-REFUSAL-AND-RENEWAL"));
});
