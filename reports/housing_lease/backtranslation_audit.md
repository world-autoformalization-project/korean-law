# 주택임대차보호법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-HOUSING-LEASE · 모듈 statutes/housing_lease
- 입력 조건 폐기 입력 overdueRentMonths · 대체 입력 rentPeriodsInArrearsAtExpiry, maxRentPeriodsInArrearsByDemand
- 입력 조건 폐기 입력 fraudulentLease · 대체 입력 HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS, HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT
- 입력 조건 폐기 입력 agreedCompensation · 대체 입력 HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS, HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT
- 입력 조건 폐기 입력 unauthorizedSublease · 대체 입력 HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS, HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT
- 입력 조건 폐기 입력 grossNegligenceDamage · 대체 입력 HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS, HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT
- 입력 조건 폐기 입력 housingDestroyed · 대체 입력 HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS, HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT
- 입력 조건 폐기 입력 demolitionOrReconstruction · 대체 입력 HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS, HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT
- 입력 조건 폐기 입력 clauseViolatesHousingLeaseAct · 대체 입력 HL-SLOT-10-CONTRARY
- 입력 조건 폐기 입력 clauseUnfavorableToTenant · 대체 입력 HL-SLOT-10-UNFAVORABLE-FACTS, HL-SLOT-10-UNFAVORABLE-ASSESSMENT
- 입력 조건 HL-IC-RENT-RATIO-CONSISTENCY · currentRentWon에서 requestedRentWon까지 증감률 requestedIncreaseRatioPct의 오차 허용 범위 50bp
- 입력 조건 HL-IC-NON-NEGATIVE-VALUES · 음수 금지 currentRentWon, requestedRentWon, localOrdinanceCapBps, maxRentPeriodsInArrearsByDemand, rentPeriodsInArrearsAtExpiry, renewalUsedCount, monthsBeforeExpiry, monthsSinceLastIncrease, contractTermMonths, monthlyConvertedRentWon, actualDamagesWon
- 입력 조건 법률 판단 HL-SLOT-2-RESIDENTIAL의 전제 사실 housingUseDisputed
- 입력 조건 법률 판단 HL-SLOT-11-TEMPORARY의 전제 사실 housingUseDisputed
- 입력 조건 HL-IC-ART2-CHECK-LEASE-BASIS · 상세 입력 [agreedUseAndProfit, agreedRentPayment]과 요약 입력 [existingHousingLease]의 중복 경고
- 입력 조건 HL-IC-ART7-DATE-VS-MONTHS · 상세 입력 [lastRentAgreementOrIncreaseDate]과 요약 입력 [monthsSinceLastIncrease]의 중복 경고
- 입력 조건 HL-IC-17470-CHECK-CONTINUATION · 상세 입력 [leaseExpiryDate]과 요약 입력 [leaseContinuingAt17470]의 중복 경고
- 입력 조건 HL-IC-ART6_3-CHECK-REFUSAL-AND-RENEWAL · 상세 입력 [refusedUnderActualResidence]과 요약 입력 [renewedByDemand]의 중복 경고
- 입력 조건 HL-IC-ART6_3-CHECK-OBSERVATION-DATES · 상세 입력 [tenantDemandedRenewal]과 요약 입력 [renewedByDemand]의 중복 경고
- 입력 조건 HL-IC-ART6_3-DATE-VS-MONTHS · 상세 입력 [leaseExpiryDate, renewalDemandDate]과 요약 입력 [monthsBeforeExpiry]의 중복 경고
- 외부 전제로 허용하는 판단 제도적 사실 opposing_power(tenant, house)

## RULE-HL-2 · 제2조 — 주거용 건물의 임대차에 대한 보호법 적용

> 이 법은 주거용 건물(이하 “주택”이라 한다)의 전부 또는 일부의 임대차에 관하여 적용한다. 그 임차주택(賃借住宅)의 일부가 주거 외의 목적으로 사용되는 경우에도 또한 같다.

원문 HL-ART-2 · SHA-256 4b513e222e813d7b714acffe09c2bcca2c17f03c2b9136f8a95361a3aa611d8a

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-CIVIL-618, RULE-HL-11
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(existingHousingLease) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [(동일 당사자와 주택에 관해 이미 성립한 임대차가 별도 근거로 확인됨 (existingHousingLease) 또는 주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 lease_formed(tenant, landlord)], 그 밖에는 [부정(1(scalar) = 1(scalar))])], 그 밖에는 [주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 lease_formed(tenant, landlord)], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(housingUseDisputed) 중 하나라도 기록에 있음]에 해당하면 [(부정(이번 임대차의 주거용 또는 일시사용 해당 여부가 쟁점임 (housingUseDisputed)) 또는 법률 판단 건물의 전부 또는 일부가 주거용이고 임차주택의 일부를 다른 용도로 사용하는 경우도 포함함 (HL-SLOT-2-RESIDENTIAL · 근거와 이유 필요))], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [동일 당사자와 주택에 관해 이미 성립한 임대차가 별도 근거로 확인됨 (existingHousingLease)]
- 예외 주 분기 선택 조건 [관찰(housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(이번 임대차의 주거용 또는 일시사용 해당 여부가 쟁점임 (housingUseDisputed) 그리고 제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house))], 그 밖에는 [부정(1(scalar) = 1(scalar))]
- 도출 제도적 사실 housing_lease_act_applies(tenant, landlord, house)
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 lease_formed(tenant, landlord) · 도출 후보 RULE-CIVIL-618 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/2/args/1 (긍정) · 제도적 사실 lease_formed(tenant, landlord) · 도출 후보 RULE-CIVIL-618 · 외부 전제 불허
- 판단 참조 /exc/args/1/args/1 (부정) · 제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house) · 도출 후보 RULE-HL-11 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 임대차 → 종전 요약 입력은 주택임대차 사건을 전제함. 약정 자료가 주어지면 민법 제618조의 성립 또는 해당 주택의 독립된 기존 임대차 근거가 필요함 (이번 약정의 성립 여부와 승계 등의 이유로 이미 확인된 임대차를 구별하고 반대 자료가 있으면 추정하지 않음)
- 해석 선택 [openForPlane2] 주거용 건물 → 용도 심사를 명시적으로 요청하면 주거용 해당 여부와 일시사용 제외 사유를 독립적으로 심사함 (주거 외 겸용이나 기간만으로 적용 여부를 추단하지 않음)
- 대조 항목 ‘주거용 건물’ → `/conclusions/0/args/0` = `housing_lease_act_applies` · 검토 대기

## RULE-HL-11 · 제11조 — 명백한 일시사용 목적의 임대차 제외

> 이 법은 일시사용하기 위한 임대차임이 명백한 경우에는 적용하지 아니한다.

원문 HL-ART-11 · SHA-256 4c90d6d0651d7d866f6b1f8e827c41a0f3b9246e97d6870af6078794bf50e469

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 landlord
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 법률 판단 일시사용하기 위한 임대차임이 명백함 (HL-SLOT-11-TEMPORARY · 근거와 이유 필요)
- 예외 없음
- 도출 제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house)
- 해석 선택 [openForPlane2] 일시사용하기 위한 임대차임이 명백한 경우 → 계약 목적을 토대로 명백한 일시사용에 해당하는지 별도의 법률 평가를 받음 (명백성을 증명도와 동일시하거나 단기라는 사실만으로 제외하지 않음)
- 대조 항목 ‘일시사용’ → `/conclusions/0/args/0` = `housing_lease_temporary_exclusion` · 검토 대기

## RULE-HL-3-1 · 제3조 제1항 — 대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력)

> 임대차는 그 등기가 없는 경우에도 임차인이 주택의 인도와 주민등록을 마친 때에는 그 다음 날부터 제삼자에 대하여 효력이 생긴다. 이 경우 전입신고를 한 때에 주민등록이 된 것으로 본다.

원문 HL-ART-3-1 · SHA-256 92f0d69730fc45acc5b5e3f69b17bada54adf3223e5694331ddfeabd683f1495

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-CIVIL-618
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주택 인도 완료 (housingDelivered) 그리고 (전입신고 완료 (주민등록 간주) (residentRegistrationFiled) 그리고 기준일(평가일)이 housingDeliveryDate, residentRegistrationDate 중 가장 늦은 날의 익일 0시 이후(해당 시각 포함))))
- 예외 없음
- 도출 지위 면책 · tenant → thirdParty · 작위 opposing_power_against_third_party
- 도출 제도적 사실 opposing_power(tenant, house)
- 대조용 대립 지위 · 지위 권능 · thirdParty → tenant · 작위 opposing_power_against_third_party
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전입신고를 한 때에 주민등록이 된 것으로 본다
- 해석 선택 [modelingAssumption] 그 다음 날부터 제삼자에 대하여 효력이 생긴다 → 주택 인도일과 전입신고일 중 늦은 날의 익일 0시 효력 발생(민법 제161조 공휴일 연장 미적용) (대항력 발생 시점을 일자 경계(익일 0시)로 확정하여 당일 설정 담보물권과의 시간 경합을 모델링하기 위한 기저 형식화 선택)
- 대조 항목 ‘그 다음 날부터’ → `/pre/args/1/args/1/args/1/args/0/nextDay/keys/1` = `residentRegistrationDate` · 검토 대기
- 대조 항목 ‘제삼자에 대하여 효력이 생긴다’ → `/conclusions/1/args/0` = `opposing_power` · 검토 대기

## RULE-HL-3-4 · 제3조 제4항 — 양수인의 임대인 지위 당연 승계 (간주)

> 임차주택의 양수인(그 밖에 임대할 권리를 승계한 자를 포함한다)은 임대인의 지위를 승계한 것으로 본다.

원문 HL-ART-3-4 · SHA-256 d01353ed5f2dceaafb5adfacd4be622745dcee25d62f6f412693b0c3755afaf8

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(housingDelivered, residentRegistrationFiled, housingDeliveryDate, residentRegistrationDate, leaseholdRegistrationCompleted, registrationNamesTenant) 중 하나라도 기록에 있음 또는 판단(제도적 사실 opposing_power(tenant, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 opposing_power(tenant, house)], 그 밖에는 [(제도적 사실 opposing_power(tenant, house) 또는 심사 대상 임차인의 해당 주택에 대한 대항력 구비 (hasOpposingPower))] 그리고 임차주택 양도 (ownershipTransferred)))
- 예외 없음
- 도출 지위 의무 · transferee → tenant · 작위 assume_landlord_position_and_return_deposit
- 대조용 표준 지위 · 지위 청구권 · tenant → transferee · 작위 assume_landlord_position_and_return_deposit
- 대조용 대립 지위 · 지위 자유 · transferee → tenant · 부작위 assume_landlord_position_and_return_deposit
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 판단 참조 /pre/args/1/args/0/args/2/args/0 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 간주 임차주택의 양수인은 임대인의 지위를 승계한 것으로 본다
- 대조 항목 ‘임대인의 지위를 승계’ → `/effect/action` = `assume_landlord_position_and_return_deposit` · 검토 대기

