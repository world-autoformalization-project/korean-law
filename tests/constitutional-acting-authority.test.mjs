import { test } from "node:test";
import { bill, pending, appointment, patch, check } from "./constitutional-cases.mjs";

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

test("detailed actor evidence first applicable after return cannot authorize the return",()=>{
  const req=patch(bill,{facts:{billReturnByImpeachedOfficer:false,billReturnAlternativeAuthorized:false}});
  req.timeline.evidenceFrom={billReturnByImpeachedOfficer:"2026-03-18",billReturnAlternativeAuthorized:"2026-03-18"};
  check(req,{"53-2":"unknown"});
});
