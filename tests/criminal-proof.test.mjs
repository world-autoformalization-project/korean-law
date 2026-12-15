import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { test } from "node:test";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const slot = "CPA-SLOT-307-2-CHARGED-FACTS";
const proved = { kind: "proved", std: "beyondReasonableDoubt" };
const failed = { ...proved, kind: "unproven", burdenBearer: "defendant" };
const present = "CA-SLOT-21-1-PRESENT-FACTS";
const unlawful = "CA-SLOT-21-1-UNLAWFUL";
const reasonable = "CA-SLOT-21-1-REASONABLE";
const current = "CA-SLOT-21-1-PRESENT-ASSESSMENT";
const defense = {
  [present]: proved,
  [current]: { kind:"assessment", value:true, basis:"형법 제21조 제1항",
    reason:"방위행위 당시 해당 침해가 계속되고 있었다고 보았다." },
  [unlawful]: { kind: "assessment", value: true, basis: "형법 제21조 제1항",
    reason: "침해를 허용할 근거가 없음" },
  [reasonable]: { kind: "assessment", value: true, basis: "형법 제21조 제1항",
    reason: "침해를 막는 데 필요한 범위의 방위임" }
};
const merits = { criminalMeritsDecisionDue: true, chargedFactsBasedOnEvidence: true };
const ca13 = "ca_13_unawareness_exception";
const ca14 = "ca_14_negligence_penalty";
const cpa325 = "cpa_325_case_not_criminal";
const stip = (predicateId, value) => ({
  key: { kind: "institutionalFact", predicateId, args: predicateId === cpa325
    ? ["defendant", "chargedFacts"] : ["defendant", "chargedAct", "offenceElement"] },
  value: String(value)
});
const timeline = { asOf: "2026-06-01", events: { criminalActDate: "2026-04-03" } };
const review = (evidence, facts = merits, options = {}) => {
  const input = JSON.stringify({ timeline, procedure: "openRecord", stipulatedJudgments: [stip(cpa325, false)],
    facts, slotInputs: { [slot]: evidence }, ...options }) + "\n";
  return JSON.parse(execFileSync(exe, [], { input, encoding: "utf8" }));
};
const path = (out, id) => out.judgments.flatMap(j => j.paths).find(p => p.rule === id);
const layers = r => [r.epistemic, r.adjudicative, r.pleadingClosure];

test("A boolean or a reassigned burden cannot replace proof of charged facts", () => {
  assert.ok(review(true).error);
  const omitted = review("undecided");
  assert.deepEqual(layers(omitted.rules["RULE-CPA-325"]), ["unknown", "unknown", "unknown"]);
  assert.equal(path(omitted, "RULE-CPA-307-2").evidenceReferences.find(e => e.reference.key === slot).reference.present, false);
  for (const evidence of [failed, { ...proved, std: "highProbability" }, { ...proved, std: "primaFacie" }]) {
    const out = review(evidence);
    const e = path(out, "RULE-CPA-307-2").evidenceReferences.find(e => e.reference.key === slot).reference;
    assert.equal(e.epistemic, "unknown");
    assert.equal(e.requiredStandard, "beyondReasonableDoubt");
    assert.equal(e.riskFallsOn, "prosecutor");
    assert.deepEqual(layers(out.rules["RULE-CPA-307-2"]), ["unknown", "false", "false"]);
    assert.deepEqual(layers(out.rules["RULE-CPA-325"]), ["unknown", "true", "true"]);
    assert.ok(path(out, "RULE-CPA-325").premises.some(p =>
      p.negative && p.key.args[0] === "charged_facts_established"));
    assert.equal(out.rules["RULE-CPA-325"].effect.action, "pronounce_acquittal_by_judgment");
  }
  const contrary = review({ ...proved, kind: "disproved" });
  assert.deepEqual(layers(contrary.rules["RULE-CPA-307-2"]), ["false", "false", "false"]);
  assert.deepEqual(layers(contrary.rules["RULE-CPA-325"]), ["true", "true", "true"]);
});

test("evidence basis, legal noncriminality and merits stage vary independently", () => {
  const unsupported = review(proved, { ...merits, chargedFactsBasedOnEvidence: false }).rules;
  assert.equal(unsupported["RULE-CPA-307-1"].pleadingClosure, "false");
  assert.equal(unsupported["RULE-CPA-307-2"].pleadingClosure, "false");
  assert.equal(unsupported["RULE-CPA-325"].pleadingClosure, "true");
  const legal = review(proved, merits, { stipulatedJudgments: [stip(cpa325, true)] }).rules;
  assert.equal(legal["RULE-CPA-307-2"].pleadingClosure, "true");
  assert.equal(legal["RULE-CPA-325"].effect.kind, "duty");
  assert.equal(review(proved).rules["RULE-CPA-325"].effect, null);
  assert.equal(review(failed, { ...merits, criminalMeritsDecisionDue: false }).rules["RULE-CPA-325"].pleadingClosure, "false");
  assert.equal(review(failed, merits, { timeline: { asOf: "2007-12-31" }, stipulatedJudgments: [] }).rules["RULE-CPA-325"], undefined);
});

