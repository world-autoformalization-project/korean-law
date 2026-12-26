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
const b = "HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS";
const denied = {kind:"disproved",std:"highProbability"};
const cleared = Object.fromEntries(["2-DISHONEST-LEASE","3-ADEQUATE-COMPENSATION",
  "4-SUBLEASE-WITHOUT-CONSENT","5-CULPABLE-DAMAGE","6-PURPOSE-DEFEATED-BY-LOSS",
  "7-RECOVERY-FOR-REBUILDING"].map(id=>["HL-SLOT-6_3-1-"+id+"-FACTS",denied]));
const record = {
  timeline:{asOf:"2026-04-01",events:{leaseExpiryDate:"2026-08-31",renewalDemandDate:"2026-04-01"}},
  facts:{renewedByDemand:false,tenantDemandedRenewal:true,renewalUsedCount:0,maxRentPeriodsInArrearsByDemand:0},
  slotInputs:{...cleared,
    "HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-6_3-1-POWER",reason:"이 사례에서 다음 평가를 채택함. 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유"},
  }
};
const request = (options={})=>({...record,slotAnalysis:{rule,slots:[a,b],...options}});

test("assumption rows retain source diagnostics without inferring disagreement from overlap",()=>{
  const [out] = run([request({assignments:[[true,false],[false,true]]})]);
  const id = "HL-IC-ART6_3-CHECK-OBSERVATION-DATES";
  assert.ok(out.inputDiagnostics.some(d=>d.kind==="redundant"&&d.id===id));
  assert.deepEqual(out.inputContradictions,[]);
  assert.equal(out.slotAnalysis.rows.length,2);
  for (const row of out.slotAnalysis.rows) {
    assert.deepEqual(row.inputDiagnostics,out.inputDiagnostics);
    assert.deepEqual(row.inputContradictions,[]);
  }
});

test("a question retains each statutory source without assigning legal assessments a proof policy",()=>{
  const legal = "HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT";
  const input = request({slots:[a,legal],assignments:[[false,true]]});
  input.slotInputs = {...input.slotInputs};
  delete input.slotInputs[legal];
  const [out] = run([input]);
  assert.equal(out.error,undefined);
  const [fact,assessment] = out.slotAnalysis.slots;
  assert.equal(fact.burdenBearer,"landlord");
  assert.equal(assessment.kind,"assessment");
  assert.equal("burdenBearer" in assessment,false);
  assert.equal("requiredStandard" in assessment,false);
  for(const s of [fact,assessment]){
    assert.ok(s.question.trim());
    assert.ok(s.declarations.length>0);
    for(const use of s.declarations){
      assert.equal(use.statuteId,"KR-LAW-HOUSING-LEASE");
      assert.ok(use.article.length>0);
      assert.ok(["preconditions","exceptions"].includes(use.branch));
      assert.equal(use.selected,Object.hasOwn(out.rules,use.rule));
      if(use.selected) assert.equal(use.source,out.rules[use.rule].source);
    }
  }
  assert.ok(fact.declarations.some(use=>use.branch==="exceptions" && use.selected));
});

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
  const slotInputs = {...record.slotInputs,[a]:{kind:"proved",std:"primaFacie"},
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
  const hidden = key=>({...one,slotInputs:{...record.slotInputs,[a]:denied},
    timeline:{...record.timeline,[key]:{[a]:"2026-04-02"}}});
  const [empty,identity,partial,late,withheld,fixed] = run([request({assignments:[]}),request({slots:[]}),
    {...one,slotInputs:{...record.slotInputs,[a]:"undecided"}},hidden("evidenceFrom"),hidden("disclosed"),
    {...one,slotInputs:{...record.slotInputs,[a]:denied}}]);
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

const rent = {
  slotInputs:{
    "HL-SLOT-7-1-INCREASE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-7-1",reason:"이 사례에서 다음 평가를 채택함. 부담의 증감이나 경제사정의 변동으로 약정 차임·보증금이 지나치게 낮아 증액이 필요함"},
    "HL-SLOT-7-1-REDUCTION-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-HL-7-1-REDUCE",reason:"이 사례에서 다음 평가를 채택함. 부담의 증감이나 경제사정의 변동으로 약정 차임·보증금이 지나치게 높아 감액이 필요함"},
  },
  timeline:{asOf:"2026-06-01"},
  facts:{monthsSinceLastIncrease:13,currentRentWon:1000000,requestedRentWon:1030000,localOrdinanceCapBps:300},
  slotAnalysis:{rule:"RULE-HL-7-1",slots:["HL-SLOT-7-1-INCREASE-FACTS","HL-SLOT-7-1-REDUCTION-FACTS"],
    assignments:[[true,false],[false,true]],expressionCheck:true}
};

