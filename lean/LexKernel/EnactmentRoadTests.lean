import LexKernel.Semantics.Enactment
import LexKernel.Laws.Decrees.RoadActDecree
import LexKernel.Laws.Statutes.NationalAssemblyAct

/-! The exact registered editions are paired with hypothetical acts.
    Dates of proceedings are test inputs, not a historical reconstruction. -/
namespace LexKernel.EnactmentRoadTests
open Enactment Laws Laws.Statutes

private def law : Measure :=
  ⟨⟨"road-bill"⟩,⟨2025,8,1⟩,"RULE-KR-53-1",
    Constitution.RepublicOfKorea.Concepts.firstPublication.templatePosition "assembly",
    "RULE-KR-53-1-PUBLISH","billPromulgationDate","RULE-KR-53-7",
    Constitution.RepublicOfKorea.Concepts.promulgatedLawInForce,.enact RoadAct.statute⟩
private def decree : Measure :=
  ⟨⟨"lamp-decree"⟩,⟨2026,9,18⟩,RoadAct.RULE_ROAD_61_3.id,
    RoadAct.decreePower.templatePosition "assembly",
    RoadAct.RULE_ROAD_61_3_ISSUE.id,"decreePublicationDate",RoadAct.RULE_ROAD_61_3_START.id,
    RoadAct.Concepts.decreeInForce,.enact Decrees.RoadActDecree.statute⟩

private def vote : Case where
  timeline := ⟨law.date,fun k => match k with
    | "billVoteDate" => some ⟨2025,7,1⟩
    | "billGovernmentReceiptDate" => some ⟨2025,7,2⟩
    | "billPromulgationDate" => some ⟨2025,7,11⟩
    | _ => none⟩
  fact k := match k with
    | "assemblyOrdinaryVote" | "assemblyMotionIsBill" | "noBillReturnWithin15Days"
    | "noSpecialCommencement" => some (.flag true)
    | "billPromulgatedBySpeaker" => some (.flag false)
    | _ => none
  slot _ := none
  rosters := [("assemblyMembers",rosterOf
    [⟨"1","yes",.tTrue⟩,⟨"2","yes",.tTrue⟩,⟨"3","no",.tTrue⟩] false)]

private def publish : Case where
  timeline := ⟨decree.date,fun k => if k == decree.event then some ⟨2026,8,28⟩ else none⟩
  fact k := if ["roadDecreePublished","decreeNoSpecialCommencement","decreeConcernsRoadFacilityKinds"].contains k
    then some (.flag true) else none
  slot k := if k == Constitution.RepublicOfKorea.decreeSpecificity.id then some (.proved .highProbability)
    else none

def request : Case where
  timeline := ⟨⟨2026,9,21⟩,fun k => if k == "roadPermitDate" then some decree.date else none⟩
  fact k := if ["newPrivateRoadOccupation","roadFacilityIsLamp","competentRoadAuthority","roadPermitIssued"].contains k
    then some (.flag true) else none
  slot k := if k == RoadAct.additionalConditions.id then some (.proved .highProbability) else none

private def deny (c : Case) (key : String) :=
  {c with fact := fun k => if k == key then some (.flag false) else c.fact k}

def proceedings (application : Case) (additional : List StatutePackage)
    (issuance := publish) (bill := vote) := do
  let plan : Plan := {
    authorities := [Constitution.RepublicOfKorea.statute,NationalAssemblyAct.statute,PromulgationAct.statute]
    standing := additional
    measures := [decree,law] }
  run plan [(← decree.key,issuance),(← law.key,bill)] application

private def evaluate (application : Case) (issuance := publish) (bill := vote) := do
  let result ← proceedings application [] issuance bill
  let permit := match result.downstream with
    | none => none
    | some a =>
      let r := RoadAct.RULE_ROAD_61_1_PERMIT
      some (if a.program.rules.any (·.id == r.id) then a.support r else .tFalse)
  return (result.steps.map Step.effective,permit)

#guard (evaluate request).toOption == some ([.tTrue,.tTrue],some .tTrue)
#guard (evaluate (deny request "roadPermitIssued")).toOption == some ([.tTrue,.tTrue],some .tFalse)
#guard (evaluate {request with slot := fun _ => none}).toOption == some ([.tTrue,.tTrue],some .tUnknown)
#guard (evaluate {request with timeline := ⟨request.timeline.asOf,fun k =>
  if k == "roadPermitDate" then some decree.date.previous else none⟩}).toOption ==
  some ([.tTrue,.tTrue],some .tFalse)
#guard (evaluate request {publish with slot := fun _ => none}).toOption == some ([.tTrue,.tUnknown],none)
#guard (evaluate request (deny publish "decreeConcernsRoadFacilityKinds")).toOption ==
  some ([.tTrue,.tFalse],some .tFalse)
#guard (evaluate request (deny publish "decreeNoSpecialCommencement")).toOption ==
  some ([.tTrue,.tFalse],some .tFalse)
#guard (evaluate request publish (deny vote "assemblyMotionIsBill")).toOption ==
  some ([.tFalse,.tFalse],some .tFalse)

end LexKernel.EnactmentRoadTests
