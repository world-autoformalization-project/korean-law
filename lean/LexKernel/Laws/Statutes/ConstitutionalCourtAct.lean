import LexKernel.NormativeIR.Cessation
import LexKernel.Laws.Statutes.ConstitutionalCourtAct.Concepts
import LexKernel.Laws.Statutes.ConstitutionalCourtAct.Slots
import LexKernel.Laws.Statutes.CriminalProcedureAct.Concepts

namespace LexKernel.Laws.Statutes.ConstitutionalCourtAct

private def decision := "unconstitutionalityDate"
private def prior := "priorConstitutionalityDate"
private def issued : ConditionExpr :=
  사실 "normDeclaredUnconstitutional" "대상 법률 또는 조항에 대한 위헌결정이 있음" 그리고
  .temporal (.dayLE (.event decision) .asOf)
private def hadPrior := 사실 "priorConstitutionality" "같은 대상에 대한 선행 합헌결정이 있음"
private def split3 := some "전부 소급과 종전 합헌결정 다음 날까지의 소급은 효력 상실의 기산점이 다름"

def RULE_CCA_47_1 : 규범 where
  id := "RULE-CCA-47-1"
  title := "위헌결정의 기관 기속"
  anchor := decision
  source := ⟨"CCA-ART-47-1","제47조 제1항",⟨2014,5,20⟩,none,
    "5c57550cd6511aa41fc28ea00badd2f97793f0d4a53d93ccbc2437e536885a9f"⟩
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := issued 그리고 (사실 "reviewBodyIsCourt" "이 기관은 법원임" 또는
    사실 "reviewBodyIsStateOrgan" "이 기관은 그 밖의 국가기관임" 또는
    사실 "reviewBodyIsLocalGovernment" "이 기관은 지방자치단체임")
  primary := Concepts.binds.template
  interpretiveCommitments := [
    {phrase := "기속", choice := "위헌결정의 존재와 대상 및 수범기관을 연결함"
     rationale := "판단 이유의 타당성이나 개별인의 유무죄를 도출하지 않음"},
    {phrase := "위헌결정", choice := "결정일로 기속 및 효력 상실 조항의 판본을 선택함"
     rationale := "수록 전 결정은 판본 공백으로 두고 결정이 없었다고 보지 않음"}]

def RULE_CCA_47_2 : 규범 where
  id := "RULE-CCA-47-2"
  title := "위헌결정일로부터의 효력 상실"
  anchor := decision
  source := ⟨"CCA-ART-47-2","제47조 제2항",⟨2014,5,20⟩,none,
    "26c59574532bb36697f938d52f40bcd6d2c334f44f823fe2cb9025875c4de3ef"⟩
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := issued 그리고 .neg (.slot penal)
  primary := Concepts.prospective.template
  interpretiveCommitments := [
    {phrase := "결정이 있는 날부터", choice := "제3항이 적용되지 않는 대상은 결정일을 포함함"
     rationale := "형벌 관련성 미확정은 비형벌 규정으로 간주하지 않음"}]

def RULE_CCA_47_3 : 규범 where
  id := "RULE-CCA-47-3"
  title := "형벌 조항의 효력 상실과 전부 소급"
  anchor := decision
  source := ⟨"CCA-ART-47-3","제47조 제3항",⟨2014,5,20⟩,none,
    "ed82367abcf4787450c891074093068d895623235c3c9815d71d40b802f9d466"⟩
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  coupledArticleJustification := split3
  pre := issued 그리고 .slot penal 그리고 .neg hadPrior 그리고
    .guarded [prior] (.cmp (u := .scalar) .eq (.const 0) (.const 1))
      (.cmp (u := .scalar) .eq (.const 0) (.const 0))
  primary := Concepts.retroactive.template
  interpretiveCommitments := [
    {phrase := "소급하여", choice := "종전 합헌결정의 부재가 확인되어야 전부 소급함"
     rationale := "자료 공백으로 소급 범위를 넓히지 않음"}]

