# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-CA-9 | 제9조(형사미성년자) | 지위 의무 · court → defendant · 부작위 punish_charged_act<br>제도적 사실 under_criminal_age(defendant, chargedAct) |
| RULE-CA-13 | 제13조(고의) | 지위 의무 · court → defendant · 부작위 punish_charged_act |
| RULE-CA-14 | 제14조(과실) | 제도적 사실 negligence_special_basis(defendant, chargedAct) |
| RULE-CA-21-1 | 제21조 제1항 | 지위 의무 · court → defendant · 부작위 punish_charged_act<br>제도적 사실 justified_defense(defendant, chargedAct) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-CA-13" → {"key":{"args":["ca_13_unawareness_exception",["defendant","chargedAct","offenceElement"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-CA-14" → "RULE-CA-13" ("references")
- "RULE-CA-14" → {"key":{"args":["ca_13_unawareness_exception",["defendant","chargedAct","offenceElement"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-CA-14" → {"key":{"args":["ca_14_negligence_penalty",["defendant","chargedAct","offenceElement"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
