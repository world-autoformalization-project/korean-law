# 지정한 증거 가정의 비교

한 사건에서 **바꿀 슬롯과 허용할 조합**을 지정한다. 이 비교는 모형의 출력에 관한 것이다. 어느 증거가 실제로 제출될지, 어느 결론이 법적으로 타당한지는 정하지 않는다.

## 한 사건에서 실행하기

저장소 루트에서 `node scripts/run.mjs eval`의 표준 입력으로 다음 한 줄을 보낸다. 해석 제안이 섞이지 않도록 기본 strict 모드만 허용한다.

```json
{"timeline":{"asOf":"2026-04-01","events":{"leaseExpiryDate":"2026-08-31","renewalDemandDate":"2026-04-01"}},"facts":{"renewedByDemand":false,"tenantDemandedRenewal":true,"renewalUsedCount":0,"maxRentPeriodsInArrearsByDemand":0},"slotAnalysis":{"rule":"RULE-HL-6_3-1","slots":["HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE","HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS"],"assignments":[[true,false],[false,true]]},"slotInputs":{"HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT":{"kind":"assessment","value":true,"basis":"주택임대차보호법 제6조의3","reason":"가정한 사실이 인정된다면 임대차 계속이 어렵다고 본다."}}}
```

이 [등록 규칙](../../lean/LexKernel/Laws/Statutes/HousingLease/Renewal.lean)의 현재 인식 층은 미정이며 민사 종결에서는 규칙이 채택된다. 두 행은 각각 하나의 거절 사유가 증명되었다고 가정하므로 두 행 모두 규칙이 채택되지 않는다. 둘 중 하나만 성립한다는 제한은 예시의 가정이다. 다른 거절 사유까지 부정 증거로 채우고 두 열을 독립적으로 보충하면 둘 다 거짓인 행에서 채택된다. [CLI 검사](../../tests/slot-analysis.test.mjs)는 각 행을 직접 입력한 결과와 대조한다.

각 열의 `question`은 선언에 적힌 질문이고, `declarations`는 그 질문이 나타난 법령, 원문, 조문, 규칙, 기준일과 요건·예외 구분을 순서대로 담는다. `selected`는 해당 판본이 현재 평가 목록에 포함된다는 뜻이다. 요건 충족 여부와 결론의 지지 여부는 별도 결과에서 확인한다. 준용 전개는 준용을 선언한 법령과 원문을 사용하고 `derivedFrom`에 원래 규칙을 남긴다. 같은 질문이 여러 곳에서 쓰일 수 있지만 표기가 같은 두 질문을 자동으로 합치지 않는다.

사실 질문에는 선언된 `burdenBearer`와 증명 기준을 표시한다. 법적 평가에는 이 두 필드가 없다. [Program.slotSites_questions](../../lean/LexKernel/Semantics/Analysis.lean)는 각 사용처에서 질문을 읽으면 분석 대상 판본 전체의 질문 목록을 순서와 중복까지 복원함을 보인다.

| 입력 | 비교 범위 |
|---|---|
| `assignments` 생략 | 선택한 열의 불리언 곱 전체. 독립은 조합에 별도 제한이 없다는 뜻이다. |
| 명시한 행 | 열 순서와 일치하는 완전한 불리언 벡터만 검사한다. 상관관계를 추정하지 않는다. |
| `assignments: []` | 가정이 하나도 없다. 공통값은 null이다. |
| `slots: []`이고 행 생략 | 빈 배정 한 개로 원래 사건을 다시 평가한다. |

[입력 검사](../../lean/LexKernel/Ports/SlotAnalysis.lean)는 최대 5개 열과 32개 행을 허용한다. 열이나 행의 중복, 잘못된 너비, 미등록 열, 이미 증명도에 도달한 값의 대체는 오류다. [원기록의 변경 가능성](../../lean/LexKernel/Semantics/Analysis.lean)을 별도로 확인한다. 기록일 이후에 적용되거나 공개되는 자료가 있는 열은 빈 행 목록을 보내도 거절한다. 단건 입력과 Lean 직접 호출 모두 같은 검사를 거친다. 단일 사건만 지원하며 공동 평가, 관계 배분, 규범 심사, 명단 보충과 함께 쓰지 않는다.

## 무엇이 변하는가

