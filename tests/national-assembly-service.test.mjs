import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const vectors = JSON.parse(readFileSync("tests/vectors/national_assembly_act.json"));
const request = vectors.find(v => v.vectorId === "NA_134_SERVED_OFFICER").request;
const duty = "RULE-NA-134-1";
const service = "RULE-NA-134-2";
const prohibition = "RULE-NA-134-2-PROHIBITIONS";

function evaluate({ facts, events, asOf, recorded, rosters } = {}) {
  const input = { ...request, facts: { ...request.facts, ...facts },
    timeline: { asOf: asOf ?? request.timeline.asOf, recorded,
      events: { ...request.timeline.events, ...events } },
    rosters: rosters ?? request.rosters };
  const out = JSON.parse(execFileSync(cli, ["eval"], {
    input: JSON.stringify(input) + "\n", maxBuffer: 4 * 1024 * 1024
  }));
  assert.equal(out.error, undefined);
  return out.rules;
}

function stages(rules, expected) {
  for (const layer of ["epistemic", "adjudicative", "pleadingClosure"])
    assert.deepEqual([duty, service, prohibition, "RULE-KR-65-3"].map(id => rules[id]?.[layer]), expected);
}

test("passage alone requires four distinct services without setting a numeric deadline", () => {
  const before = evaluate({ asOf: "2026-03-01" });
  stages(before, ["true", "false", "false", "false"]);
  const recipients = before[duty].conclusions.map(({ args: [p] }) => {
    assert.equal(p.kind, "duty");
    assert.equal(p.actor, "speaker");
    assert.equal(p.polarity, "do");
    assert.equal(p.action, "serve_impeachment_resolution");
    const q = Object.fromEntries(p.qualifiers);
    assert.equal(q.timing, "withoutDelay");
    return [p.counterparty, q.document];
  });
  assert.deepEqual(recipients, [
    ["legislationAndJudiciaryChairAsProsecutor", "정본"], ["constitutionalCourt", "등본"],
    ["officer", "등본"], ["agencyHead", "등본"]
  ]);
  const failed = evaluate({ rosters: { impeachmentMembers: { openWorld: false,
    rows: [{ id: "m", class: "signedOther", included: true }] } } });
  stages(failed, ["false", "false", "false", "false"]);
});

test("service creates separate prohibitions for the appointing authority without adjudicating validity", () => {
  const after = evaluate();
  stages(after, ["true", "true", "true", "true"]);
  const actions = after[prohibition].conclusions.map(({ op, args: [p] }) => {
    assert.equal(op, "position");
    assert.equal(p.kind, "duty");
    assert.equal(p.actor, "appointingAuthority");
    assert.equal(p.polarity, "refrain");
    return p.action;
  });
  assert.deepEqual(actions, ["receive_resignation", "dismiss_impeached_officer"]);
  assert.equal(after[prohibition].validity, null);
  for (const [actor, truth] of [[false, "false"], [undefined, "unknown"]])
    stages(evaluate({ facts: { appointsImpeachedOfficer: actor } }), ["true", "true", truth, "true"]);
  // The judgment ending suspension does not rewrite the fact that the prohibitions arose.
  stages(evaluate({ asOf: "2026-03-15", events: { impeachmentDecisionDate: "2026-03-12" } }),
    ["true", "true", "true", "false"]);
});

test("undated, withheld and chronologically impossible service never inherits the vote date", () => {
  const events = { impeachmentServiceDate: undefined };
  stages(evaluate({ events }), ["true", "unknown", "unknown", "unknown"]);
  stages(evaluate({ events, facts: { impeachmentNotServed: true } }), ["true", "false", "false", "false"]);
  stages(evaluate({ recorded: { impeachmentServiceDate: "2026-03-04" } }),
    ["true", "unknown", "unknown", "unknown"]);
  stages(evaluate({ events: { impeachmentServiceDate: "2026-02-28" } }),
    ["true", "false", "false", "false"]);
  stages(evaluate({ events: { impeachmentVoteDate: "2018-04-16", impeachmentServiceDate: "2018-04-17" } }),
    [undefined, "true", "true", "true"]);
});
