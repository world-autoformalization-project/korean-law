import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const binary = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const records = ["civil_procedure_act", "administrative_litigation_act"]
  .flatMap(name => JSON.parse(readFileSync("tests/vectors/" + name + ".json", "utf8")));
const yes = {kind:"proved", std:"highProbability"};
const cause = records.find(x=>x.vectorId==="CIVPROC_CURE").request.slotInputs["CIVPROC-173-UNAVOIDABLE"];
const referral = {kind:"assessment", value:true, basis:"행정소송법 제8조 제2항",
  reason:"해당 재심청구에 대한 추후보완의 준용을 배제하는 특별규정은 없다고 보았다."};
const rejected = {...referral, value:false, reason:"이 신청의 추후보완에는 특별규정이 우선한다고 가정했다."};
const unresolved = {...yes, kind:"unproven", burdenBearer:"thirdParty"};
const layers = ["epistemic", "adjudicative", "pleadingClosure"];

function evaluate(vectorId, asOf, facts, events = {}, slots = {}, disclosed) {
  const input = structuredClone(records.find(r => r.vectorId === vectorId).request);
  input.timeline.asOf = asOf;
  input.timeline.disclosed = disclosed;
  Object.assign(input.facts, facts);
  Object.assign(input.timeline.events, events);
  Object.assign(input.slotInputs, slots);
  return JSON.parse(execFileSync(binary, [], {input:JSON.stringify(input)+"\n", maxBuffer:8e6}));
}

function assess(...args) {
  const out = evaluate(...args);
  assert.equal(out.error, undefined);
  return {
    rule: id => out.rules["RULE-" + id],
    paths: id => out.judgments.flatMap(row => row.paths.filter(p => p.rule === "RULE-" + id)),
    norm: name => out.norms.find(n => n.id === "NORM-AL-CURE-" + name),
    claim: name => out.judgments.find(row => row.key.args[0] === "procedural_cure_" + name)
  };
}

test("the civil and adapted conclusions have distinct grounds even with the same judgment", () => {
  const civil = assess("CIVPROC_CURE", "2026-12-04", {});
  const admin = assess("AL_8_FOREIGN_PROVISO", "2026-12-16", {});
  const excluded = assess("AL_8_FOREIGN_PROVISO", "2026-12-16", {}, {}, {"AL-SLOT-8-CURE":rejected});
  const noCause = assess("AL_8_FOREIGN_PROVISO", "2026-12-16", {}, {},
    {"CIVPROC-173-UNAVOIDABLE":{...cause,value:false,reason:"당사자에게 귀책이 있다고 가정했다."}});
  for (const layer of layers) {
    assert.equal(civil.claim("available")[layer],"true");
    assert.equal(civil.norm("AVAILABLE")[layer],"false");
    for (const norm of ["SCOPE","AVAILABLE","NO-ADJUSTMENT"])
      assert.equal(excluded.norm(norm)[layer],"false");
    assert.equal(admin.rule("CIVPROC-173-1")[layer],"false");
    assert.equal(admin.norm("AVAILABLE")[layer],"true");
    assert.equal(noCause.norm("SCOPE")[layer],"true");
    assert.equal(noCause.rule("AL-8-2-CURE")[layer],"true");
    assert.equal(noCause.norm("AVAILABLE")[layer],"false");
    assert.equal(noCause.norm("NO-ADJUSTMENT")[layer],"true");
  }
  for (const [name,rule,model] of [
    ["SCOPE","BASIS",null],["AVAILABLE","CURE-APPLIED","RULE-CIVPROC-173-1"],
    ["NO-ADJUSTMENT","EXCLUSION-APPLIED","RULE-CIVPROC-173-2"]
  ]) {
    const {grounds} = admin.norm(name);
    assert.equal(grounds.length,1);
    assert.equal(grounds[0].rule,"RULE-AL-8-2-" + rule);
    assert.equal(grounds[0].source,"AL-ART-8-2");
    assert.equal(grounds[0].derivedFrom,model);
  }
  for (const part of ["CURE","EXCLUSION"]) {
    const owner = "AL-8-2-" + part;
    const applied = owner + "-APPLIED";
    assert.deepEqual(admin.rule(owner).normPremises.map(n=>n.id),["NORM-AL-CURE-SCOPE"]);
    assert.equal(admin.rule(applied).normPremises,undefined);
    const paths = admin.paths(applied);
    assert.ok(paths.length > 0);
    for (const path of paths) {
      assert.ok(path.premises.some(p=>!p.negative && p.producer === "RULE-" + owner));
      assert.ok(!path.premises.some(p=>p.producer === "RULE-AL-8-2-BASIS"));
    }
    assert.ok(admin.paths(owner).some(path =>
      path.premises.some(p=>!p.negative && p.producer === "RULE-AL-8-2-BASIS")));
  }
});

