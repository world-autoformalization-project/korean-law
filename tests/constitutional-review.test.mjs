import {test} from "node:test";
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {execFileSync} from "node:child_process";
const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe":"");
const [base,limited] = JSON.parse(readFileSync("tests/vectors/constitutional_court_act.json")).map(v=>v.request);
const evaluate = req => JSON.parse(execFileSync(cli,["eval"],{input:JSON.stringify(req)+"\n",encoding:"utf8",maxBuffer:8e6}));
const rule = (row,n) => row.rules["RULE-CCA-47-"+n];
function check(req,expected) {
  const row = evaluate(req);
  assert.equal(row.error,undefined);
  for(const [id,truth] of Object.entries(expected)){
    assert.equal(rule(row,id).epistemic,String(truth),id);
    assert.equal(rule(row,id).pleadingClosure,String(truth),id);
  }
  return row;
}
const dates = (req,changes) => ({...req,timeline:{...req.timeline,events:{...req.timeline.events,...changes}}});
const facts = (req,changes) => ({...req,facts:{...req.facts,...changes}});
const ordinary = {...base,slotInputs:{"CCA-SLOT-47-PENAL":{"kind":"assessment","value":false,"basis":"제47조 적용 대상 검토서","reason":"대상 조항의 내용 및 효력 범위를 검토한 결과"}}};

test("binding depends on the addressee, cessation follows the norm and never proves acquittal",()=>{
  const row=check(facts(base,{reviewBodyIsCourt:false,reviewBodyIsStateOrgan:false,reviewBodyIsLocalGovernment:false}),
    {1:false,2:false,3:true,4:true});
  assert.notEqual(row.rules["RULE-CPA-325"].epistemic,"true");
  check(facts(base,{reviewBodyIsCourt:false,reviewBodyIsLocalGovernment:true}),{1:true});
  check(facts(base,{reviewBodyIsCourt:false,reviewBodyIsStateOrgan:true}),{1:true});
  check(ordinary,{1:true,2:true,3:false,"3-LIMIT":false,4:false,5:"unknown"});
  check(facts(base,{normDeclaredUnconstitutional:false}),{1:false,2:false,3:false,4:false,5:false});
  check({...ordinary,timeline:{...ordinary.timeline,asOf:"2026-09-29"}},{1:false,2:false});
  check({...ordinary,timeline:{...ordinary.timeline,asOf:"2026-09-30"}},{1:true,2:true});
});

test("the edition follows the decision, independently of the motion and the date of review",()=>{
  for (const date of ["2014-05-20","2026-03-11","2026-03-12"]) {
    const motion = dates(base,{unconstitutionalityDate:date,convictionFinalDate:"2013-04-26",retrialRequestDate:date});
    check(motion,{1:true,3:true,4:true,"5-FORUM":true});
    check(dates(ordinary,{unconstitutionalityDate:date}),{1:true,2:true});
    check(dates(limited,{unconstitutionalityDate:date,priorConstitutionalityDate:"2013-03-02"}),
      {3:false,"3-LIMIT":true});
  }
  const previous = dates(base,{unconstitutionalityDate:"2014-05-19",convictionFinalDate:"2013-04-26"});
  const gap = check(previous,{"4-SCOPE":"unknown",4:"unknown","5-REQUEST":true,5:"unknown"});
  for (const id of [1,2,3,"3-LIMIT"]) assert.equal(rule(gap,id),undefined);
  for (const key of ["penal_invalid_ab_initio","penal_invalid_after_prior_decision"]) {
    assert.ok(gap.coverageGaps.some(g=>g.key.args[0]===key&&g.excludedSourceVersions.includes("CCA-ART-47-3")));
  }
  assert.ok(evaluate(review(previous)).error);
  check(dates(base,{unconstitutionalityDate:undefined}),{1:"unknown",3:"unknown",4:"unknown"});
});

test("a silent record does not license unlimited retroactivity or a fictitious earlier holding",()=>{
  check(facts(base,{priorConstitutionality:undefined}),{3:"unknown","3-LIMIT":"unknown"});
  check(dates(limited,{priorConstitutionalityDate:undefined}),{3:false,"3-LIMIT":"unknown"});
  check(dates(limited,{priorConstitutionalityDate:"2026-09-30"}),{3:false,"3-LIMIT":false});
  check(dates(limited,{priorConstitutionalityDate:"2026-09-29"}),{3:false,"3-LIMIT":true});
  check({...base,slotInputs:{}},{1:true,2:"unknown",3:"unknown",4:"unknown"});
});

