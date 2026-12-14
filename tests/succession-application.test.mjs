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
test("the amendment clock stays independent of the opening and the conduct",()=>{
  const paths=[special,"1001-LOSS-PRIOR","1010-1-LOSS-PRIOR",sole];
  for (const [recorded,expected] of [["2026-03-17","true"],["2026-03-18","unknown"]]) {
    const r=run(c=>{
      c.timeline.asOf="2026-03-17";
      c.timeline.recorded={successionOpeningDate:recorded};
    });
    for (const id of paths) {
      assert.equal(r(id).anchor,"2026-03-17");
      assert.equal(r(id).anchorDefaulted,false);
      assert.equal(r(id).epistemic,expected);
    }
    if(expected==="unknown") {
      assert.equal(r(sole).shares,undefined);
      assert.equal(r("1010-1-SOLE").epistemic,"unknown");
    }
  }
  // An unavailable opening cannot overcome affirmative evidence that
  // conduct falls outside the special provision.
  const late=run(c=>{
    delete c.timeline.events.successionOpeningDate;
    c.timeline.events.civilLossConductDate="2026-03-17";
  });
  for (const id of paths) assert.equal(late(id).epistemic,"false");
  // Ordinary post-commencement successions do not need the special slot.
  const ordinary=run(c=>{
    c.timeline.events={successionOpeningDate:"2026-03-17"};
    delete c.slotInputs;
  });
  assert.equal(ordinary("1010-1-SOLE").epistemic,"true");
  for (const id of paths) assert.equal(ordinary(id).epistemic,"false");
});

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
  const outside = run(c=>Object.assign(c.slotInputs["CIVIL-SLOT-LOSS-CONDUCT"],{
    value:false, reason:"기록된 사정을 고려하여 부양의무의 중대한 위반에는 미달한다고 보았다."
  }));
  for (const id of [special,sole]) assert.equal(outside(id).pleadingClosure,"false");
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
