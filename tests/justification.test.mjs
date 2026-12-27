import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const exe = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const slot = "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE";
function evaluate(facts, options = {}, mode = "exploratory") {
  const input = JSON.stringify({timeline:{asOf:"2026-10-01"}, facts, ...options}) + "\n";
  const result = JSON.parse(execFileSync(exe, ["eval","--mode",mode], {input, encoding:"utf8"}));
  assert.equal(result.error, undefined);
  return result;
}
const renewal = {
  tenantDemandedRenewal:true, monthsBeforeExpiry:3, renewalUsedCount:0, maxRentPeriodsInArrearsByDemand:0, rentPeriodsInArrearsAtExpiry:0,
  landlordConcreteResidencePlan:true, workplaceOrSchoolProximity:true,
};
const notify = out => out.judgments.find(j => j.key.args[0]?.action === "notify_lease_termination");
const producer = (out, id) => out.judgments.flatMap(j => j.paths).find(p => p.rule === id);

test("independent successful notice survives a heuristic-dependent alternative", () => {
  const out = evaluate({...renewal, renewedByDemand:true});
  const judgment = notify(out);
  assert.equal(judgment.pleadingClosure, "true");
  assert.equal(judgment.heuristicDependent, true);
  assert.equal(judgment.conservativeAuthorityCeiling, "experimentalHeuristic");
  assert.equal(judgment.effectiveAuthorityCeiling, "statutoryText");
  assert.deepEqual(judgment.justifiedBy, ["RULE-HL-6_3-4"]);
  const path = producer(out,"RULE-HL-6_3-4");
  assert.deepEqual(path.sourceReferences, ["HL-ART-6_3-4"]);
  assert.equal(path.inferenceRule, path.rule);
  assert.equal(path.applicableContext.anchor, "2026-10-01");
  assert.equal(path.evidenceReferences[0].reference.key, "renewedByDemand");
  assert.deepEqual(path.slotDependencies, []);
  const alternative = producer(out,"RULE-HL-6_2-NOTICE");
  assert.equal(alternative.supportTruth, "unknown");
  assert.equal(alternative.effectiveAuthorityCeiling, null);
  assert.equal(alternative.premises[0].key.args[0], "implied_lease_renewal");
  assert.deepEqual(alternative.heuristicSlots, [slot]);
});

test("a guard can read a proof slot even when the detailed edition is unavailable", () => {
  const key = "HL-SLOT-6-3-MATERIAL-BREACH-FACTS";
  const id = "RULE-HL-6-2";
  const facts = {renewedByImpliedRenewal:true, tenantSentTerminationNotice:false};
  const dates = {asOf:"2026-06-01", events:{leaseAgreementOrRenewalDate:"2015-01-01"}};
  const proof = {kind:"proved",std:"highProbability"};
  const cases = [
    [{}, {}, "civilPleading", false],
    [{[key]:proof}, {}, "civilPleading", true],
    [{[key]:{...proof,kind:"disproved"}}, {}, "openRecord", true],
    [{[key]:proof}, {disclosed:{[key]:"2026-06-02"}}, "openRecord", false],
  ];
  const input = cases.map(([slotInputs,datesExtra,procedure]) =>
    JSON.stringify({facts,timeline:{...dates,...datesExtra},slotInputs,procedure})).join("\n")+"\n";
  const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
  for (const [command,args] of [[kernel,[]],[exe,["eval"]]]) {
    const lines = execFileSync(command,args,{input,encoding:"utf8",maxBuffer:16e6}).trim().split("\n");
    assert.equal(lines.length,cases.length);
    for (const [index,line] of lines.entries()) {
      const active = cases[index][3], out = JSON.parse(line);
      const rule = out.rules[id], path = producer(out,id);
      const j = out.judgments.find(j => j.paths.includes(path));
      assert.equal(rule.primarySupport,active?"unknown":"true");
      const guard = path.guardSelections.find(g => g.keys.includes(key));
      assert.equal(guard.branch,active?"detailed":"fallback");
      assert.deepEqual(guard.present,active?[key]:[]);
      for (const row of [rule,path,j]) {
        assert.deepEqual(row.slotDependencies,active?[key]:[]);
        if (command === exe) {
          assert.equal(row.callerSlotDependent,active);
          assert.equal(row.effectiveAuthorityCeiling,active?null:"statutoryText");
        }
      }
      if (command === kernel) assert.ok(!out.proofSlotIds.includes(key));
    }
  }
});

