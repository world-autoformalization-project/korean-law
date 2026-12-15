import LexKernel.NormativeIR.Office
import LexKernel.Laws.Statutes.Administration.Judgments.Effects

namespace LexKernel.Laws.Statutes.Administration.Judgments

private def splitAgency := some "대상 행정청과 후속 처분의 일부 사유에 대한 저촉 판단을 분리함"

def RULE_AL_30_1 : 규범 where
  id := "RULE-AL-30-1"
  title := "해당 취소 사건에 관하여 기속되는 행정청"
  source := art30_1
  coupledArticleJustification := splitAgency
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := .clause "instrument" cancellation 그리고
    (사실 "adminAgencyIsParty" "평가하는 행정청이 이 취소소송의 당사자임" 또는 .slot related)
  primary := bound.template
  references := cancellationSources
  interpretiveCommitments := [
    {phrase := "그 밖의 관계행정청", choice := "이 사건과 행정청의 관계를 별도 심사함"
     rationale := "제3자에게 미치는 처분 취소의 효과만으로 그 사람에게 행정청의 의무를 지우지 않음"
     status := .openForPlane2}]

def RULE_AL_23_6 : 규범 where
  id := "RULE-AL-23-6"
  title := "집행정지결정에 대한 행정청 기속 규정의 준용"
  source := art23_6
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := stayInForce
  primary := agencyAdaptation.template
  references := [RULE_AL_23_2.id,RULE_AL_30_1.id]
  mutatis := some ⟨RULE_AL_30_1.id,"RULE-AL-23-6-APPLIED","instrument",none⟩
  interpretiveCommitments := [
    {phrase := "제30조제1항", choice := "취소 확정판결 요건만 집행정지결정으로 교체하고 기속 대상은 그대로 확인함"
     rationale := "제3자 효력이나 확정판결을 요구하지 않음. 재처분의무와 취소판결에만 관한 저촉 판단은 준용하지 않음"}]

def RULE_AL_30_1_AT_ACT : 규범 where
  id := "RULE-AL-30-1-AT-ACT"
  title := "후속 처분 당시 취소판결로 기속되는 행정청"
  source := art30_1
  coupledArticleJustification := splitAgency
  establishedAt := some "adminLaterActDate"
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := .supportedBy RULE_AL_30_1.id bound.template 그리고 ordered finalDate "adminLaterActDate" 그리고
    사실 "adminLaterAct" "평가하는 행정청이 확정 후 이 사건에 관한 후속 처분을 함"
  primary := boundAtAct.template
  references := [RULE_AL_30_1.id]
  interpretiveCommitments := [
    {phrase := "그 사건에 관하여", choice := "저촉 여부를 판단할 때 후속 처분 당시의 기속 대상을 확인함"
     rationale := "확정일과 같으면 확정 후에 한 처분이라는 별도 확인이 필요함. 후일 생긴 관계는 소급하지 않음"}]

def RULE_AL_30_1_CONFLICT : 규범 where
  id := "RULE-AL-30-1-CONFLICT"
  title := "후속 처분의 해당 사유와 취소판결의 기속력 저촉"
  source := art30_1
  coupledArticleJustification := splitAgency
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := cancellation 그리고 .supportedBy RULE_AL_30_1_AT_ACT.id boundAtAct.template 그리고
    (.both (.slot overlapFacts) (.slot overlap)) 그리고 .slot inconsistent
  primary := conflict.template
  references := RULE_AL_30_1_AT_ACT.id :: cancellationSources
  interpretiveCommitments := [
    {phrase := "그 사건에 관하여", choice := "후속 처분의 사유와 기간을 분리하고 사실관계 중복과 판결 취지 저촉을 함께 심사함"
     rationale := "같은 대상에 대한 새 처분이라는 이유만으로 모든 사유를 배제하거나 새 소송의 허부를 단정하지 않음"
     status := .openForPlane2}]

private def splitDuty := some "재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함"

def RULE_AL_30_2 : 규범 where
  id := "RULE-AL-30-2"
  title := "신청에 대한 거부처분 취소의 재처분 근거"
  source := art30_2
  establishedAt := some finalDate
  coupledArticleJustification := splitDuty
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := cancellation 그리고 사실 "adminPriorApplication" "이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임" 그리고
    .clause "cause" (사실 "adminRefusal" "이전 신청에 대한 거부처분임")
  primary := reconsider.template
  references := cancellationSources
  interpretiveCommitments := [
    {phrase := "판결에 의하여 취소되는 처분", choice := "확정일에 해당 부분의 신청과 취소 사유를 함께 확인함"
     rationale := "확정일 뒤에 비로소 충족한 사정을 이전의 의무 발생 근거로 사용하지 않음"}]

