import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const samples = JSON.parse(readFileSync("tests/vectors/administrative_litigation_act.json"));
const yes = { kind: "proved", std: "highProbability" };
const no = { ...yes, kind: "disproved" };
const cause = samples.find(x=>x.vectorId==="AL_8_CURE").request.slotInputs["CIVPROC-173-UNAVOIDABLE"];
const domestic = {kind:"assessment",value:false,basis:"행정소송법 제5조",
  reason:"해당 소송행위의 보완은 국내에서 이루어지는 것으로 보았다."};
const atFault = {...cause,value:false,reason:"가정한 장애는 당사자에게 책임을 돌릴 수 있다."};
const referral = {kind:"assessment",value:true,basis:"행정소송법 제8조 제2항",
  reason:"이 제3자 재심청구의 추후보완을 제한하는 별도의 특별규정이 없다고 보았다."};
const rejected = {kind:"assessment",value:false,basis:"행정소송법 제8조 제2항",
  reason:"이 사건에서는 특별규정이 민사소송법 제173조의 준용을 배제한다고 가정했다."};

const legal = (value, basis, subject) => ({kind:"assessment",value,basis,
  reason:subject+(value?"에 해당한다고 가정한다.":"에 해당하지 않는다고 가정한다.")});
const related = value => legal(value,"행정소송법 제30조","이 사건 관계행정청");
const foreign = value => legal(value,"행정소송법 제5조","이 제3자의 국외 재심청구");

function evaluate(name, { facts, events, slots, asOf, grounding, evidenceFrom } = {}) {
  const original = samples.find(x => x.vectorId === "AL_" + name).request;
  const request = { grounding,
    facts: { ...original.facts, ...facts }, slotInputs: { ...original.slotInputs, ...slots },
    timeline: { asOf: asOf ?? original.timeline.asOf, events: { ...original.timeline.events, ...events },evidenceFrom }
  };
  const out = JSON.parse(execFileSync(exe, [], { input: JSON.stringify(request) + "\n", maxBuffer: 8e6 }));
  assert.equal(out.error, undefined);
  const rule = id => out.rules["RULE-" + id];
  const state = id => rule(id).epistemic;
  const debts = out.obligations.filter(d => d.rule === "RULE-AL-30-2-DUTY");
  const binding = out.judgments.find(j => j.key.args[0] === "administrative_binding_on_agency");
  return { rule, state, debts, gaps: out.coverageGaps, supportGaps:out.supportGaps, binding };
}

test("a cancellation follows the finality date across editions and a missing edition stays open", () => {
  const asOf = "2026-09-20";
  for (const [date, producer] of [
    ["2026-05-11", "AL-29-1-CANCEL-2017"], ["2026-05-12", "AL-29-1-CANCEL"]
  ]) {
    const x = evaluate("29_PRIOR", { asOf, events: { adminFinalDate: date } });
    for (const layer of ["epistemic", "adjudicative", "pleadingClosure"]) {
      assert.equal(x.rule(producer)[layer], "true");
      assert.equal(x.rule("AL-29-1")[layer], "true");
      assert.equal(x.rule("ADMIN-15")[layer], "false");
    }
    assert.equal(x.rule(date === "2026-05-11" ? "AL-29-1-CANCEL" : "AL-29-1-CANCEL-2017"), undefined);
  }
  const earlier = facts => evaluate("29_HISTORY_GAP", { facts });
  const gap = earlier();
  const omitted = gap.gaps.find(g => g.key.args[0] === "administrative_court_cancelled_part");
  assert.deepEqual(omitted.excludedSourceVersions.sort(), ["AL-ART-29-1", "AL-ART-29-1-2017"]);
  for (const layer of ["epistemic", "adjudicative", "pleadingClosure"]) {
    assert.equal(gap.rule("ADMIN-15")[layer], "unknown");
  }
  for (const key of ["adminAnnuls", "adminFinal", "adminPartCovered"]) {
    assert.equal(earlier({ [key]: false }).state("ADMIN-15"), "true");
  }
  assert.equal(earlier({ noWithdrawal: false }).state("ADMIN-15"), "false");
  const first = evaluate("29_HISTORY_GAP", { events: { adminFinalDate: "2017-07-26" } });
  assert.equal(first.state("ADMIN-15"), "false");
  const noDate = evaluate("29_PRIOR", { asOf, events: { adminFinalDate: undefined } });
  assert.equal(noDate.state("ADMIN-15"), "unknown");
  assert.equal(noDate.gaps.some(g => g.key.args[0] === "administrative_court_cancelled_part"), false);
});

