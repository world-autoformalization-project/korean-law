import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const ext = process.platform === "win32" ? ".exe" : "";
const endpoints = [["lean/.lake/build/bin/lexkernel"+ext, []], ["rust/target/debug/lexctl"+ext, ["eval"]]];
const edge = (from,to,included=true) => ({from,to,included});
function input(from="A", to="B", degree=1, label=String(degree)) {
  return {
    timeline:{asOf:"2026-06-01"}, facts:{bloodDegree:degree},
    grounding:{profile:"kinship",scope:"case/S",bindings:[
      {role:"relative",kind:"party",id:to}, {role:"bloodDegree",kind:"scope",id:label},
      {role:"self",kind:"party",id:from}]},
    pathQuery:{name:"civilParent",from:"A",to:"B",edges:[edge("A","B")],openWorld:false}
  };
}

for (const [exe,args] of endpoints) {
  function run(...requests) {
    const lines = requests.map(r=>JSON.stringify(r)).join("\n")+"\n";
    return execFileSync(exe,args,{input:lines,encoding:"utf8",maxBuffer:32*1024*1024})
      .trim().split(/\r?\n/).map(line=>JSON.parse(line));
  }

  test(exe+" keeps ordered endpoints, question and record scope on the actual derivation", () => {
    const direct=input(), reversed=input("B","A"), collateral=input("A","B",2);
    reversed.pathQuery={...direct.pathQuery,from:"B",to:"A"};
    collateral.pathQuery.edges=[edge("A","P"),edge("B","P")];
    collateral.grounding.scope="case/T";
    const [a,b,c]=run(direct,reversed,collateral);
    for (const [row,request,rule,predicate] of [[a,direct,"770-1","lineal_degree_matches"],
      [b,reversed,"770-1","lineal_degree_matches"],[c,collateral,"770-2","collateral_degree_matches"]]) {
      assert.equal(row.error,undefined);
      const {from,to}=request.pathQuery;
      const scope=request.grounding.scope;
      assert.equal(row.pathQuery.caseScope,scope);
      const roles=["caseScope","scope",scope,"self","party",from,"relative","party",to];
      const key=args=>({op:"institution",args:["typed/v1",args]});
      const relative=key(["blood_relative",...roles]);
      assert.deepEqual(row.rules["RULE-CIVIL-768"].conclusions,[relative]);
      const degree=key([predicate,...roles,"bloodDegree","scope",String(request.facts.bloodDegree)]);
      const id="RULE-CIVIL-"+rule;
      assert.deepEqual(row.rules[id].conclusions,[degree]);
      const witness=row.judgments.find(j=>j.key.args[1]?.[0]===predicate);
      assert.deepEqual(witness.key,degree);
      assert.ok(witness.paths.some(p=>p.rule===id && p.supportTruth==="true"));
    }
    assert.equal(a.pathQuery.forwardDistance,1);
    assert.equal(b.pathQuery.reverseDistance,1);
    assert.deepEqual(c.pathQuery.commonLegs,[1,1]);
  });

  test(exe+" rejects stale, swapped or self identities before edition selection", () => {
    const base=input(), past={asOf:"2026-03-16"};
    const bad=[input("X","Y"),input("A","A"),input("B","A"),input("A","B",1,"2"),
      {...input("X","Y"),timeline:past},{...input("X","X"),pathQuery:undefined},
      {...base,pathQuery:{...base.pathQuery,name:"different"}},
      {...base,pathQuery:{...base.pathQuery,scope:"unrelated"}},
      {...base,scope:"unrelated"},{...base,roleBindings:{self:"A",relative:"B"}},
      {...base,grounding:{profile:"assembly",scope:"S",bindings:[
        {role:"assembly",kind:"party",id:"A"},{role:"motion",kind:"action",id:"B"}]}}];
    for (const [i,r] of run(...bad).entries()) assert.ok(r.error,JSON.stringify(bad[i]));
    const [early]=run({...base,timeline:past});
    assert.equal(early.error,undefined);
    assert.equal(early.rules["RULE-CIVIL-768"],undefined);
  });

  test(exe+" never obtains a distance from a scope label or direct assertions", () => {
    const base=input();
    const partial=input("A","B",2);
    partial.pathQuery.edges=[edge("A","P"),edge("P","B"),edge("A","B",null)];
    const rows=run(input("A","B",2),partial,{...base,facts:{}},
      {...base,timeline:{...base.timeline,disclosed:{bloodDegree:"2026-07-01"}}});
    for (const [i,r] of rows.entries()) {
      assert.equal(r.rules["RULE-CIVIL-768"].epistemic,"true");
      assert.equal(r.rules["RULE-CIVIL-770-1"].epistemic,i===0?"false":"unknown");
    }
    const reserved="pathQuery/civilParent/forwardDistance";
    const bad=[{...base,facts:{[reserved]:99}},
      {...base,slotInputs:{[reserved]:"undecided"}},
      {...base,timeline:{...base.timeline,events:{[reserved]:"2026-05-01"}}},
      {...base,stipulatedJudgments:[{key:{kind:"institutionalFact",predicateId:"blood_relative",
        args:["self","relative"]},value:"true"}]}];
    for (const r of run(...bad)) assert.ok(r.error);
  });

  test(exe+" reserves graph observations even outside a selected rule or visible record", () => {
    const key = "pathQuery/civilParent/forward";
    const early = {asOf:"2026-03-16", disclosed:{[key]:"2026-07-01"}};
    const extra = "pathQuery/unbound/private";
    const rows = run(
      {timeline:early, facts:{[key]:true}},
      {timeline:{asOf:early.asOf}, facts:{[extra]:false}},
      {timeline:{asOf:early.asOf}, facts:{}, rosters:{[extra]:{rows:[]}}},
      input()
    );
    for (const row of rows.slice(0,3)) assert.match(row.error,/reserved pathQuery/);
    assert.equal(rows[3].pathQuery.forward,true);
  });
}
