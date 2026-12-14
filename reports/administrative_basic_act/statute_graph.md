# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-ADMIN-15-RECORD | 제15조 | 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) |
| RULE-ADMIN-15-VOID | 제15조 | 제도적 사실 administrative_disposition_void_initially(agency, recipient, disposition)<br>법률행위 효력 disposition · void |
| RULE-ADMIN-15 | 제15조 | 제도적 사실 administrative_disposition_operative(agency, recipient, disposition) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-ADMIN-15-RECORD" → "RULE-ROAD-61-1-PERMIT" ("references")
- "RULE-ADMIN-15-RECORD" → "RULE-ROAD-61-1-PERMIT" ("supportedBy")
- "RULE-ADMIN-15-VOID" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-ADMIN-15-VOID" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-ADMIN-15" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-ADMIN-15" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
