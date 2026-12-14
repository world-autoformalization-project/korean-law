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
    assessment := fun k => if k == Administration.initialNullity.id then
        some ⟨false,"제15조","이 처분은 처음부터 무효가 아니라고 가정함"⟩
      else request.assessment k }
  let result ← proceedings c Laws.RoadOccupation.reviewLaws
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

open Semantics

private theorem andFalse (x : ApproxResult ApproxBool) :
    abAnd x (.ok .tFalse) = .ok .tFalse ∧ abAnd (.ok .tFalse) x = .ok .tFalse := by
  rcases x with ⟨_|⟨_|_|_⟩,e⟩ <;> cases e <;> exact ⟨rfl,rfl⟩

private theorem evalConst (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) (who : String)
    (n : Bool) (x y : List Bool) (v : ApproxResult ApproxBool) :
    evalCondPolarity p e l who n x y (.cConst v) = v := rfl

/-- The actual lowered condition, for arbitrary evidence, layer and WFS bounds. -/
private def check (p : Program) (c : Case) (l : EvalLayer) (x y : List Bool) (e : ConditionExpr) :=
  evalCondPolarity (p.compile c l) (p.environment c) l "plaintiff" false x y
    (p.lower c l "plaintiff" false e)

/-- Even a later decision date or an explicit assertion of no decision cannot
    establish a pending decision after documented service. -/
theorem served_excludes_pending (p : Program) (c : Case) (l : EvalLayer) (x y : List Bool)
    (d : Date) (h : c.timeline.event "reviewServiceDate" = some d)
    (le : d.dayIndex ≤ c.timeline.asOf.dayIndex) :
    check p c l x y reviewPending = .ok .tFalse := by
  have sel (a : ConditionExpr) : Program.guardSelected c ["reviewServiceDate"] a = true := by
    apply (Program.guardSelected_iff ..).mpr
    exact .inr (.inl ⟨"reviewServiceDate",by simp,by simp [Case.present,h]⟩)
  have arrived : TemporalEffect.holds c.timeline (.dayLE (.event "reviewServiceDate") .asOf) =
      some true := by simp [TemporalEffect.holds,DatePoint.resolve,h,le]
  simp only [check,reviewPending,servicePending,since,Program.lower,sel,if_true,arrived,
    eval_cAnd,eval_cNot,evalConst,optBoolToTruth3,show abNot (.ok .tTrue) = .ok .tFalse from rfl,
    (andFalse _).1,(andFalse _).2]

theorem premature_appeal_excluded (p : Program) (c : Case) (l : EvalLayer) (x y : List Bool)
    (h : TemporalEffect.holds c.timeline (.onOrBefore "dispositionDate" "administrativeAppealDate") =
      some false) :
    check p c l x y RULE_AL_20_1_APPEAL.pre = .ok .tFalse := by
  simp only [check,RULE_AL_20_1_APPEAL,appealRequested,Program.lower,h,
    eval_cAnd,evalConst,optBoolToTruth3,(andFalse _).1,(andFalse _).2]

end LexKernel.AdministrativeReviewTests
