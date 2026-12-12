import LexKernel.NormativeIR.Office
import LexKernel.Laws.Statutes.Administration.Judgments.Effects

namespace LexKernel.Laws.Statutes.Administration.Judgments

private def splitGround := some "취소판결로 침해받은 제3자의 재심사유와 기간 내 청구 가능성을 구별함"
private def splitPeriod := some "제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함"

def RULE_AL_31_1 : 규범 where
  id := "RULE-AL-31-1"
  title := "소송에 참가하지 못한 제3자의 재심사유"
  source := art31_1
  coupledArticleJustification := splitGround
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := .supportedBy RULE_AL_29_1.id effect.template 그리고 .slot injured 그리고
    사실 "adminCouldNotParticipate" "이 소송에 참가할 수 없었음" 그리고 .slot excused 그리고
    사실 "adminMissedSubmission" "참가하지 못해 해당 공격 또는 방어방법을 제출하지 못함" 그리고 .slot material
  primary := standing.template
  references := [RULE_AL_29_1.id]
  interpretiveCommitments := [
    {phrase := "판결의 결과에 영향을 미칠", choice := "권리·이익 침해, 참가 불능의 귀책, 누락된 방법의 영향 가능성을 각각 확인함"
     rationale := "제3자라는 사정이나 집행정지결정의 효력만으로 재심사유를 인정하지 않음",status := .openForPlane2}]

private def learned := "adminFinalKnownDate"
private def extension (event fact label : String) : ConditionExpr :=
  사실 fact label 그리고 .temporal (.dayLE .asOf (.event event))

def RULE_AL_31_2 : 규범 where
  id := "RULE-AL-31-2"
  title := "제3자 재심의 인지 후 30일과 확정 후 1년"
  source := art31_2
  coupledArticleJustification := splitPeriod
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := .supportedBy RULE_AL_29_1.id effect.template 그리고 ordered finalDate learned 그리고 known learned 그리고
    (.neg (pastDue learned 30) 또는
      extension "adminRetrialShortEnd" "adminRetrialShortExtended" "30일 말일의 토요일·공휴일 연장과 조정일이 확인됨") 그리고
    (.neg (.temporal (.elapsed finalDate 12)) 또는
      extension "adminRetrialLongEnd" "adminRetrialLongExtended" "1년 말일의 토요일·공휴일 연장과 조정일이 확인됨")
  primary := timely.template
  references := [RULE_AL_29_1.id]
  interpretiveCommitments := [
    {phrase := "안 날로부터 30일 이내", choice := "확정판결을 안 날을 제외하여 30일째까지 인정함"
     rationale := "처분 자체를 안 날과 구별하고 말일 연장은 별도 확인함"},
    {phrase := "확정된 날로부터 1년 이내", choice := "확정일의 초일을 제외하고 12개월 경과 전까지로 한정함"
     rationale := "30일과 함께 충족해야 하며 말일 연장 여부가 미상인 채 기간이 지나면 미정으로 남김"}]

def RULE_AL_31_3 : 규범 where
  id := "RULE-AL-31-3"
  title := "제3자 재심 두 기간의 불변기간 성질"
  source := art31_3
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := .supportedBy RULE_AL_29_1.id effect.template
  primary := fixed.template
  references := [RULE_AL_29_1.id,RULE_AL_31_2.id]
  interpretiveCommitments := [
    {phrase := "불변기간", choice := "두 기간 모두의 성질을 표시함"
     rationale := "기간 준수나 소송행위 추후보완의 성립과 구별함"}]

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
     rationale := "청구 자체로 취소판결의 효력을 제거하거나 처분을 되살리지 않음"}]

def retrial := [RULE_AL_31_1,RULE_AL_31_2,RULE_AL_31_3,RULE_AL_31_1_POWER,RULE_AL_31_2_FILED]

end LexKernel.Laws.Statutes.Administration.Judgments