test("special law and negligent causation are necessary, neither entails punishment", () => {
  const facts = { criminalElementUnawarenessFound: true };
  const run = (special, negligence, criminalActDate = "2021-12-09") => review(undefined, facts, {
      stipulatedJudgments: special === undefined ? [] : [stip(ca13, special), stip(ca14, special)],
      procedure: "civilPleading", timeline: { asOf: "2026-06-01", events: { criminalActDate } },
      slotInputs: { "CA-SLOT-14-NEGLECT-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CA-14",reason:"이 사례에서 다음 평가를 채택함. 해당 피고인이 정상적 주의를 게을리하여 이 행위의 해당 성립요소인 사실을 인식하지 못함"},
    "CA-SLOT-14-NEGLECT-FACTS": negligence }
    }).rules;
  assert.equal(run(undefined, proved, "2021-12-08")["RULE-CA-13"], undefined);
  assert.equal(run(undefined, proved)["RULE-CA-13"].pleadingClosure, "unknown");
  assert.equal(run(false, proved)["RULE-CA-13"].effect.polarity, "refrain");
  assert.equal(run(false, proved)["RULE-CA-14"].pleadingClosure, "false");
  assert.equal(run(true, failed)["RULE-CA-14"].pleadingClosure, "false");
  const special = run(true, proved);
  assert.equal(special["RULE-CA-13"].pleadingClosure, "false");
  assert.equal(special["RULE-CA-14"].pleadingClosure, "true");
  assert.equal(special["RULE-CA-14"].effect, null);
  assert.equal(special["RULE-CA-14"].conclusions[0].args[0], "negligence_special_basis");
});

test("criminal age and justified defense are independent paths to one duty", () => {
  const run = (age, slotInputs = defense, other = true) => review(undefined,
    { completedAgeAtActYears: age, defendedOwnInterest: false, defendedAnotherInterest: other }, { slotInputs });
  assert.ok(run(-1).error);
  assert.equal(run(undefined).rules["RULE-CA-9"].pleadingClosure, "unknown");
  const child = run(13);
  const duty = child.judgments.find(j => j.key.args[0]?.action === "punish_charged_act");
  assert.deepEqual(duty.paths.filter(p => p.supportTruth === "true").map(p => p.rule).sort(),
    ["RULE-CA-21-1", "RULE-CA-9"]);
  const older = run(14);
  assert.equal(older.rules["RULE-CA-9"].pleadingClosure, "false");
  assert.equal(older.rules["RULE-CA-21-1"].pleadingClosure, "true");
  assert.equal(run(14, defense, false).rules["RULE-CA-21-1"].pleadingClosure, "false");
  for (const key of Object.keys(defense)) {
    const open = run(14, { ...defense, [key]: "undecided" });
    assert.deepEqual(layers(open.rules["RULE-CA-21-1"]), Array(3).fill("unknown"));
    const negative = key === present ? { ...proved, kind: "disproved" } :
      { ...defense[key], value: false, reason: key === current ? "이미 종료된 침해임" : key === unlawful ? "허용된 침해임" : "방위 범위를 초과함" };
    const rejected = run(13, { ...defense, [key]: negative });
    assert.deepEqual(layers(rejected.rules["RULE-CA-21-1"]), Array(3).fill("false"));
    assert.equal(rejected.rules["RULE-CA-9"].pleadingClosure, "true");
  }
});

test("Article 21 keeps timing evidence separate from three reasoned assessments", () => {
  const run = (changes, disclosed) => review(undefined, { defendedOwnInterest: true }, {
    slotInputs: { ...defense, ...changes }, timeline: { ...timeline, disclosed }
  });
  const rule = "RULE-CA-21-1";
  const ref = (out, key) => path(out, rule).evidenceReferences.find(e => e.reference.key === key).reference;
  const accepted = run({});
  assert.deepEqual(layers(accepted.rules[rule]), Array(3).fill("true"));
  assert.equal(ref(accepted, present).requiredStandard, "primaFacie");
  assert.equal(run({ [present]: defense[unlawful] }).error, "wrong slot input kind: " + present);
  for (const key of [current, unlawful, reasonable]) {
    const value = defense[key];
    const r = ref(accepted, key);
    assert.deepEqual([r.kind, r.basis, r.reason], ["assessment", value.basis, value.reason]);
    assert.equal(r.riskFallsOn, undefined);
    assert.equal(r.requiredStandard, undefined);
    const hidden = { [key]: "2026-06-02" };
    const pending = run({}, hidden);
    assert.deepEqual(layers(pending.rules[rule]), Array(3).fill("unknown"));
    assert.equal(ref(pending, key).basis, undefined);
    for (const wrong of [proved, failed, { ...value, reason: "" }, { ...value, std: "primaFacie" }])
      assert.ok(run({ [key]: wrong }).error);
    assert.equal(run({ [key]: proved }, hidden).error, "wrong slot input kind: " + key);
  }
});

