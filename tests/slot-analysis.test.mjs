import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const exe = process.platform === "win32" ? ".exe" : "";
function run(records, mode) {
  const result = execFileSync((mode ? "rust/target/debug/lexctl" : "lean/.lake/build/bin/lexkernel") + exe,
    mode ?? [], {input:records.map(r=>JSON.stringify(r)).join("\n")+"\n",encoding:"utf8",maxBuffer:32*1024*1024});
  const rows = result.trim().split(/\r?\n/).map(x=>JSON.parse(x));
  assert.equal(rows.length,records.length);
  return rows;
}

const rule = "RULE-HL-6_3-1";
const a = "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE";
const b = "HL-SLOT-6_3-1-9-SERIOUS-REASON";
const denied = {kind:"disproved",std:"highProbability"};
const cleared = Object.fromEntries(["2-DISHONEST-LEASE","3-ADEQUATE-COMPENSATION",
  "4-SUBLEASE-WITHOUT-CONSENT","5-CULPABLE-DAMAGE","6-PURPOSE-DEFEATED-BY-LOSS",
  "7-RECOVERY-FOR-REBUILDING"].map(id=>["HL-SLOT-6_3-1-"+id,denied]));
const record = {
  timeline:{asOf:"2026-04-01",events:{leaseExpiryDate:"2026-08-31",renewalDemandDate:"2026-04-01"}},
  facts:{renewedByDemand:false,tenantDemandedRenewal:true,renewalUsedCount:0,maxRentPeriodsInArrearsByDemand:0},
  slotInputs:cleared
};
const request = (options={})=>({...record,slotAnalysis:{rule,slots:[a,b],...options}});

test("listed assumptions can contradict the current procedural result without replacing it",()=>{
  const listed = {...request({assignments:[[true,false],[false,true]]}),sensitivity:rule};
  const [base,full,out] = run([record,request(),listed]);
  assert.deepEqual(out.rules,base.rules);
  assert.deepEqual(out.judgments,base.judgments);
  assert.equal(out.sensitivity.current,"true");
  assert.equal(out.sensitivity.scope,"independentOpenSlots");
  assert.equal(out.sensitivity.caseChecksRepeated,false);
  assert.deepEqual(out.sensitivity.critical.sort(),[a,b]);
  const x = out.slotAnalysis;
  assert.equal(x.current.epistemic.rule,"unknown");
  assert.equal(x.current.pleadingClosure.rule,"true");
  assert.equal(x.accepted,2);
  assert.equal(x.scope,"listed");
  assert.equal(full.slotAnalysis.accepted,4);
  assert.deepEqual(full.slotAnalysis.summary.epistemic.rule,{common:"unknown",values:["true","false"]});
  for (const layer of Object.values(x.summary)) {
    for (const name of ["rule","support","judgment"]) {
      assert.deepEqual(layer[name],{common:"false",values:["false"]});
    }
  }
  const [cli] = run([listed],["eval"]);
  assert.deepEqual(cli.slotAnalysis,x);
  assert.match(run([listed],["eval","--explore"])[0].error,/strict mode/);
});

test("each candidate independently agrees with a rerun, including explicit failure and weak evidence",()=>{
  const slotInputs = {...cleared,[a]:{kind:"proved",std:"primaFacie"},
    [b]:{kind:"unproven",std:"highProbability",burdenBearer:"landlord"}};
  const timeline = {...record.timeline,evidenceFrom:{[a]:"2026-03-01"}};
  const [out] = run([{...request(),slotInputs,timeline}]);
  const x = out.slotAnalysis;
  assert.deepEqual(x.slots.map(s=>s.basis),["belowThresholdProved","unproven"]);
  assert.equal(x.slots[0].evidenceFrom,"2026-03-01");
  const assumption = value=>({kind:value?"proved":"disproved",std:x.assumedStandard});
  const reruns = run(x.rows.map(({assignment:[v,w]})=>({...record,timeline,
    slotInputs:{...slotInputs,[a]:assumption(v),[b]:assumption(w)}})));
  for (const [i,row] of x.rows.entries()) {
    const other = reruns[i];
    const judgment = other.judgments.find(j=>j.paths.some(p=>p.rule===rule));
    for (const layer of Object.keys(x.summary)) {
      assert.equal(row.decision[layer].rule,other.rules[rule][layer]);
      assert.equal(row.decision[layer].judgment,judgment[layer]);
      assert.equal(row.decision[layer].support,judgment.paths.find(p=>p.rule===rule).supportByLayer[layer]);
    }
  }
});

test("empty domain, empty assignment, partial completion and hidden evidence stay distinct",()=>{
  const one = request({slots:[a]});
  const hidden = key=>({...one,slotInputs:{...cleared,[a]:denied},
    timeline:{...record.timeline,[key]:{[a]:"2026-04-02"}}});
  const [empty,identity,partial,late,withheld,fixed] = run([request({assignments:[]}),request({slots:[]}),
    {...one,slotInputs:{...cleared,[a]:"undecided"}},hidden("evidenceFrom"),hidden("disclosed"),
    {...one,slotInputs:{...cleared,[a]:denied}}]);
  assert.deepEqual(empty.slotAnalysis.summary.epistemic.rule,{common:null,values:[]});
  assert.equal(identity.slotAnalysis.accepted,1);
  assert.deepEqual(identity.slotAnalysis.current,identity.slotAnalysis.rows[0].decision);
  assert.equal(partial.slotAnalysis.slots[0].basis,"undecided");
  assert.deepEqual(partial.slotAnalysis.summary.epistemic.rule.values,["unknown","false"]);
  for (const row of [late,withheld]) assert.match(row.error,/not visible/);
  assert.match(fixed.error,/already resolved/);
});

test("ill-formed or oversized assumptions fail before any subset can be reported",()=>{
  const inputs = [{slots:[a,a]},{slots:["unregistered"]},{slots:Array(6).fill(a)},
    {assignments:[[true]]},{assignments:[[null,true]]},{assignments:[[false,true],[false,true]]},
    {assignments:Array(33).fill([true,true])},{assignments:null},{mode:"exploratory"}].map(request);
  for (const row of run([...inputs,{...request(),relations:[]},{...request(),joint:[]}])) assert.ok(row.error);
});
