import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const samples = JSON.parse(readFileSync("tests/vectors/administrative_litigation_act.json"));
const yes = {kind:"proved",std:"primaFacie"};
const no = {...yes,kind:"disproved"};
const open = {kind:"unproven",std:"primaFacie",burdenBearer:"plaintiff"};
function evaluateReview(name, {facts,slots,events,asOf,mandatory = "true"} = {}) {
  const q = structuredClone(samples.find(x => x.vectorId === "AL_18_" + name).request);
  Object.assign(q.facts,facts);
  q.slotInputs = {...q.slotInputs,...slots};
  Object.assign(q.timeline.events,events);
  if (asOf) q.timeline.asOf = asOf;
  q.stipulatedJudgments[0].value = mandatory;
  const row = JSON.parse(execFileSync(exe,[],{input:JSON.stringify(q)+"\n",maxBuffer:8e6}));
  assert.equal(row.error,undefined);
  return (n,layer = "epistemic") => row.rules["RULE-AL-"+n][layer];
}
function evaluate(name, opts) {
  const result = evaluateReview(name, opts);
  return (n,layer) => result("18-"+n,layer);
}

const waiting = {"AL-SLOT-18-2-URGENT-FACTS":no,"AL-SLOT-18-2-UNABLE-FACTS":no,"AL-SLOT-18-2-OTHER-FACTS":no};
const bypass = {"AL-SLOT-18-3-SIMILAR-FACTS":no,"AL-SLOT-18-3-LINKED-FACTS":no,"AL-SLOT-18-3-STAGED-FACTS":no};

test("sixty completed days require evidence of a pending appeal and a matching ground", () => {
  const prior = evaluate("WAIT",{asOf:"2026-01-05",slots:waiting,events:{
    dispositionDate:"2025-10-29",dispositionKnownDate:"2025-10-31",
    administrativeAppealDate:"2025-11-03",annulmentFilingDate:"2026-01-05"
  }});
  assert.equal(prior(2),"true");
  assert.equal(prior("2-FILED"),"true");
  const d = opts => evaluate("WAIT",{slots:waiting,...opts});
  assert.equal(d({asOf:"2026-08-10"})(2),"false");
  assert.equal(d({asOf:"2026-08-11"})(2),"true");
  assert.equal(d({events:{reviewDecisionDate:"2026-08-11"}})(2),"false");
  assert.equal(d({facts:{reviewNotDecided:undefined}})(2),"unknown");
  assert.equal(d({facts:{reviewDelayShown:undefined}})(2),"unknown");
  const later = d({asOf:"2026-09-11",events:{reviewDecisionDate:"2026-09-10"}});
  assert.equal(later(2),"false");
  assert.equal(later("2-FILED"),"true");
  const early = d({events:{annulmentFilingDate:"2026-08-10"}});
  assert.equal(early(2),"true");
  assert.equal(early("2-FILED"),"false");
});

test("urgent loss, institutional inability and other cause need their own showing", () => {
  for (const id of Object.keys(waiting)) {
    const d = evidence => evaluate("WAIT",{asOf:"2026-06-20",slots:{...waiting,[id]:evidence,
      [id.replace(/-FACTS$/,'-ASSESSMENT')]:{kind:"assessment",value:true,basis:"행정소송법 제18조제2항",reason:"각 사례에서 재결을 거치지 않을 사유의 법적 평가를 긍정함"}}});
    assert.equal(d(yes)(2),"true");
    assert.equal(d(no)(2),"false");
    assert.equal(d(open)(2),"unknown");
    assert.equal(d(open)(2,"adjudicative"),"false");
    assert.equal(d(yes)(3),"false");
  }
  assert.equal(evaluate("WAIT",{mandatory:"unknown"})(4),"unknown");
  assert.equal(evaluate("WAIT",{mandatory:"false"})(2),"false");
  assert.equal(evaluate("WAIT",{mandatory:"false"})(1),"true");
  assert.equal(evaluate("WAIT",{facts:{administrativeAppealFiled:false}})(2),"false");
  assert.equal(evaluate("WAIT",{asOf:"2026-06-21",slots:{...waiting,"AL-SLOT-20-2-CAUSE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-AL-20-2",reason:"이 사례에서 다음 평가를 채택함. 제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음"},
    "AL-SLOT-20-2-CAUSE-FACTS":yes}})(2),"false");
});

test("omitting an appeal has distinct related decisions, changes of disposition and notice", () => {
  const d = (events,facts,slots) => evaluate("BYPASS",{events,
    facts:{adminChangedSuit:no,adminIncorrectBypassNotice:no,...facts},slots:{...bypass,...slots}});
  for (const id of Object.keys(bypass)) {
    const event = id.endsWith("SIMILAR-FACTS") ? "adminSimilarDecisionDate" : "adminLinkedDecisionDate";
    assert.equal(d({[event]:"2026-08-10"},{},{[id]:yes,[id.replace(/-FACTS$/,'-ASSESSMENT')]:{kind:"assessment",value:true,basis:"행정소송법 제18조제3항",reason:"각 사례에서 해당 선행 재결과의 관계를 인정함"}})(3),"true");
    assert.equal(d({[event]:"2026-08-12"},{},{[id]:yes,[id.replace(/-FACTS$/,'-ASSESSMENT')]:{kind:"assessment",value:true,basis:"행정소송법 제18조제3항",reason:"각 사례에서 해당 선행 재결과의 관계를 인정함"}})(3),"false");
    assert.equal(d({},{},{[id]:yes,[id.replace(/-FACTS$/,'-ASSESSMENT')]:{kind:"assessment",value:true,basis:"행정소송법 제18조제3항",reason:"각 사례에서 해당 선행 재결과의 관계를 인정함"}})(3),"unknown");
  }
  const changes = {adminHearingClosedDate:"2026-06-01"};
  assert.equal(d(changes,{adminChangedSuit:yes})(3),"unknown");
  assert.equal(d(changes,{adminChangedSuit:yes,adminChangedLaterSameDay:yes})(3),"true");
  assert.equal(d({adminHearingClosedDate:"2026-06-02"},{adminChangedSuit:yes})(3),"false");
  assert.equal(d({adminHearingClosedDate:"2026-05-29"},{adminChangedSuit:yes})(3),"true");
  assert.equal(d({},{incorrectAppealNotice:true})(3),"false");
  assert.equal(d({},{adminIncorrectBypassNotice:yes})(3),"true");
  assert.equal(d({},{adminIncorrectBypassNotice:open})(3,"pleadingClosure"),"false");
  const later = d({administrativeAppealDate:"2026-08-01"},{adminIncorrectBypassNotice:yes});
  assert.equal(later("3-FILED"),"false");
});

