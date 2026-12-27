import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const residence = "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE";
const renewal = "RULE-HL-6_3-1";
const reduction = "HL-SLOT-7-1-REDUCTION-FACTS";
const evidence = {kind:"proved", std:"highProbability"};
const scenario = (more = {}) => ({
  timeline: {asOf:"2026-06-01"},
  facts: {
    renewedByDemand:false, monthsBeforeExpiry:3, renewalUsedCount:0,
    maxRentPeriodsInArrearsByDemand:0, tenantDemandedRenewal:true,
    landlordConcreteResidencePlan:true, workplaceOrSchoolProximity:true,
    ...more,
  },
});
function batch(args, cases) {
  const input = cases.map(c => JSON.stringify(c)).join("\n") + "\n";
  return execFileSync(cli, ["eval", ...args], {input, encoding:"utf8", maxBuffer:16*1024*1024})
    .trim().split(/\r?\n/).map(s => JSON.parse(s));
}

test("percentage spelling does not change accepted integer evidence", () => {
  const run = (args,values) => {
    const input=values.map(n=>'{"timeline":{"asOf":"2026-06-01"},"facts":{"cpiOrTaxChangePct":'+n+'}}')
      .join("\n")+"\n";
    return execFileSync(cli,["eval",...args],{input,encoding:"utf8",maxBuffer:32e6})
      .trim().split(/\r?\n/).map(line=>JSON.parse(line));
  };
  for (const args of [[],["--explore"]]) {
    const rows=run(args,["-3","-3e0","-3.0e1","-30","5","0.05E+2",
      "-3.0","-300e-2","1e184467440737095516160",'"-3"',"9223372036854775808e0","1e1000"]);
    for(const [a,b] of [[0,1],[2,3],[4,5]]) {
      assert.equal(rows[a].error,undefined);
      assert.deepEqual(rows[a],rows[b]);
      assert.equal(rows[b].interpretation.proposals[0].status,args.length?"applied":"withheldByMode");
    }
    for (const row of rows.slice(6,8)) assert.match(row.error,/Integer expected/);
    assert.match(rows[8].error,/exp too large/);
    for (const row of rows.slice(9)) {
      if (args.length) assert.match(row.error,/signed 64-bit integer/);
      else {
        assert.equal(row.error,undefined);
        assert.equal(row.interpretation.invalidFactors[0].expected,"signed 64-bit integer");
      }
    }
  }
});

test("strict and interpretive both withhold internal aggregations", () => {
  for (const [args,mode] of [[[], "strict"], [["--mode","strict"], "strict"],
                             [["--interpretive"], "interpretive"], [["--mode","interpretive"],"interpretive"]]) {
    const [out] = batch(args, [scenario({cpiOrTaxChangePct:-3})]);
    const p = out.interpretation;
    assert.equal(p.mode,mode);
    assert.deepEqual(p.applied,[]);
    assert.deepEqual(p.downgradedSlotIds,[residence,reduction]);
    for (const proposal of p.proposals) {
      assert.equal(proposal.status,"withheldByMode");
      assert.equal(proposal.sourceTier,"pluginInternal");
      assert.equal(proposal.effectiveAuthority,"experimentalHeuristic");
      assert.ok(proposal.heuristicWarning);
    }
    assert.equal(out.rules[renewal].adjudicative,"unknown");
    assert.equal(out.rules[renewal].effectiveAuthorityCeiling,"statutoryText");
    assert.equal(out.rules[renewal].heuristicDependent,false);
  }
  assert.notEqual(spawnSync(cli,["eval","--mode","bogus"],{input:""}).status,0);
});

test("authority follows the weakest factor and aggregation, with transitive dependencies", () => {
  const [positive, contradictory, weak, expired] = batch(["--mode","exploratory"], [
    scenario(), scenario({priorFalseRefusalHistory:true,marketRentDivergencePct:-5}),
    scenario({workplaceOrSchoolProximity:false}), {...scenario(),timeline:{asOf:"2019-01-01"}},
  ]);
  const proposal = contradictory.interpretation.proposals[0];
  assert.equal(proposal.factorAuthority,"modelingAssumption");
  assert.equal(proposal.aggregationAuthority,"experimentalHeuristic");
  assert.equal(proposal.aggregationMethod,"countScorecard");
  assert.equal(proposal.evaluatedFactors.at(-1).sourceTier,"pluginInternal");
  assert.deepEqual(contradictory.interpretation.proposals[1].evidence,evidence);
  for (const [out,kind,active] of [[positive,"proved","false"],[contradictory,"disproved","true"],[weak,"unproven","true"]]) {
    assert.deepEqual(out.interpretation.proposals[0].evidence,
      {...evidence,kind,...(kind==="unproven" ? {burdenBearer:"landlord"} : {})});
    assert.equal(out.rules[renewal].pleadingClosure,active);
    for (const key of [renewal,"RULE-HL-6-1","RULE-HL-6-2"]) {
      assert.deepEqual(out.rules[key].heuristicSlots,[residence]);
      assert.equal(out.rules[key].effectiveAuthorityCeiling,"experimentalHeuristic");
    }
    assert.equal(out.rules["RULE-HL-3-1"].heuristicDependent,false);
  }
  assert.equal(positive.rules[renewal].strictBaseline.pleadingClosure,"true");
  assert.equal(positive.rules[renewal].changedByExploration,true);
  assert.ok(positive.judgments.some(j=>j.heuristicDependent && j.heuristicSlots.includes(residence)));
  assert.deepEqual(expired.interpretation.proposals,[]);
});

