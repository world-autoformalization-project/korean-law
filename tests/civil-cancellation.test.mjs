import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const {request} = JSON.parse(readFileSync("tests/vectors/civil_code.json"))
  .find(v => v.vectorId === "CIVIL_THIRD_PARTY_FRAUD");
const yes = {kind:"proved",std:"highProbability"};
const no = {kind:"disproved",std:"highProbability"};
const grant = "CIVIL-SLOT-AGENCY-BASIS";
const scope = "CIVIL-SLOT-CANCELLATION-AUTHORITY";
const authoritySlots = value => ({
  [grant]:yes,
  [scope]: value === undefined ? undefined : {
    kind:"assessment",value,basis:"민법 제114조 제1항 및 제140조",
    reason:value ? "취소까지 명시적으로 맡긴 범위에 든다." : "대금 수령만 맡겨 취소까지 포함되지 않는다."
  }
});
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
    const r = evaluate({facts:{counterpartyKnewInducement:knew},slots:{"CIVIL-SLOT-COULD-KNOW-FACTS":could}});
    for (const id of ["110-2","110-1","140","142","141","110-3"]) {
      assert.equal(r(id).pleadingClosure,expected,id);
    }
  }
  const direct = evaluate({facts:{thirdPartyInduced:false},slots:{
    "CIVIL-SLOT-FRAUD-FACTS":no,"CIVIL-SLOT-DURESS-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-110-1",reason:"이 사례에서 다음 평가를 채택함. 강박에 의한 의사표시"},
    "CIVIL-SLOT-DURESS-FACTS":yes,"CIVIL-SLOT-COULD-KNOW-FACTS":no}});
  assert.equal(direct("110-2").pleadingClosure,"true");
  assert.equal(direct("141").validity,"LexKernel.LegalValidity.void");
  assert.equal(direct("110-3").effect.kind,"immunity");
});

test("mistake requires materiality and distinguishes a missing defence from failure of proof", () => {
  for (const [gross,expected] of [[yes,"false"],[no,"true"],[undefined,"unknown"],
    [{kind:"unproven",std:"highProbability",burdenBearer:"canceller"},"true"]]) {
    const r = evaluate({slots:{"CIVIL-SLOT-FRAUD-FACTS":no,"CIVIL-SLOT-DURESS-FACTS":no,
      "CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-109-1",reason:"이 사례에서 다음 평가를 채택함. 법률행위 내용의 중요부분에 관한 착오"},
    "CIVIL-SLOT-MATERIAL-MISTAKE-FACTS":yes,"CIVIL-SLOT-GROSS-NEGLIGENCE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-109-1",reason:"이 사례에서 다음 평가를 채택함. 표의자의 중대한 과실로 인한 착오"},
    "CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS":gross,
      "CIVIL-SLOT-MISTAKE-GOOD-FAITH":yes}});
    assert.equal(r("109-1").pleadingClosure,expected);
    assert.equal(r("141").pleadingClosure,expected);
    assert.equal(r("109-2").pleadingClosure,expected);
    assert.equal(r("110-3").pleadingClosure,"false");
    if (gross?.kind === "unproven") assert.equal(r("109-1").epistemic,"unknown");
  }
});

