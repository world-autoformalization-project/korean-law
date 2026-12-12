import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const edge = (from,to,included=true) => ({from,to,included});
const request = (pairs, bloodDegree, openWorld=false) => ({
  timeline: {asOf:"2026-03-17"}, facts:{bloodDegree},
  pathQuery: {name:"civilParent",from:"A",to:"B",openWorld,
    edges:pairs.map(p=>typeof p === "string" ? edge(...p) : p)}
});
function run(req) {
  return JSON.parse(execFileSync(cli,["eval"],{input:JSON.stringify(req)+"\n",encoding:"utf8"}));
}
function check(req, blood, lineal, collateral) {
  const out=run(req);
  assert.equal(out.error,undefined);
  for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
    assert.deepEqual(["768","770-1","770-2"].map(id=>out.rules["RULE-CIVIL-"+id][layer]),
      [blood,lineal,collateral].map(String));
  }
  return out.pathQuery;
}
test("direct paths in either direction take priority over more remote common ancestors", () => {
  check(request(["AX","XB","BP"],2),true,true,false);
  check(request(["BX","XA","AP"],2),true,true,false);
  check(request(["AX","XB","BP"],4),true,false,false);
  const ids=["A",...Array.from({length:39},(_,i)=>String(i)),"B"];
  const links=ids.slice(1).map((id,i)=>edge(ids[i],id));
  assert.equal(check(request(links.reverse(),40),true,true,false).forwardDistance,40);
});
test("one shared parent suffices, a shared child does not", () => {
  check(request(["AP","BP"],2),true,false,true);
  check(request(["PA","PB"],2),false,false,false);
  check(request(["AP","BX","XP"],3),true,false,true);
  const cousins=["AX","XP","BY","YP","PQ"];
  assert.deepEqual(check(request(cousins,4),true,false,true).commonLegs,[2,2]);
  check(request(cousins.reverse(),6),true,false,false);
  check(request(cousins),true,false,"unknown");
});
test("partial records preserve positive witnesses and withhold unsettled lengths", () => {
  check(request([],2,true),"unknown","unknown","unknown");
  check(request(["AP","BP"],2,true),true,"unknown","unknown");
  check(request(["AX","XB",edge("A","B",null)],2),true,"unknown",false);
  check(request(["AX","XB",edge("A","B",false)],2),true,true,false);
  check(request(["AX","XP","BP",edge("A","P",null)],3),true,false,"unknown");
  check(request(["AP",edge("B","P",null)],2),"unknown",false,"unknown");
});
test("identity, cycles, injection and edition boundaries", () => {
  for (const pairs of [["AA"],["AB","BA"],["AB",edge("B","A",null)],["AB","AB"],["A "]])
    assert.ok(run(request(pairs,1)).error);
  const req=request(["AB"],1);
  assert.match(run({...req,roleBindings:{self:"B",relative:"B"}}).error,/roleBindings/);
  req.pathQuery.to="A";
  assert.match(run(req).error,/identical/);
  assert.match(run({timeline:req.timeline,facts:{"pathQuery/civilParent/forward":true}}).error,/reserved/);
  assert.equal(run({...request(["AB"],1),timeline:{asOf:"2026-03-16"}}).rules["RULE-CIVIL-768"],undefined);
});