test("the rent rule remains executable when agreement on correlated assessments has no single expression",()=>{
  const unrestricted = {...rent,slotAnalysis:{...rent.slotAnalysis,assignments:undefined}};
  const [listed,all,missing,empty] = run([rent,unrestricted,
    {...rent,facts:{...rent.facts,monthsSinceLastIncrease:undefined}},
    {...rent,slotAnalysis:{...rent.slotAnalysis,assignments:[]}}]);
  const x = listed.slotAnalysis;
  assert.equal(x.current.epistemic.rule,"unknown");
  assert.equal(x.summary.epistemic.rule.common,"unknown");
  const matches = vector=>x.rows.filter(r=>vector.every((v,i)=>v==="unknown" || String(r.assignment[i])===v));
  for (const [layer,observations] of Object.entries(x.summary)) {
    for (const [field,summary] of Object.entries(observations)) {
      const check = summary.expressionCheck;
      assert.equal(check.status,"notRepresentable");
      for (const [key,result] of [["positive","true"],["negative","false"]]) {
        const selected = matches(check[key]);
        assert.ok(selected.length>0);
        assert.ok(selected.every(r=>r.decision[layer][field]===result));
        assert.ok(check[key].every((v,i)=>v==="unknown" || check.commonRefinement[i]===v));
      }
      assert.deepEqual(matches(check.commonRefinement),[]);
      assert.equal(all.slotAnalysis.summary[layer][field].expressionCheck.status,"representable");
    }
  }
  // The same display with a missing prerequisite has no positive witness.
  // Representability now holds while the public judgment remains open.
  assert.deepEqual(missing.slotAnalysis.summary.epistemic.judgment,
    {common:"unknown",values:["unknown","false"],expressionCheck:{status:"representable"}});
  assert.equal(empty.slotAnalysis.summary.epistemic.judgment.expressionCheck.status,"noAcceptedRows");
  assert.deepEqual(run([rent],["eval"])[0].slotAnalysis,x);
});

test("the maximum independent table stays within the declared search budget",()=>{
  const slots = [...rent.slotAnalysis.slots,a,b,"HL-SLOT-10-UNFAVORABLE-FACTS"];
  const [out,invalid] = run([{...rent,slotAnalysis:{...rent.slotAnalysis,slots,assignments:undefined}},
    request({expressionCheck:"true"})]);
  assert.equal(out.slotAnalysis.rows.length,32);
  assert.equal(out.slotAnalysis.summary.epistemic.rule.expressionCheck.status,"representable");
  assert.ok(invalid.error);
});

test("fewest specified coordinates across all witness pairs, even after permuting rows or columns",()=>{
  const slots = [...rent.slotAnalysis.slots,"HL-SLOT-10-UNFAVORABLE-FACTS"];
  const permutations = [[0,1,2],[1,0,2],[0,2,1],[1,2,0],[2,0,1],[2,1,0]];
  // FTT,TFT,TTF admits a cost-three pair TUU/UTT, but UFU/FUU costs two.
  // With TTT replacing TTF, the optimum is unique.
  for (const third of [false,true]) {
    const rows = [[false,true,true],[true,false,true],[true,true,third]];
    const cases = permutations.map(order=>{
      const permute = values=>order.map(i=>values[i]);
      return {...rent,slotAnalysis:{...rent.slotAnalysis,slots:permute(slots),
        assignments:rows.map(permute).reverse()}};
    });
    const out = run([...cases,{...cases[0],slotAnalysis:{...cases[0].slotAnalysis,assignments:rows}}]);
    for (const [i,item] of out.entries()) {
      const check = item.slotAnalysis.summary.epistemic.rule.expressionCheck;
      const order = permutations[i] ?? permutations[0];
      assert.equal(check.specified,2);
      assert.equal([...check.positive,...check.negative].filter(v=>v!=="unknown").length,2);
      const original = values=>slots.map((_,j)=>values[order.indexOf(j)]);
      assert.deepEqual(original(check.negative),["false","unknown","unknown"]);
      if (third) assert.deepEqual(original(check.positive),["unknown","false","unknown"]);
    }
    assert.deepEqual(out[0].slotAnalysis.summary.epistemic.rule.expressionCheck,
      out.at(-1).slotAnalysis.summary.epistemic.rule.expressionCheck);
  }
});

test("sensitivity cannot reveal whether a later observation was submitted, trials cannot replace it",()=>{
  const focus={...record,sensitivity:rule};
  const when=(k,v)=>({...focus,slotInputs:{...record.slotInputs,[a]:v},
    timeline:{...record.timeline,[k]:{[a]:"2026-04-02"}}});
  const hidden=when("disclosed",denied);
  const later=when("evidenceFrom",{kind:"proved",std:"highProbability"});
  const blocked=r=>({...r,slotAnalysis:{rule,slots:[a],assignments:[]}});
  const [base,x,y,z,w,again]=run([focus,hidden,later,blocked(hidden),blocked(later),focus]);
  assert.equal(base.error,undefined);
  assert.ok(base.sensitivity.slots.includes(a));
  for(const row of [x,y]){
    assert.deepEqual(row.rules[rule],base.rules[rule]);
    assert.deepEqual(row.sensitivity,base.sensitivity);
    assert.deepEqual(row.admittedObservations,[]);
  }
  for(const row of [z,w]) assert.match(row.error,/not visible/);
  assert.deepEqual(again,base);
});
