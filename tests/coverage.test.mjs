import {readFileSync} from "node:fs";
import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";

const exe = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
function evaluate(date, depositWon, opposition = true, later = false) {
  const request = {
    timeline: { asOf: "2026-10-01", events: { earliestMortgageDate: date } },
    facts: { region: "seoul", depositWon, houseValueWon: 210000000,
      subsequentToLeaseholdRegOrder: later,
      hasOpposingPowerBeforeAuctionReg: opposition, withinDecreeSmallTenantThreshold: false }
  };
  return JSON.parse(execFileSync(exe, ["eval"], {input: JSON.stringify(request)+"\n", encoding:"utf8"}));
}

test("missing historical evidence is distinct from failing a covered threshold", () => {
  for (const [date, amount, expected] of [
    ["2020-06-01",50000000,"unknown"], ["2021-05-10",50000000,"unknown"],
    ["2021-05-11",50000000,"true"], ["2023-02-20",160000000,"false"],
    ["2023-02-21",160000000,"true"]
  ]) {
    const out = evaluate(date, amount);
    assert.equal(out.error, undefined);
    const j = out.judgments.find(j => j.key.args[0] === "decree_threshold_met");
    for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
      assert.equal(j[layer],expected,date+" "+layer);
      assert.equal(out.rules["RULE-HL-8-1"][layer],expected);
    }
    assert.equal(j.stipulated,null);
    assert.equal(j.paths.length,expected === "unknown" ? 0 : 1);
    assert.equal(out.coverageGaps.length,expected === "unknown" ? 1 : 0);
    if (expected === "unknown") {
      assert.deepEqual(out.coverageGaps[0].key,j.key);
      assert.equal(out.coverageGaps[0].excludedSourceVersions.length,2);
      assert.equal(out.rules["RULE-HL-8-1"].effect,null);
    }
  }
});

test("an independently false prerequisite still defeats an uncovered claim", () => {
  const out = evaluate("2020-01-02",50000000,false);
  assert.equal(out.rules["RULE-HL-8-1"].epistemic,"false");
  assert.equal(out.coverageGaps.length,1);
});

test("threshold is an independent judgment even when the right is excluded", () => {
  for (const [year,date] of [[2021,"2021-05-11"],[2023,"2023-02-21"]]) {
    const out = evaluate(date,50000000,false);
    const threshold = out.judgments.find(j => j.key.args[0] === "decree_threshold_met");
    assert.deepEqual(threshold.paths.map(p => p.rule),["RULE-HL-DEC-11-"+year]);
    for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
      assert.equal(threshold[layer],"true");
      assert.equal(out.rules["RULE-HL-8-1"][layer],"false");
      assert.equal(out.rules["RULE-HL-DEC-10-11-"+year][layer],"false");
    }
  }
});

test("a later tenancy blocks the right while the numerical criterion still holds", () => {
  const out = evaluate("2023-02-21",50000000,true,true);
  assert.equal(out.judgments.find(j => j.key.args[0] === "decree_threshold_met").epistemic,"true");
  assert.equal(out.rules["RULE-HL-8-1"].pleadingClosure,"false");
  assert.equal(out.rules["RULE-HL-DEC-10-11-2023"].pleadingClosure,"false");
});

test("a missing non-table edition leaves both the public power and named grant open", () => {
  const {request} = JSON.parse(readFileSync("tests/vectors/civil_code.json","utf8"))
    .find(v=>v.vectorId==="CIVIL_THIRD_PARTY_FRAUD");
  const run = date => {
    request.timeline.events.civilActDate = date;
    return JSON.parse(execFileSync(exe,["eval"],{input:JSON.stringify(request)+"\n",encoding:"utf8"}));
  };
  const before = run("2026-03-16");
  const gap = before.coverageGaps.find(g=>g.excludedSourceVersions.includes("CIVIL-ART-140"));
  const byOrigin = id => before.supportGaps.find(g => g.producer === "RULE-CIVIL-" + id);
  assert.equal(before.supportGaps.length,3);
  assert.deepEqual(byOrigin("140"),{key:gap.key,producer:"RULE-CIVIL-140"});
  for (const [id, cause] of [["109-1","MISTAKE"],["110-1","INDUCEMENT"]]) {
    const key = byOrigin(id).key;
    assert.equal(key.args[0],"typed/v1");
    assert.equal(key.args[1][6],cause);
    assert.equal(key.args[1][9],"CIVIL-ART-" + id);
  }
  const power = before.judgments.find(j=>JSON.stringify(j.key)===JSON.stringify(gap.key));
  for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
    assert.equal(power[layer],"unknown");
    assert.equal(before.rules["RULE-CIVIL-142"][layer],"unknown");
    assert.equal(before.rules["RULE-CIVIL-141"][layer],"unknown");
  }
  const active = run("2026-03-17");
  assert.deepEqual(active.supportGaps,[]);
  assert.equal(active.rules["RULE-CIVIL-141"].epistemic,"true");
});
