import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const kernel = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const examples = JSON.parse(readFileSync("tests/vectors/republic_of_korea.json"));
const example = id => examples.find(v => v.vectorId === id).request;
const bill = example("KR_53_REVOTE");
const pending = example("KR_65_PENDING");
const decided = example("KR_113_REMOVAL");
const appointment = example("KR_71_APPOINT");
const roll = classes => ({openWorld:false,
  rows:classes.map((kind,i)=>({id:"m"+i,class:kind,included:true}))});
const patch = (req,{facts,events,asOf,rosters}={}) => ({
  ...req,facts:{...req.facts,...facts},rosters:{...req.rosters,...rosters},
  timeline:{asOf:asOf ?? req.timeline.asOf, events:{...req.timeline.events,...events}}
});
function check(req,expected) {
  const out = JSON.parse(execFileSync(cli,["eval"],{
    input:JSON.stringify(req)+"\n",encoding:"utf8",maxBuffer:4*1024*1024
  }));
  assert.equal(out.error,undefined);
  for (const [id,v] of Object.entries(expected)) {
    const r=out.rules[id.startsWith("RULE-") ? id : "RULE-KR-"+id];
    for (const layer of ["epistemic","adjudicative","pleadingClosure"])
      assert.equal(r[layer],String(v),id+" "+layer);
  }
  return out;
}

test("all combinations of sponsorship and votes up to five members, both thresholds",()=>{
  const requests=[], expected=[];
  for (const president of [false,true]) {
    for(let n=0;n<=5;n++) for(let s=0;s<=n;s++) for(let y=0;y<=n;y++) {
      const classes=Array.from({length:n},(_,i)=>(i<s?"signed":"unsigned")+(i<y?"Yes":"Other"));
      requests.push({...patch(pending,{
        facts:{impeachingPresident:president,otherImpeachableOfficer:true},
        rosters:{impeachmentMembers:roll(classes)}
      }),ruleIds:["RULE-KR-65-2"]});
      expected.push(president ? s>n/2 && y>=Math.ceil(2*n/3) : s>=Math.ceil(n/3) && y>n/2);
    }
  }
  const lines=execFileSync(kernel,["--fixture"],{
    input:requests.map(r=>JSON.stringify(r)).join("\n")+"\n",encoding:"utf8",maxBuffer:8*1024*1024
  }).trim().split(/\r?\n/);
  assert.equal(lines.length,182);
  lines.forEach((line,i)=>assert.equal(JSON.parse(line).rules["RULE-KR-65-2"].pleadingClosure,
    String(expected[i]),JSON.stringify(requests[i])));
});

test("prosecution, suspension, judgment, and removal are distinct",()=>{
  check(pending,{"65-1":"unknown","65-2":true,"65-3":true,"65-4":"unknown"});
  check(patch(pending,{facts:{impeachmentStillPending:undefined}}),{"65-3":"unknown"});
  check(patch(pending,{asOf:"2026-02-28"}),{"65-2":false,"65-3":false,"111-1-2":false});
  check(patch(pending,{rosters:{impeachmentMembers:{...pending.rosters.impeachmentMembers,
    openWorld:true}}}),{"65-2":"unknown","65-3":"unknown"});
  check(patch(decided,{asOf:"2026-05-31"}),{"65-3":true,"65-4":false});
  check(patch(decided,{facts:{impeachmentGranted:false}}),{"65-3":false,"113-1":true,"65-4":false});
  check(patch(decided,{events:{impeachmentDecisionDate:"2026-02-15"}}),{"65-4":false});
  check(patch(decided,{facts:{impeachmentGranted:undefined}}),{"113-1":true,"65-4":"unknown"});
  check(patch(decided,{facts:{impeachingPresident:false,otherImpeachableOfficer:false}}),
    {"65-1":false,"65-2":false,"111-1-2":false,"113-1":true,"65-4":false});
});

test("six concurrences are necessary, distinct from a complete court of nine",()=>{
  const court=(n,y)=>patch(decided,{rosters:{constitutionalJustices:
    roll(Array.from({length:n},(_,i)=>i<y?"concur":"other"))}});
  check(court(9,5),{"111-2":true,"113-1":false,"65-4":false});
  check(court(9,6),{"111-2":true,"113-1":true,"65-4":true});
  check(court(8,6),{"111-2":false,"113-1":true});
  check(court(10,9),{"111-2":false,"113-1":false});
  const swing=court(9,6);
  swing.rosters.constitutionalJustices.rows[5].included=null;
  check(swing,{"111-2":"unknown","113-1":"unknown","65-4":"unknown"});
  check(patch(decided,{facts:{justicesQualifiedAndAppointed:false}}),{"113-1":false});
});

