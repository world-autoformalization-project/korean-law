# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-KR-49-QUORUM | 제3장 국회 제49조 | 제도적 사실 assembly_ordinary_quorum(assembly, motion) |
| RULE-KR-49-PASS | 제3장 국회 제49조 | 제도적 사실 assembly_motion_passed(assembly, motion) |
| RULE-KR-49-TIE | 제3장 국회 제49조 | 제도적 사실 assembly_motion_rejected_on_tie(assembly, motion) |
| RULE-KR-53-1 | 제3장 국회 제53조 제1항 | 제도적 사실 passed_bill_received(bill, government)<br>지위 의무 · president → assembly · 작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill]<br>지위 권능 · president → assembly · 작위 promulgate_passed_bill [직위 presidency · 대상 변수 bill] |
| RULE-KR-53-1-PUBLISH | 제3장 국회 제53조 제1항 | 제도적 사실 law_promulgated(bill) |
| RULE-KR-53-2-POWER | 제3장 국회 제53조 제2항 | 지위 권능 · president → assembly · 작위 request_reconsideration_of_bill [직위 presidency · 대상 변수 bill] |
| RULE-KR-53-2 | 제3장 국회 제53조 제2항 | 제도적 사실 reconsideration_requested(bill) |
| RULE-KR-53-3 | 제3장 국회 제53조 제3항 | 지위 무권능 · president → assembly · 작위 return_partial_or_amended_bill [직위 presidency · 대상 변수 bill]<br>제도적 사실 partial_or_amended_return(bill) |
| RULE-KR-53-4-DUTY | 제3장 국회 제53조 제4항 | 지위 의무 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill]<br>지위 권능 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill] |
| RULE-KR-53-4-RECONSIDER | 제3장 국회 제53조 제4항 | 제도적 사실 bill_reconsidered(bill) |
| RULE-KR-53-4 | 제3장 국회 제53조 제4항 | 제도적 사실 law_confirmed_on_revote(bill) |
| RULE-KR-53-5 | 제3장 국회 제53조 제5항 | 제도적 사실 law_confirmed_by_inaction(bill)<br>제도적 사실 initial_promulgation_deadline_missed(bill) |
| RULE-KR-53-6 | 제3장 국회 제53조 제6항 | 지위 의무 · president → assembly · 작위 promulgate_without_delay [직위 presidency · 대상 변수 bill]<br>제도적 사실 confirmed_law_requires_promulgation(bill)<br>지위 권능 · president → assembly · 작위 promulgate_confirmed_law [직위 presidency · 대상 변수 bill] |
| RULE-KR-53-6-SPEAKER | 제3장 국회 제53조 제6항 | 지위 권능 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill]<br>지위 의무 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill] |
| RULE-KR-53-6-PUBLISH | 제3장 국회 제53조 제6항 | 제도적 사실 law_promulgated(bill) |
| RULE-KR-53-6-SPEAKER-PUBLISH | 제3장 국회 제53조 제6항 | 제도적 사실 law_promulgated(bill) |
| RULE-KR-53-7 | 제3장 국회 제53조 제7항 | 제도적 사실 promulgated_law_in_force(bill) |
| RULE-KR-65-1 | 제3장 국회 제65조 제1항 | 지위 권능 · assembly → officer · 작위 vote_impeachment [직위 plenary · 대상 변수 impeachmentMotion] |
| RULE-KR-65-2 | 제3장 국회 제65조 제2항 | 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) |
| RULE-KR-65-2-EXERCISE | 제3장 국회 제65조 제2항 | 제도적 사실 impeachment_exercise_supported(assembly, officer, office, impeachmentMotion) |
| RULE-KR-65-3 | 제3장 국회 제65조 제3항 | 지위 무권능 · officer → state · 작위 exercise_official_authority [직위 office · 대상 변수 impeachmentMotion]<br>제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) |
| RULE-KR-65-4 | 제3장 국회 제65조 제4항 | 제도적 사실 removed_from_office(officer, office, impeachmentMotion)<br>제도적 사실 no_civil_exemption_from_impeachment(officer, office, impeachmentMotion)<br>제도적 사실 no_criminal_exemption_from_impeachment(officer, office, impeachmentMotion) |
| RULE-KR-111-1-2 | 제6장 헌법재판소 제111조 제1항 | 지위 권능 · constitutionalCourt → officer · 작위 adjudicate_impeachment [직위 fullBench · 대상 변수 impeachmentMotion] |
| RULE-KR-111-2 | 제6장 헌법재판소 제111조 제2항 | 제도적 사실 full_constitutional_court(constitutionalCourt) |
| RULE-KR-111-4 | 제6장 헌법재판소 제111조 제4항 | 지위 권능 · president → candidate · 작위 appoint_constitutional_court_president [직위 presidency · 대상 변수 motion] |
| RULE-KR-113-1 | 제6장 헌법재판소 제113조 제1항 | 제도적 사실 impeachment_concurrence_threshold(officer, office, impeachmentMotion) |
| RULE-KR-71 | 제4장 정부 제1절 대통령 제71조 | 제도적 사실 acting_presidency_started(president, substitute, actingTerm) |
| RULE-KR-75 | 제4장 정부 제75조 | 지위 권능 · president → assembly · 작위 issue_delegated_decree [직위 presidency · 대상 변수 decree] |
| RULE-KR-111-3 | 제6장 헌법재판소 제111조 제3항 | 제도적 사실 justice_selection_supported(candidate, justiceSeat) |
| RULE-KR-111-2-APPOINT | 제6장 헌법재판소 제111조 제2항 | 지위 권능 · president → candidate · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment] |
| RULE-KR-111-3-DUTY | 제6장 헌법재판소 제111조 제3항 | 지위 의무 · president → constitutionalCourt · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment] |
| RULE-KR-111-2-EXERCISE | 제6장 헌법재판소 제111조 제2항 | 제도적 사실 justice_appointment_supported(candidate, justiceSeat, justiceAppointment) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-KR-49-PASS" → "RULE-KR-49-QUORUM" ("references")
- "RULE-KR-49-PASS" → "RULE-KR-49-QUORUM" ("readsJudgment")
- "RULE-KR-49-TIE" → "RULE-KR-49-QUORUM" ("references")
- "RULE-KR-49-TIE" → "RULE-KR-49-QUORUM" ("readsJudgment")
- "RULE-KR-53-1" → "RULE-KR-49-PASS" ("references")
- "RULE-KR-53-1" → "RULE-KR-49-PASS" ("readsJudgment")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-2" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-3" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-71" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-NA-134-2" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-53-1" ("supportedBy")
- "RULE-KR-53-1-PUBLISH" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-71" ("readsJudgment")
- "RULE-KR-53-2-POWER" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-2-POWER" → "RULE-KR-53-1" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-53-2-POWER" ("references")
- "RULE-KR-53-2" → "RULE-KR-53-3" ("references")
- "RULE-KR-53-2" → "RULE-KR-65-2" ("references")
- "RULE-KR-53-2" → "RULE-KR-65-3" ("references")
- "RULE-KR-53-2" → "RULE-KR-71" ("references")
- "RULE-KR-53-2" → "RULE-NA-134-2" ("references")
- "RULE-KR-53-2" → "RULE-KR-53-2-POWER" ("supportedBy")
- "RULE-KR-53-2" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-53-2" → "RULE-KR-53-3" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-71" ("readsJudgment")
- "RULE-KR-53-3" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-3" → "RULE-KR-53-1" ("readsJudgment")
- "RULE-KR-53-4-DUTY" → "RULE-KR-53-2" ("references")
- "RULE-KR-53-4-DUTY" → "RULE-KR-53-2" ("readsJudgment")
- "RULE-KR-53-4-RECONSIDER" → "RULE-KR-53-4-DUTY" ("references")
- "RULE-KR-53-4-RECONSIDER" → "RULE-KR-53-4-DUTY" ("supportedBy")
- "RULE-KR-53-4" → "RULE-KR-53-2" ("references")
- "RULE-KR-53-4" → "RULE-KR-53-4-RECONSIDER" ("references")
- "RULE-KR-53-4" → "RULE-KR-53-4-RECONSIDER" ("supportedBy")
- "RULE-KR-53-4" → "RULE-KR-53-2" ("readsJudgment")
- "RULE-KR-53-5" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-5" → "RULE-KR-53-1" ("supportedBy")
- "RULE-KR-53-6" → "RULE-KR-53-4" ("references")
- "RULE-KR-53-6" → "RULE-KR-53-5" ("references")
- "RULE-KR-53-6" → "RULE-KR-53-4" ("readsJudgment")
- "RULE-KR-53-6" → "RULE-KR-53-5" ("readsJudgment")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-4" ("references")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-5" ("references")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-6" ("references")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-6" ("supportedBy")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-4" ("readsJudgment")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-5" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-6" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-4" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-5" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-2" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-3" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-71" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-NA-134-2" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-6" ("supportedBy")
- "RULE-KR-53-6-PUBLISH" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-71" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-4" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-5" ("readsJudgment")
- "RULE-KR-53-6-SPEAKER-PUBLISH" → "RULE-KR-53-6-SPEAKER" ("references")
- "RULE-KR-53-6-SPEAKER-PUBLISH" → "RULE-KR-53-6-SPEAKER" ("supportedBy")
- "RULE-KR-53-7" → "RULE-KR-53-1-PUBLISH" ("references")
- "RULE-KR-53-7" → "RULE-KR-53-6-PUBLISH" ("references")
- "RULE-KR-53-7" → "RULE-KR-53-6-SPEAKER-PUBLISH" ("references")
- "RULE-KR-53-7" → "RULE-KR-53-1-PUBLISH" ("readsJudgment")
- "RULE-KR-53-7" → "RULE-KR-53-6-PUBLISH" ("readsJudgment")
- "RULE-KR-53-7" → "RULE-KR-53-6-SPEAKER-PUBLISH" ("readsJudgment")
- "RULE-KR-65-2" → "RULE-KR-65-1" ("references")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-1" ("references")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-2" ("references")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-1" ("supportedBy")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-65-3" → "RULE-KR-65-2" ("references")
- "RULE-KR-65-3" → "RULE-NA-134-2" ("references")
- "RULE-KR-65-3" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-65-3" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-65-4" → "RULE-KR-111-1-2" ("references")
- "RULE-KR-65-4" → "RULE-KR-113-1" ("references")
- "RULE-KR-65-4" → "RULE-KR-111-1-2" ("supportedBy")
- "RULE-KR-65-4" → "RULE-KR-113-1" ("readsJudgment")
- "RULE-KR-111-1-2" → "RULE-KR-65-2" ("references")
- "RULE-KR-111-1-2" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-111-4" → "RULE-KR-49-PASS" ("references")
- "RULE-KR-111-4" → "RULE-KR-49-PASS" ("readsJudgment")
- "RULE-KR-113-1" → "RULE-KR-111-2" ("references")
- "RULE-KR-111-2-APPOINT" → "RULE-KR-111-3" ("references")
- "RULE-KR-111-2-APPOINT" → "RULE-KR-111-3" ("readsJudgment")
- "RULE-KR-111-3-DUTY" → "RULE-KR-111-2-APPOINT" ("references")
- "RULE-KR-111-3-DUTY" → "RULE-KR-111-3" ("references")
- "RULE-KR-111-3-DUTY" → "RULE-KR-111-2-APPOINT" ("supportedBy")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-111-2-APPOINT" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-71" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-2" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-3" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-NA-134-2" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-111-2-APPOINT" ("supportedBy")
- "RULE-KR-111-2-EXERCISE" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-71" ("readsJudgment")
