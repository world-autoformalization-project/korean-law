import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const base = JSON.parse(readFileSync("tests/vectors/civil_procedure_act.json"))[0].request;
const day = n => "2026-12-" + String(n).padStart(2, "0");
const proved = { kind: "proved", std: "highProbability" };
const disproved = { ...proved, kind: "disproved" };
const yes = { kind: "assessment", value: true, basis: "시험용 법률 판단", reason: "해당 요건에 포섭된다고 가정한다." };
const no = { ...yes, value: false, reason: "해당 요건에 포섭되지 않는다고 가정한다." };
const thirdParty = { civilNamedParty: false, civilWithoutArgument: false };
const successor = { "218-SUCCESSOR": yes, "218-HOLDER": no, "218-BENEFICIARY": no };

function requestCase({ facts, events, slots, grounding, procedure, recorded, disclosed, asOf } = {}) {
  const request = {
    grounding, procedure,
    timeline: { ...base.timeline, recorded, disclosed, asOf: asOf ?? day(22), events: {
      ...base.timeline.events, civilArgumentCloseDate: day(5), ...events
    } },
    facts: { ...base.facts, ...facts },
    slotInputs: { ...base.slotInputs, ...Object.fromEntries(
      Object.entries(slots ?? {}).map(([k, v]) => ["CIVPROC-" + k, v])) }
  };
  return JSON.parse(execFileSync(cli, ["eval"], {
    input: JSON.stringify(request) + "\n", maxBuffer: 4 * 1024 * 1024
  }));
}

function evaluate(input) {
  const out = requestCase(input);
  assert.equal(out.error, undefined);
  const row = id => out.rules["RULE-CIVPROC-" + id];
  const state = id => row(id).pleadingClosure;
  return { row, state, bound: state("216-BIND") };
}

test("the procedural cure period runs from removal of the obstacle for the same party", () => {
  const row = (asOf,abroad,slots = {},facts = {},events = {}) => evaluate({
    asOf,events:{civilPeremptoryLastDay:"2026-11-26",cureObstacleEndedDate:day(1),...events},
    facts:{civilPeremptoryMissed:true,curePartyAbroadAtRemoval:abroad,cureTwoWeeksExtended:false,
      cureThirtyExtended:false,...facts},slots:{"173-OBSTACLE":proved,"173-UNAVOIDABLE":yes,...slots}
  });
  for (const [asOf,abroad,expected] of [
    [day(15),undefined,"true"],[day(16),undefined,"unknown"],[day(16),false,"false"],
    [day(31),true,"true"],["2027-01-05",true,"false"],["2027-01-05",undefined,"false"]
  ]) {
    const d = row(asOf,abroad);
    assert.equal(d.state("173-1"),expected);
    assert.equal(d.state("173-2"),"true");
  }
  assert.equal(row(day(16),true,{"173-UNAVOIDABLE":no}).state("173-1"),"false");
  assert.equal(row(day(16),true,{"173-UNAVOIDABLE":undefined}).state("173-1"),"unknown");
  assert.equal(row(day(16),true,{"173-OBSTACLE":undefined}).state("173-1"),"unknown");
  assert.equal(row(day(16),true,{"173-OBSTACLE":disproved}).state("173-1"),"false");
  assert.equal(row(day(16),true,{},{civilPeremptoryMissed:false}).state("173-1"),"false");
  assert.equal(row(day(16),false,{},{cureTwoWeeksExtended:undefined}).state("173-1"),"unknown");
  assert.equal(row(day(16),true,{},{},{cureObstacleEndedDate:undefined}).state("173-1"),"unknown");
  assert.equal(row(day(16),true,{},{},{cureObstacleEndedDate:day(17)}).state("173-1"),"false");
  assert.equal(row(day(16),true,{},{},{civilPeremptoryLastDay:day(16)}).state("173-1"),"false");
  assert.equal(row(day(22),true).bound,"true");
  const boundary = date => row(day(22),false,{},{},{civilPeremptoryLastDay:"2025-02-25",cureObstacleEndedDate:date});
  assert.equal(boundary("2025-03-01").state("173-1-START"),"true");
  assert.equal(boundary("2025-02-28").row("173-1"),undefined);
});

