import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { test } from "node:test";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const slot = "CPA-SLOT-307-2-CHARGED-FACTS";
const proved = { kind: "proved", std: "beyondReasonableDoubt" };
const failed = { ...proved, kind: "unproven", burdenBearer: "defendant" };
const merits = { criminalMeritsDecisionDue: true, chargedCaseNotCrime: false, chargedFactsBasedOnEvidence: true };
const review = (evidence, facts = merits, options = {}) => {
  const input = JSON.stringify({ timeline: { asOf: "2026-06-01" }, procedure: "openRecord",
    facts, slotInputs: { [slot]: evidence }, ...options }) + "\n";
  return JSON.parse(execFileSync(exe, [], { input, encoding: "utf8" }));
};
const path = (out, id) => out.judgments.flatMap(j => j.paths).find(p => p.rule === id);
const layers = r => [r.epistemic, r.adjudicative, r.pleadingClosure];

test("A boolean or a reassigned burden cannot replace proof of charged facts", () => {
  assert.ok(review(true).error);
  const omitted = review("undecided");
  assert.deepEqual(layers(omitted.rules["RULE-CPA-325"]), ["unknown", "unknown", "unknown"]);
  assert.equal(path(omitted, "RULE-CPA-307-2").evidenceReferences[0].reference.present, false);
  for (const evidence of [failed, { ...proved, std: "highProbability" }, { ...proved, std: "primaFacie" }]) {
    const out = review(evidence);
    const e = path(out, "RULE-CPA-307-2").evidenceReferences[0].reference;
    assert.equal(e.epistemic, "unknown");
    assert.equal(e.requiredStandard, "beyondReasonableDoubt");
    assert.equal(e.riskFallsOn, "prosecutor");
    assert.deepEqual(layers(out.rules["RULE-CPA-307-2"]), ["unknown", "false", "false"]);
    assert.deepEqual(layers(out.rules["RULE-CPA-325"]), ["unknown", "true", "true"]);
    assert.equal(path(out, "RULE-CPA-325").premises[0].negative, true);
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
  const legal = review(proved, { ...merits, chargedCaseNotCrime: true }).rules;
  assert.equal(legal["RULE-CPA-307-2"].pleadingClosure, "true");
  assert.equal(legal["RULE-CPA-325"].effect.kind, "duty");
  assert.equal(review(proved).rules["RULE-CPA-325"].effect, null);
  assert.equal(review(failed, { ...merits, criminalMeritsDecisionDue: false }).rules["RULE-CPA-325"].pleadingClosure, "false");
  assert.equal(review(failed, merits, { timeline: { asOf: "2007-12-31" } }).rules["RULE-CPA-325"], undefined);
});

test("special law and negligent causation are necessary, neither entails punishment", () => {
  const facts = { criminalElementUnawarenessFound: true };
  const run = (special, negligence, criminalActDate = "2021-12-09") => review(undefined,
    { ...facts, criminalSpecialProvisionApplies: special }, {
      procedure: "civilPleading", timeline: { asOf: "2026-06-01", events: { criminalActDate } },
      slotInputs: { "CA-SLOT-14-NEGLECT": negligence }
    }).rules;
  assert.equal(run(false, proved, "2021-12-08")["RULE-CA-13"], undefined);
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
  const defense = {
    "CA-SLOT-21-1-PRESENT": proved,
    "CA-SLOT-21-1-UNLAWFUL": proved,
    "CA-SLOT-21-1-REASONABLE": proved
  };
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
    assert.equal(open.rules["RULE-CA-21-1"].pleadingClosure, "unknown");
    const rejected = run(13, { ...defense, [key]: { ...proved, kind: "disproved" } });
    assert.equal(rejected.rules["RULE-CA-21-1"].pleadingClosure, "false");
    assert.equal(rejected.rules["RULE-CA-9"].pleadingClosure, "true");
  }
});
