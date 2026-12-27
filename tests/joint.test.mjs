import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";

const binary = process.platform === "win32" ? ".exe" : "";
function run(cases, cli = false) {
  const input = cases.map(c => JSON.stringify(c)).join("\n") + "\n";
  const program = cli ? "rust/target/debug/lexctl" : "lean/.lake/build/bin/lexkernel";
  return execFileSync(program + binary, cli ? ["eval"] : [], {input,encoding:"utf8",maxBuffer:64*1024*1024})
    .trim().split(/\r?\n/).map(line => JSON.parse(line));
}
const action = ["motion","impeachmentMotion","bill","justiceAppointment"];
const scope = ["office","justiceSeat","actingTerm"];
function row(profile, name, values, facts = {}, events = {}, rosters = {}) {
  const bindings = Object.entries(values).map(([role,id]) => ({
    role,id,kind:action.includes(role) ? "action" : scope.includes(role) ? "scope" : "party"
  }));
  return {grounding:{profile,scope:name,bindings},facts,timeline:{events},rosters};
}
const session = (...joint) => ({openWorld:false,timeline:{asOf:"2026-02-28"},joint});
const roster = (...classes) => ({
  openWorld:false,rows:classes.map((c,i) => ({id:"member-" + i,class:c,included:true}))
});
const vote = (motion, passage = true) => row("assembly","vote-"+motion,{assembly:"A",motion},
  {assemblyOrdinaryVote:true},{billVoteDate:"2026-02-01"},
  {assemblyMembers:roster("yes","no",passage ? "yes" : "no")});
const bill = (bill, day = "2026-02-10", promulgator = "P") =>
  row("legislation","law-"+bill,{assembly:"A",bill,government:"G",incumbent:"P",promulgator,returningOfficer:"P"},
    {assemblyMotionIsBill:true,noBillReturnWithin15Days:true,billPromulgatedBySpeaker:false,noSpecialCommencement:true},
    {billGovernmentReceiptDate:"2026-02-02",billPromulgationDate:day});
const violation = {kind:"assessment",value:true,basis:"헌법 제65조 제1항 및 제7조 제1항",
  reason:"가정된 행위에서 공익을 배제하고 전적으로 사익을 추구해 공무원의 헌법상 의무를 위반함"};
const suspension = value => ({kind:"assessment",value,basis:"헌법 제65조 제3항 및 제71조",
  reason:value?"이 소추에서 정지된 직위에 기초한 대행에도 정지가 미침":"이 소추의 정지는 본래 직무에 한정됨"});
function motion(id, officer = "P", date = "2026-02-10", office = "presidency") {
  const q = row("impeachment","case-"+id,{assembly:"A",impeachmentMotion:id,officer,office,constitutionalCourt:"CC"},
    {impeachmentStillPending:true,otherImpeachableOfficer:true},
    {impeachmentVoteDate:"2026-02-03",impeachmentServiceDate:date},
    {impeachmentMembers:roster("signedYes","signedYes","unsignedOther")});
  q.slotInputs = {"KR-SLOT-65-1-VIOLATION":violation};
  return q;
}
const appoint = (id, day = "2026-02-10", appointer = "P") =>
  row("appointment","appoint-"+id,{incumbent:"P",appointer,candidate:id,justiceSeat:"seat-"+id,
    justiceAppointment:"act-"+id,constitutionalCourt:"CC"},
    {justiceCandidateQualified:true,justiceSeatAvailable:true,justiceAppointmentRecorded:true,justiceElectedByAssembly:true},
    {justiceAppointmentDate:day},{justiceSeats:roster("assemblyCandidate")});
const key = (s,k) => JSON.stringify([s,k]);
function status(q,s,k) {
  assert.equal(q.error,undefined);
  const id = key(s,k);
  assert.ok(q.rules[id],id);
  return q.rules[id].pleadingClosure;
}
const published = (q,id) => status(q,"law-"+id,"RULE-KR-53-1-PUBLISH");
const appointed = (q,id) => status(q,"appoint-"+id,"RULE-KR-111-2-EXERCISE");

