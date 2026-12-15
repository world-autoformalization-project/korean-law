import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const proof = (kind = "proved") => ({ kind, std: "highProbability" });
const appealScope = (value = true) => ({
  kind:"assessment", value, basis:"행정소송법 제20조 제1항 단서",
  reason:value ? "이 심판청구는 기산 특례의 적용 대상이라고 보았다."
               : "이 청구는 심판청구기간을 넘겨 기산 특례를 적용할 수 없다고 보았다."
});

test("article 41 recognizes only the legal period for the specified party action", () => {
  const samples = JSON.parse(readFileSync("tests/vectors/administrative_litigation_act.json"));
  const sample = samples.find(v => v.vectorId==="AL_41_PARTY").request;
  const ask = (value,adminPartyAction=true,grounding) => {
    const req = structuredClone(sample);
    req.facts.adminPartyAction = adminPartyAction;
    req.grounding = grounding;
    if (value === undefined) delete req.stipulatedJudgments;
    else req.stipulatedJudgments[0].value = value;
    const out = JSON.parse(execFileSync(exe,[],{input:JSON.stringify(req)+"\n",maxBuffer:8e6}));
    assert.equal(out.error,undefined);
    for (const key of ["20-3","31-3","5-RETRIAL","8-2-CURE-APPLIED"]) {
      assert.notEqual(out.rules["RULE-AL-"+key].epistemic,"true");
    }
    return out.rules["RULE-AL-41"];
  };
  assert.equal(ask(undefined).epistemic,"unknown");
  assert.equal(ask("false").epistemic,"false");
  assert.equal(ask("true",false).epistemic,"false");
  assert.equal(ask("true").epistemic,"true");
  const row = ask("true",true,{profile:"administrativePartyAction",scope:"action1",bindings:[
    {role:"plaintiff",kind:"party",id:"P"},
    {role:"partyAction",kind:"action",id:"claim1"},
    {role:"statutoryPeriod",kind:"scope",id:"period1"}
  ]});
  assert.equal(row.stipulationDependencies[0].args[1][0],"administrative_party_action_period_set_by_law");
  assert.deepEqual(row.conclusions[0].args[1],[
    "administrative_party_action_period_peremptory","caseScope","scope","action1",
    "plaintiff","party","P","partyAction","action","claim1","statutoryPeriod","scope","period1"
  ]);
});
const ordinary = (asOf, events = {}, facts = {}, slots = {}) => ({
  timeline: { asOf, events: {
    dispositionDate: "2026-06-01", dispositionKnownDate: "2026-06-03",
    annulmentFilingDate: asOf, ...events
  }},
  facts: {
    annulmentSuit: true, annulmentFiled: true, dispositionObserved: true,
    noAnnulment: true, noWithdrawal: true, noOtherExpiry: true,
    administrativeAppealFiled: false, shortPeriodExtended: false, longPeriodExtended: false,
    ...facts
  },
  slotInputs: {
    "ADMIN-SLOT-15-NULLITY": {"kind":"assessment","value":false,"basis":"행정기본법 제15조 단서","reason":"이 처분의 하자를 검토하여 처음부터 무효에 해당하지 않는다고 가정한다."}, "AL-SLOT-20-1-REVIEW": appealScope(),
    "AL-SLOT-20-2-CAUSE-FACTS": proof("disproved"), ...slots
  }
});

function check(cases) {
  const input = cases.map(([request]) => JSON.stringify(request)).join("\n") + "\n";
  const lines = execFileSync(exe, [], {input, encoding:"utf8", maxBuffer:32*1024*1024}).trim().split(/\r?\n/);
  assert.equal(lines.length, cases.length);
  lines.forEach((line, i) => {
    const out = JSON.parse(line);
    assert.equal(out.error, undefined);
    for (const [id, value] of Object.entries(cases[i][1])) {
      for (const layer of ["epistemic","pleadingClosure"]) {
        assert.equal(out.rules["RULE-" + id][layer], String(value), `case ${i} ${id} ${layer}`);
      }
    }
  });
}