## RULE-HL-3_2-2 · 제3조의2 제2항 — 확정일자부 우선변제권

> 대항요건과 임대차계약증서상의 확정일자를 갖춘 임차인은 민사집행법에 따른 경매 또는 국세징수법에 따른 공매를 할 때에 임차주택(대지를 포함한다)의 환가대금에서 후순위권리자나 그 밖의 채권자보다 우선하여 보증금을 변제받을 권리가 있다.

원문 HL-ART-3_2-2 · SHA-256 019df6f673a08a05989ebaead9e821602c9c5b1d9736197fc91624dd4dc2b67f

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(housingDelivered, residentRegistrationFiled, housingDeliveryDate, residentRegistrationDate, leaseholdRegistrationCompleted, registrationNamesTenant) 중 하나라도 기록에 있음 또는 판단(제도적 사실 opposing_power(tenant, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 opposing_power(tenant, house)], 그 밖에는 [(제도적 사실 opposing_power(tenant, house) 또는 심사 대상 임차인의 해당 주택에 대한 대항력 구비 (hasOpposingPower))] 그리고 (임대차계약증서 확정일자 구비 (hasFixedDate) 그리고 경매 또는 공매 개시 (auctionOrPublicSale))))
- 예외 없음
- 도출 지위 청구권 · tenant → auctionCourt · 작위 priority_deposit_repayment_over_junior_creditors
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 priority_deposit_repayment_over_junior_creditors
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 판단 참조 /pre/args/1/args/0/args/2/args/0 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 대조 항목 ‘확정일자’ → `/effect/action` = `priority_deposit_repayment_over_junior_creditors` · 검토 대기

## RULE-HL-3_3-1-APPLY · 제3조의3 제1항·제2항 — 임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준)

> ① 임대차가 끝난 후 보증금이 반환되지 아니한 경우 임차인은 임차주택의 소재지를 관할하는 지방법원ㆍ지방법원지원 또는 시ㆍ군 법원에 임차권등기명령을 신청할 수 있다. ② 임차권등기명령의 신청서에는 다음 각 호의 사항을 적어야 하며, 신청의 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다. 1. 신청의 취지 및 이유 2. 임대차의 목적인 주택(임대차의 목적이 주택의 일부분인 경우에는 해당 부분의 도면을 첨부한다) 3. 임차권등기의 원인이 된 사실(임차인이 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력을 취득하였거나 제3조의2제2항에 따른 우선변제권을 취득한 경우에는 그 사실) 4. 그 밖에 대법원규칙으로 정하는 사항

원문 HL-ART-3_3-1-2 · SHA-256 afdf06f23dce7337665505404ef868a86b1ea28595f2a40ba1211c9fe2058bc1

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1, RULE-HL-3_2-2
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 (보증금 미반환 (depositUnreturned) 그리고 임차권등기명령 신청 이유 및 원인 사실 소명 (causePrimaFacieShown · 증명도 primaFacie · 부담 tenant · 역할 constitutive))))
- 예외 없음
- 도출 지위 권능 · tenant → court · 작위 initiate_leasehold_registration_proceeding
- 대조용 대립 지위 · 지위 면책 · court → tenant · 작위 initiate_leasehold_registration_proceeding
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 renewed_lease_terminated(tenant, landlord, house) · 도출 후보 RULE-HL-6_2-1, RULE-HL-6_3-4-DERIVED · 외부 전제 불허
- 공통 원문 사유 제3조의3 제1항(임차인의 신청권)과 제2항(신청 이유·원인사실 소명 요건)은 단일 절차적 신청 권능의 불가분 요건
- 대조 항목 ‘신청’ → `/effect/action` = `initiate_leasehold_registration_proceeding` · 검토 대기

## RULE-HL-3_3-1-ORDER · 제3조의3 제1항·제2항 — 관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항)

> ① 임대차가 끝난 후 보증금이 반환되지 아니한 경우 임차인은 임차주택의 소재지를 관할하는 지방법원ㆍ지방법원지원 또는 시ㆍ군 법원에 임차권등기명령을 신청할 수 있다. ② 임차권등기명령의 신청서에는 다음 각 호의 사항을 적어야 하며, 신청의 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다. 1. 신청의 취지 및 이유 2. 임대차의 목적인 주택(임대차의 목적이 주택의 일부분인 경우에는 해당 부분의 도면을 첨부한다) 3. 임차권등기의 원인이 된 사실(임차인이 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력을 취득하였거나 제3조의2제2항에 따른 우선변제권을 취득한 경우에는 그 사실) 4. 그 밖에 대법원규칙으로 정하는 사항

원문 HL-ART-3_3-1-2 · SHA-256 afdf06f23dce7337665505404ef868a86b1ea28595f2a40ba1211c9fe2058bc1

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3_3-1-APPLY
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(leaseEnded, depositUnreturned, terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 (보증금 미반환 (depositUnreturned) 그리고 임차인의 임차권등기명령 신청 접수 (leaseholdRegApplicationFiled)))], 그 밖에는 [임차인의 임차권등기명령 신청 접수 (leaseholdRegApplicationFiled)] 그리고 임차권등기명령 신청 이유 및 원인 사실 소명 (causePrimaFacieShown · 증명도 primaFacie · 부담 tenant · 역할 constitutive)))
- 예외 없음
- 도출 지위 권능 · court → landlord · 작위 issue_leasehold_registration_order
- 대조용 대립 지위 · 지위 면책 · landlord → court · 작위 issue_leasehold_registration_order
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 renewed_lease_terminated(tenant, landlord, house) · 도출 후보 RULE-HL-6_2-1, RULE-HL-6_3-4-DERIVED · 외부 전제 불허
- 공통 원문 사유 제3조의3 제1·2항에 따른 임차인의 적법한 신청과 소명 확인 시 관할 법원이 가지는 재판·발령 권한을 임차인의 신청권과 분리 모델링
- 해석 선택 [modelingAssumption] 소명하여야 한다 → 종료·미반환·해지 통지 도달일 자료가 모두 생략된 경우 접수 및 소명 판단 사용 (명시된 요건 사실과 요약 입력의 충돌 방지)
- 대조 항목 ‘소명’ → `/effect/action` = `issue_leasehold_registration_order` · 검토 대기

## RULE-HL-3_3-5-ACQUIRE · 제3조의3 제5항 — 임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문)

> 임차인은 임차권등기명령의 집행에 따른 임차권등기를 마치면 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력과 제3조의2제2항에 따른 우선변제권을 취득한다. 다만, 임차인이 임차권등기 이전에 이미 대항력이나 우선변제권을 취득한 경우에는 그 대항력이나 우선변제권은 그대로 유지되며, 임차권등기 이후에는 제3조제1항ㆍ제2항 또는 제3항의 대항요건을 상실하더라도 이미 취득한 대항력이나 우선변제권을 상실하지 아니한다.

원문 HL-ART-3_3-5 · SHA-256 e2cb841ca46687d363ba9aebccd3c9a6bc565d8399ab1afe1d634cd96e2fbe10

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3_3-1-ORDER, RULE-HL-3-1, RULE-HL-3_2-2
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (심사 대상 주택 또는 해당 부분에 임차권등기명령에 따른 등기 완료 (leaseholdRegistrationCompleted) 그리고 (그 등기가 심사 대상 임차인과 해당 임대차에 관한 것임 (registrationNamesTenant) 그리고 부정(등기 이전 해당 임차인의 대항력·우선변제권 기취득 여부 (isPriorRegisteredTenant)))))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 도출 지위 면책 · tenant → thirdParty · 작위 acquire_opposing_and_priority_via_registration
- 도출 제도적 사실 opposing_power(tenant, house)
- 도출 제도적 사실 priority_repayment_qualification(tenant, house)
- 대조용 대립 지위 · 지위 권능 · thirdParty → tenant · 작위 acquire_opposing_and_priority_via_registration
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 임차권등기를 마치면 → 해당 임대차의 등기 명의인을 확인하고 같은 등기에 대한 후속 임차인은 제외 (전 임차인에 관한 등기가 후속 임차인에게 대항력이나 우선변제권을 부여하지 않도록 구분)
- 해석 선택 [modelingAssumption] 이미 대항력이나 우선변제권을 취득한 경우 → 양쪽 모두 기취득하거나 어느 쪽도 취득하지 않은 경우만 함께 심사 (하나만 취득한 경우는 묶음 판단을 입력하지 않고 각 권리의 취득 시점을 별도 검토)
- 대조 항목 ‘임차권등기를 마치면’ → `/effect/action` = `acquire_opposing_and_priority_via_registration` · 검토 대기
- 대조 항목 ‘임차권등기를 마치면’ → `/pre/args/1/args/1/args/0/args/0` = `registrationNamesTenant` · 검토 대기
- 대조 항목 ‘대항력과’ → `/conclusions/1/args/0` = `opposing_power` · 검토 대기

## RULE-HL-3_3-5-PRESERVE · 제3조의3 제5항 — 임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서)

> 임차인은 임차권등기명령의 집행에 따른 임차권등기를 마치면 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력과 제3조의2제2항에 따른 우선변제권을 취득한다. 다만, 임차인이 임차권등기 이전에 이미 대항력이나 우선변제권을 취득한 경우에는 그 대항력이나 우선변제권은 그대로 유지되며, 임차권등기 이후에는 제3조제1항ㆍ제2항 또는 제3항의 대항요건을 상실하더라도 이미 취득한 대항력이나 우선변제권을 상실하지 아니한다.