test("one program uses the exact vote, service and office at each bill and appointment", () => {
  const input = session(
    vote("B"),bill("B"),vote("C",false),bill("C","2026-02-07"),
    vote("D"),bill("D","2026-02-08"),appoint("J"),appoint("K","2026-02-09"),
    motion("1","P","2026-02-14"),motion("2"),motion("3","Q","2026-02-04")
  );
  const [q] = run([input],true);
  assert.equal(q.error,undefined);
  for (const key of ["jointSlots","proofSlotIds","admittedObservations","relationSupport"]) {
    assert.ok(!(key in q));
  }
  assert.equal(q.instances.length,input.joint.length);
  assert.equal(published(q,"B"),"false");
  assert.equal(status(q,"law-B","RULE-KR-53-1"),"true");
  assert.equal(status(q,"law-C","RULE-KR-53-1"),"false");
  assert.equal(published(q,"C"),"false");
  assert.equal(published(q,"D"),"true");
  assert.equal(appointed(q,"J"),"false");
  assert.equal(appointed(q,"K"),"true");
  const duty = s => q.obligations.find(o => o.rule === key(s,"RULE-KR-111-3-DUTY"));
  assert.equal(duty("appoint-J").outstanding,"true");
  assert.equal(duty("appoint-K").outstanding,"false");
  for (const id of ["J","K"]) {
    const entry=duty("appoint-"+id);
    assert.equal(entry.objectId,"seat-"+id);
    assert.deepEqual(entry.duty.scopes[0].instance,["appoint-"+id,"act-"+id]);
    assert.equal(entry.performances[0].path.rule,key("appoint-"+id,"RULE-KR-111-2-EXERCISE"));
    for (const layer of Object.values(entry.layers)) {
      assert.equal(layer.outstanding,id === "J" ? "true" : "false");
      assert.deepEqual(layer.performances[0].path,entry.performances[0].path);
      assert.equal(layer.performances[0].occurred,id === "J" ? "2026-02-10" : "2026-02-09");
    }
  }
  for (const id of ["B","C","D"]) {
    const entry=q.obligations.find(o=>o.rule===key("law-"+id,"RULE-KR-53-1"));
    assert.equal(entry.objectId,id);
    assert.deepEqual(entry.duty.scopes[0].instance,["law-"+id,id]);
    for (const act of [...entry.performances,...entry.releases])
      assert.deepEqual(act.path.key.args[1].slice(1),["caseScope","scope","law-"+id,"bill","action",id]);
  }
  const path = q.judgments.flatMap(j => j.paths).find(p => p.rule === key("law-B","RULE-KR-53-1-PUBLISH"));
  assert.equal(path.applicableContext.exerciseAt,"2026-02-10");
  assert.deepEqual(path.sourceReferences,["KR-ART-53-1"]);
  const served = path.premises.filter(p => p.producer?.includes("RULE-NA-134-2"));
  assert.deepEqual(new Set(served.map(p => p.producer)),new Set(["1","2"].map(id => key("case-"+id,"RULE-NA-134-2"))));
  const pass = q.judgments.flatMap(j => j.paths).find(p => p.rule === key("law-B","RULE-KR-53-1"));
  assert.ok(pass.premises.some(p => p.key.args[1]?.[3] === "vote-B"));
  assert.equal(q.rules[key("case-2","RULE-KR-65-1")].callerSlotDependent,true);
  assert.equal(q.rules[key("case-2","RULE-KR-65-2")].callerSlotDependent,false);
});

