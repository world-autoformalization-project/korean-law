import LexKernel.Laws.CureTarget
import LexKernel.Laws.Statutes.Administration.Judgments.Retrial
import LexKernel.Laws.Statutes.CivilProcedureAct.Cure

namespace LexKernel.Laws.Statutes.Administration.Cure
open CivilProcedureAct

private def art8_2 : Source :=
  ⟨"AL-ART-8-2","제8조 제2항",⟨2017,7,26⟩,none,
    "e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002"⟩
private def split := some "특별규정의 유무와 추후보완 기간 및 신축 배제의 준용 경로를 각각 확인함"

open CureTarget

def RULE_AL_5_CURE : 규범 where
  id := "RULE-AL-5-CURE"
  title := "국외에서의 소송행위추완에 대한 30일 적용"
  source := Judgments.art5
  coupledArticleJustification := Judgments.splitAbroad
  regime := .literalOnly
  category := .constitutive
  proponent := "cureApplicant"
  pre := (forOriginal 또는 forRetrial) 그리고 .slot foreignCure
  primary := cureAbroad.template
  interpretiveCommitments := [
    {phrase := "국외에서의 소송행위추완", choice := "해당 당사자와 보완 행위의 장소 등 자료를 검토한 국외 추완 해당성을 법률 판단으로 받음"
     rationale := "원래의 제3자 재심청구에 관한 판단과 장애 소멸 당시의 국외 체류 사실을 구별함",status := .openForPlane2}]

/-- Check the peremptory clock at filing without importing other grounds
    of dismissal. Without a filing record we still require actual omission. -/
private def lateIfFiled (flag label date : String) (producer : StatutoryRule) (key : Judgment) :=
  let filed := 사실 flag label
  let reached := ConditionExpr.temporal (.dayLE (.event date) .asOf)
  let late := filed 그리고 reached 그리고 .supportedBy producer.id key
  let noneYet := ConditionExpr.neg filed
  -- A date already reached requires a filing. A future date still allows
  -- an explicit statement that there has been no filing as of the inquiry.
  ConditionExpr.guarded [date] (late 또는 (noneYet 그리고 .neg reached))
    (.guarded [flag] (noneYet 또는 late) (.cmp (u := .scalar) .eq (.const 1) (.const 1)))

private def referral : NormRef := ⟨⟨"NORM-AL-CURE-SCOPE"⟩,cureBasis.template⟩
private def available : NormRef :=
  ⟨⟨"NORM-AL-CURE-AVAILABLE"⟩,CivilProcedureAct.Concepts.cureAvailable.template⟩
private def noAdjustment : NormRef :=
  ⟨⟨"NORM-AL-CURE-NO-ADJUSTMENT"⟩,CivilProcedureAct.Concepts.noCourtAdjustment.template⟩

def RULE_AL_8_2_BASIS (shortFixed elapsed late : StatutoryRule) : 규범 where
  id := "RULE-AL-8-2-BASIS"
  title := "행정소송 불변기간 도과와 추후보완 규정의 준용 범위"
  source := art8_2
  coupledArticleJustification := split
  regime := .literalOnly
  category := .constitutive
  proponent := "cureApplicant"
  pre := .slot civilCureApplies 그리고
    사실 "adminCureActMissed" "해당 당사자가 이 소송행위의 원래 불변기간을 실제로 놓침" 그리고
    ((forOriginal 그리고 .supportedBy shortFixed.id fixedPeriod.template 그리고
       .supportedBy elapsed.id shortElapsed.template 그리고
       lateIfFiled "annulmentFiled" "이 원고가 실제 취소소송을 제기함" "annulmentFilingDate"
         late shortElapsedAtFiling.template) 또는
     (forRetrial 그리고 Judgments.missedRetrial 그리고
       lateIfFiled "adminRetrialFiled" "이 제3자가 해당 확정판결에 대한 재심을 청구함" "adminRetrialDate"
         Judgments.RULE_AL_31_2_FILED_LATE Judgments.filedLate.template))
  primary := cureBasis.template
  norms := [referral]
  references := [shortFixed.id,elapsed.id,late.id,Judgments.RULE_AL_31_3.id,
    Judgments.RULE_AL_31_2.id,Judgments.RULE_AL_31_2_FILED_LATE.id]
  interpretiveCommitments := [
    {phrase := "특별한 규정이 없는 사항", choice := "해당 불변기간의 추후보완에 관한 특별규정의 유무와 준용 범위를 독립된 법률 판단으로 받음"
     rationale := "소송행위를 놓친 사실이나 기간의 도과만으로 준용 범위를 정할 수 없음",status := .openForPlane2}]

private def foreignPeriod := ConditionExpr.supportedBy RULE_AL_5_CURE.id cureAbroad.template 또는
  (foreignAtRemoval 그리고 .slot foreignRemovalApplies)

def RULE_AL_8_2_CURE : 규범 where
  id := "RULE-AL-8-2-CURE"
  title := "행정소송 추후보완 기간을 대입한 민사소송법 제173조 제1항의 준용"
  source := art8_2
  coupledArticleJustification := split
  anchor := cureStart
  regime := .literalOnly
  category := .constitutive
  proponent := "cureApplicant"
  normPremises := [referral]
  pre := .supportedBy RULE_CIVPROC_173_1_START.id CivilProcedureAct.Concepts.cureStartReached.template 그리고
    curePeriod foreignPeriod
  primary := cureAdapted.template
  references := [RULE_AL_5_CURE.id,RULE_CIVPROC_173_1_START.id,RULE_CIVPROC_173_1.id]
  mutatis := some ⟨RULE_CIVPROC_173_1.id,"RULE-AL-8-2-CURE-APPLIED","period",none⟩
  adaptedNorms := [available]
  interpretiveCommitments := [
    {phrase := "민사소송법", choice := "국외 추완과 별개로 민사소송법 제173조 제1항 단서의 준용 여부를 법률 판단으로 받음"
     rationale := "사유 소멸 당시 당사자가 외국에 있었다는 사실과 그 사실에 30일을 적용할 근거를 구분함",status := .openForPlane2}]

def RULE_AL_8_2_EXCLUSION : 규범 where
  id := "RULE-AL-8-2-EXCLUSION"
  title := "행정소송 추후보완 기간에 대한 민사소송법 제173조 제2항의 준용"
  source := art8_2
  coupledArticleJustification := split
  anchor := cureStart
  regime := .literalOnly
  category := .constitutive
  proponent := "cureApplicant"
  normPremises := [referral]
  pre := forOriginal 또는 forRetrial
  primary := cureExclusion.template
  references := [RULE_CIVPROC_173_2.id]
  mutatis := some ⟨RULE_CIVPROC_173_2.id,"RULE-AL-8-2-EXCLUSION-APPLIED","missed",none⟩
  adaptedNorms := [noAdjustment]
  interpretiveCommitments := [
    {phrase := "준용한다", choice := "대상이 된 행정소송의 추후보완 기간에 신축과 부가기간 배제를 적용함"
     rationale := "원래 소송행위의 기간에 적용할 규정은 별도임"}]

def rules (shortFixed elapsed late : StatutoryRule) := [RULE_AL_5_CURE,RULE_AL_8_2_BASIS shortFixed elapsed late,
  RULE_AL_8_2_CURE,RULE_AL_8_2_EXCLUSION]

end LexKernel.Laws.Statutes.Administration.Cure
