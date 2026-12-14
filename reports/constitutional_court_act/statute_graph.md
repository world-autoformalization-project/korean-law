# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-CCA-47-1 | 제47조 제1항 | 제도적 사실 invalidity_binds_body(decision, reviewedNorm, body) |
| RULE-CCA-47-2 | 제47조 제2항 | 제도적 사실 invalid_from_decision(decision, reviewedNorm) |
| RULE-CCA-47-3 | 제47조 제3항 | 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm) |
| RULE-CCA-47-3-LIMIT | 제47조 제3항 | 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm) |
| RULE-CCA-47-4-SCOPE | 제47조 제4항 | 제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction) |
| RULE-CCA-47-4 | 제47조 제4항 | 제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction) |
| RULE-CCA-47-5-REQUEST | 제47조 제5항 | 제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial) |
| RULE-CCA-47-5 | 제47조 제5항 | 제도적 사실 criminal_retrial_procedure_applies(conviction, retrial) |
| RULE-CCA-47-5-DISMISS | 제47조 제5항 | 제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial) |
| RULE-CCA-47-5-REPEAT | 제47조 제5항 | 제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial) |
| RULE-CCA-47-5-FORUM | 제47조 제5항 | 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) |
| RULE-CCA-47-5-DISMISS-APPLIED | 제47조 제5항 | 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)<br>지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial] |
| RULE-CCA-47-5-REPEAT-APPLIED | 제47조 제5항 | 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3" ("references")
- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3-LIMIT" ("references")
- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3" ("supportedBy")
- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3-LIMIT" ("supportedBy")
- "RULE-CCA-47-4" → "RULE-CCA-47-4-SCOPE" ("references")
- "RULE-CCA-47-4" → "RULE-CCA-47-3" ("references")
- "RULE-CCA-47-4" → "RULE-CCA-47-3-LIMIT" ("references")
- "RULE-CCA-47-4" → "RULE-CCA-47-3" ("supportedBy")
- "RULE-CCA-47-4" → "RULE-CCA-47-3-LIMIT" ("supportedBy")
- "RULE-CCA-47-4" → "RULE-CCA-47-4-SCOPE" ("supportedBy")
- "RULE-CCA-47-5" → "RULE-CCA-47-5-REQUEST" ("references")
- "RULE-CCA-47-5" → "RULE-CCA-47-4" ("references")
- "RULE-CCA-47-5" → "RULE-CPA-423" ("references")
- "RULE-CCA-47-5" → "RULE-CCA-47-4" ("supportedBy")
- "RULE-CCA-47-5" → "RULE-CCA-47-5-REQUEST" ("supportedBy")
- "RULE-CCA-47-5-DISMISS" → "RULE-CCA-47-5-FORUM" ("references")
- "RULE-CCA-47-5-DISMISS" → "RULE-CPA-434-1" ("references")
- "RULE-CCA-47-5-DISMISS" → "RULE-CCA-47-5-FORUM" ("supportedBy")
- "RULE-CCA-47-5-REPEAT" → "RULE-CCA-47-5-FORUM" ("references")
- "RULE-CCA-47-5-REPEAT" → "RULE-CPA-434-2" ("references")
- "RULE-CCA-47-5-REPEAT" → "RULE-CCA-47-5-FORUM" ("supportedBy")
- "RULE-CCA-47-5-FORUM" → "RULE-CPA-423" ("references")
- "RULE-CCA-47-5-FORUM" → "RULE-CCA-47-5" ("references")
- "RULE-CCA-47-5-FORUM" → "RULE-CCA-47-4" ("supportedBy")
- "RULE-CCA-47-5-FORUM" → "RULE-CCA-47-5-REQUEST" ("supportedBy")
- "RULE-CCA-47-5-DISMISS-APPLIED" → "RULE-CPA-434-1" ("references")
- "RULE-CCA-47-5-DISMISS-APPLIED" → "RULE-CCA-47-5-DISMISS" ("references")
- "RULE-CCA-47-5-DISMISS-APPLIED" → "RULE-CCA-47-5-FORUM" ("supportedBy")
- "RULE-CCA-47-5-REPEAT-APPLIED" → "RULE-CPA-434-2" ("references")
- "RULE-CCA-47-5-REPEAT-APPLIED" → "RULE-CCA-47-5-REPEAT" ("references")
- "RULE-CCA-47-5-REPEAT-APPLIED" → "RULE-CCA-47-5-FORUM" ("supportedBy")
