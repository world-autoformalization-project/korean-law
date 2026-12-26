# 주택임대차보호법 시행령 (제10조·제11조) 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-DECREE-HOUSING-LEASE · 모듈 decrees/housing_lease_decree
- 입력 조건 표 HL-DEC-SUPER-PRIORITY의 선택 키 region
- 입력 조건 HL-DEC-IC-AMOUNTS · 음수 금지 depositWon, houseValueWon
- 공동 배분 범위 house · 금액 protectedAmountWon · 한도 halfHouseValueCapWon
- protectedAmountWon의 배분 권리 근거 RULE-HL-8-1

## RULE-HL-DEC-11-2023 · 제10조·제11조 (2023.2.21. 시행) — 시행령 제11조 지역별 보증금 기준 충족

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천800만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천800만원 4. 그 밖의 지역: 2천500만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억6천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억4천500만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 8천500만원 4. 그 밖의 지역: 7천500만원

원문 HL-DEC-10-11-2023 · SHA-256 6189b6b24858a76d8942d052f8fdd9329cec06235a0ff6f222bf7fedd98d10b9

- 대통령령(위계 4) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2023-02-21부터 (종료일 미정)
- 요건 depositWon(won) ≤ 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 예외 없음
- 도출 제도적 사실 decree_threshold_met(tenant, house)
- 공통 원문 사유 제10조와 제11조가 함께 수록된 버전별 원문에서 제11조의 보증금 기준만 판단함
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘보증금이 다음 각 호의 구분에 의한 금액 이하’ → `/pre/args/2/args/1` = `maxDepositWon` · 검토 대기

## RULE-HL-DEC-11-2021 · 제10조·제11조 (2021.5.11. 시행) — 시행령 제11조 지역별 보증금 기준 충족

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천300만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천300만원 4. 그 밖의 지역: 2천만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억3천만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 7천만원 4. 그 밖의 지역: 6천만원

원문 HL-DEC-10-11-2021 · SHA-256 07d6d79656730ff5b1f7b017349ea0d255983ae7c7325ba7a50698983f486a32

- 대통령령(위계 4) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2021-05-11부터 2023-02-21까지 (종료일 제외)
- 요건 depositWon(won) ≤ 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 예외 없음
- 도출 제도적 사실 decree_threshold_met(tenant, house)
- 공통 원문 사유 제10조와 제11조가 함께 수록된 버전별 원문에서 제11조의 보증금 기준만 판단함
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘보증금이 다음 각 호의 구분에 의한 금액 이하’ → `/pre/args/2/args/1` = `maxDepositWon` · 검토 대기

## RULE-HL-DEC-10-11-2023 · 제10조·제11조 (2023.2.21. 시행) — 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행)

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천800만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천800만원 4. 그 밖의 지역: 2천500만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억6천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억4천500만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 8천500만원 4. 그 밖의 지역: 7천500만원

원문 HL-DEC-10-11-2023 · SHA-256 6189b6b24858a76d8942d052f8fdd9329cec06235a0ff6f222bf7fedd98d10b9

- 대통령령(위계 4) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2023-02-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 제도적 사실 decree_threshold_met(tenant, house)))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 배분 단위 동일 tenant 또는 동일 household · 합산 depositWon · 공통 사실 ["region","houseValueWon"] · 공통 사건 ["earliestMortgageDate"]
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2023-02-21)
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_decree_protected_amount (decreeVersion=2023-02-21)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 decree_threshold_met(tenant, house) · 도출 후보 RULE-HL-DEC-11-2023, RULE-HL-DEC-11-2021 · 외부 전제 불허
- 산식 halfHouseValueCapWon = ⌊houseValueWon(won) / 2⌋
- 산식 maxDepositThresholdWon = 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 maxProtectedCapWon = 표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 protectedAmountWon = 최솟값(depositWon(won), 최솟값(표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate), ⌊houseValueWon(won) / 2⌋))
- 공통 원문 사유 제10조 제4항의 배분 단위를 먼저 정하고 제1항·제2항의 금액과 제3항의 공동 상한을 같은 단위에 적용하므로 합산 계획과 금액 산식을 연결함. 제11조 금액 기준은 독립 판단으로 참조함
- 적용 배제 RULE-HL-DEC-10-11-2021 · lexPosterior
- 해석 선택 [modelingAssumption] 가정공동생활을 하는 경우 → 같은 주택의 동일 임차인 또는 동일 공동생활 식별자별로 보증금을 합산한 뒤 제11조 기준을 적용 (공동생활 여부는 입력으로 받으며 명시적 미정은 가능한 합산 범위로 보존함. 역할 생략은 관계별 독립 식별자로 처리)
- 해석 선택 [modelingAssumption] 주택가액의 2분의 1 → 원 미만 버림 (정수 원 단위 상한을 넘지 않도록 함)
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘주택가액의 2분의 1’ → `/outputs/halfHouseValueCapWon/args/1` = `2` · 검토 대기
- 대조 항목 ‘가정공동생활을 하는 경우’ → `/grouping/groupRole` = `household` · 검토 대기
- 대조 항목 ‘각 보증금을 합산한다’ → `/grouping/sumKey` = `depositWon` · 검토 대기