test("a shared state can change while the second producer stays unsupported", () => {
  const request = scenario({
    landlordNotifiedIn6To2Months:false,tenantNotifiedBefore2Months:false,
    rentPeriodsInArrearsAtExpiry:0,tenantSentTerminationNotice:true,
    depositUnreturned:true,renewedByImpliedRenewal:false,
  });
  request.timeline.events = {terminationNoticeReceiptDate:"2026-01-31"};
  const [strict] = batch([], [request]);
  const [out,unchanged] = batch(["--explore"], [request,{...request,slotInputs:{[residence]:"undecided"}}]);
  assert.equal(out.error,undefined);
  assert.deepEqual(out.strictTransitions,strict.transitions);
  const first = "RULE-HL-6_2-1", second = "RULE-HL-6_3-4-DERIVED";
  const transition = (rows,id) => rows.find(t=>t.rule===id);
  assert.equal(transition(strict.transitions,first).effective,"false");
  assert.equal(transition(out.transitions,first).effective,"true");
  assert.equal(transition(strict.transitions,second).state,"unknown");
  assert.equal(transition(out.transitions,second).state,"true");
  assert.equal(out.rules[second].primarySupport,"false");
  assert.equal(out.rules[second].changedByExploration,false);
  assert.equal(out.rules[first].strictBaseline.primarySupport,"false");
  assert.equal(out.rules[first].primarySupport,"true");
  assert.equal(out.strictObligations,undefined);
  assert.equal(out.strictRules,undefined);
  assert.equal(out.strictJudgments,undefined);
  assert.equal(strict.strictTransitions,undefined);
  assert.equal(unchanged.error,undefined);
  assert.equal(unchanged.strictTransitions,undefined);
  const conflict = {...request,facts:{...request.facts,leaseEnded:false}};
  const [rejected] = batch(["--explore"], [conflict]);
  assert.match(rejected.error,/contradicts established transition/);
  assert.deepEqual(Object.keys(rejected).sort(),["error","strictBaseline"]);
  assert.deepEqual(rejected.strictBaseline,batch([], [conflict])[0]);
  for (const result of [out,strict,rejected.strictBaseline]) {
    for (const key of ["admittedObservations","proofSlotIds","jointSlots"]) assert.ok(!(key in result));
  }
  assert.equal(out.strictBaseline,undefined);
  assert.equal(strict.strictBaseline,undefined);
});

test("withheld proposal factors and caller slots match omission in every mode", () => {
  for (const args of [[], ["--interpretive"], ["--explore"]]) {
    const hidden = scenario({ priorFalseRefusalHistory: true, cpiOrTaxChangePct: 9, depositWon: 12000000 });
    hidden.units = {depositWon:"won"};
    hidden.timeline.disclosed = { depositWon: "2026-06-02", priorFalseRefusalHistory: "2026-06-02", [residence]: "2026-06-02" };
    hidden.timeline.evidenceFrom = { cpiOrTaxChangePct: "2026-06-02" };
    hidden.slotInputs = { [residence]: { kind: "disproved", std: "highProbability" } };
    const visible = structuredClone(hidden);
    visible.timeline.asOf = "2026-06-02";
    const [baseline, masked, after] = batch(args, [scenario(), hidden, visible]);
    assert.deepEqual(masked, baseline);
    assert.deepEqual(after.interpretation.callerAssertions, [residence]);
    assert.equal(after.interpretation.proposals[0].evidence.kind, "disproved");
    assert.equal(after.interpretation.proposals[1].evidence.kind, "proved");
  }
});

