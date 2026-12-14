# 위헌결정과 규범의 시간적 효력

[헌법재판소법 제47조](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1014324681)는 [2014년 5월 20일 시행본](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=153986)부터 2026년 3월 12일 시행본까지 다섯 항의 문언이 같다. 형사소송법 제423조와 제434조는 [2004년 10월 16일](https://www.law.go.kr/LSW/lsInfoP.do?docType=JO&joNo=032700&lsiSeq=59542), [2024년 2월 13일](https://www.law.go.kr/lsInfoP.do?efYd=20240213&lsiSeq=260231), [2026년 7월 1일](https://www.law.go.kr/lsInfoP.do?efYd=20260701&lsiSeq=281865), [2026년 10월 2일](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=290189) 시행본과 [개정 연혁](https://law.go.kr/LSW/lsRvsRsnListP.do?chrClsCd=010102&lsId=001671)을 대조해 2004년 10월 16일부터 같은 문언을 사용한다. 각 시작일은 이식한 판본의 하한이다.

| 질문 | 독립된 판단과 가정 |
|---|---|
| 누가 기속되는가 | 입력된 위헌결정이 대상으로 삼은 법률·조항과 법원, 그 밖의 국가기관, 지방자치단체 중 하나를 연결한다. 이유 전체의 일반적 권위를 부여하지 않는다. |
| 언제부터 효력을 잃는가 | 비형벌 규정은 결정일을 포함한다. 형벌 관련 여부는 외부 판단을 받는다. 자료가 없으면 제2항의 경로도 보류한다. |
| 어디까지 소급하는가 | 해당 대상에 관한 종전 합헌결정이 없다고 확인한 때만 전부 소급한다. 해당 결정이 있으면 그 다음 날을 적용한다. 복수 결정 중 어떤 것이 같은 조항에 해당하는지는 입력 단계에서 확인한다. |
| 확정판결은 어떻게 되는가 | 제3항에 따른 소급효와 해당 조항에 근거한 유죄 확정을 확인한다. 제한 소급이면 그 판결이 소급 범위에 포함되는지를 따로 판단한다. 재심 청구 사유만으로 유죄판결 취소, 무죄 또는 집행정지를 도출하지 않는다. |
| 어디에 청구하는가 | 실제 청구를 특정하고 제5항의 절차상 준용이 인정되면 원판결 법원의 관할을 확인한다. 제4항의 사유 성립과 제5항의 절차상 포섭은 구별한다. |

[규칙](../../lean/LexKernel/Laws/Statutes/ConstitutionalCourtAct.lean)은 위헌결정의 존재를 사건 기록에서 받는다. 심판청구의 적법성, 심판부의 구성, 정족수 충족과 주문 유형을 재구성하지 않는다. 기록의 오류는 정정할 수 있다. 형벌 관련성의 판단은 열린 슬롯에 두고, 단순위헌 이외의 결정 유형과 구체적 사건에 대한 예외적 소급 문제는 이 모델로 단정하지 않는다.

[실행 반례](../../tests/constitutional-review.test.mjs)에는 기속기관과 무관한 효력 상실, 선행 결정일의 누락, 청구와 확정의 순서, 준용 경로와 일반 관할의 독립성이 포함된다.

## 재심 대상의 시간 범위와 사건별 판단

[법률 제12597호 개정문과 부칙](https://law.go.kr/LSW/nwRvsLsInfoR.do?lsiSeq=153986&print=print)은 2014년 5월 20일 공포일부터 제2항 단서를 삭제하고 제3항을 신설했으며, 종전 제3항과 제4항을 한 항씩 옮겼다. 이 모형은 결정일에 적용되는 제1항부터 제3항까지를 선택한다. 이전 결정에 대해 당시에 효력이 어떻게 발생했는지는 보류한다. 청구가 나중에 접수된 사실만으로 앞선 결정에 새 소급 기준을 적용하지 않는다. 이미 확정된 사건에 대한 구법의 효과나 경과 규정은 별도 확인이 필요하다.

1. `RULE-CCA-47-4-SCOPE`는 특정 위헌결정, 대상 조항과 유죄판결을 연결한다. `finalConvictionBasedOnReviewedNorm`과 확정일 `convictionFinalDate`를 확인한다. 선고일 `convictionJudgmentDate`도 제출하면 선고가 확정보다 늦은 기록을 배제한다. 전부 소급과 제한 소급의 근거가 모두 비어 있으면 형벌 관련성만으로 이 단계를 통과하지 않는다.
2. 제한 소급에서 기산일보다 앞서 이미 확정된 판결은 시간상 겹칠 수 없다고 본다. 기산일 이후 확정은 겹칠 가능성만 뜻한다. `RULE-CCA-47-4`는 이때 실제 사건에 효력 상실이 미치는지를 `CCA-SLOT-47-4-SCOPE`로 받는다. 이 법률 판단에는 근거와 이유를 적는다. 자료를 생략하면 청구사유도 미정이다. 선고와 확정 사이에 선행 합헌결정이 있었던 경우에도 날짜만으로 결론을 정하지 않는다.
3. 전부 소급이 확인된 경우에는 제한 소급에 관한 슬롯을 사용하지 않는다. 해당 근거가 없더라도 다른 재심사유를 배제하지 않는다.

## 특정 청구의 관할과 이유 판단

`RULE-CCA-47-5-REQUEST`는 해당 위헌결정, 조항, 유죄판결과 재심청구를 연결한다. `constitutionalRetrialRequested`로 이 결정에 근거해 실제 청구했는지 확인한다. 청구일 `retrialRequestDate`는 위헌결정일과 확정일 이전일 수 없다. 이 판단은 청구 이유의 당부를 정하지 않는다.

제5항이 제4항의 재심을 지칭한다는 점은 제4항의 사유가 인정되는 경우에 한정해 준용 범위를 읽을 근거다. 한편 [형사소송법 제434조 제1항](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1030489461)은 이유 없는 청구에 대해서도 법원의 결정을 예정한다. 사유의 부정과 해당 청구를 심사할 법원의 관할 부정이 항상 함께할 수는 없다.

이 모형에서 제4항의 사유가 확인된 실제 청구는 제5항의 절차에 포함한다. 사유가 부정되거나 미정이면 `CCA-SLOT-47-5-PROCEDURE`로 이 청구의 독립적인 절차상 포섭 여부를 확인한다. 자료를 주지 않으면 준용 여부는 미정이다. 이 슬롯 하나로 제4항의 사유나 재심개시를 인정하지 않는다.

`RULE-CCA-47-5-FORUM`은 제423조의 청구 근거만 바꾼다. 형사소송법에 따른 직접 청구는 `ordinaryCriminalRetrial`로 별도 확인한다. 두 경로 모두 실제 청구일 도래와 `isOriginalJudgmentCourt`를 요구한다. 원판결 법원의 관할을 확인해도 그 법원에 실제 접수되었는지, 청구 방식과 청구권자 요건을 갖췄는지까지 정하지 않는다.

## 기각결정과 같은 이유의 재청구

[형사소송법 제434조](https://law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0434&lsiSeq=290189&urlMode=lsScJoRltInfoR) 두 항의 직접 청구에는 `RULE-CPA-434-1`·`RULE-CPA-434-2`를 적용한다. 제47조 제5항이 준용하는 두 경로는 원판결 법원에 대한 제423조의 준용 근거를 사용한다. 원규칙의 나머지 요건은 유지한다.

| 조문과 경로 | 확인해야 할 자료 | 이 판단의 한계 |
|---|---|---|
| 제1항 `RULE-CCA-47-5-DISMISS-APPLIED` | `retrialMeritsDecisionDue`로 이유에 관한 결정 단계인지, `retrialCourtFoundNoReason`으로 원판결 법원이 이 청구 전체를 이유 없다고 인정했는지 확인한다. | 개별 사유가 배척되거나 자료가 없다는 것만으로 이 판단을 대신할 수 없다. 기각결정 의무가 있더라도 실제 결정 여부는 별개다. |
| 제2항 `RULE-CCA-47-5-REPEAT-APPLIED` | `retrialDismissalDate`가 청구일 이후이고 조회일까지 도래했는지, `effectiveReasonDismissal`로 앞선 제1항 기각결정의 존재와 효력을 확인한다. `CPA-SLOT-434-2-SAME`으로 같은 판결에 대해 다시 주장하려는 이유의 동일성을 심사한다. | 청구인이 같을 필요는 없다. 이유별로 나누어 조회한다. 동일성이 미정이면 전체 재청구가 금지된다고 판단하지 않는다. |

제2항은 기각결정일의 판본을 고른다. 같은 날 청구와 기각이 기록된 경우 `effectiveReasonDismissal`은 해당 청구에 대해 그 뒤에 이뤄진 결정을 확인한 자료여야 한다. 결정의 불복·확정과 효력 유지는 별도 검토 사항이다. 형식상 흠결 등에 관한 [제433조](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1030489461), 취하, 재심개시 및 개시 이후의 판결은 이 두 경로의 결론에 포함되지 않는다.

직접 적용과 준용 모두 `slotInputs`의 `CPA-SLOT-434-2-SAME`에 [근거와 이유를 담은 법률 판단](../../tests/vectors/constitutional_court_act.json)을 받는다. `kind`는 `"assessment"`, `value`는 불리언이고 `basis`와 `reason`은 각각 근거와 이유다. 종전의 증명 등급이나 부담자는 허용하지 않는다. 생략 또는 `"undecided"`는 동일성을 미정으로 남긴다. 동일성을 긍정해도 실제 기각결정을 대신할 수 없다.

### 규칙 밖의 비교 사례

[대법원 2015모1475 결정](https://www.law.go.kr/LSW/precInfoP.do?precSeq=183637)은 범행이 먼저 있었지만 소급 기산 뒤에 선고되어 확정된 사건에서 재심사유를 인정했다. 범행일만으로 재심을 차단할 때 빠지는 사례다. [가상 입력](../../tests/vectors/constitutional_court_act.json)의 `CCA_47_LIMIT_ASSESSED`는 별도 검토 결과를 제공한다. 성문 규칙이 이 결정을 조회하거나 다른 사건의 슬롯값을 채우지 않는다.

## 판본의 실제 적용을 다시 평가하기

`normReview`는 단일 사건의 명시적 요청에서만 작동한다. `constitutionalReview` 프로필의 `reviewedNorm`과 `sourceId`가 일치해야 한다. `sourceId`를 생략하면 프로필에 법률 ID를 주고 그 법률의 등록된 판본 전체를 지정한다. 원자료와 해시를 바꾸거나 재심판단을 심증으로 덮어쓰지 않는다.

다음은 **가상의** 결정에 대한 회귀 시험이다. 실제로 형법 제9조에 위헌결정이 있었다는 사례가 아니다. 2025년 2월 28일에 선행 합헌결정이 있었다고 주고, 해당 대상이 형벌에 관한 조항이라고 가정한다.

```json
{"timeline":{"asOf":"2026-10-03","events":{"unconstitutionalityDate":"2026-09-30","priorConstitutionalityDate":"2025-02-28","criminalActDate":"2025-03-01"}},"facts":{"completedAgeAtActYears":13,"normDeclaredUnconstitutional":true,"priorConstitutionality":true},"slotInputs":{"CCA-SLOT-47-PENAL":{"kind":"assessment","value":true,"basis":"제47조 적용 대상 검토서","reason":"대상 조항의 내용 및 효력 범위를 검토한 결과"}},"normReview":{"statuteId":"KR-LAW-CRIMINAL-ACT","sourceId":"CA-ART-9"},"grounding":{"profile":"constitutionalReview","scope":"docket-1","bindings":[{"role":"decision","kind":"action","id":"D"},{"role":"reviewedNorm","kind":"scope","id":"CA-ART-9"},{"role":"body","kind":"party","id":"K"},{"role":"conviction","kind":"action","id":"V"},{"role":"originalCourt","kind":"party","id":"C"},{"role":"retrial","kind":"action","id":"R"}]}}
```

`node scripts/run.mjs eval`에 한 줄로 입력하면 `normReview.editions`에서 근거 규칙과 배타적 종료일을 확인할 수 있다. 종료일은 3월 1일이다. 행위일을 2월 28일로 바꾸면 해당 판본은 다시 평가 대상이 된다. 적용 대상에서 빠진 규정만으로 처벌의 정당성을 추론할 수 없다.

결정 근거를 확인한 첫 평가에서 인식 층과 절차 종결 층의 지지가 모두 참인 경로만 채택한다. 여러 경로가 충돌하거나 기산점이 불명확하거나 평가 대상이 효력 상실 판단 자체의 근거 조항을 포함하면 재평가를 거부한다. 이 경우 `normReview`를 빼고 일반 평가로 각 전제의 불확실성을 확인할 수 있다. 다른 법률이 준용한 조항의 실효가 준용 법률에 자동으로 파급되는지, 경과조치, 재심개시·무죄 여부는 별도 근거가 필요하다.

효력을 잃은 증명 근거는 자료 공백으로 남는다. 형사소송법 제307조의 증명 규칙이 빠졌다는 이유만으로 제325조의 무죄 선고 의무를 도출하지 않는다. 조항 선택에는 각 규칙의 `anchor`가 적용된다. `establishedAt`은 전제를 과거 시점에서 읽으며 그 시점의 조항이 현재에도 유효하다고 가정하지 않는다.

## 제47조의 법률 판단

형벌 관련성, 한정 소급 범위, 절차 적용 대상은 각기 별도 질문이다. 자료의 증명 등급을 받지 않는다. 해당 판단의 근거와 이유를 담은 assessment 또는 미결정 상태를 사용한다. 처분·결정·선고의 날짜와 종전 결정의 존재는 독립된 사실로 입력한다.
