import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
export const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const examples = JSON.parse(readFileSync("tests/vectors/republic_of_korea.json"));
const example = id => examples.find(v => v.vectorId === id).request;
export const bill = example("KR_53_REVOTE");
export const pending = example("KR_65_PENDING");
export const decided = example("KR_113_REMOVAL");
export const appointment = example("KR_71_APPOINT");
export const roll = classes => ({openWorld:false,
  rows:classes.map((kind,i)=>({id:"m"+i,class:kind,included:true}))});
export const patch = (req,{facts,events,asOf,rosters}={}) => ({
  ...req,facts:{...req.facts,...facts},rosters:{...req.rosters,...rosters},
  timeline:{asOf:asOf ?? req.timeline.asOf, events:{...req.timeline.events,...events}}
});
export function check(req,expected) {
  const out = JSON.parse(execFileSync(cli,["eval"],{
    input:JSON.stringify(req)+"\n",encoding:"utf8",maxBuffer:4*1024*1024
  }));
  assert.equal(out.error,undefined);
  for (const [id,v] of Object.entries(expected)) {
    const r=out.rules[id.startsWith("RULE-") ? id : "RULE-KR-"+id];
    for (const layer of ["epistemic","adjudicative","pleadingClosure"])
      assert.equal(r[layer],String(v),id+" "+layer);
  }
  return out;
}
