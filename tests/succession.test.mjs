import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const vectors = JSON.parse(readFileSync("tests/vectors/civil_code.json"));
const ordinary = vectors.find(v => v.vectorId === "CIVIL_COHERITANCE").request;
const branch = vectors.find(v => v.vectorId === "CIVIL_SUBSTITUTION").request;
const members = req => Object.values(req.rosters)[0].rows;
const evaluate = (req, {facts,events,rows = members(req),openWorld = false} = {}) => {
  const input = JSON.stringify({
    timeline:{asOf:req.timeline.asOf,events:{...req.timeline.events,...events}},
    facts:{...req.facts,...facts},
    rosters:{[Object.keys(req.rosters)[0]]:{rows,openWorld}}
  }) + "\n";
  return JSON.parse(execFileSync(cli,["eval"],{input,encoding:"utf8"}));
};
function rules(req, options) {
  const out = evaluate(req,options);
  assert.equal(out.error,undefined);
  return id => out.rules["RULE-CIVIL-"+id];
}

const fraction = (numerator,denominator) => ({numerator,denominator});
const exact = (id,n,d) => ({id,lower:fraction(n,d),upper:fraction(n,d)});
const weighted = [exact("A",2,7),exact("B",2,7),exact("S",3,7)];

test("equal shares and the spouse increment use alternative schedules", () => {
  const noSpouse = rules(ordinary,{rows:members(ordinary).slice(0,2)});
  assert.deepEqual(noSpouse("1009-1").shares,[exact("A",1,2),exact("B",1,2)]);
  assert.equal(noSpouse("1009-2").shares,undefined);
  for (const peersAreDescendants of [true,false]) {
    const r = rules(ordinary,{facts:{peersAreDescendants,peersAreAscendants:!peersAreDescendants}});
    assert.deepEqual(r("1009-2").shares,weighted);
    assert.equal(r("1009-1").shares,undefined);
  }
  for (const facts of [{coheirsSameRank:false},{peersAreDescendants:false},{peersAreAscendants:true}]) {
    const r = rules(ordinary,{facts});
    assert.equal(r("1009-2").pleadingClosure,"false");
    assert.equal(r("1009-1").shares,undefined);
  }
});

for (const [req,id] of [[ordinary,"1009-2"],[branch,"1010-2"]]) {
  test(id+" bounds missing members without changing the known spouse's weight", () => {
    const rows = members(req);
    const candidate = {...rows[0],id:"C",included:null};
    const uncertain = rules(req,{rows:[...rows,candidate]})(id);
    assert.equal(uncertain.effectFullyDetermined,"unknown");
    assert.deepEqual(uncertain.shares[2],{id:"S",lower:fraction(3,9),upper:fraction(3,7)});
    assert.deepEqual(uncertain.shares[3],{id:"C",lower:fraction(0,1),upper:fraction(2,9)});
    for (const included of [true,false]) {
      const closed = rules(req,{rows:[...rows,{...candidate,included}]})(id);
      assert.equal(closed.effectFullyDetermined,"true");
      assert.deepEqual(closed.shares[2],exact("S",3,included?9:7));
    }
    const open = rules(req,{openWorld:true})(id);
    assert.equal(open.effectFullyDetermined,"unknown");
    assert.deepEqual(open.shares[2],{id:"S",lower:fraction(0,1),upper:fraction(3,7)});
  });

  test(id+" rejects duplicate people, ambiguous spouse roles and unknown classes", () => {
    const rows = members(req);
    assert.match(evaluate(req,{rows:[...rows,rows[0]]}).error,/duplicate/);
    assert.match(evaluate(req,{rows:[...rows,{...rows[2],id:"S2",included:null}]}).error,/unique/);
    assert.match(evaluate(req,{rows:[...rows,{id:"C",class:"other"}]}).error,/class/);
  });
}

test("substitution changes rank and divides only the represented person's share", () => {
  for (const wouldInheritAsDescendant of [true,false]) {
    const r = rules(branch,{facts:{wouldInheritAsDescendant,wouldInheritAsSibling:!wouldInheritAsDescendant}});
    assert.equal(r("1001").pleadingClosure,"true");
    assert.equal(r("1003-2").pleadingClosure,"true");
    assert.equal(r("1010-1").conclusions[0].args[0],"limited_to_predecessor_share");
    assert.deepEqual(r("1010-2").shares,weighted);
    assert.equal(r("1009-2").shares,undefined);
  }
  for (const facts of [{wouldInheritAsSibling:false},{substitutesSameBranch:false}]) {
    const r = rules(branch,{facts});
    assert.equal(r("1001").pleadingClosure,"false");
    assert.equal(r("1010-2").shares,undefined);
  }
  const one = rules(branch,{rows:members(branch).slice(0,1)});
  assert.equal(one("1010-1").pleadingClosure,"true");
  assert.equal(one("1010-2").pleadingClosure,"false");
  const maybeTwo = rules(branch,{rows:[members(branch)[0],{...members(branch)[1],included:null}]});
  assert.equal(maybeTwo("1010-2").pleadingClosure,"unknown");
  assert.equal(maybeTwo("1010-2").shares,undefined);
});