test("one changed vote or disclosed service changes exactly the linked exercises", () => {
  const c = session(vote("B"),bill("B"),appoint("J"),motion("1"));
  const future = structuredClone(c);
  future.joint[3].timeline.recorded = {impeachmentServiceDate:"2026-03-01"};
  const failed = structuredClone(c);
  failed.joint[3].rosters.impeachmentMembers = roster("signedYes","unsignedOther","unsignedOther");
  const [base,unknown,free,foreign,other,permuted] = run([
    c,future,failed,session(vote("B"),bill("B"),motion("1","Q")),
    session(appoint("J"),motion("1","P","2026-02-08","differentOffice")),
    session(...c.joint.toReversed())
  ]);
  for(const q of [base,permuted]) {
    assert.equal(published(q,"B"),"false");
    assert.equal(appointed(q,"J"),"false");
  }
  assert.equal(published(unknown,"B"),"unknown");
  assert.equal(appointed(unknown,"J"),"unknown");
  assert.equal(published(free,"B"),"true");
  assert.equal(appointed(free,"J"),"true");
  assert.equal(published(foreign,"B"),"true");
  assert.equal(appointed(other,"J"),"true");
});

test("an acting term is a dated producer shared by authorized acts only", () => {
  const term = row("actingPresidency","term",{president:"P",substitute:"S",actingTerm:"t"},
    {presidencyVacant:true,substituteIsPrimeMinister:true,primeMinisterAvailable:true},
    {actingPresidencyStart:"2026-02-06",actingPresidencyEnd:"2026-02-12"});
  const b = bill("B","2026-02-10","S");
  b.facts["promulgate_law.inActingScope"] = true;
  const j = appoint("J","2026-02-12","S");
  j.facts["appoint_constitutional_justice.inActingScope"] = true;
  const c = session(vote("B"),b,j,term,motion("1"),appoint("K"));
  const later = structuredClone(c);
  later.joint[3].timeline.evidenceFrom = {primeMinisterAvailable:"2026-02-08"};
  const [q,late] = run([c,later]);
  assert.equal(published(q,"B"),"true");
  assert.equal(appointed(q,"J"),"false");
  assert.equal(appointed(q,"K"),"false");
  assert.equal(published(late,"B"),"unknown");
});

test("the caller cannot spoof a producer, override a join, or supply evidence in another row", () => {
  const wrong = vote("B");
  wrong.grounding.bindings[0].id = "other";
  const badType = bill("B");
  badType.grounding.bindings[1].kind = "party";
  const localVote = bill("B");
  localVote.timeline.events.billVoteDate = "2026-02-03";
  const hidden = appoint("J");
  hidden.facts.justiceAppointmentByImpeachedOfficer = false;
  const forged = motion("1");
  forged.facts.impeachingPresident = false;
  const bad = [
    session(),{...session(vote("B")),openWorld:true},session(bill("B")),session(wrong,bill("B")),
    session(vote("B"),badType),session(vote("B"),localVote),session(vote("B"),vote("B")),
    session(hidden,motion("1")),session(forged),session(appoint("J","2026-02-12","stranger")),
    session({...vote("B"),ruleIds:["RULE-KR-49-PASS"]}),{...session(vote("B")),relations:[]},
    session({...vote("B"),stipulatedJudgments:[]}),session({...appoint("J"),slotInputs:{"KR-SLOT-65-1-VIOLATION":violation}})
  ];
  for (const q of run(bad)) assert.ok(q.error,"accepted malformed joint input");
});

test("each substitute faces every linked suspension with the burden local to that motion", () => {
  const term = row("actingPresidency","term",{president:"P",substitute:"S",actingTerm:"t"},
    {presidencyVacant:true,substituteIsPrimeMinister:true,primeMinisterAvailable:true},
    {actingPresidencyStart:"2026-02-06",actingPresidencyEnd:"2026-02-12"});
  const j = appoint("J","2026-02-10","S");
  j.facts["appoint_constitutional_justice.inActingScope"] = true;
  const first = motion("1","S","2026-02-07","minister");
  const second = motion("2","S","2026-02-09","other");
  first.slotInputs["KR-SLOT-71-SUSPENSION"] = suspension(false);
  second.slotInputs["KR-SLOT-71-SUSPENSION"] = suspension(true);
  const [free,barred] = run([session(j,term,first),session(j,term,first,second)]);
  assert.equal(appointed(free,"J"),"true");
  assert.equal(appointed(barred,"J"),"false");
});

