import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const { request } = JSON.parse(readFileSync("tests/vectors/civil_code.json", "utf8"))
  .find(v => v.vectorId === "CIVIL_THIRD_PARTY_FRAUD");
const query = { legalDate: "2026-04-01", person: "declarant", objectId: "civilAct", jurisdiction: "KR" };
const ext = process.platform === "win32" ? ".exe" : "";
const endpoints = [["lean/.lake/build/bin/lexkernel" + ext, []], ["rust/target/debug/lexctl" + ext, ["eval"]]];
const id = "RULE-CIVIL-141";

for (const [exe, args] of endpoints) {
  const run = req => JSON.parse(execFileSync(exe, args, { input: JSON.stringify(req) + "\n", encoding: "utf8" }));
  const read = (overrides = {}, timeline = request.timeline) => {
    const out = run({ ...request, timeline, effectQuery: { ...query, ...overrides } });
    assert.equal(out.error, undefined);
    return out;
  };

  test(exe + " receipt changes the present assessment of an earlier date", () => {
    const early = read({}, { ...request.timeline, asOf: "2026-06-14" }).rules[id].scopedEffect;
    assert.equal(early.knownAt, "2026-06-14");
    assert.equal(early.applies, "false");
    const after = read();
    const view = after.rules[id].scopedEffect;
    assert.equal(view.applies, "true");
    assert.equal(view.support, "true");
    assert.equal(view.begins, "2026-04-01");
    assert.equal(view.legalDate, view.begins);
    assert.equal(view.occurred, "2026-06-15");
    assert.equal(view.knownAt, view.occurred);
    assert.deepEqual(view.conclusion, { op: "validity", args: ["civil_act_between_parties", "void"] });
    assert.equal(read({ person: "counterparty", legalDate: "2026-05-02" }).rules[id].scopedEffect.applies, "true");
    assert.equal(read({ legalDate: "2026-06-15" }).rules[id].scopedEffect.applies, "true");
    const original = run(request);
    delete after.rules[id].scopedEffect;
    assert.deepEqual(after, original);
  });

  test(exe + " scope limits one conclusion without changing third party protection", () => {
    for (const mismatch of [{ legalDate: "2026-03-31" }, { person: "thirdParty" },
      { person: "canceller" }, { objectId: "unrelated" }, { jurisdiction: "other" }]) {
      const { rules } = read(mismatch);
      assert.equal(rules[id].scopedEffect.applies, "false");
      assert.equal(rules[id].scopedEffect.support, "true");
      assert.equal(rules["RULE-CIVIL-110-3"].effect.kind, "immunity");
      assert.equal(rules["RULE-CIVIL-141-RESTITUTION"].scopedEffect, undefined);
    }
    for (const key of ["civilActDate", "cancellationReceiptDate"]) {
      const timeline = { ...request.timeline, events: { ...request.timeline.events, [key]: undefined } };
      const view = read({}, timeline).rules[id].scopedEffect;
      assert.equal(view[key === "civilActDate" ? "begins" : "occurred"], null);
      assert.equal(view.applies, "unknown");
    }
  });

  test(exe + " queries cannot override the assessment cutoff or request a forecast", () => {
    for (const invalid of [{ knownAt: "2025-01-01" }, { legalDate: "2026-06-16" },
      { legalDate: "2026-02-29" }, { person: " " }]) {
      assert.ok(run({ ...request, effectQuery: { ...query, ...invalid } }).error);
    }
    assert.ok(run({ relations: [{ ...request, id: "A", scope: "S", effectQuery: query }] }).error);
  });
}