test("a single ordinary motion cannot be both a bill and consent to appointment",()=>{
  const consent=patch(bill,{events:{courtPresidentConsentDate:"2026-03-01"},facts:{assemblyMotionIsBill:false,courtPresidentConsentMotion:true,
    courtPresidentIsJustice:true,justiceCandidateQualified:true,justiceSeatAvailable:true,
    justiceElectedByAssembly:true},rosters:{justiceSeats:roll(["assemblyCandidate"])}});
  check(consent,{"111-4":true,"111-2-APPOINT":true,"53-1":false});
  check(patch(consent,{events:{courtPresidentConsentDate:undefined}}),{"111-4":"unknown"});
  for(const date of ["1988-02-24","2026-03-20"])
    check(patch(consent,{events:{courtPresidentConsentDate:date}}),{"111-4":false});
  check(patch(consent,{facts:{assemblyOrdinaryVote:false}}),{"111-4":false});
  check(patch(consent,{facts:{justiceElectedByAssembly:false,courtPresidentIsJustice:false}}),
    {"111-2-APPOINT":false,"111-4":false});
  check(patch(consent,{facts:{assemblyMotionIsBill:true}}),{"111-4":false,"53-1":false});
});

test("a timely whole return survives the deadline, while the present window closes",()=>{
  check(patch(bill,{asOf:"2026-03-16"}),{"53-2-POWER":true,"53-2":false,"53-4":false});
  check(patch(bill,{asOf:"2026-03-17"}),{"53-2-POWER":true,"53-2":true,"53-4-DUTY":true});
  check(bill,{"53-2-POWER":false,"53-2":true,"53-4":true,"53-5":false,"53-6":true});
  for (const date of ["2026-03-01","2026-03-18"]) {
    check(patch(bill,{events:{billReturnDate:date}}),{"53-2":false,"53-4":false});
  }
  for (const k of ["billReturnPartial","billReturnAmended"])
    check(patch(bill,{facts:{[k]:true}}),{"53-3":true,"53-2":false,"53-4":false,"53-5":false});
  check(patch(bill,{events:{billGovernmentReceiptDate:undefined}}),{"53-2":"unknown","53-4":"unknown"});
  check(patch(bill,{rosters:{billRevoteMembers:roll(["yes","yes","no","abstain"])}}),
    {"53-4":false});
  check(patch(bill,{rosters:{billRevoteMembers:roll(["yes","yes","absent","absent"])}}),
    {"53-4":false});
  check(patch(bill,{facts:{billRevoteSameText:false}}),{"53-4":false});
  check(patch(bill,{facts:{assemblyOrdinaryVote:false}}),{"53-1":false,"53-4":false});
});

test("receipt, order, elapsed days, leap year and weekend are checked from events",()=>{
  check(patch(bill,{asOf:"2026-03-01"}),{"53-1":false,"53-2-POWER":false});
  check(patch(bill,{events:{billVoteDate:"2026-03-03"}}),{"53-1":false,"53-2":false});
  check(patch(bill,{events:{billVoteDate:undefined}}),{"53-1":"unknown","53-2":"unknown"});
  check(patch(bill,{events:{billReturnDate:undefined}}),{"53-2":"unknown","53-5":"unknown"});
  check(patch(bill,{asOf:"2026-03-02",events:{billReturnDate:"2026-03-02"}}),
    {"53-1":true,"53-2-POWER":true,"53-2":true});
  // February 15 + 15 days in 2024 is March 1. No deadline input is supplied.
  const leap=patch(bill,{asOf:"2024-03-01",events:{
    billVoteDate:"2024-02-14",billGovernmentReceiptDate:"2024-02-15",billReturnDate:"2024-03-01"}});
  check(leap,{"53-2-POWER":true,"53-2":true});
  check(patch(leap,{asOf:"2024-03-02",events:{billReturnDate:"2024-03-02"}}),
    {"53-2-POWER":false,"53-2":false});
  // A Saturday deadline does not roll over to Monday.
  const sat=patch(bill,{asOf:"2026-03-21",events:{billGovernmentReceiptDate:"2026-03-06",
    billReturnDate:"2026-03-21"}});
  check(sat,{"53-2-POWER":true,"53-2":true});
  check(patch(sat,{asOf:"2026-03-22",events:{billReturnDate:"2026-03-22"}}),
    {"53-2-POWER":false,"53-2":false});
});

test("presidential promulgation on day fifteen takes effect after twenty full days",()=>{
  const law=patch(bill,{asOf:"2026-04-07",events:{billPromulgationDate:"2026-03-17",
    billReturnDate:undefined,billRevoteDate:undefined},facts:{billPromulgatedBySpeaker:false,
      noBillReturnWithin15Days:true,billReturnedWithWrittenObjection:false,noSpecialCommencement:true}});
  check(law,{"53-5":false,"53-7":true});
  check(patch(law,{asOf:"2026-04-06"}),{"53-7":false});
  check(patch(law,{facts:{noSpecialCommencement:undefined}}),{"53-7":"unknown"});
  check(patch(law,{events:{billPromulgationDate:undefined}}),{"53-7":"unknown"});
  check(patch(law,{events:{billPromulgationDate:"2026-03-01"}}),{"53-7":false});
  check(patch(law,{facts:{noBillReturnWithin15Days:undefined}}),{"53-7":"unknown"});
});

