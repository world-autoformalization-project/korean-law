import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const cases = JSON.parse(readFileSync("tests/vectors/civil_code.json","utf8"));
const fixture = id => structuredClone(cases.find(v => v.vectorId === id).request);
const minor = () => fixture("CIVIL_CAPACITY_MINOR");
const evaluate = req => JSON.parse(execFileSync("rust/target/debug/lexctl"+(process.platform==="win32"?".exe":""),["eval"],{
  input: JSON.stringify(req)+"\n", encoding:"utf8", maxBuffer: 8*1024*1024
})).rules;
const ground = "RULE-CIVIL-5-2";
test("age at the act controls the change of edition and needs a dated act",()=>{
  const req = minor();
  req.facts.completedCivilAgeAtAct = 19;
  req.timeline.events.civilActDate = "2013-06-30";
  const old = evaluate(req);
  assert.equal(old["RULE-CIVIL-4-1960"].epistemic,"false");
  assert.equal(old[ground],undefined);
  req.timeline.events.civilActDate = "2013-07-01";
  const current = evaluate(req);
  assert.equal(current["RULE-CIVIL-4-2013"].epistemic,"true");
  assert.equal(current[ground].epistemic,"false");
  delete req.timeline.events.civilActDate;
  assert.equal(evaluate(req)[ground].epistemic,"unknown");
});
test("consent, exceptions, permission and deemed majority each defeat the minority ground",()=>{
  assert.equal(evaluate(minor())[ground].epistemic,"true");
  for(const key of Object.keys(minor().facts).filter(k=>k!=="completedCivilAgeAtAct")){
    const req = minor();
    if (key === "dispositionPermissionAtAct") {
      req.slotInputs["CIVIL-SLOT-DISPOSITION-SCOPE"] = {kind:"proved",std:"highProbability"};
    }
    req.facts[key] = true;
    assert.equal(evaluate(req)[ground].epistemic,"false",key);
    delete req.facts[key];
    assert.equal(evaluate(req)[ground].epistemic,"unknown",key);
    const outcome = burdenBearer => {
      req.facts[key] = {kind:"unproven",std:"highProbability",burdenBearer};
      return evaluate(req)[ground].pleadingClosure;
    };
    assert.equal(outcome("$opponent"),outcome("$proponent"),key);
  }
});
test("neither deception exclusion defeats an independently established fraud ground",()=>{
  for(const id of Object.keys(minor().slotInputs)){
    const req = minor();
    delete req.slotInputs[id];
    assert.equal(evaluate(req)[ground].epistemic,"unknown");
    const fraud = fixture("CIVIL_THIRD_PARTY_FRAUD");
    Object.assign(fraud.facts,req.facts);
    Object.assign(fraud.slotInputs,req.slotInputs,{[id]:{kind:"proved",std:"highProbability"}});
    const rules = evaluate(fraud);
    assert.equal(rules[ground].epistemic,"false");
    for(const n of ["110-1","140","141"]) assert.equal(rules["RULE-CIVIL-"+n].epistemic,"true",n);
  }
});

test("the former combined assertion does not decide either question", () => {
  const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
  const input = JSON.stringify({timeline:{asOf:"2026-06-01"},facts:{dispositionWithinPermission:true}}) + "\n";
  assert.match(JSON.parse(execFileSync(exe, [], {input})).error, /retired fact: dispositionWithinPermission/);
});
