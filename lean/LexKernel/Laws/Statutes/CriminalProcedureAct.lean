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
  source := ⟨"CPA-ART-423","제423조",⟨2024,2,13⟩,none,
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

def statute : StatutePackage where
  lawPath := "statutes/criminal_procedure_act"
  title := "형사소송법"
  statuteId := "KR-LAW-CRIMINAL-PROCEDURE-ACT"
  inputs := [.retired "chargedCaseNotCrime" ["cpa_325_case_not_criminal"]]
  stipulable := [Concepts.legallyNotCrime.template]
  rules := [RULE_CPA_307_1, RULE_CPA_307_2, RULE_CPA_325, RULE_CPA_423]

end LexKernel.Laws.Statutes.CriminalProcedureAct
