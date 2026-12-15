import LexKernel.NormativeIR.Office
import LexKernel.Laws.Statutes.Administration.Judgments.Effects

namespace LexKernel.Laws.Statutes.Administration.Judgments

private def splitGround := some "취소판결로 침해받은 제3자의 재심사유와 기간 내 청구 가능성을 구별함"
private def splitPeriod := some "제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함"

/-- The order also reaches third parties under article 29(2). That path
    cannot replace a cancellation judgment under either edition. -/
private def directEffect := ConditionExpr.judgment judgmentEffect.template
private def directSources := [RULE_AL_29_1_DIRECT.id,RULE_AL_29_1_DIRECT_2017.id]

def RULE_AL_31_1 : 규범 where
  id := "RULE-AL-31-1"
  title := "소송에 참가하지 못한 제3자의 재심사유"
  source := art31_1
  coupledArticleJustification := splitGround
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := directEffect 그리고 (.both (.slot injuredFacts) (.slot injured)) 그리고
    사실 "adminCouldNotParticipate" "이 소송에 참가할 수 없었음" 그리고 (.both (.slot excusedFacts) (.slot excused)) 그리고
    사실 "adminMissedSubmission" "참가하지 못해 해당 공격 또는 방어방법을 제출하지 못함" 그리고 (.both (.slot materialFacts) (.slot material))
  primary := standing.template
  references := directSources
  interpretiveCommitments := [
    {phrase := "판결의 결과에 영향을 미칠", choice := "권리·이익 침해, 참가 불능의 귀책, 누락된 방법의 영향 가능성을 각각 확인함"
     rationale := "제3자라는 사정이나 집행정지결정의 효력만으로 재심사유를 인정하지 않음",status := .openForPlane2}]

private def learned := "adminFinalKnownDate"
private def extension (event fact label : String) : ConditionExpr :=
  사실 fact label 그리고 .temporal (.dayLE .asOf (.event event))

def splitAbroad := some "국외 재심청구의 해당 여부와 60일 충족, 별도 소송행위추완의 30일 적용을 구분함"

def RULE_AL_5_RETRIAL : 규범 where
  id := "RULE-AL-5-RETRIAL"
  title := "국외에서의 제3자 재심청구에 대한 특례 적용"
  source := art5
  coupledArticleJustification := splitAbroad
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := directEffect 그리고 .slot abroad
  primary := foreignRetrial.template
  references := directSources
  interpretiveCommitments := [
    {phrase := "국외에서의", choice := "청구 주체와 해당 재심청구에 관한 별도 판단을 요구함"
     rationale := "단순 체류·주소·국적이나 다른 당사자의 사정으로 추론하지 않음",status := .openForPlane2}]

private def foreignClaim := ConditionExpr.supportedBy RULE_AL_5_RETRIAL.id foreignRetrial.template

private def foreignLimit : ConditionExpr :=
    (.neg (pastDue learned 60) 또는
      extension "adminRetrialForeignEnd" "adminRetrialForeignExtended" "60일 말일의 토요일·공휴일 연장과 조정일이 확인됨")

def RULE_AL_5_PERIOD : 규범 where
  id := "RULE-AL-5-PERIOD"
  title := "국외 제3자 재심청구의 인지 후 60일"
  source := art5
  coupledArticleJustification := splitAbroad
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := foreignClaim 그리고 ordered finalDate learned 그리고 known learned 그리고
    foreignLimit
  primary := foreignWindow.template
  references := [RULE_AL_5_RETRIAL.id]
  interpretiveCommitments := [
    {phrase := "30일에서 60일로", choice := "제31조의 확정판결 인지일을 제외하고 60일째까지로 변경함"
     rationale := "확정 후 1년은 유지함. 제20조의 90일과 제18조의 재결 대기 기간은 60일의 제소기간에 해당하지 않음"}]

private def shortWindow (foreign special : ConditionExpr) : ConditionExpr :=
  ConditionExpr.neg (pastDue learned 30) 또는
    ((.neg foreign 또는 .neg (pastDue learned 60)) 그리고
      extension "adminRetrialShortEnd" "adminRetrialShortExtended" "30일 말일의 토요일·공휴일 연장과 조정일이 확인됨") 또는
    special

private def withinPeriods (foreign special : ConditionExpr) :=
  shortWindow foreign special 그리고
    (.neg (.temporal (.elapsed finalDate 12)) 또는
      extension "adminRetrialLongEnd" "adminRetrialLongExtended" "1년 말일의 토요일·공휴일 연장과 조정일이 확인됨")

