import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const examples = JSON.parse(readFileSync("tests/vectors/republic_of_korea.json"));
const bill = examples.find(v => v.vectorId === "KR_53_REVOTE").request;
const day = n => "2026-03-" + String(n).padStart(2, "0");
const id = suffix => "RULE-KR-53-" + suffix;

function evaluate(n, { events, facts, returned, recorded, evidenceFrom, rosters } = {}) {
  const request = {
    timeline: {
      asOf: day(n), recorded, evidenceFrom,
      events: { ...bill.timeline.events,
        ...(!returned && { billReturnDate: undefined, billRevoteDate: undefined }), ...events }
    },
    facts: { ...bill.facts, ...(!returned && { noBillReturnWithin15Days: true,
      noBillPublicationWithin15Days: true }), ...facts },
    rosters: { ...bill.rosters, ...rosters }
  };
  const out = JSON.parse(execFileSync(cli, ["eval"], {
    input: JSON.stringify(request) + "\n", maxBuffer: 4 * 1024 * 1024
  }));
  assert.equal(out.error, undefined);
  const duty = suffix => out.obligations.find(x => x.rule === id(suffix));
  return { duty, rule: suffix => out.rules[id(suffix)].pleadingClosure, judgments: out.judgments };
}

const open = { noBillPublicationAsOf: true };
const silence = { ...open, noPresidentialPublicationWithin5Days: true };
const publish = (n, speaker = false) => ({
  events: { billPromulgationDate: day(n) },
  facts: { billPromulgatedBySpeaker: speaker, noPresidentialPublicationWithin5Days: true }
});
const state = r => [r.created, r.outstanding, r.discharged, r.released, r.violated];

test("a dated receipt creates a duty, omission needs evidence, day sixteen preserves the breach", () => {
  assert.equal(evaluate(1).duty("1").created, "false");
  assert.equal(evaluate(2).duty("1").outstanding, "unknown");
  assert.deepEqual(state(evaluate(17, { facts: open }).duty("1")),
    ["true", "true", "false", "false", "false"]);
  assert.deepEqual(state(evaluate(18, { facts: open }).duty("1")),
    ["true", "true", "false", "false", "true"]);
  assert.equal(evaluate(18, { facts: { noBillPublicationWithin15Days: undefined } })
    .duty("1").violated, "unknown");
  const timely = evaluate(27, publish(17));
  assert.deepEqual(state(timely.duty("1")), ["true", "false", "true", "false", "false"]);
  assert.equal(timely.duty("6").created, "false");
  const late = evaluate(27, publish(18));
  assert.deepEqual(state(late.duty("1")), ["true", "false", "true", "false", "true"]);
  assert.deepEqual(state(late.duty("6")), ["true", "false", "true", "false", null]);
  const [first, second] = late.duty("1").performances;
  assert.equal(first.effective, "false");
  assert.equal(second.effective, "true");
  const law = late.judgments.find(j => j.key.args[0] === "law_promulgated");
  assert.deepEqual(law.key, second.path.key);
  assert.equal(law.paths.find(p => p.rule === second.path.rule).supportTruth, "true");
  assert.equal(law.paths.find(p => p.rule === first.path.rule).supportTruth, "false");
});

test("a subsequent return cannot undo an earlier publication or prevent commencement", () => {
  const early = evaluate(29, { ...publish(5), returned: true,
    facts: { ...publish(5).facts, noSpecialCommencement: true } });
  assert.equal(early.rule("2"), "false");
  assert.equal(early.rule("1-PUBLISH"), "true");
  assert.equal(early.rule("7"), "true");
  assert.deepEqual(state(early.duty("1")), ["true", "false", "true", "false", "false"]);
  const simultaneous = evaluate(29, { ...publish(17), returned: true });
  assert.equal(simultaneous.rule("2"), "true");
  assert.equal(simultaneous.rule("1-PUBLISH"), "false");
});

test("reconsideration releases the first duty and a losing revote can satisfy the Assembly duty", () => {
  const unresolved = evaluate(17, { returned: true });
  assert.equal(unresolved.duty("1").outstanding, "false");
  assert.equal(unresolved.duty("1").released, "unknown");
  const before = evaluate(17, { returned: true, facts: open });
  assert.deepEqual(state(before.duty("1")), ["true", "false", "false", "true", "false"]);
  assert.equal(before.duty("4-DUTY").outstanding, "true");
  const losing = structuredClone(bill.rosters.billRevoteMembers);
  losing.rows[0].class = "no";
  const after = evaluate(21, { returned: true, rosters: { billRevoteMembers: losing } });
  assert.equal(after.duty("4-DUTY").discharged, "true");
  assert.equal(after.rule("4"), "false");
  assert.equal(after.duty("6").created, "false");
  const flawed = evaluate(20, { returned: true, facts: { ...open, billReturnPartial: true } });
  assert.equal(flawed.duty("1").released, "false");
  assert.equal(flawed.duty("4-DUTY").created, "false");
  const delayed = evaluate(21, { returned: true, evidenceFrom: { billObjection: day(18) } });
  assert.equal(delayed.rule("2"), "unknown");
  assert.equal(delayed.duty("1").released, "unknown");
});