test("lack of third-party protection cannot undo cancellation or imply opposability", () => {
  const outside = {kind:"assessment",value:false,basis:"민법 제110조 제3항",
    reason:"단순한 계약 중개만으로 이 거래의 제삼자에 해당하지 않는다."};
  for (const [slot,value,expected] of [["THIRD-PARTY",outside,"false"],["THIRD-PARTY",undefined,"unknown"],
    ["THIRD-PARTY-FACTS",no,"false"],["THIRD-PARTY-FACTS",undefined,"unknown"],
    ["INDUCEMENT-GOOD-FAITH",no,"false"],["INDUCEMENT-GOOD-FAITH",undefined,"unknown"]]) {
    const r = evaluate({slots:{["CIVIL-SLOT-"+slot]:value}});
    assert.equal(r("110-3").pleadingClosure,expected);
    assert.equal(r("110-3").effect,null);
    assert.equal(r("141").validity,"LexKernel.LegalValidity.void");
  }
  const both = evaluate({slots:{"CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-109-1",reason:"이 사례에서 다음 평가를 채택함. 법률행위 내용의 중요부분에 관한 착오"},
    "CIVIL-SLOT-MATERIAL-MISTAKE-FACTS":yes,
    "CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS":no,"CIVIL-SLOT-MISTAKE-GOOD-FAITH":no}});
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
  for (const [authority,disclosed,expected] of [[true,true,"true"],[true,false,"false"],
    [undefined,true,"unknown"],[false,true,"false"]]) {
    const r = evaluate({facts:{cancellerIsDeclarant:false,cancellerIsAgent:true,
      cancellationDisclosedPrincipal:disclosed},slots:authoritySlots(authority)});
    assert.equal(r("111-1").pleadingClosure,"true");
    assert.equal(r("114-1").pleadingClosure,expected);
    assert.equal(r("141").pleadingClosure,expected);
    if (!disclosed) assert.equal(r("140").effect.kind,"power");
  }
});

test("a proof cannot answer a legal question, even in a branch the applicant does not use", () => {
  for (const key of [scope,"CIVIL-SLOT-THIRD-PARTY","CIVIL-SLOT-LOSS-CONDUCT"]) {
    const input = JSON.stringify({...request,slotInputs:{...request.slotInputs,[key]:yes}})+"\n";
    const out = JSON.parse(execFileSync(cli,["eval"],{input,encoding:"utf8"}));
    assert.match(out.error,/wrong slot input kind/);
    assert.equal(out.rules,undefined);
  }
});

test("a legal assessment cannot prove the facts on which the agent relies", () => {
  const facts = {cancellerIsDeclarant:false,cancellerIsAgent:true,cancellationDisclosedPrincipal:true};
  const failed = {kind:"unproven",std:"highProbability",burdenBearer:"canceller"};
  for (const [basis,expected] of [[undefined,"unknown"],[no,"false"],[failed,"false"]]) {
    const r = evaluate({facts,slots:{...authoritySlots(true),[grant]:basis}});
    for (const id of ["114-1","140","142","141"]) assert.equal(r(id).pleadingClosure,expected,id);
    if (basis === failed) assert.equal(r("140").epistemic,"unknown");
  }
});

test("known inducement clears Art. 110(2) even if the perpetrator's identity is uncertain", () => {
  for (const thirdPartyInduced of [true,false,undefined,
    {kind:"unproven",std:"highProbability",burdenBearer:"canceller"}]) {
    const r = evaluate({facts:{thirdPartyInduced,counterpartyKnewInducement:true},
      slots:{"CIVIL-SLOT-COULD-KNOW-FACTS":undefined}});
    for (const id of ["110-2","110-1","141"]) {
      assert.equal(r(id).epistemic,"true",id);
      assert.equal(r(id).pleadingClosure,"true",id);
    }
  }
  const noKnowledge = evaluate({facts:{thirdPartyInduced:undefined},
    slots:{"CIVIL-SLOT-COULD-KNOW-FACTS":no}});
  assert.equal(noKnowledge("141").pleadingClosure,"unknown");
});