test("seat and candidate remain in the duty and grant across repeated scope labels", () => {
  const j = appoint('J]["');
  const k = structuredClone(j);
  k.grounding.bindings.find(a => a.role === "justiceSeat").id = "other";
  const [a,b] = run([session(j),session(k)]);
  const s = j.grounding.scope;
  for (const id of ["RULE-KR-111-2-APPOINT","RULE-KR-111-3-DUTY"]) {
    assert.equal(status(a,s,id),"true");
    assert.notDeepEqual(a.rules[key(s,id)].effect,b.rules[key(s,id)].effect);
  }
});

test("an unbound office never aliases a literal party, and powers retain their own object", () => {
  const names = ["president",JSON.stringify(["role","president"])];
  const out = run(names.map(name => session(appoint(name))));
  for (const [i,q] of out.entries()) {
    const s = "appoint-"+names[i];
    assert.equal(appointed(q,names[i]),"true");
    const power = q.rules[key(s,"RULE-KR-111-2-APPOINT")].effect;
    assert.notEqual(power.actor,power.counterparty);
    assert.deepEqual(power.scopes[0].instance,[s,"act-"+names[i]]);
    assert.ok(power.qualifiers.some(([k,v]) => k === "binding.candidate" && v === names[i]));
  }
  const [a,b] = run([session(vote("B"),bill("B"),motion("B")),session(appoint("J"),motion("act-J"))]);
  for (const q of [a,b]) assert.match(q.error,/incompatible joint actions/);
});

test("a second candidate cannot claim a simultaneous or undisclosed alternative term", () => {
  const term = (id,substitute,start,end) => row("actingPresidency",id,{president:"P",substitute,actingTerm:id},
    {presidencyVacant:true,substituteIsPrimeMinister:true,primeMinisterAvailable:true},
    {actingPresidencyStart:start,actingPresidencyEnd:end});
  const s = term("s","S","2026-02-01","2026-02-10");
  const t = term("t","T","2026-02-10","2026-02-23");
  const x = term("x","T","2026-02-09","2026-02-23");
  const hidden = structuredClone(s);
  hidden.timeline.recorded = {actingPresidencyEnd:"2026-03-01"};
  const b = bill("B","2026-02-09","S");
  b.facts["promulgate_law.inActingScope"] = true;
  const j = appoint("J","2026-02-10","T");
  j.facts["appoint_constitutional_justice.inActingScope"] = true;
  const [valid,overlap,missing] = run([
    session(s,t,vote("B"),b,j),session(s,x,vote("B"),b,j),session(hidden,t,vote("B"),b,j)]);
  assert.equal(published(valid,"B"),"true");
  assert.equal(appointed(valid,"J"),"true");
  for (const problem of [overlap,missing]) assert.match(problem.error,/overlapping or undated/);
});

