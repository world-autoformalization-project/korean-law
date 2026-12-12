import LexKernel.Semantics.Enactment
import LexKernel.Laws.Constitution.RepublicOfKorea
import LexKernel.Laws.Statutes.NationalAssemblyAct

namespace LexKernel.EnactmentConstitutionTests
open Enactment Laws.Constitution.RepublicOfKorea

-- Only the authority is enacted law. The downstream dispute and both
-- declarations below are fixtures, outside the registered corpus.
private def april (n : Nat) : Date := ⟨2026,4,n⟩
private def eligibility : StatutoryRule where
  id := "fixture-eligible"
  title := "Eligibility"
  source := ⟨"fixture-A","1",april 7,none,"fixture"⟩
  proponent := "applicant"
  pre := .fact "qualifies" "qualifies"
  primary := .institution "eligible" ["applicant"]

private def duty := {eligibility with
  id := "fixture-duty", title := "Release"
  source := ⟨"fixture-B","2",⟨2026,1,1⟩,none,"fixture"⟩
  pre := .judgment eligibility.primary
  primary := .position (.duty "board" "applicant" {id := "release"})}

private def package (r : StatutoryRule) : StatutePackage :=
  {lawPath := "fixture", title := r.title, statuteId := r.source.id, rules := [r]}

private def bill : Measure :=
  ⟨⟨"bill-A"⟩,april 7,RULE_KR_53_1.id,.power "president" "assembly" {id := "promulgate_passed_bill"},
    RULE_KR_53_1_PUBLISH.id,"billPromulgationDate",
    RULE_KR_53_7.id,Concepts.promulgatedLawInForce,.enact (package eligibility)⟩

private def laterBill := {bill with
  producer := RULE_KR_53_6.id
  power := .power "president" "assembly" {id := "promulgate_confirmed_law"}
  exercise := RULE_KR_53_6_PUBLISH.id}
private def speakerBill := {bill with
  producer := RULE_KR_53_6_SPEAKER.id
  power := .power "speaker" "assembly" {id := "promulgate_law"}
  exercise := RULE_KR_53_6_SPEAKER_PUBLISH.id}

private def proceedings : Case where
  timeline := ⟨april 7,fun k => match k with
    | "billVoteDate" => some ⟨2026,3,1⟩
    | "billGovernmentReceiptDate" => some ⟨2026,3,2⟩
    | "billPromulgationDate" => some ⟨2026,3,17⟩
    | _ => none⟩
  fact k := match k with
    | "assemblyOrdinaryVote" | "assemblyMotionIsBill" | "noBillReturnWithin15Days"
    | "noSpecialCommencement" => some (.flag true)
    | "billPromulgatedBySpeaker" => some (.flag false)
    | _ => none
  slot _ := none
  rosters := [("assemblyMembers",rosterOf
    [⟨"1","yes",.tTrue⟩,⟨"2","yes",.tTrue⟩,⟨"3","no",.tTrue⟩] false)]

private def decideAt (date : Date) (c := proceedings) (qualified := true) (m := bill) := do
  let key := Concepts.promulgatedLawInForce.ground (bill.id,())
  let dispute : Case := {
    timeline := ⟨date,fun _ => none⟩
    fact := fun k => if k == "qualifies" then some (.flag qualified) else none
    slot := fun _ => none }
  let plan : Plan := {authorities := [statute,Laws.Statutes.NationalAssemblyAct.statute],standing := [package duty],measures := [m]}
  let r ← run plan [(key,c)] dispute
  let result := match r.downstream with
    | none => none
    | some a => some (a.decision.closure.ruleTruth 0)
  return (r.steps.map Step.effective, result)

-- Existing Article 53 counting convention. A March 17 publication first
-- changes this dispute on April 7. The claimant still has to qualify.
#guard (decideAt (april 6)).toOption == some ([],some .tFalse)
#guard (decideAt (april 7)).toOption == some ([.tTrue],some .tTrue)
#guard (decideAt (april 8) proceedings false).toOption == some ([.tTrue],some .tFalse)
#guard (decideAt (april 7) {proceedings with
  fact := fun k => if k == "noSpecialCommencement" then none else proceedings.fact k}).toOption ==
  some ([.tUnknown],none)
#guard (decideAt (april 7) {proceedings with
  fact := fun k => if k == "assemblyMotionIsBill" then some (.flag false) else proceedings.fact k}).toOption ==
  some ([.tFalse],some .tFalse)
-- A positive commencement judgment cannot substitute for the wrong actor
-- or apply the checked record of bill A to bill B.
#guard (decideAt (april 7) proceedings true
  {bill with exercise := speakerBill.exercise}).toOption.isNone
#guard (decideAt (april 7) proceedings true {bill with producer := laterBill.producer}).toOption.isNone
#guard (decideAt (april 7) proceedings true {bill with power := laterBill.power}).toOption.isNone
#guard (decideAt (april 7) proceedings true laterBill).toOption == some ([.tFalse],some .tFalse)
#guard (decideAt (april 7) proceedings true speakerBill).toOption == some ([.tFalse],some .tFalse)
#guard (decideAt (april 7) proceedings true {bill with id := ⟨"bill-B"⟩}).toOption.isNone

-- Aligning the package and the case with an arbitrary later day fails
-- because the same commencement path was already true the day before.
private def late := {bill with
  date := april 8
  change := .enact (package {eligibility with source := {eligibility.source with startDate := april 8}})}
#guard (decideAt (april 8) {proceedings with
  timeline := {proceedings.timeline with asOf := april 8}} true late).toOption.isNone
#guard (decideAt (april 7) {proceedings with
  recorded := fun k => if k == bill.event then some (april 7) else none}).toOption ==
  some ([.tUnknown],none)

-- A suspended President cannot activate a reviewed text. Moving service
-- across the publication date changes the act, while the vote is fixed.
private def withImpeachment (service : Option Date) : Case := {proceedings with
  timeline := ⟨april 7,fun k => match k with
    | "impeachmentVoteDate" => some ⟨2026,3,14⟩
    | "impeachmentServiceDate" => service
    | _ => proceedings.timeline.event k⟩
  fact := fun k => match k with
    | "impeachingPresident" | "impeachmentStillPending" | "billPublicationByImpeachedOfficer" =>
      some (.flag true)
    | _ => proceedings.fact k
  rosters := ("impeachmentMembers",rosterOf [⟨"1","signedYes",.tTrue⟩] false) :: proceedings.rosters}

#guard (decideAt (april 7) (withImpeachment (some ⟨2026,3,15⟩))).toOption ==
  some ([.tFalse],some .tFalse)
#guard (decideAt (april 7) (withImpeachment (some ⟨2026,3,18⟩))).toOption ==
  some ([.tTrue],some .tTrue)
#guard (decideAt (april 7) (withImpeachment none)).toOption == some ([.tUnknown],none)

end LexKernel.EnactmentConstitutionTests
