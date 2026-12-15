import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { test } from "node:test";

const ext = process.platform === "win32" ? ".exe" : "";
const lean = "lean/.lake/build/bin/lexkernel" + ext;
const cli = "rust/target/debug/lexctl" + ext;
const record = { timeline:{asOf:"2026-06-01"}, facts:{} };
const row = { ...record, id:"r", scope:"s" };
const evidence = { kind:"proved", std:"highProbability" };
function run(exe, args, requests) {
  const result = execFileSync(exe,args, {
    input:requests.map(q=>JSON.stringify(q)).join("\n")+"\n", encoding:"utf8",maxBuffer:16e6
  });
  const rows = result.trim().split(/\r?\n/).map(s=>JSON.parse(s));
  assert.equal(rows.length,requests.length);
  return rows;
}

test("both entry points reject discarded channels before an adapter can annotate them",()=>{
  const rejected = [
    ...["inquirie","roleBindings","id","scope","executionMode","overlays","dispute","openWorld"]
      .map(k=>({...record,[k]:true})),
    ...["proved","disproved"].flatMap(kind => [false, null, "", "court"].flatMap(burdenBearer => {
      const reported = {...evidence,kind,burdenBearer};
      return [
        {...record,facts:{leaseEnded:reported}},
        {...record,slotInputs:{"HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE":reported}},
        {relations:[{...row,facts:{leaseEnded:reported}}]},
      ];
    })),
    {...record, facts:{leaseEnded:{...evidence,kind:"unproven"}}},
    {...record, slotInputs:{"HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE":{...evidence,sourceTier:"judicial"}}},
    {...record, stipulatedJudgments:[{key:{kind:"institutionalFact",predicateId:"a",args:[],basis:"law"},value:"true"}]},
    {...record, stipulatedJudgments:[{key:{kind:"institutionalFact",predicateId:"a",args:[]},value:"true",authority:"court"}]},
    ...["relations","joint","sensitivity","pathQuery","rosterAnalysis","ruleIds","grounding","normReview"]
      .map(k=>({relations:[{...row,[k]:[]}]})),
    {relations:[row],inquiries:"all"}, {relations:[row],...record},
    {relations:[{...row,roleBindings:{"  ":"person"}}]}
  ];
  // Open factual observations can still be used by interpretation adapters.
  const requests = [...rejected,{...record,facts:{externalObservation:true}}];
  const baseline = run(lean,[],requests);
  const errors = results => results.slice(0,-1).map((r,i)=>{
    assert.deepEqual(Object.keys(r),["error"],JSON.stringify(rejected[i]));
    return r.error;
  });
  const expected = errors(baseline);
  const stipulationErrors = expected.filter((_,i)=>rejected[i].stipulatedJudgments);
  assert.match(stipulationErrors[0], /stipulation key field/);
  assert.match(stipulationErrors[1], /stipulation field/);
  assert.ok(baseline.at(-1).rules);
  for(const args of [["eval"],["eval","--explore"]]){
    const output = run(cli,args,requests);
    assert.deepEqual(errors(output),expected);
    assert.ok(output.at(-1).rules);
  }
});

test("fixture slicing stays explicit and cannot make unknown channels legal",()=>{
  const testCase = {...record,ruleIds:["RULE-CIVIL-618"]};
  const [slice,bad] = run(lean,["--fixture"],[testCase,{...testCase,executionMode:"strict"}]);
  assert.deepEqual(Object.keys(slice.rules),testCase.ruleIds);
  assert.ok(bad.error);
  assert.match(run(lean,[],[testCase])[0].error,/fixture/);
});
