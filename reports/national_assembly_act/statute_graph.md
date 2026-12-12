# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-NA-134-1 | 제11장 탄핵소추 제134조 제1항 | 지위 의무 · speaker → legislationAndJudiciaryChairAsProsecutor · 작위 serve_impeachment_resolution (document=정본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · speaker → constitutionalCourt · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · speaker → officer · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · speaker → agencyHead · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office) |
| RULE-NA-134-2 | 제11장 탄핵소추 제134조 제2항 | 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) |
| RULE-NA-134-2-PROHIBITIONS | 제11장 탄핵소추 제134조 제2항 | 지위 의무 · appointingAuthority → state · 부작위 receive_resignation (motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · appointingAuthority → state · 부작위 dismiss_impeached_officer (motion=impeachmentMotion, officer=officer, office=office) |

- "RULE-NA-134-1" → "RULE-KR-65-2" ("references")
- "RULE-NA-134-2" → "RULE-KR-65-2" ("references")
- "RULE-NA-134-2-PROHIBITIONS" → "RULE-NA-134-2" ("references")
- "RULE-NA-134-2-PROHIBITIONS" → "RULE-NA-134-2" ("supportedBy")
