import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync} from "node:fs";

const suffix=process.platform==="win32"?".exe":"";
const cli="rust/target/debug/lexctl"+suffix;
const kernel="lean/.lake/build/bin/lexkernel"+suffix;
const [base,limited]=JSON.parse(readFileSync("tests/vectors/constitutional_court_act.json")).map(v=>v.request);
const ordinary={...base,slotInputs:{"CCA-SLOT-47-PENAL":{"kind":"assessment","value":false,"basis":"제47조 적용 대상 검토서","reason":"대상 조항의 내용 및 효력 범위를 검토한 결과"}}};
const statute="KR-LAW-CRIMINAL-ACT";
const dispute={timeline:{asOf:"2026-10-15",events:{criminalActDate:"2026-09-29"}},facts:{completedAgeAtActYears:13}};
function entry(id,req=ordinary,source="CA-ART-9",decision=id,scope="case",editionFrom){
  const normReview={statuteId:statute,...source&&{sourceId:source},editionFrom};
  const subject=editionFrom?JSON.stringify([statute,source,editionFrom]):source??statute;
  const bindings=[["decision","action",decision],["reviewedNorm","scope",subject],
    ["body","party","K"],["originalCourt","party","C"],["conviction","action","V"],
    ["retrial","action","R"]].map(([role,kind,id])=>({role,kind,id}));
  return {id,disclosed:"2026-10-15",record:{...req,normReview,
    grounding:{scope,profile:"constitutionalReview",bindings}}};
}
const batch=(...normReviews)=>({normReviews,dispute});
function run(req,cmd=cli,args=cmd===cli?["eval"]:[]){
  return JSON.parse(execFileSync(cmd,args,{input:JSON.stringify(req)+"\n",encoding:"utf8",maxBuffer:8e6}));
}
function ok(req,cmd){
  const result=run(req,cmd);
  assert.equal(result.error,undefined);
  return result;
}
function reject(req,pattern,cmd,args){
  const result=run(req,cmd,args);
  assert.ok(result.error);
  assert.equal(result.dispute,undefined);
  if(pattern)assert.match(result.error,pattern);
}

test("only a supported cutoff crosses from a disclosed record into the separate dispute",()=>{
  const row=entry("a");
  const result=ok(batch(row));
  const [effect]=result.normReviews;
  assert.equal(effect.authority.rule,"RULE-CCA-47-2");
  assert.equal(effect.authority.sourceId,"CCA-ART-47-2");
  assert.match(effect.authority.sha256,/^[a-f0-9]{64}$/);
  assert.equal(effect.decisionDate,"2026-09-30");
  assert.equal(effect.recordDate,"2026-10-03");
  assert.equal(effect.disclosed,"2026-10-15");
  assert.equal(effect.boundary,"2026-09-30");
  assert.equal(effect.original[0].untilExclusive,null);
  assert.equal(effect.projected[0].untilExclusive,"2026-09-30");
  assert.equal(effect.original[0].sha256,effect.projected[0].sha256);
  assert.equal(result.dispute.rules["RULE-CA-9"].epistemic,"true");
  assert.notEqual(result.dispute.rules["RULE-CCA-47-2"].epistemic,"true");
  assert.deepEqual(ok(batch(row),kernel),result);
  const later={...dispute,timeline:{...dispute.timeline,events:{criminalActDate:"2026-09-30"}}};
  assert.equal(ok({...batch(row),dispute:later}).dispute.rules["RULE-CA-9"],undefined);
  assert.ok(ok(later).rules["RULE-CA-9"]);
  const [early]=effect.evaluationPaths;
  assert.equal(early.rule,"RULE-CA-9");
  assert.equal(early.selected,true);
  assert.equal(early.anchorKey,"criminalActDate");
  assert.equal(early.anchor,result.dispute.rules[early.rule].anchor);
  for(const day of [effect.boundary,undefined]){
    const events=day?{criminalActDate:day}:{};
    const trial=ok({...batch(row),dispute:{...dispute,timeline:{...dispute.timeline,events}}},kernel);
    const [path]=trial.normReviews[0].evaluationPaths;
    assert.equal(path.selected,false);
    assert.equal(path.anchorDefaulted,!day);
    assert.equal(path.anchor,day??dispute.timeline.asOf);
    assert.equal(trial.dispute.rules[path.rule],undefined);
  }
});

