import { test } from "node:test";
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { join } from "node:path";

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
  assert.ok(sheet.focus.comparison.includes("모듈 "+sheet.focus.module));
  assert.ok(sheet.focus.trace.length>0 && sheet.directExamples.length>0);
  assert.notEqual(run(ruleId,sheet).status,0);
  Object.assign(sheet.annotation,{decision:"needsChanges",reviewer:"fixture",rationale:"test-only objection"});
  const checked = run(ruleId,sheet);
  assert.equal(checked.status,0,checked.stderr);
  const out = JSON.parse(checked.stdout);
  assert.equal(out.annotation.decision,"needsChanges");
  assert.equal(out.identityVerified,false);
  assert.equal(out.signatureVerified,false);
  assert.equal(out.recorded,false);
  assert.notEqual(run("RULE-CIVIL-5-1",sheet).status,0);
  for (const mutate of [
    s=>s.focus.rule.pre=null, s=>s.focus.source.verbatimText+="!",
    s=>s.focus.trace.pop(), s=>s.directExamples.pop(),s=>s.contextSha256="old",
    s=>s.annotation.reviewer=" ",s=>s.annotation.decision="approved",s=>s.approved=true,
    s=>s.annotation.reviewedOn="2026-02-29",s=>s.annotation.evidence="citation without date"
  ]) {
    const altered = structuredClone(sheet);
    mutate(altered);
    assert.notEqual(run(ruleId,altered).status,0);
  }
});

test("the review queue covers every outstanding rule and exports an editable UTF-8 copy",t=>{
  const result = run("--queue");
  assert.equal(result.status,0,result.stderr);
  const queue = JSON.parse(result.stdout);
  const report = JSON.parse(readFileSync("reports/harness_report.json","utf8"));
  const counts = report.humanReviewCounts;
  assert.equal(Object.values(counts).reduce((sum,n)=>sum+n,0),report.rules);
  assert.equal(queue.length,report.rules-counts.approved);
  assert.equal(new Set(queue.map(item=>item.ruleId)).size,queue.length);
  assert.equal(report.humanReview,queue.length ? "pending" : "approved");
  const md = readFileSync("reports/review_queue.md","utf8");
  for(const row of queue){
    assert.ok(md.includes(row.export));
    assert.notEqual(row.status,"approved");
  }
  const dir=mkdtempSync("rust/target/review-export-");
  t.after(()=>rmSync(dir,{recursive:true,force:true}));
  const id=queue[0]?.ruleId ?? "RULE-CIVIL-5-2";
  const path=join(dir,"draft.json");
  const exportDraft=()=>spawnSync(command,["review",id,"--export",path],{encoding:"utf8"});
  const exported=exportDraft();
  assert.equal(exported.status,0,exported.stderr);
  assert.notEqual(exportDraft().status,0);
  const draft=JSON.parse(readFileSync(path,"utf8"));
  assert.equal(draft.focus.rule.id,id);
  assert.equal(draft.annotation.decision,"pending");
  assert.match(draft.contextSha256,/^[a-f0-9]{64}$/);
  assert.equal(draft.schema,"review/2");
});