test("nullity, withdrawal and expiry are independent of the deadline and the filing", () => {
  const day = "2026-09-02";
  const ended = {annulmentEffectiveDate:day};
  check([
    [ordinary(day), {"ADMIN-15":true, "AL-20-2-FILED":false}],
    [ordinary(day, ended, {competentAnnulment:true}), {"ADMIN-15":false, "ADMIN-15-VOID":false}],
    [ordinary(day, ended, {competentAnnulment:false}), {"ADMIN-15":true}],
    [ordinary(day, ended), {"ADMIN-15":"unknown"}],
    [ordinary(day, {withdrawalEffectiveDate:"2026-09-03"}, {competentWithdrawal:true}), {"ADMIN-15":true}],
    [ordinary(day, {dispositionExpiryDate:day}), {"ADMIN-15":false}],
    [ordinary(day, {}, {}, {"ADMIN-SLOT-15-NULLITY":{"kind":"assessment","value":true,"basis":"행정기본법 제15조 단서","reason":"이 처분의 하자를 검토하여 처음부터 무효에 해당한다고 가정한다."}}), {"ADMIN-15":false, "ADMIN-15-VOID":true}],
    [ordinary(day, {}, {}, {"ADMIN-SLOT-15-NULLITY":undefined}), {"ADMIN-15":"unknown"}],
    [ordinary(day, {}, {noWithdrawal:undefined}), {"ADMIN-15":"unknown"}]
  ]);
});

test("two independent clocks, anniversary, reviewed extension and actual filing", () => {
  const late = "2026-09-02";
  const annual = {dispositionKnownDate:"2027-05-23"};
  const cause = {"AL-SLOT-20-2-CAUSE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-AL-20-2",reason:"이 사례에서 다음 평가를 채택함. 제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음"},
    "AL-SLOT-20-2-CAUSE-FACTS":proof()};
  check([
    [ordinary("2026-09-01", {}, {annulmentSuit:false}), {"AL-20-1":false,"AL-20-2":false,"AL-20-2-FILED":false}],
    [ordinary("2026-09-01", {}, {dispositionObserved:false}), {"ADMIN-15-RECORD":false,"AL-20-1":false}],
    [ordinary("2026-09-01"), {"AL-20-1":true,"AL-20-2-FILED":true}],
    [ordinary(late), {"AL-20-1":false,"AL-20-2":true,"AL-20-3":true}],
    [ordinary(late, {annulmentFilingDate:"2026-09-01"}), {"AL-20-1":false,"AL-20-2-FILED":true}],
    [ordinary(late, {}, {shortPeriodExtended:undefined}), {"AL-20-1":"unknown"}],
    [ordinary("2026-08-31", {dispositionKnownDate:"2026-06-01", annulmentShortAdjustedEnd:"2026-08-31"},
      {shortPeriodExtended:true}), {"AL-20-1":true}],
    [ordinary("2027-06-01", annual), {"AL-20-2":true,"AL-20-2-FILED":true}],
    [ordinary("2027-06-02", annual), {"AL-20-2":false,"AL-20-2-FILED":false}],
    [ordinary("2027-06-02", annual, {}, cause), {"AL-20-2":true,"AL-20-2-FILED":true}],
    [ordinary("2027-06-02", {}, {}, cause), {"AL-20-1":false,"AL-20-2":true,"AL-20-2-FILED":false}],
    [ordinary("2027-06-02", annual, {}, {"AL-SLOT-20-2-CAUSE-FACTS":undefined}), {"AL-20-2":"unknown"}]
  ]);
});

