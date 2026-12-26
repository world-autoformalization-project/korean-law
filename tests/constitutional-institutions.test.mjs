import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { kernel, bill, pending, decided, appointment, roll, patch, check } from "./constitutional-cases.mjs";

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
