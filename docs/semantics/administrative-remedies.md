# 행정처분의 효력과 취소소송 기간

[행정기본법 제15조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0015&lsiSeq=269955&urlMode=lsScJoRltInfoR)는 2025년 9월 19일 시행 판본, [행정소송법 제20조](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1033135725)는 2026년 5월 12일 시행 판본을 사용한다. 날짜는 수록 범위의 시작일이다. 이전 판본과 특별법은 검토 범위 밖이다.

## 처분의 존재, 통용과 처음부터 무효

[행정기본법 규칙](../../lean/LexKernel/Laws/Statutes/AdministrativeBasicAct.lean)은 처분의 존재를 독립 자료로 확인할 수 있다. 행정청의 개별 수권이 입증되지 않아도 이 경로는 남는다. [도로점용허가](road-delegation.md)의 결과를 쓸 때에는 `sameRoadPermit`으로 기관·수신인·처분의 일치를 확인하고 처분일이 허가 행위보다 이르지 않은지 검사한다. 허가일보다 늦은 처분일을 쓰려면 `laterPermitDelivery`로 그날의 도달을 별도로 확인해야 한다. 연결을 지정하지 않은 사건은 `dispositionObserved`만 사용한다.

- `RULE-ADMIN-15`는 무효 여부가 부정되고 권한 있는 취소·철회나 다른 소멸 사유가 없는 기간에 유효한 것으로 통용되는지를 판단한다. 소멸일은 제외한다. 소멸 날짜가 없으면 각 사유의 부재에 관한 확인이 필요하다.
- `RULE-ADMIN-15-VOID`는 처음부터 무효라는 별도 판단과 그 처분의 무효 지위를 산출한다. 무효 여부가 미정이면 다른 소멸 원인이 없는 한 통용 여부도 미정이다.
- 취소소송을 제기하거나 제소기간이 지났다는 사실만으로 통용 여부는 달라지지 않는다. 권한, 취소·철회의 실제 효력일과 독립적인 무효 판단은 별도 자료다. 일부 취소, 소급 범위, 집행정지와 후속 처분의 효력은 여기서 판단하지 않는다.

## 재결을 거치지 않고 제소할 수 있는지

[행정소송법 제18조 제1항](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1032059319)의 `RULE-AL-18-1`은 다른 법률에 따른 재결 전치 규정이 없는 경우만 확인한다. 같은 원고·처분·취소소송에 관한 외부 판단 `annulment_review_required_by_other_act`가 거짓일 때 본문 경로가 열린다. 생략은 미정이다. 심판청구 가능 여부나 실제 청구 여부와 구별한다. 이 경로가 거짓이더라도 전치 예외를 부정하지 않는다.

다른 법률의 전치 규정이 적용될 때 [제18조 제4항](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1032059319)은 예외사유의 소명을 요구한다. [전치 규칙](../../lean/LexKernel/Laws/Statutes/Administration/Review.lean)의 `RULE-AL-18-4`는 그 필요성만 확인한다. 각 호의 자료에는 원고 부담의 `primaFacie`를 적용한다. 어떤 사유가 미결이더라도 독립적으로 소명된 다른 사유가 있으면 해당 경로가 성립한다.