test("the appeal decision and service dates do different work", () => {
  const facts = {administrativeAppealFiled:true,administrativeAppealAvailable:false,incorrectAppealNotice:true};
  const events = {administrativeAppealDate:"2026-06-20",reviewDecisionDate:"2026-08-10",reviewServiceDate:"2026-08-18"};
  check([
    [ordinary("2026-11-16", events, facts), {"AL-20-1-APPEAL":true,"AL-20-1":true,"AL-20-2-FILED":true}],
    [ordinary("2026-11-17", events, facts), {"AL-20-1":false}],
    [ordinary("2026-11-16", events, {...facts,incorrectAppealNotice:false}), {"AL-20-1-APPEAL":false,"AL-20-1":false}],
    [ordinary("2026-11-16", {...events,reviewServiceDate:undefined}, facts), {"AL-20-1":"unknown","AL-20-2":true}],
    [ordinary("2027-08-11", events, facts), {"AL-20-2":false}],
    [ordinary("2026-06-19", events, facts), {"AL-20-1-APPEAL":false,"AL-20-2-FILED":true}],
    [ordinary("2026-11-16", {...events,reviewServiceDate:"2026-07-31"}, facts), {"AL-20-1":false}]
  ]);
});

test("a recorded appeal alone cannot renew expired clocks", () => {
  const facts = {administrativeAppealFiled:true,administrativeAppealAvailable:true};
  const events = {administrativeAppealDate:"2027-06-10",reviewDecisionDate:"2027-06-19",reviewServiceDate:"2027-06-20"};
  const late = (review) => ordinary("2027-06-24", events, facts, {"AL-SLOT-20-1-REVIEW":review});
  check([
    [late(appealScope(false)), {"AL-20-1-APPEAL":false,"AL-20-1":false,"AL-20-2":false,"AL-20-2-FILED":false}],
    [late(undefined), {"AL-20-1-APPEAL":"unknown","AL-20-1":"unknown","AL-20-2":"unknown","AL-20-2-FILED":"unknown"}]
  ]);
});

test("prior review, pending periods and the filing-date assessment are independent", () => {
  const route = {administrativeAppealFiled:true,administrativeAppealAvailable:true,incorrectAppealNotice:false};
  const events = {administrativeAppealDate:"2026-06-15",reviewDecisionDate:"2026-08-10",reviewServiceDate:"2026-08-15"};
  const req = (date, mandatory, when = {}, facts = {}, slots = {}) => ({
    ...ordinary(date, {...events,...when}, {...route,...facts}, slots),
    stipulatedJudgments:mandatory === undefined ? [] : [{
      key:{kind:"institutionalFact",predicateId:"annulment_review_required_by_other_act",
        args:["plaintiff","disposition","annulmentAction"]}, value:String(mandatory)
    }]
  });
  const early = {"AL-SLOT-20-1-EARLY":{"kind":"assessment","value":true,"basis":"행정소송법 제20조 제1항 단서","reason":"송달 전 제소에도 이 사건 기산 유예가 적용한다고 가정한다."},"AL-SLOT-20-2-EARLY":{"kind":"assessment","value":true,"basis":"행정소송법 제20조 제2항","reason":"재결 전 제소에도 이 사건 기간 보호가 적용한다고 가정한다."}};
  const pending = {"AL-20-1-PENDING":true,"AL-20-2-PENDING":true,
    "AL-20-1-ELAPSED":false,"AL-20-2-ELAPSED":false,"AL-20-2-FILED":"unknown"};
  const noDates = {reviewDecisionDate:undefined,reviewServiceDate:undefined};
  check([
    [req("2026-06-12",false),{"AL-18-1":true,"AL-20-2-FILED":true}],
    [req("2026-07-01",false),{...pending,"AL-18-1":true}],
    [req("2026-07-01",true),{...pending,"AL-18-1":false}],
    [req("2026-07-01",true,{},{administrativeAppealAvailable:undefined}),
      {...pending,"AL-20-1-APPEAL":true,"AL-20-1-UNAWARE":false}],
    [req("2026-07-01",false,{},{administrativeAppealAvailable:undefined}),
      {"AL-20-1-APPEAL":"unknown"}],
    [req("2026-07-01",true,{},{administrativeAppealFiled:false}),
      {"AL-20-1-APPEAL":false,"AL-20-1-PENDING":false}],
    [req("2026-07-01",true,{},{administrativeAppealAvailable:undefined},{"AL-SLOT-20-1-REVIEW":undefined}),
      {"AL-20-1-APPEAL":"unknown"}],
    [req("2026-07-01",false,{},{administrativeAppealAvailable:false}),
      {"AL-20-1-APPEAL":false}],
    [req("2026-07-01"),{...pending,"AL-18-1":"unknown"}],
    [req("2026-07-01",false,noDates,{reviewNotDecided:true}),pending],
    [req("2026-07-01",false,noDates),{"AL-20-1-PENDING":"unknown","AL-20-2-PENDING":"unknown",
      "AL-20-1-ELAPSED":"unknown","AL-20-2-ELAPSED":"unknown"}],
    [req("2026-07-01",true,{}, {},early),{"AL-18-1":false,"AL-20-2-FILED":true}],
    [req("2026-08-11",false),{...pending,"AL-20-2-PENDING":false,"AL-20-2":true}],
    [req("2026-08-15",false),{"AL-20-1-PENDING":false,"AL-20-2-FILED":true}],
    [req("2026-08-17",false,{annulmentFilingDate:"2026-07-01"}),{"AL-20-1":true,
      "AL-20-2":true,"AL-20-2-FILED":"unknown"}],
    [req("2026-11-16",false,{}, {},early),{"AL-20-1-PENDING":false,"AL-20-1-ELAPSED":true,
      "AL-20-2-FILED":false}],
    [ordinary("2027-06-02",{dispositionKnownDate:"2027-05-15"},{},{"AL-SLOT-20-2-CAUSE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-AL-20-2",reason:"이 사례에서 다음 평가를 채택함. 제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음"},
    "AL-SLOT-20-2-CAUSE-FACTS":proof()}),
      {"AL-20-2-ELAPSED":true,"AL-20-2":true,"AL-20-2-FILED":true}],
    [ordinary("2026-09-02",{},{shortPeriodExtended:undefined}),{"AL-20-1-ELAPSED":"unknown"}]
  ]);
});