원문 HL-ART-3_3-5 · SHA-256 e2cb841ca46687d363ba9aebccd3c9a6bc565d8399ab1afe1d634cd96e2fbe10

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3_3-1-ORDER, RULE-HL-3-1, RULE-HL-3_2-2
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (심사 대상 주택 또는 해당 부분에 임차권등기명령에 따른 등기 완료 (leaseholdRegistrationCompleted) 그리고 (그 등기가 심사 대상 임차인과 해당 임대차에 관한 것임 (registrationNamesTenant) 그리고 등기 이전 해당 임차인의 대항력·우선변제권 기취득 여부 (isPriorRegisteredTenant))))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 도출 지위 면책 · tenant → thirdParty · 작위 preserve_opposing_and_priority_after_move_out
- 도출 제도적 사실 opposing_power(tenant, house)
- 도출 제도적 사실 priority_repayment_qualification(tenant, house)
- 대조용 대립 지위 · 지위 권능 · thirdParty → tenant · 작위 preserve_opposing_and_priority_after_move_out
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 임차권등기를 마치면 → 해당 임대차의 등기 명의인을 확인하고 같은 등기에 대한 후속 임차인은 제외 (전 임차인에 관한 등기가 후속 임차인에게 대항력이나 우선변제권을 부여하지 않도록 구분)
- 해석 선택 [modelingAssumption] 이미 대항력이나 우선변제권을 취득한 경우 → 양쪽 모두 기취득하거나 어느 쪽도 취득하지 않은 경우만 함께 심사 (하나만 취득한 경우는 묶음 판단을 입력하지 않고 각 권리의 취득 시점을 별도 검토)
- 대조 항목 ‘대항력’ → `/effect/action` = `preserve_opposing_and_priority_after_move_out` · 검토 대기
- 대조 항목 ‘임차권등기를 마치면’ → `/pre/args/1/args/1/args/0/args/0` = `registrationNamesTenant` · 검토 대기

## RULE-HL-3_3-6 · 제3조의3 제6항 — 임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)

> 임차권등기명령의 집행에 따른 임차권등기가 끝난 주택을 그 이후에 임차한 임차인은 제8조에 따른 우선변제를 받을 권리가 없다.

원문 HL-ART-3_3-6 · SHA-256 18205f176028a73aeab858879f6f88e86a3dc4f01b90eb3699a8b634421fa89c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 auctionCourt
- 참조 RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE, RULE-HL-8-1
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (심사 대상 주택 또는 해당 부분에 임차권등기명령에 따른 등기 완료 (leaseholdRegistrationCompleted) 그리고 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)))
- 예외 없음
- 도출 지위 무권리 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 대조용 표준 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_deposit_repayment
- 대조용 대립 지위 · 지위 청구권 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 충돌 후보 RULE-HL-8-1
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 반박 대상 /rebuts/0 (부정) · 제도적 사실 super_priority_eligible(tenant, house) · 도출 후보 RULE-HL-8-1, RULE-HL-DEC-10-11-2023, RULE-HL-DEC-10-11-2021 · 외부 전제 불허
- 반박 제도적 사실 super_priority_eligible(tenant, house)
- 적용 배제 RULE-HL-8-1 · lexSpecialis
- 대조 항목 ‘권리가 없다’ → `/effect/kind` = `noRight` · 검토 대기
- 대조 항목 ‘그 이후에’ → `/pre/args/1/args/1/args/0` = `subsequentToLeaseholdRegOrder` · 검토 대기

## RULE-HL-4-1 · 제4조 제1항 — 최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항)

> 기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다. 다만, 임차인은 2년 미만으로 정한 기간이 유효함을 주장할 수 있다.

원문 HL-ART-4-1 · SHA-256 03393d7c2aa22bfc915630099e4dd3ec04392e5166f1345c65fe7615b04710a7

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 보호 대상 tenant
- 참조 RULE-CIVIL-618
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (contractTermMonths 부재 확인 또는 contractTermMonths(months) < 24(months)))
- 예외 (부정(contractTermMonths 부재 확인) 그리고 임차인이 2년 미만 기간의 유효함을 주장 (tenantClaimsShorterTermValid))
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 minimum_two_year_lease_term
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 minimum_two_year_lease_term
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다
- 해석 선택 [modelingAssumption] 기간을 정하지 아니하거나 → 명시적 null (미입력과 기간 미정을 구별)
- 대조 항목 ‘기간을 정하지 아니하거나’ → `/pre/args/1/args/0/op` = `absent` · 검토 대기

## RULE-HL-4-2 · 제4조 제2항 — 임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항)

> 임대차기간이 끝난 경우에도 임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다.

원문 HL-ART-4-2 · SHA-256 5a6891f404e12c7440e80b636bc4d013c82b06db805f9ce9cf13a63588b96443

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 보증금 미반환 (depositUnreturned)))
- 예외 없음
- 도출 지위 면책 · tenant → landlord · 작위 statutory_lease_continuation_until_deposit_return
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 statutory_lease_continuation_until_deposit_return
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 renewed_lease_terminated(tenant, landlord, house) · 도출 후보 RULE-HL-6_2-1, RULE-HL-6_3-4-DERIVED · 외부 전제 불허
- 간주 임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다
- 대조 항목 ‘보증금을 반환받을 때까지’ → `/effect/action` = `statutory_lease_continuation_until_deposit_return` · 검토 대기

## RULE-HL-ADD-17363-2 · 부칙 <법률 제17363호, 2020. 6. 9.> 제2조 (계약 갱신에 관한 적용례) — 계약 체결·갱신 시점에 따른 두 달 전 통지기한 적용

> 제6조제1항의 개정규정은 이 법 시행 후 최초로 체결되거나 갱신된 임대차부터 적용한다.

원문 HL-ADD-17363-2 · SHA-256 56e8c0e14f98974684b06b4caf61bce6c815aae491320b530866c7585f03ca70

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 적용 기준 asOf · 2020-12-10부터 (종료일 미정)
- 요건 (2020-12-10 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일)
- 예외 없음
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 제도적 사실 revised_lease_notice_period(tenant, landlord, house)
- 해석 선택 [modelingAssumption] 최초로 체결되거나 갱신된 임대차 → 만료를 앞둔 이번 계약의 체결일 또는 직전 갱신일을 적용례의 기준일로 확인함 (통지일이나 조회일만으로 시행 전 계약의 기간을 바꾸지 않음)
- 대조 항목 ‘최초로 체결되거나 갱신된 임대차’ → `/conclusions/0/args/0` = `revised_lease_notice_period` · 검토 대기

## RULE-HL-ADD-17470-2-1 · 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제1항 — 시행 당시 존속하던 임대차에 대한 갱신요구 및 차임 규정의 적용

> ① 제6조의3 및 제7조의 개정규정은 이 법 시행 당시 존속 중인 임대차에 대하여도 적용한다.

원문 HL-ADD-17470-2-1 · SHA-256 8dafb52624048d2b2b2120f7d64bc0175eebb0740a73f3c013f9f228f6830da8

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-ADD-17470-2-2
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (부정(2020-07-31 ≤ leaseAgreementOrRenewalDate) 그리고 (주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ leaseExpiryDate 그리고 주 분기 선택 조건 [관찰(leaseContinuingAt17470) 중 하나라도 기록에 있음]에 해당하면 [시행 당시 이 임대차가 존속 중이었음 (leaseContinuingAt17470)], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [시행 당시 이 임대차가 존속 중이었음 (leaseContinuingAt17470)] 그리고 부정(제도적 사실 prior_lease_excluded_by_17470(tenant, landlord, house))))
- 예외 없음
- 도출 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)
- 판단 참조 /pre/args/1/args/1/args/0 (부정) · 제도적 사실 prior_lease_excluded_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 존속 중인 임대차 → 실제 존속 자료가 없을 때만 예정 만료일까지 존속을 가정하며 종전 계약에는 제2항도 확인함 (시행일에 계약이 존속하더라도 시행 전 요구를 신설 권능의 행사로 소급하지 않음)
- 대조 항목 ‘존속 중인 임대차’ → `/conclusions/0/args/0` = `prior_lease_covered_by_17470` · 검토 대기

## RULE-HL-ADD-17470-2-2 · 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제2항 — 시행 전 갱신거절과 제3자 계약의 적용 제외

> ② 제1항에도 불구하고 이 법 시행 전에 임대인이 갱신을 거절하고 제3자와 임대차계약을 체결한 경우에는 이를 적용하지 아니한다.

원문 HL-ADD-17470-2-2 · SHA-256 a7d881317b3bb9e9e2a6a572bf0b2f777e28009c60de8f7c792ff5a84e82e3ac

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 landlord
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (시행 전에 임대인이 해당 임대차의 갱신을 거절함 (landlordRefusedBefore17470) 그리고 시행 전에 같은 임대인이 해당 주택에 관하여 제3자와 임대차계약을 체결함 (thirdPartyLeaseBefore17470))
- 예외 없음
- 도출 제도적 사실 prior_lease_excluded_by_17470(tenant, landlord, house)
- 해석 선택 [modelingAssumption] 시행 전에 → 두 사건이 각각 2020년 7월 31일 전에 있었는지 확인함 (거절 또는 제3자와의 계약 중 하나만으로는 적용을 배제하지 않음)
- 대조 항목 ‘제3자와 임대차계약을 체결한 경우’ → `/conclusions/0/args/0` = `prior_lease_excluded_by_17470` · 검토 대기

## RULE-HL-6-1-PRIOR · 제6조 제1항·제3항 (종전 규정) — 종전 계약의 한 달 전 기한에 따른 묵시적 갱신

> ① 임대인이 임대차기간이 끝나기 6개월 전부터 1개월 전까지의 기간에 임차인에게 갱신거절(更新拒絶)의 통지를 하지 아니하거나 계약조건을 변경하지 아니하면 갱신하지 아니한다는 뜻의 통지를 하지 아니한 경우에는 그 기간이 끝난 때에 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다. 임차인이 임대차기간이 끝나기 1개월 전까지 통지하지 아니한 경우에도 또한 같다. ③ 2기(期)의 차임액(借賃額)에 달하도록 연체하거나 그 밖에 임차인으로서의 의무를 현저히 위반한 임차인에 대하여는 제1항을 적용하지 아니한다.

