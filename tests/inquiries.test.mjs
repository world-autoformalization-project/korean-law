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
  for(const out of [full,viaCli]) {
    const path=out.judgments.flatMap(j=>j.paths).find(p=>p.rule==="RULE-HL-2");
    const request=path.evidenceReferences.find(e=>e.reference.key==="housingUseDisputed");
    assert.deepEqual(request.reference,{kind:"inquiry",key:"housingUseDisputed",present:true,requested:true});
  }
});

test("a later hearing cannot supply earlier notice authority, but retrospective disclosure can",()=>{
  const receipt="2026-01-31", later="2026-02-01";
  const req={
    facts:{...facts,housingUseDisputed:true,tenantSentTerminationNotice:true,
      renewedByImpliedRenewal:true,renewedByDemand:false},
    slotInputs:both
  };
  for(const cli of [false,true]) {
    const check=(timing,expected)=>{
      const out=run({...req,timeline:{...base.timeline,events:{terminationNoticeReceiptDate:receipt},...timing}},cli);
      assert.equal(out.error,undefined);
      assert.equal(out.rules["RULE-HL-2"].epistemic,"true");
      const t=out.transitions.find(t=>t.rule==="RULE-HL-6_2-1");
      assert.deepEqual([t.power,t.exercise,t.valid,t.effective],[expected,"true",expected,expected]);
    };
    check({evidenceFrom:{housingUseDisputed:later}},"unknown");
    check({evidenceFrom:{housingUseDisputed:receipt},disclosed:{housingUseDisputed:later}},"true");
  }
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

test("sensitivity and explicit trials require the same inquiry as a submitted assessment",()=>{
  const rule="RULE-HL-11";
  const query={rule,slots:[temporary]};
  for(const record of [{},{facts:{...facts,housingUseDisputed:false}},
    {facts:{...facts,housingUseDisputed:true},
     timeline:{...base.timeline,disclosed:{housingUseDisputed:"2026-06-02"}}}]) {
    const out=run({...record,sensitivity:rule});
    assert.equal(group(out).requested,false);
    assert.equal(out.sensitivity.current,"unknown");
    assert.equal(out.sensitivity.status,"UNRESOLVED");
    for(const k of [residential,temporary]) {
      assert.ok(!out.sensitivity.slots.includes(k));
      assert.ok(!out.sensitivity.critical.includes(k));
    }
    assert.match(run({...record,slotAnalysis:query}).error,/requires explicit context/);
    assert.match(run({...record,slotAnalysis:{...query,assignments:[]}},true).error,
      /requires explicit context/);
  }
  const active=run({inquiries:[residential],sensitivity:rule,slotAnalysis:query},true);
  assert.equal(active.sensitivity.current,"unknown");
  assert.equal(active.sensitivity.status,"CONTINGENT_ON_SLOTS");
  assert.deepEqual(active.sensitivity.critical,[temporary]);
  assert.equal(active.slotAnalysis.accepted,2);
  assert.deepEqual(new Set(group(active).unanswered),new Set([residential,temporary]));
});