test("explicit caller evidence and undecided both block proposals",()=>{
  const [manual,open] = batch(["--explore"],[evidence,"undecided"].map(value=>({
    ...scenario(), slotInputs:{[residence]:value},
  })));
  for (const out of [manual,open]) {
    assert.equal(out.interpretation.proposals[0].status,"callerSpecified");
    assert.deepEqual(out.interpretation.applied,[]);
    assert.equal(out.rules[renewal].changedByExploration,false);
  }
  assert.deepEqual(manual.rules["RULE-HL-6-2"].callerSlots,[residence]);
  assert.equal(manual.rules[renewal].effectiveAuthorityCeiling,null);
  assert.equal(open.rules[renewal].callerSlotDependent,false);
});

test("an invalid optional method cannot veto the statutory record or suppress independent explanations", () => {
  const cases = [
    ...[null, "yes", evidence].map(value => scenario({landlordConcreteResidencePlan:value,
      cpiOrTaxChangePct:-3})),
    scenario({marketRentDivergencePct:2**64, cpiOrTaxChangePct:-3}),
  ];
  for (const mode of [[], ["--interpretive"]]) {
    const [baseline, ...actual] = batch(mode, [scenario(), ...cases]);
    for (const [i, out] of actual.entries()) {
      assert.equal(out.error, undefined);
      assert.deepEqual(out.rules, baseline.rules);
      assert.deepEqual(out.judgments, baseline.judgments);
      const {invalidFactors, proposals, applied} = out.interpretation;
      assert.deepEqual(applied, []);
      assert.deepEqual(proposals.map(p => [p.id, p.status]),
        [[i === 3 ? residence : reduction, "withheldByMode"]]);
      assert.deepEqual(invalidFactors, [{
        name:i === 3 ? "marketRentDivergencePct" : "landlordConcreteResidencePlan",
        expected:i === 3 ? "signed 64-bit integer" : "boolean",
        candidateSlots:[i === 3 ? reduction : residence], callerSpecified:false,
      }]);
    }
  }
});

test("exploration validates only actionable factors and never replaces a caller's slot", () => {
  const invalid = scenario({landlordConcreteResidencePlan:"yes", cpiOrTaxChangePct:-3});
  const [manual, undecided, active, hidden] = batch(["--explore"], [
    ...[evidence,"undecided"].map(value=>({...invalid,slotInputs:{[residence]:value}})),
    invalid,
    {...invalid, timeline:{...invalid.timeline,disclosed:{landlordConcreteResidencePlan:"2026-07-01"}}},
  ]);
  for (const out of [manual, undecided]) {
    assert.deepEqual(out.interpretation.applied,[reduction]);
    assert.equal(out.interpretation.invalidFactors[0].callerSpecified,true);
    assert.equal(out.rules[renewal].changedByExploration,false);
  }
  assert.deepEqual(manual.interpretation.callerAssertions,[residence]);
  assert.deepEqual(undecided.interpretation.callerAssertions,[]);
  assert.match(active.error,/expected boolean factor/);
  assert.deepEqual(active.strictBaseline,batch([], [invalid])[0]);
  assert.equal(hidden.interpretation.invalidFactors,undefined);
});

test("only the disclosed relation can supply an exponent-form market change", () => {
  const row = id => ({id,scope:"home",
    facts:{houseValueWon:500000,depositWon:100000,region:"seoul",marketRentDivergencePct:-5},
    timeline:{asOf:"2026-06-01",events:{earliestMortgageDate:"2024-03-01"}}});
  const visible = row("A"), hidden = row("B");
  hidden.timeline.disclosed = {marketRentDivergencePct:"2026-06-02"};
  const plain = JSON.stringify({relations:[visible,hidden]});
  const input = plain+"\n"+plain.replaceAll(":-5",":-0.5e1")+"\n";
  const [a,b] = execFileSync(cli,["eval","--explore"],{input,encoding:"utf8",maxBuffer:16e6})
    .trim().split(/\r?\n/).map(line=>JSON.parse(line));
  assert.equal(a.error,undefined);
  assert.deepEqual(a,b);
  const [left,right] = b.interpretation.relations.map(r=>r.interpretation);
  assert.deepEqual(left.applied,[reduction]);
  assert.deepEqual(right.applied,[]);
});