test("silence requires both omissions, the speaker waits for a separate deadline",()=>{
  const silent=patch(bill,{events:{billReturnDate:undefined,billRevoteDate:undefined},facts:{billReturnedWithWrittenObjection:false,
    noBillReturnWithin15Days:true,noBillPublicationWithin15Days:true,
    noPresidentialPublicationWithin5Days:true}});
  check(patch(silent,{asOf:"2026-03-17"}),{"53-5":false});
  check(patch(silent,{asOf:"2026-03-18"}),{"53-5":true,"53-6":true});
  check(patch(silent,{facts:{noBillReturnWithin15Days:undefined}}),{"53-5":"unknown"});
  check(patch(silent,{facts:{noBillPublicationWithin15Days:undefined}}),{"53-5":"unknown"});
  check(patch(silent,{asOf:"2026-03-23"}),{"53-6-SPEAKER":false});
  check(patch(silent,{asOf:"2026-03-24"}),{"53-6-SPEAKER":true});
  const promulgated=patch(silent,{asOf:"2026-04-14",events:{billPromulgationDate:"2026-03-24"},
    facts:{billPromulgatedBySpeaker:true,noSpecialCommencement:true}});
  check(promulgated,{"53-5":true,"53-6-SPEAKER":true,"53-7":true});
  check(patch(promulgated,{asOf:"2026-04-13"}),{"53-7":false});
  check(patch(promulgated,{events:{billPromulgationDate:"2026-03-23"}}),
    {"53-5":true,"53-6-SPEAKER":false,"53-7":false});
  check(patch(silent,{asOf:"2026-03-24",events:{billPromulgationDate:"2026-03-16"}}),
    {"53-5":false,"53-6-SPEAKER":false});
});

test("confirmation, renewed transfer, promulgation and default commencement",()=>{
  const law=patch(bill,{asOf:"2026-04-16",events:{
    confirmedBillReceiptDate:"2026-03-20",
    billPromulgationDate:"2026-03-26"},
    facts:{noPresidentialPublicationWithin5Days:true,billPromulgatedBySpeaker:true,
      noSpecialCommencement:true}});
  check(patch(law,{asOf:"2026-03-25"}),{"53-6-SPEAKER":false,"53-7":false});
  check(patch(law,{asOf:"2026-03-26"}),{"53-6-SPEAKER":true,"53-7":false});
  check(patch(law,{facts:{noPresidentialPublicationWithin5Days:undefined}}),{"53-6-SPEAKER":"unknown"});
  check(law,{"53-4":true,"53-6-SPEAKER":true,"53-7":true});
  check(patch(law,{asOf:"2026-04-15"}),{"53-7":false});
  check(patch(law,{facts:{noSpecialCommencement:false}}),{"53-7":false});
  check(patch(law,{events:{confirmedBillReceiptDate:undefined}}),
    {"53-6-SPEAKER":"unknown","53-7":"unknown"});
  check(patch(law,{events:{billPromulgationDate:"2026-03-25"}}),
    {"53-6-SPEAKER":false,"53-7":false});
});

test("jurisdiction and concurrence are separate inputs to removal",()=>{
  const noVote=patch(decided,{events:{impeachmentVoteDate:undefined}});
  check(noVote,{"111-1-2":"unknown","113-1":true,"65-4":"unknown"});
  const once=patch(decided,{asOf:"2026-02-28"});
  check(once,{"111-1-2":false,"113-1":true,"65-4":false});
  check(patch(decided,{asOf:"2026-03-01"}),{"111-1-2":true,"113-1":true,"65-4":false});
  check(patch(decided,{events:{impeachmentDecisionDate:"2026-02-25"}}),
    {"111-1-2":true,"113-1":true,"65-4":false});
  // No Assembly or merits input. The arithmetic threshold is still testable.
  check({timeline:{asOf:"2026-03-01",events:{}},facts:{justicesQualifiedAndAppointed:true},
    rosters:{constitutionalJustices:decided.rosters.constitutionalJustices}},
    {"111-1-2":"unknown","113-1":true,"65-4":"unknown"});
});

test("an inquiry today cannot bring an earlier vote inside this edition",()=>{
  check(patch(decided,{events:{impeachmentVoteDate:"1988-02-24"}}),
    {"65-2":false,"111-1-2":false,"65-4":false});
  check(patch(decided,{events:{impeachmentVoteDate:"1988-02-25"}}),{"65-2":true});
  check(patch(bill,{events:{billVoteDate:"1988-02-24"}}),
    {"53-1":false,"53-2":false,"53-4":false});
  check(patch(bill,{events:{billVoteDate:"1988-02-25"}}),{"53-1":true});
  check(patch(bill,{events:{billPromulgationDate:"2026-03-12"}}),
    {"53-2":false,"53-4":false,"53-6":false});
});