test("filing does not supply the missing knowledge date or imply elapsed time", () => {
  const day = "2026-06-02";
  const missing = {dispositionKnownDate:undefined};
  const flag = "AL-20-1-FILED-BEFORE-KNOWLEDGE";
  const before = {"AL-20-1-UNAWARE":true,[flag]:true,"AL-20-1-ELAPSED":false,"AL-20-1-PENDING":false};
  check([
    [ordinary(day),before],
    [ordinary(day,missing, {dispositionNotKnown:true}),before],
    [ordinary(day,missing),{"AL-20-1-UNAWARE":"unknown",[flag]:"unknown",
      "AL-20-1-ELAPSED":"unknown","AL-20-1":"unknown"}],
    [ordinary(day,{}, {annulmentFiled:false}),{...before,[flag]:false}],
    [ordinary("2026-06-03"),{"AL-20-1-UNAWARE":false,[flag]:false,"AL-20-1":true}],
    [ordinary("2026-06-03",{annulmentFilingDate:day}),
      {"AL-20-1-UNAWARE":false,[flag]:true,"AL-20-1":true,"AL-20-1-ELAPSED":false}],
    [ordinary(day,{dispositionKnownDate:"2026-05-30"}),{"AL-20-1-UNAWARE":false,[flag]:false}]
  ]);
});

test("nullity requires a legal ground and cannot follow from grading evidence",()=>{
  for(const value of [{kind:"proved",std:"primaFacie"},{kind:"unproven",std:"highProbability",burdenBearer:"challenger"}]){
    const request={timeline:{asOf:"2026-10-10",events:{dispositionDate:"2026-10-01"}},
      facts:{dispositionObserved:true,noAnnulment:true,noWithdrawal:true,noOtherExpiry:true},
      slotInputs:{"ADMIN-SLOT-15-NULLITY":value}};
    const result=JSON.parse(execFileSync(exe,[],{input:JSON.stringify(request)+"\n"}));
    assert.equal(result.error,"wrong slot input kind: ADMIN-SLOT-15-NULLITY");
  }
});