원문 HL-ART-6-1-3-PRIOR · SHA-256 ff308887a7fa7cc0b69441576ba44c715e616dbf8e5d1c3dd555b4e9b30d4bad

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1, RULE-HL-ADD-17363-2
- 적용 기준 leaseAgreementOrRenewalDate · 2018-10-16부터 2020-12-10까지 (종료일 제외)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(기준일(평가일)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함) 그리고 (부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month))))], 그 밖에는 [(부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month)))])
- 예외 (rentPeriodsInArrearsAtExpiry(scalar) ≥ 2(scalar) 또는 (미결 판단 임차인의 의무 위반으로 주장된 행위 또는 부작위가 있었음 (HL-SLOT-6-3-MATERIAL-BREACH-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 경위가 임차인으로서의 의무를 현저히 위반한 경우인가 (HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT · 근거와 이유 필요)))
- 도출 제도적 사실 implied_lease_renewal(tenant, landlord, house)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다
- 공통 원문 사유 제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외
- 해석 선택 [modelingAssumption] 1개월 전까지 → 시행 전 체결·갱신된 계약은 시행 후에도 종전 통지 기간을 적용함 (두 달 전 기준의 통지 유무로 한 달 전 기준의 통지 유무를 대체하지 않음)
- 대조 항목 ‘다시 임대차한 것으로 본다’ → `/conclusions/0/args/0` = `implied_lease_renewal` · 검토 대기

## RULE-HL-6-1-PRIOR-EXPIRY · 제6조 제1항·제3항 (종전 규정) — 체결·갱신일 미상인 시행 전 만료 계약의 묵시적 갱신

> ① 임대인이 임대차기간이 끝나기 6개월 전부터 1개월 전까지의 기간에 임차인에게 갱신거절(更新拒絶)의 통지를 하지 아니하거나 계약조건을 변경하지 아니하면 갱신하지 아니한다는 뜻의 통지를 하지 아니한 경우에는 그 기간이 끝난 때에 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다. 임차인이 임대차기간이 끝나기 1개월 전까지 통지하지 아니한 경우에도 또한 같다. ③ 2기(期)의 차임액(借賃額)에 달하도록 연체하거나 그 밖에 임차인으로서의 의무를 현저히 위반한 임차인에 대하여는 제1항을 적용하지 아니한다.

원문 HL-ART-6-1-3-PRIOR · SHA-256 ff308887a7fa7cc0b69441576ba44c715e616dbf8e5d1c3dd555b4e9b30d4bad

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1, RULE-HL-ADD-17363-2
- 적용 기준 leaseExpiryDate · 2018-10-16부터 2020-12-10까지 (종료일 제외)
- 요건 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [1(scalar) = 0(scalar)], 그 밖에는 [(2020-12-10 ≤ 평가일 그리고 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(기준일(평가일)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함) 그리고 (부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month))))], 그 밖에는 [(부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month)))]))]
- 예외 (rentPeriodsInArrearsAtExpiry(scalar) ≥ 2(scalar) 또는 (미결 판단 임차인의 의무 위반으로 주장된 행위 또는 부작위가 있었음 (HL-SLOT-6-3-MATERIAL-BREACH-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 경위가 임차인으로서의 의무를 현저히 위반한 경우인가 (HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT · 근거와 이유 필요)))
- 도출 제도적 사실 implied_lease_renewal(tenant, landlord, house)
- 판단 참조 /pre/args/2/args/1/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다
- 공통 원문 사유 제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외
- 해석 선택 [modelingAssumption] 1개월 전까지 → 체결·갱신일이 없고 시행 전 만료가 확인되면 나중에 조회해도 종전 통지 기한으로 심사함 (만료된 임대차가 만료 후에 처음 체결되거나 갱신되었다고 볼 수 없음)
- 대조 항목 ‘1개월 전까지’ → `/anchor` = `leaseExpiryDate` · 검토 대기
- 대조 항목 ‘다시 임대차한 것으로 본다’ → `/conclusions/0/args/0` = `implied_lease_renewal` · 검토 대기

## RULE-HL-6-1 · 제6조 제1항·제3항 — 묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항)

> ① 임대인이 임대차기간이 끝나기 6개월 전부터 2개월 전까지의 기간에 임차인에게 갱신거절의 통지를 하지 아니하거나 계약조건을 변경하지 아니하면 갱신하지 아니한다는 뜻의 통지를 하지 아니한 경우에는 그 기간이 끝난 때에 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다. 임차인이 임대차기간이 끝나기 2개월 전까지 통지하지 아니한 경우에도 또한 같다. ③ 2기의 차임액에 달하도록 연체하거나 그 밖에 임차인으로서의 의무를 현저히 위반한 임차인에 대하여는 제1항을 적용하지 아니한다.

원문 HL-ART-6-1-3 · SHA-256 1af50e519863c9ddcb3edaa16065aa49bfdf8560ab20a0bd43f45b35bf612dbf

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1
- 적용 기준 leaseAgreementOrRenewalDate · 2020-12-10부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(기준일(평가일)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함) 그리고 (2020-12-10 ≤ leaseExpiryDate 그리고 (부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~2개월 전 거절·변경 통지 (landlordNotifiedIn6To2Months)]) 그리고 부정(임차인 만료 2개월 전 통지 (tenantNotifiedBefore2Months)))))], 그 밖에는 [(부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~2개월 전 거절·변경 통지 (landlordNotifiedIn6To2Months)]) 그리고 부정(임차인 만료 2개월 전 통지 (tenantNotifiedBefore2Months)))])
- 예외 (rentPeriodsInArrearsAtExpiry(scalar) ≥ 2(scalar) 또는 (미결 판단 임차인의 의무 위반으로 주장된 행위 또는 부작위가 있었음 (HL-SLOT-6-3-MATERIAL-BREACH-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 경위가 임차인으로서의 의무를 현저히 위반한 경우인가 (HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT · 근거와 이유 필요)))
- 도출 제도적 사실 implied_lease_renewal(tenant, landlord, house)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다
- 공통 원문 사유 제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외
- 해석 선택 [modelingAssumption] 2기의 차임액에 달하도록 연체 → 만료 당시 미납액이 약정상 두 지급기의 차임액에 도달했는지 비교 (달력상의 연체 기간 및 이미 해소된 연체 이력과 구별)
- 해석 선택 [modelingAssumption] 그 기간이 끝난 때 → 만료일이 있으면 다음 날부터, 없으면 통지기간 경과를 전제로 한 요약 입력 사용 (만료 전 의제와 시행 전에 이미 만료된 임대차에 대한 두 달 기한의 적용을 방지)
- 대조 항목 ‘다시 임대차한 것으로 본다’ → `/conclusions/0/args/0` = `implied_lease_renewal` · 검토 대기
- 대조 항목 ‘그 기간이 끝난 때’ → `/pre/args/1/args/1/args/0/args/0/nextDay/keys/0` = `leaseExpiryDate` · 검토 대기
- 대조 항목 ‘2기의 차임액에 달하도록 연체’ → `/exc/args/0/args/1/args/0` = `rentPeriodsInArrearsAtExpiry` · 검토 대기

## RULE-HL-6-2 · 제6조 제2항 — 묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항)

> 제1항의 경우 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6-2 · SHA-256 415aae597a1feef45cd367ebdf94d3f9b3f85da934a0ef37b1ce6c9682364df0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6-1
- 적용 기준 asOf · 2018-10-16부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, landlordNotifiedIn6To1Months, tenantNotifiedBefore1Month, HL-SLOT-6-3-MATERIAL-BREACH-FACTS, landlordNoticeDate, landlordNotifiedIn6To2Months, tenantNotifiedBefore2Months, rentPeriodsInArrearsAtExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 implied_lease_renewal(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 implied_lease_renewal(tenant, landlord, house)], 그 밖에는 [(제도적 사실 implied_lease_renewal(tenant, landlord, house) 또는 제6조 제1항에 따른 묵시적 갱신 성립 (renewedByImpliedRenewal))])
- 예외 없음
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 implied_renewal_two_year_term
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 implied_renewal_two_year_term
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/2/args/0 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 간주 제1항의 경우 임대차의 존속기간은 2년으로 본다
- 대조 항목 ‘존속기간은 2년’ → `/temporal/duration/months` = `24` · 검토 대기

## RULE-HL-6_2-1 · 제6조의2 제1항·제2항 — 묵시적 갱신 후 해지 효력 발생

> ① 제6조제1항에 따라 계약이 갱신된 경우 같은 조 제2항에도 불구하고 임차인은 언제든지 임대인에게 계약해지를 통지할 수 있다. ② 제1항에 따른 해지는 임대인이 그 통지를 받은 날부터 3개월이 지나면 그 효력이 발생한다.

원문 HL-ART-6_2-1-2 · SHA-256 8396a752d4d5d159db97c08f27de0d70e434c1c94020b1e012979974ceef14f1

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6-1, RULE-HL-6-2, RULE-HL-6_2-NOTICE
- 적용 기준 terminationNoticeReceiptDate · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(RULE-HL-6_2-NOTICE의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination) 그리고 기준일(terminationNoticeReceiptDate)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함))], 그 밖에는 [RULE-HL-6_2-NOTICE의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination)] [renewal] 그리고 (임차인의 계약해지 통지 임대인 도달 (tenantSentTerminationNotice) 그리고 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)))
- 예외 없음
- 상태 전이 RULE-HL-6_2-NOTICE의 권능으로 tenant → landlord · 대상 house · 관할 KR · 행위 notify_lease_termination (tenantSentTerminationNotice) · terminationNoticeReceiptDate부터 3개월 · 관찰 leaseEnded · 적법성 미지정
- 도출 제도적 사실 renewed_lease_terminated(tenant, landlord, house)
- 지지 경로 참조 /pre/args/0/args/1/args/1/args/0 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_2-NOTICE · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/1/args/2 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_2-NOTICE · 외부 전제 불허
- 공통 원문 사유 제6조의2 제1항(묵시적 갱신 임차인의 계약해지 통지권)과 제2항(도달 후 3개월 경과 효력 발생)은 단일 해지 형성권의 행사와 시간적 효력 발생 시점
- 적용 배제 RULE-HL-6-2 · notwithstandingClause
- 해석 선택 [modelingAssumption] 통지를 받은 날부터 → 해지 효력 규칙은 도달일에 시행 중인 조문을 적용 (도달 후 시행된 권능을 앞선 통지에 소급 적용하지 않음)
- 해석 선택 [modelingAssumption] 해지 → 당사자와 목적 주택이 같은 임대차의 종료 근거로만 사용 (같은 사건의 종료 요건을 연결하고 별도 원인으로 끝난 경우도 보존)
- 해석 선택 [modelingAssumption] 계약이 갱신된 경우 → 묵시적 갱신의 만료일이 주어지면 도달일에 갱신이 이미 성립해야 함 (통지 권능과 행사 결과의 시점 구별)
- 해석 선택 [modelingAssumption] 통지를 받은 날부터 3개월이 지나면 → 민법 제157조(초일 불산입)·제160조(역법 월 계산) 적용, 제161조 공휴일 연장 미적용 (90일 근사 대신 민법 일반 기간 계산 규정을 적용한 기저 형식화 선택)
- 대조 항목 ‘통지를 받은 날부터 3개월이 지나면’ → `/transition/afterMonths` = `3` · 검토 대기
- 대조 항목 ‘계약이 갱신된 경우’ → `/pre/args/0/args/1/args/1/args/1/args/0/nextDay/byEvent` = `terminationNoticeReceiptDate` · 검토 대기
- 대조 항목 ‘3개월’ → `/pre/args/1/args/1/args/0/elapsed/months` = `3` · 검토 대기
- 대조 항목 ‘그 효력이 발생한다’ → `/conclusions/0/args/0` = `renewed_lease_terminated` · 검토 대기

