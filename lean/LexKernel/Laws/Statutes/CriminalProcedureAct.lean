import LexKernel.Laws.Statutes.CriminalProcedureAct.Concepts
import LexKernel.Laws.Statutes.CriminalProcedureAct.Slots

namespace LexKernel.Laws.Statutes.CriminalProcedureAct

/-- Date alleged in the charge. It does not establish that the act happened. -/
private def chargeDated : ConditionExpr :=
  .temporal (.dayLE (.event "criminalActDate") .asOf)

def RULE_CPA_307_1 : 규범 where
  id := "RULE-CPA-307-1"
  title := "범죄사실 인정의 증거 기초"
  source := ⟨"CPA-ART-307-1", "제307조 제1항", ⟨2008, 1, 1⟩, none,
    "9f52f347997b63bd94c03f399154911a9b2c8f9bf97a65e5d2d9e4facae49f9c"⟩
  regime := .criminalStrict
  category := .evidentiary
  proponent := "prosecutor"
  pre := chargeDated 그리고 .fact "chargedFactsBasedOnEvidence" "해당 피고인의 이 공소사실에 관하여 인정의 기초로 쓸 증거가 있음" none (some "prosecutor")
  primary := Concepts.evidenceBasis.template
  interpretiveCommitments := [
    { phrase := "증거에 의하여야", choice := "기준일까지의 공소사실에 관해 사용할 수 있는 증거의 유무를 확인함"
      rationale := "개별 증거의 증거능력과 종합적인 증명도를 분리함" }]

def RULE_CPA_307_2 : 규범 where
  id := "RULE-CPA-307-2"
  title := "합리적인 의심이 없는 정도의 범죄사실 증명"
  source := ⟨"CPA-ART-307-2", "제307조 제2항", ⟨2008, 1, 1⟩, none,
    "171284013df01792386c9d6d210bf191956c91de176a49070f0d2669965b23e2"⟩
  regime := .criminalStrict
  category := .evidentiary
  proponent := "prosecutor"
  pre := chargeDated 그리고 판단 Concepts.evidenceBasis.template 그리고 .slot chargedFacts
  references := [RULE_CPA_307_1.id]
  primary := Concepts.chargedFactsEstablished.template
  interpretiveCommitments := [
    { phrase := "합리적인 의심이 없는 정도", choice := "검사 부담의 범죄사실 전체에 단일 증명도를 요구"
      rationale := "증거 종합은 외부 평가에 맡기고 입력자가 증명책임을 바꿀 수 없게 함"
      status := .openForPlane2 }]

def RULE_CPA_325 : 규범 where
  id := "RULE-CPA-325"
  title := "범죄 불성립 또는 범죄사실 증명 부족에 따른 무죄 선고 의무"
  source := ⟨"CPA-ART-325", "제325조(무죄의 판결)", ⟨2008, 1, 1⟩, none,
    "13a28eac9cb4eaff36616e83b3201ff194cadff63844baa8618a2f38b55b0450"⟩
  regime := .criminalStrict
  proponent := "court"
  pre := chargeDated 그리고 .fact "criminalMeritsDecisionDue" "기준일에 이 피고사건의 본안판결 단계에 도달함" none (some "court") 그리고
    (판단 Concepts.legallyNotCrime.template 또는
      .neg (판단 Concepts.chargedFactsEstablished.template))
  references := [RULE_CPA_307_2.id]
  primary := .position (.duty "court" "defendant" { id := "pronounce_acquittal_by_judgment" })
  interpretiveCommitments := [
    { phrase := "판결로써", choice := "본안판결 단계가 확인된 한 피고사건만 처리"
      rationale := "공소사실상 행위일은 특정하되 실제 행위를 추정하지 않으며 판결 선고 자체는 외부에서 확인" },
    { phrase := "범죄로 되지 아니하거나", choice := "이 피고사건의 법률상 범죄 불성립을 증명도와 구별한 외부 법률평가로 받음"
      rationale := "범죄사실이 증명되어도 별도로 무죄 사유가 성립할 수 있음" },
    { phrase := "증명이 없는", choice := "제307조의 범죄사실 증명 판단을 층별로 부정"
      rationale := "증명 실패의 재판상 효과를 사실의 반대 증명이나 기록 미입력과 구별함" }]

