import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const samples = JSON.parse(readFileSync("tests/vectors/administrative_litigation_act.json"));
const yes = {kind:"proved",std:"primaFacie"};
const no = {...yes,kind:"disproved"};
const open = {kind:"unproven",std:"primaFacie",burdenBearer:"plaintiff"};
function evaluate(name, {facts,slots,events,asOf,mandatory = "true"} = {}) {
  const q = structuredClone(samples.find(x => x.vectorId === "AL_18_" + name).request);
  Object.assign(q.facts,facts);
  q.slotInputs = {...q.slotInputs,...slots};
  Object.assign(q.timeline.events,events);
  if (asOf) q.timeline.asOf = asOf;
  q.stipulatedJudgments[0].value = mandatory;
  const row = JSON.parse(execFileSync(exe,[],{input:JSON.stringify(q)+"\n",maxBuffer:8e6}));
  assert.equal(row.error,undefined);
  return (n,layer = "epistemic") => row.rules["RULE-AL-18-"+n][layer];
}

const waiting = {"AL-SLOT-18-2-URGENT":no,"AL-SLOT-18-2-UNABLE":no,"AL-SLOT-18-2-OTHER":no};
const bypass = {"AL-SLOT-18-3-SIMILAR":no,"AL-SLOT-18-3-LINKED":no,"AL-SLOT-18-3-STAGED":no};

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
    const d = evidence => evaluate("WAIT",{asOf:"2026-06-20",slots:{...waiting,[id]:evidence}});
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
  assert.equal(evaluate("WAIT",{asOf:"2026-06-21",slots:{...waiting,"AL-SLOT-20-2-CAUSE":yes}})(2),"false");
});

test("omitting an appeal has distinct related decisions, changes of disposition and notice", () => {
  const d = (events,facts,slots) => evaluate("BYPASS",{events,
    facts:{adminChangedSuit:no,adminIncorrectBypassNotice:no,...facts},slots:{...bypass,...slots}});
  for (const id of Object.keys(bypass)) {
    const event = id.endsWith("SIMILAR") ? "adminSimilarDecisionDate" : "adminLinkedDecisionDate";
    assert.equal(d({[event]:"2026-08-10"},{},{[id]:yes})(3),"true");
    assert.equal(d({[event]:"2026-08-12"},{},{[id]:yes})(3),"false");
    assert.equal(d({},{},{[id]:yes})(3),"unknown");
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
