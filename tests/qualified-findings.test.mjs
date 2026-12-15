import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync} from "node:fs";

const bin = "lean/.lake/build/bin/lexkernel"+(process.platform==="win32"?".exe":"");
const call = (args,input) => JSON.parse(execFileSync(bin,args,{input,maxBuffer:16e6}));
const table = readFileSync("docs/semantics/assessment-migration.md","utf8");
const pairs = new Map(Array.from(table.matchAll(/^\| `([^|`]+)` \| ([^|`]+) \| ([^|`]+) \|\r?$/gm),
  ([,id,proof,assessment])=>[id,[proof,assessment]]));

test("every migrated occurrence pairs factual evidence with an independent legal question",()=>{
  assert.equal(pairs.size,36);
  const seen = new Set();
  function visit(expr, parent) {
    if(!expr?.op) return;
    const [key]=expr.args;
    if(["slot","legalAssessment"].includes(expr.op)){
      assert.equal(pairs.has(key),false,key);
      const id=key.replace(/-(FACTS|ASSESSMENT)$/,"");
      if(pairs.has(id)){
        seen.add(id);
        const [proof,assessment]=pairs.get(id);
        assert.equal(parent.op,"and",key);
        const [p,a]=parent.args;
        assert.equal(p.op,"slot");
        assert.equal(p.args.length,4);
        assert.deepEqual(p.args.slice(0,2),[id+"-FACTS",proof]);
        assert.equal(a.op,"legalAssessment");
        assert.deepEqual(a.args,[id+"-ASSESSMENT",assessment]);
      }
    }
    for(const child of expr.args) visit(child,expr);
  }
  for(const law of call(["export"]).modules) for(const r of law.rules) {
    visit(r.pre);
    visit(r.exc);
  }
  assert.deepEqual(seen,new Set(pairs.keys()));
});

test("agreement and actual compensation alone do not decide adequacy",()=>{
  const base="HL-SLOT-6_3-1-", id=base+"3-ADEQUATE-COMPENSATION";
  const facts=id+"-FACTS", opinion=id+"-ASSESSMENT";
  const proved={kind:"proved",std:"highProbability"};
  const denied={...proved,kind:"disproved"};
  const assessment=value=>({kind:"assessment",value,basis:"주택임대차보호법 제6조의3 제1항 제3호",
    reason:value?"이전 비용 등 손실을 충당하고도 남는다고 보았다.":"이전 비용에도 현저히 미치지 못한다고 보았다."});
  const cleared=Object.fromEntries([...pairs.keys()].filter(k=>k.startsWith(base)&&k!==id)
    .map(k=>[k+"-FACTS",denied]));
  cleared[base+"8-ACTUAL-RESIDENCE"]=denied;
  const run=slots=>call([],JSON.stringify({
    timeline:{asOf:"2026-04-01",events:{leaseExpiryDate:"2026-08-31",renewalDemandDate:"2026-04-01"}},
    facts:{renewedByDemand:false,tenantDemandedRenewal:true,renewalUsedCount:0,maxRentPeriodsInArrearsByDemand:0},
    slotInputs:{...cleared,...slots}
  })+"\n");
  for(const [fact,answer,expected] of [
    [proved,undefined,"unknown"], [proved,assessment(true),"false"], [proved,assessment(false),"true"],
    [denied,undefined,"true"], [undefined,assessment(true),"unknown"]
  ]){
    const r=run({[facts]:fact,[opinion]:answer}).rules["RULE-HL-6_3-1"];
    assert.equal(r.epistemic,expected);
    if(fact===proved && !answer) for(const layer of ["adjudicative","pleadingClosure"])
      assert.equal(r[layer],"unknown");
  }
  for(const slots of [{[id]:proved},{[opinion]:proved},{[facts]:assessment(true)}])
    assert.ok(run(slots).error);
});
