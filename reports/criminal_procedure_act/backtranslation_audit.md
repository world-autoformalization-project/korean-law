# 형사소송법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-CPA-307-1 · 제307조 제1항 — 범죄사실 인정의 증거 기초

> 사실의 인정은 증거에 의하여야 한다.

원문 CPA-ART-307-1 · SHA-256 9f52f347997b63bd94c03f399154911a9b2c8f9bf97a65e5d2d9e4facae49f9c

- 적용 기준 asOf · 2008-01-01부터 미정까지(종료일 제외)
- 요건 (criminalActDate ≤ 평가일 그리고 해당 피고인의 이 공소사실에 관하여 인정의 기초로 쓸 증거가 있음 (chargedFactsBasedOnEvidence · 부담 prosecutor))
- 예외 없음
- 도출 제도적 사실 evidence_basis(chargedFacts)
- 해석 선택 [modelingAssumption] 증거에 의하여야 → 기준일까지의 공소사실에 관해 사용할 수 있는 증거의 유무를 확인함 (개별 증거의 증거능력과 종합적인 증명도를 분리함)
- 대조 항목 ‘증거에 의하여야’ → `/pre/args/1/args/0` = `chargedFactsBasedOnEvidence` · 검토 대기

## RULE-CPA-307-2 · 제307조 제2항 — 합리적인 의심이 없는 정도의 범죄사실 증명

> 범죄사실의 인정은 합리적인 의심이 없는 정도의 증명에 이르러야 한다.

원문 CPA-ART-307-2 · SHA-256 171284013df01792386c9d6d210bf191956c91de176a49070f0d2669965b23e2

- 적용 기준 asOf · 2008-01-01부터 미정까지(종료일 제외)
- 요건 (criminalActDate ≤ 평가일 그리고 (제도적 사실 evidence_basis(chargedFacts) 그리고 미결 판단 심리 대상 범죄사실 전체의 증명 (CPA-SLOT-307-2-CHARGED-FACTS · beyondReasonableDoubt · 부담 prosecutor)))
- 예외 없음
- 도출 제도적 사실 charged_facts_established(defendant, chargedFacts)
- 해석 선택 [openForPlane2] 합리적인 의심이 없는 정도 → 검사 부담의 범죄사실 전체에 단일 증명도를 요구 (증거 종합은 외부 평가에 맡기고 입력자가 증명책임을 바꿀 수 없게 함)
- 대조 항목 ‘범죄사실의 인정’ → `/pre/args/1/args/0/args/0/args/0` = `evidence_basis` · 검토 대기
- 대조 항목 ‘합리적인 의심이 없는 정도’ → `/pre/args/1/args/1/args/3` = `beyondReasonableDoubt` · 검토 대기

## RULE-CPA-325 · 제325조(무죄의 판결) — 범죄 불성립 또는 범죄사실 증명 부족에 따른 무죄 선고 의무

> 피고사건이 범죄로 되지 아니하거나 범죄사실의 증명이 없는 때에는 판결로써 무죄를 선고하여야 한다.

원문 CPA-ART-325 · SHA-256 13a28eac9cb4eaff36616e83b3201ff194cadff63844baa8618a2f38b55b0450

- 적용 기준 asOf · 2008-01-01부터 미정까지(종료일 제외)
- 요건 (criminalActDate ≤ 평가일 그리고 (기준일에 이 피고사건의 본안판결 단계에 도달함 (criminalMeritsDecisionDue · 부담 court) 그리고 (제도적 사실 cpa_325_case_not_criminal(defendant, chargedFacts) 또는 부정(제도적 사실 charged_facts_established(defendant, chargedFacts)))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 작위 pronounce_acquittal_by_judgment
- 해석 선택 [modelingAssumption] 판결로써 → 본안판결 단계가 확인된 한 피고사건만 처리 (공소사실상 행위일은 특정하되 실제 행위를 추정하지 않으며 판결 선고 자체는 외부에서 확인)
- 해석 선택 [modelingAssumption] 범죄로 되지 아니하거나 → 이 피고사건의 법률상 범죄 불성립을 증명도와 구별한 외부 법률평가로 받음 (범죄사실이 증명되어도 별도로 무죄 사유가 성립할 수 있음)
- 해석 선택 [modelingAssumption] 증명이 없는 → 제307조의 범죄사실 증명 판단을 층별로 부정 (증명 실패의 재판상 효과를 사실의 반대 증명이나 기록 미입력과 구별함)
- 대조 항목 ‘범죄로 되지 아니하거나’ → `/pre/args/1/args/1/op` = `or` · 검토 대기
- 대조 항목 ‘증명이 없는’ → `/pre/args/1/args/1/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘범죄사실의 증명’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0` = `charged_facts_established` · 검토 대기
- 대조 항목 ‘판결로써 무죄를 선고하여야’ → `/effect/action` = `pronounce_acquittal_by_judgment` · 검토 대기
- 대조 항목 ‘피고사건이 범죄로 되지 아니하거나’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `cpa_325_case_not_criminal` · 검토 대기

## RULE-CPA-423 · 제423조 — 재심 청구의 관할

> 재심의 청구는 원판결의 법원이 관할한다.

원문 CPA-ART-423 · SHA-256 8e68e3f5c010939129db5cf511e60565f7a7c41b52c2076f8d36c896aa85e3bc

- 적용 기준 retrialRequestDate · 2024-02-13부터 미정까지(종료일 제외)
- 요건 (해당 판결에 관해 형사소송법에 따른 재심을 실제 청구함 (ordinaryCriminalRetrial) [retrialBasis] 그리고 (해당 재심 대상 원판결을 한 법원임 (isOriginalJudgmentCourt) 그리고 retrialRequestDate ≤ 평가일))
- 예외 없음
- 도출 제도적 사실 retrial_original_court(conviction, originalCourt, retrial)
- 해석 선택 [modelingAssumption] 원판결의 법원 → 해당 청구일을 기준으로 대상 판결과 심사할 법원의 일치 여부를 확인함 (청구의 당부 및 재심개시와 관할을 분리함)
- 대조 항목 ‘재심의 청구’ → `/anchor` = `retrialRequestDate` · 검토 대기
- 대조 항목 ‘원판결의 법원’ → `/pre/args/1/args/0/args/0` = `isOriginalJudgmentCourt` · 검토 대기
