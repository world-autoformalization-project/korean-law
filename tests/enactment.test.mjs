import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const suffix = process.platform === "win32" ? ".exe" : "";
const example = JSON.parse(readFileSync("docs/semantics/road-occupation.jsonl","utf8"));
function run(requests, direct = false) {
  const exe = direct ? "lean/.lake/build/bin/lexkernel" : "rust/target/debug/lexctl";
  const input = requests.map(r => JSON.stringify(r)).join("\n") + "\n";
  const out = execFileSync(exe + suffix,[direct ? "--enact" : "enact"],{input,encoding:"utf8"});
  const rows = out.trim().split(/\r?\n/).map(s => JSON.parse(s));
  assert.equal(rows.length,requests.length);
  return rows;
}
function change(edit) {
  const c = structuredClone(example);
  edit(c,c.records[0].record,c.records[1].record,c.dispute);
  return c;
}
function permitOnly() {
  return change((c,b,d,q) => {
    c.plan = "roadOccupation";
    q.timeline.events = {roadPermitDate:q.timeline.events.roadPermitDate};
    delete q.slotInputs["ADMIN-SLOT-15-NULLITY"];
    q.facts = {newPrivateRoadOccupation:true,roadFacilityIsLamp:true,
      competentRoadAuthority:true,roadPermitIssued:true};
  });
}
const effects = r => r.steps.map(s => s.effective);
const rule = (r,id) => r.downstream.rules["RULE-"+id];

test("the registered program is replayed in date order, once per record", () => {
  const [r, reversed] = run([example,change(c => c.records.reverse())]);
  assert.deepEqual(r,reversed);
  assert.deepEqual([r],run([example],true));
  assert.deepEqual(effects(r),["true","true"]);
  const [bill,decree] = r.steps;
  assert.deepEqual(bill.basis,[]);
  assert.equal(bill.grantAtCutoff.rule,"RULE-KR-53-1");
  assert.equal(bill.exerciseDate,"2025-07-11");
  assert.equal(bill.previousDay.epistemic,"false");
  assert.equal(decree.exerciseDate,"2026-08-28");
  assert.deepEqual(decree.basis,[{instrument:bill.instrument,edition:bill.proposal}]);
  assert.equal(decree.grantAtCutoff.rule,"RULE-ROAD-61-3");
  assert.equal(decree.commencement.epistemic,"true");
  assert.equal(decree.commencement.adjudicative,"true");
  assert.deepEqual(decree.key.args[1].slice(-2),["action","lamp-decree"]);
  assert.match(decree.proposal.sources[0].sha256,/^[a-f0-9]{64}$/);
  assert.equal(r.status,"assessed");
  assert.equal(rule(r,"ROAD-61-1-PERMIT").closure,"true");
  assert.equal(rule(r,"ADMIN-15").closure,"true");
  assert.equal(rule(r,"AL-20-1").closure,"false");
  assert.equal(rule(r,"AL-20-2-FILED").closure,"true");
});

test("a failed step, unresolved authority and a missing named producer stay distinct", () => {
  const ordinary = permitOnly();
  ordinary.records[0].record.facts.assemblyMotionIsBill = false;
  const [denied,unresolved,missing,unavailable,hidden,first] = run([
    change((c,b,d) => d.facts.decreeConcernsRoadFacilityKinds = false),
    change((c,b,d) => d.slotInputs = {}),
    change((c,b) => b.facts.assemblyMotionIsBill = false),
    ordinary,
    change((c,b,d) => d.timeline.disclosed = {"KR-SLOT-75-SPECIFIC":"2026-09-19"}),
    change((c,b) => delete b.facts.assemblyMotionIsBill)
  ]);
  assert.deepEqual(effects(denied),["true","false"]);
  assert.equal(rule(denied,"ROAD-DEC-55-1").available,false);
  assert.equal(rule(denied,"ROAD-61-1-PERMIT").closure,"false");
  for (const r of [unresolved,hidden]) {
    assert.deepEqual(effects(r),["true","unknown"]);
    assert.equal(r.status,"unresolved");
    assert.equal(r.downstream,null);
  }
  assert.deepEqual(effects(first),["unknown"]);
  assert.equal(first.downstream,null);
  for (const r of [missing,unavailable]) {
    assert.deepEqual(effects(r),["false","false"]);
    assert.deepEqual(r.steps[1].basis,[]);
    assert.equal(r.steps[1].exercise.available,false);
  }
  assert.equal(missing.status,"unavailable");
  assert.deepEqual(missing.unavailableProducers,["RULE-ROAD-61-1-PERMIT"]);
  assert.equal(missing.downstream,null);
  assert.equal(unavailable.status,"assessed");
  assert.equal(rule(unavailable,"ROAD-61-1-PERMIT").available,false);
});