test("Art. 141 preserves the original actor's limited restitution independently of retroactive voidness", () => {
  for (const [limited,received,retained,expected] of [[true,true,yes,"true"],[true,true,no,"false"],
    [true,true,undefined,"unknown"],[true,false,yes,"false"],[false,true,yes,"false"]]) {
    const r = evaluate({facts:{declarantHadLimitedCapacity:limited,declarantReceivedBenefit:received,
      cancellerIsDeclarant:false,cancellerIsAgent:true,cancellationDisclosedPrincipal:true},
      slots:{...authoritySlots(true),"CIVIL-SLOT-RETAINED-BENEFIT-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-141-RESTITUTION",reason:"이 사례에서 다음 평가를 채택함. 해당 법률행위로 받은 이익의 전부 또는 일부가 현존함"},
    "CIVIL-SLOT-RETAINED-BENEFIT-FACTS":retained}});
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
    cancellationDirectedToCounterparty:false},slots:{"CIVIL-SLOT-RETAINED-BENEFIT-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-141-RESTITUTION",reason:"이 사례에서 다음 평가를 채택함. 해당 법률행위로 받은 이익의 전부 또는 일부가 현존함"},
    "CIVIL-SLOT-RETAINED-BENEFIT-FACTS":yes}});
  assert.equal(noCancellation("141-RESTITUTION").pleadingClosure,"false");
});

const minor = JSON.parse(readFileSync("tests/vectors/civil_code.json"))
  .find(v => v.vectorId === "CIVIL_MINOR_CANCELLATION").request;
function cancellation({facts, slots, timeline, procedure} = {}) {
  const input = JSON.stringify({
    procedure, timeline:{...minor.timeline,...timeline}, facts:{...minor.facts,...facts},
    slotInputs:{...minor.slotInputs,...slots},
    effectQuery:{legalDate:"2026-04-01",person:"declarant",objectId:"civilAct",jurisdiction:"KR"}
  })+"\n";
  const out = JSON.parse(execFileSync(cli,["eval"],{input,encoding:"utf8"}));
  assert.equal(out.error,undefined);
  const path = id => out.judgments.flatMap(j => j.paths).find(p => p.rule === "RULE-CIVIL-"+id);
  const rule = id => out.rules["RULE-CIVIL-"+id];
  const status = id => rule(id).pleadingClosure;
  return {path,rule,status};
}

test("a minor's ground reaches the common power, receipt, and inter partes retroactive effect", () => {
  const {path,rule,status} = cancellation();
  for (const id of ["5-2","140","142-MINOR","142","141"]) assert.equal(status(id),"true",id);
  for (const id of ["142-MISTAKE","142-INDUCEMENT","109-2","110-3"]) assert.equal(status(id),"false",id);
  assert.equal(rule("140").effect.action,"cancel_civil_act");
  assert.equal(rule("141").scopedEffect.applies,"true");
  const act = path("142-MINOR");
  assert.equal(act.applicableContext.exerciseAt,"2026-06-15");
  const ground = act.premises.find(p => p.producer === "RULE-CIVIL-5-2");
  assert.deepEqual(ground.key.args,["typed/v1",["rescission_ground","civilAct","action",
    "civilAct","cause","scope","MINOR","source","scope","CIVIL-ART-5-2"]]);
  const missingAge = cancellation({facts:{completedCivilAgeAtAct:undefined}});
  for (const id of ["5-2","140","142-MINOR","142","141"]) assert.equal(missingAge.status(id),"unknown",id);
  assert.equal(missingAge.rule("141").scopedEffect.applies,"unknown");
});

test("Arts. 6 and 17 remove only the capacity route and cannot manufacture third party protection", () => {
  for (const override of [{facts:{dispositionPermissionAtAct:true},slots:{"CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-6",reason:"이 사례에서 다음 평가를 채택함. 미성년자의 해당 처분이 법정대리인이 정한 허락 범위에 속함"},
    "CIVIL-SLOT-DISPOSITION-SCOPE-FACTS":yes}},
    {slots:{"CIVIL-SLOT-CAPACITY-TRICK-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-17-1",reason:"이 사례에서 다음 평가를 채택함. 속임수로 행위능력이 있다고 믿게 함"},
    "CIVIL-SLOT-CAPACITY-TRICK-FACTS":yes}},{slots:{"CIVIL-SLOT-CONSENT-TRICK-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-17-2",reason:"이 사례에서 다음 평가를 채택함. 속임수로 법정대리인의 동의가 있다고 믿게 함"},
    "CIVIL-SLOT-CONSENT-TRICK-FACTS":yes}}]) {
    const blocked = cancellation(override);
    for (const id of ["5-2","140","142-MINOR","142","141"]) assert.equal(blocked.status(id),"false",id);
    const other = cancellation({...override,slots:{...override.slots,
      "CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-109-1",reason:"이 사례에서 다음 평가를 채택함. 법률행위 내용의 중요부분에 관한 착오"},
    "CIVIL-SLOT-MATERIAL-MISTAKE-FACTS":yes,"CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS":no}});
    assert.equal(other.status("142-MINOR"),"false");
    for (const id of ["142-MISTAKE","109-2","141"]) assert.equal(other.status(id),"true",id);
    assert.equal(other.status("110-3"),"false");
  }
});

