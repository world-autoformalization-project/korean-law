# 형사소송법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CRIMINAL-PROCEDURE-ACT · 모듈 statutes/criminal_procedure_act
- 입력 조건 폐기 입력 chargedCaseNotCrime · 대체 입력 cpa_325_case_not_criminal
- 외부 전제로 허용하는 판단 제도적 사실 cpa_325_case_not_criminal(defendant, chargedFacts)

## RULE-CPA-307-1 · 제307조 제1항 — 범죄사실 인정의 증거 기초

> 사실의 인정은 증거에 의하여야 한다.

원문 CPA-ART-307-1 · SHA-256 9f52f347997b63bd94c03f399154911a9b2c8f9bf97a65e5d2d9e4facae49f9c

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 prosecutor
- 적용 기준 asOf · 2008-01-01부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 해당 피고인의 이 공소사실에 관하여 인정의 기초로 쓸 증거가 있음 (chargedFactsBasedOnEvidence · 부담 prosecutor))
- 예외 없음
- 도출 제도적 사실 evidence_basis(chargedFacts)
- 해석 선택 [modelingAssumption] 증거에 의하여야 → 기준일까지의 공소사실에 관해 사용할 수 있는 증거의 유무를 확인함 (개별 증거의 증거능력과 종합적인 증명도를 분리함)
- 대조 항목 ‘증거에 의하여야’ → `/pre/args/1/args/0` = `chargedFactsBasedOnEvidence` · 검토 대기

## RULE-CPA-307-2 · 제307조 제2항 — 합리적인 의심이 없는 정도의 범죄사실 증명

> 범죄사실의 인정은 합리적인 의심이 없는 정도의 증명에 이르러야 한다.

원문 CPA-ART-307-2 · SHA-256 171284013df01792386c9d6d210bf191956c91de176a49070f0d2669965b23e2

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 prosecutor
- 참조 RULE-CPA-307-1
- 적용 기준 asOf · 2008-01-01부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (제도적 사실 evidence_basis(chargedFacts) 그리고 미결 판단 심리 대상 범죄사실 전체의 증명 (CPA-SLOT-307-2-CHARGED-FACTS · beyondReasonableDoubt · 부담 prosecutor)))
- 예외 없음
- 도출 제도적 사실 charged_facts_established(defendant, chargedFacts)
- 판단 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 evidence_basis(chargedFacts) · 도출 후보 RULE-CPA-307-1 · 외부 전제 불허
- 해석 선택 [openForPlane2] 합리적인 의심이 없는 정도 → 검사 부담의 범죄사실 전체에 단일 증명도를 요구 (증거 종합은 외부 평가에 맡기고 입력자가 증명책임을 바꿀 수 없게 함)
- 대조 항목 ‘범죄사실의 인정’ → `/pre/args/1/args/0/args/0/args/0` = `evidence_basis` · 검토 대기
- 대조 항목 ‘합리적인 의심이 없는 정도’ → `/pre/args/1/args/1/args/3` = `beyondReasonableDoubt` · 검토 대기

## RULE-CPA-325 · 제325조(무죄의 판결) — 범죄 불성립 또는 범죄사실 증명 부족에 따른 무죄 선고 의무

> 피고사건이 범죄로 되지 아니하거나 범죄사실의 증명이 없는 때에는 판결로써 무죄를 선고하여야 한다.