test("the proviso needs an independent legal answer and the party's location at removal", () => {
  const id = "AL_8_FOREIGN_PROVISO", key = "AL-SLOT-8-FOREIGN";
  const original = records.find(r => r.vectorId === id).request.slotInputs[key];
  const denied = {...original,value:false,reason:"이 신청에서는 제5조가 기간 특례를 한정한다고 보았다."};
  for (const [day,abroad,answer,expected] of [
    ["2026-12-15",true,"undecided","true"],
    ["2026-12-16",true,"undecided","unknown"],
    ["2026-12-16",true,denied,"false"],
    ["2026-12-16",false,original,"false"],
    ["2026-12-16",undefined,original,"unknown"],
    ["2026-12-31",true,original,"true"],
    ["2027-01-01",true,original,"false"]
  ]) {
    const result = assess(id,day,{curePartyAbroadAtRemoval:abroad},{},{[key]:answer});
    for (const layer of layers) {
      assert.equal(result.norm("AVAILABLE")[layer],expected);
      assert.equal(result.norm("NO-ADJUSTMENT")[layer],"true");
    }
  }
  const read = disclosed => {
    const result = assess(id,"2026-12-16",{}, {}, {}, {[key]:disclosed});
    const path = result.claim("available").paths.find(p=>p.rule==="RULE-AL-8-2-CURE-APPLIED");
    assert.ok(path.premises.some(p=>p.producer==="RULE-AL-8-2-CURE"));
    assert.ok(!path.evidenceReferences.some(e=>e.reference.key===key));
    assert.ok(path.evidenceReferences.some(e=>e.reference.key==="CIVPROC-173-UNAVOIDABLE"));
    const [owner] = result.paths("AL-8-2-CURE");
    const ref = owner.evidenceReferences.map(e=>e.reference).find(r=>r.key===key);
    assert.equal(ref.kind,"assessment");
    assert.equal(ref.burdenBearer,undefined);
    assert.equal(ref.standard,undefined);
    return [result.norm("AVAILABLE").pleadingClosure,ref.basis,ref.reason];
  };
  assert.deepEqual(read("2026-12-16"),["true",original.basis,original.reason]);
  assert.deepEqual(read("2026-12-17"),["unknown",undefined,undefined]);
});

test("proof grades cannot supply legal scope or settle it through the applicant's burden", () => {
  for (const key of ["AL-SLOT-8-CURE","AL-SLOT-8-FOREIGN","CIVPROC-173-UNAVOIDABLE"]) {
    for (const value of [yes,{...yes,kind:"disproved"},unresolved,{...referral,std:yes.std}]) {
      const result = evaluate("AL_8_FOREIGN_PROVISO","2026-12-16",{}, {}, {[key]:value});
      assert.ok(result.error);
      assert.equal(result.rules,undefined);
    }
    const pending = assess("AL_8_FOREIGN_PROVISO","2026-12-16",{}, {}, {[key]:undefined});
    for (const layer of layers) assert.equal(pending.norm("AVAILABLE")[layer],"unknown");
  }
});

test("the location of cure is assessed independently of the applicant's location at removal", () => {
  const key = "AL-SLOT-5-CURE";
  const day = "2026-12-31";
  assert.ok(evaluate("AL_8_CURE",day,{}, {}, {[key]:yes}).error);
  for (const value of [undefined,"undecided"]) {
    const open = assess("AL_8_CURE",day,{}, {}, {[key]:value});
    for (const layer of layers) {
      assert.equal(open.rule("AL-5-CURE")[layer],"unknown");
      assert.equal(open.norm("AVAILABLE")[layer],"unknown");
    }
  }
});