test("timely proper appeal blocks finality even against a contrary summary", () => {
  const filed = (date, status) => evaluate({
    events: { civilAppealDate: day(date) }, slots: { "498-ADMISSIBLE": status }
  });
  assert.equal(filed(21, yes).bound, "false");
  assert.equal(filed(21, undefined).bound, "unknown");
  assert.equal(filed(21, no).bound, "true");
  assert.equal(filed(22, yes).bound, "true");
  assert.equal(filed(23, yes).bound, "true");
  assert.equal(evaluate({ facts: { civilNoTimelyAppeal: undefined },
    events: { civilAppealDate: day(23) } }).bound, "unknown");
  assert.equal(evaluate({ facts: { civilOtherFinalityRequirements: undefined } }).bound, "unknown");
  assert.equal(evaluate({ slots: { "216-OPERATIVE": no } }).bound, "false");
  assert.equal(evaluate({ slots: { "216-IDENTITY": no } }).bound, "false");
});

test("legal scope and admissibility stay open at all layers without a reasoned assessment", () => {
  for (const slot of ["173-UNAVOIDABLE","216-OPERATIVE","216-IDENTITY","218-SUCCESSOR",
    "218-HOLDER","218-BENEFICIARY","498-ADMISSIBLE"]) {
    for (const bad of [proved,{...proved,std:"primaFacie"},{...yes,reason:" "}]) {
      assert.ok(requestCase({slots:{[slot]:bad}}).error,slot);
    }
  }
  const open = [
    evaluate({slots:{"216-IDENTITY":"undecided"}}),
    evaluate({slots:{"216-OPERATIVE":undefined}}),
    evaluate({events:{civilAppealDate:day(20)}}),
    evaluate({events:{civilAppealDate:day(20)},slots:{"498-ADMISSIBLE":no},
      disclosed:{"CIVPROC-498-ADMISSIBLE":day(23)}}),
    evaluate({facts:thirdParty,events:{civilSuccessionDate:day(8)},
      slots:{...successor,"218-SUCCESSOR":undefined}})
  ];
  for (const q of open) for (const layer of ["epistemic","adjudicative","pleadingClosure"])
    assert.equal(q.row("216-BIND")[layer],"unknown");
  assert.equal(evaluate({slots:{"216-ORDER-TEXT":disproved}}).bound,"false");
  assert.equal(evaluate({slots:{"216-ORDER-TEXT":undefined}}).bound,"unknown");
  for (const [legal,proof] of [["218-HOLDER","218-POSSESSION"],["218-BENEFICIARY","218-LITIGANT"]]) {
    const bound = (record,answer) => evaluate({facts:thirdParty,
      slots:{...successor,"218-SUCCESSOR":no,[proof]:record,[legal]:answer}}).bound;
    assert.equal(bound(proved,yes),"true");
    assert.equal(bound(disproved,yes),"false");
    assert.equal(bound(proved,undefined),"unknown");
    assert.equal(bound(undefined,yes),"unknown");
  }
});

test("only the adjudicated set-off amount is covered and does not pass through the order route", () => {
  const query = (n, decided = true) => evaluate({ facts: {
    civilSetOffIssue: true, civilSetOffDecided: decided, civilSetOffOpposedWon: 50, civilSetOffQueryWon: n
  } });
  for (const n of [49, 50, 51]) {
    const r = query(n);
    assert.equal(r.state("216-1"), "false");
    assert.equal(r.bound, n <= 50 ? "true" : "false");
    assert.equal(r.row("216-2").computedValues.civilSetOffCoveredWon.value, Math.min(n, 50));
  }
  assert.equal(query(50, false).bound, "false");
  assert.equal(query(0).bound, "false");
  assert.equal(query(undefined).bound, "unknown");
});