def RULE_CCA_47_3_LIMIT : 규범 where
  id := "RULE-CCA-47-3-LIMIT"
  title := "종전 합헌결정 다음 날부터의 효력 상실"
  anchor := decision
  source := RULE_CCA_47_3.source
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  coupledArticleJustification := split3
  pre := issued 그리고 .slot penal 그리고 hadPrior 그리고
    .temporal (.dayLE (.event prior) (.event decision) 1)
  primary := Concepts.limited.template
  interpretiveCommitments := [
    {phrase := "그 결정이 있는 날의 다음 날", choice := "해당 대상에 관하여 적용할 종전 합헌결정의 날짜를 확인함"
     rationale := "같은 날이나 장래의 결정을 선행 결정으로 쓰지 않으며 복수 결정 간 선택은 입력에서 밝힘"}]

private def convictionFinal := "convictionFinalDate"
private def convictionJudgment := "convictionJudgmentDate"
private def split4 := some "소급 기간과 겹칠 가능성이 있는 유죄 확정판결과 해당 판결에 대한 실제 청구사유를 구별함"

def RULE_CCA_47_4_SCOPE : 규범 where
  id := "RULE-CCA-47-4-SCOPE"
  title := "형벌 조항의 소급 실효와 유죄판결의 시간상 중복 가능성"
  source := ⟨"CCA-ART-47-4","제47조 제4항",⟨2014,5,20⟩,none,
    "75c04f676ce52db4da42f32ba25d82042b895da9cabfec273e2814ed38c162fc"⟩
  coupledArticleJustification := split4
  regime := .criminalStrict
  category := .constitutive
  proponent := "applicant"
  pre := 사실 "finalConvictionBasedOnReviewedNorm" "이 조항에 근거한 해당 유죄판결이 확정됨" 그리고
    .temporal (.dayLE (.event convictionFinal) .asOf) 그리고
    .guarded [convictionJudgment] (.temporal (.onOrBefore convictionJudgment convictionFinal))
      (.cmp (u := .scalar) .eq (.const 1) (.const 1)) 그리고
    (.supportedBy RULE_CCA_47_3.id Concepts.retroactive.template 또는
      (.supportedBy RULE_CCA_47_3_LIMIT.id Concepts.limited.template 그리고
       .temporal (.dayLE (.event prior) (.event convictionFinal) 1)))
  primary := Concepts.temporalOverlap.template
  references := [RULE_CCA_47_3.id,RULE_CCA_47_3_LIMIT.id]
  interpretiveCommitments := [
    {phrase := "제3항의 경우", choice := "전부 소급 또는 제한 소급의 성립을 해당 근거에서 확인함"
     rationale := "해당 조항을 적용한 판결이 소급 기간이 시작되기 전에 이미 확정되었으면 시간상 겹칠 수 없음"},
    {phrase := "근거한", choice := "이미 확정된 뒤 시작하는 소급 구간은 제외하고, 제한 소급이 미치는지는 별도 심사함"
     rationale := "범행일·선고일·확정일 중 어느 하나만으로 구체적 포섭을 긍정하지 않음"
     status := .openForPlane2}]

def RULE_CCA_47_4 : 규범 where
  id := "RULE-CCA-47-4"
  title := "유죄 확정판결에 대한 재심 청구 가능성"
  source := RULE_CCA_47_4_SCOPE.source
  coupledArticleJustification := split4
  regime := .criminalStrict
  category := .constitutive
  proponent := "applicant"
  pre := .supportedBy RULE_CCA_47_4_SCOPE.id Concepts.temporalOverlap.template 그리고
    (.supportedBy RULE_CCA_47_3.id Concepts.retroactive.template 또는
      (.supportedBy RULE_CCA_47_3_LIMIT.id Concepts.limited.template 그리고 .slot withinLimitedLoss))
  primary := Concepts.retrialAvailable.template
  references := [RULE_CCA_47_4_SCOPE.id,RULE_CCA_47_3.id,RULE_CCA_47_3_LIMIT.id]
  interpretiveCommitments := [
    {phrase := "유죄의 확정판결", choice := "제한 소급인 경우 시간상 중복 가능성에 더해 해당 판결에 대한 구체적 적용을 별도 확인함"
     rationale := "청구사유가 인정되어도 재심 개시나 본안 결론을 도출하지 않음",status := .openForPlane2}]

private def split5 := some "위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함"