test("only an effective cancellation of this part can displace the same operative act", () => {
  const ab = options => evaluate("29_ORDER", options).state("ADMIN-15");
  assert.equal(ab(), "false");
  assert.equal(ab({ events: { adminFinalDate: "2026-09-21" } }), "true");
  assert.equal(ab({ facts: { adminFinal: false } }), "true");
  assert.equal(ab({ facts: { adminAnnuls: false } }), "true");
  assert.equal(ab({ facts: { adminPartCovered: undefined } }), "unknown");
  assert.equal(ab({ events: { adminFinalDate: "2026-07-01" } }), "true");
  assert.equal(ab({ facts: { adminPartCovered: false, noAnnulment: undefined } }), "unknown");
  assert.equal(evaluate("29_ORDER", { facts: { adminThirdParty: false } }).state("AL-29-1"), "false");
});

test("a stay or its lifting has a separate producer and cannot ground a third-party retrial", () => {
  const stay = evaluate("29_STAY");
  assert.equal(stay.state("AL-29-2-STAY-APPLIED"), "true");
  assert.equal(stay.state("AL-31-1"), "false");
  assert.equal(stay.state("ADMIN-15"), "true");
  assert.equal(evaluate("29_LIFT", { events: { adminLiftDate: "2026-06-30" } })
    .state("AL-29-2-LIFT-APPLIED"), "false");
  assert.equal(evaluate("29_LIFT", { facts: { adminThirdParty: false } })
    .state("AL-29-2-LIFT-APPLIED"), "false");
});

test("a stay binds the party agency without a third party or a cancellation judgment", () => {
  const facts = {adminAgencyIsParty:true,adminThirdParty:false,adminPriorApplication:true,adminRefusal:true};
  const x = evaluate("29_STAY",{facts});
  for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
    assert.equal(x.rule("AL-23-2")[layer],"true");
    assert.equal(x.rule("AL-23-6-APPLIED")[layer],"true");
    assert.equal(x.binding[layer],"true");
    for (const id of ["AL-29-2-STAY-APPLIED","AL-30-1","AL-30-1-CONFLICT","AL-30-2-DUTY","AL-31-1"]) {
      assert.equal(x.rule(id)[layer],"false",id);
    }
  }
  const other = proof => evaluate("29_STAY",{facts:{adminAgencyIsParty:false},
    slots:{"AL-SLOT-30-RELATED":proof}});
  assert.equal(other(related(true)).binding.epistemic,"true");
  assert.equal(other(related(false)).binding.epistemic,"false");
  assert.equal(other(related(false)).state("AL-29-2-STAY-APPLIED"),"true");
  assert.equal(other(undefined).binding.epistemic,"unknown");
  assert.equal(evaluate("29_STAY",{facts:{...facts,adminStay:undefined}}).binding.epistemic,"unknown");
  assert.equal(evaluate("29_STAY",{facts:{...facts,adminStay:false}}).binding.epistemic,"false");
  assert.equal(evaluate("29_STAY",{facts,asOf:"2026-07-19"}).binding.epistemic,"false");
});

test("a lifting affects only the specified stay, with order required on a shared day", () => {
  const d = (date,after) => evaluate("29_STAY",{
    facts:{adminAgencyIsParty:true,adminLift:true,adminLiftLaterSameDay:after},events:{adminLiftDate:date}
  });
  const lifted = d("2026-08-10");
  assert.equal(lifted.state("AL-29-2-LIFT-APPLIED"),"true");
  assert.equal(lifted.state("AL-29-2-STAY-APPLIED"),"false");
  assert.equal(lifted.binding.epistemic,"false");
  assert.equal(lifted.state("ADMIN-15"),"true");
  assert.equal(d("2026-09-21").binding.epistemic,"true");
  assert.equal(d("2026-07-20").binding.epistemic,"unknown");
  assert.equal(d("2026-07-20",true).binding.epistemic,"false");
  assert.equal(d("2026-07-20",false).binding.epistemic,"true");
});