test("institutional powers survive, a particular suspended actor cannot exercise them",()=>{
  const mixed=patch(bill,{asOf:"2026-03-17",events:pending.timeline.events,
    rosters:{...pending.rosters,justiceSeats:roll(["assemblyCandidate"])},
    facts:{...pending.facts,justiceCandidateQualified:true,justiceSeatAvailable:true,
      justiceElectedByAssembly:true}});
  check(mixed,{"65-3":true,"111-2-APPOINT":true,"53-2-POWER":true,"53-2":"unknown"});
  const same=patch(mixed,{facts:{billReturnByImpeachedOfficer:true}});
  check(same,{"65-3":true,"53-2":false});
  check(patch(same,{asOf:"2026-03-19",facts:{billReturnAlternativeAuthorized:true}}),
    {"53-2":false,"53-4":false});
  const different=patch(mixed,{facts:{billReturnByImpeachedOfficer:false}});
  check(different,{"53-2":"unknown"});
  check(patch(different,{facts:{billReturnAlternativeAuthorized:false}}),{"53-2":false});
  check(patch(different,{facts:{billReturnAlternativeAuthorized:true}}),{"53-2":true});
  const closed=patch(same,{asOf:"2026-04-01",events:{impeachmentDecisionDate:"2026-03-18"},
    facts:{impeachmentStillPending:undefined,impeachmentGranted:false}});
  check(closed,{"65-3":false,"53-2":false});
  check(patch(closed,{events:{impeachmentDecisionDate:"2026-03-17"}}),{"53-2":false});
  const earlier=patch(closed,{events:{impeachmentDecisionDate:"2026-03-16"}});
  check(earlier,{"53-2":true});
  check(patch(earlier,{facts:{impeachmentGranted:true}}),{"53-2":false});
  check(patch(earlier,{facts:{impeachmentGranted:undefined}}),{"53-2":"unknown"});
});

test("a later or failed impeachment vote cannot supply an actor's authority to return a bill",()=>{
  const later=patch(bill,{asOf:"2026-03-18",events:{impeachmentVoteDate:"2026-03-18"},
    facts:pending.facts,rosters:pending.rosters});
  const failed=patch(later,{events:{impeachmentVoteDate:"2026-03-16"},
    rosters:{impeachmentMembers:roll(["signedOther","signedOther","unsignedOther"])}});
  for (const req of [later,failed]) {
    const adopted=req===later;
    check(req,{"65-2":adopted,"53-2":true});
    const other=patch(req,{facts:{billReturnByImpeachedOfficer:false}});
    check(other,{"53-2":"unknown"});
    check(patch(other,{facts:{billReturnAlternativeAuthorized:false}}),{"53-2":false,"53-4":false});
    check(patch(other,{facts:{billReturnAlternativeAuthorized:true}}),{"53-2":true});
    check(patch(req,{facts:{billReturnAlternativeAuthorized:false}}),{"53-2":"unknown"});
    check(patch(req,{facts:{billReturnByImpeachedOfficer:true,impeachingPresident:false,
      otherImpeachableOfficer:true}}),{"53-2":false});
  }
});

test("ending the proceedings cannot establish reinstatement without the outcome and date",()=>{
  const closed=patch(bill,{events:pending.timeline.events,rosters:pending.rosters,
    facts:{...pending.facts,impeachmentStillPending:false,billReturnByImpeachedOfficer:true}});
  for(const [impeachmentGranted,expected] of [[true,false],[false,"unknown"],[undefined,"unknown"]]) {
    check(patch(closed,{facts:{impeachmentGranted}}),
      {"65-3":false,"53-2":expected,"53-4":expected});
  }
  for(const [impeachmentDecisionDate,expected] of [["2026-03-16",true],
    ["2026-03-17",false],["2026-03-18",false]]) {
    check(patch(closed,{events:{impeachmentDecisionDate},facts:{impeachmentGranted:false}}),
      {"53-2":expected,"53-4":expected});
  }
});

test("presidential publication before a vote still needs the identified alternate's own authority",()=>{
  const law=patch(bill,{asOf:"2026-04-07",rosters:pending.rosters,events:{
    impeachmentVoteDate:"2026-03-18",impeachmentServiceDate:"2026-03-18",billPromulgationDate:"2026-03-17",
    billReturnDate:undefined,billRevoteDate:undefined},facts:{...pending.facts,
    billPromulgatedBySpeaker:false,noBillReturnWithin15Days:true,noSpecialCommencement:true,
    billReturnedWithWrittenObjection:false,billPublicationByImpeachedOfficer:false}});
  check(law,{"65-3":true,"53-7":"unknown"});
  check(patch(law,{facts:{billPublicationAlternativeAuthorized:false}}),{"53-7":false});
  check(patch(law,{facts:{billPublicationAlternativeAuthorized:true}}),{"53-7":true});
});