test("final conviction, motion, forum and the original criminal procedure path remain separate",()=>{
  const path=check(base,{4:true,5:true,"5-FORUM":true});
  assert.notEqual(path.rules["RULE-CPA-423"].epistemic,"true");
  check(facts(base,{isOriginalJudgmentCourt:false}),{4:true,5:true,"5-FORUM":false});
  check(facts(base,{finalConvictionBasedOnReviewedNorm:false}),{4:false,5:"unknown","5-FORUM":"unknown"});
  check(dates(base,{convictionFinalDate:"2026-10-04"}),{4:false,5:false});
  check(dates(base,{retrialRequestDate:"2026-09-29"}),{4:true,5:false});
  check(facts(base,{constitutionalRetrialRequested:false}),{4:true,5:false,"5-FORUM":false});
});

test("a limited cutoff needs both possible overlap and an assessment of the conviction",()=>{
  const scoped = (req,kind) => ({...req,slotInputs:{...req.slotInputs,
    "CCA-SLOT-47-4-SCOPE":{kind:"assessment",value:kind==="proved",basis:"제47조 적용 대상 검토서",reason:"대상 조항의 내용 및 효력 범위를 검토한 결과"}}});
  const downstream = (possible,value) => {
    const procedure = value === true ? true : "unknown";
    return {"4-SCOPE":possible,4:value,5:procedure,"5-FORUM":procedure};
  };
  for (const date of ["2024-12-02","2025-02-28"]) {
    const before = dates(limited,{convictionFinalDate:date});
    check(before,{"3-LIMIT":true,...downstream(false,false)});
    check(scoped(before,"proved"),downstream(false,false));
  }
  const next = dates(limited,{criminalActDate:"2024-12-01",
    convictionJudgmentDate:"2025-03-01",convictionFinalDate:"2025-03-01"});
  check(next,downstream(true,"unknown"));
  check(scoped(next,"proved"),downstream(true,true));
  check(scoped(next,"disproved"),downstream(true,false));
  check(dates(next,{convictionJudgmentDate:"2025-02-27"}),downstream(true,"unknown"));
  check(dates(next,{convictionJudgmentDate:"2025-03-02"}),downstream(false,false));
  check(scoped(dates(next,{priorConstitutionalityDate:undefined}),"proved"),downstream("unknown","unknown"));
  check(facts(base,{priorConstitutionality:undefined}),downstream("unknown","unknown"));
  check(scoped(base,"disproved"),downstream(true,true));
  check(facts(next,{finalConvictionBasedOnReviewedNorm:false}),downstream(false,false));
});

test("direct criminal retrial jurisdiction requires a dated application and the original court",()=>{
  const row = (date,extra) => {
    const request = {timeline:{asOf:"2026-10-03",events:{retrialRequestDate:date}},
      facts:{ordinaryCriminalRetrial:true,isOriginalJudgmentCourt:true,...extra}};
    return evaluate(request).rules["RULE-CPA-423"];
  };
  assert.equal(row(undefined).epistemic,"unknown");
  assert.equal(row("2026-10-04").epistemic,"false");
  assert.equal(row("2026-10-02",{isOriginalJudgmentCourt:false}).epistemic,"false");
  assert.equal(row("2026-10-02",{ordinaryCriminalRetrial:false}).epistemic,"false");
  assert.equal(row("2004-10-15"),undefined);
  assert.equal(row("2004-10-16").epistemic,"true");
  assert.equal(row("2024-02-12").epistemic,"true");
  assert.equal(row("2024-02-13").epistemic,"true");
});

test("a particular motion can be heard when the claimed ground fails or remains disputed",()=>{
  const denied = facts(limited,{finalConvictionBasedOnReviewedNorm:false,ordinaryCriminalRetrial:false});
  const withProcedure = (req,kind) => ({...req,slotInputs:{...req.slotInputs,
    "CCA-SLOT-47-5-PROCEDURE":{kind:"assessment",value:kind==="proved",basis:"제47조 적용 대상 검토서",reason:"대상 조항의 내용 및 효력 범위를 검토한 결과"}}});
  check(denied,{4:false,"5-REQUEST":true,5:"unknown","5-FORUM":"unknown"});
  check(withProcedure(denied,"disproved"),{4:false,5:false,"5-FORUM":false});
  const inScope = withProcedure(denied,"proved");
  check(inScope,{4:false,"5-REQUEST":true,5:true,"5-FORUM":true});
  check(withProcedure(limited,"proved"),{4:"unknown",5:true,"5-FORUM":true});
  check(facts(inScope,{isOriginalJudgmentCourt:false}),{5:true,"5-FORUM":false});
  check(facts(inScope,{constitutionalRetrialRequested:false}),{"5-REQUEST":false,5:false,"5-FORUM":false});
  check(dates(inScope,{retrialRequestDate:undefined}),{"5-REQUEST":"unknown","5-FORUM":"unknown"});
  check(dates(inScope,{retrialRequestDate:"2026-10-04"}),{"5-REQUEST":false,"5-FORUM":false});
  const joint = check(facts(withProcedure(denied,"disproved"),{ordinaryCriminalRetrial:true}),
    {4:false,5:false,"5-FORUM":false});
  assert.equal(joint.rules["RULE-CPA-423"].epistemic,"true");
  for(const date of ["2026-06-30","2026-07-01","2026-10-02"]) {
    check(dates(inScope,{unconstitutionalityDate:"2026-04-01",retrialRequestDate:date}),{"5-FORUM":true});
  }
});