test("both grounds for a new decision create just one debt, owed on the same application", () => {
  const debt = options => {
    const { debts } = evaluate("30_PROCEDURE", options);
    assert.equal(debts.length, 1);
    return debts[0];
  };
  const d = debt({ facts: { adminRefusal: true } });
  assert.equal(d.triggerDate, "2026-09-01");
  assert.equal(d.discharged, "true");
  assert.equal(d.outstanding, "false");
  assert.equal(debt({ facts: { adminSameApplication: false } }).outstanding, "true");
  assert.equal(debt({ slots: { "AL-SLOT-30-COMPLIANCE": {"kind":"assessment","value":false,"basis":"행정소송법 제30조","reason":"재처분이 확정된 주문과 그 전제인 위법사유에 부합하지 않는다고 가정한다."} } }).outstanding, "true");
  assert.equal(debt({ slots: { "AL-SLOT-30-COMPETENCE": {"kind":"assessment","value":false,"basis":"행정소송법 제30조","reason":"해당 기관의 현재 관할과 재처분 권한이 인정하지 않는다고 가정한다."} } }).outstanding, "true");
  assert.equal(debt({ events: { adminReconsideredDate: "2026-08-28" } }).outstanding, "true");
  assert.equal(debt({ facts: { adminPriorApplication: false } }).created, "false");
});

test("the exact accrued duty grounds performance across the article 43 amendment", () => {
  const evaluatePrior = opts => evaluate("30_PRIOR",opts);
  for (const date of ["2026-05-11","2026-05-12"]) {
    for (const [adminRefusal,adminProceduralGround] of [[false,true],[true,false],[true,true]]) {
      const x = evaluatePrior({events:{adminFinalDate:date},facts:{adminRefusal,adminProceduralGround}});
      assert.equal(x.debts.length,1);
      const [debt] = x.debts;
      assert.equal(debt.created,"true");
      assert.equal(debt.triggerDate,date);
      assert.equal(debt.discharged,"true");
      assert.equal(debt.outstanding,"false");
      for (const id of ["DUTY","AUTHORITY","PERFORM"]) assert.equal(x.state("AL-30-2-"+id),"true");
    }
  }
  const before = evaluatePrior({asOf:"2026-05-11"});
  assert.equal(before.debts[0].created,"true");
  assert.equal(before.debts[0].discharged,"false");
  assert.equal(before.state("AL-30-2-PERFORM"),"false");
  for (const key of ["adminPartCovered","adminPriorApplication","adminProceduralGround"]) {
    const x = evaluatePrior({evidenceFrom:{[key]:"2026-05-12"}});
    assert.equal(x.debts[0].created,"unknown",key);
    for (const id of ["DUTY","AUTHORITY","PERFORM"]) {
      assert.equal(x.state("AL-30-2-"+id),"unknown",key+id);
    }
  }
  const delayed = evaluatePrior({evidenceFrom:{"AL-SLOT-30-COMPETENCE":"2026-05-21"}});
  assert.equal(delayed.state("AL-30-2-AUTHORITY"),"true");
  assert.equal(delayed.state("AL-30-2-PERFORM"),"unknown");
  assert.equal(delayed.debts[0].discharged,"unknown");
  const narrower = evaluatePrior({facts:{adminPartCovered:false}});
  assert.equal(narrower.debts[0].created,"false");
  assert.equal(narrower.state("AL-30-2-PERFORM"),"false");
  const gap = evaluatePrior({events:{dispositionDate:"2017-06-01",adminJudgmentDate:"2017-07-08",
    adminFinalDate:"2017-07-25"}});
  assert.equal(gap.debts[0].created,"unknown");
  assert.equal(gap.state("AL-30-2-PERFORM"),"unknown");
});

test("injury, inability without fault, omitted method and materiality are independent", () => {
  for (const key of ["INJURY","EXCUSE","MATERIAL"]) {
    const x = evaluate("31_THIRD", { slots: { ["AL-SLOT-31-" + key + "-FACTS"]: no } });
    assert.equal(x.state("AL-31-1-POWER"), "false");
    assert.equal(x.state("AL-31-2"), "true");
  }
  for (const key of ["adminCouldNotParticipate","adminMissedSubmission","adminThirdParty"]) {
    assert.equal(evaluate("31_THIRD", { facts: { [key]: false } }).state("AL-31-1"), "false");
  }
});