test("a review and its dispute bind independently over the same statutory text",()=>{
  const row=entry("a",ordinary,"CA-ART-9","ruling","review-docket");
  const other=entry("b",ordinary,"CA-ART-13","appeal","dispute-docket");
  const request={...batch(row),dispute:{...dispute,grounding:other.record.grounding}};
  const result=ok(request);
  assert.deepEqual(ok(request,kernel),result);
  const [effect]=result.normReviews;
  const original=effect.authority.groundedJudgment.args[1];
  const rebound=result.dispute.judgments.map(j=>j.key.args)
    .find(([kind,roles])=>kind==="typed/v1"&&roles[0]===original[0])[1];
  for(const id of ["review-docket","ruling","CA-ART-9"]) {
    assert.ok(original.includes(id));
    assert.ok(!rebound.includes(id));
  }
  for(const id of ["dispute-docket","appeal","CA-ART-13"]) {
    assert.ok(rebound.includes(id));
    assert.ok(!original.includes(id));
  }
  assert.equal(effect.projected[0].sha256,effect.original[0].sha256);
  assert.equal(effect.projected[0].untilExclusive,effect.boundary);
});

test("a dispute publishes the decision without adapter-only observations or slot keys",()=>{
  const timeline={...dispute.timeline,disclosed:{completedAgeAtActYears:"2026-10-15"}};
  const request={...batch(entry("proofSlotIds")),dispute:{...dispute,timeline}};
  const direct=ok(request,kernel);
  const result=ok(request);
  assert.deepEqual(result,direct);
  assert.equal(result.normReviews[0].id,"proofSlotIds");
  assert.equal(result.dispute.rules["RULE-CA-9"].epistemic,"true");
  for(const side of [result,result.dispute]) {
    for (const key of ["admittedObservations","proofSlotIds","jointSlots","relationSupport"]) {
      assert.ok(!(key in side));
    }
  }
  // The ordinary Lean stream is also used by optional adapters.
  const ordinary=ok(request.dispute,kernel);
  assert.deepEqual(ordinary.admittedObservations,["completedAgeAtActYears"]);
  assert.ok(Array.isArray(ordinary.proofSlotIds));
});

test("the reviewed edition and its generated paths share the invoking anchor",()=>{
  const source="HL-ART-6_3-4", grant="RULE-HL-6_3-4", adapted=grant+"-DERIVED";
  const row=entry("lease",ordinary,source);
  row.record.normReview.statuteId="KR-LAW-HOUSING-LEASE";
  const facts={renewedByDemand:true,renewedByImpliedRenewal:false,tenantSentTerminationNotice:true};
  const request=day=>({...batch(row),dispute:{facts,timeline:{asOf:"2026-10-15",
    events:day?{terminationNoticeReceiptDate:day}:{}}}});
  const check=(review,decision)=>{
    const paths=review.evaluationPaths;
    assert.deepEqual(paths.map(p=>p.rule).sort(),[grant,adapted]);
    for (const path of paths) {
      assert.equal(path.sourceId,source);
      const rule=decision.rules[path.rule];
      assert.equal(path.selected,Boolean(rule));
      if (rule) {
        assert.equal(path.anchor,rule.anchor);
        assert.equal(path.anchorDefaulted,rule.anchorDefaulted);
      }
    }
    assert.equal(paths.find(p=>p.rule===adapted).derivedFrom,"RULE-HL-6_2-1");
    return paths.find(p=>p.rule===adapted);
  };
  const early="2026-02-01";
  const result=ok(request(early));
  assert.deepEqual(result,ok(request(early),kernel));
  const [review]=result.normReviews;
  for (const records of [review.original,review.projected]) {
    assert.deepEqual(records.map(r=>r.rule),[grant]);
  }
  assert.equal(review.projected[0].untilExclusive,"2026-09-30");
  const path=check(review,result.dispute);
  assert.equal(path.anchorKey,"asOf");
  assert.equal(path.anchor,request(early).dispute.timeline.asOf);
  assert.equal(path.selected,false);
  // The model's edition still depends on receipt. It cannot supply the
  // invoking provision's edition, even with a pre-cutoff receipt.
  assert.equal(result.dispute.rules[path.derivedFrom].anchor,early);
  for (const day of [review.boundary,undefined]) {
    const after=ok(request(day),kernel);
    assert.deepEqual(check(after.normReviews[0],after.dispute),path);
    assert.equal(after.dispute.rules[path.derivedFrom].anchorDefaulted,!day);
  }
  const one=ok({...row.record,facts:{...row.record.facts,...facts},
    timeline:{...row.record.timeline,events:{...row.record.timeline.events,terminationNoticeReceiptDate:early}}});
  assert.deepEqual(one.normReview.editions.map(r=>r.rule),[grant]);
  assert.deepEqual(check(one.normReview,one),{...path,anchor:row.record.timeline.asOf});
});