원문 CPA-ART-325 · SHA-256 13a28eac9cb4eaff36616e83b3201ff194cadff63844baa8618a2f38b55b0450

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 참조 RULE-CPA-307-2
- 적용 기준 asOf · 2008-01-01부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (기준일에 이 피고사건의 본안판결 단계에 도달함 (criminalMeritsDecisionDue · 부담 court) 그리고 (제도적 사실 cpa_325_case_not_criminal(defendant, chargedFacts) 또는 부정(제도적 사실 charged_facts_established(defendant, chargedFacts)))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 작위 pronounce_acquittal_by_judgment
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 작위 pronounce_acquittal_by_judgment
- 대조용 대립 지위 · 지위 자유 · court → defendant · 부작위 pronounce_acquittal_by_judgment
- 판단 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 cpa_325_case_not_criminal(defendant, chargedFacts) · 도출 후보 없음 · 외부 전제 허용
- 판단 참조 /pre/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 charged_facts_established(defendant, chargedFacts) · 도출 후보 RULE-CPA-307-2 · 외부 전제 불허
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

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 applicant
- 적용 기준 retrialRequestDate · 2004-10-16부터 (종료일 미정)
- 요건 (해당 판결에 관해 형사소송법에 따른 재심을 실제 청구함 (ordinaryCriminalRetrial) [retrialBasis] 그리고 (해당 재심 대상 원판결을 한 법원임 (isOriginalJudgmentCourt) 그리고 retrialRequestDate ≤ 평가일))
- 예외 없음
- 도출 제도적 사실 retrial_original_court(conviction, originalCourt, retrial)
- 해석 선택 [modelingAssumption] 원판결의 법원 → 해당 청구일을 기준으로 대상 판결과 심사할 법원의 일치 여부를 확인함 (청구의 당부 및 재심개시와 관할을 분리함)
- 대조 항목 ‘재심의 청구’ → `/anchor` = `retrialRequestDate` · 검토 대기
- 대조 항목 ‘원판결의 법원’ → `/pre/args/1/args/0/args/0` = `isOriginalJudgmentCourt` · 검토 대기

## RULE-CPA-434-1 · 제434조 제1항 — 재심청구 전체가 이유 없다고 인정한 법원의 기각결정 의무

> ①재심의 청구가 이유없다고 인정한 때에는 결정으로 기각하여야 한다.

원문 CPA-ART-434-1 · SHA-256 c127c021ef94c42f62090f782b4b3c0b444c81f41e26ad076d86c5e41c65bffd

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 참조 RULE-CPA-423
- 적용 기준 asOf · 2004-10-16부터 (종료일 미정)
- 요건 (RULE-CPA-423의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial)) [forum] 그리고 (이 법원이 해당 재심청구의 이유에 관하여 결정할 단계에 있음 (retrialMeritsDecisionDue) 그리고 이 법원이 이 재심청구 전체에 이유가 없다고 인정함 (retrialCourtFoundNoReason)))
- 예외 없음
- 도출 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)
- 도출 지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 표준 지위 · 지위 청구권 · retrialApplicant → originalCourt · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 대립 지위 · 지위 자유 · originalCourt → retrialApplicant · 부작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 지지 경로 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CPA-423 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 이유없다고 인정한 때 → 해당 청구 전체에 대한 법원의 판단을 별도 기록으로 확인함 (특정 재심사유의 부정·자료 누락·방식 위반으로 이유 없음을 추론하지 않음)
- 해석 선택 [modelingAssumption] 결정으로 기각 → 청구인에 대한 법원의 기각결정 의무를 표시함 (의무의 발생만으로 실제 결정을 도출하지 않음)
- 대조 항목 ‘이유없다고 인정한 때’ → `/pre/args/1/args/1/args/0` = `retrialCourtFoundNoReason` · 검토 대기
- 대조 항목 ‘결정으로 기각’ → `/conclusions/1/args/0/action` = `dismiss_groundless_retrial_by_order` · 검토 대기

## RULE-CPA-434-2 · 제434조 제2항 — 이유 없다는 기각결정 뒤 동일한 이유의 재심청구 제한

> ②전항의 결정이 있는 때에는 누구든지 동일한 이유로써 다시 재심을 청구하지 못한다.

원문 CPA-ART-434-2 · SHA-256 6d02d3a41e7d4e34661acd76ca99a320fa9979911198b7ccc7ad35944b7741b6

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 참조 RULE-CPA-423, RULE-CPA-434-1
- 적용 기준 retrialDismissalDate · 2004-10-16부터 (종료일 미정)
- 요건 (RULE-CPA-423의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial)) [forum] 그리고 (retrialRequestDate이(가) retrialDismissalDate 당일 또는 그 이전 그리고 (retrialDismissalDate ≤ 평가일 그리고 (이 청구에 대해 제434조 제1항의 기각결정이 실제 있었고 효력이 유지됨 (effectiveReasonDismissal) 그리고 법률 판단 이 판결에 대해 다시 주장하려는 이유가 기각결정에서 판단한 이유와 동일함 (CPA-SLOT-434-2-SAME · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial)
- 지지 경로 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CPA-423 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 전항의 결정 → 이유 없다는 실제 기각결정의 존재·효력을 확인함 (재심청구 취하나 다른 사유의 기각은 이 경로에 포함하지 않음)
- 해석 선택 [openForPlane2] 누구든지 동일한 이유 → 청구인의 동일성을 요구하지 않고 같은 판결에 대한 두 이유의 동일성을 근거와 이유가 있는 별도 법률 판단으로 받음 (기각결정의 존재만으로 새로운 이유나 사정 변경에까지 제한을 전파하지 않음)
- 대조 항목 ‘전항의 결정’ → `/pre/args/1/args/1/args/1/args/0/args/0` = `effectiveReasonDismissal` · 검토 대기
- 대조 항목 ‘동일한 이유’ → `/pre/args/1/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘동일한 이유’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `CPA-SLOT-434-2-SAME` · 검토 대기
- 대조 항목 ‘다시 재심을 청구하지 못한다’ → `/conclusions/0/args/0` = `retrial_same_ground_bar` · 검토 대기
