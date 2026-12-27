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

test("adapted interpretations retain separate source contexts in declarations and paths",()=>{
  const exe="lean/.lake/build/bin/lexkernel"+(process.platform==="win32"?".exe":"");
  const request={timeline:{asOf:"2026-06-01"},facts:{}};
  const out=JSON.parse(execFileSync(exe,[],{input:JSON.stringify(request)+"\n",maxBuffer:8e6}));
  const paths=out.judgments.flatMap(row=>row.paths);
  const origin=({id,source,anchor,regime,enumeration})=>({id,source,anchor,regime,enumeration});
  for(const owner of rules.filter(r=>r.mutatis)){
    const {targetRuleId,derivedRuleId,replaceClause}=owner.mutatis;
    const model=table.get(targetRuleId), child=table.get(derivedRuleId);
    const context={invoking:origin(owner),replacedClause:replaceClause,
      model:{...origin(model),commitments:model.commitments}};
    assert.deepEqual(child.adaptationContext,context,child.id);
    assert.equal(child.anchor,owner.anchor,child.id);
    assert.deepEqual(child.commitments,owner.commitments,child.id);
    assert.equal(owner.adaptationContext,undefined);
    for (const path of paths.filter(p=>p.rule===child.id)){
      assert.deepEqual(path.adaptationContext,context);
      assert.deepEqual(path.interpretiveAssumptions,owner.commitments);
      assert.equal(path.applicableContext.regime,child.regime);
    }
  }
  for(const [id,event] of [["RULE-CCA-47-5-REPEAT-APPLIED","retrialDismissalDate"],
      ["RULE-HL-6_3-4-DERIVED","terminationNoticeReceiptDate"]]){
    const {invoking,model}=table.get(id).adaptationContext;
    assert.equal(invoking.anchor,"asOf");
    assert.equal(model.anchor,event);
  }
  const forum="RULE-CCA-47-5-FORUM";
  const path=paths.find(p=>p.rule===forum);
  assert.equal(path.adaptationContext.model.regime,"criminalStrict");
  assert.equal(path.applicableContext.regime,"literalOnly");
  assert.ok(path.adaptationContext.model.commitments.some(c=>c.phrase==="원판결의 법원"));
  assert.ok(path.interpretiveAssumptions.some(c=>c.phrase==="준용한다"));
  const fixture=JSON.parse(execFileSync(exe,["--fixture"],{
    input:JSON.stringify({...request,ruleIds:[forum]})+"\n"}));
  assert.deepEqual(Object.keys(fixture.rules),[forum]);
  const isolated=fixture.judgments.flatMap(row=>row.paths).find(p=>p.rule===forum);
  assert.deepEqual(isolated.adaptationContext,path.adaptationContext);
  assert.deepEqual(isolated.sourceReferences,path.sourceReferences);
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