test("an unresolved appeal exception cannot establish a missed period for the Article 8 cure", () => {
  const id = "AL_8_FOREIGN_PROVISO", day = "2026-12-16", key = "AL-SLOT-20-1-REVIEW";
  const facts = {administrativeAppealFiled:true, administrativeAppealAvailable:true,
    reviewNotDecided:true, reviewNotServed:true};
  const events = {administrativeAppealDate:"2026-09-02"};
  const applies = {kind:"assessment", value:true, basis:"행정소송법 제20조 제1항 단서",
    reason:"이 처분에 대한 9월 2일 심판청구를 특례의 적용 대상으로 보았다."};
  const denied = {...applies, value:false, reason:"이 청구에는 기산 특례가 미치지 않는다고 가정했다."};
  const failed = {...unresolved, burdenBearer:"plaintiff"};
  for (const v of [yes, {...yes,kind:"disproved"}, failed]) {
    const out = evaluate(id,day,facts,events,{[key]:v});
    assert.ok(out.error);
    assert.equal(out.rules,undefined);
  }
  const query = (answer, filed = true, when = events, disclosed) =>
    assess(id,day,{...facts,administrativeAppealFiled:filed},when,{[key]:answer},disclosed);
  for (const [result,appeal,elapsed] of [
    [query(undefined),"unknown","unknown"],
    [query("undecided"),"unknown","unknown"],
    [query(denied,true,events,{[key]:"2026-12-17"}),"unknown","unknown"],
    [query(applies,failed),"unknown","unknown"],
    [query(applies,true,{}),"unknown","unknown"],
    [query(applies),"true","false"],
    [query(denied),"false","true"]
  ]) {
    for (const layer of layers) {
      assert.equal(result.rule("AL-20-1-APPEAL")[layer],appeal);
      assert.equal(result.rule("AL-20-1-ELAPSED")[layer],elapsed);
      for (const name of ["SCOPE","AVAILABLE","NO-ADJUSTMENT"])
        assert.equal(result.norm(name)[layer],elapsed);
    }
  }
});

test("one act cannot borrow a different procedure to escape its failed conditions", () => {
  const civil = assess("CIVPROC_CURE", "2026-12-16", {curePartyAbroadAtRemoval:false});
  const both = assess("AL_8_CURE", "2026-12-04", {civilPeremptoryMissed:true},
    {civilPeremptoryLastDay:"2026-11-16"}, {"AL-SLOT-8-CURE":rejected});
  const contested = assess("AL_8_CURE", "2026-12-04", {civilPeremptoryMissed:true},
    {civilPeremptoryLastDay:"2026-11-16"});
  for (const layer of layers) {
    assert.equal(civil.rule("CIVPROC-173-1")[layer], "false");
    assert.equal(civil.rule("AL-8-2-CURE-APPLIED")[layer], "false");
    assert.equal(civil.claim("available")[layer], "false");
    assert.equal(civil.claim("excludes_court_adjustment")[layer], "true");
    for (const result of [both, contested]) {
      for (const rule of ["CIVPROC-173-1", "CIVPROC-173-2", "AL-8-2-CURE-APPLIED", "AL-8-2-EXCLUSION-APPLIED"])
        assert.equal(result.rule(rule)[layer], "false", rule + " " + layer);
      assert.equal(result.claim("available")[layer], "false");
      assert.equal(result.claim("excludes_court_adjustment")[layer], "false");
    }
  }
});

test("an assertion of no filing cannot hide an earlier or same-day recorded filing", () => {
  const asOf = "2026-12-04";
  for (const [date, expected] of [
    [undefined,"true"], ["2026-10-01","false"], ["2026-12-01","false"],
    [asOf,"false"], ["2026-12-05","true"]
  ]) {
    const row = assess("AL_8_CURE", asOf, {annulmentFiled:false}, {annulmentFilingDate:date});
    assert.equal(row.rule("AL-8-2-CURE-APPLIED").epistemic, expected, String(date));
  }
});

test("failure to prove an extension cannot prove the period elapsed for another request", () => {
  const day = "2026-10-05";
  for (const [extension, expected] of [[true,"false"], [false,"true"], [undefined,"unknown"], [unresolved,"unknown"]]) {
    const result = assess("AL_31_THIRD", day,
      {adminRetrialShortExtended:extension, adminCureForRetrial:true, adminCureActMissed:true},
      {adminRetrialDate:day, cureObstacleEndedDate:day, adminRetrialShortEnd:"2026-10-06"},
      {"AL-SLOT-8-CURE":referral, "CIVPROC-173-OBSTACLE":yes,"CIVPROC-173-UNAVOIDABLE":cause});
    for (const rule of ["AL-31-2-FILED-LATE", "AL-8-2-CURE-APPLIED"])
      for (const layer of layers) {
        const value = result.rule(rule)[layer];
        assert.equal(value,expected,rule+" "+layer);
      }
  }
});