test("the third-party retrial reads the direct effect in the filing-date edition", () => {
  for (const date of ["2026-05-11","2026-05-12"]) {
    const now = evaluate("31_PRIOR",{asOf:date,events:{adminRetrialDate:date}});
    const after = evaluate("31_PRIOR",{events:{adminRetrialDate:date}});
    assert.equal(now.state(date === "2026-05-11" ? "AL-29-1-DIRECT-2017" : "AL-29-1-DIRECT"),"true");
    assert.equal(now.supportGaps.some(g => g.producer.startsWith("RULE-AL-29-1")),false);
    assert.equal(after.supportGaps.some(g => g.producer.startsWith("RULE-AL-29-1")),false);
    assert.equal(now.state("AL-31-1-POWER"),"true");
    assert.equal(now.state("AL-31-2-FILED"),"true");
    assert.equal(after.state("AL-31-2-FILED"),"true");
    assert.equal(after.state("AL-31-1-POWER"),"false");
  }
  const ordinary = evaluate("31_PRIOR",{slots:{"AL-SLOT-5-RETRIAL":{"kind":"assessment","value":false,"basis":"행정소송법 제5조","reason":"청구 장소와 방식을 검토하여 국외 청구에 해당하지 않는다고 가정한다."}}});
  assert.equal(ordinary.state("AL-31-2-FILED"),"false");
  const open = evaluate("31_PRIOR",{slots:{"AL-SLOT-5-RETRIAL":undefined}});
  assert.equal(open.state("AL-31-2-FILED"),"unknown");
  assert.equal(open.state("AL-31-2"),"false");
  const stay = evaluate("29_PRIOR_STAY");
  assert.equal(stay.state("AL-29-2-STAY-2017-APPLIED"),"true");
  assert.equal(stay.state("AL-29-1-DIRECT-2017"),"false");
  assert.equal(stay.state("AL-31-1"),"false");
});

test("the two limits are inclusive and the original filing survives their expiry", () => {
  const short = day => evaluate("31_THIRD", { asOf: day, events: { adminFinalKnownDate: "2026-09-02" } });
  assert.equal(short("2026-10-02").state("AL-31-2"), "true");
  const later = short("2026-10-03");
  assert.equal(later.state("AL-31-2"), "false");
  assert.equal(later.state("AL-31-2-FILED"), "true");
  assert.equal(later.state("ADMIN-15"), "false");
  assert.equal(short("2026-09-01").state("AL-31-2"), "false");
  const premature = evaluate("31_THIRD", { events: { adminRetrialDate: "2026-09-02" } });
  assert.equal(premature.state("AL-31-2-FILED"), "false");
  const long = day => evaluate("31_LATE", { asOf: day });
  assert.equal(long("2027-09-01").state("AL-31-2"), "true");
  assert.equal(long("2027-09-02").state("AL-31-2"), "false");
  const events = { adminRetrialShortEnd: "2026-10-06" };
  const adjusted = status => evaluate("31_THIRD", {
    asOf: "2026-10-05", events, facts: { adminRetrialShortExtended: status }
  }).state("AL-31-2");
  assert.equal(adjusted(true), "true");
  assert.equal(adjusted(false), "false");
  assert.equal(adjusted(undefined), "unknown");
});