## RULE-HL-6_2-NOTICE · 제6조의2 제1항·제2항 — 묵시적 갱신 임차인의 계약해지 통지 권능

> ① 제6조제1항에 따라 계약이 갱신된 경우 같은 조 제2항에도 불구하고 임차인은 언제든지 임대인에게 계약해지를 통지할 수 있다. ② 제1항에 따른 해지는 임대인이 그 통지를 받은 날부터 3개월이 지나면 그 효력이 발생한다.

원문 HL-ART-6_2-1-2 · SHA-256 8396a752d4d5d159db97c08f27de0d70e434c1c94020b1e012979974ceef14f1

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, landlordNotifiedIn6To1Months, tenantNotifiedBefore1Month, HL-SLOT-6-3-MATERIAL-BREACH-FACTS, landlordNoticeDate, landlordNotifiedIn6To2Months, tenantNotifiedBefore2Months, rentPeriodsInArrearsAtExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 implied_lease_renewal(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 implied_lease_renewal(tenant, landlord, house)], 그 밖에는 [(제도적 사실 implied_lease_renewal(tenant, landlord, house) 또는 제6조 제1항에 따른 묵시적 갱신 성립 (renewedByImpliedRenewal))])
- 예외 없음
- 도출 지위 권능 · tenant → landlord · 작위 notify_lease_termination
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 notify_lease_termination
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/2/args/0 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 공통 원문 사유 공통 원문 중 제1항 통지 권능. 효력 발생은 별도 요건
- 대조 항목 ‘언제든지’ → `/effect/action` = `notify_lease_termination` · 검토 대기

## RULE-HL-6_3-1-POWER · 제6조의3 제1항·제2항 — 해당 시점에 행사 가능한 1회 계약갱신요구권

> ① 제6조에도 불구하고 임대인은 임차인이 제6조제1항 전단의 기간 이내에 계약갱신을 요구할 경우 정당한 사유 없이 거절하지 못한다. 다만, 다음 각 호의 어느 하나에 해당하는 경우에는 그러하지 아니하다. 1. 임차인이 2기의 차임액에 해당하는 금액에 이르도록 차임을 연체한 사실이 있는 경우 2. 임차인이 거짓이나 그 밖의 부정한 방법으로 임차한 경우 3. 서로 합의하여 임대인이 임차인에게 상당한 보상을 제공한 경우 4. 임차인이 임대인의 동의 없이 목적 주택의 전부 또는 일부를 전대한 경우 5. 임차인이 임차한 주택의 전부 또는 일부를 고의나 중대한 과실로 파손한 경우 6. 임차한 주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못할 경우 7. 임대인이 다음 각 목의 어느 하나에 해당하는 사유로 목적 주택의 전부 또는 대부분을 철거하거나 재건축하기 위하여 목적 주택의 점유를 회복할 필요가 있는 경우 가. 임대차계약 체결 당시 공사시기 및 소요기간 등을 포함한 철거 또는 재건축 계획을 임차인에게 구체적으로 고지하고 그 계획에 따르는 경우 나. 건물이 노후ㆍ훼손 또는 일부 멸실되는 등 안전사고의 우려가 있는 경우 다. 다른 법령에 따라 철거 또는 재건축이 이루어지는 경우 8. 임대인(임대인의 직계존속ㆍ직계비속을 포함한다)이 목적 주택에 실제 거주하려는 경우 9. 그 밖에 임차인이 임차인으로서의 의무를 현저히 위반하거나 임대차를 계속하기 어려운 중대한 사유가 있는 경우 ② 임차인은 제1항에 따른 계약갱신요구권을 1회에 한하여 행사할 수 있다. 이 경우 갱신되는 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6_3-1-2 · SHA-256 de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-6-1, RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-7-1, RULE-HL-ADD-17470-2-1, RULE-HL-ADD-17363-2
- 적용 기준 renewalDemandDate · 2020-07-31부터 (종료일 미정)
- 요건 ((((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))) 그리고 (renewalUsedCount(scalar) < 1(scalar) 그리고 1(scalar) = 1(scalar)))
- 예외 (maxRentPeriodsInArrearsByDemand(scalar) ≥ 2(scalar) 또는 ((미결 판단 임차인이 해당 진술이나 행동을 통해 실제로 이 주택을 임차함 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 방법이 거짓이나 그 밖의 부정한 방법에 해당하는가 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 서로 합의하여 임대인이 임차인에게 실제 보상을 제공함 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 보상이 상당한가 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인이 제삼자에게 주택의 전부 또는 일부를 사용하게 한 경위와 동의에 관한 주장 사실이 있음 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 사용관계가 임대인의 동의 없는 전대에 해당하는가 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인의 행동이나 부작위로 주택의 전부 또는 일부가 파손됨 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 파손이 임차인의 고의 또는 중대한 과실로 인한 것인가 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 주택의 전부 또는 일부가 멸실됨 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 멸실로 임대차의 목적을 달성할 수 없는가 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 철거·재건축의 대상 범위와 사유를 뒷받침한다고 주장한 구체적 사정이 있음 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 제7호 각 목 중 하나에 해당하여 전부 또는 대부분의 철거·재건축을 위한 점유 회복이 필요한가 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우 (HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE · highProbability · 부담 landlord) 또는 (미결 판단 임차인의 행동이나 임대차 계속에 관해 주장된 사정이 있었음 (HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유에 해당하는가 (HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT · 근거와 이유 필요))))))))))
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 지위 권능 · tenant → landlord · 작위 demand_lease_renewal (maxUses=1)
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 demand_lease_renewal (maxUses=1)
- 판단 참조 /pre/args/0/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 공통 원문 사유 제1항의 시기와 거절 사유 및 제2항의 행사 횟수에 따른 갱신요구권. 행사 사실과 구별
- 해석 선택 [modelingAssumption] 제6조제1항 전단의 기간 → 요구 도달일에 시행 중인 규정과 대상 계약의 체결·갱신일을 기준으로 한 달 또는 두 달 전까지로 판단함 (신설 전 요구는 제외함. 개월 수만 주어지면 조회일 기준의 요약 자료로 봄)
- 해석 선택 [modelingAssumption] 차임을 연체한 사실이 있는 경우 → 갱신요구일까지 연체액이 약정상 두 지급기의 차임액에 도달한 적이 있는지 비교 (각 시점의 차임액을 기준으로 하며 완납 후에도 과거 도달 사실은 별도 확인)
- 해석 선택 [openForPlane2] 다음 각 호의 어느 하나 → 제2호부터 제9호까지 호별 요건 전체의 평가를 임대인 측 슬롯으로 구분 (단순 합의나 파손·멸실·철거 계획만으로 각 호 요건을 충족시키지 않음)
- 대조 항목 ‘1회’ → `/effect/qualifiers/0/1` = `1` · 검토 대기

## RULE-HL-6_3-1 · 제6조의3 제1항·제2항 — 적법한 계약갱신요구의 도달과 임대인의 거절 금지