test("disputes use only reached editions and cannot change a prior act", () => {
  const early = permitOnly();
  early.dispute.timeline.asOf = "2026-09-17";
  early.dispute.timeline.events.roadPermitDate = "2026-09-17";
  early.records.pop();
  const [before,late,unknown,annulled] = run([
    early,
    change((c,b,d,q) => q.timeline.events.roadPermitDate = "2026-09-17"),
    change((c,b,d,q) => delete q.slotInputs["ROAD-SLOT-61-CONDITIONS"]),
    change((c,b,d,q) => {
      q.timeline.events.annulmentEffectiveDate = "2026-12-01";
      q.facts.competentAnnulment = true;
    })
  ]);
  assert.deepEqual(effects(before),["true"]);
  assert.equal(rule(before,"ROAD-DEC-55-1").available,false);
  assert.deepEqual(late.steps,annulled.steps);
  assert.equal(rule(late,"ROAD-61-1-PERMIT").closure,"false");
  assert.equal(rule(unknown,"ROAD-61-1-PERMIT").closure,"unknown");
  assert.equal(rule(annulled,"ADMIN-15").closure,"false");
  assert.equal(rule(annulled,"AL-20-2-FILED").closure,"true");
});

test("plans, row vocabulary and dates are closed even beyond a suspended step", () => {
  const edits = [
    c => c.plan = "unregistered",
    c => c.standing = [],
    c => c.records.pop(),
    c => c.records[1] = c.records[0],
    c => c.records[0].instrument.kind = "party",
    c => c.records[0].instrument.id = "unseen",
    c => c.records[0].instrument.change = "repeal",
    (c,b) => b.timeline.asOf = "2025-08-02",
    (c,b) => b.procedure = "civilPleading",
    (c,b) => b.timeline.events.roadPermitDate = "2025-07-02",
    (c,b) => b.slotInputs = {"KR-SLOT-75-SPECIFIC":"undecided"},
    (c,b,d) => d.facts.roadDecreePublished = "true",
    (c,b,d) => d.facts.assemblyMotionIsBill = true,
    (c,b,d) => {delete b.facts.assemblyMotionIsBill; d.timeline.asOf = "2026-09-20";},
    (c,b,d,q) => q.stipulatedJudgments = [],
    (c,b,d,q) => q.facts.noSpecialCommencement = false,
    (c,b,d,q) => q.ruleIds = [],
    (c,b,d,q) => q.timeline.asOf = "2026-09-17"
  ];
  const result = run([...edits.map(change),example]);
  for (const [i,r] of result.slice(0,-1).entries()) assert.ok(r.error,"bad request "+i);
  assert.equal(result.at(-1).status,"assessed");
});

test("a burden can defeat a claim without disproving the enabling decree", () => {
  const variants = [
    change((c,b,d) => d.slotInputs["KR-SLOT-75-SPECIFIC"].std = "primaFacie"),
    change((c,b,d) => d.slotInputs["KR-SLOT-75-SPECIFIC"].kind = "disproved"),
    change((c,b,d) => delete d.slotInputs),
    ...["$proponent","$opponent"].map(burdenBearer =>
      change((c,b,d) => d.facts.decreeConcernsRoadFacilityKinds =
        {kind:"unproven",std:"highProbability",burdenBearer})),
    change((c,b,d) => {
      d.slotInputs["KR-SLOT-75-SPECIFIC"].std = "primaFacie";
      d.facts.decreeNoSpecialCommencement = false;
    })
  ];
  const results = run(variants);
  assert.deepEqual(results,run(variants,true));
  const [weak,refuted,silent,reportedA,reportedB,independent] = results;
  const exercise = r => r.steps[1].exercise;
  assert.equal(exercise(weak).closure,"false");
  assert.equal(exercise(silent).closure,"unknown");
  for (const r of [weak,silent,reportedA,reportedB]) {
    assert.equal(exercise(r).epistemic,"unknown");
    assert.equal(exercise(r).sharedSupport,"unknown");
    assert.deepEqual(effects(r),["true","unknown"]);
    assert.equal(r.downstream,null);
    assert.equal(r.status,"unresolved");
  }
  assert.equal(exercise(refuted).sharedSupport,"false");
  assert.equal(exercise(independent).sharedSupport,"unknown");
  assert.equal(independent.steps[1].commencement.sharedSupport,"false");
  for (const r of [refuted,independent]) {
    assert.deepEqual(effects(r),["true","false"]);
    assert.equal(r.status,"assessed");
    assert.equal(rule(r,"ROAD-DEC-55-1").available,false);
  }
});