test("a later ground cannot borrow a minor's completed exercise for a different immunity", () => {
  for (const [cause,slot,article,immunity] of [
    ["MISTAKE","CIVIL-SLOT-MATERIAL-MISTAKE-FACTS","109-1","109-2"],
    ["INDUCEMENT","CIVIL-SLOT-FRAUD-FACTS","110-1","110-3"]
  ]) {
    const {status} = cancellation({facts:{thirdPartyInduced:false},
      slots:{[slot]:yes,[slot.replace(/-FACTS$/,"-ASSESSMENT")]:{kind:"assessment",value:true,basis:"민법 제109조 또는 제110조",reason:"위 원인에서 취소 사유가 성립한다고 가정함"},"CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS":no},timeline:{evidenceFrom:{[slot]:"2026-06-16"}}});
    assert.equal(status(article),"true");
    for (const id of ["142-MINOR","142","141"]) assert.equal(status(id),"true",id);
    assert.equal(status("142-"+cause),"unknown");
    assert.equal(status(immunity),"unknown");
  }
});

test("authority, agency, attribution and address must hold at receipt, even in a later record", () => {
  const agency = {facts:{cancellerIsDeclarant:false,cancellerIsAgent:true,cancellationDisclosedPrincipal:true},
    slots:authoritySlots(true)};
  for (const key of ["cancellationPowerPreserved",grant,scope,
    "cancellationDisclosedPrincipal","cancellationDirectedToCounterparty","civilCounterpartyDetermined"]) {
    const late = cancellation({...agency,timeline:{evidenceFrom:{[key]:"2026-06-16"}}});
    for (const id of ["140","114-1"]) assert.equal(late.status(id),"true",key);
    for (const id of ["142-MINOR","142","141"]) assert.equal(late.status(id),"unknown",key);
    assert.equal(late.rule("141").scopedEffect.applies,"unknown");
    const provedLater = cancellation({...agency,timeline:{disclosed:{[key]:"2026-06-16"}}});
    assert.equal(provedLater.status("141"),"true",key);
  }
  const noAgency = cancellation({...agency,slots:authoritySlots(false)});
  assert.equal(noAgency.status("142-MINOR"),"false");
});

test("a proved minor path supplies limited capacity but not benefit or retention", () => {
  const id = "141-RESTITUTION";
  for (const limited of [undefined,false]) {
    const {path,rule,status} = cancellation({facts:{declarantHadLimitedCapacity:limited,
      declarantReceivedBenefit:true},slots:{"CIVIL-SLOT-RETAINED-BENEFIT-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-141-RESTITUTION",reason:"이 사례에서 다음 평가를 채택함. 해당 법률행위로 받은 이익의 전부 또는 일부가 현존함"},
    "CIVIL-SLOT-RETAINED-BENEFIT-FACTS":yes}});
    assert.equal(status(id),"true");
    assert.equal(rule(id).effect.actor,"declarant");
    const observation = path(id).evidenceReferences.map(x => x.reference)
      .find(r => r.key === "declarantHadLimitedCapacity");
    assert.equal(observation.epistemic,limited === false ? "false" : "unknown");
    assert.ok(path(id).premises.some(p => p.producer === "RULE-CIVIL-142-MINOR"));
  }
  assert.equal(cancellation().status(id),"unknown");
  assert.equal(cancellation({facts:{declarantReceivedBenefit:false}}).status(id),"false");
  assert.equal(cancellation({slots:{"CIVIL-SLOT-RETAINED-BENEFIT-FACTS":no}}).status(id),"false");
});

