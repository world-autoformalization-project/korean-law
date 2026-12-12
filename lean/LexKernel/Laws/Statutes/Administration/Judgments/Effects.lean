import LexKernel.Laws.Statutes.AdministrativeBasicAct
import LexKernel.Laws.Statutes.Administration.Judgments.Sources
import LexKernel.Laws.Statutes.Administration.Judgments.Slots

namespace LexKernel.Laws.Statutes.Administration.Judgments

def finalDate := "adminFinalDate"
def known (k : String) : ConditionExpr := .temporal (.dayLE (.event k) .asOf)
def ordered (a b : String) : ConditionExpr := .temporal (.onOrBefore a b)
def recordedAct := ConditionExpr.supportedBy AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id recorded.template
private def instrument := "adminJudgmentDate"

def RULE_AL_29_1_CANCEL : 규범 where
  id := "RULE-AL-29-1-CANCEL"
  title := "취소 확정판결이 미치는 처분 부분"
  source := art29_1
  anchor := finalDate
  coupledArticleJustification := some "취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함"
  regime := .literalOnly
  category := .constitutive
  proponent := "plaintiff"
  pre := recordedAct 그리고 ordered "dispositionDate" instrument 그리고 ordered instrument finalDate 그리고
    known finalDate 그리고
    사실 "adminAnnuls" "이 처분을 취소하는 종국판결임" 그리고
    사실 "adminFinal" "그 판결의 확정과 효력 유지를 확인함" 그리고
    사실 "adminPartCovered" "평가하는 처분의 이 부분이 취소 주문에 포함됨"
  primary := cancelledPart.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id]
  interpretiveCommitments := [
    {phrase := "취소하는 확정판결", choice := "확정일과 그 날의 취소 범위에 대해 독립적으로 확인한 재판 기록을 요구함"
     rationale := "확정일로 판본을 선택함. 제소·기간 준수나 본안의 타당성으로 확정 여부를 추론하지 않음"},
    {phrase := "처분등", choice := "한 번에 처분 하나의 분리된 부분 하나를 평가함"
     rationale := "취소 범위 밖으로 효력을 전파하지 않으며 취소의 소급 범위는 판단하지 않음"}]

def RULE_AL_29_1_CANCEL_2017 : 규범 := {RULE_AL_29_1_CANCEL with
  id := "RULE-AL-29-1-CANCEL-2017"
  source := art29_1_2017}

/-- Either edition can establish this exact part. Outside both intervals
    the compiler preserves a coverage gap, including under negation. -/
def cancellation := ConditionExpr.judgment cancelledPart.template
def cancellationSources := [RULE_AL_29_1_CANCEL.id,RULE_AL_29_1_CANCEL_2017.id]
private def third := 사실 "adminThirdParty" "소송 당사자가 아닌 제3자임"

def RULE_AL_29_1 : 규범 where
  id := "RULE-AL-29-1"
  title := "취소 확정판결의 제3자에 대한 효력"
  source := art29_1
  coupledArticleJustification := RULE_AL_29_1_CANCEL.coupledArticleJustification
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := .clause "instrument" cancellation 그리고 third
  primary := effect.template
  references := cancellationSources

def RULE_AL_29_1_2017 : 규범 := {RULE_AL_29_1 with
  id := "RULE-AL-29-1-2017"
  source := art29_1_2017}

private def direct (id : String) (producer : StatutoryRule) : 규범 where
  id := id
  title := "취소 확정판결 자체의 제3자 효력 확인"
  source := producer.source
  coupledArticleJustification := some "제2항에 따른 결정의 효력을 제외하고 해당 판본의 제1항 직접 적용만 식별함"
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := .supportedBy producer.id effect.template
  primary := judgmentEffect.template
  references := [producer.id]
  interpretiveCommitments := [
    {phrase := "확정판결", choice := "제1항의 해당 판본에서 취소 확정판결로 인한 직접 효력을 확인함"
     rationale := "준용에 의한 결정의 제3자 효력을 취소판결에 대한 재심의 근거로 삼지 않음"}]

def RULE_AL_29_1_DIRECT : 규범 := direct "RULE-AL-29-1-DIRECT" RULE_AL_29_1
def RULE_AL_29_1_DIRECT_2017 : 규범 := direct "RULE-AL-29-1-DIRECT-2017" RULE_AL_29_1_2017

private def liftOrder := ConditionExpr.guarded ["adminStayDate"]
  (pastDue "adminStayDate" 0 (.event "adminLiftDate") 또는
   (ordered "adminStayDate" "adminLiftDate" 그리고 ordered "adminLiftDate" "adminStayDate" 그리고
    사실 "adminLiftLaterSameDay" "같은 날 이 집행정지결정 뒤에 정지 취소결정이 있었음"))
  (.cmp (u := .scalar) .eq (.const 1) (.const 1))

