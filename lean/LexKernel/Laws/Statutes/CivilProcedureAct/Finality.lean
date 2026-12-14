import LexKernel.Laws.Statutes.CivilProcedureAct.Concepts
import LexKernel.Laws.Statutes.CivilProcedureAct.Sources
import LexKernel.Laws.Statutes.CivilProcedureAct.Slots

namespace LexKernel.Laws.Statutes.CivilProcedureAct

def announced := "civilJudgmentDate"
private def lastDay := "civilAppealLastDay"
private def appeal := "civilAppealDate"
def occurred (k : String) : ConditionExpr := .temporal (.dayLE (.event k) .asOf)
def beforeOrOn (a b : String) : ConditionExpr := .temporal (.onOrBefore a b)
def withinEdition : ConditionExpr :=
  .temporal (.dayLE (.fixed CIVPROC_ART_498.startDate) (.event announced)) 그리고 occurred announced

private def period := withinEdition 그리고 beforeOrOn announced lastDay
private def noAppeal := 사실 "civilNoTimelyAppeal" "상소기간 내 이 부분에 대한 적법한 상소제기가 없었음"

private def timelyAppeal : ConditionExpr :=
  .guarded [appeal]
    ((occurred appeal 그리고 beforeOrOn announced appeal 그리고 beforeOrOn appeal lastDay 그리고
      .slot admissibleAppeal) 또는 (.neg (occurred appeal) 그리고 .neg noAppeal))
    (.neg noAppeal)

private def divided := some "상소로 인한 확정 장애와 기간 도과 후의 제한된 확정 판단을 구별함"

def RULE_CIVPROC_498_BAR : 규범 where
  id := "RULE-CIVPROC-498-BAR"
  title := "상소기간 또는 기간 내 적법한 상소에 따른 확정 차단"
  source := CIVPROC_ART_498
  coupledArticleJustification := divided
  regime := .literalOnly
  category := .constitutive
  proponent := "appellant"
  pre := period 그리고 (.neg (pastDue lastDay 0) 또는 timelyAppeal)
  primary := Concepts.finalityBar.template
  interpretiveCommitments := [
    {phrase := "상소를 제기할 수 있는 기간", choice := "상소 가능한 부분 하나에 대해 계산을 마친 상소기간 말일을 받아 당일까지 확정 장애로 둠"
     rationale := "송달·불변기간·휴일 조정과 포기 여부는 별도의 심사가 필요함"},
    {phrase := "적법한 상소제기", choice := "이 부분의 상소 한 건에 관해 실제 제기일을 우선하고 적법성은 별도 법률 판단으로 받음"
     rationale := "기간 내 제기한 적법한 상소의 취하나 상급심 재판은 이 경로의 범위 밖임"
     status := .openForPlane2}]

def RULE_CIVPROC_498 : 규범 where
  id := "RULE-CIVPROC-498"
  title := "상소기간이 지난 민사판결 부분의 확정 확인"
  source := CIVPROC_ART_498
  coupledArticleJustification := divided
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := period 그리고 pastDue lastDay 0 그리고 .neg timelyAppeal 그리고
    .neg (판단 Concepts.finalityBar.template) 그리고
    사실 "civilOtherFinalityRequirements" "이 부분에 대한 그 밖의 확정 요건을 충족하고 확정 효력이 유지됨" 그리고
    .guarded [appeal] (beforeOrOn announced appeal)
      (.cmp (u := .scalar) .eq (.const 1) (.const 1))
  primary := Concepts.finalJudgment.template
  references := [RULE_CIVPROC_498_BAR.id]
  interpretiveCommitments := [
    {phrase := "확정되지 아니한다", choice := "상소기간 도과와 적법한 상소가 없다는 자료 및 나머지 요건을 모두 요구함"
     rationale := "장애 경로가 배제되거나 자료가 없는 경우 그 사실만으로 확정을 인정하지 않음"}]

def finality : ConditionExpr := .supportedBy RULE_CIVPROC_498.id Concepts.finalJudgment.template

end LexKernel.Laws.Statutes.CivilProcedureAct
