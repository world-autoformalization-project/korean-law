# 원문 대조 역번역 감사 리포트 — 주택임대차보호법 시행령 (제10조·제11조)

> **목적 (Gate 5 Validation):** Plane 1 Normative IR을 결정론적으로 한글 역번역하여 공포된 성문법 원문과 1:1 대조합니다.

- **법령 슬러그:** `housing_lease_decree`
- **원자 규칙 수:** 2개 | **준용 전개 파생 규칙 수:** 0개 | **Bi-Temporal 표:** 1개 | **원문 조항 레코드 수:** 2개

---

## Bi-Temporal 정량 기준표 (StatutePackage.tables)

### Bi-Temporal 기준표: `HL-DEC-SUPER-PRIORITY` — 주택임대차보호법 시행령 제10조·제11조 지역별 소액임차인 보증금 및 최우선변제금 기준표
- **기준 시점 키(`temporalAnchorKey`):** `earliestMortgageDate`

| 시행 기간 | 매칭 키 | 기준 수치 | 원문 ID |
| :--- | :--- | :--- | :--- |
| 2023-02-21 ~ 현행 | region=seoul | maxDepositWon=165,000,000, maxProtectedWon=55,000,000 | `HL-DEC-10-11-2023` |
| 2023-02-21 ~ 현행 | region=metroOvercrowded | maxDepositWon=145,000,000, maxProtectedWon=48,000,000 | `HL-DEC-10-11-2023` |
| 2023-02-21 ~ 현행 | region=metroCityEtc | maxDepositWon=85,000,000, maxProtectedWon=28,000,000 | `HL-DEC-10-11-2023` |
| 2023-02-21 ~ 현행 | region=other | maxDepositWon=75,000,000, maxProtectedWon=25,000,000 | `HL-DEC-10-11-2023` |
| 2021-05-11 ~ 2023-02-21 | region=seoul | maxDepositWon=150,000,000, maxProtectedWon=50,000,000 | `HL-DEC-10-11-2021` |
| 2021-05-11 ~ 2023-02-21 | region=metroOvercrowded | maxDepositWon=130,000,000, maxProtectedWon=43,000,000 | `HL-DEC-10-11-2021` |
| 2021-05-11 ~ 2023-02-21 | region=metroCityEtc | maxDepositWon=70,000,000, maxProtectedWon=23,000,000 | `HL-DEC-10-11-2021` |
| 2021-05-11 ~ 2023-02-21 | region=other | maxDepositWon=60,000,000, maxProtectedWon=20,000,000 | `HL-DEC-10-11-2021` |

---

## RULE-HL-DEC-10-11-2023 — 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행) (제10조·제11조 (2023.2.21. 시행))

### 1) 성문법 원문 (Source of Truth)
> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천800만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천800만원 4. 그 밖의 지역: 2천500만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억6천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억4천500만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 8천500만원 4. 그 밖의 지역: 7천500만원
> *(SHA-256: `9db283893936f05d...`, ID: `HL-DEC-10-11-2023`)*

