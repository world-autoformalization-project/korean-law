import assert from "node:assert/strict";
import { test } from "node:test";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cli = "rust/target/debug/lexctl" + (process.platform==="win32"?".exe":"");
const example = JSON.parse(readFileSync("tests/vectors/civil_code.json"))
  .find(v => v.vectorId === "CIVIL_PRIOR_LOSS").request;
const run = change => {
  const c = structuredClone(example);
  change(c);
  const result = JSON.parse(execFileSync(cli,["eval"],{input:JSON.stringify(c)+"\n",encoding:"utf8"}));
  assert.equal(result.error,undefined);
  return n => result.rules["RULE-CIVIL-"+n];
};
const sole = "1010-1-SOLE-LOSS-PRIOR";
const special = "ADD-21454-2";
test("Act 21454 separates commencement, opening, conduct and legal loss",()=>{
  for (const [opening,expected] of [["2024-04-24","false"],["2024-04-25","true"],["2026-03-16","true"],["2026-03-17","false"],[undefined,"unknown"]]){
    const r = run(c=>c.timeline.events.successionOpeningDate=opening);
    assert.equal(r(special).epistemic,expected);
    assert.equal(r(sole).epistemic,expected);
    if(opening==="2026-03-17") assert.equal(r("1010-1-SOLE").epistemic,"true");
  }
  for(const [date,expected] of [["2026-03-16","true"],["2026-03-17","false"],[undefined,"unknown"]]){
    const r=run(c=>c.timeline.events.civilLossConductDate=date);
    assert.equal(r(special).epistemic,expected);
    assert.equal(r(sole).epistemic,expected);
  }
  const old=run(c=>{c.timeline.asOf="2026-03-16";delete c.rosters});
  assert.equal(old(special),undefined);
  const noLoss=run(c=>Object.assign(c.facts,{predecessorLostRight1004_2:false,predecessorDisqualified1004:true}));
  assert.equal(noLoss(special).epistemic,"true");
  assert.equal(noLoss(sole).epistemic,"false");
  const unrecorded=run(c=>c.timeline.recorded={civilLossConductDate:"2026-07-01"});
  assert.equal(unrecorded(special).epistemic,"unknown");
  assert.equal(run(c=>delete c.slotInputs)(sole).epistemic,"unknown");
});
test("only the loss branch can allocate prior shares, with no implied spouse eligibility",()=>{
  const rows=c=>c.rosters.civilSubstitutes.rows;
  const r=run(()=>{});
  assert.equal(r("1001"),undefined);
  assert.deepEqual(r(sole).shares[0].lower,{numerator:1,denominator:1});
  const joint=run(c=>rows(c).push({id:"B",class:"descendant",included:true}));
  assert.equal(joint(sole).shares,undefined);
  assert.deepEqual(joint("1010-2-LOSS-PRIOR").shares.map(x=>x.lower),Array(2).fill({numerator:2,denominator:4}));
  const extra=run(c=>rows(c).push({id:"S",class:"spouse",included:true}));
  assert.equal(extra(sole).shares,undefined);
  assert.equal(extra("1010-2-LOSS-PRIOR").shares,undefined);
});
