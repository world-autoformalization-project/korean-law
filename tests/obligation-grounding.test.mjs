import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const ext=process.platform==="win32"?".exe":"";
const targets=[["lean/.lake/build/bin/lexkernel"+ext,[]],["rust/target/debug/lexctl"+ext,["eval"]]];
function record(name,id) {
  return JSON.parse(readFileSync("tests/vectors/"+name+".json")).find(v=>v.vectorId===id).request;
}
const revote=record("republic_of_korea","KR_53_REVOTE");
const appointment=record("republic_of_korea","KR_71_APPOINT");
const reconsider=record("administrative_litigation_act","AL_30_PROCEDURE");
const ground=(profile,rows)=>({profile,scope:"case/1",bindings:rows.map(([role,kind,id])=>({role,kind,id}))});
const bill=id=>ground("legislation",[["government","party","G"],["bill","action",id]]);
const seat=ground("appointment",[
  ["justiceAppointment","action","appointment-1"],["justiceSeat","scope","vacancy-2"],
  ["candidate","party","candidate-3"]]);
const application=ground("administrativeJudgment",[
  ["disposition","action","old"],["part","scope","part"],["judicialAct","action","order"],
  ["boundAgency","party","B"],["laterDisposition","action","new"],["priorApplication","action","petition"],
  ["agency","party","A"],["applicant","party","C"],["thirdParty","party","D"]]);
const find=(row,id)=>row.obligations.find(d=>d.rule==="RULE-"+id);

for (const [exe,args] of targets) {
  function evaluate(...cases) {
    const input=cases.map(c=>JSON.stringify(c)).join("\n")+"\n";
    const results=execFileSync(exe,args,{input,encoding:"utf8",maxBuffer:32*1024*1024})
      .trim().split(/\r?\n/).map(line=>JSON.parse(line));
    for (const row of results) assert.equal(row.error,undefined);
    return results;
  }
  test(exe+" preserves the same bill on accrual, revote, release and performance",()=>{
    const ids=["B","B/2"];
    const rows=evaluate(revote,...ids.map(id=>({...revote,grounding:bill(id)})));
    const suffixes=["1","4-DUTY","6","6-SPEAKER"];
    for (const suffix of suffixes) {
      const path="KR-53-"+suffix;
      const base=find(rows[0],path);
      assert.equal(base.objectId,"bill");
      for (const [i,id] of ids.entries()) {
        const d=find(rows[i+1],path);
        assert.equal(d.objectId,id);
        assert.deepEqual(d.duty.scopes[0].instance,["case/1",id]);
        for (const key of ["created","outstanding","released","discharged","violated","triggerDate"])
          assert.equal(d[key],base[key]);
        for (const act of [...d.performances,...d.releases])
          assert.deepEqual(act.path.key.args[1].slice(1),["caseScope","scope","case/1","bill","action",id]);
        if (d.violation) assert.equal(d.violation.key.args[1].at(-1),id);
      }
    }
    assert.equal(find(rows[1],"KR-53-4-DUTY").discharged,"true");
  });
  test(exe+" distinguishes a seat, an appointment and a prior application across dates",()=>{
    const [a,b,c,d]=evaluate({...appointment,grounding:seat},{...reconsider,grounding:application},
      {...reconsider,grounding:application,timeline:{...reconsider.timeline,asOf:"2026-09-07"}},
      {...reconsider,grounding:bill("unrelated")});
    const appointed=find(a,"KR-111-3-DUTY");
    assert.equal(appointed.objectId,"vacancy-2");
    assert.deepEqual(appointed.duty.scopes[0].instance,["case/1","appointment-1"]);
    assert.equal(appointed.discharged,"true");
    for (const item of [b,c]) {
      const debt=find(item,"AL-30-2-DUTY");
      assert.equal(debt.objectId,"petition");
      assert.equal(debt.triggerDate,"2026-09-01");
      assert.deepEqual(debt.duty.scopes[0].instance,["case/1","petition"]);
      assert.equal(debt.discharged,item===b?"true":"false");
    }
    assert.equal(find(d,"AL-30-2-DUTY").objectId,"priorApplication");
  });
}
