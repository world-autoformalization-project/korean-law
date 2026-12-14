import { test } from "node:test";
import { isDeepStrictEqual } from "node:util";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const {rules,edges} = JSON.parse(readFileSync("reports/_legal_system/statute_graph.json"));
const table = new Map(rules.map(r => [r.id, r]));
const has = (a,kind,b) => edges.some(([x,y,z]) => a === x && kind === y && b === z);
const at = (r,site) => site.split("/").slice(1).reduce((x,k)=>x[k],r);

test("canonical judgment uses retain polarity, exact site and declared paths", () => {
  function visit(x,path,negative,remaining) {
    if (!x) return;
    if (["judgment","supportedBy"].includes(x.op)) {
      const link = remaining.get(path);
      assert.ok(link,path);
      assert.equal(link.negative,negative);
      assert.equal(link.kind,x.op==="judgment"?"readsJudgment":"supportedBy");
      if (x.op==="supportedBy") assert.deepEqual(link.producers,[x.args[0]]);
      remaining.delete(path);
    }
    for (const [i,child] of (x.args??[]).entries())
      if (child?.op) visit(child,path+"/args/"+i,negative !== (x.op==="not"),remaining);
  }
  for (const r of rules) {
    const sites = new Map();
    for (const link of r.judgmentLinks??[]) {
      const raw = at(r,link.site);
      const k = link.kind==="rebuts" ? raw : raw.args.at(-1);
      if (k.op!=="position") assert.deepEqual(link.key,k);
      if (link.kind!=="rebuts") sites.set(link.site,link);
      for (const id of link.producers) {
        assert.ok(table.has(id));
        assert.ok(has(r.id,link.kind,id));
      }
      if (!link.producers.length) {
        assert.ok(link.stipulable, r.id+" "+link.site);
        assert.ok(edges.some(([a,b,c])=>a===r.id && b==="externalPremise" &&
          JSON.stringify(c.key)===JSON.stringify(link.key)));
      }
    }
    visit(r.pre,"/pre",false,sites);
    visit(r.exc,"/exc",true,sites);
    assert.equal(sites.size,0);
    assert.equal((r.judgmentLinks??[]).filter(x=>x.kind==="rebuts").length,r.rebuts.length);
  }
});

test("public reads account for a producer even when the cited article stays false",()=>{
  const target="RULE-HL-3-4", source="RULE-HL-3_3-5-ACQUIRE";
  assert.ok(has(target,"readsJudgment",source));
  assert.ok(has(target,"references","RULE-HL-3-1"));
  const exe="lean/.lake/build/bin/lexkernel"+(process.platform==="win32"?".exe":"");
  for(const completed of [true,false]){
    const facts={housingDelivered:false,residentRegistrationFiled:false,
      subsequentToLeaseholdRegOrder:false,isPriorRegisteredTenant:false,
      ownershipTransferred:true,registrationNamesTenant:true,leaseholdRegistrationCompleted:completed};
    const out=JSON.parse(execFileSync(exe,[],{input:JSON.stringify({timeline:{asOf:"2026-06-01"},facts})+"\n",maxBuffer:8e6}));
    assert.equal(out.rules["RULE-HL-3-1"].epistemic,"false");
    for(const id of [source,target]) assert.equal(out.rules[id].epistemic,String(completed));
    const paths=out.judgments.flatMap(j=>j.paths);
    const premises=paths.find(p=>p.rule===target).premises;
    for(const use of premises) {
      const link=table.get(target).judgmentLinks.find(l=>l.negative===use.negative &&
        isDeepStrictEqual(l.key,use.key));
      assert.ok(link,JSON.stringify([use,table.get(target).judgmentLinks]));
      if(use.producer)assert.deepEqual(link.producers,[use.producer]);
      else assert.ok(link.producers.includes(source));
    }
  }
});