test("a rejected ground is insufficient for dismissal and a duty is insufficient for a repeat bar",()=>{
  const motion = JSON.parse(readFileSync("tests/vectors/constitutional_court_act.json"))
    .find(v=>v.vectorId==="CCA_47_FILED_CONTESTED").request;
  const due = facts(motion,{retrialMeritsDecisionDue:true,retrialCourtFoundNoReason:true});
  const dismissal = "5-DISMISS-APPLIED";
  const bar = "5-REPEAT-APPLIED";
  check(motion,{4:false,"5-FORUM":true,[dismissal]:"unknown",[bar]:"unknown"});
  check(due,{4:false,[dismissal]:true,[bar]:"unknown"});
  for (const key of ["retrialMeritsDecisionDue","retrialCourtFoundNoReason","isOriginalJudgmentCourt"]) {
    check(facts(due,{[key]:false}),{[dismissal]:false});
    check(facts(due,{[key]:undefined}),{[dismissal]:"unknown"});
  }
  const repeat = JSON.parse(readFileSync("tests/vectors/constitutional_court_act.json"))
    .find(v=>v.vectorId==="CCA_47_REPEATED").request;
  const same = "CPA-SLOT-434-2-SAME";
  const answer = repeat.slotInputs[same];
  const why = value => ({...repeat,slotInputs:{...repeat.slotInputs,[same]:value}});
  for (const kind of ["proved","disproved","unproven"]) {
    const evidence = {kind,std:"highProbability",...kind==="unproven" && {burdenBearer:"court"}};
    assert.equal(evaluate(why(evidence)).error,"wrong slot input kind: "+same);
  }
  for (const wrong of [{...answer,basis:""}, {...answer,burdenBearer:"court"}])
    assert.ok(evaluate(why(wrong)).error);
  for (const [value,expected] of [[answer,true],[undefined,"unknown"],["undecided","unknown"],
      [{...answer,value:false,reason:"앞선 결정에서 판단하지 않은 사유임"},false]]) {
    const applied = check(why(value),{[bar]:expected,[dismissal]:false});
    const direct = check(facts(why(value),{ordinaryCriminalRetrial:true,constitutionalRetrialRequested:false}),
      {[bar]:false,[dismissal]:false});
    for (const [row,id] of [[direct,"RULE-CPA-434-2"],[applied,"RULE-CCA-47-"+bar]]) {
      for (const layer of ["epistemic","adjudicative","pleadingClosure"])
        assert.equal(row.rules[id][layer],String(expected));
      if (expected === "unknown") continue;
      const path = row.judgments.flatMap(j=>j.paths).find(p=>p.rule===id);
      const ref = path.evidenceReferences.find(e=>e.reference.key===same).reference;
      assert.deepEqual([ref.kind,ref.basis,ref.reason],["assessment",value.basis,value.reason]);
      assert.equal(ref.riskFallsOn,undefined);
      assert.equal(ref.requiredStandard,undefined);
    }
  }
  check({...repeat,timeline:{...repeat.timeline,disclosed:{[same]:"2026-12-16"}}},{[bar]:"unknown"});
  check(facts(repeat,{effectiveReasonDismissal:false}),{[bar]:false});
  check(facts(repeat,{effectiveReasonDismissal:undefined}),{[bar]:"unknown"});
  check(dates(repeat,{retrialDismissalDate:"2026-10-01"}),{[bar]:false});
  check(dates(repeat,{retrialDismissalDate:"2026-12-16"}),{[bar]:false});
  check(dates(repeat,{retrialDismissalDate:undefined}),{[bar]:"unknown"});
  const actual = evaluate(facts(due,{ordinaryCriminalRetrial:true,constitutionalRetrialRequested:false}));
  assert.equal(actual.rules["RULE-CPA-434-1"].epistemic,"true");
  assert.equal(actual.rules["RULE-CPA-434-2"].epistemic,"unknown");
});