> ① 제6조에도 불구하고 임대인은 임차인이 제6조제1항 전단의 기간 이내에 계약갱신을 요구할 경우 정당한 사유 없이 거절하지 못한다. 다만, 다음 각 호의 어느 하나에 해당하는 경우에는 그러하지 아니하다. 1. 임차인이 2기의 차임액에 해당하는 금액에 이르도록 차임을 연체한 사실이 있는 경우 2. 임차인이 거짓이나 그 밖의 부정한 방법으로 임차한 경우 3. 서로 합의하여 임대인이 임차인에게 상당한 보상을 제공한 경우 4. 임차인이 임대인의 동의 없이 목적 주택의 전부 또는 일부를 전대한 경우 5. 임차인이 임차한 주택의 전부 또는 일부를 고의나 중대한 과실로 파손한 경우 6. 임차한 주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못할 경우 7. 임대인이 다음 각 목의 어느 하나에 해당하는 사유로 목적 주택의 전부 또는 대부분을 철거하거나 재건축하기 위하여 목적 주택의 점유를 회복할 필요가 있는 경우 가. 임대차계약 체결 당시 공사시기 및 소요기간 등을 포함한 철거 또는 재건축 계획을 임차인에게 구체적으로 고지하고 그 계획에 따르는 경우 나. 건물이 노후ㆍ훼손 또는 일부 멸실되는 등 안전사고의 우려가 있는 경우 다. 다른 법령에 따라 철거 또는 재건축이 이루어지는 경우 8. 임대인(임대인의 직계존속ㆍ직계비속을 포함한다)이 목적 주택에 실제 거주하려는 경우 9. 그 밖에 임차인이 임차인으로서의 의무를 현저히 위반하거나 임대차를 계속하기 어려운 중대한 사유가 있는 경우 ② 임차인은 제1항에 따른 계약갱신요구권을 1회에 한하여 행사할 수 있다. 이 경우 갱신되는 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6_3-1-2 · SHA-256 de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-6-1, RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-7-1, RULE-HL-ADD-17470-2-1, RULE-HL-ADD-17363-2
- 적용 기준 renewalDemandDate · 2020-07-31부터 (종료일 미정)
- 요건 ((((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))) 그리고 (renewalUsedCount(scalar) < 1(scalar) 그리고 임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)))
- 예외 (maxRentPeriodsInArrearsByDemand(scalar) ≥ 2(scalar) 또는 ((미결 판단 임차인이 해당 진술이나 행동을 통해 실제로 이 주택을 임차함 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 방법이 거짓이나 그 밖의 부정한 방법에 해당하는가 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 서로 합의하여 임대인이 임차인에게 실제 보상을 제공함 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 보상이 상당한가 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인이 제삼자에게 주택의 전부 또는 일부를 사용하게 한 경위와 동의에 관한 주장 사실이 있음 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 사용관계가 임대인의 동의 없는 전대에 해당하는가 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인의 행동이나 부작위로 주택의 전부 또는 일부가 파손됨 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 파손이 임차인의 고의 또는 중대한 과실로 인한 것인가 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 주택의 전부 또는 일부가 멸실됨 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 멸실로 임대차의 목적을 달성할 수 없는가 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 철거·재건축의 대상 범위와 사유를 뒷받침한다고 주장한 구체적 사정이 있음 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 제7호 각 목 중 하나에 해당하여 전부 또는 대부분의 철거·재건축을 위한 점유 회복이 필요한가 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우 (HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE · highProbability · 부담 landlord) 또는 (미결 판단 임차인의 행동이나 임대차 계속에 관해 주장된 사정이 있었음 (HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유에 해당하는가 (HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT · 근거와 이유 필요))))))))))
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 지위 의무 · landlord → tenant · 부작위 refuse_lease_renewal
- 도출 제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house)
- 대조용 표준 지위 · 지위 청구권 · tenant → landlord · 부작위 refuse_lease_renewal
- 대조용 대립 지위 · 지위 자유 · landlord → tenant · 작위 refuse_lease_renewal
- 판단 참조 /pre/args/0/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 공통 원문 사유 제6조의3 제1항(계약갱신요구권·9개 한정열거 거절사유)과 제2항(1회 행사 한도)의 공통 원문. 행사 전 권능과 갱신 후 존속기간은 별도 규칙
- 적용 배제 RULE-HL-6-1 · notwithstandingClause
- 적용 배제 RULE-HL-6-1-PRIOR · notwithstandingClause
- 적용 배제 RULE-HL-6-1-PRIOR-EXPIRY · notwithstandingClause
- 해석 선택 [modelingAssumption] 제6조제1항 전단의 기간 → 요구 도달일에 시행 중인 규정과 대상 계약의 체결·갱신일을 기준으로 한 달 또는 두 달 전까지로 판단함 (신설 전 요구는 제외함. 개월 수만 주어지면 조회일 기준의 요약 자료로 봄)
- 해석 선택 [modelingAssumption] 차임을 연체한 사실이 있는 경우 → 갱신요구일까지 연체액이 약정상 두 지급기의 차임액에 도달한 적이 있는지 비교 (각 시점의 차임액을 기준으로 하며 완납 후에도 과거 도달 사실은 별도 확인)
- 해석 선택 [openForPlane2] 다음 각 호의 어느 하나 → 제2호부터 제9호까지 호별 요건 전체의 평가를 임대인 측 슬롯으로 구분 (단순 합의나 파손·멸실·철거 계획만으로 각 호 요건을 충족시키지 않음)
- 대조 항목 ‘차임을 연체한 사실’ → `/exc/args/0/args/1/args/0` = `maxRentPeriodsInArrearsByDemand` · 검토 대기
- 대조 항목 ‘부정한 방법’ → `/exc/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS` · 검토 대기
- 대조 항목 ‘부정한 방법’ → `/exc/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘상당한 보상’ → `/exc/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS` · 검토 대기
- 대조 항목 ‘상당한 보상’ → `/exc/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT` · 검토 대기
- 대조 항목 ‘동의 없이’ → `/exc/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS` · 검토 대기
- 대조 항목 ‘동의 없이’ → `/exc/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘중대한 과실’ → `/exc/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS` · 검토 대기
- 대조 항목 ‘중대한 과실’ → `/exc/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘목적을 달성하지 못할’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS` · 검토 대기
- 대조 항목 ‘목적을 달성하지 못할’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT` · 검토 대기
- 대조 항목 ‘점유를 회복할 필요’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS` · 검토 대기
- 대조 항목 ‘점유를 회복할 필요’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT` · 검토 대기

## RULE-HL-6_3-2 · 제6조의3 제1항·제2항 — 갱신요구에 따라 갱신된 임대차의 2년 존속기간

> ① 제6조에도 불구하고 임대인은 임차인이 제6조제1항 전단의 기간 이내에 계약갱신을 요구할 경우 정당한 사유 없이 거절하지 못한다. 다만, 다음 각 호의 어느 하나에 해당하는 경우에는 그러하지 아니하다. 1. 임차인이 2기의 차임액에 해당하는 금액에 이르도록 차임을 연체한 사실이 있는 경우 2. 임차인이 거짓이나 그 밖의 부정한 방법으로 임차한 경우 3. 서로 합의하여 임대인이 임차인에게 상당한 보상을 제공한 경우 4. 임차인이 임대인의 동의 없이 목적 주택의 전부 또는 일부를 전대한 경우 5. 임차인이 임차한 주택의 전부 또는 일부를 고의나 중대한 과실로 파손한 경우 6. 임차한 주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못할 경우 7. 임대인이 다음 각 목의 어느 하나에 해당하는 사유로 목적 주택의 전부 또는 대부분을 철거하거나 재건축하기 위하여 목적 주택의 점유를 회복할 필요가 있는 경우 가. 임대차계약 체결 당시 공사시기 및 소요기간 등을 포함한 철거 또는 재건축 계획을 임차인에게 구체적으로 고지하고 그 계획에 따르는 경우 나. 건물이 노후ㆍ훼손 또는 일부 멸실되는 등 안전사고의 우려가 있는 경우 다. 다른 법령에 따라 철거 또는 재건축이 이루어지는 경우 8. 임대인(임대인의 직계존속ㆍ직계비속을 포함한다)이 목적 주택에 실제 거주하려는 경우 9. 그 밖에 임차인이 임차인으로서의 의무를 현저히 위반하거나 임대차를 계속하기 어려운 중대한 사유가 있는 경우 ② 임차인은 제1항에 따른 계약갱신요구권을 1회에 한하여 행사할 수 있다. 이 경우 갱신되는 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6_3-1-2 · SHA-256 de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-1
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 주 분기 선택 조건 [관찰(renewedByDemand) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house), 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house), 제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(제6조의3 제1항에 따른 갱신 성립을 별도로 확인함 (renewedByDemand) 그리고 (((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(tenantDemandedRenewal) 중 하나라도 기록에 있음]에 해당하면 [임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalUsedCount) 중 하나라도 기록에 있음]에 해당하면 [renewalUsedCount(scalar) < 1(scalar)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ renewalDemandDate 그리고 renewalDemandDate ≤ 평가일)], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-07-31 ≤ leaseExpiryDate], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]])))))], 그 밖에는 [제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house)]
- 예외 없음
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 demand_renewal_two_year_term
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 demand_renewal_two_year_term
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/2 (긍정) · 제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house) · 도출 후보 RULE-HL-6_3-1 · 외부 전제 불허
- 공통 원문 사유 공통 원문 중 제2항 후문의 갱신 후 존속기간만 규율
- 해석 선택 [modelingAssumption] 갱신되는 임대차 → 갱신 성립의 독립 관찰이 있으면 그 기록과 도달·횟수·기간 자료의 양립 여부를 확인함. 없으면 거절 사유 없는 적법한 요구의 도달로 갱신을 인정함 (행사 전 권능과 행사 결과를 분리하고 갱신의 명시적 부인을 추론으로 덮지 않음)
- 대조 항목 ‘2년’ → `/temporal/duration/months` = `24` · 검토 대기

## RULE-HL-6_3-4 · 제6조의3 제4항 — 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항)

> 제1항에 따라 갱신되는 임대차의 해지에 관하여는 제6조의2를 준용한다.

원문 HL-ART-6_3-4 · SHA-256 c7de572979dc5a10d497e045b258372547e99f7b634dc503a06e8c718ac8c404

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-1, RULE-HL-6_2-1
- 준용 대상 RULE-HL-6_2-1 · 대체할 요건 renewal · 전개 규칙 RULE-HL-6_3-4-DERIVED
- 준용 후 우선 적용의 상대 규칙 RULE-HL-6_3-2
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 주 분기 선택 조건 [관찰(renewedByDemand) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house), 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house), 제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(제6조의3 제1항에 따른 갱신 성립을 별도로 확인함 (renewedByDemand) 그리고 (((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(tenantDemandedRenewal) 중 하나라도 기록에 있음]에 해당하면 [임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalUsedCount) 중 하나라도 기록에 있음]에 해당하면 [renewalUsedCount(scalar) < 1(scalar)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ renewalDemandDate 그리고 renewalDemandDate ≤ 평가일)], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-07-31 ≤ leaseExpiryDate], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]])))))], 그 밖에는 [제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house)]
- 예외 없음
- 준용 권능 취득 사건 renewalDemandDate
- 도출 지위 권능 · tenant → landlord · 작위 notify_lease_termination
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 notify_lease_termination
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/2 (긍정) · 제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house) · 도출 후보 RULE-HL-6_3-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 갱신되는 임대차 → 갱신 성립의 독립 관찰이 있으면 그 기록과 도달·횟수·기간 자료의 양립 여부를 확인함. 없으면 거절 사유 없는 적법한 요구의 도달로 갱신을 인정함 (행사 전 권능과 행사 결과를 분리하고 갱신의 명시적 부인을 추론으로 덮지 않음)
- 해석 선택 [modelingAssumption] 제1항에 따라 갱신되는 임대차 → 갱신요구일이 명시되면 그날부터 도달한 해지 통지만 허용하고, 없으면 갱신 관찰에 의존 (일 단위 입력에서 후발 요구를 앞선 통지의 근거로 삼지 않음)
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-HL-6_2-1` · 검토 대기
- 대조 항목 ‘임대차의 해지에 관하여는’ → `/conclusions/0/args/0/action` = `notify_lease_termination` · 검토 대기
- 대조 항목 ‘제1항에 따라 갱신되는 임대차’ → `/adaptedGrantEvent` = `renewalDemandDate` · 검토 대기