def RULE_AL_30_3 : 규범 where
  id := "RULE-AL-30-3"
  title := "신청에 따른 처분이 절차 위법으로 취소된 경우의 준용"
  source := art30_3
  establishedAt := some finalDate
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := cancellation 그리고 사실 "adminPriorApplication" "이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임" 그리고
    사실 "adminProceduralGround" "이 부분의 취소 이유가 절차의 위법임"
  primary := procedural.template
  references := RULE_AL_30_2.id :: cancellationSources
  mutatis := some ⟨RULE_AL_30_2.id,"RULE-AL-30-3-APPLIED","cause",none⟩
  interpretiveCommitments := [
    {phrase := "신청에 따른 처분", choice := "신청과 취소의 연결을 유지하고 거부처분 요건을 절차 위법 사유로 바꿈"
     rationale := "직권 처분의 취소까지 신청에 대한 재처분의무를 확장하지 않음"}]

private def redecision : Office.Power :=
  ⟨⟨⟨"agency"⟩,⟨"issuingAgency"⟩⟩,{id := "decide_prior_application"},⟨"priorApplication"⟩⟩

private def duty : ObligationSpec where
  duty := .duty "agency" "applicant" (redecision.action true)
  objectId := "priorApplication"
  jurisdiction := "KR"
  accrual := some {trigger := {event := finalDate}, onExpiry := .unresolved}
  performances := [⟨"RULE-AL-30-2-PERFORM",performed.template⟩]

def RULE_AL_30_2_DUTY : 규범 where
  id := "RULE-AL-30-2-DUTY"
  title := "처분청의 이전 신청에 대한 재처분의무"
  source := art30_2
  coupledArticleJustification := splitDuty
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := cancellation 그리고 (.supportedBy RULE_AL_30_2.id reconsider.template 또는
    .supportedBy "RULE-AL-30-3-APPLIED" reconsider.template)
  primary := dutyArises.template
  additional := [.position duty.duty]
  obligation := some duty
  references := [RULE_AL_30_2.id,"RULE-AL-30-3-APPLIED"] ++ cancellationSources
  interpretiveCommitments := [
    {phrase := "다시 이전의 신청에 대한 처분", choice := "해당 신청과 처분청에 관해 확정일에 발생하는 단일 의무로 기록함"
     rationale := "거부와 절차 위법이 겹쳐도 같은 재처분을 두 번 요구하지 않음. 인용 여부와 이행 기한은 확정하지 않음"}]

private def newDecision := redecision.template "applicant"

def RULE_AL_30_2_AUTHORITY : 규범 where
  id := "RULE-AL-30-2-AUTHORITY"
  title := "재처분 사안에서 해당 처분청의 권한 확인"
  source := art30_2
  coupledArticleJustification := splitDuty
  regime := .literalOnly
  category := .competence
  proponent := "agency"
  pre := .supportedBy RULE_AL_30_2_DUTY.id (.position duty.duty) 그리고 .slot competence 그리고 cancellation
  primary := newDecision
  references := RULE_AL_30_2_DUTY.id :: cancellationSources
  interpretiveCommitments := [
    {phrase := "그 처분을 행한 행정청", choice := "확정일에 발생한 해당 의무와 심사 시점의 권한을 각각 확인함"
     rationale := "당시 발생하지 않은 의무는 이행 근거가 될 수 없음. 재처분 시점의 권한은 별도임",status := .openForPlane2}]

private def renewed := "adminReconsideredDate"

def RULE_AL_30_2_PERFORM : 규범 where
  id := "RULE-AL-30-2-PERFORM"
  title := "판결 취지에 따른 이전 신청의 실제 재처분"
  source := art30_2
  coupledArticleJustification := splitDuty
  regime := .literalOnly
  category := .competence
  proponent := "agency"
  exerciseAt := some renewed
  exc := undatedAbsence renewed (사실 "adminNoReconsideration" "기준일까지 이 신청에 대한 재처분이 없음")
  pre := .supportedBy RULE_AL_30_2_AUTHORITY.id newDecision 그리고 ordered finalDate renewed 그리고
    사실 "adminSameApplication" "해당 처분청이 확정 후 동일한 신청에 대해 재처분함" 그리고 .slot compliance
  primary := performed.template
  references := [RULE_AL_30_2_AUTHORITY.id]
  interpretiveCommitments := [
    {phrase := "판결의 취지에 따라", choice := "동일 신청의 재처분인지와 그 내용이 판결 취지에 맞는지 별도로 심사함"
     rationale := "다른 신청의 처리나 취소된 처분의 단순 반복으로 이 의무를 이행한 것으로 보지 않음"
     status := .openForPlane2}]

def agencies := [RULE_AL_30_1,RULE_AL_23_6,RULE_AL_30_1_AT_ACT,RULE_AL_30_1_CONFLICT,RULE_AL_30_2,RULE_AL_30_3,
  RULE_AL_30_2_DUTY,RULE_AL_30_2_AUTHORITY,RULE_AL_30_2_PERFORM]

end LexKernel.Laws.Statutes.Administration.Judgments
