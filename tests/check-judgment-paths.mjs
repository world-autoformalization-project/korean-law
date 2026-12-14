import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { isDeepStrictEqual as same } from "node:util";

const {rules,edges}=JSON.parse(readFileSync("reports/_legal_system/statute_graph.json"));
const byId=new Map(rules.map(r=>[r.id,r]));
const hasNorm=(id,kind,n)=>edges.some(([x,k,y])=>x===id && k===kind && y.norm===n.id);

// Follow the reported branch, keeping both sides of an OR. An occurrence
// denotes a dependency, not a claim that this premise alone is decisive.
function selected(rule,path,where) {
  const uses=[], choices=path.guardSelections;
  let next=0;
  function visit(x,site) {
    if (!x) return;
    const child=i=>visit(x.args[i],site+"/args/"+i);
    switch (x.op) {
      case "guarded": {
        const choice=choices[next++];
        assert.deepEqual(choice?.keys,x.args[0],where+" guard "+site);
        const detailed=choice.present.length+choice.deferred.length+choice.stipulations.length>0;
        assert.equal(choice.branch,detailed?"detailed":"fallback",where);
        return child(detailed?1:2);
      }
      case "judgment": case "supportedBy": {
        const link=rule.judgmentLinks.find(x=>x.site===site);
        assert.ok(link,where+" site "+site);
        uses.push(link);
        return;
      }
      case "and": case "or": child(0); return child(1);
      case "not": return child(0);
      case "clause": return child(1);
    }
  }
  visit(rule.pre,"/pre");
  visit(rule.exc,"/exc");
  assert.equal(next,choices.length,where+" guard count");
  return uses;
}

// Norm premises are expanded only after selecting the applicable editions.
// Check the consumer, the norm identity AND the named producer.
function normGround(rule,use) {
  if (!use.producer || use.negative) return false;
  const producer=byId.get(use.producer);
  return (rule.normPremises??[]).some(n=>
    same(n.key,use.key) && hasNorm(rule.id,"requiresNorm",n) &&
    hasNorm(use.producer,"supportsNorm",n) && producer?.norms?.some(m=>same(n,m)));
}

export function checkPaths(id,out) {
  let viaNorm=0;
  for(const {paths} of out.judgments) for(const path of paths) {
    const rule=byId.get(path.rule), where=id+" "+path.rule;
    assert.ok(rule,where);
    const remaining=selected(rule,path,where);
    for(const use of path.premises) {
      const i=remaining.findIndex(l=>l.negative===use.negative && same(l.key,use.key) &&
        (use.producer ? l.kind==="supportedBy" && l.producers.includes(use.producer)
                      : l.kind==="readsJudgment" && (l.producers.length || l.stipulable)));
      if (i>=0) remaining.splice(i,1);
      else {
        assert.ok(normGround(rule,use),where+" "+JSON.stringify(use));
        viaNorm++;
      }
    }
    assert.equal(remaining.length,0,where+" missing selected dependencies");
  }
  return viaNorm;
}
