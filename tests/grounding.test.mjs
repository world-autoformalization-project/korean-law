import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const assembly = { role: "assembly", kind: "party", id: "A" };
const motion = { role: "motion", kind: "action", id: "M1" };
const vote = (bindings, scope = "2026") => ({
  grounding: { profile: "assembly", scope, bindings },
  timeline: { asOf: "2026-06-01" },
  facts: { assemblyOrdinaryVote: true },
  rosters: { assemblyMembers: { openWorld: false, rows: [{ id: "member", included: true, class: "yes" }] } }
});
function run(cases) {
  const input = cases.map(row => JSON.stringify(row)).join("\n") + "\n";
  return execFileSync(kernel, [], { input, encoding: "utf8", maxBuffer: 32 * 1024 * 1024 })
    .trim().split(/\r?\n/).map(line => JSON.parse(line));
}

test("case keys are compiled through the actual statutory quorum and vote paths", () => {
  const [a, b, c, d] = run([vote([motion,assembly]), vote([assembly,motion]),
    vote([assembly,{...motion,id:"M2"}]), vote([assembly,motion],"2027")]);
  const passed = result => result.rules["RULE-KR-49-PASS"].conclusions[0];
  assert.deepEqual(passed(a), {op:"institution",args:["typed/v1",
    ["assembly_motion_passed","caseScope","scope","2026","assembly","party","A","motion","action","M1"]]});
  assert.deepEqual(passed(a),passed(b));
  assert.notDeepEqual(passed(a),passed(c));
  assert.notDeepEqual(passed(a),passed(d));
  for (const r of [a,b,c,d]) {
    assert.equal(r.rules["RULE-KR-49-PASS"].pleadingClosure,"true");
    assert.ok(r.judgments.some(j => j.key.args?.[1]?.[0] === "assembly_ordinary_quorum" &&
      j.pleadingClosure === "true" && j.paths.length > 0));
    assert.ok(!r.judgments.some(j => j.key.args?.[0] === "assembly_ordinary_quorum"));
  }
});

test("partial, ill-sorted, extra and duplicate roles fail before evaluation", () => {
  const rows = [[assembly], [assembly,{...motion,kind:"party"}], [assembly,motion,motion],
    [motion,assembly,{...motion,role:"extra"}], [assembly,{...motion,id:" "}]];
  const bad = run([...rows.map(x => vote(x)), vote([assembly,motion]," ")]);
  for (const r of bad) assert.ok(r.error);
});