## RULE-HL-6_3-5 · 제6조의3 제5항·제6항 — 제3자 임대에 따른 손해배상 책임

> ⑤ 임대인이 제1항제8호의 사유로 갱신을 거절하였음에도 불구하고 갱신요구가 거절되지 아니하였더라면 갱신되었을 기간이 만료되기 전에 정당한 사유 없이 제3자에게 목적 주택을 임대한 경우 임대인은 갱신거절로 인하여 임차인이 입은 손해를 배상하여야 한다. ⑥ 제5항에 따른 손해배상액은 거절 당시 당사자 간에 손해배상액의 예정에 관한 합의가 이루어지지 않는 한 다음 각 호의 금액 중 큰 금액으로 한다. 1. 갱신거절 당시 월차임(차임 외에 보증금이 있는 경우에는 그 보증금을 제7조의2 각 호 중 낮은 비율에 따라 월 단위의 차임으로 전환한 금액을 포함한다. 이하 환산월차임이라 한다)의 3개월분에 해당하는 금액 2. 임대인이 제3자에게 임대하여 얻은 환산월차임과 갱신거절 당시 환산월차임 간 차액의 2년분에 해당하는 금액 3. 제1항제8호의 사유로 인한 갱신거절로 인하여 임차인이 입은 손해액

원문 HL-ART-6_3-5-6 · SHA-256 cee6108bb9b2fe4e782b7775cf79e72b6bd79dbb15fd7ca285805347daf2f424

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-1
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (제6조의3 제1항 제8호 실거주 사유로 거절 (refusedUnderActualResidence) 그리고 ((((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(tenantDemandedRenewal) 중 하나라도 기록에 있음]에 해당하면 [임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalUsedCount) 중 하나라도 기록에 있음]에 해당하면 [renewalUsedCount(scalar) < 1(scalar)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ renewalDemandDate 그리고 renewalDemandDate ≤ 평가일)], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-07-31 ≤ leaseExpiryDate], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]])))) 그리고 갱신되었을 2년 기간 만료 전 제3자 임대 (leasedToThirdPartyBefore2Years)))
- 예외 (미결 판단 실거주 거절 후 제삼자 임대의 원인으로 주장된 사정이 있었음 (HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 사정이 제삼자 임대의 정당한 사유에 해당하는가 (HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY-ASSESSMENT · 근거와 이유 필요))
- 도출 지위 의무 · landlord → tenant · 작위 pay_renewal_refusal_damages
- 도출 제도적 사실 damages_liability(tenant, landlord)
- 대조용 표준 지위 · 지위 청구권 · tenant → landlord · 작위 pay_renewal_refusal_damages
- 대조용 대립 지위 · 지위 자유 · landlord → tenant · 부작위 pay_renewal_refusal_damages
- 판단 참조 /pre/args/1/args/0/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 공통 원문 사유 제5항 책임과 제6항 산정의 공통 원문 레코드. 산정은 별도 규칙으로 분리
- 대조 항목 ‘손해를 배상’ → `/effect/action` = `pay_renewal_refusal_damages` · 검토 대기

## RULE-HL-6_3-6 · 제6조의3 제5항·제6항 — 손해배상액 예정 합의 부재 시 법정 산정

> ⑤ 임대인이 제1항제8호의 사유로 갱신을 거절하였음에도 불구하고 갱신요구가 거절되지 아니하였더라면 갱신되었을 기간이 만료되기 전에 정당한 사유 없이 제3자에게 목적 주택을 임대한 경우 임대인은 갱신거절로 인하여 임차인이 입은 손해를 배상하여야 한다. ⑥ 제5항에 따른 손해배상액은 거절 당시 당사자 간에 손해배상액의 예정에 관한 합의가 이루어지지 않는 한 다음 각 호의 금액 중 큰 금액으로 한다. 1. 갱신거절 당시 월차임(차임 외에 보증금이 있는 경우에는 그 보증금을 제7조의2 각 호 중 낮은 비율에 따라 월 단위의 차임으로 전환한 금액을 포함한다. 이하 환산월차임이라 한다)의 3개월분에 해당하는 금액 2. 임대인이 제3자에게 임대하여 얻은 환산월차임과 갱신거절 당시 환산월차임 간 차액의 2년분에 해당하는 금액 3. 제1항제8호의 사유로 인한 갱신거절로 인하여 임차인이 입은 손해액

원문 HL-ART-6_3-5-6 · SHA-256 cee6108bb9b2fe4e782b7775cf79e72b6bd79dbb15fd7ca285805347daf2f424

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-5
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (제도적 사실 damages_liability(tenant, landlord) 그리고 부정(거절 당시 손해배상액의 예정에 관한 합의 (damagesAgreedAtRefusal)))
- 예외 없음
- 도출 지위 청구권 · tenant → landlord · 작위 pay_statutory_max_three_formula_damages
- 대조용 대립 지위 · 지위 자유 · landlord → tenant · 부작위 pay_statutory_max_three_formula_damages
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 damages_liability(tenant, landlord) · 도출 후보 RULE-HL-6_3-5 · 외부 전제 불허
- 산식 statutoryDamagesWon = 최댓값(monthlyConvertedRentWon(won) × 3, 최댓값(최댓값(0(won), thirdPartyMonthlyRentDiffWon(won)) × 24, 최댓값(0(won), actualDamagesWon(won))))
- 공통 원문 사유 공통 원문 중 제6항의 금액 결정만 담당
- 해석 선택 [modelingAssumption] 합의가 이루어지지 않는 한 → 합의 부재 확인 시 법정 산식 적용 (책임 성립과 액수 산정 분리)
- 대조 항목 ‘합의가 이루어지지 않는 한’ → `/pre/args/1/args/0/args/0` = `damagesAgreedAtRefusal` · 검토 대기
- 대조 항목 ‘큰 금액’ → `/outputs/statutoryDamagesWon/op` = `max` · 검토 대기
- 대조 항목 ‘합의가 이루어지지 않는 한’ → `/pre/args/1/op` = `not` · 검토 대기

## RULE-HL-7-1 · 제7조 제1항·제2항 — 차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한)

> ① 당사자는 약정한 차임이나 보증금이 임차주택에 관한 조세, 공과금, 그 밖의 부담의 증감이나 경제사정의 변동으로 인하여 적절하지 아니하게 된 때에는 장래에 대하여 그 증감을 청구할 수 있다. 이 경우 증액청구는 임대차계약 또는 약정한 차임이나 보증금의 증액이 있은 후 1년 이내에는 하지 못한다. ② 제1항에 따른 증액청구는 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다. 다만, 특별시ㆍ광역시ㆍ특별자치시ㆍ도 및 특별자치도는 관할 구역 내의 지역별 임대차 시장 여건 등을 고려하여 본문의 범위에서 증액청구의 상한을 조례로 달리 정할 수 있다.

원문 HL-ART-7-1-2 · SHA-256 20b17332af7eb65d7ffb97fa0f15e412f6402a86c0649751d6a8810f39745ee9

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 landlord
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (((미결 판단 증액 근거로 든 부담이나 경제사정의 변동과 약정액에 관한 사실이 있음 (HL-SLOT-7-1-INCREASE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 변동으로 약정 차임 또는 보증금이 증액을 청구할 만큼 적절하지 아니하게 되었는가 (HL-SLOT-7-1-INCREASE-ASSESSMENT · 근거와 이유 필요)) 그리고 주 분기 선택 조건 [관찰(lastRentAgreementOrIncreaseDate) 중 하나라도 기록에 있음]에 해당하면 [lastRentAgreementOrIncreaseDate부터 12개월 경과 (초일 불산입)], 그 밖에는 [monthsSinceLastIncrease(months) ≥ 12(months)]) 그리고 (주 분기 선택 조건 [관찰(currentRentWon, requestedRentWon) 중 하나라도 기록에 있음]에 해당하면 [(requestedRentWon(won) ≥ currentRentWon(won) 그리고 requestedRentWon(won) ≤ (currentRentWon(won) + localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간))], 그 밖에는 [(requestedIncreaseRatioPct(scalar) ≥ 0(scalar) 그리고 requestedIncreaseRatioPct(scalar) × 100bp ≤ localOrdinanceCapBps 부재 확인 시 500(bps), 존재 시 최솟값(500(bps), localOrdinanceCapBps(bps)), 미입력 시 두 값의 구간)] 그리고 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)])))
- 예외 없음
- 도출 지위 권능 · landlord → tenant · 작위 increase_rent_within_5_percent_cap (maxFractionDenominator=20, waitYears=1)
- 대조용 대립 지위 · 지위 면책 · tenant → landlord · 작위 increase_rent_within_5_percent_cap (maxFractionDenominator=20, waitYears=1)
- 판단 참조 /pre/args/1/args/1/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 산식 maxRentAfterIncreaseWon = (currentRentWon(won) + localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간)
- 산식 maxRentIncreaseWon = localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간
- 공통 원문 사유 제7조 제1항(증액청구권·1년 제한)과 제2항(20분의 1 법정 상한 및 시·도 조례 하향 상한)은 단일 증액 형성권의 요건과 정량 한도
- 해석 선택 [openForPlane2] 적절하지 아니하게 된 때 → 증액 방향의 부적정성은 임대인의 별도 평가 슬롯으로 심사 (감액 근거의 확정을 증액의 근거로 사용하지 않음)
- 해석 선택 [modelingAssumption] 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다 → 원 단위 미만 버림(divFloor)을 상한으로 채택하고, 시·도 조례 상한(bps)이 있으면 법정 5% 범위 내에서 하향 캡 적용 (상한 '초과 금지' 문언과 제2항 단서('본문의 범위에서 조례로 달리 정할 수 있다')를 정수 연산으로 정확히 반영)
- 대조 항목 ‘20분의 1’ → `/outputs/maxRentIncreaseWon/args/1/args/1` = `20` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/0/args/0/args/0/args/0` = `HL-SLOT-7-1-INCREASE-FACTS` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/0/args/0/args/1/args/0` = `HL-SLOT-7-1-INCREASE-ASSESSMENT` · 검토 대기

## RULE-HL-7-1-REDUCE · 제7조 제1항·제2항 — 차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용)

