# 규범 의존성·위임·우선순위·준용 그래프 — `housing_lease_decree`

- **노드(규범) 수:** 2 | **엣지(관계) 수:** 5 | **위임 순환 여부:** ✅ 순환 없음 | **준용 순환 여부:** ✅ 순환 없음

```mermaid
flowchart LR
  RULE_HL_DEC_10_11_2023["RULE-HL-DEC-10-11-2023 (제10조·제11조 (2023.2.21. 시행))"]
  RULE_HL_DEC_10_11_2021["RULE-HL-DEC-10-11-2021 (제10조·제11조 (2021.5.11. 시행))"]
  RULE_HL_DEC_10_11_2023 -->|"참조"| RULE_HL_8_1
  RULE_HL_DEC_10_11_2023 ==>|"override: lexPosterior"| RULE_HL_DEC_10_11_2021
  RULE_HL_DEC_10_11_2023 -.->|"위임근거"| RULE_HL_8_1
  RULE_HL_DEC_10_11_2021 -->|"참조"| RULE_HL_8_1
  RULE_HL_DEC_10_11_2021 -.->|"위임근거"| RULE_HL_8_1
```