test("a later suspension leaves the earlier return intact and affects publication separately",()=>{
  const published=patch(bill,{asOf:"2026-04-30",rosters:pending.rosters,events:{
    impeachmentVoteDate:"2026-03-18",impeachmentServiceDate:"2026-03-18",confirmedBillReceiptDate:"2026-03-20",
    billPromulgationDate:"2026-03-21"},facts:{...pending.facts,billReturnByImpeachedOfficer:true,
      billPromulgatedBySpeaker:false,noSpecialCommencement:true}});
  check(published,{"65-3":true,"53-2":true,"53-4":true,"53-7":"unknown"});
  check(patch(published,{facts:{billPublicationByImpeachedOfficer:true}}),{"53-7":false});
  check(patch(published,{facts:{billPublicationByImpeachedOfficer:false,
    billReturnAlternativeAuthorized:true}}),{"53-7":"unknown"});
  check(patch(published,{facts:{billPublicationByImpeachedOfficer:false,
    billPublicationAlternativeAuthorized:true}}),{"53-7":true});
  check(patch(published,{events:{billPromulgationDate:"2026-03-19"},
    facts:{billPublicationByImpeachedOfficer:false,billPublicationAlternativeAuthorized:true}}),
    {"53-7":false});
});

test("a later service preserves a prior return, even when the later inquiry sees suspension",()=>{
  const mixed=patch(bill,{asOf:"2026-03-20",events:{impeachmentVoteDate:"2026-03-15",
    impeachmentServiceDate:"2026-03-18"},facts:{...pending.facts,billReturnByImpeachedOfficer:true},
    rosters:pending.rosters});
  check(patch(mixed,{asOf:"2026-03-17"}),
    {"65-2":true,"RULE-NA-134-2":false,"65-3":false,"53-2":true});
  check(mixed,{"RULE-NA-134-2":true,"65-3":true,"53-2":true});
  check(patch(mixed,{events:{impeachmentServiceDate:"2026-03-17"}}),{"65-3":true,"53-2":false});
  const missing=patch(mixed,{events:{impeachmentServiceDate:undefined}});
  check(missing,{"65-2":true,"RULE-NA-134-2":"unknown","65-3":"unknown","53-2":"unknown"});
  check(patch(missing,{facts:{impeachmentNotServed:true}}),{"65-3":false,"53-2":true});
  check(patch(mixed,{events:{impeachmentServiceDate:"2026-03-14"}}),{"RULE-NA-134-2":false,"65-3":false});
  check(patch(decided,{events:{impeachmentServiceDate:"2026-06-02"}}),{"RULE-NA-134-2":false});
});

test("the service edition starts on 2018-04-17 and a missing earlier edition is open",()=>{
  const req=patch(pending,{events:{impeachmentVoteDate:"2018-04-16",impeachmentServiceDate:"2018-04-16"}});
  const out=check(req,{"65-2":true,"65-3":"unknown"});
  assert.equal(out.rules["RULE-NA-134-2"],undefined);
  check(patch(req,{events:{impeachmentServiceDate:"2018-04-17"}}),{"RULE-NA-134-2":true,"65-3":true});
});

test("an unrelated office needs no presidential actor identity for return or publication",()=>{
  const other=patch(bill,{asOf:"2026-04-30",events:{...pending.timeline.events,
    confirmedBillReceiptDate:"2026-03-19",billPromulgationDate:"2026-03-20"},
    rosters:pending.rosters,facts:{...pending.facts,impeachingPresident:false,otherImpeachableOfficer:true,
      billPromulgatedBySpeaker:false,noSpecialCommencement:true}});
  check(other,{"65-2":true,"65-3":true,"53-2":true,"53-7":true});
  check(patch(other,{facts:{billReturnByImpeachedOfficer:true}}),{"53-2":false});
});

test("acting authority needs a trigger, the eligible officer in order, a term and scope",()=>{
  check(appointment,{"71":true,"111-2-EXERCISE":true});
  const minister=patch(appointment,{facts:{substituteIsPrimeMinister:false,
    substituteIsCouncilMember:true,substituteNextInOrder:true}});
  check(minister,{"71":false,"111-2-EXERCISE":false});
  const next=patch(minister,{facts:{primeMinisterAvailable:false}});
  check(next,{"71":true,"111-2-EXERCISE":true});
  check(patch(next,{facts:{substituteNextInOrder:false}}),{"71":false});
  const unable=patch(appointment,{facts:{presidencyVacant:false}});
  check(unable,{"71":"unknown","111-2-EXERCISE":"unknown"});
  for(const kind of ["proved","disproved"]) {
    const v=kind==="proved";
    check({...unable,slotInputs:{"KR-SLOT-71-INABILITY-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-KR-53-1-PUBLISH",reason:"이 사례에서 다음 평가를 채택함. 사고로 인하여 대통령이 직무를 수행할 수 없음"},
    "KR-SLOT-71-INABILITY-FACTS":{kind,std:"highProbability"}}},
      {"71":v,"111-2-EXERCISE":v});
  }
  for(const justiceAppointmentDate of ["2026-02-28","2026-03-04"]) {
    check(patch(appointment,{events:{justiceAppointmentDate}}),{"71":true,"111-2-EXERCISE":false});
  }
  check(patch(appointment,{events:{actingPresidencyEnd:undefined}}),{"71":true,"111-2-EXERCISE":"unknown"});
  for(const key of ["appoint_constitutional_justice.bySubstitute","appoint_constitutional_justice.inActingScope"])
    check(patch(appointment,{facts:{[key]:false,justiceAppointmentAlternativeAuthorized:true}}),
      {"71":true,"111-2-APPOINT":true,"111-2-EXERCISE":false});
});