test("only the third-party retrial short clock changes for an overseas request", () => {
  const key = "AL-SLOT-5-RETRIAL";
  const d = (day,proof,facts = {},events = {}) => evaluate("5_FOREIGN",{
    asOf:day,slots:{[key]:proof},facts,events
  });
  for (const [day,proof,expected] of [
    ["2026-10-06",undefined,"true"],["2026-10-07",undefined,"unknown"],
    ["2026-10-07",foreign(false),"false"],["2026-10-07",foreign(true),"true"],
    ["2026-11-05",foreign(true),"true"],["2026-11-06",foreign(true),"false"],
    ["2026-11-06",undefined,"false"]
  ]) {
    const row = d(day,proof);
    for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
      assert.equal(row.rule("AL-31-2")[layer],expected,day);
    }
  }
  const after = "2026-11-06";
  assert.equal(d(after,foreign(true)).state("AL-31-2-FILED"),"true");
  assert.equal(d(after,foreign(true),{adminRetrialForeignExtended:undefined}).state("AL-31-2"),"unknown");
  assert.equal(d(after,foreign(true),{adminRetrialShortExtended:true},{adminRetrialShortEnd:after})
    .state("AL-31-2"),"false");
  assert.equal(d("2026-10-07",foreign(false),{adminRetrialForeignExtended:true},{adminRetrialForeignEnd:after})
    .state("AL-31-2"),"false");
  assert.equal(d("2026-11-09",foreign(true),{adminRetrialForeignExtended:true},
    {adminFinalKnownDate:"2026-09-08",adminRetrialForeignEnd:"2026-11-09"}).state("AL-31-2"),"true");
  assert.equal(d(after,foreign(true),{adminThirdParty:false}).state("AL-5-RETRIAL"),"false");
  assert.equal(d(after,foreign(true),{}, {adminFinalKnownDate:undefined}).state("AL-31-2"),"unknown");
  assert.equal(d(after,foreign(true)).state("AL-20-1-PENDING"),"false");
  assert.equal(d(after,foreign(true),{shortPeriodExtended:false}).state("AL-20-1"),"false");
  const annual = evaluate("31_LATE",{slots:{[key]:foreign(true)}});
  assert.equal(annual.state("AL-5-PERIOD"),"true");
  assert.equal(annual.state("AL-31-2-FILED"),"false");
});

test("the administrative cure adapts the missed clock, retaining cause, dates and party", () => {
  const q = (facts,slots,events,asOf) => evaluate("8_CURE",{facts,slots,events,asOf});
  const applied = "AL-8-2-CURE-APPLIED";
  assert.equal(q().state(applied),"true");
  assert.equal(q({adminCureForRetrial:true}).state(applied),"false");
  assert.equal(q({adminCureActMissed:false}).state(applied),"false");
  const timely = q({annulmentFiled:true},{},{annulmentFilingDate:"2026-10-15"});
  assert.equal(timely.state("AL-20-2-FILED"),"true");
  assert.equal(timely.state(applied),"false");
  assert.equal(q({annulmentFiled:true}).state(applied),"unknown");
  assert.equal(q({},{"AL-SLOT-8-CURE":undefined}).state(applied),"unknown");
  assert.equal(q({},{"AL-SLOT-8-CURE":rejected}).state(applied),"false");
  assert.equal(q({},{"CIVPROC-173-UNAVOIDABLE":atFault}).state(applied),"false");
  assert.equal(q({},{"CIVPROC-173-UNAVOIDABLE":atFault}).state("AL-8-2-CURE"),"true");
  assert.equal(q({},{"CIVPROC-173-UNAVOIDABLE":undefined}).state(applied),"unknown");
  assert.equal(q({},{"CIVPROC-173-OBSTACLE":no}).state(applied),"false");
  assert.equal(q({},{"AL-SLOT-5-CURE":undefined}).state(applied),"unknown");
  assert.equal(q({},{"AL-SLOT-5-CURE":domestic}).state(applied),"false");
  assert.equal(q({curePartyAbroadAtRemoval:true},{"AL-SLOT-5-CURE":domestic}).state(applied),"unknown");
  const proviso = samples.find(x => x.vectorId === "AL_8_FOREIGN_PROVISO").request.slotInputs["AL-SLOT-8-FOREIGN"];
  assert.equal(q({curePartyAbroadAtRemoval:true},{"AL-SLOT-5-CURE":domestic,"AL-SLOT-8-FOREIGN":proviso})
    .state(applied),"true");
  assert.equal(q({},{},{cureObstacleEndedDate:"2027-01-01"}).state(applied),"false");
  assert.equal(q({},{},{cureObstacleEndedDate:undefined}).state(applied),"unknown");
  for (const date of ["2026-10-01","2026-10-02"]) {
    const earlier = q({},{},{dispositionDate:"2026-06-01",dispositionKnownDate:"2026-06-01",
      cureObstacleEndedDate:date},"2026-10-03");
    assert.equal(earlier.state(applied),"true");
  }
  const yearOnly = q({longPeriodExtended:false},{},{dispositionDate:"2025-12-29",dispositionKnownDate:"2026-12-01"});
  assert.equal(yearOnly.state("AL-20-2-ELAPSED"),"true");
  assert.equal(yearOnly.state(applied),"false");

  const third = (proof,learned="2026-09-06") => evaluate("31_THIRD",{
    asOf:"2026-10-26",events:{adminFinalKnownDate:learned,adminRetrialDate:undefined,
      cureObstacleEndedDate:"2026-10-12"},
    facts:{adminRetrialFiled:false,adminCureForRetrial:true,adminCureActMissed:true},
    slots:{"AL-SLOT-5-RETRIAL":proof,"CIVPROC-173-OBSTACLE":yes,"CIVPROC-173-UNAVOIDABLE":cause,"AL-SLOT-8-CURE":referral}
  });
  assert.equal(third(foreign(false)).state(applied),"true");
  assert.equal(third(foreign(true)).state(applied),"false");
  assert.equal(third(foreign(false),"2026-11-02").state(applied),"false");
  assert.equal(third(undefined).state(applied),"unknown");
});