const court = (id = "CC") => row("court","inventory-"+id,{constitutionalCourt:id});
const setRole = (x,role,id) => {
  x.grounding.bindings.find(a => a.role === role).id = id;
  return x;
};
const bench = () => Array.from({length:9},(_,i) => {
  const x = appoint("J"+i);
  const route = Math.floor(i/3);
  x.rosters.justiceSeats = roster(["assemblyCandidate","chiefJusticeCandidate","residualCandidate"][route]);
  delete x.facts.justiceElectedByAssembly;
  x.facts[["justiceElectedByAssembly","justiceNominatedByChief","justiceChosenByPresident"][route]] = true;
  return x;
});
const full = q => status(q,"inventory-CC","RULE-KR-111-2");
const bounds = (q,id = "CC") => {
  assert.equal(q.error,undefined);
  const x = q.courtOccupancy.find(g => g.group === id);
  assert.equal(x.linkedLower,x.claims.filter(entry => entry.membership === "true").length);
  assert.ok(x.linkedLower <= x.linkedUpper);
  return [x.linkedLower,x.linkedUpper];
};
test("only an explicit inventory connects the named cohort to the registered composition rule", () => {
  const xs = bench();
  const x = structuredClone(xs);
  delete x[8].facts.justiceAppointmentRecorded;
  const y = structuredClone(xs);
  y[8].facts.justiceAppointmentRecorded = false;
  const [nine,doubt,eight,undeclared,empty] = run([
    session(court(),...xs),session(court(),...x),session(court(),...y),session(...xs),session(court())
  ],true);
  assert.deepEqual(bounds(nine),[9,9]);
  assert.equal(full(nine),"true");
  assert.equal(nine.rules[nine.courtOccupancy[0].observer].source,"KR-ART-111-2");
  assert.deepEqual(bounds(doubt),[8,9]);
  assert.equal(full(doubt),"unknown");
  assert.deepEqual(bounds(eight),[8,8]);
  assert.equal(full(eight),"false");
  assert.equal(undeclared.courtOccupancy[0].openWorld,true);
  assert.equal(undeclared.courtOccupancy[0].observer,null);
  assert.equal(full(empty),"false");
});
test("conflicting people, seats and route quotas never manufacture a full court", () => {
  const xs = bench();
  const sameSeat = structuredClone(xs);
  setRole(sameSeat[1],"justiceSeat","seat-J0");
  const samePerson = structuredClone(xs);
  setRole(samePerson[8],"candidate","J0");
  const oneRoute = xs.map((_,i) => appoint("J"+i));
  const extra = setRole(appoint("X"),"justiceSeat","seat-J0");
  const [seat,person,route,unsettled,other] = run([
    session(court(),...sameSeat),session(court(),...samePerson),session(court(),...oneRoute),
    session(court(),...xs,extra),session(court(),...xs,setRole(structuredClone(extra),"constitutionalCourt","CC2"))
  ]);
  for (const result of [seat,person]) {
    assert.deepEqual(bounds(result),[7,8]);
    assert.equal(full(result),"false");
    assert.equal(result.courtOccupancy[0].claims.filter(x => x.membership === "unknown").length,2);
  }
  assert.deepEqual(bounds(route),[0,3]);
  assert.equal(full(route),"false");
  assert.deepEqual(bounds(unsettled),[6,9]);
  assert.equal(full(unsettled),"unknown");
  assert.equal(full(other),"true");
  assert.deepEqual(bounds(other,"CC2"),[1,1]);
});
test("membership observes dated removal only for the same tribunal, person and seat", () => {
  const j = appoint("J","2026-02-01");
  const removed = motion("M","J","2026-02-04","seat-J");
  removed.facts.impeachmentGranted = true;
  removed.facts.justicesQualifiedAndAppointed = true;
  removed.rosters.constitutionalJustices = roster(...Array(6).fill("concur"));
  removed.timeline.events.impeachmentDecisionDate = "2026-02-12";
  const dismissed = structuredClone(removed);
  dismissed.facts.impeachmentGranted = false;
  const future = structuredClone(removed);
  future.timeline.recorded = {impeachmentDecisionDate:"2026-03-01"};
  const [yes,no,hidden,same,later,...wrong] = run([
    session(j,removed),session(j,dismissed),session(j,future),
    session(appoint("J","2026-02-12"),removed),session(appoint("J","2026-02-13"),removed),
    ...["officer","office","constitutionalCourt"].map(k => session(j,setRole(structuredClone(removed),k,"other")))
  ]);
  assert.deepEqual(bounds(yes),[0,0]);
  assert.equal(yes.courtOccupancy[0].claims[0].removal[0].producer,key("case-M","RULE-KR-65-4"));
  assert.deepEqual(bounds(no),[1,1]);
  assert.deepEqual(bounds(hidden),[0,1]);
  assert.equal(hidden.courtOccupancy[0].claims[0].removal[0].occurred,null);
  assert.deepEqual(bounds(same),[0,1]);
  assert.deepEqual(bounds(later),[1,1]);
  for (const result of wrong) assert.deepEqual(bounds(result),[1,1]);
});
test("exclusive end releases a seat, callers cannot overwrite observer evidence", () => {
  const early = appoint("J");
  early.timeline.events.justiceTermEnd = "2026-02-28";
  const late = setRole(appoint("K","2026-02-28"),"justiceSeat","seat-J");
  const [before,after] = run([{...session(early,late),timeline:{asOf:"2026-02-27"}},session(early,late)]);
  assert.deepEqual(bounds(before),[1,1]);
  assert.deepEqual(bounds(after),[1,1]);
  assert.deepEqual(after.courtOccupancy[0].claims.map(x=>x.membership),["false","true"]);
  const premature = structuredClone(late);
  premature.timeline.events.justiceAppointmentDate = "2026-02-27";
  const [disputed] = run([session(early,premature)]);
  assert.deepEqual(bounds(disputed),[0,1]);
  const wrong = structuredClone(early);
  wrong.timeline.events.justiceTermEnd = "2026-02-09";
  const bad = [
    session(wrong),session({...court(),facts:{justicesQualifiedAndAppointed:true}}),
    session({...court(),rosters:{constitutionalJustices:roster("concur")}}),
    session({...court(),timeline:{events:{justiceTermEnd:"2026-02-11"}}}),
    session(court(),{...court(),grounding:{...court().grounding,scope:"other"}})
  ];
  for (const result of run(bad)) assert.ok(result.error);
});

