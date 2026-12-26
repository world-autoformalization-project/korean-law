import { test } from "node:test";
import { bill, roll, patch, check } from "./constitutional-cases.mjs";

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
