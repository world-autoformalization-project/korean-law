import LexKernel.Laws.Statutes.AdministrativeBasicAct

namespace LexKernel.Laws.Statutes.AdministrativeLitigationAct
open Administration

def annulmentTarget := ConditionExpr.supportedBy AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id recorded.template 그리고
  사실 "annulmentSuit" "이 처분을 대상으로 하는 취소소송"
def since (event : String) := ConditionExpr.temporal (.dayLE (.event event) .asOf)
private def appealed := 사실 "administrativeAppealFiled" "이 처분에 관한 행정심판청구가 있었음"
def appealRequested := appealed 그리고
  .temporal (.onOrBefore "dispositionDate" "administrativeAppealDate") 그리고 since "administrativeAppealDate"

def decisionOrder := ConditionExpr.temporal (.onOrBefore "administrativeAppealDate" "reviewDecisionDate")
def serviceOrder := ConditionExpr.temporal (.onOrBefore "reviewDecisionDate" "reviewServiceDate")

/-- Missing downstream evidence cannot defeat a separately established absence.
    When both dates are supplied, they must be in order even before either arrives. -/
private def ifKnown (keys : List String) (condition : ConditionExpr) : ConditionExpr :=
  .guarded keys condition (.cmp (u := .scalar) .eq (.const 1) (.const 1))

private def beforeDecision := ConditionExpr.guarded ["reviewDecisionDate"]
  (.neg (since "reviewDecisionDate")) (사실 "reviewNotDecided" "기준일까지 이 심판에 재결이 없음")
private def notServed := 사실 "reviewNotServed" "기준일까지 이 심판의 재결서 정본이 송달되지 않음"

/-- An actual service rules out a pending decision. Absence of service alone
    says nothing about the date of the decision. -/
def servicePending := ConditionExpr.guarded ["reviewServiceDate"]
  (.neg (since "reviewServiceDate") 그리고 ifKnown ["reviewDecisionDate"] serviceOrder)
  (.guarded ["reviewNotServed"] notServed (beforeDecision 또는 notServed))
def reviewPending := beforeDecision 그리고 servicePending
def awaitingService := ifKnown ["reviewDecisionDate"] decisionOrder 그리고 servicePending

def RULE_AL_18_1 : 규범 where
  id := "RULE-AL-18-1"
  title := "다른 법률의 재결 전치 규정이 없는 경우의 직접 제소"
  source := ⟨"AL-ART-18-1","제18조 제1항",⟨2017,7,26⟩,none,
    "47abc617235ffacf0de45e188e05b56d3fc14bc9265593fe89d6b25a93c8461d"⟩
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  pre := annulmentTarget 그리고 .neg (판단 reviewRequired.template)
  primary := reviewOptional.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id]
  interpretiveCommitments := [
    {phrase := "다른 법률", choice := "이 사건의 재결 전치 규정은 외부 법률판단으로 확인함"
     rationale := "다른 법률의 미검토를 규정 부재로 보지 않음. 이 항의 적용 여부로 기간 준수나 소송 적법성을 정하지 않음"
     status := .openForPlane2}]

def RULE_AL_18_4 : 규범 where
  id := "RULE-AL-18-4"
  title := "필요적 전치의 예외사유에 관한 소명 기준"
  source := ⟨"AL-ART-18-4","제18조 제4항",⟨2017,7,26⟩,none,
    "e58d3fc09ec7682af6e3df5381f4bccef6ef3a1199a9749654450d950d0bfafe"⟩
  category := .evidentiary
  regime := .literalOnly
  proponent := "plaintiff"
  pre := annulmentTarget 그리고 판단 reviewRequired.template
  primary := showingRequired.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id]
  interpretiveCommitments := [
    {phrase := "소명하여야 한다", choice := "전치 예외를 주장하는 원고에게 각 사유별 소명 기준을 적용함"
     rationale := "소명의 필요성과 개별 사유가 실제로 소명되었는지를 구별함"}]

private def showing := ConditionExpr.supportedBy RULE_AL_18_4.id showingRequired.template
private def shown (key label : String) : ConditionExpr :=
  .fact key label (some .primaFacie) (some "plaintiff")
private def split := some "기준일의 전치 예외와 실제 제소 당시의 예외를 구분함"