## RULE-HL-DEC-10-11-2021 · 제10조·제11조 (2021.5.11. 시행) — 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준)

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천300만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천300만원 4. 그 밖의 지역: 2천만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억3천만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 7천만원 4. 그 밖의 지역: 6천만원

원문 HL-DEC-10-11-2021 · SHA-256 07d6d79656730ff5b1f7b017349ea0d255983ae7c7325ba7a50698983f486a32

- 대통령령(위계 4) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2021-05-11부터 2023-02-21까지 (종료일 제외)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 제도적 사실 decree_threshold_met(tenant, house)))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 배분 단위 동일 tenant 또는 동일 household · 합산 depositWon · 공통 사실 ["region","houseValueWon"] · 공통 사건 ["earliestMortgageDate"]
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2021-05-11)
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_decree_protected_amount (decreeVersion=2021-05-11)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 decree_threshold_met(tenant, house) · 도출 후보 RULE-HL-DEC-11-2023, RULE-HL-DEC-11-2021 · 외부 전제 불허
- 산식 halfHouseValueCapWon = ⌊houseValueWon(won) / 2⌋
- 산식 maxDepositThresholdWon = 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 maxProtectedCapWon = 표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 protectedAmountWon = 최솟값(depositWon(won), 최솟값(표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate), ⌊houseValueWon(won) / 2⌋))
- 공통 원문 사유 제10조 제4항의 배분 단위를 먼저 정하고 제1항·제2항의 금액과 제3항의 공동 상한을 같은 단위에 적용하므로 합산 계획과 금액 산식을 연결함. 제11조 금액 기준은 독립 판단으로 참조함
- 해석 선택 [modelingAssumption] 가정공동생활을 하는 경우 → 같은 주택의 동일 임차인 또는 동일 공동생활 식별자별로 보증금을 합산한 뒤 제11조 기준을 적용 (공동생활 여부는 입력으로 받으며 명시적 미정은 가능한 합산 범위로 보존함. 역할 생략은 관계별 독립 식별자로 처리)
- 해석 선택 [modelingAssumption] 주택가액의 2분의 1 → 원 미만 버림 (정수 원 단위 상한을 넘지 않도록 함)
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘주택가액의 2분의 1’ → `/outputs/halfHouseValueCapWon/args/1` = `2` · 검토 대기
- 대조 항목 ‘가정공동생활을 하는 경우’ → `/grouping/groupRole` = `household` · 검토 대기
- 대조 항목 ‘각 보증금을 합산한다’ → `/grouping/sumKey` = `depositWon` · 검토 대기

## 기준표 HL-DEC-SUPER-PRIORITY

- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=seoul · maxDepositWon=165000000원, maxProtectedWon=55000000원
- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=metroOvercrowded · maxDepositWon=145000000원, maxProtectedWon=48000000원
- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=metroCityEtc · maxDepositWon=85000000원, maxProtectedWon=28000000원
- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=other · maxDepositWon=75000000원, maxProtectedWon=25000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=seoul · maxDepositWon=150000000원, maxProtectedWon=50000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=metroOvercrowded · maxDepositWon=130000000원, maxProtectedWon=43000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=metroCityEtc · maxDepositWon=70000000원, maxProtectedWon=23000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=other · maxDepositWon=60000000원, maxProtectedWon=20000000원
