# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-AL-20-1-APPEAL | 제20조 제1항 | 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1 | 제20조 제1항 | 제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-2 | 제20조 제2항 | 제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-3 | 제20조 제3항 | 제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-2-FILED | 제20조 제2항 | 제도적 사실 annulment_filed_in_time(plaintiff, disposition, annulmentAction) |

- "RULE-AL-20-1" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-1" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-1" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-1" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-2" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-2" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-2" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-2" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-3" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-3" → "RULE-AL-20-1" ("references")
- "RULE-AL-20-3" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-1" ("references")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-2" ("references")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-1" ("supportedBy")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-2" ("supportedBy")
