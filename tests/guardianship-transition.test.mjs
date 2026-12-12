import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const id = "RULE-CIVIL-ADD-10429-";
const events = ["civil10429AdultGuardianship","civil10429LimitedGuardianship",
  "civil10429SpecificGuardianship","civil10429SupervisorAppointed"];
const prior = {interdictedAt10429Commencement:true};
const none = Object.fromEntries(events.map(k=>[k,false]));

function run(asOf,facts,date,procedure="civilPleading",recorded) {
  const timeline={asOf,events:{civil10429FirstEventDate:date}};
  if (recorded) timeline.recorded={civil10429FirstEventDate:recorded};
  const input=JSON.stringify({timeline,facts,procedure})+"\n";
  const out=JSON.parse(execFileSync(cli,["eval"],{input,encoding:"utf8"}));
  assert.equal(out.error,undefined);
  return out.rules;
}

function check(rules,continues,lapsed) {
  for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
    assert.equal(rules[id+"1"][layer],"true");
    assert.equal(rules[id+"2-1"][layer],String(continues));
    assert.equal(rules[id+"2-2"][layer],String(lapsed));
  }
}

test("commencement and five-year sunset use statutory dates",()=>{
  assert.equal(run("2013-06-30",prior)[id+"1"],undefined);
  check(run("2013-07-01",{...prior,...none}),true,false);
  check(run("2018-06-30",{...prior,...none}),true,false);
  check(run("2018-07-01",prior),false,true);
  check(run("2026-06-01",{quasiInterdictedAt10429Commencement:true}),false,true);
  check(run("2026-06-01",{}),false,"unknown");
  check(run("2026-06-01",{interdictedAt10429Commencement:false,
    quasiInterdictedAt10429Commencement:false}),false,false);
});

test("each statutory event ends the old declaration prospectively",()=>{
  for (const key of events) {
    const facts={...prior,[key]:true};
    check(run("2016-04-29",facts,"2016-04-30"),true,false);
    check(run("2016-04-30",facts,"2016-04-30"),false,true);
  }
  check(run("2013-07-01",{...prior,[events[3]]:true},"2013-07-01"),false,true);
  check(run("2013-07-01",{...prior,[events[3]]:true},"2013-06-30"),true,false);
});

test("omitted or later-recorded events do not establish absence",()=>{
  for (const procedure of ["civilPleading","openRecord"]) {
    check(run("2016-04-30",prior,undefined,procedure),"unknown","unknown");
    const facts={...prior,[events[0]]:true};
    check(run("2016-04-30",facts,undefined,procedure),"unknown","unknown");
    check(run("2016-04-30",facts,"2016-04-30",procedure,"2016-05-01"),"unknown","unknown");
    check(run("2016-05-01",facts,"2016-04-30",procedure,"2016-05-01"),false,true);
  }
});
