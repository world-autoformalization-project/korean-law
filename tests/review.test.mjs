import { test } from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";

const command = "rust/target/debug/lexctl"+(process.platform==="win32"?".exe":"");
const run = (id, sheet) => spawnSync(command,["review",id,...(sheet?["--check"]:[])],{
  encoding:"utf8",input:sheet?JSON.stringify(sheet):undefined
});

test("external comparison binds the exact text, trace, assumptions and examples",()=>{
  const ruleId = "RULE-CIVIL-5-2";
  const result = run(ruleId);
  assert.equal(result.status,0,result.stderr);
  const sheet = JSON.parse(result.stdout);
  assert.equal(sheet.annotation.decision,"pending");
  assert.ok(sheet.focus.comparison.includes(sheet.focus.source.verbatimText));
  assert.ok(sheet.focus.trace.length>0 && sheet.directExamples.length>0);
  assert.notEqual(run(ruleId,sheet).status,0);
  Object.assign(sheet.annotation,{decision:"needsChanges",reviewer:"fixture",rationale:"test-only objection"});
  const checked = run(ruleId,sheet);
  assert.equal(checked.status,0,checked.stderr);
  const out = JSON.parse(checked.stdout);
  assert.equal(out.annotation.decision,"needsChanges");
  assert.equal(out.identityVerified,false);
  assert.equal(out.humanReview,"pending");
  assert.notEqual(run("RULE-CIVIL-5-1",sheet).status,0);
  for (const mutate of [
    s=>s.focus.rule.pre=null, s=>s.focus.source.verbatimText+="!",
    s=>s.focus.trace.pop(), s=>s.directExamples.pop(),s=>s.contextSha256="old",
    s=>s.annotation.reviewer=" ",s=>s.annotation.decision="approved",s=>s.approved=true
  ]) {
    const altered = structuredClone(sheet);
    mutate(altered);
    assert.notEqual(run(ruleId,altered).status,0);
  }
});
