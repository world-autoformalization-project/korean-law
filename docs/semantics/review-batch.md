# 결정 기록과 별도 본안의 판본 선택

`node scripts/run.mjs eval`의 기본 모드 또는 Lean 실행 파일에 JSON 한 줄을 전달한다. [단건 평가](constitutional-review.md)는 결정과 본안에 같은 사건을 쓴다. 이 입력에서는 각 결정의 근거를 개별 사건으로 판단하고 [판본별 종료 효과](edition-review.md)만 본안으로 전달한다. 실험적 해석 제안은 지원하지 않는다.

다음은 형법 제9조를 가상의 대상으로 삼은 입력이다. 실제 결정이 있었다는 뜻은 아니다.

```json
{"normReviews":[{"id":"item-1","disclosed":"2026-10-15","record":{"timeline":{"asOf":"2026-10-03","events":{"unconstitutionalityDate":"2026-09-30"}},"facts":{"normDeclaredUnconstitutional":true},"slotInputs":{"CCA-SLOT-47-PENAL":{"kind":"assessment","value":false,"basis":"제47조 적용 대상 검토서","reason":"대상 조항의 내용 및 효력 범위를 검토한 결과"}},"normReview":{"statuteId":"KR-LAW-CRIMINAL-ACT","sourceId":"CA-ART-9"},"grounding":{"profile":"constitutionalReview","scope":"docket-1","bindings":[{"role":"decision","kind":"action","id":"D"},{"role":"reviewedNorm","kind":"scope","id":"CA-ART-9"},{"role":"body","kind":"party","id":"K"},{"role":"conviction","kind":"action","id":"V"},{"role":"originalCourt","kind":"party","id":"C"},{"role":"retrial","kind":"action","id":"R"}]}}}],"dispute":{"timeline":{"asOf":"2026-10-15","events":{"criminalActDate":"2026-09-29"}},"facts":{"completedAgeAtActYears":13}}}
```

## 시간과 증거의 구획

[입력 검사](../../lean/LexKernel/Ports/ReviewBatch.lean)는 비어 있지 않은 `normReviews`와 하나의 `dispute`를 요구한다. 각 행의 `record`에는 `normReview`, `grounding`, `timeline`, `facts`를 두고 필요하면 `slotInputs`와 `procedure`를 둔다. 결정 근거를 선언한 법률 묶음과 그 묶음이 준용한 규칙의 관찰만 허용한다. 현재 등록한 정책은 결정일을 가리키는 사건 하나와 결정·대상 역할을 가진다. 별도 정책을 추가할 때도 이 대응을 확인해야 한다.

| 날짜 | 위 입력에서의 의미 |
|---|---|
| 9월 29일 | 본안이 평가할 행위일이다. |
| 9월 30일 | 결정일이다. 이 입력에서 얻은 배타적 종료일도 이날이다. 소급 경로의 기준일은 더 이를 수 있다. |
| 10월 3일 | 결정 기록의 기준일이다. 이 시점 이후의 사건·기록·증거 공개·적용일은 해당 행에 넣을 수 없다. |
| 10월 15일 | 완성된 결정 기록의 본안 공개일이다. 결정 기록 기준일 이상이고 본안 기준일 이하여야 한다. 여기서는 본안 기준일과 같다. |

예시에서 행위일을 9월 30일로 옮기면 해당 판본은 본안의 적용 규칙에서 빠진다. 공개일은 본안이 이 기록을 채택할 수 있는지를 정한다. 기존 단건 입력과 마찬가지로 판본의 종료일은 지정한 근거 경로가 결정한다. 외부에서 종료일이나 근거의 진리값을 정할 수 없다.

본안은 자신의 일반 사건 입력과 선택적 `grounding`을 사용한다. `effectQuery`는 본안에서만 허용한다. 시험용 부분 규칙, 민감도 분석, 중첩 평가, 관계별 배분은 이 요청에 넣을 수 없다. 결정 기록의 사실·슬롯·근거 판단·역할 바인딩은 본안 증거로 전파되지 않는다.

Lean에서 직접 호출할 때도 [`ReviewBatch.execute`](../../lean/LexKernel/Application/ReviewBatch.lean)에 하나의 법령 목록과 프로필, 당사자 제약, 심사 정책, JSON 요청을 넘긴다. 호출자가 별도 법령을 담은 행이나 기록 준비 함수를 끼워 넣을 수 없다. 각 행은 같은 목록에서 구체화되고 검증된 결과와 함께 보관된다. 기간 변경은 그 목록에 적용한 뒤 본안의 바인딩을 별도로 적용한다. [직접 호출 검사](../../lean/LexKernel/ReviewBatchTests.lean)는 규칙 ID를 유지하고 심사 근거의 요건만 뒤집거나 대상 원문만 교체했을 때 이전 결과를 재사용할 수 없음을 확인한다.

본안은 별도의 해석 제안 없이 평가를 마친 결과다. Lean은 이 응답을 만들 때 증거 제안용 슬롯 목록과 관찰 이름을 덧붙이지 않는다. 따라서 직접 실행과 `lexctl eval` 모두 `dispute`에서 `proofSlotIds`와 `admittedObservations`를 반환하지 않는다. 판정의 근거 경로와 슬롯 의존성은 그대로 확인할 수 있다.

## 충돌과 결과

- 각 행의 [`evaluationPaths`](edition-review.md#원문-판본과-본안의-선택-경로)는 본안이 선택한 법령에서 읽는다. `authority`에는 해당 결정 기록에서 실제로 지지된 근거 규칙을 사용한다. 준용 경로가 근거인 경우에도 그 원문과 구체화한 판단이 유지된다.
- `id`는 대상별 효과 한 건의 식별자다. 같은 ID로 JSON 객체의 필드 순서만 다른 동일한 행을 다시 보내도 한 번만 채택한다. 공개일이나 본안과 무관한 사실 하나라도 다르면 충돌이다. 배열의 순서는 내용에 포함된다.
- 같은 `scope`와 결정 행위 ID를 쓰는 여러 효과는 결정일이 같고 실제 대상 규칙이 겹치지 않아야 한다. 서로 다른 조항의 판단 자료와 기록·공개일은 다를 수 있다. 한 결정의 법률 전체와 그 일부를 중복 지정할 수 없다.
- [실행기](../../lean/LexKernel/Application/ReviewBatch.lean)는 ID 순으로 `normReviews`를 반환한다. `authority`는 결정의 근거 경로, 구체화한 판단과 원문 정보를 담는다. `boundary`는 그 기록 자체의 기준일이며 처음부터 상실이면 `null`이다. `original`은 전체 처리 전 판본, `projected`는 **모든** 승인된 효과를 적용한 뒤의 판본이다. `dispute`는 그 판본으로 다시 컴파일한 본안 결과다.
- 판본이 모호하거나 어떤 결정의 지지가 미정이면 본안 전체의 평가를 보류한다. 지지 미정은 `error`의 `undetermined cessation boundary`와 해당 기록의 ID로 구별한다. [회귀 검사](../../tests/review-batch.test.mjs)는 같은 결정의 복수 조항, 중복과 모순, 미공개 기록, 원본과 본안의 분리를 포함한다.

기록 ID, 결정의 존재와 대상의 대응, 공통 결정일 외의 기록 간 사실관계, 결정들 사이의 우선관계는 별도 검토 대상이다. 이 경로는 기록의 진위를 인증하거나 서로의 효력을 취소하는 결정을 자동으로 조정하지 않는다.
