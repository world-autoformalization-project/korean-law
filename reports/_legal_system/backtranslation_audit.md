# 민법 (제3편 채권 제2장 제7절 임대차) 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-CIVIL-618 · 제3편 제2장 제7절 제618조 (임대차의 의의) — 민법 일반 임대차의 의의 및 성립 효력

> 임대차는 당사자 일방이 상대방에게 목적물을 사용, 수익하게 할 것을 약정하고 상대방이 이에 대하여 차임을 지급할 것을 약정함으로써 그 효력이 생긴다.

원문 CIVIL-ART-618 · SHA-256 d36c1904fe6683d2a9ce487617cb64da31c674b9a1c4f64c8244d036b38604f8

- 적용 기준 asOf · 1960-01-01부터 미정까지(종료일 제외)
- 요건 (목적물 사용·수익 약정 (agreedUseAndProfit · 부담 tenant · 역할 constitutive) 그리고 차임 지급 약정 (agreedRentPayment · 부담 tenant · 역할 constitutive))
- 예외 없음
- 도출 지위 청구권 · tenant → landlord · 작위 use_and_profit_leased_property
- 도출 제도적 사실 lease_formed(tenant, landlord)
- 해석 선택 [modelingAssumption] 약정 → 성립을 주장하는 임차인을 두 약정의 증명책임자로 둠 (임차인 청구 모형에서 요건별 증명책임을 고정)
- 대조 항목 ‘사용, 수익’ → `/effect/action` = `use_and_profit_leased_property` · 검토 대기

# 주택임대차보호법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-HL-3-1 · 제3조 제1항 — 대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력)

> 임대차는 그 등기가 없는 경우에도 임차인이 주택의 인도와 주민등록을 마친 때에는 그 다음 날부터 제삼자에 대하여 효력이 생긴다. 이 경우 전입신고를 한 때에 주민등록이 된 것으로 본다.

원문 HL-ART-3-1 · SHA-256 92f0d69730fc45acc5b5e3f69b17bada54adf3223e5694331ddfeabd683f1495

- 적용 기준 asOf · 2008-03-21부터 미정까지(종료일 제외)
- 요건 (주택 인도 완료 (housingDelivered) 그리고 (전입신고 완료 (주민등록 간주) (residentRegistrationFiled) 그리고 기준일(평가일)이 housingDeliveryDate, residentRegistrationDate 중 가장 늦은 날의 익일 0시 이후(해당 시각 포함)))
- 예외 없음
- 시간 효과 기준일(평가일)이 housingDeliveryDate, residentRegistrationDate 중 가장 늦은 날의 익일 0시 이후(해당 시각 포함)
- 도출 지위 면책 · tenant → thirdParty · 작위 opposing_power_against_third_party
- 도출 법률행위 효력 lease · relativeValid true
- 도출 제도적 사실 opposing_power(tenant, house)
- 간주 전입신고를 한 때에 주민등록이 된 것으로 본다
- 해석 선택 [modelingAssumption] 그 다음 날부터 제삼자에 대하여 효력이 생긴다 → 주택 인도일과 전입신고일 중 늦은 날의 익일 0시 효력 발생(민법 제161조 공휴일 연장 미적용) (대항력 발생 시점을 일자 경계(익일 0시)로 확정하여 당일 설정 담보물권과의 시간 경합을 모델링하기 위한 기저 형식화 선택)
- 대조 항목 ‘그 다음 날부터’ → `/pre/args/1/args/1/args/0/nextDay/keys/1` = `residentRegistrationDate` · 검토 대기

## RULE-HL-3-4 · 제3조 제4항 — 양수인의 임대인 지위 당연 승계 (간주)

> 임차주택의 양수인(그 밖에 임대할 권리를 승계한 자를 포함한다)은 임대인의 지위를 승계한 것으로 본다.

원문 HL-ART-3-4 · SHA-256 d01353ed5f2dceaafb5adfacd4be622745dcee25d62f6f412693b0c3755afaf8

