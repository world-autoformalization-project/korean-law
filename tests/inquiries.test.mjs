import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";

const ext=process.platform==="win32"?".exe":"";
const lean="lean/.lake/build/bin/lexkernel"+ext;
const rust="rust/target/debug/lexctl"+ext;
const residential="HL-SLOT-2-RESIDENTIAL", temporary="HL-SLOT-11-TEMPORARY";
const facts={existingHousingLease:true};
const base={facts,timeline:{asOf:"2026-06-01"}};
const assessment=(value,basis,reason)=>({kind:"assessment",value,basis,reason});
const a=assessment(true,"주택임대차보호법 제2조","계약과 점유 기록에 비추어 주거 목적이 인정된다고 보았다.");
const b=assessment(false,"주택임대차보호법 제11조","기간만으로 일시 사용 목적이 명백하다고 볼 수 없다고 보았다.");
const both={[residential]:a,[temporary]:b};
function run(req,cli=false) {
  const out=JSON.parse(execFileSync(cli?rust:lean,cli?["eval"]:[],{
    input:JSON.stringify({...base,...req})+"\n",maxBuffer:16e6}));
  return out;
}
const group=out=>out.inquiryGroups.find(g=>g.questions.includes(residential));

test("an inquiry selects a declared group without supplying either answer",()=>{
  const without=run({});
  assert.equal(group(without).requested,false);
  const empty=run({inquiries:[residential]});
  assert.equal(group(empty).requested,true);
  assert.deepEqual(new Set(group(empty).unanswered),new Set([residential,temporary]));
  for(const layer of ["epistemic","adjudicative","pleadingClosure"])
    assert.equal(empty.rules["RULE-HL-2"][layer],"unknown");
  const full=run({inquiries:[temporary],slotInputs:both});
  assert.deepEqual(group(full).unanswered,[]);
  assert.equal(full.rules["RULE-HL-2"].epistemic,"true");
  const legacy=run({facts:{...facts,housingUseDisputed:true},slotInputs:both});
  assert.deepEqual(full.rules["RULE-HL-2"],legacy.rules["RULE-HL-2"]);
  const viaCli=run({inquiries:"all",slotInputs:both},true);
  assert.equal(viaCli.rules["RULE-HL-2"].epistemic,"true");
  assert.deepEqual(group(viaCli),group(full));
});

test("inquiries preserve disclosure boundaries and reject ambiguous routing",()=>{
  const request={inquiries:[temporary],slotInputs:both,
    timeline:{...base.timeline,disclosed:{[temporary]:"2026-06-02"}}};
  const withheld=run(request);
  assert.deepEqual(group(withheld).unanswered,[temporary]);
  assert.equal(withheld.rules["RULE-HL-2"].epistemic,"unknown");
  const omitted=run({inquiries:[temporary],slotInputs:{[residential]:a}});
  assert.deepEqual(group(withheld),group(omitted));
  for(const inquiries of [[residential,residential],["housingUseDisputed"],["unknown"],true]){
    assert.ok(run({inquiries}).error);
    assert.ok(run({inquiries},true).error);
  }
  for(const v of [true,false,null]){
    assert.match(run({inquiries:[temporary],facts:{...facts,housingUseDisputed:v}}).error,/duplicate inquiry/);
  }
  for(const value of [null,0,"true",{kind:"proved",std:"highProbability"}]){
    assert.match(run({facts:{...facts,housingUseDisputed:value}}).error,/expected boolean inquiry context/);
  }
  assert.match(run({slotInputs:both}).error,/requires explicit context/);
});