test("the same substitute may act again only within a separately supported term and outside every applicable suspension", () => {
  const term = (id,start,end) => row("actingPresidency",id,{president:"P",substitute:"S",actingTerm:id},
    {presidencyVacant:true,substituteIsPrimeMinister:true,primeMinisterAvailable:true},
    {actingPresidencyStart:start,actingPresidencyEnd:end});
  const s = term("s","2026-02-01","2026-02-10");
  const t = term("t","2026-02-13","2026-02-23");
  const act = (id,date) => {
    const x = appoint(id,date,"S");
    x.facts["appoint_constitutional_justice.inActingScope"] = true;
    return x;
  };
  const early = act("J","2026-02-09");
  const gap = act("K","2026-02-10");
  const late = act("L","2026-02-13");
  const unsupported = structuredClone(t);
  unsupported.facts.primeMinisterAvailable = false;
  const first = motion("M","S","2026-02-12","minister");
  const second = motion("N","S","2026-02-07","minister");
  first.slotInputs["KR-SLOT-71-SUSPENSION"] = suspension(true);
  second.slotInputs["KR-SLOT-71-SUSPENSION"] = suspension(false);
  const [yes,no,bar,reverse,holder] = run([session(s,t,early,gap,late),session(s,unsupported,early,gap,late),
    session(s,t,early,late,first,second),session(second,first,late,early,t,s),
    session(s,t,appoint("P1","2026-02-09"),appoint("P2","2026-02-10"),appoint("P3","2026-02-13"))]);
  for (const q of [yes,no,bar,reverse]) assert.equal(appointed(q,"J"),"true");
  for (const q of [yes,no]) assert.equal(appointed(q,"K"),"false");
  assert.equal(appointed(yes,"L"),"true");
  for (const q of [no,bar,reverse]) assert.equal(appointed(q,"L"),"false");
  assert.equal(appointed(holder,"P1"),"false");
  assert.equal(appointed(holder,"P2"),"true");
  assert.equal(appointed(holder,"P3"),"false");
});

test("joint impeachment rows cannot qualify proof grades as a legal conclusion",()=>{
  const requests = ["KR-SLOT-65-1-VIOLATION","KR-SLOT-71-SUSPENSION"].map(key=>{
    const q=motion("A");
    q.slotInputs[key]={kind:"proved",std:"beyondReasonableDoubt"};
    return session(vote("B"),bill("B"),appoint("J"),q);
  });
  for(const cli of [false,true]){
    const [valid,...invalid]=run([session(vote("B"),bill("B"),appoint("J"),motion("A")),...requests],cli);
    assert.equal(valid.error,undefined);
    for(const out of invalid)assert.match(out.error,/wrong slot input kind/);
  }
});