test("disqualification or a loss of inheritance alone does not admit the predecessor's spouse", () => {
  const events = {predecessorDeathDate:"2026-04-11"};
  for (const key of ["predecessorDisqualified1004","predecessorLostRight1004_2"]) {
    const facts = {[key]:true};
    const r = rules(branch,{events,facts});
    assert.equal(r("1001").pleadingClosure,"true");
    assert.equal(r("1003-2").pleadingClosure,"false");
    assert.equal(r("1010-2").shares,undefined);
    const descendants = rules(branch,{events,facts,rows:members(branch).slice(0,2)});
    assert.deepEqual(descendants("1010-2").shares,[exact("A",2,4),exact("B",2,4)]);
  }
  const renunciation = rules(branch,{events,facts:{predecessorRenounced:true}});
  assert.equal(renunciation("1001").pleadingClosure,"false");
});

test("the edition and timing of death cannot be replaced by a calculation date", () => {
  for (const [predecessorDeathDate,status] of [["2026-04-11","false"],["2026-04-10","unknown"],[undefined,"unknown"]]) {
    const r = rules(branch,{events:{predecessorDeathDate}});
    assert.equal(r("1001").pleadingClosure,status);
    assert.equal(r("1010-2").shares,undefined);
  }
  for (const [successionOpeningDate,status] of [[undefined,"unknown"],["2026-06-02","false"],["2026-03-17","true"]]) {
    const r = rules(ordinary,{events:{successionOpeningDate}});
    assert.equal(r("1009-2").pleadingClosure,status);
  }
  assert.match(evaluate(ordinary,{events:{successionOpeningDate:"2026-03-16"}}).error,/inactive roster/);
});

test("Art. 1010(2) includes a spouse with one descendant, or a spouse alone", () => {
  const [child,other,spouse] = members(branch);
  const pair = rules(branch,{rows:[child,spouse]});
  assert.deepEqual(pair("1010-2").shares,[exact("A",2,5),exact("S",3,5)]);
  const sole = rules(branch,{rows:[spouse]});
  assert.equal(sole("1001").pleadingClosure,"false");
  assert.equal(sole("1003-2").pleadingClosure,"true");
  assert.deepEqual(sole("1010-2").shares,[exact("S",3,3)]);
  const pending = rules(branch,{rows:[child,other,{...spouse,included:null}]});
  assert.equal(pending("1003-2").pleadingClosure,"unknown");
  assert.equal(pending("1010-2").effectFullyDetermined,"unknown");
  assert.deepEqual(pending("1010-2").shares[0],{id:"A",lower:fraction(2,7),upper:fraction(2,4)});
  assert.deepEqual(pending("1010-2").shares[2],{id:"S",lower:fraction(0,1),upper:fraction(3,7)});
});

test("same-day precedence needs evidence and cannot override a later date", () => {
  for (const [predecessorDeathDate,predecessorDiedEarlierSameDay,expected] of [
    ["2026-04-10",true,"true"],["2026-04-10",false,"false"],["2026-04-10",undefined,"unknown"],
    ["2026-04-11",true,"false"],["2026-04-09",false,"true"],[undefined,true,"unknown"]
  ]) {
    const r = rules(branch,{events:{predecessorDeathDate},facts:{predecessorDiedEarlierSameDay}});
    for (const id of ["1001","1003-2","1010-2"]) assert.equal(r(id).pleadingClosure,expected,id);
  }
  assert.equal(rules(ordinary,{facts:{peersAreAscendants:undefined}})("1009-2").pleadingClosure,"unknown");
});

test("the sole descendant receives precisely one branch with complete membership",()=>{
  const [a,b,spouse] = members(branch);
  const sole = opts => rules(branch, opts)("1010-1-SOLE");
  assert.deepEqual(sole({rows:[a]}).shares,[exact("A",1,1)]);
  for (const rows of [[a,b],[a,spouse],[spouse],[a,{...spouse,included:null}],[a,{...b,included:null}]]){
    assert.equal(sole({rows}).shares,undefined);
  }
  assert.equal(sole({rows:[a],openWorld:true}).shares,undefined);
  assert.equal(sole({rows:[a],facts:{substitutesSameBranch:false}}).shares,undefined);
  assert.equal(sole({rows:[a],events:{predecessorDeathDate:undefined}}).shares,undefined);
});
