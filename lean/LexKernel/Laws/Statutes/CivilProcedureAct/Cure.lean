import LexKernel.Laws.CureTarget
import LexKernel.Laws.Statutes.CivilProcedureAct.Concepts
import LexKernel.Laws.Statutes.CivilProcedureAct.Sources
import LexKernel.Laws.Statutes.CivilProcedureAct.Slots

namespace LexKernel.Laws.Statutes.CivilProcedureAct

def cureStart := "cureObstacleEndedDate"
def foreignAtRemoval := 사실 "curePartyAbroadAtRemoval" "사유가 없어진 당시 이 당사자가 외국에 있었음"
private def missed := CureTarget.civilMissed 그리고
  pastDue "civilPeremptoryLastDay" 0

private def holiday (confirmation last label : String) :=
  사실 confirmation label 그리고 ConditionExpr.temporal (.dayLE .asOf (.event last))

def curePeriod (foreign : ConditionExpr) : ConditionExpr :=
  let longer := ConditionExpr.neg (pastDue cureStart 30) 또는
    holiday "cureThirtyExtended" "cureThirtyAdjustedEnd" "30일 말일의 토요일·공휴일 연장과 조정일이 확인됨"
  .neg (pastDue cureStart 14) 또는
    ((.neg foreign 또는 longer) 그리고
      holiday "cureTwoWeeksExtended" "cureTwoWeeksAdjustedEnd" "2주 말일의 토요일·공휴일 연장과 조정일이 확인됨") 또는
    (foreign 그리고 longer)

private def splitStart := some "사유 소멸 시점에 적용할 조항과 해당 소송행위의 추후보완 가능성을 분리함"

def RULE_CIVPROC_173_1_START : 규범 where
  id := "RULE-CIVPROC-173-1-START"
  title := "추후보완의 장애 사유가 없어진 날의 도래"
  source := CIVPROC_ART_173_1
  coupledArticleJustification := splitStart
  anchor := cureStart
  regime := .literalOnly
  category := .constitutive
  proponent := "cureApplicant"
  pre := .temporal (.dayLE (.event cureStart) .asOf)
  primary := Concepts.cureStartReached.template
  interpretiveCommitments := [
    {phrase := "그 사유가 없어진 날", choice := "사유 소멸일에 적용되는 조항에서 해당 사건의 기산 원인을 확인함"
     rationale := "준용을 정하는 법률이 먼저 시행된 경우에도 이 조의 판본 공백을 유지함"}]

private def reached := ConditionExpr.supportedBy RULE_CIVPROC_173_1_START.id Concepts.cureStartReached.template

def RULE_CIVPROC_173_1 : 규범 where
  id := "RULE-CIVPROC-173-1"
  title := "불변기간을 놓친 당사자의 소송행위 추후보완 가능성"
  source := CIVPROC_ART_173_1
  coupledArticleJustification := splitStart
  anchor := cureStart
  regime := .literalOnly
  category := .constitutive
  proponent := "cureApplicant"
  pre := (.slot obstacle 그리고 .slot unavoidable) 그리고 reached 그리고
    .clause "period" (missed 그리고 curePeriod foreignAtRemoval)
  primary := Concepts.cureAvailable.template
  references := [RULE_CIVPROC_173_1_START.id]
  interpretiveCommitments := [
    {phrase := "책임질 수 없는 사유", choice := "해당 장애로 기간을 지킬 수 없었던 사실과 그 사유의 귀책에 관한 법률 판단을 구분함"
     rationale := "장애의 증명만으로 무귀책을 인정하지 않으며 귀책 판단에 증명책임을 적용하지 않음",status := .openForPlane2},
    {phrase := "그 사유가 없어진 날부터", choice := "사유 소멸일을 제외한 14일 또는 30일과 확인된 휴일 연장을 적용함"
     rationale := "불변기간의 원래 말일과 추후보완 기간의 기산 원인을 구별함. 실제 보완이나 상소의 적법성은 별도임"},
    {phrase := "외국에 있던 당사자", choice := "사유 소멸 당시 해당 당사자의 소재를 확인함"
     rationale := "주소·거소, 신청 시점의 체류와 구분함"}]

def RULE_CIVPROC_173_2 : 규범 where
  id := "RULE-CIVPROC-173-2"
  title := "추후보완 기간에 대한 제172조 적용 배제"
  source := CIVPROC_ART_173_2
  anchor := cureStart
  regime := .literalOnly
  category := .constitutive
  proponent := "cureApplicant"
  pre := reached 그리고 .clause "missed" missed
  primary := Concepts.noCourtAdjustment.template
  references := [RULE_CIVPROC_173_1.id,RULE_CIVPROC_173_1_START.id]
  interpretiveCommitments := [
    {phrase := "제1항의 기간", choice := "추후보완 기간에 한해 신축 및 부가기간 규정의 적용 배제를 표시함"
     rationale := "원래의 불변기간이나 휴일에 따른 말일 계산에 전이하지 않음"}]

end LexKernel.Laws.Statutes.CivilProcedureAct