test("the review route requires this disposition and a request by the reference date, even before suit", () => {
  for (const [facts,events,want] of [
    [{annulmentSuit:false},{},false],
    [{annulmentSuit:undefined},{},"unknown"],
    [{dispositionObserved:false},{},false],
    [{dispositionObserved:undefined},{},"unknown"],
    [{},{administrativeAppealDate:"2026-05-01"},false],
    [{},{administrativeAppealDate:"2026-06-01"},true],
    [{},{administrativeAppealDate:"2026-08-11"},true],
    [{},{administrativeAppealDate:"2026-08-12"},false],
    [{},{administrativeAppealDate:undefined},"unknown"],
    [{},{dispositionDate:undefined},"unknown"],
    [{administrativeAppealFiled:false},{},false],
    [{administrativeAppealFiled:undefined},{},"unknown"]
  ]) {
    const result = evaluateReview("WAIT",{facts:{annulmentFiled:false,...facts},
      events:{annulmentFilingDate:undefined,...events}});
    assert.equal(result("20-1-APPEAL"),String(want),JSON.stringify({facts,events}));
    assert.equal(result("20-2-PENDING"),String(want));
  }
});

test("a decision may precede service, but a pending decision cannot survive service", () => {
  const past = "2026-08-10", today = "2026-08-11", next = "2026-08-17";
  const early = {"AL-SLOT-20-1-EARLY":{"kind":"assessment","value":true,"basis":"행정소송법 제20조 제1항 단서","reason":"송달 전 제소에도 이 사건 기산 유예가 적용한다고 가정한다."},
    "AL-SLOT-20-2-EARLY":{"kind":"assessment","value":true,"basis":"행정소송법 제20조 제2항","reason":"재결 전 제소에도 이 사건 기간 보호가 적용한다고 가정한다."}};
  // decision, service, summary evidence, decision pending, service pending
  for (const [reviewDecisionDate,reviewServiceDate,facts,decision,service] of [
    [undefined,undefined,{},true,true],
    [undefined,past,{},false,false],
    [undefined,today,{reviewNotServed:true},false,false],
    [next,past,{},false,false],
    [next,today,{},false,false],
    [next,"2026-08-12",{},false,false],
    [next,next,{},true,true],
    [today,next,{},false,true],
    [today,today,{},false,false],
    [past,undefined,{},false,"unknown"],
    [past,undefined,{reviewNotServed:true},false,true],
    [undefined,undefined,{reviewNotServed:false},false,false],
    [undefined,undefined,{reviewNotDecided:undefined,reviewNotServed:true},"unknown",true],
    [undefined,next,{reviewNotDecided:undefined},"unknown",true],
    [undefined,next,{},true,true],
    ["2026-06-05",next,{},false,false]
  ]) {
    const events = {reviewDecisionDate,reviewServiceDate};
    const result = evaluateReview("WAIT",{facts,events,slots:early});
    for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
      for (const [rule,want] of [["18-2",decision],["18-2-FILED",decision],
        ["20-2-PENDING",decision],["20-1-PENDING",service],["20-1-APPEAL",true]]) {
        assert.equal(result(rule,layer),String(want),JSON.stringify({rule,layer,events,facts}));
      }
    }
    if (reviewDecisionDate === next && service === false) {
      assert.equal(result("20-2"),"false");
      assert.equal(result("20-2-FILED"),"false");
    }
  }
  const served = evaluateReview("WAIT",{events:{reviewServiceDate:past},slots:early});
  assert.equal(served("20-2"),"unknown");
  assert.equal(served("20-2-ELAPSED"),"unknown");
  assert.equal(served("20-2-FILED"),"unknown");
});

test("a later decision or service does not replace the timeline at filing", () => {
  const result = evaluateReview("WAIT",{asOf:"2026-09-01",events:{
    reviewDecisionDate:"2026-08-12",reviewServiceDate:"2026-08-13"}});
  assert.equal(result("18-2"),"false");
  assert.equal(result("18-2-FILED"),"true");
  assert.equal(result("20-1"),"true");
  assert.equal(result("20-2"),"true");
  assert.equal(result("20-2-FILED"),"unknown");
  for (const key of ["reviewServiceDate","reviewDecisionDate"]) {
    const same = evaluate("BYPASS",{events:{[key]:"2026-08-11"}});
    assert.equal(same("3-FILED"),"false");
    const later = evaluate("BYPASS",{asOf:"2026-09-01",events:{[key]:"2026-08-12"}});
    assert.equal(later(3),"false");
    assert.equal(later("3-FILED"),"true");
  }
});
