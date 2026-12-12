import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const ids = ["RULE-KR-49-QUORUM", "RULE-KR-49-PASS", "RULE-KR-49-TIE"];
const vote = (classes, options = {}) => ({
  timeline: { asOf: "2026-06-01" },
  facts: { assemblyOrdinaryVote: true },
  rosters: { assemblyMembers: {
    openWorld: false,
    rows: classes.map((k, i) => ({ id: "member" + i, included: true, class: k }))
  } },
  ...options
});
function run(requests, fixture = false) {
  const input = requests.map(req => JSON.stringify(fixture ? { ...req, ruleIds: ids } : req)).join("\n") + "\n";
  return execFileSync(kernel, fixture ? ["--fixture"] : [], {
    input, encoding: "utf8", maxBuffer: 32 * 1024 * 1024
  }).trim().split(/\r?\n/).map(line => JSON.parse(line));
}
function check(result, expected, label) {
  assert.equal(result.error, undefined);
  for (const layer of ["epistemic", "adjudicative", "pleadingClosure"]) {
    assert.deepEqual(ids.map(id => result.rules[id][layer]), expected.map(String), label);
  }
}

test("all 126 distributions of up to five members match the two statutory denominators", () => {
  const cases = [];
  for (let enrolled = 0; enrolled <= 5; enrolled++)
    for (let present = 0; present <= enrolled; present++)
      for (let yes = 0; yes <= present; yes++)
        for (let no = 0; no <= present - yes; no++) {
          const classes = Array(yes).fill("yes").concat(Array(no).fill("no"),
            Array(present - yes - no).fill("abstain"), Array(enrolled - present).fill("absent"));
          const quorum = present >= Math.floor(enrolled / 2) + 1;
          cases.push({ classes, expected: [quorum, quorum && yes >= Math.floor(present / 2) + 1,
            quorum && yes === no] });
        }
  assert.equal(cases.length, 126);
  const results = run(cases.map(c => vote(c.classes)), true);
  assert.equal(results.length, cases.length);
  results.forEach((r, i) => check(r, cases[i].expected, cases[i].classes.join(",")));
});

test("unknown membership, nonmembership, absence and an open roster have distinct effects", () => {
  const possible = vote(["yes", "absent"]);
  delete possible.rosters.assemblyMembers.rows[1].included;
  const excluded = vote(["yes", "absent"]);
  excluded.rosters.assemblyMembers.rows[1].included = false;
  const robust = vote(["yes", "yes", "no"]);
  robust.rosters.assemblyMembers.rows[2].included = null;
  const swing = vote(["yes", "no"]);
  swing.rosters.assemblyMembers.rows[1].included = null;
  const open = vote(["yes", "yes"]);
  delete open.rosters.assemblyMembers.openWorld;
  const unknown = ["unknown", "unknown", "unknown"];
  const requests = [possible, excluded, robust, swing, open, vote([], { rosters: {} }), vote(["yes", "absent"])];
  const expected = [
    ["unknown", "unknown", false], [true, true, false], [true, true, false],
    [true, "unknown", "unknown"], unknown, unknown, [false, false, false]
  ];
  run(requests).forEach((r, i) => check(r, expected[i], "case " + i));
});

test("the ordinary rule requires an affirmative scope finding and a well-formed roster", () => {
  const duplicate = vote(["yes", "no"]);
  duplicate.rosters.assemblyMembers.rows[1].id = "member0";
  const [special, missing, invalid, repeated, before, first] = run([
    vote(["yes"], { facts: { assemblyOrdinaryVote: false } }),
    vote(["yes"], { facts: {} }), vote(["maybe"]), duplicate,
    vote([], { timeline: { asOf: "1988-02-24" }, rosters: {} }),
    vote(["yes"], { timeline: { asOf: "1988-02-25" } })
  ]);
  check(special, [false, false, false]);
  check(missing, ["unknown", "unknown", false]);
  assert.match(invalid.error, /invalid member class/);
  assert.match(repeated.error, /duplicate/);
  assert.equal(before.error, undefined);
  for (const id of ids) assert.equal(before.rules[id], undefined);
  check(first, [true, true, false]);
});

test("one membership can affect both majorities in opposite directions", () => {
  const inputs = [null, false, true].map(included => {
    const q = vote(["yes","absent","no"]);
    q.rosters.assemblyMembers.rows[2].included = included;
    return q;
  });
  const [partial, vacant, seated] = run(inputs);
  check(partial, ["unknown","unknown","unknown"]);
  check(vacant, [false,false,false]);
  check(seated, [true,false,true]);
});

test("bounded membership analysis preserves the ordinary answer and detects correlations", () => {
  const rosterAnalysis = {roster:"assemblyMembers", rule:ids[1]};
  const request = (classes, n = 1) => {
    const c = vote(classes, {rosterAnalysis});
    for (const row of c.rosters.assemblyMembers.rows.slice(-n)) row.included = null;
    return c;
  };
  const open = request(["yes"]);
  open.rosters.assemblyMembers.openWorld = true;
  const partial = request(["yes","absent","no"]);
  const [out, mixed, invalid, large] = run([partial,request(["yes","no"]),open,request(Array(9).fill("yes"),9)]);
  assert.equal(out.rules[ids[1]].epistemic,"unknown");
  assert.equal(out.rosterAnalysis.assignments,2);
  for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
    assert.equal(out.rosterAnalysis[layer].consensus,"false");
    assert.deepEqual(out.rosterAnalysis[layer].counts,{true:0,false:2,unknown:0});
    assert.equal(mixed.rosterAnalysis[layer].consensus,"mixed");
    assert.deepEqual(mixed.rosterAnalysis[layer].witnesses,{true:{member1:false},false:{member1:true}});
  }
  assert.ok(invalid.error && large.error);
  const ctrl = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
  const cli = JSON.parse(execFileSync(ctrl, ["eval"],{input:JSON.stringify(partial)+"\n",encoding:"utf8"}));
  assert.deepEqual(cli.rosterAnalysis,out.rosterAnalysis);
});
