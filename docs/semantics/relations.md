# 관계의 범위와 집단별 배분

[유한 관계](../../lean/LexKernel/Semantics/FiniteRelation.lean)의 각 행은 고유한 자료형과 소속 상태를 가진다. 참은 확정 구성원, 미정은 가능한 구성원, 거짓은 제외된 행이다. `openWorld`가 참이면 관찰하지 못한 구성원도 있을 수 있다.

| 연산 | 의미 |
|---|---|
| `filter`, `groupBy`, `orderBy` | 소속과 조건의 논리곱, 관찰한 키별 분할, 지정한 순서로 정렬 |
| `existsWhere`, `forAll` | 열린 명단에서 확정 증인이나 반례가 없으면 미정. 닫힌 빈 명단에서는 각각 거짓과 참 |
| `aggregate`, `quorum` | 음수가 아닌 가중치를 합산하고 하한과 상한을 정족수와 비교. 가능한 구성원은 상한에만 기여 |
| `share` | 다른 청구인들의 합계 구간을 사용해 [비례배분 경계](../../lean/LexKernel/Semantics/Approx.lean)를 계산 |

`aggregate_sound`는 각 행의 실제 기여액이 소속을 반영한 구간에 속할 때 합계의 경계를 증명한다. 열린 명단의 추가 기여액에는 유한한 상한을 두지 않는다. `uncertain_no_guarantee`와 `open_no_guarantee`는 각각 미확정 자격과 열린 명단에서 배분 하한이 0임을 보인다. [가상 상속과 의결](../../lean/LexKernel/RelationTests.lean)은 같은 연산으로 상속인 추가에 따른 지분 변화, 의석 공석과 출석 가중치를 검사한다. 이 예시의 수치는 법령에 등록하지 않았다.

## 입력과 판정 순서

저장소 루트에서 빌드 후 아래 한 줄을 `node scripts/run.mjs eval`에 전달한다.

```jsonl
{"openWorld":false,"relations":[{"id":"A","scope":"home","roleBindings":{"tenant":"P","household":"F"},"timeline":{"asOf":"2026-06-01","events":{"earliestMortgageDate":"2024-03-01"}},"facts":{"depositWon":100000000,"region":"seoul","houseValueWon":220000000,"hasOpposingPowerBeforeAuctionReg":true,"subsequentToLeaseholdRegOrder":false}},{"id":"B","scope":"home","roleBindings":{"tenant":"Q","household":"F"},"timeline":{"asOf":"2026-06-01","events":{"earliestMortgageDate":"2024-03-01"}},"facts":{"depositWon":65000001,"region":"seoul","houseValueWon":220000000,"hasOpposingPowerBeforeAuctionReg":true,"subsequentToLeaseholdRegOrder":false}}]}
```

1. [법령의 집단 선언](../../lean/LexKernel/Laws/Decrees/HousingLeaseDecree.lean)이 동일인 역할, 집단 역할, 합산할 수량과 일치해야 하는 정보를 지정한다. 같은 `scope` 안에서 동일한 `tenant`의 여러 계약을 합치고, 같은 `household`를 명시한 사람도 합친다. 가구 식별자는 사용자가 제시한 공동생활 판단이다. 커널이 주소에서 추정하지 않는다.
2. [집단 구성](../../lean/LexKernel/Semantics/Grouping.lean)은 한 사람의 계약 중 하나에 확인된 가구가 있으면 다른 계약에도 적용한다. 가구 생략은 별도의 공동생활 연결을 추가하지 않는다. 관계가 불분명하면 `roleBindings.household`에 `null`을 준다. 동일인이 서로 다른 가구에 속하거나 같은 집단의 기준일·지역·주택가액·담보일·절차가 다르면 오류다.
3. [배분](../../lean/LexKernel/Application/Allocation.lean)은 집단별 합계로 소액 자격과 보호금액을 다시 계산한다. 위 예시에서 합계 165,000,001원은 등록한 서울 기준액보다 1원 크므로 배분은 0원이다. 한 계약의 금액이 빠지면 관찰한 일부 금액으로 합계를 확정하지 않는다. 적용할 버전이 없으면 오류를 반환한다.
4. `groups`의 `members`는 계약 ID 목록이다. 정렬상 첫 계약 ID로 `allocations`의 한 항목과 연결한다. 그 항목은 집단 전체의 금액이다. 구성원 사이의 내부 분배를 결정하지 않는다. 확인된 집단에서 구성원별 자격 판단이 갈리면 집단 자격은 미정이다.

가구 연결이 미정이고 합쳐질 수 있는 다른 집단이 있으면 같은 범위에서 경쟁하는 집단까지 `groupingCertain=false`로 표시한다. 닫힌 명단에서 한 집단만 남으면 이 영향은 없다. `observedTotal`은 현재 확인한 연결만 반영한다. 확인된 구성원의 보증금 합계를 하한으로, 닫힌 명단에서 같은 범위의 모든 보증금을 아는 경우 그 합계를 상한으로 삼는다. 내부 금액 구간은 원 단위 수식에서만 읽는다. 따라서 이미 하한이 기준액을 넘은 집단의 배분은 0원이다. 소속이 미정인 집단에는 양의 금액을 보장하지 않는다. 개별 상한이 모두 동시에 실현된다는 의미도 아니다.

