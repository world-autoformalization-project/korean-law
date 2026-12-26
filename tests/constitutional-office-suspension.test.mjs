import { test } from "node:test";
import assert from "node:assert/strict";
import { bill, pending, decided, roll, patch, check } from "./constitutional-cases.mjs";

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
