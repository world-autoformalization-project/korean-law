import LexKernel.Laws.Statutes.CriminalProcedureAct.Slots

namespace LexKernel.Laws.Statutes.CriminalProcedureAct

private def evidenceBasis := Judgment.institution "evidence_basis" ["chargedFacts"]
private def proof := Judgment.institution "charged_facts_established" ["defendant","chargedFacts"]

def RULE_CPA_307_1 : 규범 where
  id := "RULE-CPA-307-1"
  title := "범죄사실 인정의 증거 기초"
  source := ⟨"CPA-ART-307-1", "제307조 제1항", ⟨2008, 1, 1⟩, none,
    "9f52f347997b63bd94c03f399154911a9b2c8f9bf97a65e5d2d9e4facae49f9c"⟩
  regime := .criminalStrict
  category := .evidentiary
  proponent := "prosecutor"
  pre := .fact "chargedFactsBasedOnEvidence" "범죄사실 인정의 기초로 삼을 증거가 있음" none (some "prosecutor")
  primary := evidenceBasis
  interpretiveCommitments := [
    { phrase := "증거에 의하여야", choice := "범죄사실에 한정해 사용할 수 있는 증거의 유무를 입력받음"
      rationale := "개별 증거의 증거능력과 종합적인 증명도를 분리함" }]

def RULE_CPA_307_2 : 규범 where
  id := "RULE-CPA-307-2"
  title := "합리적인 의심이 없는 정도의 범죄사실 증명"
  source := ⟨"CPA-ART-307-2", "제307조 제2항", ⟨2008, 1, 1⟩, none,
    "171284013df01792386c9d6d210bf191956c91de176a49070f0d2669965b23e2"⟩
  regime := .criminalStrict
  category := .evidentiary
  proponent := "prosecutor"
  pre := 판단 evidenceBasis 그리고 .slot chargedFacts
  references := [RULE_CPA_307_1.id]
  primary := proof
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
  pre := .fact "criminalMeritsDecisionDue" "본안판결을 할 단계임" none (some "court") 그리고
    (.fact "chargedCaseNotCrime" "피고사건이 법률상 범죄로 되지 않음" none (some "court") 또는
      .neg (판단 proof))
  references := [RULE_CPA_307_2.id]
  primary := .position (.duty "court" "defendant" { id := "pronounce_acquittal_by_judgment" })
  interpretiveCommitments := [
    { phrase := "판결로써", choice := "본안판결 단계가 확인된 한 피고사건만 처리"
      rationale := "절차상 종결 사유와 판결 선고 자체는 외부에서 확인" },
    { phrase := "범죄로 되지 아니하거나", choice := "법적 평가를 독립 입력으로 유지"
      rationale := "범죄사실이 증명되어도 별도로 무죄 사유가 성립할 수 있음" },
    { phrase := "증명이 없는", choice := "제307조의 범죄사실 증명 판단을 층별로 부정"
      rationale := "증명 실패의 재판상 효과를 사실의 반대 증명이나 기록 미입력과 구별함" }]

def statute : StatutePackage where
  lawPath := "statutes/criminal_procedure_act"
  title := "형사소송법"
  statuteId := "KR-LAW-CRIMINAL-PROCEDURE-ACT"
  rules := [RULE_CPA_307_1, RULE_CPA_307_2, RULE_CPA_325]

end LexKernel.Laws.Statutes.CriminalProcedureAct