열린 명단은 추가 경쟁 청구가 가능한 경우로 모델링한다. 이미 기록한 계약의 가구 관계까지 미정이면 별도로 `null`을 지정한다. 다른 범위의 결과는 보존한다. 집단이 확정되고 상위 규칙의 권리가 독립적으로 인정되면 금액을 확정할 수 없어도 해당 권리는 `boundEffects`에 남는다.

공동 권리의 상대방은 모든 구성원의 명시적 역할 지정을 모아 결정한다. 서로 다른 상대방을 지정하면 오류다. 직접 입력한 역할 식별자에는 `[`로 시작하는 값을 쓸 수 없다. 이 접두사는 계약별 역할과 가구를 표현하는 내부 JSON 배열 식별자에 예약했다.

[회귀 검사](../../tests/relations.test.mjs)는 직접 실행과 Rust CLI, 1원 경계, 같은 사람의 반복 계약, 미정 집단, 서로 다른 주택과 누락된 금액을 대조한다.

## 여러 공동 상한의 병행 평가

한 사건의 관계 목록을 각 AggregateCap 선언에 적용한다. 단일 체계의 출력은 그대로다. 체계가 여러 개이면 amounts는 선언 순서로 금액 키를 나열하며 groups와 allocations의 각 항목에 amount가 붙는다. 같은 관계의 일반 지위는 한 번만 유지하고, 집단에 귀속되는 근거는 관계와 생산자 규칙을 함께 사용해 찾는다.

한 행의 범위는 하나이므로 scopeRole이 서로 다르거나 amountKey가 중복되면 거부한다. 같은 권리를 서로 다른 집단에 귀속시키는 선언도 거부한다. [검사](../../lean/LexKernel/AllocationTests.lean)는 독립적인 두 상한과 미정 명단을 합성 법령으로 검증한다. 상한 사이에 하나의 재원을 경쟁 배당하는 우선순위는 여기서 추론하지 않는다.

## 개체 식별과 유한 양화

[Grounding](../../lean/LexKernel/Semantics/Grounding.lean)은 계약, 당사자, 행위, 물건 등 개체 종류와 역할을 서명으로 정한다. 계약의 두 당사자와 물건이 모두 같아도 계약 식별자를 포함하면 별개의 판단이다. typed/v1은 이 인코딩에 사용하는 술어다. 임의의 문자열을 손으로 조립하는 선언과 혼용하지 않는다. ground_eq와 compiled_identity는 이 경로에서 서로 다른 원자가 같은 판단으로 합쳐지지 않음을 보인다. lowered_identity는 두 판단이 모두 선택된 프로그램의 키에 있다는 조건에서 성립한다.

keyed는 행의 값과 별개인 식별자를 검사한다. 빈 키와 중복 키를 거부한다. 폐쇄되고 소속이 확정된 명단에 대해서만 전칭과 존재 양화를 전개한다. expansion_preserves가 전개한 식의 평가를 각 원소에 대한 식의 조합과 연결한다. 명단의 실제 완전성은 외부 가정이다.

비율 정족수는 찬성 부분집합과 모집단의 나머지를 분리해 같은 항을 양변에 중복 산입하지 않는다. 분자 집합이 모집단의 일부인지 검사하며 빈 모집단과 부분 명단은 [경계 사례](../../lean/LexKernel/GroundingTests.lean)에서 확인한다. 이 Lean 작성 경로는 기존 원자와 명부의 의미론을 재사용하며 모든 과거 법령의 역할 문자열을 자동으로 변환하지 않는다.

## 사건별 명제 결합

단일 사건의 `grounding`은 [등록 묶음](../../lean/LexKernel/Laws/Profiles.lean) 하나의 모든 역할을 요구한다.

```json
{"timeline":{"asOf":"2026-06-01"},"grounding":{"scope":"session-1","profile":"assembly","bindings":[{"role":"assembly","kind":"party","id":"A"},{"role":"motion","kind":"action","id":"M1"}]}}
```

동일한 법령상 서명을 공유하는 주결론·추가 결론·반박·전제·특정 경로 및 허용된 합의 명제를 컴파일 전에 함께 치환한다. 외부 입력은 기존 합의 허용 목록 검사를 먼저 통과해야 한다. `Signature.within`으로 사건 범위를 추가하고 `instantiate`로 역할의 전단사와 종류를 확인한다. 결과 키는 `typed/v1`이며 역할 순서는 선언으로 정한다. 한 역할의 동일성은 그 묶음 안에서만 공유한다.

범위는 증거와 시간표 하나에 대응한다. 별도 사건은 JSONL의 별도 줄에 보낸다. 분배의 `relations` 입력과 혼합하지 않는다. 선택하지 않은 묶음, 기존에 이미 구체화한 취소 사유 키와 호펠드 지위는 원형을 보존한다. 이 인터페이스는 사건 간 증거 병합이나 동일인의 자동 식별을 수행하지 않는다.