test("an unused statutory route cannot lend its authority to the only successful path", () => {
  const out = evaluate({...renewal, renewedByDemand:false, landlordNotifiedIn6To2Months:false,
    tenantNotifiedBefore2Months:false});
  const j = notify(out);
  assert.deepEqual(j.justifiedBy, ["RULE-HL-6_2-NOTICE"]);
  assert.equal(j.effectiveAuthorityCeiling, "experimentalHeuristic");
  assert.equal(j.strictBaseline.pleadingClosure,"false");
  const implied = producer(out,"RULE-HL-6-1");
  assert.ok(implied.interpretiveAssumptions.length);
  assert.ok(implied.attacks.some(a=>a.target==="inference" && a.reason.ground==="notwithstandingClause"
    && a.attacker==="RULE-HL-6_3-1" && a.ruleTruth==="false"));
});

test("absent and insufficient proof are different in the selected procedure", () => {
  const input = {procedure:"openRecord",slotInputs:{[slot]:{kind:"proved",std:"primaFacie"}}};
  const path = producer(evaluate(renewal,input,"strict"),"RULE-HL-6_3-1");
  const x = path.evidenceReferences.find(e=>e.reference.key===slot);
  assert.equal(x.negative,true);
  assert.equal(x.reference.issue,path.rule);
  assert.equal(x.reference.stage,"openRecord");
  assert.equal(x.reference.epistemic,"unknown");
  assert.equal(x.reference.requiredStandard,"highProbability");
  assert.equal(x.reference.riskFallsOn,"landlord");
  const absent = producer(evaluate(renewal,{},"strict"),"RULE-HL-6_3-1");
  const y = absent.evidenceReferences.find(e=>e.reference.key===slot);
  assert.equal(y.reference.present,false);
  assert.equal(y.reference.riskFallsOn,null);
  assert.equal(y.reference.epistemic,"unknown");
});

const stipulation = {
  key:{kind:"institutionalFact",predicateId:"opposing_power",args:["tenant","house"]},
  value:"true",
};
const transfer = {ownershipTransferred:true,hasFixedDate:true,auctionOrPublicSale:true,
  hasOpposingPower:true};

test("a stipulated premise cannot acquire statutory authority from a downstream rule", () => {
  // The coarse fallback would succeed if the guard were recompiled without the stipulation.
  const out = evaluate(transfer,{stipulatedJudgments:[stipulation]},"strict");
  const key = out.judgments.find(j=>j.key.args[0]==="opposing_power");
  assert.equal(key.effectiveAuthorityCeiling,null);
  assert.deepEqual(key.justifiedBy,[]);
  for (const id of ["RULE-HL-3-4","RULE-HL-3_2-2"]) {
    const judgment = out.judgments.find(j=>j.paths.some(p=>p.rule===id));
    for (const item of [out.rules[id],judgment,producer(out,id)]) {
      assert.equal(item.callerStipulationDependent,true);
      assert.equal(item.effectiveAuthorityCeiling,null);
      assert.deepEqual(item.stipulationDependencies,[key.key]);
    }
    assert.equal(judgment.pleadingClosure,"true");
  }
});

test("an originally successful statutory producer can discharge a stipulation", () => {
  const out = evaluate({...transfer,housingDelivered:true,residentRegistrationFiled:true},{
    stipulatedJudgments:[stipulation],
    timeline:{asOf:"2026-10-01",events:{housingDeliveryDate:"2026-09-01",residentRegistrationDate:"2026-09-02"}},
  },"strict");
  const key = out.judgments.find(j=>j.key.args[0]==="opposing_power");
  assert.ok(key.justifiedBy.includes("RULE-HL-3-1"));
  for (const item of [key,producer(out,"RULE-HL-3-4"),producer(out,"RULE-HL-3_2-2")]) {
    assert.equal(item.effectiveAuthorityCeiling,"statutoryText");
    assert.deepEqual(item.stipulationDependencies,[]);
  }
});

