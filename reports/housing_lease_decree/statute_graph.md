# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-HL-DEC-11-2023 | 제10조·제11조 (2023.2.21. 시행) | 제도적 사실 decree_threshold_met(tenant, house) |
| RULE-HL-DEC-11-2021 | 제10조·제11조 (2021.5.11. 시행) | 제도적 사실 decree_threshold_met(tenant, house) |
| RULE-HL-DEC-10-11-2023 | 제10조·제11조 (2023.2.21. 시행) | 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2023-02-21)<br>제도적 사실 super_priority_eligible(tenant, house) |
| RULE-HL-DEC-10-11-2021 | 제10조·제11조 (2021.5.11. 시행) | 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2021-05-11)<br>제도적 사실 super_priority_eligible(tenant, house) |

- "RULE-HL-DEC-11-2023" → "RULE-HL-8-1" ("references")
- "RULE-HL-8-1" → "RULE-HL-DEC-11-2023" ("delegates")
- "RULE-HL-DEC-11-2021" → "RULE-HL-8-1" ("references")
- "RULE-HL-8-1" → "RULE-HL-DEC-11-2021" ("delegates")
- "RULE-HL-DEC-10-11-2023" → "RULE-HL-8-1" ("references")
- "RULE-HL-DEC-10-11-2023" → "RULE-HL-DEC-10-11-2021" ("exclude")
- "RULE-HL-8-1" → "RULE-HL-DEC-10-11-2023" ("delegates")
- "RULE-HL-DEC-10-11-2021" → "RULE-HL-8-1" ("references")
- "RULE-HL-8-1" → "RULE-HL-DEC-10-11-2021" ("delegates")