test("acting scope for return cannot supply scope to promulgate or appoint",()=>{
  const law=patch(bill,{asOf:"2026-04-30",events:{actingPresidencyStart:"2026-03-10",
    actingPresidencyEnd:"2026-03-25",confirmedBillReceiptDate:"2026-03-20",billPromulgationDate:"2026-03-21"},
    facts:{presidencyVacant:true,substituteIsPrimeMinister:true,primeMinisterAvailable:true,
      "request_reconsideration_of_bill.bySubstitute":true,"request_reconsideration_of_bill.inActingScope":true,
      "promulgate_law.bySubstitute":true,billPromulgatedBySpeaker:false,noSpecialCommencement:true}});
  check(law,{"71":true,"53-2":true,"53-7":"unknown"});
  check(patch(law,{facts:{"promulgate_law.inActingScope":true}}),{"53-7":true});
  check(patch(law,{facts:{"promulgate_law.inActingScope":false}}),{"53-7":false});
  check(patch(law,{events:{actingPresidencyStart:"2026-03-18"}}),{"71":true,"53-2":false});
  check(patch(law,{facts:{...pending.facts,billReturnByImpeachedOfficer:true},
    events:pending.timeline.events,rosters:pending.rosters}),{"65-3":true,"53-2":false});
});

test("a reversed term cannot authorize either actor, an unknown end cannot prove restoration",()=>{
  for(const start of ["2026-03-04","2026-03-05"]) for(const assumed of [false,true]) {
    const invalid=patch(appointment,{events:{actingPresidencyStart:start},
      facts:{"appoint_constitutional_justice.bySubstitute":assumed}});
    check(invalid,{"71":false,"111-2-EXERCISE":false});
  }
  for(const assumed of [false,true]) {
    const noEnd=patch(appointment,{events:{actingPresidencyEnd:undefined},
      facts:{actingPresidencyContinues:false,"appoint_constitutional_justice.bySubstitute":assumed}});
    check(noEnd,{"71":true,"111-2-EXERCISE":"unknown"});
  }
});

test("a Prime Minister's own suspension needs both service and scope to affect substitution",()=>{
  const pm=patch(appointment,{rosters:pending.rosters,
    facts:{...pending.facts,impeachingPresident:false,otherImpeachableOfficer:true,
      justiceAppointmentByImpeachedOfficer:true},
    events:{impeachmentVoteDate:"2026-03-02",impeachmentServiceDate:"2026-03-04"}});
  check(pm,{"65-3":true,"71":true,"111-2-EXERCISE":true});
  const served=patch(pm,{events:{impeachmentServiceDate:"2026-03-03"}});
  check(served,{"65-3":true,"111-2-EXERCISE":"unknown"});
  for(const value of [true,false]) {
    const answer={kind:"assessment",value,basis:"헌법 제65조 제3항 및 제71조",
      reason:value?"정지된 직위에 기초한 대행에도 정지가 미침":"정지는 본래 직무에 한정됨"};
    check({...served,slotInputs:{"KR-SLOT-71-SUSPENSION":answer}},
      {"111-2-EXERCISE":!value});
  }
});

test("the legal ground for impeachment stays independent of a passing vote",()=>{
  const key="KR-SLOT-65-1-VIOLATION";
  const positive=decided.slotInputs[key];
  check({...pending,slotInputs:{[key]:positive}},{"65-1":true,"65-2":true,"65-2-EXERCISE":true});
  check({...pending,slotInputs:{[key]:{...positive,value:false,reason:"법률안 전체에 대한 적법한 재의 요구임"}}},
    {"65-1":false,"65-2":true,"65-2-EXERCISE":false});
  check({...pending,slotInputs:{[key]:"undecided"}},{"65-1":"unknown","65-2":true,"65-2-EXERCISE":"unknown"});
});

