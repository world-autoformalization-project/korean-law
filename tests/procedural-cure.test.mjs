import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const binary = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const records = ["civil_procedure_act", "administrative_litigation_act"]
  .flatMap(name => JSON.parse(readFileSync("tests/vectors/" + name + ".json", "utf8")));
const yes = {kind:"proved", std:"highProbability"};
const no = {...yes, kind:"disproved"};
const unresolved = {...yes, kind:"unproven", burdenBearer:"thirdParty"};
const layers = ["epistemic", "adjudicative", "pleadingClosure"];

function assess(vectorId, asOf, facts, events = {}, slots = {}) {
  const input = structuredClone(records.find(r => r.vectorId === vectorId).request);
  input.timeline.asOf = asOf;
  Object.assign(input.facts, facts);
  Object.assign(input.timeline.events, events);
  Object.assign(input.slotInputs, slots);
  const out = JSON.parse(execFileSync(binary, [], {input:JSON.stringify(input)+"\n", maxBuffer:8e6}));
  assert.equal(out.error, undefined);
  return {
    rule: id => out.rules["RULE-" + id],
    claim: name => out.judgments.find(row => row.key.args[0] === "procedural_cure_" + name)
  };
}

test("one act cannot borrow a different procedure to escape its failed conditions", () => {
  const civil = assess("CIVPROC_CURE", "2026-12-16", {curePartyAbroadAtRemoval:false});
  const both = assess("AL_8_CURE", "2026-12-04", {civilPeremptoryMissed:true},
    {civilPeremptoryLastDay:"2026-11-16"}, {"AL-SLOT-8-CURE":no});
  const contested = assess("AL_8_CURE", "2026-12-04", {civilPeremptoryMissed:true},
    {civilPeremptoryLastDay:"2026-11-16"});
  for (const layer of layers) {
    assert.equal(civil.rule("CIVPROC-173-1")[layer], "false");
    assert.equal(civil.rule("AL-8-2-CURE-APPLIED")[layer], "false");
    assert.equal(civil.claim("available")[layer], "false");
    assert.equal(civil.claim("excludes_court_adjustment")[layer], "true");
    for (const result of [both, contested]) {
      for (const rule of ["CIVPROC-173-1", "CIVPROC-173-2", "AL-8-2-CURE-APPLIED", "AL-8-2-EXCLUSION-APPLIED"])
        assert.equal(result.rule(rule)[layer], "false", rule + " " + layer);
      assert.equal(result.claim("available")[layer], "false");
      assert.equal(result.claim("excludes_court_adjustment")[layer], "false");
    }
  }
});

test("an assertion of no filing cannot hide an earlier or same-day recorded filing", () => {
  const asOf = "2026-12-04";
  for (const [date, expected] of [
    [undefined,"true"], ["2026-10-01","false"], ["2026-12-01","false"],
    [asOf,"false"], ["2026-12-05","true"]
  ]) {
    const row = assess("AL_8_CURE", asOf, {annulmentFiled:false}, {annulmentFilingDate:date});
    assert.equal(row.rule("AL-8-2-CURE-APPLIED").epistemic, expected, String(date));
  }
});

test("failure to prove an extension cannot prove the period elapsed for another request", () => {
  const day = "2026-10-05";
  for (const [extension, expected] of [[true,"false"], [false,"true"], [undefined,"unknown"], [unresolved,"unknown"]]) {
    const result = assess("AL_31_THIRD", day,
      {adminRetrialShortExtended:extension, adminCureForRetrial:true, adminCureActMissed:true},
      {adminRetrialDate:day, cureObstacleEndedDate:day, adminRetrialShortEnd:"2026-10-06"},
      {"AL-SLOT-8-CURE":yes, "CIVPROC-173-UNAVOIDABLE":yes});
    for (const rule of ["AL-31-2-FILED-LATE", "AL-8-2-CURE-APPLIED"])
      for (const layer of layers) {
        const value = result.rule(rule)[layer];
        assert.equal(value,expected,rule+" "+layer);
      }
  }
});
