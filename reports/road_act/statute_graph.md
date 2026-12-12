# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-ROAD-61-3 | 제6장 도로의 점용 제61조 제3항 | 지위 권능 · president → assembly · 작위 issue_road_facility_decree [직위 presidency · 대상 변수 decree] |
| RULE-ROAD-61-3-ISSUE | 제6장 도로의 점용 제61조 제3항 | 제도적 사실 road_decree_published(decree) |
| RULE-ROAD-61-3-START | 제6장 도로의 점용 제61조 제3항 | 제도적 사실 road_decree_in_force(decree) |
| RULE-ROAD-61-1 | 제6장 도로의 점용 제61조 제1항 | 지위 권능 · roadAuthority → applicant · 작위 permit_road_occupation [직위 roadAdministrator · 대상 변수 roadApplication] |
| RULE-ROAD-61-1-PERMIT | 제6장 도로의 점용 제61조 제1항 | 제도적 사실 road_occupation_permit_issued(roadAuthority, applicant, facility, roadApplication) |

- "RULE-ROAD-61-3" → "RULE-KR-75" ("references")
- "RULE-ROAD-61-3" → "RULE-KR-75" ("supportedBy")
- "RULE-ROAD-61-3-ISSUE" → "RULE-ROAD-61-3" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-KR-71" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-KR-65-3" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-NA-134-2" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-NA-134-2" ("supportedBy")
- "RULE-ROAD-61-3-ISSUE" → "RULE-ROAD-61-3" ("supportedBy")
- "RULE-ROAD-61-3-START" → "RULE-ROAD-61-3-ISSUE" ("references")
- "RULE-ROAD-61-3-START" → "RULE-PROM-13" ("references")
- "RULE-ROAD-61-3-START" → "RULE-PROM-13" ("supportedBy")
- "RULE-ROAD-61-3-START" → "RULE-ROAD-61-3-ISSUE" ("supportedBy")
- "RULE-ROAD-61-1" → "RULE-ROAD-61-3" ("references")
- "RULE-ROAD-61-1-PERMIT" → "RULE-ROAD-61-1" ("references")
- "RULE-ROAD-61-1-PERMIT" → "RULE-ROAD-61-1" ("supportedBy")