test("the three routes have separate quotas, evidence and appointment duties",()=>{
  const seats=(classes,changes={})=>patch(appointment,
    {rosters:{justiceSeats:roll(classes)},facts:changes});
  const current=["assembly","assembly","chiefJustice","chiefJustice","residual","residual"];
  for(const [route,key] of [["assembly","justiceElectedByAssembly"],["chiefJustice","justiceNominatedByChief"],
    ["residual","justiceChosenByPresident"]]) {
    const full=[...current,...["assembly","chiefJustice","residual"].map(r=>r===route?r+"Candidate":r)];
    const out=check(seats(full,{[key]:true}),{"111-3":true,"111-2-APPOINT":true,
      "111-3-DUTY":route!=="residual","111-2-EXERCISE":true});
    const duty = out.obligations.find(x => x.rule === "RULE-KR-111-3-DUTY");
    assert.equal(duty.created, String(route !== "residual"));
    assert.equal(duty.discharged, String(route !== "residual"));
    assert.equal(duty.outstanding, "false");
    assert.equal(duty.violated, null);
    assert.equal(out.rules["RULE-KR-111-2-APPOINT"].effect.kind,"power");
    if(route!=="residual") assert.equal(out.rules["RULE-KR-111-3-DUTY"].effect.kind,"duty");
    check(seats(full,{[key]:false}),{"111-3":false,"111-2-APPOINT":false,"111-3-DUTY":false});
    check(seats([route,route,route,route+"Candidate"],{[key]:true}),{"111-3":false});
  }
  check(seats(["assemblyCandidate","chiefJusticeCandidate"]),{"111-3":false});
  check(patch(appointment,{rosters:{justiceSeats:{...appointment.rosters.justiceSeats,openWorld:true}}}),
    {"111-3":"unknown","111-2-APPOINT":"unknown","111-3-DUTY":"unknown"});
  check(patch(appointment,{facts:{justiceCandidateQualified:false}}),
    {"111-3":true,"111-2-APPOINT":false,"111-3-DUTY":false,"111-2-EXERCISE":false});
  check(patch(appointment,{facts:{justiceAppointmentRecorded:false}}),
    {"111-2-APPOINT":true,"111-3-DUTY":true,"111-2-EXERCISE":false});
});

test("acting authority uses evidence applicable at the start, not a later appointment",()=>{
  const onset="2026-03-01", after="2026-03-02";
  for(const key of ["presidencyVacant","substituteIsPrimeMinister","primeMinisterAvailable"]) {
    const delayed=patch(appointment);
    delayed.timeline.evidenceFrom={[key]:after};
    check(delayed,{"71":"unknown","111-2-APPOINT":true,"111-2-EXERCISE":"unknown"});
    const timely=patch(appointment);
    timely.timeline.evidenceFrom={[key]:onset};
    check(timely,{"71":true,"111-2-EXERCISE":true});
    const disclosed=patch(appointment);
    disclosed.timeline.disclosed={[key]:after};
    check(disclosed,{"71":true,"111-2-EXERCISE":true});
  }
  const cabinet=patch(appointment,{facts:{substituteIsPrimeMinister:false,primeMinisterAvailable:false,
    substituteIsCouncilMember:true,substituteNextInOrder:true}});
  cabinet.timeline.evidenceFrom={substituteNextInOrder:after};
  check(cabinet,{"71":"unknown","111-2-EXERCISE":"unknown"});
  const unable=patch(appointment,{facts:{presidencyVacant:false}});
  unable.slotInputs={"KR-SLOT-71-INABILITY-ASSESSMENT":{kind:"assessment",value:true,basis:"RULE-KR-53-1-PUBLISH",reason:"이 사례에서 다음 평가를 채택함. 사고로 인하여 대통령이 직무를 수행할 수 없음"},
    "KR-SLOT-71-INABILITY-FACTS":{kind:"proved",std:"highProbability"}};
  unable.timeline.evidenceFrom={"KR-SLOT-71-INABILITY-FACTS":after};
  check(unable,{"71":"unknown","111-2-EXERCISE":"unknown"});
  const scope=patch(appointment);
  scope.timeline.evidenceFrom={"appoint_constitutional_justice.inActingScope":after};
  check(scope,{"71":true,"111-2-EXERCISE":true});
});

test("typed officer, office and motion follow service into the suspension path", () => {
  const inCase = (motion, office = "P") => ({...pending, grounding:{
    scope:"term", profile:"impeachment", bindings:[
      {role:"assembly", kind:"party", id:"NA"}, {role:"officer",kind:"party",id:"person"},
      {role:"office",kind:"scope",id:office}, {role:"impeachmentMotion",kind:"action",id:motion}
    ]
  }});
  const decision = row => check(row, {"65-3":true, "RULE-NA-134-2":true});
  const [a,b,c] = [inCase("first"), inCase("second"), inCase("first","P2")].map(decision);
  for (const rule of ["RULE-KR-65-2","RULE-NA-134-2","RULE-KR-65-3"]) {
    const keys = r => r.rules[rule].conclusions.filter(k=>k.args[0]==="typed/v1");
    assert.ok(keys(a).length);
    assert.notDeepEqual(keys(a),keys(b));
    assert.notDeepEqual(keys(a),keys(c));
  }
  const later = inCase("second");
  later.timeline = {...later.timeline, events:{...later.timeline.events, impeachmentServiceDate:undefined}};
  check(later, {"65-3":"unknown"});
});