def RULE_AL_31_2 : 규범 where
  id := "RULE-AL-31-2"
  title := "제3자 재심의 인지 후 30일 또는 국외 60일과 확정 후 1년"
  source := art31_2
  coupledArticleJustification := splitPeriod
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := directEffect 그리고 ordered finalDate learned 그리고 known learned 그리고
    withinPeriods foreignClaim (.supportedBy RULE_AL_5_PERIOD.id foreignWindow.template)
  primary := timely.template
  references := directSources ++ [RULE_AL_5_RETRIAL.id,RULE_AL_5_PERIOD.id]
  interpretiveCommitments := [
    {phrase := "안 날로부터 30일 이내", choice := "확정판결을 안 날을 제외하여 30일째까지 인정함"
     rationale := "국외 특례의 60일 안에도 통상 기간을 충족하면 공통으로 인정함. 각 말일의 연장 자료는 분리함"},
    {phrase := "확정된 날로부터 1년 이내", choice := "확정일의 초일을 제외하고 12개월 경과 전까지로 한정함"
     rationale := "해당 단기 기간과 함께 충족해야 하며 말일 연장 여부가 미상인 채 기간이 지나면 미정으로 남김"}]

def RULE_AL_31_3 : 규범 where
  id := "RULE-AL-31-3"
  title := "제3자 재심 두 기간의 불변기간 성질"
  source := art31_3
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := directEffect
  primary := fixed.template
  references := RULE_AL_31_2.id :: directSources
  interpretiveCommitments := [
    {phrase := "불변기간", choice := "두 기간 모두의 성질을 표시함"
     rationale := "기간 준수나 소송행위 추후보완의 성립과 구별함"}]

def missedRetrial :=
  ConditionExpr.supportedBy RULE_AL_31_3.id fixed.template 그리고
  ordered finalDate learned 그리고 known learned 그리고
  .neg (.supportedBy RULE_AL_31_2.id timely.template) 그리고
  -- Failure to establish a timely filing is not by itself proof of lateness.
  -- Read the same dates and extensions under the polarity of the new claim.
  .neg (withinPeriods (.slot abroad) (.both (.slot abroad) foreignLimit))

def RULE_AL_31_2_FILED_LATE : 규범 where
  id := "RULE-AL-31-2-FILED-LATE"
  title := "제3자 재심의 실제 청구일에 이미 지난 불변기간"
  source := art31_2
  coupledArticleJustification := splitPeriod
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  establishedAt := some "adminRetrialDate"
  pre := 사실 "adminRetrialFiled" "이 제3자가 해당 확정판결에 대한 재심을 청구함" 그리고 missedRetrial
  primary := filedLate.template
  references := [RULE_AL_31_3.id,RULE_AL_31_2.id]
  interpretiveCommitments := [
    {phrase := "제기하여야 한다", choice := "확정과 인지의 순서를 확인한 뒤 실제 재심청구일에 제2항 중 한 기간이라도 지났는지 확인함"
     rationale := "기간 준수의 증명 실패만으로 도과를 인정하지 않으며 날짜와 연장 사유를 도과의 관점에서 다시 확인함"}]

private def retrialPower := Office.Power.template
  ⟨⟨⟨"thirdParty"⟩,⟨"retrialApplicant"⟩⟩,{id := "seek_administrative_retrial"},⟨"judicialAct"⟩⟩ "court"

def RULE_AL_31_1_POWER : 규범 where
  id := "RULE-AL-31-1-POWER"
  title := "해당 확정판결에 대한 제3자의 기간 내 재심청구 가능"
  source := art31_1
  coupledArticleJustification := splitGround
  regime := .literalOnly
  category := .competence
  proponent := "thirdParty"
  pre := .supportedBy RULE_AL_31_1.id standing.template 그리고 .supportedBy RULE_AL_31_2.id timely.template
  primary := canFile.template
  additional := [retrialPower]
  references := [RULE_AL_31_1.id,RULE_AL_31_2.id]
  interpretiveCommitments := [
    {phrase := "재심의 청구를 할 수 있다", choice := "이 조의 사유와 두 기간을 충족한 때의 청구 가능성을 표시함"
     rationale := "다른 소송요건이나 재심의 인용 여부를 판단하지 않음"}]

def RULE_AL_31_2_FILED : 규범 where
  id := "RULE-AL-31-2-FILED"
  title := "제3자의 재심청구 당시 재심사유와 두 기간 확인"
  source := art31_2
  coupledArticleJustification := splitPeriod
  regime := .literalOnly
  category := .competence
  proponent := "thirdParty"
  exerciseAt := some "adminRetrialDate"
  pre := .supportedBy RULE_AL_31_1_POWER.id retrialPower 그리고
    사실 "adminRetrialFiled" "이 제3자가 해당 확정판결에 대한 재심을 청구함"
  primary := filed.template
  references := [RULE_AL_31_1_POWER.id]
  interpretiveCommitments := [
    {phrase := "제기하여야 한다", choice := "실제 청구일에 두 기간과 사유를 함께 확인함"
     rationale := "청구일에 적용되는 제29조제1항의 직접 효력을 사용함. 청구 자체로 취소판결의 효력을 제거하거나 처분을 되살리지 않음"}]

def retrial := [RULE_AL_5_RETRIAL,RULE_AL_5_PERIOD,RULE_AL_31_1,RULE_AL_31_2,RULE_AL_31_3,
  RULE_AL_31_1_POWER,RULE_AL_31_2_FILED,RULE_AL_31_2_FILED_LATE]

end LexKernel.Laws.Statutes.Administration.Judgments