[실행기](../../lean/LexKernel/Application/SlotAnalysis.lean)는 미입력, 명시적 미결, 증명도 미달의 긍정·부정, 명시적 증명 실패를 `slots[].basis`로 구분한다. 증명 슬롯의 각 열에는 최고 증명도의 긍정·부정 증거를 가정한다. [법률 판단](epistemic-semantics.md#법률-판단을-보류하는-경우) 열은 `kind: "assessment"`로 표시하며 참·거짓만 가정한다. 이런 열이 있으면 `assumedStandard`는 증명 슬롯 열에만 표시한다. 원래 자료의 적용일과 공개일을 유지한다. 날짜가 없는 새 가정은 사건 전 기간에 적용된다. 가정한 값이 원자료의 증명력을 인증하지 않는다.

판본 선택은 날짜가 같아 공유할 수 있다. 분기와 과거 발생일의 전제, 순환·공격의 고정점, 합의와 전이 검사는 각 행에서 다시 계산한다. 합의와 모순되거나 전이 검사를 통과하지 못한 행은 `rows[].error`로 보존하고 공통값 계산에서 제외한다. 이 거부는 해당 모형의 입력 검사에 한정된다. 통과한 행도 [입력 진단](epistemic-semantics.md#입력-진단)을 다시 계산한다. `inputDiagnostics`의 경고나 `inputContradictions`의 불일치는 자동으로 행을 배제하지 않는다. 통과한 행이 현실에서 가능하거나 모든 개념이 일관된다는 보장은 없다.

`current`는 원래 판정이다. `rows[].decision`은 각 행의 인식·재판·종결 층에서 다음 세 값을 보인다.

- `rule`은 지목한 규칙의 채택 여부다.
- `support`는 해당 생산자가 주결론을 지지하는지 나타낸다.
- `judgment`는 다른 생산자를 포함한 공통 판단이다.

`summary`의 `values`는 통과한 행에서 실제로 나온 값의 목록이다. 참과 거짓이 모두 있는 경우, 한쪽과 미정만 있는 경우, 미정만 있는 경우를 구별한다. `common`은 모든 행이 참 또는 거짓에 일치하면 그 결론이고, 그 밖에는 미정이다. 통과한 행이 하나도 없으면 null이다. 입력 자체가 빈 경우와 모든 행이 거부된 경우는 `rows`에서 구분한다. [반례](../../lean/LexKernel/CompletionTests.lean)는 부정 순환이 남는 경우, 이전 판본에서 근거를 읽는 경우와 하나의 지지 경로만 달라지는 경우를 포함한다.

## 보존되는 범위

[Completion](../../lean/LexKernel/Semantics/Completion.lean)의 `agreed_spec`은 통과한 행이 있을 때 보고된 공통값이 정보 순서에서 모든 값의 최대 하한임을 보인다. `agreed_pair`와 `agreed_append`는 [두 판단의 공통 정보](../../lean/LexKernel/Semantics/SharedSupport.lean)를 임의의 유한 목록으로 확장한다. `checked_iff`는 확정값 v의 보고에 성공한 증인이 있으며 모든 성공한 평가가 v여야 한다는 필요충분조건이다. `invariant_iff`에 따라 이 조건은 비어 있지 않은 모든 하위 범위에서 v가 보존되는 것과 동치다. 한 행만 있는 범위도 포함한다.

이 정리는 가정의 범위를 좁힐 때 적용한다. 원래 사건이 가정 집합에 포함되거나 그 값이 유지된다고 전제하지 않는다. 입력 추가로 상세 분기가 선택되거나 절차상 증명 실패를 교체하면 기존의 확정값도 철회될 수 있다. [재컴파일 보존](../EXPRESSIVE_BOUNDARY.md)의 전제를 따로 확인한다.

기존 [sensitivity](../../lean/LexKernel/Semantics/Analysis.lean)는 기록일에 미정인 모든 슬롯을 공급한 상태에서 도달 가능한 최대 12개 슬롯의 두 극을 비교한다. 공개되지 않았거나 적용일이 오지 않은 값은 미입력으로 본다. 공개된 기록에 날짜가 없는 가정은 과거 요건에도 쓰일 수 있다. 숨은 증거를 앞당겨 인정한 결과로 해석할 수 없다. 동일한 프로그램·질의에서 공개 기록이 같으면 가능한 값과 검색 오류도 동일하다. [`Program.analyze_same_record`](../../lean/LexKernel/Semantics/Analysis.lean)가 이 성질을 보인다. 이 분석은 각 행의 합의·전이 검사를 따로 수행하지 않으며 절차 종결의 규칙 채택만 비교한다. `DETERMINED_ACTIVE`와 `DETERMINED_INACTIVE`는 이 범위에서의 일치다. `current`와 다를 수 있다. `critical`은 양극의 평가가 달라지는 열이며 존재 여부 자체가 분기 선택에 미치는 효과까지 측정하지 않는다.

선택 항목 `expressionCheck`를 true로 지정하면 [부분 입력의 공통값을 조건식 하나로 표현할 수 있는지](completion-boundary.md) 각 층과 출력별로 검사한다. 조건식으로 표현하지 못하는 경우 두 부분 입력과 통과한 행과 일치하지 않는 공통 구체화를 표시한다.

## 심사 범위와 미정인 답의 구별

민감도 분석과 명시적인 가정 비교에는 같은 심사 범위가 적용된다. 조건부 심사로 선언한 질문은 기록일에 심사가 선택되어야 답을 가정할 수 있다. 선택 전에는 실제 답이 미정이어도 민감도 분석의 `slots`와 `critical`에 넣지 않는다. 명시적인 열 지정은 빈 행 목록을 포함해 거절한다. 그 질문과 무관한 일반 질문은 그대로 가정할 수 있다.

주택 용도 심사에서 `inquiries: ["HL-SLOT-2-RESIDENTIAL"]`를 선택하면 같은 심사에 속하는 일시사용 판단도 열리지만, 어느 쪽에도 답이 자동으로 입력되지 않는다. [일반 정리](../../lean/LexKernel/Semantics/Analysis.lean)의 `Program.mem_analysisSlots`와 [서로 다른 절차의 검사](../../lean/LexKernel/InquiryAnalysisTests.lean)를 참조한다.