- 적용 기준 asOf · 2013-08-13부터 미정까지(종료일 제외)
- 요건 (["housingDelivered","residentRegistrationFiled","housingDeliveryDate","residentRegistrationDate","leaseholdRegistrationCompleted"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [제도적 사실 opposing_power(tenant, house)], 그 밖에는 [(제도적 사실 opposing_power(tenant, house) 또는 대항력 구비 (hasOpposingPower))] 그리고 임차주택 양도 (ownershipTransferred))
- 예외 없음
- 도출 지위 의무 · transferee → tenant · 작위 assume_landlord_position_and_return_deposit
- 간주 임차주택의 양수인은 임대인의 지위를 승계한 것으로 본다
- 대조 항목 ‘임대인의 지위를 승계’ → `/effect/action` = `assume_landlord_position_and_return_deposit` · 검토 대기

## RULE-HL-3_2-2 · 제3조의2 제2항 — 확정일자부 우선변제권

> 대항요건과 임대차계약증서상의 확정일자를 갖춘 임차인은 민사집행법에 따른 경매 또는 국세징수법에 따른 공매를 할 때에 임차주택(대지를 포함한다)의 환가대금에서 후순위권리자나 그 밖의 채권자보다 우선하여 보증금을 변제받을 권리가 있다.

원문 HL-ART-3_2-2 · SHA-256 019df6f673a08a05989ebaead9e821602c9c5b1d9736197fc91624dd4dc2b67f

- 적용 기준 asOf · 2013-08-13부터 미정까지(종료일 제외)
- 요건 (["housingDelivered","residentRegistrationFiled","housingDeliveryDate","residentRegistrationDate","leaseholdRegistrationCompleted"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [제도적 사실 opposing_power(tenant, house)], 그 밖에는 [(제도적 사실 opposing_power(tenant, house) 또는 제3조 제1항 대항요건 구비 (hasOpposingPower))] 그리고 (임대차계약증서 확정일자 구비 (hasFixedDate) 그리고 경매 또는 공매 개시 (auctionOrPublicSale)))
- 예외 없음
- 도출 지위 청구권 · tenant → auctionCourt · 작위 priority_deposit_repayment_over_junior_creditors
- 대조 항목 ‘확정일자’ → `/effect/action` = `priority_deposit_repayment_over_junior_creditors` · 검토 대기

## RULE-HL-3_3-1-APPLY · 제3조의3 제1항·제2항 — 임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준)

> ① 임대차가 끝난 후 보증금이 반환되지 아니한 경우 임차인은 임차주택의 소재지를 관할하는 지방법원ㆍ지방법원지원 또는 시ㆍ군 법원에 임차권등기명령을 신청할 수 있다. ② 임차권등기명령의 신청서에는 다음 각 호의 사항을 적어야 하며, 신청의 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다. 1. 신청의 취지 및 이유 2. 임대차의 목적인 주택(임대차의 목적이 주택의 일부분인 경우에는 해당 부분의 도면을 첨부한다) 3. 임차권등기의 원인이 된 사실(임차인이 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력을 취득하였거나 제3조의2제2항에 따른 우선변제권을 취득한 경우에는 그 사실) 4. 그 밖에 대법원규칙으로 정하는 사항

원문 HL-ART-3_3-1-2 · SHA-256 afdf06f23dce7337665505404ef868a86b1ea28595f2a40ba1211c9fe2058bc1

- 적용 기준 asOf · 2013-08-13부터 미정까지(종료일 제외)
- 요건 (["terminationNoticeReceiptDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 (보증금 미반환 (depositUnreturned) 그리고 신청 이유 및 원인 사실 소명 (PrimaFacie) (causePrimaFacieShown · 증명도 primaFacie · 부담 tenant · 역할 constitutive)))
- 예외 없음
- 도출 지위 권능 · tenant → court · 작위 initiate_leasehold_registration_proceeding
- 공통 원문 사유 제3조의3 제1항(임차인의 신청권)과 제2항(신청 이유·원인사실 소명 요건)은 단일 절차적 신청 권능의 불가분 요건
- 대조 항목 ‘신청’ → `/effect/action` = `initiate_leasehold_registration_proceeding` · 검토 대기

## RULE-HL-3_3-1-ORDER · 제3조의3 제1항·제2항 — 관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항)

> ① 임대차가 끝난 후 보증금이 반환되지 아니한 경우 임차인은 임차주택의 소재지를 관할하는 지방법원ㆍ지방법원지원 또는 시ㆍ군 법원에 임차권등기명령을 신청할 수 있다. ② 임차권등기명령의 신청서에는 다음 각 호의 사항을 적어야 하며, 신청의 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다. 1. 신청의 취지 및 이유 2. 임대차의 목적인 주택(임대차의 목적이 주택의 일부분인 경우에는 해당 부분의 도면을 첨부한다) 3. 임차권등기의 원인이 된 사실(임차인이 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력을 취득하였거나 제3조의2제2항에 따른 우선변제권을 취득한 경우에는 그 사실) 4. 그 밖에 대법원규칙으로 정하는 사항

원문 HL-ART-3_3-1-2 · SHA-256 afdf06f23dce7337665505404ef868a86b1ea28595f2a40ba1211c9fe2058bc1

- 적용 기준 asOf · 2013-08-13부터 미정까지(종료일 제외)
- 요건 (["leaseEnded","depositUnreturned","terminationNoticeReceiptDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(["terminationNoticeReceiptDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 (보증금 미반환 (depositUnreturned) 그리고 임차인의 임차권등기명령 신청 접수 (leaseholdRegApplicationFiled)))], 그 밖에는 [임차인의 임차권등기명령 신청 접수 (leaseholdRegApplicationFiled)] 그리고 신청 이유 및 원인 사실 소명 확인 (PrimaFacie) (causePrimaFacieShown · 증명도 primaFacie · 부담 tenant · 역할 constitutive))
- 예외 없음
- 도출 지위 권능 · court → landlord · 작위 issue_leasehold_registration_order
- 공통 원문 사유 제3조의3 제1·2항에 따른 임차인의 적법한 신청과 소명 확인 시 관할 법원이 가지는 재판·발령 권한을 임차인의 신청권과 분리 모델링
- 해석 선택 [modelingAssumption] 소명하여야 한다 → 종료·미반환·해지 통지 도달일 자료가 모두 생략된 경우 접수 및 소명 판단 사용 (명시된 요건 사실과 요약 입력의 충돌 방지)
- 대조 항목 ‘소명’ → `/effect/action` = `issue_leasehold_registration_order` · 검토 대기

## RULE-HL-3_3-5-ACQUIRE · 제3조의3 제5항 — 임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문)

> 임차인은 임차권등기명령의 집행에 따른 임차권등기를 마치면 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력과 제3조의2제2항에 따른 우선변제권을 취득한다. 다만, 임차인이 임차권등기 이전에 이미 대항력이나 우선변제권을 취득한 경우에는 그 대항력이나 우선변제권은 그대로 유지되며, 임차권등기 이후에는 제3조제1항ㆍ제2항 또는 제3항의 대항요건을 상실하더라도 이미 취득한 대항력이나 우선변제권을 상실하지 아니한다.

원문 HL-ART-3_3-5 · SHA-256 e2cb841ca46687d363ba9aebccd3c9a6bc565d8399ab1afe1d634cd96e2fbe10

- 적용 기준 asOf · 2013-08-13부터 미정까지(종료일 제외)
- 요건 (임차권등기명령 집행에 따른 임차권등기 완료 (leaseholdRegistrationCompleted) 그리고 부정(임차권등기 이전 대항력·우선변제권 기취득 여부 (isPriorRegisteredTenant)))
- 예외 임차권등기 완료 이후 해당 주택을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 도출 지위 면책 · tenant → thirdParty · 작위 acquire_opposing_and_priority_via_registration
- 도출 법률행위 효력 lease · relativeValid true
- 도출 제도적 사실 opposing_power(tenant, house)
- 도출 제도적 사실 priority_repayment_qualification(tenant, house)
- 대조 항목 ‘임차권등기를 마치면’ → `/effect/action` = `acquire_opposing_and_priority_via_registration` · 검토 대기

## RULE-HL-3_3-5-PRESERVE · 제3조의3 제5항 — 임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서)

> 임차인은 임차권등기명령의 집행에 따른 임차권등기를 마치면 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력과 제3조의2제2항에 따른 우선변제권을 취득한다. 다만, 임차인이 임차권등기 이전에 이미 대항력이나 우선변제권을 취득한 경우에는 그 대항력이나 우선변제권은 그대로 유지되며, 임차권등기 이후에는 제3조제1항ㆍ제2항 또는 제3항의 대항요건을 상실하더라도 이미 취득한 대항력이나 우선변제권을 상실하지 아니한다.

원문 HL-ART-3_3-5 · SHA-256 e2cb841ca46687d363ba9aebccd3c9a6bc565d8399ab1afe1d634cd96e2fbe10

- 적용 기준 asOf · 2013-08-13부터 미정까지(종료일 제외)
- 요건 (임차권등기명령 집행 완료 (leaseholdRegistrationCompleted) 그리고 임차권등기 이전 이미 대항력·우선변제권을 취득한 임차인 (isPriorRegisteredTenant))
- 예외 없음
- 도출 지위 면책 · tenant → thirdParty · 작위 preserve_opposing_and_priority_after_move_out
- 도출 제도적 사실 opposing_power(tenant, house)
- 도출 제도적 사실 priority_repayment_qualification(tenant, house)
- 대조 항목 ‘대항력’ → `/effect/action` = `preserve_opposing_and_priority_after_move_out` · 검토 대기

## RULE-HL-3_3-6 · 제3조의3 제6항 — 임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)

> 임차권등기명령의 집행에 따른 임차권등기가 끝난 주택을 그 이후에 임차한 임차인은 제8조에 따른 우선변제를 받을 권리가 없다.

원문 HL-ART-3_3-6 · SHA-256 18205f176028a73aeab858879f6f88e86a3dc4f01b90eb3699a8b634421fa89c

- 적용 기준 asOf · 2013-08-13부터 미정까지(종료일 제외)
- 요건 (임차권등기명령 집행 완료 주택 (leaseholdRegistrationCompleted) 그리고 임차권등기 완료 이후 임차한 후속 임차인 (subsequentToLeaseholdRegOrder))
- 예외 없음
- 도출 지위 무권리 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 반박 제도적 사실 super_priority_eligible(tenant, house)
- 적용 배제 RULE-HL-8-1 · lexSpecialis
- 대조 항목 ‘권리가 없다’ → `/effect/kind` = `noRight` · 검토 대기

## RULE-HL-4-1 · 제4조 제1항 — 최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항)

> 기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다. 다만, 임차인은 2년 미만으로 정한 기간이 유효함을 주장할 수 있다.

원문 HL-ART-4-1 · SHA-256 03393d7c2aa22bfc915630099e4dd3ec04392e5166f1345c65fe7615b04710a7

- 적용 기준 asOf · 2008-03-21부터 미정까지(종료일 제외)
- 요건 (contractTermMonths 부재 확인 또는 contractTermMonths(months) < 24(months))
- 예외 (부정(contractTermMonths 부재 확인) 그리고 임차인이 2년 미만 기간의 유효함을 주장 (tenantClaimsShorterTermValid))
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 minimum_two_year_lease_term
- 간주 기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다
- 해석 선택 [modelingAssumption] 기간을 정하지 아니하거나 → 명시적 null (미입력과 기간 미정을 구별)
- 대조 항목 ‘기간을 정하지 아니하거나’ → `/pre/args/0/op` = `absent` · 검토 대기

## RULE-HL-4-2 · 제4조 제2항 — 임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항)

> 임대차기간이 끝난 경우에도 임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다.

원문 HL-ART-4-2 · SHA-256 5a6891f404e12c7440e80b636bc4d013c82b06db805f9ce9cf13a63588b96443

- 적용 기준 asOf · 2008-03-21부터 미정까지(종료일 제외)
- 요건 (["terminationNoticeReceiptDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 보증금 미반환 (depositUnreturned))
- 예외 없음
- 도출 지위 면책 · tenant → landlord · 작위 statutory_lease_continuation_until_deposit_return
- 간주 임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다
- 대조 항목 ‘보증금을 반환받을 때까지’ → `/effect/action` = `statutory_lease_continuation_until_deposit_return` · 검토 대기

## RULE-HL-6-1 · 제6조 제1항·제3항 — 묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항)

> ① 임대인이 임대차기간이 끝나기 6개월 전부터 2개월 전까지의 기간에 임차인에게 갱신거절의 통지를 하지 아니하거나 계약조건을 변경하지 아니하면 갱신하지 아니한다는 뜻의 통지를 하지 아니한 경우에는 그 기간이 끝난 때에 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다. 임차인이 임대차기간이 끝나기 2개월 전까지 통지하지 아니한 경우에도 또한 같다. ③ 2기의 차임액에 달하도록 연체하거나 그 밖에 임차인으로서의 의무를 현저히 위반한 임차인에 대하여는 제1항을 적용하지 아니한다.

원문 HL-ART-6-1-3 · SHA-256 1af50e519863c9ddcb3edaa16065aa49bfdf8560ab20a0bd43f45b35bf612dbf

- 적용 기준 asOf · 2020-12-10부터 미정까지(종료일 제외)
- 요건 ["leaseExpiryDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(기준일(평가일)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함) 그리고 (부정(["landlordNoticeDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [leaseExpiryDate 기준 6~2개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~2개월 전 거절·변경 통지 (landlordNotifiedIn6To2Months)]) 그리고 부정(임차인 만료 2개월 전 통지 (tenantNotifiedBefore2Months))))], 그 밖에는 [(부정(["landlordNoticeDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [leaseExpiryDate 기준 6~2개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~2개월 전 거절·변경 통지 (landlordNotifiedIn6To2Months)]) 그리고 부정(임차인 만료 2개월 전 통지 (tenantNotifiedBefore2Months)))]
- 예외 (overdueRentMonths(months) ≥ 2(months) 또는 미결 판단 임차인으로서의 의무를 현저히 위반한 경우 (HL-SLOT-6-3-MATERIAL-BREACH · highProbability · 부담 landlord))
- 시간 효과 leaseExpiryDate 기준 6~2개월 전 구간에 landlordNoticeDate 발생(평가일까지)
- 도출 제도적 사실 implied_lease_renewal(tenant, landlord, house)
- 간주 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다
- 공통 원문 사유 제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외
- 해석 선택 [modelingAssumption] 그 기간이 끝난 때 → 만료일이 있으면 다음 날부터, 없으면 통지기간 경과를 전제로 한 요약 입력 사용 (날짜 단위에서 만료 전 의제 방지)
- 대조 항목 ‘다시 임대차한 것으로 본다’ → `/conclusions/0/args/0` = `implied_lease_renewal` · 검토 대기
- 대조 항목 ‘그 기간이 끝난 때’ → `/pre/args/1/args/0/args/0/nextDay/keys/0` = `leaseExpiryDate` · 검토 대기

## RULE-HL-6-2 · 제6조 제2항 — 묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항)

> 제1항의 경우 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6-2 · SHA-256 415aae597a1feef45cd367ebdf94d3f9b3f85da934a0ef37b1ce6c9682364df0

- 적용 기준 asOf · 2020-12-10부터 미정까지(종료일 제외)
- 요건 ["leaseExpiryDate","HL-SLOT-6-3-MATERIAL-BREACH","landlordNoticeDate","landlordNotifiedIn6To2Months","tenantNotifiedBefore2Months","overdueRentMonths"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [제도적 사실 implied_lease_renewal(tenant, landlord, house)], 그 밖에는 [(제도적 사실 implied_lease_renewal(tenant, landlord, house) 또는 제6조 제1항에 따른 묵시적 갱신 성립 (renewedByImpliedRenewal))]
- 예외 없음
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 implied_renewal_two_year_term
- 간주 제1항의 경우 임대차의 존속기간은 2년으로 본다
- 대조 항목 ‘존속기간은 2년’ → `/temporal/duration/months` = `24` · 검토 대기

## RULE-HL-6_2-1 · 제6조의2 제1항·제2항 — 묵시적 갱신 후 해지 효력 발생

> ① 제6조제1항에 따라 계약이 갱신된 경우 같은 조 제2항에도 불구하고 임차인은 언제든지 임대인에게 계약해지를 통지할 수 있다. ② 제1항에 따른 해지는 임대인이 그 통지를 받은 날부터 3개월이 지나면 그 효력이 발생한다.

원문 HL-ART-6_2-1-2 · SHA-256 8396a752d4d5d159db97c08f27de0d70e434c1c94020b1e012979974ceef14f1

- 적용 기준 terminationNoticeReceiptDate · 2008-03-21부터 미정까지(종료일 제외)
- 요건 (["leaseExpiryDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(RULE-HL-6_2-NOTICE의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination) 그리고 기준일(terminationNoticeReceiptDate)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함))], 그 밖에는 [RULE-HL-6_2-NOTICE의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination)] [renewal] 그리고 (임차인의 계약해지 통지 임대인 도달 (tenantSentTerminationNotice) 그리고 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)))
- 예외 없음
- 시간 효과 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)
- 상태 전이 RULE-HL-6_2-NOTICE의 권능으로 tenant → landlord · 대상 house · 관할 KR · 행위 notify_lease_termination (tenantSentTerminationNotice) · terminationNoticeReceiptDate부터 3개월 · 관찰 leaseEnded · 적법성 미지정
- 도출 제도적 사실 renewed_lease_terminated(tenant, landlord, house)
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

- 적용 기준 asOf · 2008-03-21부터 미정까지(종료일 제외)
- 요건 ["leaseExpiryDate","HL-SLOT-6-3-MATERIAL-BREACH","landlordNoticeDate","landlordNotifiedIn6To2Months","tenantNotifiedBefore2Months","overdueRentMonths"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [제도적 사실 implied_lease_renewal(tenant, landlord, house)], 그 밖에는 [(제도적 사실 implied_lease_renewal(tenant, landlord, house) 또는 제6조 제1항에 따른 묵시적 갱신 성립 (renewedByImpliedRenewal))]
- 예외 없음
- 도출 지위 권능 · tenant → landlord · 작위 notify_lease_termination
- 공통 원문 사유 공통 원문 중 제1항 통지 권능. 효력 발생은 별도 요건
- 대조 항목 ‘언제든지’ → `/effect/action` = `notify_lease_termination` · 검토 대기

## RULE-HL-6_3-1 · 제6조의3 제1항·제2항 — 계약갱신요구권 (1회 한정 형성권 + 9개 한정열거 거절사유 단서)

> ① 제6조에도 불구하고 임대인은 임차인이 제6조제1항 전단의 기간 이내에 계약갱신을 요구할 경우 정당한 사유 없이 거절하지 못한다. 다만, 다음 각 호의 어느 하나에 해당하는 경우에는 그러하지 아니하다. 1. 임차인이 2기의 차임액에 해당하는 금액에 이르도록 차임을 연체한 사실이 있는 경우 2. 임차인이 거짓이나 그 밖의 부정한 방법으로 임차한 경우 3. 서로 합의하여 임대인이 임차인에게 상당한 보상을 제공한 경우 4. 임차인이 임대인의 동의 없이 목적 주택의 전부 또는 일부를 전대한 경우 5. 임차인이 임차한 주택의 전부 또는 일부를 고의나 중대한 과실로 파손한 경우 6. 임차한 주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못할 경우 7. 임대인이 다음 각 목의 어느 하나에 해당하는 사유로 목적 주택의 전부 또는 대부분을 철거하거나 재건축하기 위하여 목적 주택의 점유를 회복할 필요가 있는 경우 가. 임대차계약 체결 당시 공사시기 및 소요기간 등을 포함한 철거 또는 재건축 계획을 임차인에게 구체적으로 고지하고 그 계획에 따르는 경우 나. 건물이 노후ㆍ훼손 또는 일부 멸실되는 등 안전사고의 우려가 있는 경우 다. 다른 법령에 따라 철거 또는 재건축이 이루어지는 경우 8. 임대인(임대인의 직계존속ㆍ직계비속을 포함한다)이 목적 주택에 실제 거주하려는 경우 9. 그 밖에 임차인이 임차인으로서의 의무를 현저히 위반하거나 임대차를 계속하기 어려운 중대한 사유가 있는 경우 ② 임차인은 제1항에 따른 계약갱신요구권을 1회에 한하여 행사할 수 있다. 이 경우 갱신되는 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6_3-1-2 · SHA-256 de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0

- 적용 기준 asOf · 2020-07-31부터 미정까지(종료일 제외)
- 요건 (["leaseExpiryDate","renewalDemandDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 그리고 (renewalUsedCount(scalar) < 1(scalar) 그리고 임차인 계약갱신 요구 행사 (tenantDemandedRenewal)))
- 예외 (overdueRentMonths(months) ≥ 2(months) 또는 (2호: 거짓·부정 임차 (fraudulentLease) 또는 (3호: 합의 상당 보상 제공 (agreedCompensation) 또는 (4호: 무단 전대 (unauthorizedSublease) 또는 (5호: 고의·중과실 파손 (grossNegligenceDamage) 또는 (6호: 목적물 멸실 (housingDestroyed) 또는 (7호: 적법 철거·재건축 (demolitionOrReconstruction) 또는 (미결 판단 임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우 (HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE · highProbability · 부담 landlord) 또는 미결 판단 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유 (HL-SLOT-6_3-1-9-SERIOUS-REASON · highProbability · 부담 landlord)))))))))
- 시간 효과 leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)
- 도출 지위 권능 · tenant → landlord · 작위 renew_lease_for_two_years_once (maxUses=1, durationYears=2)
- 공통 원문 사유 제6조의3 제1항(계약갱신요구권·9개 한정열거 거절사유)과 제2항(1회 행사 한도·2년 존속)은 단일 계약갱신 형성권의 요건과 행사 한도
- 적용 배제 RULE-HL-6-1 · notwithstandingClause
- 대조 항목 ‘1회’ → `/effect/qualifiers/0/1` = `1` · 검토 대기

## RULE-HL-6_3-4 · 제6조의3 제4항 — 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항)

> 제1항에 따라 갱신되는 임대차의 해지에 관하여는 제6조의2를 준용한다.

원문 HL-ART-6_3-4 · SHA-256 c7de572979dc5a10d497e045b258372547e99f7b634dc503a06e8c718ac8c404

- 적용 기준 asOf · 2020-07-31부터 미정까지(종료일 제외)
- 요건 제6조의3 제1항 계약갱신요구권 행사로 갱신된 임대차 (renewedByDemand)
- 예외 없음
- 준용 권능 취득 사건 renewalDemandDate
- 도출 지위 권능 · tenant → landlord · 작위 notify_lease_termination
- 해석 선택 [modelingAssumption] 제1항에 따라 갱신되는 임대차 → 갱신요구일이 명시되면 그날부터 도달한 해지 통지만 허용하고, 없으면 갱신 관찰에 의존 (일 단위 입력에서 후발 요구를 앞선 통지의 근거로 삼지 않음)
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-HL-6_2-1` · 검토 대기
- 대조 항목 ‘임대차의 해지에 관하여는’ → `/conclusions/0/args/0/action` = `notify_lease_termination` · 검토 대기
- 대조 항목 ‘제1항에 따라 갱신되는 임대차’ → `/adaptedGrantEvent` = `renewalDemandDate` · 검토 대기

## RULE-HL-6_3-5 · 제6조의3 제5항·제6항 — 제3자 임대에 따른 손해배상 책임

> ⑤ 임대인이 제1항제8호의 사유로 갱신을 거절하였음에도 불구하고 갱신요구가 거절되지 아니하였더라면 갱신되었을 기간이 만료되기 전에 정당한 사유 없이 제3자에게 목적 주택을 임대한 경우 임대인은 갱신거절로 인하여 임차인이 입은 손해를 배상하여야 한다. ⑥ 제5항에 따른 손해배상액은 거절 당시 당사자 간에 손해배상액의 예정에 관한 합의가 이루어지지 않는 한 다음 각 호의 금액 중 큰 금액으로 한다. 1. 갱신거절 당시 월차임(차임 외에 보증금이 있는 경우에는 그 보증금을 제7조의2 각 호 중 낮은 비율에 따라 월 단위의 차임으로 전환한 금액을 포함한다. 이하 환산월차임이라 한다)의 3개월분에 해당하는 금액 2. 임대인이 제3자에게 임대하여 얻은 환산월차임과 갱신거절 당시 환산월차임 간 차액의 2년분에 해당하는 금액 3. 제1항제8호의 사유로 인한 갱신거절로 인하여 임차인이 입은 손해액

원문 HL-ART-6_3-5-6 · SHA-256 cee6108bb9b2fe4e782b7775cf79e72b6bd79dbb15fd7ca285805347daf2f424

- 적용 기준 asOf · 2020-07-31부터 미정까지(종료일 제외)
- 요건 (제6조의3 제1항 제8호 실거주 사유로 거절 (refusedUnderActualResidence) 그리고 갱신되었을 2년 기간 만료 전 제3자 임대 (leasedToThirdPartyBefore2Years))
- 예외 미결 판단 실거주 거절 후 제3자 임대에 대한 정당한 사유 (HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY · highProbability · 부담 landlord)
- 도출 지위 의무 · landlord → tenant · 작위 pay_renewal_refusal_damages
- 도출 제도적 사실 damages_liability(tenant, landlord)
- 공통 원문 사유 제5항 책임과 제6항 산정의 공통 원문 레코드. 산정은 별도 규칙으로 분리
- 대조 항목 ‘손해를 배상’ → `/effect/action` = `pay_renewal_refusal_damages` · 검토 대기

## RULE-HL-6_3-6 · 제6조의3 제5항·제6항 — 손해배상액 예정 합의 부재 시 법정 산정

> ⑤ 임대인이 제1항제8호의 사유로 갱신을 거절하였음에도 불구하고 갱신요구가 거절되지 아니하였더라면 갱신되었을 기간이 만료되기 전에 정당한 사유 없이 제3자에게 목적 주택을 임대한 경우 임대인은 갱신거절로 인하여 임차인이 입은 손해를 배상하여야 한다. ⑥ 제5항에 따른 손해배상액은 거절 당시 당사자 간에 손해배상액의 예정에 관한 합의가 이루어지지 않는 한 다음 각 호의 금액 중 큰 금액으로 한다. 1. 갱신거절 당시 월차임(차임 외에 보증금이 있는 경우에는 그 보증금을 제7조의2 각 호 중 낮은 비율에 따라 월 단위의 차임으로 전환한 금액을 포함한다. 이하 환산월차임이라 한다)의 3개월분에 해당하는 금액 2. 임대인이 제3자에게 임대하여 얻은 환산월차임과 갱신거절 당시 환산월차임 간 차액의 2년분에 해당하는 금액 3. 제1항제8호의 사유로 인한 갱신거절로 인하여 임차인이 입은 손해액

원문 HL-ART-6_3-5-6 · SHA-256 cee6108bb9b2fe4e782b7775cf79e72b6bd79dbb15fd7ca285805347daf2f424

- 적용 기준 asOf · 2020-07-31부터 미정까지(종료일 제외)
- 요건 (제도적 사실 damages_liability(tenant, landlord) 그리고 부정(거절 당시 손해배상액의 예정에 관한 합의 (damagesAgreedAtRefusal)))
- 예외 없음
- 도출 지위 청구권 · tenant → landlord · 작위 pay_statutory_max_three_formula_damages
- 산식 statutoryDamagesWon = 최댓값(monthlyConvertedRentWon(won) × 3, 최댓값(최댓값(0(won), thirdPartyMonthlyRentDiffWon(won)) × 24, 최댓값(0(won), actualDamagesWon(won))))
- 공통 원문 사유 공통 원문 중 제6항의 금액 결정만 담당
- 해석 선택 [modelingAssumption] 합의가 이루어지지 않는 한 → 합의 부재 확인 시 법정 산식 적용 (책임 성립과 액수 산정 분리)
- 대조 항목 ‘합의가 이루어지지 않는 한’ → `/pre/args/1/args/0/args/0` = `damagesAgreedAtRefusal` · 검토 대기
- 대조 항목 ‘큰 금액’ → `/outputs/statutoryDamagesWon/op` = `max` · 검토 대기
- 대조 항목 ‘합의가 이루어지지 않는 한’ → `/pre/args/1/op` = `not` · 검토 대기

## RULE-HL-7-1 · 제7조 제1항·제2항 — 차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한)

> ① 당사자는 약정한 차임이나 보증금이 임차주택에 관한 조세, 공과금, 그 밖의 부담의 증감이나 경제사정의 변동으로 인하여 적절하지 아니하게 된 때에는 장래에 대하여 그 증감을 청구할 수 있다. 이 경우 증액청구는 임대차계약 또는 약정한 차임이나 보증금의 증액이 있은 후 1년 이내에는 하지 못한다. ② 제1항에 따른 증액청구는 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다. 다만, 특별시ㆍ광역시ㆍ특별자치시ㆍ도 및 특별자치도는 관할 구역 내의 지역별 임대차 시장 여건 등을 고려하여 본문의 범위에서 증액청구의 상한을 조례로 달리 정할 수 있다.

원문 HL-ART-7-1-2 · SHA-256 20b17332af7eb65d7ffb97fa0f15e412f6402a86c0649751d6a8810f39745ee9

- 적용 기준 asOf · 2020-07-31부터 미정까지(종료일 제외)
- 요건 ((미결 판단 조세·공과금·경제사정 변동으로 약정 차임·보증금이 적절하지 아니하게 된 때 (HL-SLOT-7-1-INAPPROPRIATE-RENT · highProbability · 부담 $proponent) 그리고 ["lastRentAgreementOrIncreaseDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [lastRentAgreementOrIncreaseDate부터 12개월 경과 (초일 불산입)], 그 밖에는 [monthsSinceLastIncrease(months) ≥ 12(months)]) 그리고 ["currentRentWon","requestedRentWon"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(requestedRentWon(won) ≥ currentRentWon(won) 그리고 requestedRentWon(won) ≤ (currentRentWon(won) + localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간))], 그 밖에는 [(requestedIncreaseRatioPct(scalar) ≥ 0(scalar) 그리고 requestedIncreaseRatioPct(scalar) × 100bp ≤ localOrdinanceCapBps 부재 확인 시 500(bps), 존재 시 최솟값(500(bps), localOrdinanceCapBps(bps)), 미입력 시 두 값의 구간)])
- 예외 없음
- 시간 효과 lastRentAgreementOrIncreaseDate부터 12개월 경과 (초일 불산입)
- 도출 지위 권능 · landlord → tenant · 작위 increase_rent_within_5_percent_cap (maxFractionDenominator=20, waitYears=1)
- 산식 maxRentAfterIncreaseWon = (currentRentWon(won) + localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간)
- 산식 maxRentIncreaseWon = localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간
- 공통 원문 사유 제7조 제1항(증액청구권·1년 제한)과 제2항(20분의 1 법정 상한 및 시·도 조례 하향 상한)은 단일 증액 형성권의 요건과 정량 한도
- 해석 선택 [modelingAssumption] 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다 → 원 단위 미만 버림(divFloor)을 상한으로 채택하고, 시·도 조례 상한(bps)이 있으면 법정 5% 범위 내에서 하향 캡 적용 (상한 '초과 금지' 문언과 제2항 단서('본문의 범위에서 조례로 달리 정할 수 있다')를 정수 연산으로 정확히 반영)
- 대조 항목 ‘20분의 1’ → `/outputs/maxRentIncreaseWon/args/1/args/1` = `20` · 검토 대기

## RULE-HL-7-1-REDUCE · 제7조 제1항·제2항 — 차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용)

> ① 당사자는 약정한 차임이나 보증금이 임차주택에 관한 조세, 공과금, 그 밖의 부담의 증감이나 경제사정의 변동으로 인하여 적절하지 아니하게 된 때에는 장래에 대하여 그 증감을 청구할 수 있다. 이 경우 증액청구는 임대차계약 또는 약정한 차임이나 보증금의 증액이 있은 후 1년 이내에는 하지 못한다. ② 제1항에 따른 증액청구는 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다. 다만, 특별시ㆍ광역시ㆍ특별자치시ㆍ도 및 특별자치도는 관할 구역 내의 지역별 임대차 시장 여건 등을 고려하여 본문의 범위에서 증액청구의 상한을 조례로 달리 정할 수 있다.

원문 HL-ART-7-1-2 · SHA-256 20b17332af7eb65d7ffb97fa0f15e412f6402a86c0649751d6a8810f39745ee9

- 적용 기준 asOf · 2020-07-31부터 미정까지(종료일 제외)
- 요건 (미결 판단 조세·공과금·경제사정 변동으로 약정 차임·보증금이 적절하지 아니하게 된 때 (HL-SLOT-7-1-INAPPROPRIATE-RENT · highProbability · 부담 $proponent) 그리고 장래 차임·보증금 감액 청구 의사표시 (requestingRentReduction))
- 예외 없음
- 도출 지위 권능 · tenant → landlord · 작위 reduce_rent_or_deposit
- 공통 원문 사유 제7조 제1항 전단의 양당사자 증감청구권 중 제1항 후단(1년 제한)과 제2항(5% 상한)이 적용되지 않는 감액청구권을 증액청구권과 분리 모델링
- 대조 항목 ‘증감’ → `/effect/action` = `reduce_rent_or_deposit` · 검토 대기

## RULE-HL-8-1 · 제8조 제1항·제3항 — 소액임차인 최우선변제권 (대통령령 위임 근거 조항)

> ① 임차인은 보증금 중 일정액을 다른 담보물권자보다 우선하여 변제받을 권리가 있다. 이 경우 임차인은 주택에 대한 경매신청의 등기 전에 제3조제1항의 요건을 갖추어야 한다. ③ 제1항에 따라 우선변제를 받을 임차인 및 보증금 중 일정액의 범위와 기준은 제8조의2에 따른 주택임대차위원회의 심의를 거쳐 대통령령으로 정한다. 다만, 보증금 중 일정액의 범위와 기준은 주택가액(대지의 가액을 포함한다)의 2분의 1을 넘지 못한다.

원문 HL-ART-8-1-3 · SHA-256 61611c4b159c0ed174c7bbe5e98ac60dd46cefa0e7f611c9ae404d8e646abb6e

- 적용 기준 asOf · 2015-01-06부터 미정까지(종료일 제외)
- 요건 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 ["depositWon","region","earliestMortgageDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [제도적 사실 decree_threshold_met(tenant, house)], 그 밖에는 [정량 입력 부재 시에만 제공된 기준 판단 사용 (withinDecreeSmallTenantThreshold)])
- 예외 제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제 (subsequentToLeaseholdRegOrder)
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 공통 원문 사유 제8조 제1항(소액임차인 최우선변제권)과 제3항(범위·기준 대통령령 위임 근거)은 단일 모법 수권 규범
- 대조 항목 ‘우선하여 변제’ → `/effect/action` = `super_priority_deposit_repayment` · 검토 대기

## RULE-HL-10 · 제10조 — 편면적 강행규정 (임차인 불리 위법 약정 부분 무효)

> 이 법에 위반된 약정으로서 임차인에게 불리한 것은 그 효력이 없다.

원문 HL-ART-10 · SHA-256 31024732e84d0b5e335a91aee7511125f6c14095487ce8a93c046ce11e4cf6e4

- 적용 기준 asOf · 2008-03-21부터 미정까지(종료일 제외)
- 요건 (주택임대차보호법 위반 약정 (clauseViolatesHousingLeaseAct) 그리고 임차인에게 불리한 약정 (clauseUnfavorableToTenant))
- 예외 없음
- 도출 지위 무권능 · landlord → tenant · 작위 enforce_tenant_unfavorable_waiver
- 도출 법률행위 효력 tenant_unfavorable_waiver · void
- 대조 항목 ‘효력이 없다’ → `/validity` = `LexKernel.LegalValidity.void` · 검토 대기

## RULE-HL-6_3-4-DERIVED · 제6조의3 제4항 — 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항) (준용 전개)

> 제1항에 따라 갱신되는 임대차의 해지에 관하여는 제6조의2를 준용한다.

원문 HL-ART-6_3-4 · SHA-256 c7de572979dc5a10d497e045b258372547e99f7b634dc503a06e8c718ac8c404

- 적용 기준 terminationNoticeReceiptDate · 2020-07-31부터 미정까지(종료일 제외)
- 요건 (["renewalDemandDate"] 중 하나라도 제공되거나 주 분기의 판단에 합의가 있으면 [(RULE-HL-6_3-4의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination) 그리고 renewalDemandDate이(가) terminationNoticeReceiptDate 당일 또는 그 이전)], 그 밖에는 [RULE-HL-6_3-4의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination)] 그리고 (임차인의 계약해지 통지 임대인 도달 (tenantSentTerminationNotice) 그리고 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)))
- 예외 없음
- 시간 효과 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)
- 상태 전이 RULE-HL-6_3-4의 권능으로 tenant → landlord · 대상 house · 관할 KR · 행위 notify_lease_termination (tenantSentTerminationNotice) · terminationNoticeReceiptDate부터 3개월 · 관찰 leaseEnded · 적법성 미지정
- 도출 제도적 사실 renewed_lease_terminated(tenant, landlord, house)
- 원규칙 RULE-HL-6_2-1
- 적용 배제 RULE-HL-6_3-1 · notwithstandingClause
- 해석 선택 [modelingAssumption] 통지를 받은 날부터 → 해지 효력 규칙은 도달일에 시행 중인 조문을 적용 (도달 후 시행된 권능을 앞선 통지에 소급 적용하지 않음)
- 해석 선택 [modelingAssumption] 해지 → 당사자와 목적 주택이 같은 임대차의 종료 근거로만 사용 (같은 사건의 종료 요건을 연결하고 별도 원인으로 끝난 경우도 보존)
- 해석 선택 [modelingAssumption] 계약이 갱신된 경우 → 묵시적 갱신의 만료일이 주어지면 도달일에 갱신이 이미 성립해야 함 (통지 권능과 행사 결과의 시점 구별)
- 해석 선택 [modelingAssumption] 통지를 받은 날부터 3개월이 지나면 → 민법 제157조(초일 불산입)·제160조(역법 월 계산) 적용, 제161조 공휴일 연장 미적용 (90일 근사 대신 민법 일반 기간 계산 규정을 적용한 기저 형식화 선택)
- 대조 항목 ‘준용한다’ → `/transition/power` = `RULE-HL-6_3-4` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-HL-6_2-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0/elapsed/months` = `3` · 검토 대기
- 대조 항목 ‘임대차의 해지에 관하여는’ → `/conclusions/0/args/0` = `renewed_lease_terminated` · 검토 대기

# 주택임대차보호법 시행령 (제10조·제11조) 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-HL-DEC-11-2023 · 제10조·제11조 (2023.2.21. 시행) — 시행령 제11조 지역별 보증금 기준 충족

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천800만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천800만원 4. 그 밖의 지역: 2천500만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억6천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억4천500만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 8천500만원 4. 그 밖의 지역: 7천500만원

원문 HL-DEC-10-11-2023 · SHA-256 6189b6b24858a76d8942d052f8fdd9329cec06235a0ff6f222bf7fedd98d10b9

- 적용 기준 earliestMortgageDate · 2023-02-21부터 미정까지(종료일 제외)
- 요건 depositWon(won) ≤ 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (지역 region, 기준일 earliestMortgageDate)
- 예외 없음
- 도출 제도적 사실 decree_threshold_met(tenant, house)
- 위임 근거 {"parentId":"RULE-HL-8-1","scope":"임차인 및 보증금 중 일정액의 범위와 기준","subject":"smallTenantDeposit"}
- 공통 원문 사유 제10조와 제11조가 함께 수록된 버전별 원문에서 제11조의 보증금 기준만 판단함
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘보증금이 다음 각 호의 구분에 의한 금액 이하’ → `/pre/args/2/args/1` = `maxDepositWon` · 검토 대기

## RULE-HL-DEC-11-2021 · 제10조·제11조 (2021.5.11. 시행) — 시행령 제11조 지역별 보증금 기준 충족

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천300만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천300만원 4. 그 밖의 지역: 2천만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억3천만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 7천만원 4. 그 밖의 지역: 6천만원

원문 HL-DEC-10-11-2021 · SHA-256 07d6d79656730ff5b1f7b017349ea0d255983ae7c7325ba7a50698983f486a32

- 적용 기준 earliestMortgageDate · 2021-05-11부터 2023-02-21까지(종료일 제외)
- 요건 depositWon(won) ≤ 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (지역 region, 기준일 earliestMortgageDate)
- 예외 없음
- 도출 제도적 사실 decree_threshold_met(tenant, house)
- 위임 근거 {"parentId":"RULE-HL-8-1","scope":"임차인 및 보증금 중 일정액의 범위와 기준","subject":"smallTenantDeposit"}
- 공통 원문 사유 제10조와 제11조가 함께 수록된 버전별 원문에서 제11조의 보증금 기준만 판단함
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘보증금이 다음 각 호의 구분에 의한 금액 이하’ → `/pre/args/2/args/1` = `maxDepositWon` · 검토 대기

## RULE-HL-DEC-10-11-2023 · 제10조·제11조 (2023.2.21. 시행) — 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행)

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천800만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천800만원 4. 그 밖의 지역: 2천500만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억6천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억4천500만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 8천500만원 4. 그 밖의 지역: 7천500만원

원문 HL-DEC-10-11-2023 · SHA-256 6189b6b24858a76d8942d052f8fdd9329cec06235a0ff6f222bf7fedd98d10b9

- 적용 기준 earliestMortgageDate · 2023-02-21부터 미정까지(종료일 제외)
- 요건 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 제도적 사실 decree_threshold_met(tenant, house))
- 예외 제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제 (subsequentToLeaseholdRegOrder)
- 배분 단위 동일 tenant 또는 동일 household · 합산 depositWon · 공통 사실 ["region","houseValueWon"] · 공통 사건 ["earliestMortgageDate"]
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2023-02-21)
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 산식 halfHouseValueCapWon = ⌊houseValueWon(won) / 2⌋
- 산식 maxDepositThresholdWon = 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (지역 region, 기준일 earliestMortgageDate)
- 산식 maxProtectedCapWon = 표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (지역 region, 기준일 earliestMortgageDate)
- 산식 protectedAmountWon = 최솟값(depositWon(won), 최솟값(표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (지역 region, 기준일 earliestMortgageDate), ⌊houseValueWon(won) / 2⌋))
- 위임 근거 {"parentId":"RULE-HL-8-1","scope":"임차인 및 보증금 중 일정액의 범위와 기준","subject":"smallTenantDeposit"}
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

- 적용 기준 earliestMortgageDate · 2021-05-11부터 2023-02-21까지(종료일 제외)
- 요건 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 제도적 사실 decree_threshold_met(tenant, house))
- 예외 제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제 (subsequentToLeaseholdRegOrder)
- 배분 단위 동일 tenant 또는 동일 household · 합산 depositWon · 공통 사실 ["region","houseValueWon"] · 공통 사건 ["earliestMortgageDate"]
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2021-05-11)
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 산식 halfHouseValueCapWon = ⌊houseValueWon(won) / 2⌋
- 산식 maxDepositThresholdWon = 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (지역 region, 기준일 earliestMortgageDate)
- 산식 maxProtectedCapWon = 표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (지역 region, 기준일 earliestMortgageDate)
- 산식 protectedAmountWon = 최솟값(depositWon(won), 최솟값(표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (지역 region, 기준일 earliestMortgageDate), ⌊houseValueWon(won) / 2⌋))
- 위임 근거 {"parentId":"RULE-HL-8-1","scope":"임차인 및 보증금 중 일정액의 범위와 기준","subject":"smallTenantDeposit"}
- 공통 원문 사유 제10조 제4항의 배분 단위를 먼저 정하고 제1항·제2항의 금액과 제3항의 공동 상한을 같은 단위에 적용하므로 합산 계획과 금액 산식을 연결함. 제11조 금액 기준은 독립 판단으로 참조함
- 해석 선택 [modelingAssumption] 가정공동생활을 하는 경우 → 같은 주택의 동일 임차인 또는 동일 공동생활 식별자별로 보증금을 합산한 뒤 제11조 기준을 적용 (공동생활 여부는 입력으로 받으며 명시적 미정은 가능한 합산 범위로 보존함. 역할 생략은 관계별 독립 식별자로 처리)
- 해석 선택 [modelingAssumption] 주택가액의 2분의 1 → 원 미만 버림 (정수 원 단위 상한을 넘지 않도록 함)
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘주택가액의 2분의 1’ → `/outputs/halfHouseValueCapWon/args/1` = `2` · 검토 대기
- 대조 항목 ‘가정공동생활을 하는 경우’ → `/grouping/groupRole` = `household` · 검토 대기
- 대조 항목 ‘각 보증금을 합산한다’ → `/grouping/sumKey` = `depositWon` · 검토 대기

## 지역별 기준표 HL-DEC-SUPER-PRIORITY

- 2023-02-21 [["region","seoul"]] {"maxDepositWon":165000000,"maxProtectedWon":55000000}원
- 2023-02-21 [["region","metroOvercrowded"]] {"maxDepositWon":145000000,"maxProtectedWon":48000000}원
- 2023-02-21 [["region","metroCityEtc"]] {"maxDepositWon":85000000,"maxProtectedWon":28000000}원
- 2023-02-21 [["region","other"]] {"maxDepositWon":75000000,"maxProtectedWon":25000000}원
- 2021-05-11 [["region","seoul"]] {"maxDepositWon":150000000,"maxProtectedWon":50000000}원
- 2021-05-11 [["region","metroOvercrowded"]] {"maxDepositWon":130000000,"maxProtectedWon":43000000}원
- 2021-05-11 [["region","metroCityEtc"]] {"maxDepositWon":70000000,"maxProtectedWon":23000000}원
- 2021-05-11 [["region","other"]] {"maxDepositWon":60000000,"maxProtectedWon":20000000}원