def RULE_CCA_47_5_REQUEST : 규범 where
  id := "RULE-CCA-47-5-REQUEST"
  title := "위헌결정과 해당 유죄판결을 특정한 실제 재심청구"
  coupledArticleJustification := split5
  anchor := "retrialRequestDate"
  source := ⟨"CCA-ART-47-5","제47조 제5항",⟨2014,5,20⟩,none,
    "c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0"⟩
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := issued 그리고
    사실 "constitutionalRetrialRequested" "해당 유죄판결에 대하여 이 위헌결정을 들어 제4항의 재심을 실제 청구함" 그리고
    .temporal (.onOrBefore decision "retrialRequestDate") 그리고
    .temporal (.onOrBefore "convictionFinalDate" "retrialRequestDate") 그리고
    .temporal (.dayLE (.event "retrialRequestDate") .asOf)
  primary := Concepts.retrialInvoked.template
  interpretiveCommitments := [
    {phrase := "제4항의 재심", choice := "위헌결정과 확정 후 제4항을 원용한 특정 청구의 기록을 확인함"
     rationale := "청구 사실은 위헌결정이 이 유죄판결에 실제로 미치는지에 대한 판단과 구별함"}]

def RULE_CCA_47_5 : 규범 where
  id := "RULE-CCA-47-5"
  title := "위헌결정으로 인한 재심 청구의 형사절차 준용"
  source := RULE_CCA_47_5_REQUEST.source
  coupledArticleJustification := split5
  anchor := "retrialRequestDate"
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := .supportedBy RULE_CCA_47_5_REQUEST.id Concepts.retrialInvoked.template 그리고
    (.supportedBy RULE_CCA_47_4.id Concepts.retrialAvailable.template 또는 .slot procedureForClaim)
  primary := Concepts.adaptedProcedure.template
  references := [RULE_CCA_47_5_REQUEST.id,RULE_CCA_47_4.id,"RULE-CPA-423"]
  mutatis := some ⟨"RULE-CPA-423","RULE-CCA-47-5-FORUM","retrialBasis",none⟩
  interpretiveCommitments := [
    {phrase := "준용한다", choice := "제4항의 사유가 성립하거나 해당 청구의 절차상 포섭을 별도로 확인한 때에 관할 규정을 준용함"
     rationale := "청구사유 부정만으로 관할을 부정하지 않으며 청구 사실만으로 특별 절차의 적용을 단정하지 않음"
     status := .openForPlane2}]

private def applyDismissal (id title target : String) (result : Judgment) : 규범 where
  id := id
  title := title
  source := RULE_CCA_47_5_REQUEST.source
  coupledArticleJustification := split5
  regime := .literalOnly
  category := .constitutive
  proponent := "court"
  pre := .supportedBy "RULE-CCA-47-5-FORUM" CriminalProcedureAct.Concepts.retrialForum.template
  primary := result
  references := ["RULE-CCA-47-5-FORUM",target]
  mutatis := some ⟨target,id ++ "-APPLIED","forum",none⟩
  interpretiveCommitments := [
    {phrase := "준용한다", choice := "이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함"
     rationale := "제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함"}]

def RULE_CCA_47_5_DISMISS : 규범 := applyDismissal "RULE-CCA-47-5-DISMISS"
  "이유 없는 청구의 기각결정 의무에 관한 규정 준용" "RULE-CPA-434-1" Concepts.refersDismissal.template
def RULE_CCA_47_5_REPEAT : 규범 := applyDismissal "RULE-CCA-47-5-REPEAT"
  "동일한 이유의 재청구 제한에 관한 규정 준용" "RULE-CPA-434-2" Concepts.refersRepeat.template

def cessation : List Cessation.Path := [
  ⟨RULE_CCA_47_2.id,.event decision⟩,
  ⟨RULE_CCA_47_3.id,.inception⟩,
  ⟨RULE_CCA_47_3_LIMIT.id,.dayAfter prior⟩]

def statute : StatutePackage where
  lawPath := "statutes/constitutional_court_act"
  title := "헌법재판소법"
  statuteId := "KR-LAW-CONSTITUTIONAL-COURT-ACT"
  rules := [RULE_CCA_47_1,RULE_CCA_47_2,RULE_CCA_47_3,RULE_CCA_47_3_LIMIT,
    RULE_CCA_47_4_SCOPE,RULE_CCA_47_4,RULE_CCA_47_5_REQUEST,RULE_CCA_47_5,
    RULE_CCA_47_5_DISMISS,RULE_CCA_47_5_REPEAT]

end LexKernel.Laws.Statutes.ConstitutionalCourtAct
