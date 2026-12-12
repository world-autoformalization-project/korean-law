import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const {request} = JSON.parse(readFileSync("tests/vectors/civil_code.json"))
  .find(v => v.vectorId === "CIVIL_THIRD_PARTY_FRAUD");
const yes = {kind:"proved",std:"highProbability"};
const no = {kind:"disproved",std:"highProbability"};
function evaluate({facts,slots,events,asOf} = {}) {
  const input = JSON.stringify({
    timeline:{asOf:asOf ?? request.timeline.asOf,events:{...request.timeline.events,...events}},
    facts:{...request.facts,...facts},
    slotInputs:{...request.slotInputs,...slots}
  }) + "\n";
  const out = JSON.parse(execFileSync(cli,["eval"],{input,encoding:"utf8"}));
  assert.equal(out.error,undefined);
  return id => out.rules["RULE-CIVIL-" + id];
}

test("third-party fraud needs knowledge or knowability and cannot borrow a third party's good faith", () => {
  for (const [knew,could,expected] of [[true,no,"true"],[false,no,"false"],[false,undefined,"unknown"]]) {
    const r = evaluate({facts:{counterpartyKnewInducement:knew},slots:{"CIVIL-SLOT-COULD-KNOW":could}});
    for (const id of ["110-2","110-1","140","142","141","110-3"]) {
      assert.equal(r(id).pleadingClosure,expected,id);
    }
  }
  const direct = evaluate({facts:{thirdPartyInduced:false},slots:{
    "CIVIL-SLOT-FRAUD":no,"CIVIL-SLOT-DURESS":yes,"CIVIL-SLOT-COULD-KNOW":no}});
  assert.equal(direct("110-2").pleadingClosure,"true");
  assert.equal(direct("141").validity,"LexKernel.LegalValidity.void");
  assert.equal(direct("110-3").effect.kind,"immunity");
});

test("mistake requires materiality and distinguishes a missing defence from failure of proof", () => {
  for (const [gross,expected] of [[yes,"false"],[no,"true"],[undefined,"unknown"],
    [{kind:"unproven",std:"highProbability",burdenBearer:"canceller"},"true"]]) {
    const r = evaluate({slots:{"CIVIL-SLOT-FRAUD":no,"CIVIL-SLOT-DURESS":no,
      "CIVIL-SLOT-MATERIAL-MISTAKE":yes,"CIVIL-SLOT-GROSS-NEGLIGENCE":gross,
      "CIVIL-SLOT-MISTAKE-GOOD-FAITH":yes}});
    assert.equal(r("109-1").pleadingClosure,expected);
    assert.equal(r("141").pleadingClosure,expected);
    assert.equal(r("109-2").pleadingClosure,expected);
    assert.equal(r("110-3").pleadingClosure,"false");
    if (gross?.kind === "unproven") assert.equal(r("109-1").epistemic,"unknown");
  }
});

test("lack of third-party protection cannot undo cancellation or imply opposability", () => {
  for (const [slot,value,expected] of [["THIRD-PARTY",no,"false"],
    ["INDUCEMENT-GOOD-FAITH",no,"false"],["INDUCEMENT-GOOD-FAITH",undefined,"unknown"]]) {
    const r = evaluate({slots:{["CIVIL-SLOT-"+slot]:value}});
    assert.equal(r("110-3").pleadingClosure,expected);
    assert.equal(r("110-3").effect,null);
    assert.equal(r("141").validity,"LexKernel.LegalValidity.void");
  }
  const both = evaluate({slots:{"CIVIL-SLOT-MATERIAL-MISTAKE":yes,
    "CIVIL-SLOT-GROSS-NEGLIGENCE":no,"CIVIL-SLOT-MISTAKE-GOOD-FAITH":no}});
  assert.equal(both("109-2").pleadingClosure,"false");
  assert.equal(both("110-3").effect.actor,"thirdParty");
});