test("the administrative referral cannot fill a missing civil edition at removal", () => {
  const original = start => evaluate("8_CURE",{asOf:"2025-03-05",
    events:{dispositionDate:"2024-10-01",dispositionKnownDate:"2024-10-11",cureObstacleEndedDate:start}});
  const gap = original("2025-02-28");
  assert.equal(gap.state("AL-8-2-BASIS"),"true");
  assert.equal(gap.rule("CIVPROC-173-1-START"),undefined);
  assert.ok(gap.gaps.some(g=>g.excludedSourceVersions.includes("CIVPROC-ART-173-1")));
  const covered = original("2025-03-01");
  for (const id of ["AL-8-2-CURE-APPLIED","AL-8-2-EXCLUSION-APPLIED"]) {
    if (gap.rule(id)) assert.equal(gap.state(id),"unknown");
    assert.equal(covered.state(id),"true");
  }
  const across = asOf => evaluate("8_CURE",{asOf,events:{
    dispositionDate:"2025-08-20",dispositionKnownDate:"2025-09-02",cureObstacleEndedDate:"2025-12-15"
  }});
  assert.equal(across("2026-01-14").state("AL-8-2-CURE-APPLIED"),"true");
  assert.equal(across("2026-01-15").state("AL-8-2-CURE-APPLIED"),"false");
  const atStart = asOf => evaluate("8_CURE",{asOf,events:{dispositionDate:"2021-03-22"}});
  assert.equal(atStart("2021-03-22").rule("ADMIN-15-RECORD"),undefined);
  assert.equal(atStart("2021-03-23").state("ADMIN-15-RECORD"),"true");
});

test("the cure checks the particular peremptory clock on the actual filing date", () => {
  const applied = "AL-8-2-CURE-APPLIED";
  const original = (date,cause,extension=false) => evaluate("8_CURE",{
    facts:{annulmentFiled:true,longPeriodExtended:false,shortPeriodExtended:extension},
    events:{dispositionDate:"2025-09-12",annulmentFilingDate:date,annulmentShortAdjustedEnd:"2026-12-01"},
    slots:{"AL-SLOT-20-2-CAUSE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-AL-20-2",reason:"이 사례에서 다음 평가를 채택함. 제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음"},
    "AL-SLOT-20-2-CAUSE-FACTS":cause}
  });
  for (const cause of [no,undefined,yes]) {
    const timely = original("2026-11-30",cause);
    assert.equal(timely.state("AL-20-1-ELAPSED"),"true");
    assert.equal(timely.state("AL-20-1-FILED-LATE"),"false");
    assert.equal(timely.state("AL-20-2-FILED"),cause===yes?"true":cause===no?"false":"unknown");
    assert.equal(timely.state(applied),"false");
  }
  assert.equal(original("2026-12-01",no).state(applied),"true");
  assert.equal(original("2026-12-01",no,true).state(applied),"false");
  assert.equal(original("2026-08-25",no).state(applied),"false");
  assert.equal(original(undefined,no).state(applied),"unknown");

  const third = (date,injury) => evaluate("31_THIRD",{
    asOf:"2026-10-26",facts:{adminCureForRetrial:true,adminCureActMissed:true},
    events:{adminFinalKnownDate:"2026-09-07",adminRetrialDate:date,cureObstacleEndedDate:"2026-10-12"},
    slots:{"AL-SLOT-31-INJURY-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-AL-31-1",reason:"이 사례에서 다음 평가를 채택함. 취소판결의 해당 부분으로 제3자의 권리 또는 이익이 침해됨"},
    "AL-SLOT-31-INJURY-FACTS":injury,"AL-SLOT-8-CURE":referral,"CIVPROC-173-OBSTACLE":yes,"CIVPROC-173-UNAVOIDABLE":cause}
  });
  for (const injury of [no,undefined,yes]) {
    const timely = third("2026-10-07",injury);
    assert.equal(timely.state("AL-31-2"),"false");
    assert.equal(timely.state("AL-31-2-FILED-LATE"),"false");
    assert.equal(timely.state(applied),"false");
    assert.equal(third("2026-10-12",injury).state("AL-31-2-FILED-LATE"),"true");
    assert.equal(third("2026-10-12",injury).state(applied),"true");
  }
  assert.equal(third("2026-09-04",no).state(applied),"false");
  assert.equal(third(undefined,no).state(applied),"unknown");
});

