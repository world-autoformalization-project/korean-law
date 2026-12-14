import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const ext = process.platform === "win32" ? ".exe" : "";
const original = JSON.parse(readFileSync("tests/vectors/administrative_litigation_act.json", "utf8"))
  .find(x => x.vectorId === "AL_31_THIRD").request;
const yes = { kind: "proved", std: "highProbability" };

function record(third, facts = {}, timeline = {}, slots = {}) {
  const bindings = [
    ["disposition","action","old"],["part","scope","January"],["judicialAct","action","decision"],
    ["boundAgency","party","B"],["laterDisposition","action","new"],["priorApplication","action","P"],
    ["agency","party","A"],["applicant","party","C"],["thirdParty","party",third]
  ].map(([role,kind,id]) => ({ role,kind,id }));
  return {
    ...original,
    grounding: { profile: "administrativeJudgment", scope: "case", bindings },
    timeline: { ...original.timeline, ...timeline },
    slotInputs: { ...original.slotInputs, ...slots },
    facts: { ...original.facts, adminAgencyIsParty: true, ...facts }
  };
}

for (const [exe,args] of [["lean/.lake/build/bin/lexkernel" + ext,[]],["rust/target/debug/lexctl" + ext,["eval"]]]) {
  function query(input) {
    return JSON.parse(execFileSync(exe, args, {
      input: JSON.stringify(input) + "\n", encoding: "utf8", maxBuffer: 8e6
    }));
  }

  test(exe + " rejects simultaneous party and nonparty assertions in one case", () => {
    for (const input of [
      record("B"), record("B",{adminAgencyIsParty:yes,adminThirdParty:yes}),
      { ...record("B"), procedure: "openRecord" },
      record("B",{}, { disclosed: { adminThirdParty: original.timeline.asOf } })
    ]) {
      const out = query(input);
      assert.match(out.error, /conflicting party identities: adminAgencyIsParty, adminThirdParty/);
      assert.equal(out.rules, undefined);
    }
  });

  test(exe + " distinct persons, related agencies and unanswered questions remain independent", () => {
    const separate = query(record("D"));
    assert.equal(separate.error, undefined);
    assert.equal(separate.rules["RULE-AL-31-1"].epistemic, "true");
    assert.equal(separate.rules["RULE-AL-30-1"].epistemic, "true");
    const related = query(record("B", { adminAgencyIsParty: false }, {}, { "AL-SLOT-30-RELATED": {"kind":"assessment","value":true,"basis":"행정소송법 제30조","reason":"해당 기관이 이 사건에 기속되는 관계행정청에 해당한다고 가정한다."} }));
    assert.equal(related.error, undefined);
    assert.equal(related.rules["RULE-AL-30-1"].epistemic, "true");
    assert.equal(related.rules["RULE-AL-29-1"].epistemic, "true");
    for (const input of [
      record("B", { adminThirdParty: undefined }),
      record("B", {}, { disclosed: { adminThirdParty: "2027-01-01" } }),
      record("D", { adminThirdParty: undefined }),
      record("B", { adminThirdParty: { kind:"unproven", std:"highProbability", burdenBearer:"thirdParty" } })
    ]) {
      const out = query(input);
      assert.equal(out.error, undefined);
      for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
        assert.equal(out.rules["RULE-AL-29-1"][layer], "unknown");
        assert.equal(out.rules["RULE-AL-31-1"][layer], "unknown");
      }
    }
  });
}