test("directed notice, chronology and the continued power are independent prerequisites", () => {
  for (const [args,expected] of [
    [{asOf:"2026-06-14"},"false"],[{events:{cancellationReceiptDate:"2026-03-31"}},"false"],
    [{events:{cancellationReceiptDate:undefined}},"unknown"],[{events:{civilActDate:undefined}},"unknown"],
    [{facts:{cancellationDirectedToCounterparty:false}},"false"],
    [{facts:{civilCounterpartyDetermined:false}},"false"],
    [{facts:{cancellationPowerPreserved:undefined}},"unknown"],
    [{facts:{cancellationPowerPreserved:false}},"false"],
    [{facts:{cancellerIsDeclarant:false}},"false"],
    [{facts:{cancellerIsDeclarant:false,cancellerIsSuccessor:true}},"true"]
  ]) {
    const r = evaluate(args);
    assert.equal(r("141").pleadingClosure,expected,JSON.stringify(args));
    assert.equal(r("110-3").pleadingClosure,expected);
  }
  assert.equal(evaluate({events:{civilActDate:"2026-03-16"}})("140"),undefined);
});

test("Art. 114(1) attributes the notice only if agency, authority and disclosure are established", () => {
  for (const [authority,disclosed,expected] of [[yes,true,"true"],[yes,false,"false"],
    [undefined,true,"unknown"],[no,true,"false"]]) {
    const r = evaluate({facts:{cancellerIsDeclarant:false,cancellerIsAgent:true,
      cancellationDisclosedPrincipal:disclosed},slots:{"CIVIL-SLOT-CANCELLATION-AUTHORITY":authority}});
    assert.equal(r("111-1").pleadingClosure,"true");
    assert.equal(r("114-1").pleadingClosure,expected);
    assert.equal(r("141").pleadingClosure,expected);
    if (!disclosed) assert.equal(r("140").effect.kind,"power");
  }
});

test("known inducement clears Art. 110(2) even if the perpetrator's identity is uncertain", () => {
  for (const thirdPartyInduced of [true,false,undefined,
    {kind:"unproven",std:"highProbability",burdenBearer:"canceller"}]) {
    const r = evaluate({facts:{thirdPartyInduced,counterpartyKnewInducement:true},
      slots:{"CIVIL-SLOT-COULD-KNOW":undefined}});
    for (const id of ["110-2","110-1","141"]) {
      assert.equal(r(id).epistemic,"true",id);
      assert.equal(r(id).pleadingClosure,"true",id);
    }
  }
  const noKnowledge = evaluate({facts:{thirdPartyInduced:undefined},
    slots:{"CIVIL-SLOT-COULD-KNOW":no}});
  assert.equal(noKnowledge("141").pleadingClosure,"unknown");
});

test("Art. 141 preserves the original actor's limited restitution independently of retroactive voidness", () => {
  for (const [limited,received,retained,expected] of [[true,true,yes,"true"],[true,true,no,"false"],
    [true,true,undefined,"unknown"],[true,false,yes,"false"],[false,true,yes,"false"]]) {
    const r = evaluate({facts:{declarantHadLimitedCapacity:limited,declarantReceivedBenefit:received,
      cancellerIsDeclarant:false,cancellerIsAgent:true,cancellationDisclosedPrincipal:true},
      slots:{"CIVIL-SLOT-CANCELLATION-AUTHORITY":yes,"CIVIL-SLOT-RETAINED-BENEFIT":retained}});
    assert.equal(r("141").validity,"LexKernel.LegalValidity.void");
    const duty = r("141-RESTITUTION");
    assert.equal(duty.pleadingClosure,expected);
    assert.deepEqual(duty.computedValues,{});
    if (expected === "true") {
      assert.equal(duty.effect.actor,"declarant");
      assert.equal(duty.effect.action,"restore_only_retained_benefit");
    } else assert.equal(duty.effect,null);
  }
  const noCancellation = evaluate({facts:{declarantHadLimitedCapacity:true,declarantReceivedBenefit:true,
    cancellationDirectedToCounterparty:false},slots:{"CIVIL-SLOT-RETAINED-BENEFIT":yes}});
  assert.equal(noCancellation("141-RESTITUTION").pleadingClosure,"false");
});
