import test from "node:test";
import assert from "node:assert/strict";
import { samples, yes, no, cause, domestic, atFault, referral, rejected, foreign, evaluate } from "./administrative-cases.mjs";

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
