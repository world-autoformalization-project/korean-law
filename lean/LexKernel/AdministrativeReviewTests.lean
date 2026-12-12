import LexKernel.EnactmentRoadTests
import LexKernel.Laws.Statutes.AdministrativeLitigationAct

namespace LexKernel.AdministrativeReviewTests
open Laws.Statutes AdministrativeBasicAct AdministrativeLitigationAct EnactmentRoadTests

-- An explicit identity match ties the challenge to this permit. An
-- independently observed disposition can be challenged even if the agency
-- has failed to establish the statutory competence for its act.
private def review (competent linked observed : Bool) (annulled := false)
    (day := 18) (delivered := false) := do
  let c := { request with
    timeline := ⟨⟨2027,1,12⟩,fun k => match k with
      | "dispositionDate" | "dispositionKnownDate" => some ⟨2026,9,day⟩
      | "annulmentFilingDate" => some ⟨2026,10,20⟩
      | "annulmentEffectiveDate" => if annulled then some ⟨2026,12,1⟩ else none
      | _ => request.timeline.event k⟩
    fact := fun k => match k with
      | "dispositionObserved" => some (.flag observed)
      | "laterPermitDelivery" => some (.flag delivered)
      | "sameRoadPermit" => some (.flag linked)
      | "competentRoadAuthority" => some (.flag competent)
      | "administrativeAppealFiled" | "shortPeriodExtended" => some (.flag false)
      | "annulmentSuit" | "annulmentFiled" | "competentAnnulment" | "noAnnulment"
      | "noWithdrawal" | "noOtherExpiry" => some (.flag true)
      | _ => request.fact k
    slot := fun k => if k == Administration.initialNullity.id then some (.disproved .highProbability)
      else request.slot k }
  let result ← proceedings c [AdministrativeBasicAct.statute,AdministrativeLitigationAct.statute]
  let some a := result.downstream | throw "unresolved system"
  return (a.support RoadAct.RULE_ROAD_61_1_PERMIT, a.support RULE_ADMIN_15,
    a.support RULE_AL_20_1, a.support RULE_AL_20_2_FILED)

#guard (review true true false).toOption == some (.tTrue,.tTrue,.tFalse,.tTrue)
#guard (review true true false true).toOption == some (.tTrue,.tFalse,.tFalse,.tTrue)
#guard (review true false false).toOption == some (.tTrue,.tFalse,.tFalse,.tFalse)
#guard (review false true false).toOption == some (.tFalse,.tFalse,.tFalse,.tFalse)
#guard (review false false true).toOption == some (.tFalse,.tTrue,.tFalse,.tTrue)

#guard (review true true false false 19).toOption == some (.tTrue,.tFalse,.tFalse,.tFalse)
#guard (review true true false false 19 true).toOption == some (.tTrue,.tTrue,.tFalse,.tTrue)
#guard (review true true false false 17 true).toOption == some (.tTrue,.tFalse,.tFalse,.tFalse)

end LexKernel.AdministrativeReviewTests