function review(req,source="CA-ART-9",statute="KR-LAW-CRIMINAL-ACT",bound=source??statute) {
  return {...req,normReview:{statuteId:statute,...source && {sourceId:source}},
    grounding:{scope:"docket-1",profile:"constitutionalReview",bindings:[
      ["decision","action","D"],["reviewedNorm","scope",bound],["body","party","K"],
      ["originalCourt","party","C"],["conviction","action","V"],["retrial","action","R"]
    ].map(([role,kind,id])=>({role,kind,id}))}};
}
test("an ordinary stipulation unrelated to the decision still excludes a review record",()=>{
  const req = {...ordinary, stipulatedJudgments:[{key:{kind:"institutionalFact",
    predicateId:"cpa_325_case_not_criminal",args:["defendant","chargedFacts"]}, value:"false"}]};
  assert.equal(evaluate(req).error,undefined);
  assert.equal(evaluate(review(req)).error,"stipulated review judgment");
});

test("a single process keeps authority, source and commencement tied to each review",()=>{
  const first = review(ordinary);
  const earlier = review(dates(ordinary,{unconstitutionalityDate:"2026-09-02"}));
  const altered = patch => ({...first,normReview:{...first.normReview,...patch}});
  const requests = [
    first,
    review(facts(dates(ordinary,{unconstitutionalityDate:"2026-09-02"}),{normDeclaredUnconstitutional:false})),
    {...first,timeline:{...first.timeline,recorded:{unconstitutionalityDate:"2026-10-04"}}},
    altered({sourceId:"CA-ART-13"}), altered({sha256:"replaced"}),
    altered({producer:"RULE-CCA-47-3"}), altered({boundary:"2026-09-02"}),
    earlier, first,
  ];
  const result = execFileSync(cli,["eval"],{
    input:requests.map(r=>JSON.stringify(r)).join("\n")+"\n", encoding:"utf8",maxBuffer:32e6
  }).trim().split(/\r?\n/).map(line=>JSON.parse(line));
  assert.equal(result.length,requests.length);
  assert.equal(result[0].normReview.boundary,"2026-09-30");
  for(const rejected of result.slice(1,-2)) {
    assert.ok(rejected.error);
    assert.equal(rejected.normReview,undefined);
  }
  assert.equal(result.at(-2).normReview.boundary,"2026-09-02");
  assert.deepEqual(result.at(-1).normReview,result[0].normReview);
});

test("a hypothetical loss closes only the reviewed edition on its own anchor",()=>{
  const req = facts(dates(ordinary,{criminalActDate:"2026-09-30"}),{completedAgeAtActYears:13});
  const before = evaluate(req);
  assert.equal(before.rules["RULE-CA-9"].epistemic,"true");
  const applied = evaluate(review(req));
  assert.equal(applied.error,undefined);
  assert.equal(applied.normReview.producer,"RULE-CCA-47-2");
  assert.equal(applied.normReview.editions[0].untilExclusive,"2026-09-30");
  assert.equal(applied.rules["RULE-CA-9"],undefined);
  assert.ok(applied.rules["RULE-CA-13"]);
  const earlier = evaluate(review(dates(req,{criminalActDate:"2026-09-29"})));
  assert.equal(earlier.rules["RULE-CA-9"].epistemic,"true");
  assert.equal(evaluate(req).rules["RULE-CA-9"].epistemic,"true");
});

test("constitutional cutoffs use inception or the calendar day after the earlier decision",()=>{
  for (const [d,count] of [["2025-02-28",true],["2025-03-01",false]]) {
    const req = facts(dates(limited,{criminalActDate:d}),{completedAgeAtActYears:13});
    const row=evaluate(review(req));
    assert.equal(row.error,undefined);
    assert.equal(row.normReview.editions[0].untilExclusive,"2025-03-01");
    assert.equal(Boolean(row.rules["RULE-CA-9"]),count);
  }
  const row=evaluate(review(dates(base,{criminalActDate:"2023-05-21"})));
  assert.equal(row.normReview.editions[0].untilExclusive,"2021-12-09");
  assert.equal(row.rules["RULE-CA-9"],undefined);
  assert.ok(evaluate(review(base,null)).normReview.editions.length>1);
});

