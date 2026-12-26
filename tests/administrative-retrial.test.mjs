import test from "node:test";
import assert from "node:assert/strict";
import { no, foreign, evaluate } from "./administrative-cases.mjs";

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