test("caller and experimental slots retain both markers and no certified authority", () => {
  const out = evaluate({...renewal,renewedByDemand:false,listedPropertyForSaleOrNewLease:true},{
    slotInputs:{"HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS":{kind:"disproved",std:"highProbability"}},
  });
  const id = "RULE-HL-6_3-1";
  const judgment = out.judgments.find(j=>j.paths.some(p=>p.rule===id));
  assert.equal(judgment.pleadingClosure,"true");
  for (const item of [judgment,out.rules[id],producer(out,id)]) {
    assert.equal(item.heuristicDependent,true);
    assert.equal(item.callerSlotDependent,true);
    assert.equal(item.effectiveAuthorityCeiling,null);
  }
});

test("bound effects also carry unverified premise dependencies", () => {
  const row = {id:"claimant",scope:"property",timeline:{asOf:"2026-10-01"},
    facts:{...transfer,houseValueWon:100000},stipulatedJudgments:[stipulation]};
  const out=JSON.parse(execFileSync(exe,["eval"],{
    input:JSON.stringify({relations:[row]})+"\n",encoding:"utf8",
  }));
  const effect=out.boundEffects.find(e=>e.rule==="RULE-HL-3-4");
  assert.equal(effect.callerStipulationDependent,true);
  assert.equal(effect.effectiveAuthorityCeiling,null);
});

test("a derived transition retains the citing source and the incorporated rule", () => {
  const out = evaluate({ renewedByDemand:true, tenantSentTerminationNotice:true },
    { timeline:{asOf:"2026-10-01",events:{terminationNoticeReceiptDate:"2026-05-15"}} });
  const path = producer(out,"RULE-HL-6_3-4-DERIVED");
  const original = producer(out,"RULE-HL-6_2-1");
  assert.equal(path.supportTruth,"true");
  assert.deepEqual(path.sourceReferences,["HL-ART-6_3-4",...original.sourceReferences]);
  assert.ok(path.premises.some(x => x.producer === "RULE-HL-6_3-4"));
});

test("a common cap and two individual transfers preserve their own supporting records", () => {
  const request = {openWorld:false, relations:["A","B"].map(id=>({
    id, scope:"home", roleBindings:{tenant:id,household:"family"},
    timeline:{asOf:"2026-10-01",events:{earliestMortgageDate:"2025-01-01"}},
    facts:{depositWon:10_000_000,houseValueWon:200_000_000,region:"seoul",
      ownershipTransferred:true,hasOpposingPower:true,hasOpposingPowerBeforeAuctionReg:true,
      subsequentToLeaseholdRegOrder:false},
    stipulatedJudgments:id==="A"?[stipulation]:[]
  }))};
  const out = JSON.parse(execFileSync(exe,["eval"],{input:JSON.stringify(request)+"\n",encoding:"utf8"}));
  const transfers = out.boundEffects.filter(e=>e.rule==="RULE-HL-3-4");
  assert.equal(transfers.length,2);
  for(const effect of transfers) {
    assert.deepEqual(effect.supportContext,{kind:"individual",relations:[effect.relation]});
    assert.equal(effect.callerStipulationDependent,effect.relation==="A");
  }
  const group = out.boundEffects.find(e=>e.rule==="RULE-HL-8-1");
  assert.deepEqual(group.supportContext,{kind:"group",relations:["A","B"]});
  assert.equal(group.callerStipulationDependent,false);
});

test("source authority does not certify modeling choices", () => {
  const out = evaluate({}, {}, "strict");
  const path = producer(out,"RULE-HL-6_2-1");
  assert.equal(path.authorityScope,"sourceOnly");
  assert.equal(path.interpretationReview.legalEquivalence,"pending");
  const paths = out.judgments.flatMap(j=>j.paths);
  assert.ok(paths.some(p=>p.interpretationReview.directCommitments.includes("modelingAssumption")));
  assert.ok(paths.some(p=>p.interpretationReview.directCommitments.includes("openForPlane2")));
  for (const p of paths) assert.deepEqual(p.interpretationReview.directCommitments,
    [...new Set(p.interpretiveAssumptions.map(a=>a.status))].sort());
});
