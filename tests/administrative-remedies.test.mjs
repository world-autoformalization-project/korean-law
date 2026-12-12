import test from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const proof = (kind = "proved") => ({ kind, std: "highProbability" });
const ordinary = (asOf, events = {}, facts = {}, slots = {}) => ({
  timeline: { asOf, events: {
    dispositionDate: "2026-06-01", dispositionKnownDate: "2026-06-03",
    annulmentFilingDate: asOf, ...events
  }},
  facts: {
    annulmentSuit: true, annulmentFiled: true, dispositionObserved: true,
    noAnnulment: true, noWithdrawal: true, noOtherExpiry: true,
    administrativeAppealFiled: false, shortPeriodExtended: false, longPeriodExtended: false,
    ...facts
  },
  slotInputs: {
    "ADMIN-SLOT-15-NULLITY": proof("disproved"), "AL-SLOT-20-1-REVIEW": proof(),
    "AL-SLOT-20-2-CAUSE": proof("disproved"), ...slots
  }
});

function check(cases) {
  const input = cases.map(([request]) => JSON.stringify(request)).join("\n") + "\n";
  const lines = execFileSync(exe, [], {input, encoding:"utf8", maxBuffer:32*1024*1024}).trim().split(/\r?\n/);
  assert.equal(lines.length, cases.length);
  lines.forEach((line, i) => {
    const out = JSON.parse(line);
    assert.equal(out.error, undefined);
    for (const [id, value] of Object.entries(cases[i][1])) {
      for (const layer of ["epistemic","pleadingClosure"]) {
        assert.equal(out.rules["RULE-" + id][layer], String(value), `case ${i} ${id} ${layer}`);
      }
    }
  });
}

test("nullity, withdrawal and expiry are independent of the deadline and the filing", () => {
  const day = "2026-09-02";
  const ended = {annulmentEffectiveDate:day};
  check([
    [ordinary(day), {"ADMIN-15":true, "AL-20-2-FILED":false}],
    [ordinary(day, ended, {competentAnnulment:true}), {"ADMIN-15":false, "ADMIN-15-VOID":false}],
    [ordinary(day, ended, {competentAnnulment:false}), {"ADMIN-15":true}],
    [ordinary(day, ended), {"ADMIN-15":"unknown"}],
    [ordinary(day, {withdrawalEffectiveDate:"2026-09-03"}, {competentWithdrawal:true}), {"ADMIN-15":true}],
    [ordinary(day, {dispositionExpiryDate:day}), {"ADMIN-15":false}],
    [ordinary(day, {}, {}, {"ADMIN-SLOT-15-NULLITY":proof()}), {"ADMIN-15":false, "ADMIN-15-VOID":true}],
    [ordinary(day, {}, {}, {"ADMIN-SLOT-15-NULLITY":undefined}), {"ADMIN-15":"unknown"}],
    [ordinary(day, {}, {noWithdrawal:undefined}), {"ADMIN-15":"unknown"}]
  ]);
});

test("two independent clocks, anniversary, reviewed extension and actual filing", () => {
  const late = "2026-09-02";
  const annual = {dispositionKnownDate:"2027-05-23"};
  const cause = {"AL-SLOT-20-2-CAUSE":proof()};
  check([
    [ordinary("2026-09-01", {}, {annulmentSuit:false}), {"AL-20-1":false,"AL-20-2":false,"AL-20-2-FILED":false}],
    [ordinary("2026-09-01", {}, {dispositionObserved:false}), {"ADMIN-15-RECORD":false,"AL-20-1":false}],
    [ordinary("2026-09-01"), {"AL-20-1":true,"AL-20-2-FILED":true}],
    [ordinary(late), {"AL-20-1":false,"AL-20-2":true,"AL-20-3":true}],
    [ordinary(late, {annulmentFilingDate:"2026-09-01"}), {"AL-20-1":false,"AL-20-2-FILED":true}],
    [ordinary(late, {}, {shortPeriodExtended:undefined}), {"AL-20-1":"unknown"}],
    [ordinary("2026-08-31", {dispositionKnownDate:"2026-06-01", annulmentShortAdjustedEnd:"2026-08-31"},
      {shortPeriodExtended:true}), {"AL-20-1":true}],
    [ordinary("2027-06-01", annual), {"AL-20-2":true,"AL-20-2-FILED":true}],
    [ordinary("2027-06-02", annual), {"AL-20-2":false,"AL-20-2-FILED":false}],
    [ordinary("2027-06-02", annual, {}, cause), {"AL-20-2":true,"AL-20-2-FILED":true}],
    [ordinary("2027-06-02", {}, {}, cause), {"AL-20-1":false,"AL-20-2":true,"AL-20-2-FILED":false}],
    [ordinary("2027-06-02", annual, {}, {"AL-SLOT-20-2-CAUSE":undefined}), {"AL-20-2":"unknown"}]
  ]);
});

test("the appeal decision and service dates do different work", () => {
  const facts = {administrativeAppealFiled:true,administrativeAppealAvailable:false,incorrectAppealNotice:true};
  const events = {administrativeAppealDate:"2026-06-20",reviewDecisionDate:"2026-08-10",reviewServiceDate:"2026-08-18"};
  check([
    [ordinary("2026-11-16", events, facts), {"AL-20-1-APPEAL":true,"AL-20-1":true,"AL-20-2-FILED":true}],
    [ordinary("2026-11-17", events, facts), {"AL-20-1":false}],
    [ordinary("2026-11-16", events, {...facts,incorrectAppealNotice:false}), {"AL-20-1-APPEAL":false,"AL-20-1":false}],
    [ordinary("2026-11-16", {...events,reviewServiceDate:undefined}, facts), {"AL-20-1":"unknown","AL-20-2":true}],
    [ordinary("2027-08-11", events, facts), {"AL-20-2":false}],
    [ordinary("2026-06-19", events, facts), {"AL-20-1-APPEAL":false,"AL-20-2-FILED":true}],
    [ordinary("2026-11-16", {...events,reviewServiceDate:"2026-07-31"}, facts), {"AL-20-1":false}]
  ]);
});

test("a recorded appeal alone cannot renew expired clocks", () => {
  const facts = {administrativeAppealFiled:true,administrativeAppealAvailable:true};
  const events = {administrativeAppealDate:"2027-06-10",reviewDecisionDate:"2027-06-19",reviewServiceDate:"2027-06-20"};
  const late = (review) => ordinary("2027-06-24", events, facts, {"AL-SLOT-20-1-REVIEW":review});
  check([
    [late(proof("disproved")), {"AL-20-1-APPEAL":false,"AL-20-1":false,"AL-20-2":false,"AL-20-2-FILED":false}],
    [late(undefined), {"AL-20-1-APPEAL":"unknown","AL-20-1":"unknown","AL-20-2":"unknown","AL-20-2-FILED":"unknown"}]
  ]);
});
