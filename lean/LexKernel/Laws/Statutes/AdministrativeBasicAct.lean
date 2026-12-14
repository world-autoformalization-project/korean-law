import LexKernel.Laws.Statutes.Administration.Concepts
import LexKernel.Laws.Statutes.Administration.Slots
import LexKernel.Laws.Statutes.Administration.Judgments.Concepts
import LexKernel.Laws.Statutes.RoadAct.Concepts

namespace LexKernel.Laws.Statutes.AdministrativeBasicAct
open Administration

private def article : Source :=
  ⟨"ADMIN-ART-15","제15조",⟨2021,3,23⟩,none,
    "7cf6cee64c25a4dfcd8186984c1c4b9d3e4a3f97915711858ec296db35fa2e1e"⟩
private def splitReason := some "처분의 존재와 유효 통용, 처음부터 무효인 경우를 각각 독립된 판단으로 추적함"

def RULE_ADMIN_15_RECORD : 규범 where
  id := "RULE-ADMIN-15-RECORD"
  title := "처분의 존재 및 기준일 도래"
  source := article
  coupledArticleJustification := splitReason
  category := .constitutive
  regime := .literalOnly
  proponent := "agency"
  pre := .temporal (.dayLE (.event "dispositionDate") .asOf) 그리고
    (사실 "dispositionObserved" "외부에 표시된 이 처분을 독립적으로 확인함" 또는
      .guarded ["sameRoadPermit"] (사실 "sameRoadPermit" "해당 기관·수신인·처분이 이 도로점용허가와 일치함" 그리고
        .temporal (.onOrBefore "roadPermitDate" "dispositionDate") 그리고
        (.temporal (.onOrBefore "dispositionDate" "roadPermitDate") 또는
          사실 "laterPermitDelivery" "이 허가가 허가일 뒤 지정한 처분일에 도달함을 확인함") 그리고
        .supportedBy "RULE-ROAD-61-1-PERMIT" RoadAct.Concepts.permitIssued.template)
        (.cmp (u := .scalar) .eq (.const 0) (.const 1)))
  primary := recorded.template
  references := ["RULE-ROAD-61-1-PERMIT"]
  interpretiveCommitments := [
    {phrase := "처분은"
     choice := "처분이 있은 날과 처분의 존재를 확인함. 도로점용허가 경로는 기관·수신인·처분의 동일성을 요구하고 허가일보다 늦은 처분일은 별도 도달 확인을 요구함"
     rationale := "권능의 입증이 부족해도 별도 관찰에 따른 처분의 존재를 판단할 수 있음. 도달과 처분일 검토는 입력의 전제임"}]

def RULE_ADMIN_15_VOID : 규범 where
  id := "RULE-ADMIN-15-VOID"
  title := "무효인 처분의 처음부터 효력 불발생"
  source := article
  coupledArticleJustification := splitReason
  category := .constitutive
  regime := .literalOnly
  proponent := "challenger"
  pre := .supportedBy RULE_ADMIN_15_RECORD.id recorded.template 그리고 .slot initialNullity
  primary := voidInitially.template
  additional := [.validity "disposition" .void]
  references := [RULE_ADMIN_15_RECORD.id]
  interpretiveCommitments := [
    {phrase := "무효인 처분"
     choice := "처분의 하자에 관한 자료와 구별하여 원시무효 여부는 근거와 이유가 있는 법률 판단으로 받음"
     rationale := "개별 처분의 위법이나 수권 경로 실패만으로 무효를 단정하지 않음"}]

private def continuing (event absent label : String) (competence : Option String) : ConditionExpr :=
  let later := ConditionExpr.temporal (.dayLE .asOf (.event event) 1)
  let condition := match competence with
    | some key => later 또는 .neg (사실 key "해당 소멸 행위를 한 기관에 권한이 있음")
    | none => later
  .guarded [event] condition (사실 absent label)

def RULE_ADMIN_15 : 규범 where
  id := "RULE-ADMIN-15"
  title := "행정처분이 현재 유효한 것으로 통용되는지 여부"
  source := article
  coupledArticleJustification := splitReason
  category := .constitutive
  regime := .literalOnly
  proponent := "agency"
  pre := .supportedBy RULE_ADMIN_15_RECORD.id recorded.template 그리고
    .neg (.slot initialNullity) 그리고
    .guarded ["adminJudgmentDate","adminFinalDate","adminAnnuls","adminFinal","adminPartCovered"]
      (.neg (판단 Judgments.cancelledPart.template) 또는
       .neg (사실 "adminAnnuls" "이 처분을 취소하는 종국판결임") 또는
       .neg (사실 "adminFinal" "그 판결의 확정과 효력 유지를 확인함") 또는
       .neg (사실 "adminPartCovered" "평가하는 처분의 이 부분이 취소 주문에 포함됨"))
      (.cmp (u := .scalar) .eq (.const 1) (.const 1)) 그리고
    continuing "annulmentEffectiveDate" "noAnnulment" "기준일까지 별도 심사하는 판결 외에 취소 없음" (some "competentAnnulment") 그리고
    continuing "withdrawalEffectiveDate" "noWithdrawal" "기준일까지 철회 없음" (some "competentWithdrawal") 그리고
    continuing "dispositionExpiryDate" "noOtherExpiry" "기준일까지 기간 만료 등 다른 소멸 사유 없음" none
  primary := operative.template
  references := [RULE_ADMIN_15_RECORD.id,"RULE-AL-29-1-CANCEL","RULE-AL-29-1-CANCEL-2017"]
  interpretiveCommitments := [
    {phrase := "취소", choice := "취소판결 기록이 있는 경우 이 처분 부분을 취소한 확정판결도 확인함"
     rationale := "판본 공백을 취소 부존재로 보지 않음. 해당 부분이 취소되지 않은 자료와 그 밖의 취소 부존재를 따로 확인함"},
    {phrase := "소멸되기 전까지는"
     choice := "취소·철회의 권한과 효력일 및 기타 소멸일을 분리하여 각 효력일 전날까지만 통용을 인정함"
     rationale := "평가 단위 밖의 소멸, 효력정지, 소급 범위는 별도 검토하며 제소나 제소기간 경과만으로 효과를 바꾸지 않음"},
    {phrase := "유효한 것으로 통용된다"
     choice := "처분의 적법성과 구별하고 무효 여부 미정은 그대로 보존함"
     rationale := "단서의 입증 부족만으로 처음부터 효력이 있다고 확정하지 않음"}]

def statute : StatutePackage where
  lawPath := "statutes/administrative_basic_act"
  title := "행정기본법"
  statuteId := "KR-LAW-ADMIN-BASIC"
  rules := [RULE_ADMIN_15_RECORD,RULE_ADMIN_15_VOID,RULE_ADMIN_15]

end LexKernel.Laws.Statutes.AdministrativeBasicAct
