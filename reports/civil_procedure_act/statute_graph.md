# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-CIVPROC-173-1-START | 제173조 제1항 | 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) |
| RULE-CIVPROC-173-1 | 제173조 제1항 | 제도적 사실 procedural_cure_available(cureApplicant, missedAct) |
| RULE-CIVPROC-173-2 | 제173조 제2항 | 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct) |
| RULE-CIVPROC-498-BAR | 제498조 | 제도적 사실 civil_finality_bar(decision, claim) |
| RULE-CIVPROC-498 | 제498조 | 제도적 사실 civil_final_judgment(decision, claim) |
| RULE-CIVPROC-216-1 | 제216조 제1항 | 제도적 사실 civil_operative_scope(decision, claim) |
| RULE-CIVPROC-216-2 | 제216조 제2항 | 제도적 사실 civil_set_off_scope(decision, claim) |
| RULE-CIVPROC-216-2-FULL | 제216조 제2항 | 제도적 사실 civil_set_off_portion_covered(decision, claim) |
| RULE-CIVPROC-218-1 | 제218조 제1항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |
| RULE-CIVPROC-218-2 | 제218조 제2항 | 제도적 사실 civil_succession_presumed_later(decision, claim, affected) |
| RULE-CIVPROC-218-3 | 제218조 제3항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |
| RULE-CIVPROC-218-4-1 | 제218조 제4항 | 제도적 사실 civil_provisional_timing_for_person(decision, claim, affected) |
| RULE-CIVPROC-218-4-2 | 제218조 제4항 | 제도적 사실 civil_provisional_timing(decision, claim) |
| RULE-CIVPROC-218-4-3 | 제218조 제4항 | 제도적 사실 civil_provisional_beneficiary(decision, claim) |
| RULE-CIVPROC-218-4 | 제218조 제4항 | 제도적 사실 civil_provisional_effect(decision, claim, affected) |
| RULE-CIVPROC-216-BIND | 제216조 제1항 | 제도적 사실 civil_res_judicata(decision, claim, affected) |
| RULE-CIVPROC-218-4-1-APPLIED | 제218조 제4항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |
| RULE-CIVPROC-218-4-2-APPLIED | 제218조 제4항 | 제도적 사실 civil_succession_presumed_later(decision, claim, affected) |
| RULE-CIVPROC-218-4-3-APPLIED | 제218조 제4항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-CIVPROC-173-1" → "RULE-CIVPROC-173-1-START" ("references")
- "RULE-CIVPROC-173-1" → "RULE-CIVPROC-173-1-START" ("supportedBy")
- "RULE-CIVPROC-173-2" → "RULE-CIVPROC-173-1" ("references")
- "RULE-CIVPROC-173-2" → "RULE-CIVPROC-173-1-START" ("references")
- "RULE-CIVPROC-173-2" → "RULE-CIVPROC-173-1-START" ("supportedBy")
- "RULE-CIVPROC-498" → "RULE-CIVPROC-498-BAR" ("references")
- "RULE-CIVPROC-498" → "RULE-CIVPROC-498-BAR" ("readsJudgment")
- "RULE-CIVPROC-216-1" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-216-1" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-216-2" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-216-2" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-216-2-FULL" → "RULE-CIVPROC-216-2" ("references")
- "RULE-CIVPROC-216-2-FULL" → "RULE-CIVPROC-216-2" ("supportedBy")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-218-2" ("references")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-218-2" ("supportedBy")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-218-2" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-218-2" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-218-3" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-218-3" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-218-4-1" → "RULE-CIVPROC-218-1" ("references")
- "RULE-CIVPROC-218-4-1" → "RULE-CIVPROC-218-4-2-APPLIED" ("supportedBy")
- "RULE-CIVPROC-218-4-2" → "RULE-CIVPROC-218-2" ("references")
- "RULE-CIVPROC-218-4-3" → "RULE-CIVPROC-218-3" ("references")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-1-APPLIED" ("references")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-3-APPLIED" ("references")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-1-APPLIED" ("supportedBy")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-3-APPLIED" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-1" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-2-FULL" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-1" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-3" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-1" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-2-FULL" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-1" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-3" ("supportedBy")
- "RULE-CIVPROC-218-4-1-APPLIED" → "RULE-CIVPROC-218-1" ("references")
- "RULE-CIVPROC-218-4-1-APPLIED" → "RULE-CIVPROC-218-4-1" ("references")
- "RULE-CIVPROC-218-4-1-APPLIED" → "RULE-CIVPROC-218-4-1" ("supportedBy")
- "RULE-CIVPROC-218-4-2-APPLIED" → "RULE-CIVPROC-218-2" ("references")
- "RULE-CIVPROC-218-4-2-APPLIED" → "RULE-CIVPROC-218-4-2" ("references")
- "RULE-CIVPROC-218-4-2-APPLIED" → "RULE-CIVPROC-218-4-2" ("supportedBy")
- "RULE-CIVPROC-218-4-3-APPLIED" → "RULE-CIVPROC-218-3" ("references")
- "RULE-CIVPROC-218-4-3-APPLIED" → "RULE-CIVPROC-218-4-3" ("references")
- "RULE-CIVPROC-218-4-3-APPLIED" → "RULE-CIVPROC-218-4-3" ("supportedBy")