def RULE_AL_18_2 : 규범 where
  id := "RULE-AL-18-2"
  title := "심판청구 후 재결을 기다리지 않아도 되는 경우"
  source := ⟨"AL-ART-18-2","제18조 제2항",⟨2017,7,26⟩,none,
    "6e66e8bd895083588160ad9c06b72a2e038b99ac81e1bd62a4281dafc1ec46dd"⟩
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  coupledArticleJustification := split
  pre := showing 그리고 appealRequested 그리고 reviewPending 그리고
    ((pastDue "administrativeAppealDate" 60 그리고
      shown "reviewDelayShown" "청구일과 재결 부재에 관한 소명 자료가 있음") 또는
     (.both (.slot urgentLossFacts) (.slot urgentLoss)) 또는 (.both (.slot unableToDecideFacts) (.slot unableToDecide)) 또는 (.both (.slot otherReviewCauseFacts) (.slot otherReviewCause)))
  primary := withoutDecision.template
  references := [RULE_AL_18_4.id]
  interpretiveCommitments := [
    {phrase := "재결을 거치지 아니하고", choice := "처분일 이후의 실제 심판청구부터 재결일 전까지를 확인함"
     rationale := "이미 정본을 송달받았다면 미재결로 보지 않음. 미송달만으로 재결 부재를 추론하지 않음"},
    {phrase := "60일이 지나도", choice := "청구일을 제외한 60일이 지난 뒤 재결이 없는지를 확인함"
     rationale := "기간의 경과와 미재결 자료를 모두 요구함. 나머지 세 사유에는 60일을 적용하지 않음"},
    {phrase := "그 밖의 정당한 사유", choice := "원고의 소명이 필요한 별도 판단으로 둠"
     rationale := "제소기간에 관한 정당한 사유와 공유하지 않음",status := .openForPlane2}]

private def noAppeal :=
  ConditionExpr.guarded ["administrativeAppealDate"] (.neg (since "administrativeAppealDate")) (.neg appealed) 그리고
  ifKnown ["reviewDecisionDate","reviewNotDecided"] beforeDecision 그리고
  ifKnown ["reviewServiceDate","reviewNotServed"] servicePending
private def changedAfterHearing :=
  pastDue "adminHearingClosedDate" 0 (.event "dispositionDate") 또는
  (.temporal (.onOrBefore "adminHearingClosedDate" "dispositionDate") 그리고
   .temporal (.onOrBefore "dispositionDate" "adminHearingClosedDate") 그리고
   shown "adminChangedLaterSameDay" "같은 날 사실심의 변론종결 후에 처분을 변경함")

def RULE_AL_18_3 : 규범 where
  id := "RULE-AL-18-3"
  title := "심판청구 자체를 생략할 수 있는 경우"
  source := ⟨"AL-ART-18-3","제18조 제3항",⟨2017,7,26⟩,none,
    "6f7befe1c196725a5e1b332cc57ee39c67cb881cef970665c8eb986bd64b05fc"⟩
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  coupledArticleJustification := split
  enumeration := some .exhaustive
  pre := showing 그리고 noAppeal 그리고
    ((since "adminSimilarDecisionDate" 그리고 (.both (.slot similarDismissalFacts) (.slot similarDismissal))) 또는
     (since "adminLinkedDecisionDate" 그리고 ((.both (.slot linkedDecisionFacts) (.slot linkedDecision)) 또는 (.both (.slot stagedDecisionFacts) (.slot stagedDecision)))) 또는
     (changedAfterHearing 그리고
       shown "adminChangedSuit" "행정청이 종전 소송 대상 처분을 변경하여 그 변경 처분에 관해 제소함") 또는
     shown "adminIncorrectBypassNotice" "처분청이 행정심판을 거칠 필요가 없다고 잘못 알림")
  primary := withoutAppeal.template
  references := [RULE_AL_18_4.id]
  interpretiveCommitments := [
    {phrase := "제기함이 없이", choice := "이 처분에 심판청구를 하지 않은 경우만 다룸"
     rationale := "이 심판의 재결이나 정본 송달이 이미 확인되면 청구 생략을 인정하지 않음. 동종사건이나 관련 처분의 재결은 구별함"},
    {phrase := "변론종결후", choice := "처분일은 변경된 처분의 날짜이며 같은 날은 별도 선후 자료를 요구함"
     rationale := "시간 순서만으로 변경된 처분에 대한 소송인지 추론하지 않음"},
    {phrase := "거칠 필요가 없다고", choice := "처분청의 전치 불필요 오고지를 별도로 확인함"
     rationale := "심판청구가 가능하다는 오고지와 구별함"}]

private def atFiling (id : String) (rule : StatutoryRule) (result : Judgment) : 규범 where
  id := id
  title := "제소 당시의 전치 예외 · " ++ rule.source.article
  source := rule.source
  coupledArticleJustification := split
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  establishedAt := some "annulmentFilingDate"
  pre := 사실 "annulmentFiled" "이 원고가 실제 취소소송을 제기함" 그리고 .supportedBy rule.id rule.primary
  primary := result
  references := [rule.id]
  interpretiveCommitments := [
    {phrase := "취소소송을 제기할 수 있다", choice := "실제 제소일의 전치 예외 유무만 확인함"
     rationale := "사후의 요건 보완이나 다른 소송요건을 이 결론으로 판단하지 않음"}]

def RULE_AL_18_2_FILED : 규범 := atFiling "RULE-AL-18-2-FILED" RULE_AL_18_2 filedWithoutDecision.template
def RULE_AL_18_3_FILED : 규범 := atFiling "RULE-AL-18-3-FILED" RULE_AL_18_3 filedWithoutAppeal.template

def priorReview := [RULE_AL_18_1,RULE_AL_18_2,RULE_AL_18_3,RULE_AL_18_4,RULE_AL_18_2_FILED,RULE_AL_18_3_FILED]

end LexKernel.Laws.Statutes.AdministrativeLitigationAct