> ① 당사자는 약정한 차임이나 보증금이 임차주택에 관한 조세, 공과금, 그 밖의 부담의 증감이나 경제사정의 변동으로 인하여 적절하지 아니하게 된 때에는 장래에 대하여 그 증감을 청구할 수 있다. 이 경우 증액청구는 임대차계약 또는 약정한 차임이나 보증금의 증액이 있은 후 1년 이내에는 하지 못한다. ② 제1항에 따른 증액청구는 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다. 다만, 특별시ㆍ광역시ㆍ특별자치시ㆍ도 및 특별자치도는 관할 구역 내의 지역별 임대차 시장 여건 등을 고려하여 본문의 범위에서 증액청구의 상한을 조례로 달리 정할 수 있다.

원문 HL-ART-7-1-2 · SHA-256 20b17332af7eb65d7ffb97fa0f15e412f6402a86c0649751d6a8810f39745ee9

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-7-1
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 ((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 ((미결 판단 감액 근거로 든 부담이나 경제사정의 변동과 약정액에 관한 사실이 있음 (HL-SLOT-7-1-REDUCTION-FACTS · highProbability · 부담 tenant) 그리고 법률 판단 그 변동으로 약정 차임 또는 보증금이 감액을 청구할 만큼 적절하지 아니하게 되었는가 (HL-SLOT-7-1-REDUCTION-ASSESSMENT · 근거와 이유 필요)) 그리고 장래 차임·보증금 감액 청구 의사표시 (requestingRentReduction)))
- 예외 없음
- 도출 지위 권능 · tenant → landlord · 작위 reduce_rent_or_deposit
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 reduce_rent_or_deposit
- 판단 참조 /pre/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 공통 원문 사유 제7조 제1항 전단의 양당사자 증감청구권 중 제1항 후단(1년 제한)과 제2항(5% 상한)이 적용되지 않는 감액청구권을 증액청구권과 분리 모델링
- 해석 선택 [openForPlane2] 적절하지 아니하게 된 때 → 감액 방향의 부적정성은 임차인의 별도 평가 슬롯으로 심사 (증액의 근거나 청구 의사만으로 감액 필요성을 확정하지 않음)
- 대조 항목 ‘증감’ → `/effect/action` = `reduce_rent_or_deposit` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/1/args/0/args/0/args/0` = `HL-SLOT-7-1-REDUCTION-FACTS` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/1/args/0/args/1/args/0` = `HL-SLOT-7-1-REDUCTION-ASSESSMENT` · 검토 대기

## RULE-HL-8-1 · 제8조 제1항·제3항 — 소액임차인 최우선변제권 (대통령령 위임 근거 조항)

> ① 임차인은 보증금 중 일정액을 다른 담보물권자보다 우선하여 변제받을 권리가 있다. 이 경우 임차인은 주택에 대한 경매신청의 등기 전에 제3조제1항의 요건을 갖추어야 한다. ③ 제1항에 따라 우선변제를 받을 임차인 및 보증금 중 일정액의 범위와 기준은 제8조의2에 따른 주택임대차위원회의 심의를 거쳐 대통령령으로 정한다. 다만, 보증금 중 일정액의 범위와 기준은 주택가액(대지의 가액을 포함한다)의 2분의 1을 넘지 못한다.

원문 HL-ART-8-1-3 · SHA-256 61611c4b159c0ed174c7bbe5e98ac60dd46cefa0e7f611c9ae404d8e646abb6e

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1
- 위임 사항 smallTenantDeposit
- 적용 기준 asOf · 2015-01-06부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 주 분기 선택 조건 [관찰(depositWon, region, earliestMortgageDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 decree_threshold_met(tenant, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 decree_threshold_met(tenant, house)], 그 밖에는 [정량 입력 부재 시에만 제공된 기준 판단 사용 (withinDecreeSmallTenantThreshold)]))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_deposit_repayment
- 충돌 후보 RULE-HL-3_3-6
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1 (긍정) · 제도적 사실 decree_threshold_met(tenant, house) · 도출 후보 RULE-HL-DEC-11-2023, RULE-HL-DEC-11-2021 · 외부 전제 불허
- 공통 원문 사유 제8조 제1항(소액임차인 최우선변제권)과 제3항(범위·기준 대통령령 위임 근거)은 단일 모법 수권 규범
- 대조 항목 ‘우선하여 변제’ → `/effect/action` = `super_priority_deposit_repayment` · 검토 대기

## RULE-HL-10 · 제10조 — 편면적 강행규정 (임차인 불리 위법 약정 부분 무효)

> 이 법에 위반된 약정으로서 임차인에게 불리한 것은 그 효력이 없다.

원문 HL-ART-10 · SHA-256 31024732e84d0b5e335a91aee7511125f6c14095487ce8a93c046ce11e4cf6e4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 보호 대상 tenant
- 참조 RULE-CIVIL-618
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (법률 판단 이 약정에 적용되는 주택임대차보호법의 규정과 약정 내용이 충돌하는가 (HL-SLOT-10-CONTRARY · 근거와 이유 필요) 그리고 (미결 판단 해당 약정의 내용과 그에 따른 임차인의 부담이나 이익에 관한 주장 사실이 있음 (HL-SLOT-10-UNFAVORABLE-FACTS · highProbability · 부담 tenant) 그리고 법률 판단 그 약정은 임차인에게 불리한가 (HL-SLOT-10-UNFAVORABLE-ASSESSMENT · 근거와 이유 필요))))
- 예외 없음
- 도출 지위 무권능 · landlord → tenant · 작위 enforce_tenant_unfavorable_waiver
- 도출 법률행위 효력 tenant_unfavorable_waiver · void
- 대조용 표준 지위 · 지위 면책 · tenant → landlord · 작위 enforce_tenant_unfavorable_waiver
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 enforce_tenant_unfavorable_waiver
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 해석 선택 [openForPlane2] 임차인에게 불리한 것 → 적용 조항 위반은 근거와 이유가 있는 법률 판단으로, 임차인에게 불리한 결과는 별도의 사실 평가로 심사 (한 판단으로 다른 판단을 대신하지 않음)
- 대조 항목 ‘효력이 없다’ → `/validity` = `LexKernel.LegalValidity.void` · 검토 대기
- 대조 항목 ‘이 법에 위반된 약정’ → `/pre/args/1/args/0/args/0` = `HL-SLOT-10-CONTRARY` · 검토 대기
- 대조 항목 ‘임차인에게 불리한 것’ → `/pre/args/1/args/1/args/0/args/0` = `HL-SLOT-10-UNFAVORABLE-FACTS` · 검토 대기
- 대조 항목 ‘임차인에게 불리한 것’ → `/pre/args/1/args/1/args/1/args/0` = `HL-SLOT-10-UNFAVORABLE-ASSESSMENT` · 검토 대기

## RULE-HL-6_3-4-DERIVED · 제6조의3 제4항 — 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항) (준용 전개)

> 제1항에 따라 갱신되는 임대차의 해지에 관하여는 제6조의2를 준용한다.

원문 HL-ART-6_3-4 · SHA-256 c7de572979dc5a10d497e045b258372547e99f7b634dc503a06e8c718ac8c404

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_2-1, RULE-HL-6_3-4
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(RULE-HL-6_3-4의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination) 그리고 renewalDemandDate이(가) terminationNoticeReceiptDate 당일 또는 그 이전)], 그 밖에는 [RULE-HL-6_3-4의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination)] 그리고 (임차인의 계약해지 통지 임대인 도달 (tenantSentTerminationNotice) 그리고 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)))
- 예외 없음
- 상태 전이 RULE-HL-6_3-4의 권능으로 tenant → landlord · 대상 house · 관할 KR · 행위 notify_lease_termination (tenantSentTerminationNotice) · terminationNoticeReceiptDate부터 3개월 · 관찰 leaseEnded · 적법성 미지정
- 도출 제도적 사실 renewed_lease_terminated(tenant, landlord, house)
- 지지 경로 참조 /pre/args/0/args/1/args/0 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_3-4 · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/2 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_3-4 · 외부 전제 불허
- 원규칙 RULE-HL-6_2-1
- 적용 배제 RULE-HL-6_3-2 · notwithstandingClause
- 준용을 정한 규칙 RULE-HL-6_3-4 · 원문 HL-ART-6_3-4 · 판본 기준 asOf · 보호 목적 해석 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 갱신되는 임대차 → 갱신 성립의 독립 관찰이 있으면 그 기록과 도달·횟수·기간 자료의 양립 여부를 확인함. 없으면 거절 사유 없는 적법한 요구의 도달로 갱신을 인정함 (행사 전 권능과 행사 결과를 분리하고 갱신의 명시적 부인을 추론으로 덮지 않음)
- 준용 조문의 해석 선택 [modelingAssumption] 제1항에 따라 갱신되는 임대차 → 갱신요구일이 명시되면 그날부터 도달한 해지 통지만 허용하고, 없으면 갱신 관찰에 의존 (일 단위 입력에서 후발 요구를 앞선 통지의 근거로 삼지 않음)
- 준용한 원규칙 RULE-HL-6_2-1 · 원문 HL-ART-6_2-1-2 · 판본 기준 terminationNoticeReceiptDate · 보호 목적 해석 · 열거 방식 미분류
- 원형 요건 renewal은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 통지를 받은 날부터 → 해지 효력 규칙은 도달일에 시행 중인 조문을 적용 (도달 후 시행된 권능을 앞선 통지에 소급 적용하지 않음)
- 원형 해석 참고 [modelingAssumption] 해지 → 당사자와 목적 주택이 같은 임대차의 종료 근거로만 사용 (같은 사건의 종료 요건을 연결하고 별도 원인으로 끝난 경우도 보존)
- 원형 해석 참고 [modelingAssumption] 계약이 갱신된 경우 → 묵시적 갱신의 만료일이 주어지면 도달일에 갱신이 이미 성립해야 함 (통지 권능과 행사 결과의 시점 구별)
- 원형 해석 참고 [modelingAssumption] 통지를 받은 날부터 3개월이 지나면 → 민법 제157조(초일 불산입)·제160조(역법 월 계산) 적용, 제161조 공휴일 연장 미적용 (90일 근사 대신 민법 일반 기간 계산 규정을 적용한 기저 형식화 선택)
- 대조 항목 ‘준용한다’ → `/transition/power` = `RULE-HL-6_3-4` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-HL-6_2-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0/elapsed/months` = `3` · 검토 대기
- 대조 항목 ‘임대차의 해지에 관하여는’ → `/conclusions/0/args/0` = `renewed_lease_terminated` · 검토 대기