test("independent effects commute, identical copies collapse and original reasons stay distinct",()=>{
  const a=entry("a"),b=entry("b",limited),c=entry("c",base,"CA-ART-13","a","case","2021-12-09");
  const first=ok(batch(c,b,a,a)), second=ok(batch(a,b,c));
  assert.deepEqual(first,second);
  assert.deepEqual(first.normReviews.map(r=>r.id),["a","b","c"]);
  assert.deepEqual(first.normReviews.map(r=>r.boundary),["2026-09-30","2025-03-01",null]);
  assert.deepEqual(first.normReviews.map(r=>r.projected[0].untilExclusive),
    ["2025-03-01","2025-03-01","2021-12-09"]);
  for(const id of [9,13])assert.equal(first.dispute.rules["RULE-CA-"+id],undefined);
  assert.ok(first.dispute.rules["RULE-CA-14"]);
  assert.deepEqual(ok(batch(a,{record:a.record,disclosed:a.disclosed,id:a.id})),ok(batch(a)));
});

test("one decision may govern distinct sources but cannot contradict itself or count a source twice",()=>{
  const a=entry("a");
  const earlier={...ordinary,timeline:{...ordinary.timeline,events:{...ordinary.timeline.events,
    unconstitutionalityDate:"2026-09-29"}}};
  reject(batch(a,entry("b",earlier,"CA-ART-13","a")),/inconsistent decision dates/);
  reject(batch(a,entry("b",ordinary,null,"a")),/overlapping/);
  reject(batch(a,entry("b",ordinary,"CA-ART-9","a","case","2021-12-09")),/overlapping/);
  assert.equal(ok(batch(a,entry("b",earlier,"CA-ART-9","a","other"))).normReviews.length,2);
  const changed=structuredClone(a);
  changed.record.facts.reviewBodyIsCourt=false;
  reject(batch(a,changed),/conflicting/);
  reject(batch(a,{...a,disclosed:"2026-10-14"}),/conflicting/);
});

test("neither later disclosure nor another row's support cures a missing review premise",()=>{
  const a=entry("a");
  reject(batch({...a,disclosed:"2026-10-16"}),/unavailable/);
  reject(batch({...a,disclosed:"2026-10-02"}),/unavailable/);
  reject(batch({...a,disclosed:undefined}));
  reject(batch(a,entry("b",{...base,slotInputs:{}})),/review b: undetermined/);
  reject(batch(entry("b",{...base,facts:{...base.facts,normDeclaredUnconstitutional:false}})),/no supported/);
  for(const extra of [
    {recorded:{unconstitutionalityDate:"2026-10-04"}},
    {disclosed:{normDeclaredUnconstitutional:"2026-10-04"}},
    {evidenceFrom:{"CCA-SLOT-47-PENAL":"2026-10-04"}},
    {events:{...base.timeline.events,unconstitutionalityDate:"2026-10-04"}}
  ])reject(batch(entry("a",{...base,timeline:{...base.timeline,...extra}})),/unavailable/);
});

test("batch boundaries reject forged targets, misplaced evidence and nested program selection",()=>{
  const a=entry("a");
  for(const change of [
    row=>row.record.normReview.until="2020-01-01",
    row=>row.laws=[{statuteId:statute,rules:[]}],
    row=>row.record.authority={rule:"RULE-CCA-47-2"},
    row=>row.record.normReview.sha256="replacement",
    row=>row.record.normReview.editionFrom="2021-12-09",
    row=>row.record.grounding.profile="wrong",
    row=>row.record.grounding.bindings[1].id="CA-ART-13",
    row=>row.record.facts.completedAgeAtActYears=13,
    row=>row.record.timeline.events.criminalActDate="2026-09-30",
    row=>row.record.timeline.boundary="2020-01-01",
    row=>row.record.ruleIds=["RULE-CCA-47-2"],
    row=>row.record.stipulatedJudgments=[],
    row=>row.id=" ",
    row=>row.disclosed="2026-02-29"
  ]) {
    const x=structuredClone(a);
    change(x);
    reject(batch(x));
  }
  reject(batch());
  reject({...batch(a),dispute:{...dispute,slotInputs:{unregistered:"undecided"}}},/unknown slot/);
  reject({...batch(a),dispute:{...dispute,grounding:a.record.grounding,
    slotInputs:{"CCA-SLOT-47-PENAL":"undecided"},facts:{"CCA-SLOT-47-PENAL":true}}},/slot supplied as fact/);
  reject({...batch(a),facts:{}});
  reject({...batch(a),dispute:a.record});
  reject({...batch(a),dispute:{...dispute,normReviews:[a]}});
  reject(batch(a),/strict/,cli,["eval","--explore"]);
  reject(batch(a),/complete/,kernel,["--fixture"]);
});