test("detailed actor evidence first applicable after return cannot authorize the return",()=>{
  const req=patch(bill,{facts:{billReturnByImpeachedOfficer:false,billReturnAlternativeAuthorized:false}});
  req.timeline.evidenceFrom={billReturnByImpeachedOfficer:"2026-03-18",billReturnAlternativeAuthorized:"2026-03-18"};
  check(req,{"53-2":"unknown"});
});

test("power and duty remain attached to their matter from grant through evaluation", () => {
  const scoped = (req,profile,bindings) => check({...req,
    grounding:{scope:"회기:1",profile,bindings:bindings.map(([role,kind,id])=>({role,kind,id}))}
  },{}).rules;
  for (const id of ["A:1","B:2"]) {
    const laws = scoped(patch(bill,{asOf:"2026-03-16"}),"legislation",[["bill","action",id],["government","party","G"]]);
    const late = scoped(patch(bill,{asOf:"2026-03-24",events:{billReturnDate:undefined,billRevoteDate:undefined},
      facts:{billReturnedWithWrittenObjection:false,noBillReturnWithin15Days:true,noBillPublicationWithin15Days:true,
        noPresidentialPublicationWithin5Days:true}}),"legislation",[["bill","action",id],["government","party","G"]]);
    const appointments = scoped(appointment,"appointment",[
      ["justiceSeat","scope","seat"],["candidate","party","candidate-A"],["justiceAppointment","action",id]]);
    for (const [row,office,context] of [
      [laws["RULE-KR-53-1"],"presidency","bill"],
      [laws["RULE-KR-53-2-POWER"],"presidency","bill"],
      [late["RULE-KR-53-6-SPEAKER"],"assemblySpeaker","bill"],
      [appointments["RULE-KR-111-2-APPOINT"],"presidency","justiceAppointment"]
    ]) {
      assert.deepEqual(row.effect.scopes,[{office,context,parameter:true,instance:["회기:1",id]}]);
    }
  }
});

test("one motion cannot be put to both uses by choosing the party who failed to prove it",()=>{
  const unproven = burdenBearer => ({kind:"unproven",std:"highProbability",burdenBearer});
  const choices = [true,false,unproven("$proponent"),unproven("$opponent")];
  for (const assemblyMotionIsBill of choices) for (const courtPresidentConsentMotion of choices) {
    const probe = {
      timeline:{asOf:"2026-03-17",events:{billVoteDate:"2026-03-01",
        billGovernmentReceiptDate:"2026-03-01",courtPresidentConsentDate:"2026-03-01"}},
      facts:{assemblyOrdinaryVote:true,courtPresidentIsJustice:true,assemblyMotionIsBill,
        courtPresidentConsentMotion,noBillReturnWithin15Days:true,noBillPublicationWithin15Days:true},
      rosters:{assemblyMembers:roll(["yes"])}
    };
    const granted = (a,b) => a===false || b===true ? false : a===true && b===false ? true : "unknown";
    const received = granted(assemblyMotionIsBill,courtPresidentConsentMotion);
    const consent = granted(courtPresidentConsentMotion,assemblyMotionIsBill);
    const result = check(probe,{"53-1":received,"53-5":received,"111-4":consent});
    if (typeof assemblyMotionIsBill==="object" && typeof courtPresidentConsentMotion==="object") {
      check({...probe,procedure:"openRecord"},{"53-1":"unknown","53-5":"unknown","111-4":"unknown"});
      const refs = result.judgments.flatMap(j=>j.paths).filter(p=>p.rule==="RULE-KR-111-4")
        .flatMap(p=>p.evidenceReferences).map(e=>e.reference)
        .filter(e=>["assemblyMotionIsBill","courtPresidentConsentMotion"].includes(e.key));
      assert.equal(refs.length,2);
      for (const ref of refs) {
        assert.equal(ref.present,true);
        assert.equal(ref.epistemic,"unknown");
        assert.equal(ref.party,null);
        assert.equal(ref.riskFallsOn,null);
      }
    }
  }
});

test("failure to identify the publisher cannot simultaneously discharge both roles",()=>{
  const req = {
    timeline:{asOf:"2026-03-20",events:{billVoteDate:"2026-02-01",
      billGovernmentReceiptDate:"2026-02-02",billPromulgationDate:"2026-02-24"}},
    facts:{assemblyOrdinaryVote:true,assemblyMotionIsBill:true,noBillReturnWithin15Days:true,
      noPresidentialPublicationWithin5Days:true,noSpecialCommencement:true,
      billPromulgatedBySpeaker:{kind:"unproven",std:"highProbability",burdenBearer:"$opponent"}},
    rosters:{assemblyMembers:roll(["yes"])}
  };
  check(req,{"53-6-PUBLISH":"unknown","53-6-SPEAKER-PUBLISH":"unknown","53-7":"unknown"});
});
