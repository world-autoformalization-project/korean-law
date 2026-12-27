import { test } from "node:test";
import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { availableParallelism } from "node:os";

const ext = process.platform === "win32" ? ".exe" : "";
async function batch(requests, adapted) {
  const program = (adapted ? "rust/target/debug/lexctl" : "lean/.lake/build/bin/lexkernel") + ext;
  const lines = await new Promise((resolve, reject) => {
    const child = execFile(program, adapted ? ["eval"] : [],
      {encoding:"utf8", maxBuffer:32*1024*1024, windowsHide:true},
      (err, stdout) => err ? reject(err) : resolve(stdout));
    child.stdin.once("error", reject);
    child.stdin.end(requests.map(x => JSON.stringify(x)).join("\n")+"\n");
  });
  return lines.trim().split(/\r?\n/).map(s => JSON.parse(s));
}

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
const size = partitions.length+1;
async function verify(groups) {
  const requests = groups.flat();
  const direct = await batch(requests,false);
  const cli = await batch(requests,true);
  assert.equal(cli.length,requests.length);
  assert.equal(direct.length,requests.length);
  for (const [i,result] of direct.entries()) {
    assert.equal(result.error,undefined);
    assert.equal(cli[i].error,undefined);
    assert.deepEqual(cli[i].allocations,result.allocations);
    assert.deepEqual(cli[i].groups,result.groups);
    const families = i%size === 0 ? "abc" : partitions[i%size-1];
    const members = [...new Set(families)].map(key =>
      [...families].map((value,j) => value === key ? "ABC"[j] : "").join(""));
    assert.deepEqual(result.groups.map(g => [...g.members].sort().join("")).sort(), members.sort());
    assert.deepEqual(result.allocations.map(a => a.id).sort(),result.groups.map(g => g.id).sort());
    const partial = direct[i-i%size];
    assert.deepEqual(partial.allocations.map(a => a.id).sort(),["A","B","C"]);
    for (const {id,lo,hi} of partial.allocations) {
      const refined = result.allocations.find(a=>a.id===id) ?? {lo:0,hi:0};
      assert.ok(lo<=refined.lo && refined.hi<=hi,JSON.stringify({request:requests[i],id,lo,hi,refined}));
    }
  }
  return direct.length;
}

test("every closed three-member refinement stays inside the partial allocation", async () => {
  const groups = [];
  for (const amounts of [[1,1,1],[90e6,75e6,1],[180e6,1,15e6]]) {
    for (let mask=0;mask<8;mask++) {
      groups.push([[null,null,null],...partitions].map(family => household(amounts,mask,family)));
    }
  }

  // One partial observation and all its refinements stay in one process.
  // Reserve a CPU for the other scenario files. On a small runner use one stream.
  const workers = Math.min(4, Math.max(1,availableParallelism()-1));
  const width = Math.ceil(groups.length/workers);
  const jobs = [];
  for (let i=0; i<groups.length; i+=width) jobs.push(verify(groups.slice(i,i+width)));
  const counts = await Promise.all(jobs);
  assert.equal(counts.reduce((total,count) => total+count,0),144);
});
