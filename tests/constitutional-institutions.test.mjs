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
    const r=out.rules["RULE-KR-"+id];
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
    justiceSelectionSatisfied:true}});
  check(consent,{"111-4":true,"111-2-APPOINT":true,"53-1":false});
  check(patch(consent,{events:{courtPresidentConsentDate:undefined}}),{"111-4":"unknown"});
  for(const date of ["1988-02-24","2026-03-20"])
    check(patch(consent,{events:{courtPresidentConsentDate:date}}),{"111-4":false});
  check(patch(consent,{facts:{assemblyOrdinaryVote:false}}),{"111-4":false});
  check(patch(consent,{facts:{justiceSelectionSatisfied:false,courtPresidentIsJustice:false}}),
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
  const mixed=patch(bill,{asOf:"2026-03-17",events:pending.timeline.events,rosters:pending.rosters,
    facts:{...pending.facts,justiceCandidateQualified:true,justiceSeatAvailable:true,
      justiceSelectionSatisfied:true}});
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

test("presidential publication before a vote still needs the identified alternate's own authority",()=>{
  const law=patch(bill,{asOf:"2026-04-07",rosters:pending.rosters,events:{
    impeachmentVoteDate:"2026-03-18",billPromulgationDate:"2026-03-17",
    billReturnDate:undefined,billRevoteDate:undefined},facts:{...pending.facts,
    billPromulgatedBySpeaker:false,noBillReturnWithin15Days:true,noSpecialCommencement:true,
    billReturnedWithWrittenObjection:false,billPublicationByImpeachedOfficer:false}});
  check(law,{"65-3":true,"53-7":"unknown"});
  check(patch(law,{facts:{billPublicationAlternativeAuthorized:false}}),{"53-7":false});
  check(patch(law,{facts:{billPublicationAlternativeAuthorized:true}}),{"53-7":true});
});

test("a later suspension leaves the earlier return intact and affects publication separately",()=>{
  const published=patch(bill,{asOf:"2026-04-30",rosters:pending.rosters,events:{
    impeachmentVoteDate:"2026-03-18",confirmedBillReceiptDate:"2026-03-20",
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
