# 관찰 이름과 입력 위치

[형식 검사](../../lean/LexKernel/Semantics/ObservationKeys.lean)는 규칙 전체에서 관찰의 종류를 수집한다. 규칙의 적용 구간, 조건식 분기, 준용 전개와 단계 조합에 따라 같은 이름이 다른 종류로 바뀌지 않아야 한다.

| 관찰 | JSON 위치 | 예 |
|---|---|---|
| 사실·수량·표 선택 값 | `facts` | `tenantNotifiedBefore2Months`, `depositWon`, `region` |
| 외부에서 평가할 요건 | `slotInputs` | `CIVIL-SLOT-MATERIAL-MISTAKE-FACTS`와 `CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT` |
| 사건 발생일 | `timeline.events` | `leaseExpiryDate` |
| 모집단 | `rosters` | `assemblyMembers` |

`timeline.asOf`는 조회 기준일이다. `recorded`는 사건을 기록한 날이고 `evidenceFrom`과 `disclosed`는 사실 또는 슬롯 자료를 적용하거나 확인할 수 있게 된 날이다. 한 이름을 여러 입력 위치에 동시에 쓰거나 날짜 필드의 철자를 잘못 쓰면 [입력 포트](../../lean/LexKernel/Ports/CaseInput.lean)가 공개 여부를 거르기 전에 거부한다. 외부 해석이 쓰는 별도 사실 이름까지 전부 등록해야 하는 것은 아니다. 임의의 별도 키가 실재하는 대상과 맞는지는 이 검사로 확인되지 않는다.

## 누락과 형식 오류

해지 통지 권능의 요약 전제만 제시한 경우와 만료일을 추가해 상세 경로가 열렸지만 자료가 여전히 부족한 경우는 결론이 달라질 수 있다. `facts.leaseExpiryDate=true`는 만료일 자료가 될 수 없다. 이 입력은 상세 경로를 선택하거나 법적 미정을 만들기 전에 오류로 반환한다. [공개 경로 검사](../../tests/evidence-keys.test.mjs)가 세 경우를 나누어 확인한다.

Lean 작성 API는 분기 조건이 읽는 키를 적어도 한 곳의 사실·날짜·슬롯으로 선언하도록 요구한다. 선택적으로 연결한 행이 빠지면 그 행에서만 제공 가능한 키를 분기 조건에서 제외한다. 다른 키와 합의된 판단은 그대로 사용한다. 내부 `Case`는 입력을 조회하는 함수이므로 임의의 미사용 이름 전부를 열거할 수 없다. [직접 호출 검사](../../lean/LexKernel/InputSchemaTests.lean)는 분기 선택을 바꾸는 키를 확인한다.

[순환 조합](../../lean/LexKernel/Semantics/CyclicComposition.lean)과 [단방향 전달](../../lean/LexKernel/Semantics/Composition.lean)은 생성한 이름을 선언한 포트로만 읽게 한다. 표의 기준일, 사건일, 명부, 부재 검사, 요약 분기 같은 간접 참조와 증명책임의 재지정은 거부한다.
