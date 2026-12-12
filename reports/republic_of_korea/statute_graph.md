# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-KR-49-QUORUM | 제3장 국회 제49조 | 제도적 사실 assembly_ordinary_quorum(assembly, motion) |
| RULE-KR-49-PASS | 제3장 국회 제49조 | 제도적 사실 assembly_motion_passed(assembly, motion) |
| RULE-KR-49-TIE | 제3장 국회 제49조 | 제도적 사실 assembly_motion_rejected_on_tie(assembly, motion) |

- "RULE-KR-49-PASS" → "RULE-KR-49-QUORUM" ("references")
- "RULE-KR-49-TIE" → "RULE-KR-49-QUORUM" ("references")