test("the protected part and the identity of the agency are assessed at the later act", () => {
  const late = evaluate("30_AGENCY",{evidenceFrom:{adminAgencyIsParty:"2026-09-04"}});
  assert.equal(late.state("AL-30-1"),"true");
  assert.equal(late.state("AL-30-1-AT-ACT"),"unknown");
  assert.equal(late.state("AL-30-1-CONFLICT"),"unknown");
  const d = (date,after) => evaluate("30_AGENCY",{events:{adminLaterActDate:date},facts:{adminLaterAct:after}});
  assert.equal(d("2026-08-31",true).state("AL-30-1-CONFLICT"),"false");
  assert.equal(d("2026-09-01",false).state("AL-30-1-AT-ACT"),"false");
  assert.equal(d("2026-09-01",true).state("AL-30-1-CONFLICT"),"true");
  assert.equal(d("2026-09-01",undefined).state("AL-30-1-AT-ACT"),"unknown");
});

test("the two editions independently adapt the same stay and its subsequent lifting", () => {
  for (const [day,suffix] of [["2026-05-11","-2017"],["2026-05-12",""]]) {
    for (const lifted of [true,false]) {
      const d = evaluate("29_PRIOR_STAY",{asOf:day,
        facts:{adminLift:lifted},events:{adminLiftDate:"2026-05-11"}});
      assert.equal(d.state("AL-24-1"),String(lifted));
      assert.equal(d.state("AL-23-6-APPLIED"),String(!lifted));
      assert.equal(d.state("AL-29-2-STAY"+suffix+"-APPLIED"),String(!lifted));
      assert.equal(d.state("AL-29-2-LIFT"+suffix+"-APPLIED"),String(lifted));
      assert.equal(d.state("ADMIN-15"),"true");
    }
  }
  const gap = evaluate("29_PRIOR_STAY",{asOf:"2026-06-01",events:{dispositionDate:"2017-06-01",
    adminStayDate:"2017-06-15",adminLiftDate:"2017-07-25"},facts:{adminLift:true}});
  assert.equal(gap.state("AL-29-2-LIFT-APPLIED"),"unknown");
  assert.equal(gap.state("AL-23-6-APPLIED"),"unknown");
});

test("the conflict identifies the court order, original part, agency and later act", () => {
  const bindings = [
    ["disposition","action","old"],["part","scope","January"],["judicialAct","action","judgment"],
    ["boundAgency","party","B"],["laterDisposition","action","new"],["priorApplication","action","P"],
    ["agency","party","A"],["applicant","party","C"],["thirdParty","party","D"]
  ].map(([role,kind,id]) => ({ role,kind,id }));
  const grounding = { profile: "administrativeJudgment", scope: "case", bindings };
  const x = evaluate("30_AGENCY", { grounding });
  assert.equal(x.state("AL-30-1-CONFLICT"), "true");
  assert.deepEqual(x.rule("AL-30-1-CONFLICT").conclusions[0].args[1], [
    "administrative_repeat_conflict","caseScope","scope","case",
    "disposition","action","old","part","scope","January","judicialAct","action","judgment",
    "boundAgency","party","B","laterDisposition","action","new"
  ]);
});