### 2) IR 결정론적 한글 역번역
- **위계 / 해석 모드:** 대통령령(시행령) / 사회·약자보호 특별법
- **시행 기간 / 기준 시점 키:** 2023-02-21 ~ 현행 (기준 키: `earliestMortgageDate`)
- **위임 근거:** `RULE-HL-8-1`
- **우선순위(Override):** `RULE-HL-DEC-10-11-2021` (lexPosterior)
- **열거 성격:** 한정열거 (반대해석 허용)
- **구성요건(전제):** [사실: 경매신청 등기 전 제3조 제1항 대항요건 구비] AND [수식 비교: 보증금이 최선순위 담보물권 설정일 기준 지역별 소액임차인 상한 이하 (임차 보증금(depositWon) <= 표조회[HL-DEC-SUPER-PRIORITY.maxDepositWon: 시행령 제11조 지역별 소액임차인 보증금 상한])]
- **단서/예외(배제):** [사실: 제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제]
- **법적 효과(호펠드):** 청구권(Claim): tenant → auctionCourt [2023.2.21. 시행령 기준 최우선변제금 수령 (super_priority_decree_protected_amount, 작위)]
- **효력 격자:** 별도 효력 변경 없음 (타 법령상 효력 불간섭)
- **정량 산정 수식(ValueExpr):** `maxDepositThresholdWon`(시행령 제11조 소액임차인 보증금 상한, KRW) = 표조회[HL-DEC-SUPER-PRIORITY.maxDepositWon: 지역별 보증금 상한]; `maxProtectedCapWon`(시행령 제10조 제1항 지역별 최우선변제금 상한, KRW) = 표조회[HL-DEC-SUPER-PRIORITY.maxProtectedWon: 지역별 최우선변제금 상한]; `halfHouseValueCapWon`(시행령 제10조 제2항 주택가액 2분의 1 상한, KRW) = ⌊주택가액(houseValueWon) / 2⌋; `protectedAmountWon`(최종 최우선변제 인정액 (min(보증금, 지역 상한, 주택가액 1/2)), KRW) = min(임차 보증금(depositWon), 표조회[HL-DEC-SUPER-PRIORITY.maxProtectedWon: 지역별 최우선변제금 상한], ⌊주택가액(houseValueWon) / 2⌋)

---

## RULE-HL-DEC-10-11-2021 — 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준) (제10조·제11조 (2021.5.11. 시행))

### 1) 성문법 원문 (Source of Truth)
> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천300만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천300만원 4. 그 밖의 지역: 2천만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억3천만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 7천만원 4. 그 밖의 지역: 6천만원
> *(SHA-256: `c877ac6a323d00c1...`, ID: `HL-DEC-10-11-2021`)*

### 2) IR 결정론적 한글 역번역
- **위계 / 해석 모드:** 대통령령(시행령) / 사회·약자보호 특별법
- **시행 기간 / 기준 시점 키:** 2021-05-11 ~ 2023-02-21 (기준 키: `earliestMortgageDate`)
- **위임 근거:** `RULE-HL-8-1`
- **열거 성격:** 한정열거 (반대해석 허용)
- **구성요건(전제):** [사실: 경매신청 등기 전 제3조 제1항 대항요건 구비] AND [수식 비교: 보증금이 최선순위 담보물권 설정일 기준 지역별 소액임차인 상한 이하 (임차 보증금(depositWon) <= 표조회[HL-DEC-SUPER-PRIORITY.maxDepositWon: 시행령 제11조 지역별 소액임차인 보증금 상한])]
- **단서/예외(배제):** [사실: 제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제]
- **법적 효과(호펠드):** 청구권(Claim): tenant → auctionCourt [2021.5.11. 시행령 기준 최우선변제금 수령 (super_priority_decree_protected_amount, 작위)]
- **효력 격자:** 별도 효력 변경 없음 (타 법령상 효력 불간섭)
- **정량 산정 수식(ValueExpr):** `maxDepositThresholdWon`(시행령 제11조 소액임차인 보증금 상한, KRW) = 표조회[HL-DEC-SUPER-PRIORITY.maxDepositWon: 지역별 보증금 상한]; `maxProtectedCapWon`(시행령 제10조 제1항 지역별 최우선변제금 상한, KRW) = 표조회[HL-DEC-SUPER-PRIORITY.maxProtectedWon: 지역별 최우선변제금 상한]; `halfHouseValueCapWon`(시행령 제10조 제2항 주택가액 2분의 1 상한, KRW) = ⌊주택가액(houseValueWon) / 2⌋; `protectedAmountWon`(최종 최우선변제 인정액 (min(보증금, 지역 상한, 주택가액 1/2)), KRW) = min(임차 보증금(depositWon), 표조회[HL-DEC-SUPER-PRIORITY.maxProtectedWon: 지역별 최우선변제금 상한], ⌊주택가액(houseValueWon) / 2⌋)

---