test("a legal assessment is distinct from a factual observation and from proof of guilt", () => {
  for (const old of [true, false, proved, {...proved, std: "primaFacie"}]) {
    assert.match(review(proved, {...merits, chargedCaseNotCrime:old}, {stipulatedJudgments:[]}).error, /retired fact: chargedCaseNotCrime/);
    assert.match(review(proved, {...merits, criminalSpecialProvisionApplies:old}).error, /retired fact: criminalSpecialProvisionApplies/);
  }
  {
    const out = review(proved, merits, {stipulatedJudgments:[]});
    assert.deepEqual(layers(out.rules["RULE-CPA-325"]), Array(3).fill("unknown"));
    assert.deepEqual(out.rules["RULE-CPA-325"].stipulationDependencies, []);
    assert.ok(!out.coverageGaps.some(g => g.key.args[0] === cpa325));
  }
  for (const [assessment, expected] of [[false,"false"], [true,"true"], ["unknown","unknown"]]) {
    const result = review(proved, merits, {stipulatedJudgments:[stip(cpa325, assessment)]});
    assert.deepEqual(layers(result.rules["RULE-CPA-325"]), Array(3).fill(expected));
    assert.equal(result.rules["RULE-CPA-325"].stipulationDependencies[0].args[0], cpa325);
    assert.equal(result.rules["RULE-CPA-307-2"].adjudicative, "true");
  }
  const other = stip(cpa325, true);
  other.key.args[0] = "otherDefendant";
  assert.match(review(proved, merits, {stipulatedJudgments:[other]}).error, /non-stipulable/);
  // Neither an acquittal for want of proof nor an undetermined legal view needs to invent facts.
  assert.equal(review(failed, merits, {stipulatedJudgments:[]}).rules["RULE-CPA-325"].adjudicative, "true");
});

test("an exception to Article 13 cannot serve as the negligence provision in Article 14", () => {
  const run = (assessments, found=true) => review(undefined, {
    criminalElementUnawarenessFound:found
  }, {slotInputs:{"CA-SLOT-14-NEGLECT-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CA-14",reason:"이 사례에서 다음 평가를 채택함. 해당 피고인이 정상적 주의를 게을리하여 이 행위의 해당 성립요소인 사실을 인식하지 못함"},
    "CA-SLOT-14-NEGLECT-FACTS":proved}, stipulatedJudgments:assessments}).rules;
  const verify = (rules,a,b) => {
    assert.deepEqual(layers(rules["RULE-CA-13"]), Array(3).fill(a));
    assert.deepEqual(layers(rules["RULE-CA-14"]), Array(3).fill(b));
  };
  verify(run([]), "unknown","unknown");
  verify(run([stip(cpa325,true)]), "unknown","unknown");
  verify(run([stip(ca13,true)]), "false","unknown");
  verify(run([stip(ca13,false)]), "true","false");
  verify(run([stip(ca14,true)]), "unknown","unknown");
  verify(run([stip(ca13,true),stip(ca14,false)]), "false","false");
  verify(run([stip(ca13,true),stip(ca14,true)]), "false","true");
  verify(run([stip(ca13,true),stip(ca14,true)],false), "false","false");
  verify(run([stip(ca13,false),stip(ca14,true)]), "true","false");
  const absent = review(undefined, {}, {stipulatedJudgments:[stip(ca13,false)]});
  assert.equal(absent.rules["RULE-CA-13"].epistemic,"unknown");
});

test("alleged dates must be visible and cannot postdate an adjudication", () => {
  const facts = {...merits, completedAgeAtActYears:13, defendedOwnInterest:true,
    criminalElementUnawarenessFound:true};
  const check = (timeline, expected) => {
    const r = review(undefined, facts, {timeline, stipulatedJudgments:[stip(ca13,false),stip(cpa325,true)],
      slotInputs: { [slot]:proved, ...defense }}).rules;
    for (const id of ["CA-9","CA-13","CA-21-1","CPA-307-1","CPA-307-2","CPA-325"])
      assert.deepEqual(layers(r["RULE-"+id]),Array(3).fill(expected),id);
  };
  const asOf = "2026-06-01";
  check({asOf}, "unknown");
  check({...timeline, recorded:{criminalActDate:"2026-06-02"}}, "unknown");
  check({asOf, events:{criminalActDate:"2026-06-02"}}, "false");
  check({asOf, events:{criminalActDate:asOf}}, "true");
  const old = review(proved,merits,{timeline:{asOf, events:{criminalActDate:"2021-12-08"}}}).rules;
  assert.equal(old["RULE-CA-9"],undefined);
  assert.equal(old["RULE-CPA-307-2"].epistemic,"true");
  const future = review(failed, merits, {timeline:{asOf, events:{criminalActDate:"2026-06-02"}}});
  assert.equal(future.rules["RULE-CPA-325"].adjudicative,"false");
});
