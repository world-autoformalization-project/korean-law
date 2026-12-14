# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-CPA-307-1 | 제307조 제1항 | 제도적 사실 evidence_basis(chargedFacts) |
| RULE-CPA-307-2 | 제307조 제2항 | 제도적 사실 charged_facts_established(defendant, chargedFacts) |
| RULE-CPA-325 | 제325조(무죄의 판결) | 지위 의무 · court → defendant · 작위 pronounce_acquittal_by_judgment |
| RULE-CPA-423 | 제423조 | 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) |
| RULE-CPA-434-1 | 제434조 제1항 | 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)<br>지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial] |
| RULE-CPA-434-2 | 제434조 제2항 | 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-CPA-307-2" → "RULE-CPA-307-1" ("references")
- "RULE-CPA-307-2" → "RULE-CPA-307-1" ("readsJudgment")
- "RULE-CPA-325" → "RULE-CPA-307-2" ("references")
- "RULE-CPA-325" → {"key":{"args":["cpa_325_case_not_criminal",["defendant","chargedFacts"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-CPA-325" → "RULE-CPA-307-2" ("readsJudgment")
- "RULE-CPA-434-1" → "RULE-CPA-423" ("references")
- "RULE-CPA-434-1" → "RULE-CPA-423" ("supportedBy")
- "RULE-CPA-434-2" → "RULE-CPA-423" ("references")
- "RULE-CPA-434-2" → "RULE-CPA-434-1" ("references")
- "RULE-CPA-434-2" → "RULE-CPA-423" ("supportedBy")