test("Art. 6 separates permission, scope of that permission and individual consent", () => {
  const scope = "CIVIL-SLOT-DISPOSITION-SCOPE-FACTS";
  for (const [permission, fit, art6, art5] of [
    [true, yes, "true", "false"], [true, no, "false", "true"],
    [false, yes, "false", "true"], [undefined, yes, "unknown", "unknown"],
    [true, undefined, "unknown", "unknown"]
  ]) {
    const r = cancellation({facts:{dispositionPermissionAtAct:permission},
      slots:{"CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-6",reason:"이 사례에서 다음 평가를 채택함. 미성년자의 해당 처분이 법정대리인이 정한 허락 범위에 속함"},
    [scope]:fit},procedure:"openRecord"});
    for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
      assert.equal(r.rule("6")[layer],art6);
      for (const id of ["5-1","5-2","142-MINOR","141"]) assert.equal(r.rule(id)[layer],art5,id);
    }
  }
  // Individual consent can defeat §5(2) without establishing §6 or displacing §5(1).
  const individual = cancellation({facts:{representativeConsentAtAct:true},
    slots:{"CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-6",reason:"이 사례에서 다음 평가를 채택함. 미성년자의 해당 처분이 법정대리인이 정한 허락 범위에 속함"},
    [scope]:yes}});
  assert.equal(individual.status("6"),"false");
  assert.equal(individual.status("5-1"),"true");
  assert.equal(individual.status("5-2"),"false");
  const unrelated = cancellation({facts:{dispositionPermissionAtAct:true},
    slots:authoritySlots(true)});
  assert.equal(unrelated.status("6"),"unknown");
  assert.equal(unrelated.rule("5-1").epistemic,"unknown");
  assert.equal(unrelated.status("5-1"),"unknown");

});

test("Art. 6 checks the two observations at the modeled proof threshold", () => {
  const scope = "CIVIL-SLOT-DISPOSITION-SCOPE-FACTS";
  const weak = {kind:"proved",std:"primaFacie"};
  const unproven = {kind:"unproven",std:"highProbability",burdenBearer:"declarant"};
  for (const [permission, fit] of [[true,weak],[weak,yes],[true,unproven]]) {
    const r=cancellation({facts:{dispositionPermissionAtAct:permission},slots:{"CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-CIVIL-6",reason:"이 사례에서 다음 평가를 채택함. 미성년자의 해당 처분이 법정대리인이 정한 허락 범위에 속함"},
    [scope]:fit}});
    assert.equal(r.rule("6").epistemic,"unknown");
    assert.equal(r.rule("6").adjudicative,"false");
    assert.equal(r.rule("5-1").adjudicative,"true");
    assert.equal(r.rule("5-2").adjudicative,"true");
  }
});

test("one notice cannot borrow an alternative capacity to bypass authority", () => {
  for (const facts of [{cancellerIsAgent:true}, {cancellerIsSuccessor:true},
    {cancellerIsDeclarant:false,cancellerIsSuccessor:true,cancellerIsAgent:true}]) {
    for (const authority of [true,false]) {
      const r = evaluate({facts:{...facts,cancellationDisclosedPrincipal:true},
        slots:authoritySlots(authority)});
      for (const id of ["114-1","140","142","141"]) assert.equal(r(id).pleadingClosure,"false",id);
    }
  }
  assert.equal(evaluate({facts:{cancellerIsAgent:undefined}})("142").pleadingClosure,"unknown");
});
