import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const { request } = JSON.parse(readFileSync("tests/vectors/civil_code.json", "utf8"))
  .find(v => v.vectorId === "CIVIL_THIRD_PARTY_FRAUD");
const yes = { kind: "proved", std: "highProbability" };
const no = { kind: "disproved", std: "highProbability" };
const query = { legalDate: "2026-04-01", person: "A", objectId: "N", jurisdiction: "KR" };
const ext = process.platform === "win32" ? ".exe" : "";
const endpoints = [["lean/.lake/build/bin/lexkernel" + ext, []], ["rust/target/debug/lexctl" + ext, ["eval"]]];

for (const [exe, args] of endpoints) {
  function run(sender, facts = {}, options = {}) {
    const grounding = { profile: "capacity", scope: "Q", bindings: [
      { role: "civilAct", kind: "action", id: "N" },
      { role: "counterparty", kind: "party", id: "B" },
      { role: "canceller", kind: "party", id: sender },
      { role: "declarant", kind: "party", id: "A" }
    ] };
    const input = JSON.stringify({
      ...request, grounding, facts: { ...request.facts, ...facts }, effectQuery: query, ...options
    }) + "\n";
    return JSON.parse(execFileSync(exe, args, { input, encoding: "utf8" }));
  }

  test(exe + " another sender cannot affirm acting as the declarant", () => {
    for (const claim of [true, yes, { ...yes, std: "primaFacie" }]) {
      const out = run("X", { cancellerIsDeclarant: claim });
      assert.match(out.error, /conflicting party identities: cancellerIsDeclarant/);
      assert.equal(out.rules, undefined);
    }
    assert.match(run("B").error, /conflicting party identities/);
    assert.match(run("X", {}, { procedure: "openRecord" }).error, /conflicting party identities/);
    const visible = run("X", {}, { timeline: {
      ...request.timeline, disclosed: { cancellerIsDeclarant: request.timeline.asOf }
    } });
    assert.match(visible.error, /conflicting party identities/);
    for (const key of ["disclosed", "evidenceFrom"]) {
      const hidden = run("X", {}, { timeline: {
        ...request.timeline, [key]: { cancellerIsDeclarant: "2026-06-16" }
      } });
      assert.equal(hidden.rules["RULE-CIVIL-141"].scopedEffect.applies, "unknown");
    }
  });

  test(exe + " neither identity nor a missing assertion confers authority", () => {
    for (const [sender, claim, expected] of [
      ["A", true, "true"], ["A", no, "false"], ["A", undefined, "unknown"],
      ["X", undefined, "unknown"], ["X", false, "false"],
      ["X", { ...yes, kind: "unproven", burdenBearer: "opponent" }, "false"]
    ]) {
      const { rules } = run(sender, { cancellerIsDeclarant: claim });
      assert.equal(rules["RULE-CIVIL-111-1"].pleadingClosure, "true");
      assert.equal(rules["RULE-CIVIL-140"].pleadingClosure, expected);
      assert.equal(rules["RULE-CIVIL-141"].scopedEffect.applies, expected);
    }
    assert.equal(run("A", { cancellerIsAgent: true }).rules["RULE-CIVIL-140"].pleadingClosure, "false");
    const legacy = run("X", {}, { grounding: undefined });
    assert.equal(legacy.rules["RULE-CIVIL-141"].pleadingClosure, "true");
  });

  test(exe + " a successor or a disclosed agent may act through an independent route", () => {
    const successor = { cancellerIsDeclarant: false, cancellerIsSuccessor: true };
    assert.equal(run("X", successor).rules["RULE-CIVIL-141"].scopedEffect.applies, "true");
    const agent = { cancellerIsDeclarant: false, cancellerIsAgent: true };
    for (const [authority, disclosed, expected] of [
      [true, true, "true"], [true, false, "false"], [false, true, "false"], [undefined, true, "unknown"]
    ]) {
      const { rules } = run("X", { ...agent, cancellationDisclosedPrincipal: disclosed }, {
        slotInputs: { ...request.slotInputs, "CIVIL-SLOT-AGENCY-BASIS": yes,
          "CIVIL-SLOT-CANCELLATION-AUTHORITY": authority === undefined ? undefined : {
            kind: "assessment", value: authority, basis: "민법 제114조 제1항 및 제140조",
            reason: authority ? "이번 취소를 직접 위임했다." : "통지 수령만을 위임했다."
          } }
      });
      assert.equal(rules["RULE-CIVIL-114-1"].pleadingClosure, expected);
      assert.equal(rules["RULE-CIVIL-141"].scopedEffect.applies, expected);
      assert.deepEqual(rules["RULE-CIVIL-141"].scopedEffect.spec.persons, ["A", "B"]);
    }
  });
}