test("a malformed proposal stays with its own relation", () => {
  const row = id => ({id,scope:"home",...scenario({houseValueWon:500000,
    depositWon:100000,region:"seoul"}),
    timeline:{asOf:"2026-06-01",events:{earliestMortgageDate:"2024-03-01"}}});
  const a = row("A"), b = row("B");
  a.facts.landlordConcreteResidencePlan = null;
  const [out] = batch([], [{relations:[a,b]}]);
  assert.equal(out.error,undefined);
  const [left,right] = out.interpretation.relations.map(r=>r.interpretation);
  assert.equal(left.invalidFactors[0].name,"landlordConcreteResidencePlan");
  assert.deepEqual(left.proposals,[]);
  assert.equal(right.invalidFactors,undefined);
  assert.equal(right.proposals[0].id,residence);
  const [failed,invalid] = batch(["--explore"], [
    {relations:[b,a]}, {relations:[{...a,plugin:{}}]},
  ]);
  assert.match(failed.error,/expected boolean factor/);
  assert.deepEqual(Object.keys(failed).sort(),["error","strictBaseline"]);
  assert.deepEqual(failed.strictBaseline,batch([], [{relations:[b,a]}])[0]);
  assert.equal(failed.strictBaseline.relationSupport,undefined);
  assert.deepEqual(Object.keys(invalid),["error"]);
});

test("reject authority injection, slot spoofing and ill-typed factors per JSONL request",()=>{
  const invalid = ["sourceTier","factorAuthority","effectiveAuthority","evaluatedFactors","aggregationAuthority","slotId"]
    .map(field=>({...scenario(),slotInputs:{[residence]:{...evidence,[field]:"statutoryText"}}}));
  invalid.push({...scenario(),overlays:[]}, {...scenario(),executionMode:"exploratory"},
    {...scenario(),slotInputs:{unknown:evidence}}, scenario({priorFalseRefusalHistory:"yes"}),
    scenario({cpiOrTaxChangePct:"5"}), {relations:[{...scenario(),plugin:{}}]});
  const outputs=batch(["--explore"],[...invalid,scenario()]);
  assert.equal(outputs.pop().error,undefined);
  for(const out of outputs) assert.ok(out.error);
});

test("relation-bound effects retain isolated provenance and removed strict effects",()=>{
  const row = (id,extra) => ({
    id,scope:"home",...scenario({
      houseValueWon:500000,depositWon:100000,region:"seoul",
      hasOpposingPowerBeforeAuctionReg:true,subsequentToLeaseholdRegOrder:false,...extra,
    }),
    timeline:{asOf:"2026-06-01",events:{earliestMortgageDate:"2024-03-01"}},
  });
  const [out]=batch(["--explore"], [{relations:[
    row("A",{}), row("B",{listedPropertyForSaleOrNewLease:true}),
    {...row("C",{}),slotInputs:{[residence]:"undecided"}},
  ]}]);
  assert.ok(out.strictBoundEffects.some(e=>e.relation==="A" && e.rule===renewal));
  assert.equal(out.relationSupport,undefined);
  assert.equal(out.strictRelationSupport,undefined);
  const affected = out.boundEffects.filter(e=>e.rule===renewal);
  assert.deepEqual(affected.map(e=>[e.relation,e.heuristicDependent]),[["B",true],["C",false]]);
  assert.deepEqual(out.interpretation.relations[2].interpretation.applied,[]);
});

test("group sorting and disclosure never exchange two members' proposals or caller assertions", () => {
  const id = "$serde_json::private::Number";
  const member = name => ({
    ...scenario({ houseValueWon: 500000, depositWon: 100000, region: "seoul",
      hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false }),
    id: name, scope: "home", roleBindings: { tenant: name, household: "one" },
    timeline: { asOf: "2026-06-01", events: { earliestMortgageDate: "2024-03-01" } },
  });
  const caller = member("B");
  caller.slotInputs = { [residence]: { ...evidence, kind: "disproved" } };
  const hidden = member(id);
  hidden.slotInputs = caller.slotInputs;
  hidden.facts.listedPropertyForSaleOrNewLease = true;
  hidden.timeline.disclosed = { [residence]: "2026-06-02", listedPropertyForSaleOrNewLease: "2026-06-02" };
  const [masked, omitted] = batch(["--explore"], [hidden, member(id)].map(row => ({
    openWorld: false, relations: [caller, row],
  })));
  assert.equal(masked.error, undefined);
  assert.deepEqual(masked, omitted);
  const [first, second] = masked.interpretation.relations;
  assert.deepEqual([first.id, second.id], ["B", id]);
  assert.deepEqual(first.interpretation.callerAssertions, [residence]);
  assert.deepEqual(second.interpretation.callerAssertions, []);
  assert.deepEqual(second.interpretation.applied, [residence]);
  assert.equal(masked.groups[0].id, id);
  const effects = masked.boundEffects.filter(e => e.rule === renewal);
  assert.deepEqual(effects.map(e => e.relation), ["B"]);
  assert.equal(effects[0].callerSlotDependent, true);
  assert.equal(effects[0].heuristicDependent, false);
  assert.equal(effects[0].effectiveAuthorityCeiling, null);
  assert.ok(masked.strictBoundEffects.some(e => e.relation === id && e.rule === renewal));
});