test("a successor is tested against argument close or pronouncement, including same-day evidence", () => {
  const check = (n, facts) => evaluate({ facts: { ...thirdParty, ...facts },
    events: { civilSuccessionDate: day(n) }, slots: successor }).bound;
  assert.equal(check(4), "false");
  assert.equal(check(5), "unknown");
  assert.equal(check(5, { civilLaterSameDay: true }), "true");
  assert.equal(check(5, { civilLaterSameDay: false }), "false");
  assert.equal(check(6), "true");
  assert.equal(check(6, { civilWithoutArgument: true }), "false");
  assert.equal(check(8, { civilWithoutArgument: true }), "true");
  assert.equal(check(23), "false");
});

test("silence cannot invent succession, displace a known earlier date, or survive contrary proof", () => {
  const facts = { ...thirdParty, civilSuccessionOccurred: true, civilSuccessionNotStated: true };
  const check = (extra, events, procedure) => evaluate({
    facts: { ...facts, ...extra }, events, slots: successor, procedure
  });
  const presumed = check();
  assert.equal(presumed.row("218-2").epistemic, "unknown");
  assert.equal(presumed.state("218-2"), "true");
  assert.equal(presumed.bound, "true");
  assert.equal(check({}, {}, "openRecord").bound, "unknown");
  assert.equal(check({ civilEarlierSuccessionEstablished: true }).bound, "false");
  assert.equal(check({ civilSuccessionOccurred: false }).bound, "false");
  assert.equal(check({}, { civilSuccessionDate: day(4) }).bound, "false");
  assert.equal(check({}, { civilSuccessionStatementDate: day(4) }).state("218-2"), "false");
  assert.equal(check({}, { civilSuccessionStatementDate: day(5) }).state("218-2"), "unknown");
  assert.equal(check({ civilStatementLaterSameDay: true },
    { civilSuccessionStatementDate: day(5) }).state("218-2"), "true");
  assert.equal(check({}, { civilSuccessionStatementDate: day(24) }).state("218-2"), "false");
});

test("the three provisional paths never establish final judgment binding", () => {
  const facts = { ...thirdParty, civilProvisionalEnforcement: true,
    civilSuccessionOccurred: true, civilSuccessionNotStated: true };
  for (const slot of ["218-HOLDER", "218-BENEFICIARY", "218-SUCCESSOR"]) {
    const slots = { ...successor, "218-SUCCESSOR": no, "218-POSSESSION":proved, "218-LITIGANT":proved, [slot]: yes };
    const interim = evaluate({ facts, slots, asOf: day(21) });
    assert.equal(interim.state("218-4"), "true");
    assert.equal(interim.state("218-4-2-APPLIED"), slot === "218-SUCCESSOR" ? "true" : "false");
    assert.equal(interim.bound, "false");
    assert.equal(evaluate({ facts, slots }).bound, "true");
  }
});

test("the binding result preserves the decision, disputed right, affected person and case", () => {
  const grounding = { profile: "civilJudgment", scope: "later", bindings: [
    { role: "decision", kind: "action", id: "J" },
    { role: "claim", kind: "right", id: "loan" },
    { role: "affected", kind: "party", id: "A" }
  ] };
  const key = g => evaluate({ grounding: g }).row("216-BIND").conclusions[0];
  const original = key(grounding);
  assert.deepEqual(original.args[1], ["civil_res_judicata", "caseScope", "scope", "later",
    "decision", "action", "J", "claim", "right", "loan", "affected", "party", "A"]);
  for (const b of grounding.bindings) {
    const bindings = grounding.bindings.map(x => x === b ? { ...x, id: "other" } : x);
    assert.notDeepEqual(key({ ...grounding, bindings }), original);
  }
});