def RULE_CPA_423 : 규범 where
  id := "RULE-CPA-423"
  title := "재심 청구의 관할"
  anchor := "retrialRequestDate"
  source := ⟨"CPA-ART-423","제423조",⟨2004,10,16⟩,none,
    "8e68e3f5c010939129db5cf511e60565f7a7c41b52c2076f8d36c896aa85e3bc"⟩
  regime := .criminalStrict
  category := .competence
  proponent := "applicant"
  pre := .clause "retrialBasis" (사실 "ordinaryCriminalRetrial" "해당 판결에 관해 형사소송법에 따른 재심을 실제 청구함") 그리고
    사실 "isOriginalJudgmentCourt" "해당 재심 대상 원판결을 한 법원임" 그리고
    .temporal (.dayLE (.event "retrialRequestDate") .asOf)
  primary := Concepts.retrialForum.template
  interpretiveCommitments := [
    {phrase := "원판결의 법원", choice := "해당 청구일을 기준으로 대상 판결과 심사할 법원의 일치 여부를 확인함"
     rationale := "청구의 당부 및 재심개시와 관할을 분리함"}]

private def directForum := ConditionExpr.clause "forum"
  (.supportedBy RULE_CPA_423.id Concepts.retrialForum.template)

def RULE_CPA_434_1 : 규범 where
  id := "RULE-CPA-434-1"
  title := "재심청구 전체가 이유 없다고 인정한 법원의 기각결정 의무"
  source := ⟨"CPA-ART-434-1","제434조 제1항",⟨2004,10,16⟩,none,
    "c127c021ef94c42f62090f782b4b3c0b444c81f41e26ad076d86c5e41c65bffd"⟩
  regime := .criminalStrict
  category := .conduct
  proponent := "court"
  pre := directForum 그리고
    사실 "retrialMeritsDecisionDue" "이 법원이 해당 재심청구의 이유에 관하여 결정할 단계에 있음" 그리고
    사실 "retrialCourtFoundNoReason" "이 법원이 이 재심청구 전체에 이유가 없다고 인정함"
  primary := Concepts.dismissalDue.template
  additional := [.position (.duty "originalCourt" "retrialApplicant"
    {id := "dismiss_groundless_retrial_by_order",scopes := [⟨"originalCourt","retrial",true,none⟩]})]
  references := [RULE_CPA_423.id]
  interpretiveCommitments := [
    {phrase := "이유없다고 인정한 때", choice := "해당 청구 전체에 대한 법원의 판단을 별도 기록으로 확인함"
     rationale := "특정 재심사유의 부정·자료 누락·방식 위반으로 이유 없음을 추론하지 않음"},
    {phrase := "결정으로 기각", choice := "청구인에 대한 법원의 기각결정 의무를 표시함"
     rationale := "의무의 발생만으로 실제 결정을 도출하지 않음"}]

def RULE_CPA_434_2 : 규범 where
  id := "RULE-CPA-434-2"
  title := "이유 없다는 기각결정 뒤 동일한 이유의 재심청구 제한"
  source := ⟨"CPA-ART-434-2","제434조 제2항",⟨2004,10,16⟩,none,
    "6d02d3a41e7d4e34661acd76ca99a320fa9979911198b7ccc7ad35944b7741b6"⟩
  anchor := "retrialDismissalDate"
  regime := .criminalStrict
  category := .constitutive
  proponent := "court"
  pre := directForum 그리고
    .temporal (.onOrBefore "retrialRequestDate" "retrialDismissalDate") 그리고
    .temporal (.dayLE (.event "retrialDismissalDate") .asOf) 그리고
    사실 "effectiveReasonDismissal" "이 청구에 대해 제434조 제1항의 기각결정이 실제 있었고 효력이 유지됨" 그리고
    .slot sameReason
  primary := Concepts.repeatBar.template
  references := [RULE_CPA_423.id,RULE_CPA_434_1.id]
  interpretiveCommitments := [
    {phrase := "전항의 결정", choice := "이유 없다는 실제 기각결정의 존재·효력을 확인함"
     rationale := "재심청구 취하나 다른 사유의 기각은 이 경로에 포함하지 않음"},
    {phrase := "누구든지 동일한 이유", choice := "청구인의 동일성을 요구하지 않고 같은 판결에 대한 두 이유의 동일성을 근거와 이유가 있는 별도 법률 판단으로 받음"
     rationale := "기각결정의 존재만으로 새로운 이유나 사정 변경에까지 제한을 전파하지 않음",status := .openForPlane2}]

def statute : StatutePackage where
  lawPath := "statutes/criminal_procedure_act"
  title := "형사소송법"
  statuteId := "KR-LAW-CRIMINAL-PROCEDURE-ACT"
  inputs := [.retired "chargedCaseNotCrime" ["cpa_325_case_not_criminal"]]
  stipulable := [Concepts.legallyNotCrime.template]
  rules := [RULE_CPA_307_1, RULE_CPA_307_2, RULE_CPA_325, RULE_CPA_423,RULE_CPA_434_1,RULE_CPA_434_2]

end LexKernel.Laws.Statutes.CriminalProcedureAct