| 경로 | 전제 | 개별 소명 |
|---|---|---|
| [제2항](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1032059569) | 이 처분에 심판을 청구했고 아직 재결이 없음 | 청구일을 제외한 60일 경과와 `reviewDelayShown`, 긴급한 중대 손해 예방, 심판기관의 의결·재결 불능, 그 밖의 정당한 사유 중 하나 |
| [제3항](https://www.law.go.kr/LSW/lsLawLinkInfo.do?chrClsCd=010202&lsJoLnkSeq=1000395190) | 이 처분에 심판청구 자체를 하지 않음 | 동종사건의 기각재결, 내용상 관련되거나 같은 목적의 단계적 처분 중 하나의 재결, 사실심 변론종결 뒤 변경한 처분에 대한 제소, 전치가 필요 없다는 잘못된 안내 중 하나 |

제2항 제1호의 60일은 심판청구 뒤의 대기 기간으로 모델링했다. 나머지 세 사유에는 이 조건이 없다. 재결일이 없을 때는 `reviewNotDecided`로 부재를 확인한다. 제3항 제1·2호는 `adminSimilarDecisionDate`와 `adminLinkedDecisionDate`를 각각 사용한다. 제3호의 `dispositionDate`는 변경된 처분일이다. `adminHearingClosedDate`와 같은 날이면 `adminChangedLaterSameDay`로 순서를 확인한다. 제4호의 `adminIncorrectBypassNotice`는 제20조의 심판 가능 오고지와 다르다.

`RULE-AL-18-2-FILED`와 `RULE-AL-18-3-FILED`는 실제 제소일에 해당 사유를 다시 확인한다. 사후 보완이나 다른 소송요건을 판정하지 않는다. 하나의 신청, 해당 처분 및 예외사유에 연결된 관련 재결 하나씩만 다룬다. [경계 검사](../../tests/administrative-prior-review.test.mjs)에서 제소 뒤 재결된 경우와 소명 실패를 대조한다.

## 취소소송의 두 기간

[행정소송법 규칙](../../lean/LexKernel/Laws/Statutes/AdministrativeLitigationAct.lean)은 같은 처분을 대상으로 두 기간을 구분한다.

| 경로 | 제1항 90일 | 제2항 1년 |
|---|---|---|
| 일반 | 처분등이 있음을 안 날 | 처분등이 있은 날 |
| 제1항 단서 | 재결서 정본 송달일 | 재결일 |

청구 가능 사유나 행정청의 오고지에 더해 실제 행정심판청구를 요구한다. 심판과 재결 및 송달의 순서를 대조한다. 청구기간 등 단서 적용 전제는 원고 부담의 고도 개연성 슬롯 `AL-SLOT-20-1-REVIEW`로 받는다. 단서 적용이 부정되면 원래 기산점을 유지하고, 적용이 미정이면 청구와 재결 기록만으로 새 기산점을 확정하지 않는다. 다른 유형의 소송과 특별법상 기간에는 이 경로의 결론을 적용하지 않는다.

| 반례 기준일 | 90일 기산 전 | 1년 기산 전 | 두 기간 충족 |
|---|---|---|---|
| 6월 15일 심판청구 뒤 7월 1일 | 참 | 참 | 미정 |
| 8월 10일 재결 뒤 8월 11일 | 참 | 거짓 | 미정 |
| 8월 15일 정본 송달 당일 | 거짓 | 거짓 | 참 |

`RULE-AL-20-1-PENDING`과 `RULE-AL-20-2-PENDING`은 각각 심판 특례에서 송달과 재결을 기다리는지를 조회한다. 날짜가 없으면 `reviewNotServed`나 `reviewNotDecided`로 기준일의 부재를 확인할 수 있다. 날짜와 부재 자료를 모두 생략하면 미정이다. 기산 전에 제소한 사건의 기간 보호는 원고 부담의 고도 개연성 슬롯 `AL-SLOT-20-1-EARLY`와 `AL-SLOT-20-2-EARLY`로 각각 받는다. 해당 슬롯은 기산 후의 기간을 연장할 수 없다. 제18조의 전치 여부를 이들 슬롯으로 대신하지 않는다.

`RULE-AL-20-1-ELAPSED`와 `RULE-AL-20-2-ELAPSED`는 조정 말일이 지났는지 각각 조회한다. 1년이 지났어도 정당한 사유가 있으면 제2항 요건은 충족될 수 있다. 7월 1일 제소를 8월 15일에 다시 조회해도 과거 제소의 미정은 송달 사실만으로 해소되지 않는다.

초일을 빼고 90일째까지, 1년은 12개월 경과 전까지로 계산한다. [민법의 기간 계산 규정](https://www.law.go.kr/lsLawLinkInfo.do?chrClsCd=010202&lsJoLnkSeq=900156085)에 따른 토요일·공휴일 연장은 원래 기간이 지난 경우 검토자가 확인한 연장 여부와 조정 말일로 판단한다. 달력 검토가 생략되면 통상 기간을 넘은 사건의 결과가 미정일 수 있다. 제2항의 정당한 사유는 고도 개연성 슬롯이며 제1항의 90일을 연장하지 않는다. 제3항의 불변기간 표지는 제1항에만 붙는다. 추후보완은 별도 검토 대상이다.

`RULE-AL-20-1`과 `RULE-AL-20-2`는 `annulmentSuit`로 확인한 취소소송의 기준일 기간 충족 여부를 보여 준다. `RULE-AL-20-2-FILED`는 실제 취소소송 제기일을 `establishedAt`에 지정해 그날의 두 기간을 확인한다. 과거 제소의 기간 준수와 현재 새로 소를 제기할 때의 기간 준수는 구별된다. 이 판단은 소송 적법성 전체나 모든 불복수단의 소멸을 뜻하지 않는다.

[결합 사례](../../lean/LexKernel/AdministrativeReviewTests.lean)는 헌법에서 출발해 법률·시행령이 생성된 후 도로점용허가와 취소소송을 같은 사건에서 평가한다. [반례](../../tests/administrative-remedies.test.mjs)는 무권한 취소, 일정 경계, 오고지와 기간의 기산일 혼동을 검사한다.
