# 행정처분의 효력과 취소소송 기간

[행정기본법 제15조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0015&lsiSeq=269955&urlMode=lsScJoRltInfoR)는 [2021년 3월 23일 제정본과 부칙 제1조](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=230457)에서 공포일 시행을 확인했다. 제15조는 시행 유예 조문에 포함되지 않았고 2025년 9월 19일 시행본과 문언이 같다. 행정소송법 제8조 제2항, 제18조와 [제20조](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1033135725)는 [2017년 7월 26일](https://www.law.go.kr/LSW/lsInfoP.do?efYd=20170726&lsiSeq=195052)과 [2026년 5월 12일](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=285913) 시행본의 여덟 항이 일치한다. 각 조문의 수록 범위는 앞선 시행일부터 시작한다. 그 전의 판본과 특별법은 별도로 검토해야 한다.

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

제2항 제1호의 60일은 심판청구 뒤의 대기 기간으로 모델링했다. 나머지 세 사유에는 이 조건이 없다. 해당 처분일과 심판청구일이 같으면 날짜 순서를 충족한다. 재결일 당일부터 미재결 예외를 적용하지 않는다. 하루 안의 시각은 구별하지 않는다.

이 사건의 재결이나 정본 송달이 이미 확인된 경우 제2항의 미재결 예외와 제3항의 청구 생략 예외를 모두 배제한다. 제3항 제1·2호는 `adminSimilarDecisionDate`와 `adminLinkedDecisionDate`를 각각 사용한다. 제3호의 `dispositionDate`는 변경된 처분일이다. `adminHearingClosedDate`와 같은 날이면 `adminChangedLaterSameDay`로 순서를 확인한다. 제4호의 `adminIncorrectBypassNotice`는 제20조의 심판 가능 오고지와 다르다.

`RULE-AL-18-2-FILED`와 `RULE-AL-18-3-FILED`는 실제 제소일에 해당 사유를 다시 확인한다. 사후 보완이나 다른 소송요건을 판정하지 않는다. 하나의 신청, 해당 처분 및 예외사유에 연결된 관련 재결 하나씩만 다룬다. [경계 검사](../../tests/administrative-prior-review.test.mjs)에서 제소 뒤 재결된 경우와 소명 실패를 대조한다.

## 취소소송의 두 기간

[행정소송법 규칙](../../lean/LexKernel/Laws/Statutes/AdministrativeLitigationAct.lean)은 같은 처분을 대상으로 두 기간을 구분한다.

| 경로 | 제1항 90일 | 제2항 1년 |
|---|---|---|
| 일반 | 처분등이 있음을 안 날 | 처분등이 있은 날 |
| 제1항 단서 | 재결서 정본 송달일 | 재결일 |

`RULE-AL-20-1-APPEAL`은 대상 처분의 존재와 취소소송 유형을 확인한다. 청구 가능 사유나 행정청의 오고지에 더해 처분일부터 기준일까지의 실제 행정심판청구를 요구한다. 제소를 준비하는 중에도 판단할 수 있다. 재결·송달 기록의 오류가 특례 자체를 부정하여 일반 기산점으로 돌아가는 일은 없다. 다른 유형의 소송과 특별법상 기간에는 이 경로의 결론을 적용하지 않는다.

실제 청구 여부는 `administrativeAppealFiled`, 청구일은 `administrativeAppealDate`로 확인한다. [행정심판법 제27조](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1018377597)의 심판청구기간 계산은 이 모듈의 범위 밖이다. 청구기간 등을 고려해 해당 청구에 제20조 제1항 단서가 적용되는지는 `AL-SLOT-20-1-REVIEW`에 근거와 이유를 갖춘 [법률 판단](epistemic-semantics.md#법률-판단을-보류하는-경우)으로 받는다. 기존 증명도 입력은 거부한다.

단서가 적용되지 않는다는 판단이면 일반 기산점을 쓴다. 다른 요건이 갖춰졌지만 적용 여부가 미정이면 일반 기산점에 따른 90일 도과도 미정이다. 예를 들어 9월 1일에 처분을 알고 9월 2일에 심판을 청구해 12월 16일까지 재결이 없을 때, 단서 적용 여부가 미정이면 [제8조의 추후보완](../../tests/procedural-cure.test.mjs)에 필요한 도과를 확정할 수 없다. 단서를 적용한다는 판단만으로 실제 청구나 청구일을 보충할 수도 없다.

제20조 제1항 단서가 제18조 제1항 단서를 직접 인용한다. 같은 사건의 `annulment_review_required_by_other_act`가 참이면 청구 가능 사유가 하나 확인된다. 거짓이면 그 밖의 사유가 있는지 계속 확인한다. 별도 전치 판단이 없으면 종전과 같이 전치 사유까지 포함해 검토한 `administrativeAppealAvailable` 자료를 사용한다. 실제 청구와 특례 적용의 나머지 전제는 그대로 필요하다.

일반 경로에서 `RULE-AL-20-1-UNAWARE`는 처분일부터 인지일 전까지를 표시한다. 인지일이 없으면 `dispositionNotKnown`으로 해당 원고가 아직 몰랐음을 확인할 수 있다. 양쪽 자료를 생략하면 미정이다. `RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE`가 참이면 제소일 자료와 인지 자료의 순서를 다시 확인해야 한다. 당일 제소는 이 표지에서 제외한다. 이 표지가 있으면 제소 당시 90일 요건 충족이 확인되지 않더라도 도과한 것으로 읽을 수 없다. 제소 사실로 인지일을 지정하거나 소송의 적법성을 판정하지 않는다.

| 반례 기준일 | 90일 기산 전 | 1년 기산 전 | 두 기간 충족 |
|---|---|---|---|
| 6월 15일 심판청구 뒤 7월 1일 | 참 | 참 | 미정 |
| 8월 10일 재결 뒤 8월 11일 | 참 | 거짓 | 미정 |
| 8월 15일 정본 송달 당일 | 거짓 | 거짓 | 참 |

`RULE-AL-20-1-PENDING`과 `RULE-AL-20-2-PENDING`은 각각 심판 특례에서 송달과 재결을 기다리는지를 조회한다. 각 사건은 날짜가 있으면 그날부터 발생한 것으로 보고, 날짜가 없으면 각각 `reviewNotServed`와 `reviewNotDecided`로 부재를 확인한다. 다음 표는 청구 후 각 자료를 조합한 결과다.

| 기준일의 기록 | 송달 전 | 재결 전 |
|---|---|---|
| 재결·송달 자료 모두 생략 | 미정 | 미정 |
| 미재결만 확인 | 참 | 참 |
| 미송달만 확인 | 참 | 미정 |
| 재결만 확인 | 미정 | 거짓 |
| 재결일 미상, 송달 확인 | 거짓 | 거짓 |
| 송달일이 재결일보다 이른 모순된 기록 | 거짓 | 거짓 |

송달은 미재결 주장을 배제하지만 재결일을 정해 주지 않는다. 재결일을 모르면 두 기간의 기산 순서를 확정하지 않는다. 이미 확인한 재결일에 대한 1년 계산에는 송달일이 필요하지 않다. 제소일은 그날까지 도래한 날짜로 다시 판단한다. 사실 자료의 적용 시점이 다르면 [사건 이력](transitions.md)을 함께 입력한다.

기산 전에 제소한 사건의 기간 보호는 근거와 이유를 기록하는 법률 판단 슬롯 `AL-SLOT-20-1-EARLY`와 `AL-SLOT-20-2-EARLY`로 각각 받는다. 해당 슬롯은 기산 후의 기간을 연장할 수 없다. 제18조의 전치 여부를 이들 슬롯으로 대신하지 않는다.

`RULE-AL-20-1-ELAPSED`와 `RULE-AL-20-2-ELAPSED`는 조정 말일이 지났는지 각각 조회한다. 1년이 지났어도 정당한 사유가 있으면 제2항 요건은 충족될 수 있다. 7월 1일 제소를 8월 15일에 다시 조회해도 과거 제소의 미정은 송달 사실만으로 해소되지 않는다.

초일을 빼고 90일째까지, 1년은 12개월 경과 전까지로 계산한다. [민법의 기간 계산 규정](https://www.law.go.kr/lsLawLinkInfo.do?chrClsCd=010202&lsJoLnkSeq=900156085)에 따른 토요일·공휴일 연장은 원래 기간이 지난 경우 검토자가 확인한 연장 여부와 조정 말일로 판단한다. 달력 검토가 생략되면 통상 기간을 넘은 사건의 결과가 미정일 수 있다. 제2항의 정당한 사유는 고도 개연성 슬롯이며 제1항의 90일을 연장하지 않는다. 제3항의 불변기간 표지는 제1항에만 붙는다. 추후보완은 별도 검토 대상이다.

`RULE-AL-20-1`과 `RULE-AL-20-2`는 `annulmentSuit`로 확인한 취소소송의 기준일 기간 충족 여부를 보여 준다. `RULE-AL-20-2-FILED`는 실제 취소소송 제기일을 `establishedAt`에 지정해 그날의 두 기간을 확인한다. 과거 제소의 기간 준수와 현재 새로 소를 제기할 때의 기간 준수는 구별된다. 이 판단은 소송 적법성 전체나 모든 불복수단의 소멸을 뜻하지 않는다.

[결합 사례](../../lean/LexKernel/AdministrativeReviewTests.lean)는 헌법에서 출발해 법률·시행령이 생성된 후 도로점용허가와 취소소송을 같은 사건에서 평가한다. [반례](../../tests/administrative-remedies.test.mjs)는 무권한 취소, 일정 경계, 오고지와 기간의 기산일 혼동을 검사한다.

## 불변기간을 지키지 못한 경우

[행정소송법 제8조 제2항](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1033391371)은 특별한 규정이 없는 사항에 [민사소송법 제173조](civil-procedure.md)를 준용할 근거가 된다. [추후보완 규칙](../../lean/LexKernel/Laws/Statutes/Administration/Cure.lean)은 `proceduralCure` 프로필에서 신청인 한 명과 행위 하나만 평가한다. 아래 두 경로 중 하나를 확인해야 한다.

* `adminCureForAnnulment`는 같은 원고의 취소소송 제기다. 제20조의 90일이 지나야 한다. 1년만 지났으면 이 경로는 닫힌다.
* `adminCureForRetrial`은 같은 제3자의 [재심청구](administrative-judgments.md)다. 확정판결을 안 날이 도래했고 제31조의 불변기간 중 적어도 하나가 지나야 한다.

두 연결을 동시에 지정하면 어느 경로도 쓰지 않는다. `adminCureActMissed`로 해당 기간을 실제로 놓친 사실을 확인한다. 이미 제소하거나 청구했다면 그날의 기록에서 해당 불변기간이 지났는지 추가로 확인한다. 날짜를 모르면 도과를 추정하지 않는다. `AL-SLOT-8-CURE`는 해당 사건의 특별규정과 민사소송법 준용 범위에 관한 별도 판단이다.

* `RULE-AL-20-1-FILED-LATE`는 실제 제소일에 90일이 지났는지만 확인한다. 1년이 지나 제2항에서 문제가 생겨도 90일을 지킨 사실은 유지된다.
* `RULE-AL-31-2-FILED-LATE`는 실제 재심청구일에 단기 또는 장기 불변기간이 지났는지를 확인한다. 제1항의 재심사유가 성립하지 않는다는 이유로 제때 한 청구를 뒤늦은 청구로 보지 않는다. 추완 기간에 들어도 사유 자체의 흠결은 해소되지 않는다.

[제5조](https://law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0005&lsiSeq=285913&urlMode=lsScJoRltInfoR)의 국외 소송행위추완에 해당하면 30일을 적용한다. `AL-SLOT-5-CURE`는 보완 행위의 장소 등 자료를 검토한 법률 판단으로, `assessment`에 근거와 이유를 적는다. 별도로 사유 소멸 당시 외국에 있던 당사자에게 민사소송법 제173조 제1항 단서가 준용되는지는 `AL-SLOT-8-FOREIGN`에서 판단한다. 두 경로 모두 배제되면 2주가 적용된다. 국외 재심청구의 60일은 추후보완 기간에 전이되지 않는다.

### 준용 범위와 외국 소재

`AL-SLOT-8-CURE`와 `AL-SLOT-8-FOREIGN`은 [법률 판단](epistemic-semantics.md#법률-판단을-보류하는-경우)이다. `slotInputs`에 판단값과 근거, 사건에 적용한 이유를 함께 넣는다. 종전의 `proved`, `disproved`, `unproven` 입력은 거부한다. 생략하거나 `"undecided"`로 두면 해당 질문은 세 층에서 모두 미정이다.

```json
{
  "AL-SLOT-8-CURE": {
    "kind": "assessment",
    "value": true,
    "basis": "행정소송법 제8조 제2항",
    "reason": "이 원고의 불변기간 도과에 관해 추후보완을 배제하는 특별규정이 없다고 보았다."
  }
}
```

`facts.curePartyAbroadAtRemoval`은 사유가 사라진 당시 당사자가 외국에 있었는지를 기록한다. 이 사실이 참이어도 [민사소송법 제173조 제1항 단서](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1027304783)의 준용 여부는 열려 있다. [사례](../../tests/vectors/administrative_litigation_act.json) `AL_8_FOREIGN_PROVISO`는 제5조의 국외 추완을 부정하고 휴일 연장이 없는 상황에서 단서의 준용을 긍정한 가정이다. 사유 소멸 후 15일째 이 법률 판단을 보류하면 추완 가능성은 미정이고, 부정하면 기간 요건이 충족되지 않는다.

### 같은 원문에서 나온 세 규범

원문 식별자는 모두 `AL-ART-8-2`다. [규범별 지지](normative-semantics.md#규범의-동일성과-지지-근거)는 평가 결과의 `norms`에서 확인한다.

| 규범 ID | 지지하는 실행 경로 | 확인할 사항 |
|---|---|---|
| `NORM-AL-CURE-SCOPE` | `RULE-AL-8-2-BASIS` | 놓친 불변기간과 해당 행위의 추완 규정 준용 범위 |
| `NORM-AL-CURE-AVAILABLE` | `RULE-AL-8-2-CURE-APPLIED` | 준용한 제173조 제1항에 따른 추후보완 가능성 |
| `NORM-AL-CURE-NO-ADJUSTMENT` | `RULE-AL-8-2-EXCLUSION-APPLIED` | 준용한 제173조 제2항에 따른 신축 및 부가기간 규정의 적용 배제 |

제8조 제2항의 두 준용 규칙은 `normPremises`에서 공통으로 `NORM-AL-CURE-SCOPE`의 지지를 요구한다. 각 전개 경로는 해당 준용 규칙의 지지와 원형의 남은 요건을 함께 확인해 `adaptedNorms`로 지정한 결론을 판정한다. 예컨대 `RULE-AL-8-2-CURE-APPLIED`의 무귀책 판단은 전개 경로 자체에서, 외국에 있던 당사자에 관한 단서의 준용 판단은 그 경로가 인용한 `RULE-AL-8-2-CURE`에서 확인한다. 같은 당사자와 행위에 대해 민사소송의 직접 적용 경로에서 공통 명제가 성립하더라도 행정소송의 준용 근거까지 생기지는 않는다.

`RULE-AL-8-2-CURE-APPLIED`는 기간 조건 외에 사유 소멸일의 도래를 요구한다. [민사소송법 제173조](civil-procedure.md)의 준용에서도 해당 장애로 기간을 지키지 못한 사실은 `CIVPROC-173-OBSTACLE`에서 증명하고, 당사자의 무귀책은 `CIVPROC-173-UNAVOIDABLE`에서 법률 판단으로 받는다. `RULE-AL-8-2-EXCLUSION-APPLIED`는 제172조 적용 배제만 다룬다. 실제 추완의 효력이나 본안 재판의 결과는 판단하지 않는다.

같은 `missedAct`에 대해 [경로 선택](../../lean/LexKernel/Laws/CureTarget.lean)을 공유한다. 민사소송행위의 불변기간 도과, 취소소송 제기, 제3자 재심청구 중 둘 이상을 같은 행위로 긍정한 기록은 어느 경로에서도 수용하지 않는다. 다른 경로를 다투는 자료가 있으면 그 부정을 확인한다. 제소하지 않았다는 진술이 이미 도래한 제소일과 함께 들어오면 추완 근거로 삼지 않는다. 미래의 예정일은 분리한다. 재심기간 도과는 준수의 증명 실패만으로 인정하지 않고 동일한 기간 조건을 도과 주장의 극성으로도 검토한다. [교차 검사](../../tests/procedural-cure.test.mjs)는 개별 경로와 공통 결론을 함께 확인한다.

제8조 제2항의 시행본만으로는 추완이 가능하다고 판단할 수 없다. 사유 소멸일이 2025년 3월 1일 전이면 이식한 민사소송법 제173조가 그 날짜를 포괄하지 않는다. 이후의 조회에도 이 공백을 보존한다.

## 당사자소송의 별도 제소기간

[행정소송법 제41조](https://www.law.go.kr/lsInfoP.do?lsiSeq=285913)는 [2017년 7월 26일 시행본](https://www.law.go.kr/LSW/lsInfoP.do?efYd=20170726&lsiSeq=195052)부터 같은 문언이다. `RULE-AL-41`은 `adminPartyAction`으로 특정한 행정상 당사자소송에 적용할 법정 제소기간이 확인된 때에 그 기간이 불변기간임을 표시한다. [입력 사례](../../tests/vectors/administrative_litigation_act.json)의 `AL_41_PARTY`는 외부 법률판단 `administrative_party_action_period_set_by_law`를 제공한다. 이 판단이 없으면 해당 제소기간의 존재와 그 성질은 미정이다.

`administrativePartyAction` 프로필은 원고·소송행위·검토한 법정 기간을 구별한다. 이 조문만으로 기간의 길이, 기산일, 도과 또는 추완까지 정하지 않는다. 제5조의 60일에 관한 특례, 제20조의 90일, 제31조의 제3자 재심 기간을 적용하려면 따로 근거가 있어야 한다.
