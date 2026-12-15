# 주택임대차에서 같은 표현을 구별하는 기준

[법률 원문과 판본](../../src/laws/statutes/housing_lease/source_texts.json)에 연결한 [규칙](../../lean/LexKernel/Laws/Statutes/HousingLease.lean)은 한 사건에서 심사 대상 임차인 한 명과 임대차 한 건을 전제한다. [공통 관찰](../../lean/LexKernel/Laws/Statutes/HousingLease/Observations.lean)은 이 범위 안에서만 공유한다. 다른 임대차의 자료를 같은 입력에 섞지 않는다. [사례](../../tests/vectors/housing_lease.json)와 [경계 검사](../../tests/housing-context.test.mjs)에서 아래 구분을 확인할 수 있다.

## 보호법 적용 전제와 임대차의 근거

[주택임대차보호법 제2조·제11조](https://www.law.go.kr/LSW/lsInfoP.do?lsId=001248)의 [적용범위](../../lean/LexKernel/Laws/Statutes/HousingLease/Scope.lean)는 [별도 사례](../../tests/housing-scope.test.mjs)로 검증한다. 기존 API에서는 적용 대상 주택임대차 사건을 전제한다. 별도 자료가 전혀 없으면 이 전제로 개별 조항만 평가하며, 임대차 성립 자체를 확정하지 않는다.

- `agreedUseAndProfit`이나 `agreedRentPayment` 중 하나라도 입력하면 해당 주택과 당사자에 관한 민법 제618조의 성립 판단을 읽는다. 미비한 약정 자료나 약정 부인을 종전 전제로 대체하지 않는다.
- `existingHousingLease`는 동일한 주택과 당사자 사이에 이미 성립한 임대차에 관한 별도 근거다. 예를 들어 승계 전의 임대차와 새 약정의 성립 여부는 다를 수 있다. 두 경로를 함께 입력하면 `HL-IC-ART2-CHECK-LEASE-BASIS`가 자료의 관계를 점검하도록 표시한다.
- `HL-SLOT-2-RESIDENTIAL`은 일부 겸용을 포함한 주거용 여부, `HL-SLOT-11-TEMPORARY`는 일시사용 목적이 명백한지를 심사한다. 점유 상태와 계약 목적 등 기초자료의 증명과 그 법적 분류를 구별한다. 두 항목은 근거와 이유를 적은 `assessment`로 받으며 제11조의 명백성을 특정 증명도로 치환하지 않는다. 용도 심사는 평가의 유무로 시작하지 않는다. 두 평가 중 하나라도 제출하는 경우 [선택 심사](epistemic-semantics.md)에 해당 질문을 지정한다. 기존 사실 표시 `housingUseDisputed: true`도 같은 심사를 연다. 기간이 짧다는 사정만으로 제외 사유를 인정하지 않는다. `undecided`는 평가를 제공하지 않은 것과 같으므로 용도가 쟁점이면 예를 들어 `"inquiries":["HL-SLOT-2-RESIDENTIAL"]`로 심사를 요청한다. 이때 두 항목 모두 심사한다. 이 심사 안에서만 주거용 부인이나 일시사용 인정이 개별 보호 조항의 결과를 바꿀 수 있다.
- 제6조의3 제5항의 실거주 거절 관찰 역시 명시한 요구의 시점·행사 여부·횟수와 양립해야 한다. 적용범위는 시행령의 보호액 청구에도 필요하다. 보증금 액수가 기준을 충족하는지에 관한 수치 비교는 별도 결론이다.

## 2020년 두 개정의 적용례

[법률 제17470호 부칙 제2조와 제17363호 부칙 제2조](https://www.law.go.kr/lsInfoP.do?lsiSeq=249999)의 적용일은 서로 다르다. [종전 제6조](https://www.law.go.kr/lsInfoP.do?efYd=20181016&lsiSeq=204770)는 2018년 10월 16일 시행본부터 수록했다. [적용례 규칙](../../lean/LexKernel/Laws/Statutes/HousingLease/Transition.lean)은 다음 입력을 함께 본다.

- `leaseAgreementOrRenewalDate`는 이번에 만료되는 계약의 체결일 또는 그 기간을 정한 마지막 갱신일이다. `renewalDemandDate`는 다음 기간을 위한 갱신요구가 임대인에게 도달한 날이다. 2020년 7월 31일 전 도달에는 신설한 제6조의3 제1항을 선택하지 않는다. 존속 계약에도 신법이 적용된다고 해서 시행 전 요구가 소급해 효력을 얻는 것은 아니다.
- 7월 31일 전 체결한 계약은 시행 당시 존속 여부를 `leaseContinuingAt17470`으로 받는다. 이 관찰을 생략한 경우에만 예정 만료일까지 존속을 가정한다. 예정 만료일을 함께 입력하면 둘의 시점을 확인하도록 `HL-IC-17470-CHECK-CONTINUATION`이 표시된다. 미존속이라는 명시적 자료를 장래 만료일로 덮지 않는다. 시행 전 갱신거절 `landlordRefusedBefore17470`과 제3자 계약 `thirdPartyLeaseBefore17470`이 모두 확인되면 해당 개정 제6조의3과 제7조의 적용을 배제한다. 계약일과 이 적용례에 관한 자료가 모두 생략된 기존 입력은 적용 대상인 임대차라는 전제를 유지한다.
- 2020년 12월 10일부터 체결하거나 갱신한 계약은 만료 6개월 전부터 2개월 전까지, 종전 계약은 6개월 전부터 1개월 전까지다. 두 기간이 겹치는 구간은 계약일이 없어도 판정할 수 있다. 시행 이후 마지막 한 달의 차이가 쟁점이면 계약일을 모르는 경우 미정이다. 날짜 대신 개월 수만 주면 조회일 기준의 요구로 본다.
- 묵시적 갱신에는 종전 계약용 `landlordNotifiedIn6To1Months`, `tenantNotifiedBefore1Month`를 따로 둔다. `landlordNoticeDate`가 있으면 해당 판본의 통지기간을 날짜로 계산한다. 계약일을 모르는 경우에도 2020년 12월 10일 전에 이미 만료된 계약에는 한 달 전 기한이 적용된다. 시행 후에 이 사건을 조회하면 `RULE-HL-6-1-PRIOR-EXPIRY`가 만료일을 기준으로 종전 조문을 읽는다. 계약일과 종전 만료의 자료가 없을 때에는 기존 요약 입력의 조회일 판본과 `anchorDefaulted` 표시를 유지한다.

[시행 전후 사례](../../tests/housing-history.test.mjs)와 [날짜 누락 사례](../../tests/housing-partial-dates.test.mjs)에서 행사일, 계약일, 조회일이 다른 경우와 제3자 계약의 존부를 따로 검증한다.

## 요구 권능, 행사와 갱신 결과

[제6조의3](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?lsJoLnkSeq=1033932969)의 [행사와 효과](../../tests/housing-demand.test.mjs)는 한 계약 기간과 한 요구를 기준으로 평가한다.

- `RULE-HL-6_3-1-POWER`는 예정 또는 실제 도달일의 기간·횟수와 거절 사유를 심사한다. `renewalUsedCount`에는 이번 요구를 포함하지 않는다. 권능만으로 묵시적 갱신은 배제되지 않는다.
- `RULE-HL-6_3-1`은 여기에 요구 도달(`tenantDemandedRenewal`)을 더해 적법한 행사와 임대인의 거절 금지를 판단한다. 갱신 성립의 독립 관찰이 없으면 적법한 행사로 갱신을 인정한다. `RULE-HL-6_3-2`는 갱신 후 2년 존속기간, `RULE-HL-6_3-4`는 해지 통지 권능을 판단한다. 해지의 효력이 생겨도 앞선 행사가 소멸하지 않는다.
- `renewedByDemand`는 별도로 확인한 갱신 결과다. 거절 사유가 있어도 실제로 거절하지 않았을 수 있다. 다만 요구를 하지 않았거나 기간·횟수 제한을 위반한 자료가 있으면 결과 관찰만으로 갱신 효과를 내지 않는다. 갱신 부인은 행사 판단을 바꾸지 않고 갱신을 전제로 한 결론을 막는다.
- 행사와 결과를 함께 입력하면 `HL-IC-ART6_3-CHECK-OBSERVATION-DATES`가 시점 확인을 권한다. 같은 값도 표시되며 모순 확정은 아니다. 시점이 다른 자료는 각각 관찰일을 기재한다.
- 갱신 결과와 실거주 거절의 독립 관찰을 검토할 때 도달일과 만료일이 모두 있으면 날짜 계산을 우선한다. 하나라도 없고 `monthsBeforeExpiry`가 있으면 그 요약 간격의 양립 여부를 심사한다. 6개월을 넘거나 1개월 미만이면 두 판본 모두 허용하지 않는다. 이 검사는 누락된 도달일을 만들어 직접 행사를 증명하지 않는다.
- `renewedByDemand`와 `refusedUnderActualResidence`를 함께 제출하면 `HL-IC-ART6_3-CHECK-REFUSAL-AND-RENEWAL`이 표시된다. 거절 뒤 갱신되었는지, 같은 계약과 요구인지, 거절과 제3자 임대로 인한 손해가 있는지 별도로 확인한다. 이 진단은 관찰 시점이 다른 기록을 배제하거나 개별 손해의 인과관계를 확정하지 않는다.

## 누구에 관한 등기인가

[제3조의3 제5항·제6항](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?lsJoLnkSeq=1031734045)에서 같은 주택에 대한 등기가 서로 다른 임차인에게 미치는 효과를 나눈다.

| 사건의 사실 키 | 확인할 내용 |
|---|---|
| `leaseholdRegistrationCompleted` | 등기명령에 따른 임차권등기가 심사 대상 주택 또는 해당 부분에 완료되었는가 |
| `registrationNamesTenant` | 그 등기가 지금 심사 중인 임차인의 해당 임대차에 관한 것인가 |
| `isPriorRegisteredTenant` | 그 임차인이 등기 전 대항력과 우선변제권을 모두 갖고 있었는가 |
| `subsequentToLeaseholdRegOrder` | 지금 심사 중인 임차인이 그 등기 완료 후 같은 주택 또는 해당 부분을 임차했는가 |

등기 완료만으로 제5항의 신규 취득이나 유지가 확정되지 않는다. 명의인 자료가 필요하며 후속 임차인으로 확인되면 두 경로 모두 배제한다. 명의인과 후속 임차인이 동시에 참이면 후속 임차인 배제를 적용하고 입력의 일관성은 별도로 확인한다. 제6항의 최우선변제 배제는 해당 임차인이 다른 근거로 얻은 대항력을 없애지 않는다. 제8조 및 시행령은 후속 임차인이라는 관찰 자체가 등기 완료와 동일 범위라는 요건까지 포함한다고 전제한다.

두 권리의 취득 시점이 다른 경우가 남는다. 둘 다 기취득한 때에만 `isPriorRegisteredTenant`에 참을, 둘 다 없을 때에만 거짓을 준다. 한 권리만 기취득한 경우에는 이 묶음 판단을 생략하고 권리별 시점을 따로 검토한다.

## 어느 시점에 얼마를 연체했는가

[제6조 제3항](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0006&lsiSeq=276291&urlMode=lsScJoRltInfoR)은 만료 당시의 미납액을, [제6조의3 제1항 제1호](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?lsJoLnkSeq=1033932969)는 해당 임대차에서 갱신요구일까지의 연체 이력을 심사하는 방식으로 구체화했다.

- `rentPeriodsInArrearsAtExpiry`는 만료 당시 미납액에 포함되는 약정 차임의 지급기 수다.
- `maxRentPeriodsInArrearsByDemand`는 갱신요구일까지 각 시점의 미납액을 당시 약정 차임으로 환산한 지급기 수의 최댓값이다.

두 입력은 음이 아닌 정수(`scalar`)다. 한 지급기의 차임이 50만 원으로 일정할 때 99만 원은 1, 100만 원은 2를 입력한다. 석 달마다 지급하기로 했다면 한 지급기는 석 달이다. 약정 변동이나 일부 변제의 충당은 외부 확인이 필요하다. 만료 전에 완납한 사건에서 두 값이 각각 0과 2일 수 있다. 예전 `overdueRentMonths`는 전환에 필요한 시점과 금액 정보가 부족하다.

## 어떤 평가에 대한 증거인가

아래 키는 모두 [빈 평가 슬롯](../../lean/LexKernel/Laws/Statutes/HousingLease/Slots.lean)이며 `slotInputs`로 해당 평가의 증명 상태를 받는다. 종전의 참거짓 사실을 자동 전환하지 않는다. 증명책임자와 `highProbability` 기준은 절차 모형에서 택한 가정이다. 입력이 없으면 증거상 미정이다. 민사 변론종결 단계에서 주장되지 않은 항변을 처리한 결과는 달라질 수 있다.

| 종전 사실 | 새 슬롯 | 판단 범위 |
|---|---|---|
| `fraudulentLease` | `HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS`와 `HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT` | 거짓 또는 부정한 임차 방법 |
| `agreedCompensation` | `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS`와 `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT` | 합의 및 상당한 보상 제공 |
| `unauthorizedSublease` | `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS`와 `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT` | 동의 없는 전대 |
| `grossNegligenceDamage` | `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS`와 `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT` | 임차인의 고의 또는 중과실로 인한 파손 |
| `housingDestroyed` | `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS`와 `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT` | 멸실로 인한 임대차 목적 달성 불능 |
| `demolitionOrReconstruction` | `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS`와 `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT` | 해당 목의 사유와 철거·재건축을 위한 점유 회복 필요성 |
| `clauseViolatesHousingLeaseAct` | `HL-SLOT-10-CONTRARY` | 개별 약정의 법 위반 |
| `clauseUnfavorableToTenant` | `HL-SLOT-10-UNFAVORABLE-FACTS`와 `HL-SLOT-10-UNFAVORABLE-ASSESSMENT` | 같은 약정이 임차인에게 불리한지 |

제6조의3 제1항 제2~7호와 제9호는 [사실 증명과 법률 평가](assessment-migration.md)를 각각 받는다. 제8호의 거주 의사는 계속 증명 대상으로 둔다. 제10조는 적용 조항의 위반과 임차인에 대한 불리한 결과가 모두 있어야 해당 약정의 무효가 성립한다. `HL-SLOT-10-CONTRARY`에는 `kind: "assessment"`, 결론 `value`, 적용 조항 `basis`, 판단 이유 `reason`을 제출한다. 증명 정도나 입증책임으로 이 법률 판단을 대체할 수 없다. `HL-SLOT-10-UNFAVORABLE-FACTS`와 `HL-SLOT-10-UNFAVORABLE-ASSESSMENT`는 임차인에게 생기는 부담·이익과 불리성의 평가를 구분한다.

[제7조 제1항](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1031734231)에 따라 증액에 관한 변동 사실과 필요성은 `HL-SLOT-7-1-INCREASE-FACTS`와 `HL-SLOT-7-1-INCREASE-ASSESSMENT`로, 감액에 관한 변동 사실과 필요성은 `HL-SLOT-7-1-REDUCTION-FACTS`와 `HL-SLOT-7-1-REDUCTION-ASSESSMENT`으로 받는다. 종전 `HL-SLOT-7-1-INAPPROPRIATE-RENT`는 더 이상 등록되지 않는다. 한 방향의 증명을 다른 방향의 증명이나 반증으로 사용하지 않는다. 서로 모순되는 두 평가를 동시에 제공한 경우 사실관계와 증거의 정합성을 별도로 살핀다.

탐색 모드의 [실험적 제안](../../src/interpretive/housing_lease.rs)은 물가·조세의 상승 또는 약정 차임보다 높은 시장 차임을 양수로, 하락 또는 더 낮은 시장 차임을 음수로 받는다. 0을 제외한 부호가 모두 같을 때 그 방향에만 제안한다. 방향이 섞이거나 모두 0이면 보류한다. 물가·조세 3%, 시장 차임 괴리 5%라는 절댓값 기준과 부호 해석은 실험용이다. 탐색 모드에서도 이 제안은 기초사실에 한정한다. 조정이 필요하다는 법률 평가를 대신하지 않는다.

## 폐기한 단일 사실 입력

종전 키를 입력하면 평가를 중단한다. 새 키에서 확인하려는 대상과 시점을 구분해 다시 입력한다.

| 폐기 키 | 대체 키 |
|---|---|
| `overdueRentMonths` | `rentPeriodsInArrearsAtExpiry`, `maxRentPeriodsInArrearsByDemand` |
| `fraudulentLease` | `HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS`와 `HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT` |
| `agreedCompensation` | `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS`와 `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT` |
| `unauthorizedSublease` | `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS`와 `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT` |
| `grossNegligenceDamage` | `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS`와 `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT` |
| `housingDestroyed` | `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS`와 `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT` |
| `demolitionOrReconstruction` | `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS`와 `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT` |
| `clauseViolatesHousingLeaseAct` | `HL-SLOT-10-CONTRARY` |
| `clauseUnfavorableToTenant` | `HL-SLOT-10-UNFAVORABLE-FACTS`와 `HL-SLOT-10-UNFAVORABLE-ASSESSMENT` |

## 제618조의 청구와 상관 의무

임대차 성립은 두 약정으로 확인하는 별도 판단입니다. 청구의 행위 ID는 `enable_tenant_use_and_profit_from_leased_property`입니다. 청구권자는 임차인이고 사용·수익을 가능하게 할 의무자는 임대인입니다. 임차인이 직접 하는 사용 행위와 구분합니다. 제623조의 인도나 상태 유지에 대한 개별 청구 및 그 이행기는 이 선언에서 도출하지 않습니다.
