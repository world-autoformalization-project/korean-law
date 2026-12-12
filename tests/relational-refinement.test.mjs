import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const ext = process.platform === "win32" ? ".exe" : "";
const batch = (requests, adapted) => execFileSync(
  (adapted ? "rust/target/debug/lexctl" : "lean/.lake/build/bin/lexkernel") + ext,
  adapted ? ["eval"] : [], {
    input: requests.map(x => JSON.stringify(x)).join("\n")+"\n", encoding:"utf8", maxBuffer:32*1024*1024
  }).trim().split(/\r?\n/).map(s => JSON.parse(s));

function household(amounts, eligibility, family) {
  return {openWorld:false,relations:amounts.map((depositWon,i) => ({
    id:"ABC"[i],scope:"home",roleBindings:{tenant:"p"+i, household:family[i]},
    timeline:{asOf:"2026-01-01",events:{earliestMortgageDate:"2025-01-01"}},
    facts:{depositWon, region:"seoul",houseValueWon:110000000,
      hasOpposingPowerBeforeAuctionReg:!!(eligibility & (1<<i)), subsequentToLeaseholdRegOrder:false}
  }))};
}

// Five partitions of three rows. Every refined award belongs inside the
// corresponding interval before the membership observation. A merged-away
// row is no longer a separate recipient and has zero independent award.
const partitions = ["abc","aab","aba","abb","aaa"];
test("every closed three-member refinement stays inside the partial allocation", () => {
  const requests = [];
  for (const amounts of [[1,1,1],[90e6,75e6,1],[180e6,1,15e6]]) {
    for (let mask=0;mask<8;mask++) {
      requests.push(household(amounts,mask,[null,null,null]));
      for (const family of partitions) requests.push(household(amounts,mask,family));
    }
  }
  const direct = batch(requests,false);
  const cli = batch(requests,true);
  assert.equal(cli.length,requests.length);
  assert.equal(direct.length,requests.length);
  for (const [i,result] of direct.entries()) {
    assert.equal(result.error,undefined);
    assert.equal(cli[i].error,undefined);
    assert.deepEqual(cli[i].allocations,result.allocations);
    assert.deepEqual(cli[i].groups,result.groups);
    const partial = direct[i-i%6];
    for (const {id,lo,hi} of partial.allocations) {
      const refined = result.allocations.find(a=>a.id===id) ?? {lo:0,hi:0};
      assert.ok(lo<=refined.lo && refined.hi<=hi,JSON.stringify({i,id,lo,hi,refined}));
    }
  }
});
