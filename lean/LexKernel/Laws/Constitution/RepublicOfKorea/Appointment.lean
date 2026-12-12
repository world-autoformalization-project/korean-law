import LexKernel.Laws.Constitution.RepublicOfKorea.Presidency

namespace LexKernel.Laws.Constitution.RepublicOfKorea

/-- A prospective roster including exactly one candidate. Each row occupies
    one seat, classified by its required route, independently of the evidence
    that the candidate actually went through that route. -/
private def seats : RosterSpec where
  id := "justiceSeats"
  classes := ["assembly","chiefJustice","residual","assemblyCandidate","chiefJusticeCandidate","residualCandidate"]

private def n (classes : List String) : ValueExpr .scalar := .count seats.id classes
private def withinQuota (route candidate : String) : ConditionExpr :=
  .cmp .ge (.const 3) (n [route,candidate])
private def proposed (candidate : String) : ConditionExpr :=
  .cmp .eq (n [candidate]) (.const 1)

def compositionScope := some "재판관의 임명 권능, 개별 행사와 재판소 정원 충족의 판단 단위가 다름"
private def selectionScope := some "제3항의 자리별 선정 요건과 선출·지명된 후보자에 대한 임명 의무를 별도로 확인함"

def RULE_KR_111_3 : 규범 where
  id := "RULE-KR-111-3"
  title := "헌법재판소 재판관 후보자의 자리별 선출·지명 요건"
  source := KR_ART_111_3
  coupledArticleJustification := selectionScope
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "candidate"
  roster := some seats
  pre := withinQuota "assembly" "assemblyCandidate" 그리고
    withinQuota "chiefJustice" "chiefJusticeCandidate" 그리고
    withinQuota "residual" "residualCandidate" 그리고
    .cmp .eq (n ["assemblyCandidate","chiefJusticeCandidate","residualCandidate"]) (.const 1) 그리고
    ((proposed "assemblyCandidate" 그리고 사실 "justiceElectedByAssembly" "해당 후보자가 국회에서 적법하게 선출됨") 또는
     (proposed "chiefJusticeCandidate" 그리고 사실 "justiceNominatedByChief" "해당 후보자가 대법원장에 의해 적법하게 지명됨") 또는
     (proposed "residualCandidate" 그리고 사실 "justiceChosenByPresident" "나머지 자리에 대통령이 해당 후보자를 선정함"))
  primary := Concepts.justiceSelected.template
  interpretiveCommitments := [
    {phrase := "제2항의 재판관중 3인"
     choice := "임명 예정자 한 명을 포함해 국회 선출·대법원장 지명·나머지 자리를 각각 3인 이내로 제한함"
     rationale := "9인 중 선출·지명 각 3인을 제외한 몫을 대통령 선정으로 보고 결원 중의 임명도 허용함"},
    {phrase := "국회에서 선출하는 자"
     choice := "자리의 구분과 후보자 본인의 적법한 선출·지명 사실을 따로 확인함"
     rationale := "선출·지명 절차 자체는 외부에서 확인하고 다른 표결이나 임명 사실로 대신하지 않음"}]

def RULE_KR_111_2_APPOINT : 규범 where
  id := "RULE-KR-111-2-APPOINT"
  title := "헌법재판소 재판관에 대한 대통령의 임명 권능"
  source := KR_ART_111_2
  coupledArticleJustification := compositionScope
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "president"
  pre := 사실 "justiceCandidateQualified" "후보자에게 법관 자격이 있음" 그리고
    사실 "justiceSeatAvailable" "해당 재판관 자리에 임명이 가능함" 그리고
    판단 Concepts.justiceSelected.template
  primary := .position (.power "president" "candidate" {id := "appoint_constitutional_justice"})
  references := [RULE_KR_111_3.id]
  interpretiveCommitments := [
    {phrase := "재판관은 대통령이 임명한다", choice := "임명 가능한 자리와 해당 후보자의 자격·선정 절차를 별도로 확인함"
     rationale := "대통령직의 권능으로 한정하며 특정인의 권한행사 가능성은 별도로 확인함"}]

def RULE_KR_111_3_DUTY : 규범 where
  id := "RULE-KR-111-3-DUTY"
  title := "국회 선출·대법원장 지명 재판관 후보자에 대한 임명 의무"
  source := KR_ART_111_3
  coupledArticleJustification := selectionScope
  rank := .constitution
  regime := .literalOnly
  category := .conduct
  proponent := "candidate"
  roster := some seats
  pre := .supportedBy RULE_KR_111_2_APPOINT.id RULE_KR_111_2_APPOINT.primary 그리고
    (proposed "assemblyCandidate" 또는 proposed "chiefJusticeCandidate")
  obligation := some {
    duty := .duty "president" "constitutionalCourt" {id := "appoint_constitutional_justice"}
    objectId := "justiceSeat", jurisdiction := "KR"
    performances := [⟨"RULE-KR-111-2-EXERCISE",Concepts.justiceAppointed.template⟩]}
  primary := .position (.duty "president" "constitutionalCourt" {id := "appoint_constitutional_justice"})
  references := [RULE_KR_111_2_APPOINT.id,RULE_KR_111_3.id]
  interpretiveCommitments := [
    {phrase := "임명한다"
     choice := "두 지정 몫의 적법한 후보자에 대한 대통령직의 구성상 임명 의무로 읽음"
     rationale := "구성의 수혜 기관을 의무 상대방으로 두는 모형이므로 상관적 청구 지위도 그 기관에 귀속됨. 독립된 소송상 청구권, 후보자 개인의 청구권, 이행 기한이나 대행자 개인의 의무를 확정하지 않음"
     status := .openForPlane2}]

def RULE_KR_111_2_EXERCISE : 규범 where
  id := "RULE-KR-111-2-EXERCISE"
  title := "재판관 임명일의 권능 행사 확인"
  source := KR_ART_111_2
  coupledArticleJustification := compositionScope
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "president"
  exerciseAt := some "justiceAppointmentDate"
  pre := .supportedBy RULE_KR_111_2_APPOINT.id RULE_KR_111_2_APPOINT.primary 그리고
    사실 "justiceAppointmentRecorded" "해당 후보자에 대한 재판관 임명 행위가 기록됨" 그리고
    presidentialExerciseAt "justiceAppointmentDate" "재판관 임명"
      "justiceAppointmentByImpeachedOfficer" "justiceAppointmentAlternativeAuthorized"
      "appoint_constitutional_justice" "justiceAppointment"
  primary := Concepts.justiceAppointed.template
  references := [RULE_KR_111_2_APPOINT.id,RULE_KR_71.id,"RULE-KR-65-2","RULE-KR-65-3","RULE-NA-134-2"]
  interpretiveCommitments := [
    {phrase := "대통령이 임명한다", choice := "임명일의 개별 권한행사 자격과 임명 기록을 함께 확인함"
     rationale := "직위의 권능이나 의무만으로 임명 행위를 인정하지 않음"}]

def appointmentRules := [RULE_KR_111_3,RULE_KR_111_2_APPOINT,RULE_KR_111_3_DUTY,RULE_KR_111_2_EXERCISE]

end LexKernel.Laws.Constitution.RepublicOfKorea