test("review fails closed on wrong target, unavailable authority and contradictory records",()=>{
  for(const req of [review(base,"wrong"),review(base,"CA-ART-9","KR-LAW-CRIMINAL-ACT","CA-ART-13"),
    review({...base,slotInputs:{}}),review(facts(base,{priorConstitutionality:true})),
    review(dates(base,{priorConstitutionalityDate:"2025-02-01"})),
    review(dates(limited,{priorConstitutionalityDate:"2026-10-01"})),
    review(facts(base,{normDeclaredUnconstitutional:false})),
    review(base,null,"KR-LAW-CONSTITUTIONAL-COURT-ACT"),
    {...review(base),normReview:{...review(base).normReview,until:"2001-01-01"}}]){
    assert.ok(evaluate(req).error);
  }
});

test("withdrawn proof rules cannot turn a missing assessment into a duty to acquit",()=>{
  const req=facts(dates(base,{criminalActDate:"2026-08-15"}),{
    criminalMeritsDecisionDue:true,chargedFactsBasedOnEvidence:true
  });
  for(const id of ["CPA-ART-307-1","CPA-ART-307-2"]) {
    for(const proved of [false,true]) {
      const row=review(req,id,"KR-LAW-CRIMINAL-PROCEDURE-ACT");
      row.slotInputs={...req.slotInputs,...proved && {"CPA-SLOT-307-2-CHARGED-FACTS":{kind:"proved",std:"beyondReasonableDoubt"}}};
      const answer=evaluate(row);
      assert.equal(answer.error,undefined);
      assert.equal(answer.rules["RULE-CPA-325"].epistemic,"unknown");
      assert.notEqual(answer.rules["RULE-CPA-325"].pleadingClosure,"true");
    }
  }
});

test("a review cannot borrow distribution identities or alias separate acts",()=>{
  const row=review(base);
  for(const key of ["scope","roleBindings","id"])assert.ok(evaluate({...row,[key]:"x"}).error);
  assert.ok(evaluate({relations:[row],openWorld:false}).error);
  const duplicate=review(base);
  for(const a of duplicate.grounding.bindings) if(a.kind==="action") a.id="D";
  assert.ok(evaluate(duplicate).error);
});

test("reviewing an independent source in the same Act cannot displace the decision authority", ()=>{
  const act="KR-LAW-CONSTITUTIONAL-COURT-ACT";
  const independent=evaluate(review(base,"CCA-ART-47-1",act));
  assert.equal(independent.error,undefined);
  assert.equal(rule(independent,1),undefined);
  assert.equal(rule(independent,3).epistemic,"true");
  for(const n of [2,3]) assert.ok(evaluate(review(base,"CCA-ART-47-"+n,act)).error);
});

test("a dated review binds the same statute, source and commencement at both ports",()=>{
  const statute="KR-LAW-CRIMINAL-ACT", from="2021-12-09";
  function dated(source,editionFrom,identity=JSON.stringify([statute,source,editionFrom])){
    const req=review(limited,source,statute,identity);
    req.normReview.editionFrom=editionFrom;
    return req;
  }
  for(const source of ["CA-ART-9",null]){
    const row=evaluate(dated(source,from));
    assert.equal(row.error,undefined);
    assert.equal(row.normReview.boundary,"2025-03-01");
    assert.ok(row.normReview.editions.length>0);
    for(const ed of row.normReview.editions) {
      assert.equal(ed.fromInclusive,from);
      assert.equal(ed.untilExclusive,"2025-03-01");
      if(source)assert.equal(ed.sourceId,source);
    }
  }
  for(const req of [dated("CA-ART-9","2021-12-10"),dated("CA-ART-9","2021-02-29"),
    dated("CA-ART-9",null),dated("CA-ART-9",from,"CA-ART-9"),
    dated("CA-ART-9",from,JSON.stringify([statute,"CA-ART-13",from])),
    dated("CA-ART-9",from,JSON.stringify([statute,"CA-ART-9","2021-12-10"]))])
    assert.ok(evaluate(req).error);
});

test("legal character, limited reach and procedural scope cannot be settled by proof grades",()=>{
  for (const id of ["CCA-SLOT-47-PENAL","CCA-SLOT-47-4-SCOPE","CCA-SLOT-47-5-PROCEDURE"]) {
    for (const evidence of [{kind:"proved",std:"primaFacie"},{kind:"unproven",burdenBearer:"applicant",std:"highProbability"}]) {
      const result=evaluate({...base,slotInputs:{[id]:evidence}});
      assert.equal(result.error,"wrong slot input kind: "+id);
    }
  }
  check({...base,slotInputs:{"CCA-SLOT-47-PENAL":"undecided"}},{2:"unknown",3:"unknown"});
});