def RULE_AL_24_1 : 규범 where
  id := "RULE-AL-24-1"
  title := "해당 처분 부분에 관한 집행정지 취소결정의 효력 확인"
  source := art24_1
  anchor := "adminLiftDate"
  regime := .literalOnly
  category := .constitutive
  proponent := "agency"
  pre := liftOrder 그리고 recordedAct 그리고 ordered "dispositionDate" "adminLiftDate" 그리고
    known "adminLiftDate" 그리고 사실 "adminLift" "제24조 집행정지 취소결정이 해당 처분 부분에 관하여 효력을 가짐"
  primary := effectiveLift.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id]
  interpretiveCommitments := [
    {phrase := "집행정지의 결정을 취소", choice := "해당 정지결정을 취소하는 실제 결정의 효력을 확인함"
     rationale := "공공복리나 사유 소멸만으로 취소결정을 추정하지 않음. 정지결정의 확정과 취소 요건 심사는 범위 밖임"}]

private def lifted := ConditionExpr.supportedBy RULE_AL_24_1.id effectiveLift.template

def RULE_AL_23_2 : 규범 where
  id := "RULE-AL-23-2"
  title := "해당 처분 부분에 관한 집행정지결정의 효력 확인"
  source := art23_2
  anchor := "adminStayDate"
  regime := .literalOnly
  category := .constitutive
  proponent := "plaintiff"
  pre := recordedAct 그리고 ordered "dispositionDate" "adminStayDate" 그리고 known "adminStayDate" 그리고
    사실 "adminStay" "제23조 집행정지결정이 해당 처분 부분에 관하여 효력을 가짐" 그리고
    .guarded ["adminLiftDate","adminLift"] (.neg lifted) (.cmp (u := .scalar) .eq (.const 1) (.const 1))
  primary := effectiveStay.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id,RULE_AL_24_1.id]
  interpretiveCommitments := [
    {phrase := "전부 또는 일부의 정지", choice := "처분의 효력·집행·절차 속행 중 지정된 대상과 범위에 관해 실제 효력이 있는 결정만 확인함"
     rationale := "주문과 효력은 독립 자료임. 발령 요건 충족이나 다른 부분의 정지, 원처분의 취소를 추론하지 않음"},
    {phrase := "정지", choice := "같은 부분의 정지 취소 기록이 있으면 효력과 선후를 추가 확인함"
     rationale := "정지와 취소가 같은 날인 경우 별도의 순서 자료를 요구함"}]

def stayInForce := ConditionExpr.supportedBy RULE_AL_23_2.id effectiveStay.template

private def adaptation (id label : String) (result : Judgment)
    (condition : ConditionExpr) (sourceRule : String) (source : Source := art29_2)
    (target : StatutoryRule := RULE_AL_29_1) : 규범 where
  id := id
  title := label ++ "의 제3자 효력 준용"
  source := source
  coupledArticleJustification := some "집행정지결정과 그 취소결정의 대상을 별도로 추적함"
  regime := .literalOnly
  category := .constitutive
  proponent := "thirdParty"
  pre := condition
  primary := result
  references := [target.id,sourceRule]
  mutatis := some ⟨target.id,id ++ "-APPLIED","instrument",none⟩
  interpretiveCommitments := [
    {phrase := "준용한다", choice := "각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함"
     rationale := "결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음"}]

def RULE_AL_29_2_STAY : 규범 := adaptation "RULE-AL-29-2-STAY"
  "제23조 집행정지결정" stay.template stayInForce RULE_AL_23_2.id
def RULE_AL_29_2_LIFT : 규범 := adaptation "RULE-AL-29-2-LIFT"
  "제24조 집행정지 취소결정" lift.template lifted RULE_AL_24_1.id
def RULE_AL_29_2_STAY_2017 : 규범 := adaptation "RULE-AL-29-2-STAY-2017"
  "제23조 집행정지결정" stay.template stayInForce RULE_AL_23_2.id art29_2_2017 RULE_AL_29_1_2017
def RULE_AL_29_2_LIFT_2017 : 규범 := adaptation "RULE-AL-29-2-LIFT-2017"
  "제24조 집행정지 취소결정" lift.template lifted RULE_AL_24_1.id art29_2_2017 RULE_AL_29_1_2017

def effects := [RULE_AL_29_1_CANCEL_2017,RULE_AL_29_1_CANCEL,RULE_AL_29_1_2017,
  RULE_AL_29_1_DIRECT_2017,RULE_AL_29_1_DIRECT,
  RULE_AL_29_1,RULE_AL_23_2,RULE_AL_24_1,RULE_AL_29_2_STAY_2017,RULE_AL_29_2_LIFT_2017,
  RULE_AL_29_2_STAY,RULE_AL_29_2_LIFT]

end LexKernel.Laws.Statutes.Administration.Judgments