test("the Speaker's separate authority is checked at exercise and cannot cure an early act", () => {
  assert.equal(evaluate(23, { facts: silence }).duty("6-SPEAKER").created, "false");
  const ready = evaluate(24, { facts: silence });
  assert.equal(ready.duty("6").violated, null);
  assert.equal(ready.duty("6-SPEAKER").outstanding, "true");
  const early = evaluate(30, publish(23, true));
  assert.equal(early.rule("6-SPEAKER-PUBLISH"), "false");
  assert.equal(early.duty("6").released, "false");
  const legitimate = evaluate(30, publish(24, true));
  assert.deepEqual(state(legitimate.duty("6-SPEAKER")), ["true", "false", "true", "false", null]);
  assert.deepEqual(state(legitimate.duty("1")), ["true", "false", "false", "true", "true"]);
  assert.deepEqual(state(legitimate.duty("6")), ["true", "false", "false", "true", null]);
  const delayed = evaluate(30, { ...publish(24, true),
    evidenceFrom: { noPresidentialPublicationWithin5Days: day(25) } });
  assert.equal(delayed.rule("6-SPEAKER"), "true");
  assert.equal(delayed.rule("6-SPEAKER-PUBLISH"), "unknown");
  assert.equal(delayed.duty("6-SPEAKER").discharged, "unknown");
});

test("future and undisclosed acts cannot settle a current obligation", () => {
  assert.equal(evaluate(16, publish(17)).duty("1").discharged, "false");
  const hidden = { ...publish(17), recorded: { billPromulgationDate: day(21) } };
  assert.equal(evaluate(20, hidden).duty("1").discharged, "unknown");
  assert.equal(evaluate(21, hidden).duty("1").discharged, "true");
  const invalid = evaluate(29, { ...publish(17), facts: { billPromulgatedBySpeaker: false,
    billPublicationByImpeachedOfficer: false, billPublicationAlternativeAuthorized: false } });
  assert.equal(invalid.duty("1").discharged, "false");
  assert.equal(invalid.rule("1-PUBLISH"), "false");
});

test("a later identification of the actor cannot reinstate a default exercise", () => {
  const facts = { billReturnByImpeachedOfficer: false, billReturnAlternativeAuthorized: false };
  const evidenceFrom = Object.fromEntries(Object.keys(facts).map(k => [k, day(18)]));
  const out = evaluate(21, { returned: true, facts, evidenceFrom });
  assert.equal(out.rule("2"), "unknown");
  const request = out.judgments.find(j => j.key.args[0] === "reconsideration_requested");
  const guards = request.paths.find(p => p.rule === id("2")).guardSelections;
  const selected = guards.find(g => g.deferred.includes("billReturnByImpeachedOfficer"));
  assert.equal(selected.branch, "detailed");
  assert.deepEqual(selected.deferred, Object.keys(facts));
  assert.deepEqual(selected.present, []);
});

test("creation and breach use the evidence applicable at their own checkpoints", () => {
  const late = evaluate(27, { facts: open, evidenceFrom: { assemblyMotionIsBill: day(3) } });
  assert.equal(late.rule("1"), "true");
  assert.equal(late.duty("1").triggerDate, day(2));
  assert.equal(late.duty("1").created, "unknown");
  assert.equal(late.rule("5"), "unknown");
  assert.equal(late.duty("1").violationCheckpoint, day(18));
  const delayed = evaluate(27, { facts: open, evidenceFrom: { noBillPublicationWithin15Days: day(19) } });
  assert.equal(delayed.rule("5"), "true");
  assert.equal(delayed.duty("1").violated, "unknown");
  assert.equal(delayed.duty("6").created, "unknown");
  assert.equal(delayed.duty("1").accrual.onExpiry, "unresolved");
});

test("revote and silence use distinct confirmation and speaker trigger dates", () => {
  const ordinary = evaluate(28, { facts: silence });
  assert.equal(ordinary.duty("6").triggerDate, day(18));
  assert.equal(ordinary.duty("6-SPEAKER").triggerDate, day(24));
  const second = evaluate(28, { returned: true, events: { confirmedBillReceiptDate: day(20) }, facts: silence });
  assert.equal(second.duty("4-DUTY").triggerDate, day(17));
  assert.equal(second.duty("6").triggerDate, day(19));
  assert.equal(second.duty("6-SPEAKER").triggerDate, day(26));
  assert.equal(second.duty("6-SPEAKER").outstanding, "true");
  const late = evaluate(28, { events: { billReturnDate: day(18) }, facts: silence });
  assert.equal(late.duty("6-SPEAKER").triggerDate, day(24));
  assert.equal(late.duty("6-SPEAKER").outstanding, "true");
  const early = evaluate(28, { returned: true,
    events: { billReturnDate: day(1), confirmedBillReceiptDate: day(20) }, facts: silence });
  assert.equal(early.duty("6").triggerDate, day(18));
  assert.equal(early.duty("6-SPEAKER").triggerDate, day(24));
  assert.equal(early.duty("6").created, "false");
});
