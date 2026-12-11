# 규범 의존성·위임·우선순위·준용 그래프 — `korean_legal_system`

- **노드(규범) 수:** 23 | **엣지(관계) 수:** 38 | **위임 순환 여부:** ✅ 순환 없음 | **준용 순환 여부:** ✅ 순환 없음

```mermaid
flowchart LR
  RULE_CIVIL_618["RULE-CIVIL-618 (제3편 제2장 제7절 제618조 (임대차의 의의))"]
  RULE_HL_3_1["RULE-HL-3-1 (제3조 제1항)"]
  RULE_HL_3_4["RULE-HL-3-4 (제3조 제4항)"]
  RULE_HL_3_2_2["RULE-HL-3_2-2 (제3조의2 제2항)"]
  RULE_HL_3_3_1_APPLY["RULE-HL-3_3-1-APPLY (제3조의3 제1항·제2항)"]
  RULE_HL_3_3_1_ORDER["RULE-HL-3_3-1-ORDER (제3조의3 제1항·제2항)"]
  RULE_HL_3_3_5_ACQUIRE["RULE-HL-3_3-5-ACQUIRE (제3조의3 제5항)"]
  RULE_HL_3_3_5_PRESERVE["RULE-HL-3_3-5-PRESERVE (제3조의3 제5항)"]
  RULE_HL_3_3_6["RULE-HL-3_3-6 (제3조의3 제6항)"]
  RULE_HL_4_1["RULE-HL-4-1 (제4조 제1항)"]
  RULE_HL_4_2["RULE-HL-4-2 (제4조 제2항)"]
  RULE_HL_6_1["RULE-HL-6-1 (제6조 제1항·제3항)"]
  RULE_HL_6_2["RULE-HL-6-2 (제6조 제2항)"]
  RULE_HL_6_2_1["RULE-HL-6_2-1 (제6조의2 제1항·제2항)"]
  RULE_HL_6_3_1["RULE-HL-6_3-1 (제6조의3 제1항·제2항)"]
  RULE_HL_6_3_4["RULE-HL-6_3-4 (제6조의3 제4항)"]
  RULE_HL_6_3_5["RULE-HL-6_3-5 (제6조의3 제5항·제6항)"]
  RULE_HL_7_1["RULE-HL-7-1 (제7조 제1항·제2항)"]
  RULE_HL_7_1_REDUCE["RULE-HL-7-1-REDUCE (제7조 제1항·제2항)"]
  RULE_HL_8_1["RULE-HL-8-1 (제8조 제1항·제3항)"]
  RULE_HL_10["RULE-HL-10 (제10조)"]
  RULE_HL_DEC_10_11_2023["RULE-HL-DEC-10-11-2023 (제10조·제11조 (2023.2.21. 시행))"]
  RULE_HL_DEC_10_11_2021["RULE-HL-DEC-10-11-2021 (제10조·제11조 (2021.5.11. 시행))"]
  RULE_HL_3_1 -->|"참조"| RULE_CIVIL_618
  RULE_HL_3_4 -->|"참조"| RULE_HL_3_1
  RULE_HL_3_2_2 -->|"참조"| RULE_HL_3_1
  RULE_HL_3_3_1_APPLY -->|"참조"| RULE_HL_3_1
  RULE_HL_3_3_1_APPLY -->|"참조"| RULE_HL_3_2_2
  RULE_HL_3_3_1_ORDER -->|"참조"| RULE_HL_3_3_1_APPLY
  RULE_HL_3_3_5_ACQUIRE -->|"참조"| RULE_HL_3_3_1_ORDER
  RULE_HL_3_3_5_ACQUIRE -->|"참조"| RULE_HL_3_1
  RULE_HL_3_3_5_ACQUIRE -->|"참조"| RULE_HL_3_2_2
  RULE_HL_3_3_5_PRESERVE -->|"참조"| RULE_HL_3_3_1_ORDER
  RULE_HL_3_3_5_PRESERVE -->|"참조"| RULE_HL_3_1
  RULE_HL_3_3_5_PRESERVE -->|"참조"| RULE_HL_3_2_2
  RULE_HL_3_3_6 -->|"참조"| RULE_HL_3_3_5_ACQUIRE
  RULE_HL_3_3_6 -->|"참조"| RULE_HL_3_3_5_PRESERVE
  RULE_HL_3_3_6 -->|"참조"| RULE_HL_8_1
  RULE_HL_3_3_6 ==>|"override: lexSpecialis"| RULE_HL_8_1
  RULE_HL_4_1 -->|"참조"| RULE_CIVIL_618
  RULE_HL_4_2 -->|"참조"| RULE_HL_4_1
  RULE_HL_6_1 -->|"참조"| RULE_HL_4_1
  RULE_HL_6_2 -->|"참조"| RULE_HL_6_1
  RULE_HL_6_2_1 -->|"참조"| RULE_HL_6_1
  RULE_HL_6_2_1 -->|"참조"| RULE_HL_6_2
  RULE_HL_6_2_1 ==>|"override: notwithstandingClause"| RULE_HL_6_2
  RULE_HL_6_3_1 -->|"참조"| RULE_HL_6_1
  RULE_HL_6_3_1 -->|"참조"| RULE_HL_7_1
  RULE_HL_6_3_1 ==>|"override: notwithstandingClause"| RULE_HL_6_1
  RULE_HL_6_3_4 -->|"참조"| RULE_HL_6_3_1
  RULE_HL_6_3_4 -->|"참조"| RULE_HL_6_2_1
  RULE_HL_6_3_4 ==>|"준용"| RULE_HL_6_2_1
  RULE_HL_6_3_5 -->|"참조"| RULE_HL_6_3_1
  RULE_HL_7_1_REDUCE -->|"참조"| RULE_HL_7_1
  RULE_HL_8_1 -->|"참조"| RULE_HL_3_1
  RULE_HL_10 -->|"참조"| RULE_CIVIL_618
  RULE_HL_DEC_10_11_2023 -->|"참조"| RULE_HL_8_1
  RULE_HL_DEC_10_11_2023 ==>|"override: lexPosterior"| RULE_HL_DEC_10_11_2021
  RULE_HL_DEC_10_11_2023 -.->|"위임근거"| RULE_HL_8_1
  RULE_HL_DEC_10_11_2021 -->|"참조"| RULE_HL_8_1
  RULE_HL_DEC_10_11_2021 -.->|"위임근거"| RULE_HL_8_1
```
