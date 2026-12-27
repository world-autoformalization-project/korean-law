# 관계의 범위와 집단별 배분

[유한 관계](../../lean/LexKernel/Semantics/FiniteRelation.lean)의 각 행은 고유한 자료형과 소속 상태를 가진다. 참은 확정 구성원, 미정은 가능한 구성원, 거짓은 제외된 행이다. `openWorld`가 참이면 관찰하지 못한 구성원도 있을 수 있다.

| 연산 | 의미 |
|---|---|
| `filter`, `groupBy`, `orderBy` | 소속과 조건의 논리곱, 관찰한 키별 분할, 지정한 순서로 정렬 |
| `existsWhere`, `forAll` | 열린 명단에서 확정 증인이나 반례가 없으면 미정. 닫힌 빈 명단에서는 각각 거짓과 참 |
| `aggregate`, `quorum` | 음수가 아닌 가중치를 합산하고 하한과 상한을 정족수와 비교. 가능한 구성원은 상한에만 기여 |
| `share` | 다른 청구인들의 합계 구간을 사용해 [비례배분 경계](../../lean/LexKernel/Semantics/ProRata.lean)를 계산 |

`aggregate_sound`는 각 행의 실제 기여액이 소속을 반영한 구간에 속할 때 합계의 경계를 증명한다. 열린 명단의 추가 기여액에는 유한한 상한을 두지 않는다. `uncertain_no_guarantee`와 `open_no_guarantee`는 각각 미확정 자격과 열린 명단에서 배분 하한이 0임을 보인다. [가상 상속과 의결](../../lean/LexKernel/RelationTests.lean)은 같은 연산으로 상속인 추가에 따른 지분 변화, 의석 공석과 출석 가중치를 검사한다. 이 예시의 수치는 법령에 등록하지 않았다.

## 배분 가능 금액

정수식의 계산 결과와 배분 가능한 수량을 구분한다. `Bounds.ofInterval`은 정수 구간과 0 이상 정수의 교집합을 구한다. 예를 들어 −5원에서 2원 사이는 0원에서 2원 사이로 제한할 수 있다. −5원에서 −1원 사이는 가능한 금액이 없으므로 입력을 거부한다. 한도와 각 후보의 금액을 먼저 검사한 뒤 여러 후보의 범위를 합친다. 서로 모순된 경계도 거부한다.

[경계 변환](../../lean/LexKernel/Semantics/FiniteRelation.lean)의 `ofInterval_exact`과 `ofInterval_none`은 가능한 금액이 보존되고, 변환을 거부하는 경우가 정확히 가능한 비음수 금액이 없는 경우임을 보인다. [share_sound](../../lean/LexKernel/Semantics/AllocationSafety.lean)는 각 구성원의 기여와 한도가 가정한 구간 안에 있을 때 비례배분액도 계산된 범위 안에 있음을 증명한다. 알려진 참여자 외의 추가 기여액은 열린 명단에서 허용한다. 이 정리가 특정 명단의 누락 여부나 법적 자격을 판정하지는 않는다.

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

공동 권리의 상대방은 모든 구성원의 명시적 역할 지정을 모아 결정한다. 서로 다른 상대방을 지정하면 오류다. [관계 식별자 검사](../../lean/LexKernel/Semantics/RelationInput.lean)는 JSON과 Lean 직접 입력에서 계약 ID, 범위, 역할명과 당사자 ID가 비어 있거나 한 역할이 중복 지정된 경우를 거부한다. 당사자 ID에는 `[`로 시작하는 값을 쓸 수 없다. 이 접두사는 입력 검사 후 계약별 역할과 가구를 표현하는 내부 JSON 배열 식별자에 예약했다.

`roleBindings`에는 지위의 당사자, 대항력 판단의 상대방, 법령이 지정한 동일인·집단·범위 역할만 쓴다. 예를 들어 `household`의 철자가 틀리면 계약을 별개 가구로 계산하지 않고 오류를 반환한다. 범위 역할 `house`는 생략할 수 있으며, 지정하면 같은 행의 `scope`와 같아야 한다. 공동 권리의 상대방과 달리 각 계약의 개별 임대인은 서로 달라도 된다. [역할 목록과 지위 치환의 일치](../../lean/LexKernel/Semantics/Relations.lean)는 `bindEffects_agree`로 증명한다.

[회귀 검사](../../tests/relations.test.mjs)는 직접 실행과 Rust CLI, 1원 경계, 같은 사람의 반복 계약, 미정 집단, 서로 다른 주택과 누락된 금액을 대조한다.

## 여러 공동 상한의 병행 평가

`AggregateCap.entitlementId`에 근거 규칙을 지정하면 집단별로 해당 규칙의 첫 결론(`primary`) 지지와 금액 규칙의 지지를 함께 요구한다. 두 경로를 같은 집단에 귀속해 추적한다. 근거 규칙 자체가 없으면 선언 오류다. 근거 규칙의 해당 판본이 누락된 경우에는 이력이 열려 있으면 금액 상한의 가능성을 보존하고, `closedHistory`로 부재가 확정되면 배분액은 0이다. 하나의 자격은 여러 배분금의 근거가 될 수 있다. 공동 금액을 내는 규칙을 다른 배분의 자격으로 재인용하는 연쇄는 다루지 않는다. 배분금의 산정과 집단 구성이 필요한 경로를 첫 결론만으로 대체할 수 없기 때문이다. 양쪽 금액에 공통 자격이 필요하면 독립한 자격 규칙으로 분리하고 두 금액 모두 그 규칙을 지정한다.

`none`이면 금액 규칙의 지지를 사용한다. `delegatedFrom`은 수권 근거를 연결하며 그 자체로 배분 자격 요건을 더하지 않는다. 주택임대차보호법 시행령의 공동 상한은 법 제8조 제1항의 권리를 별도로 요구한다. 기존 Lean 선언을 이전할 때 세 필드 튜플의 마지막에 `none` 또는 `some "근거 규칙 ID"`를 추가한다. 내보낸 JSON에는 각각 `null` 또는 문자열이 기록된다.

한 규칙에서 여러 금액을 내는 경우에도 금액별 자격을 다르게 지정할 수 있다. [회귀 사례](../../lean/LexKernel/AllocationTests.lean)의 `distinctEntitlements`는 같은 규칙의 두 금액을 서로 다른 자격으로 심사한다. 개별 배분금의 근거는 `groups[].sharedSupport`에 각각 유지한다. 공동 지위가 여러 배분금을 동시에 뒷받침하면 `support.records`는 그 지위에 실제로 채택된 경로들의 슬롯·합의 의존성을 구성원별로 합쳐 표시한다. 거절된 배분금의 자격 근거는 합치지 않는다.

한 사건의 관계 목록을 각 AggregateCap 선언에 적용한다. 단일 체계의 출력은 그대로다. 체계가 여러 개이면 amounts는 선언 순서로 금액 키를 나열하며 groups와 allocations의 각 항목에 amount가 붙는다. 같은 관계의 일반 지위는 한 번만 유지하고, 집단에 귀속되는 근거는 관계와 생산자 규칙을 함께 사용해 찾는다.

한 행의 범위는 하나이므로 scopeRole이 서로 다르거나 amountKey가 중복되면 거부한다. 같은 권리를 서로 다른 집단에 귀속시키는 선언도 거부한다. [검사](../../lean/LexKernel/AllocationTests.lean)는 독립적인 두 상한과 미정 명단을 합성 법령으로 검증한다. 상한 사이에 하나의 재원을 경쟁 배당하는 우선순위는 여기서 추론하지 않는다.

배분 금액의 생산자와 명시한 권원에는 해당 배분 단위가 적용된다. 한 단위에서 판단한 규칙의 지지가 다른 단위의 금액이나 권원에 쓰이거나, 계약별로 내보내는 법적 효과나 경합 건수를 바꿀 수 있으면 그 조합을 거부한다. 예를 들어 두 계약을 합친 뒤에 자격을 잃었을 때 같은 자격을 보조 규칙으로 읽어 계약별 금액을 다시 받을 수 없다.

[Grouping.checkSupport](../../lean/LexKernel/Semantics/Grouping.lean)는 판본을 고르기 전에 모든 분기에서 이 경로를 확인한다. 공개 판단의 상관관계, 지정한 지지 경로와 규범의 대체 근거, 예외와 위계상 유효한 반박, 배제와 무효화까지 따라간다. 효력만 묻는 경로에는 무효화만 영향을 준다. 현재 행에서 실행되지 않는 분기도 포함한다. 관찰이나 위임 근거만 공유하는 경우와 배분·법적 효과·경합에 쓰지 않는 보조 판단은 다른 단위에서도 사용할 수 있다.

반대로 개별 계약의 효과로 내보내는 판단을 집단 권원으로 사용하려면 권원을 명시해야 한다. 두 중간 규칙이 같은 개별 지위를 읽더라도 그 지위를 집단별로 다시 판단할 수는 없다. 이 제한은 개별 효과로 표시되는 바로 그 결론에 적용한다. 같은 규칙의 별도 보조 판단을 사용하거나 그 규칙이 집단 권원에 배제·반박을 제기하는 경우에는 집단별 심사를 유지한다.

## 개체 식별과 유한 양화

[Grounding](../../lean/LexKernel/Semantics/Grounding.lean)은 계약, 당사자, 행위, 물건 등 개체 종류와 역할을 서명으로 정한다. 계약의 두 당사자와 물건이 모두 같아도 계약 식별자를 포함하면 별개의 판단이다. typed/v1은 이 인코딩에 사용하는 술어다. 임의의 문자열을 손으로 조립하는 선언과 혼용하지 않는다. ground_eq와 [compiled_identity](../../lean/LexKernel/Semantics/GroundingProofs.lean)는 이 경로에서 서로 다른 원자가 같은 판단으로 합쳐지지 않음을 보인다. lowered_identity는 두 판단이 모두 선택된 프로그램의 키에 있다는 조건에서 성립한다.

keyed는 행의 값과 별개인 식별자를 검사한다. 빈 키와 중복 키를 거부한다. 폐쇄되고 소속이 확정된 명단에 대해서만 전칭과 존재 양화를 전개한다. expansion_preserves가 전개한 식의 평가를 각 원소에 대한 식의 조합과 연결한다. 명단의 실제 완전성은 외부 가정이다.

비율 정족수는 찬성 부분집합과 모집단의 나머지를 분리해 같은 항을 양변에 중복 산입하지 않는다. 분자 집합이 모집단의 일부인지 검사하며 빈 모집단과 부분 명단은 [경계 사례](../../lean/LexKernel/GroundingTests.lean)에서 확인한다. 이 Lean 작성 경로는 기존 원자와 명부의 의미론을 재사용하며 모든 과거 법령의 역할 문자열을 자동으로 변환하지 않는다.

## 사건별 명제 결합

단일 사건의 `grounding`은 [등록 묶음](../../lean/LexKernel/Laws/Profiles.lean) 하나의 모든 역할을 요구한다.

```json
{"timeline":{"asOf":"2026-06-01"},"grounding":{"scope":"session-1","profile":"assembly","bindings":[{"role":"assembly","kind":"party","id":"A"},{"role":"motion","kind":"action","id":"M1"}]}}
```

동일한 법령상 서명을 공유하는 주결론·추가 결론·반박·전제·특정 경로 및 허용된 합의 명제를 컴파일 전에 함께 치환한다. 외부 입력은 기존 합의 허용 목록 검사를 먼저 통과해야 한다. `Signature.within`으로 사건 범위를 추가하고 `instantiate`로 역할의 전단사와 종류를 확인한다. 결과 키는 `typed/v1`이며 역할 순서는 선언으로 정한다. 한 역할의 동일성은 그 묶음 안에서만 공유한다. 여러 묶음에 같은 행위 역할이 있고 법률관계의 미지정 행위 범위가 그 이름만으로 결합을 요구하면 모호성 오류를 낸다. 이미 지정된 행위와 다른 묶음의 일반 역할에는 영향을 주지 않는다. 한쪽 지위만 선언했어도 다른 쪽의 상관 지위와 충돌하는 치환은 거부한다.

한쪽의 청구권과 상대방의 대응 의무가 같은 법률관계를 나타내면 양쪽 모두 같은 행위에 결합한다. 청구권으로 적은 결론은 청구권으로, 의무로 적은 규범 전제는 의무로 유지한다. [치환 범위의 동치 정리](../../lean/LexKernel/Semantics/Specialize.lean) `mem_bindingDomain`은 치환 후보가 선언된 판단과 정규형이 같은 판단에 정확히 한정됨을 보인다. [결합 검사](../../lean/LexKernel/NormTests.lean)는 규범 근거와 전제의 네 가지 표기 조합, 준용 후 근거, 상관 지위로 제출한 합의, 권능 행사와 의무 이행·위반 경로를 확인한다. 행위 매개변수와 철자가 같은 고정 범위나 세부 표지는 그대로 둔다.

[단건](../../lean/LexKernel/NormativeIR/Profile.lean)의 `Binding`은 제출한 역할·범위와 실제 치환표를 함께 증명한다. [공동 심사](../../lean/LexKernel/Application/JointInput.lean)의 `Expansion`은 등록 법령·프로필·연결·제출 행으로 얻은 법령과 인스턴스를 고정한다. 같은 사건명으로 다른 당사자나 생산자 목록을 대입할 수 없다는 [검사](../../lean/LexKernel/ScopedEffectTests.lean)도 수행한다.

범위는 증거와 시간표 하나에 대응한다. 별도 사건은 JSONL의 별도 줄에 보낸다. 분배의 `relations` 입력과 혼합하지 않는다. 선택하지 않은 묶음, 기존에 이미 구체화한 취소 사유 키와 호펠드 지위는 원형을 보존한다. 이 인터페이스는 사건 간 증거 병합이나 동일인의 자동 식별을 수행하지 않는다.

단일 사건과 공동 추론은 [같은 기준](../../lean/LexKernel/Semantics/Specialize.lean)으로 의무의 대상인 `obligations[].objectId`를 구체화한다. 해당 의무의 모든 이행 경로가 같은 객체 역할을 선언하고 그 판단들이 선택한 묶음에 속할 때 그 역할의 식별자를 쓴다. 고정된 객체 이름이나 다른 묶음에만 있는 동명 역할은 그대로 둔다. 법률안 공포 의무의 대상은 법률안, 재처분의무의 대상은 이전 신청이다. 임명 의무에서는 자리(`justiceSeat`)가 대상이고 권능을 행사한 개별 임명(`justiceAppointment`)은 `duty.scopes[].instance`로 구분한다. 발생과 이행 이력의 대상은 [단일 사건](../../tests/obligation-grounding.test.mjs)과 [공동 사건](../../tests/joint.test.mjs)에서 대조한다.

## 여러 법적 객체의 공동 추론

아래 한 줄을 `node scripts/run.mjs eval`에 전달한다. 의결의 표결 명단과 날짜는 첫 행에, 이송과 공포에 관한 자료는 둘째 행에 둔다.

```jsonl
{"openWorld":false,"timeline":{"asOf":"2026-02-28"},"joint":[{"grounding":{"profile":"assembly","scope":"vote","bindings":[{"role":"assembly","kind":"party","id":"A"},{"role":"motion","kind":"action","id":"B"}]},"facts":{"assemblyOrdinaryVote":true},"timeline":{"events":{"billVoteDate":"2026-02-01"}},"rosters":{"assemblyMembers":{"openWorld":false,"rows":[{"id":"m","class":"yes","included":true}]}}},{"grounding":{"profile":"legislation","scope":"law","bindings":[{"role":"bill","kind":"action","id":"B"},{"role":"assembly","kind":"party","id":"A"},{"role":"government","kind":"party","id":"G"},{"role":"incumbent","kind":"party","id":"P"},{"role":"promulgator","kind":"party","id":"P"},{"role":"returningOfficer","kind":"party","id":"P"}]},"facts":{"assemblyMotionIsBill":true,"billPromulgatedBySpeaker":false,"noBillReturnWithin15Days":true},"timeline":{"events":{"billGovernmentReceiptDate":"2026-02-02","billPromulgationDate":"2026-02-10"}}}]}
```

[등록된 연결](../../lean/LexKernel/Laws/Joint.lean)에서 정한 모든 역할을 입력한다. 행마다 고유한 `scope`가 필요하고 묶음별 기본 식별자도 중복할 수 없다.

| 묶음 | 기본 식별자 | 그 밖의 필수 역할 |
|---|---|---|
| assembly | motion (action) | assembly |
| legislation | bill (action) | assembly, government, incumbent, promulgator, returningOfficer |
| impeachment | impeachmentMotion (action) | assembly, officer, office (scope), constitutionalCourt |
| actingPresidency | actingTerm (scope) | president, substitute |
| appointment | justiceAppointment (action) | candidate, justiceSeat (scope), constitutionalCourt, incumbent, appointer |
| court | constitutionalCourt | 없음. 해당 기관의 임명·퇴임 기록이 완전하다는 신고 |

괄호가 없는 역할은 `party`다. 임명과 소추는 각각 고유한 행위이며 일반 표결과 식별자를 공유할 수 없다. 표결과 법률안은 `assembly`가 같고 `motion = bill`일 때만 연결한다. `incumbent`는 재직자로 신고한 개인이며 공포·환부·임명의 행사자는 각각 정한다. 재직자와 다르면 그 재직자의 대행자 중 행사자에 해당하는 기간을 적어도 하나 제시해야 한다. 대행 개시·종료와 순위는 대행 행에, 개별 행위의 `.inActingScope`는 행사 행에 둔다. 재직자 자신의 행사는 신고한 모든 대행 기간에 비추어 검사한다. 같은 재직자의 여러 대행 기간은 기록일에 보이는 날짜로 서로 겹치지 않음이 확인되어야 한다. 앞 기간의 종료일에 다음 기간이 시작할 수 있다. 같은 대행자가 다시 대행할 때에는 행사일에 적용되는 기간의 개시·순위·종료를 따로 확인한다. 이전 기간의 권한으로 뒤의 공백기나 근거가 없는 새 기간의 행사를 허용하지 않는다.

`office = presidency`는 대통령직으로 예약한다. 재직자 자신은 해당 직위의 소추, 대행자는 자기 본래 직위의 소추에 대해 행사 제한을 검사한다. 대행자에 대한 정지의 범위는 소추별 `KR-SLOT-71-SUSPENSION`에서 근거와 이유를 갖춘 법률 평가로 받는다. 동일 행위자라도 다른 소추의 판단을 복사하지 않는다. 행사자와 소추 대상자의 동일성, 대통령직 여부, 대행 여부는 바인딩으로 정해지므로 대응하는 사실이나 별도 대행권 요약으로 덮을 수 없다. 연결된 소추가 여럿이면 각 행사일에 모든 사건의 요건을 적용한다. [검사](../../tests/joint.test.mjs)는 송달 전 공포와 송달 후 임명의 차이, 다른 직위와 대행자, 자료의 적용일과 공개일, 잘못된 연결을 대조한다.

[공동 사건의 검증](../../lean/LexKernel/JointCoverageTests.lean)에서 행마다 규칙이 하나 이상 있어야 한다. 같은 규칙 ID를 한 행에 두 번 쓸 수 없다. 준용으로 자동 생성되는 규칙은 현재 공동 전개 범위에 포함되지 않는다. 생성 규칙만 요청하면 오류를 반환한다. 일반 유한 양화의 빈 명단에서 전칭은 참, 존재는 거짓인 성질은 유지한다.

`instantiate_covers`와 `Covers.producer_iff`는 입력 순서대로 바인딩한 각 행의 생산자 주소가 한 번씩 전개됨을 보인다. `validate_closed`는 가져온 행의 바인딩·판단·규칙 목록이 명단의 실제 행과 일치함을 보인다. 가져온 판단과 명시적으로 없는 판단은 전제에만 사용할 수 있다. 생산하는 제도적 판단과 자신의 규범·의무 이력에 쓰는 판단은 해당 행에 바인딩해야 한다. `copied_commitments`는 원래 규칙과 각 연결 분기에 기록한 해석 근거를 보존함을 보인다.

[공동 전개](../../lean/LexKernel/Semantics/Joint.lean)는 `Profile.bind`와 `Keyed.instantiate`를 거쳐 원문을 보존한 생산자들을 만든다. 규칙 ID와 관측 키는 두 문자열 `[scope,원래 이름]`의 JSON 배열을 직렬화한다. 결과의 `instances[].producers`에서 규칙별 주소를 찾고 `judgments[].paths`에서 다른 행의 전제와 원문을 확인할 수 있다. `position_scope`는 지위 정규화 뒤에도 행의 구별을, `joined_precondition`은 각 층의 임의 상하한에서 전개된 요건이 각 소추에 대한 논리곱과 대행자 본인의 기간들에 대한 논리합으로 평가됨을 증명한다.

지위에서 실제 당사자와 배정하지 않은 직위 역할을 구별한다. 역할은 `["role",역할명]`, 대괄호로 시작하는 당사자 식별자는 `["entity",식별자]`로 직렬화한다. 지위의 `binding.` 한정자는 사건에 대입된 식별자를 나타낸다. 제도적 결론의 동일성은 원 서명의 역할로 정한다. 같은 법률을 본인과 대행자 중 누가 공포했는지 확인하려면 제도적 결론과 함께 생산자 및 `instances`의 행사자 바인딩을 확인한다.

전체에 하나의 기준일과 절차를 쓴다. [입력 처리](../../lean/LexKernel/Ports/Joint.lean)는 사건일·기록일과 증거의 적용일·공개일을 원래 행에 결합한다. 같은 날의 행사는 같은 고정점을 읽는다. `openWorld:false`는 관련 행을 모두 제공했다는 가정이다. 각 행의 인원 명단은 별도로 열어 둘 수 있다. 재직자 신고와 명단의 실제 완전성은 외부 가정이다. 공동 평가에서 허용한 묶음 외의 규칙, 임의의 합의·연결, 부분 규칙 지정, 공동 배분은 받지 않는다.

### 재판관의 현재 구성

임명 행에 다음 행을 추가하면 해당 기관에 관해 기준일까지 드러난 임명과 퇴임 기록을 모두 제시한 것으로 본다. 이 행에 사실·명부·결과를 넣으면 거부한다. 이 신고를 생략하면 `courtOccupancy`가 연결된 임명만 집계하고 제111조 제2항의 기관 구성 규칙은 실행하지 않는다.

```json
{"grounding":{"profile":"court","scope":"inventory-CC","bindings":[{"role":"constitutionalCourt","kind":"party","id":"CC"}]}}
```

[재직 관계](../../lean/LexKernel/Semantics/Occupancy.lean)는 각 임명일의 행사 결론을 읽는다. 권능과 의무만으로는 재직을 인정하지 않는다. 임명 행에 `timeline.events.justiceTermEnd`를 주면 별도로 확인한 임기 종료일 당일부터 해당 임명의 재직을 제외한다. 입력하지 않으면 별도 임기 만료가 기록되지 않은 것으로 본다. 임기 길이나 연임의 적법성을 계산하지 않는다. 파면은 `constitutionalCourt`가 같고 `office = justiceSeat`, `officer = candidate`인 소추의 제65조 제4항 결론과 심판일을 결합한다. 심판일과 같은 날의 임명은 선후를 알 수 없으므로 미정이다. 뒤늦은 기록은 공개 전 결론을 바꾸지 않는다.

`claims`는 근거 규칙과 날짜, 개별 임명에 따른 현재 상태, 경합을 반영한 소속을 구별한다. 같은 사람이 두 자리에 있거나 한 자리에 두 사람이 남을 수 있으면 승자를 정하지 않는다. 임명일에 다른 사람이 차지하던 자리가 뒤에 비어도 그 임명을 소급해 확정하지 않는다. 선출·지명·나머지 몫은 임명별 `justiceSeats`에서 후보자 한 명의 분류를 가져와 제111조 제3항의 자리 수를 적용한다. 명단 안의 행 번호는 해당 임명에만 쓰고 기관 안에서 사람의 동일성은 `candidate`로 정한다. `linkedLower`는 경합이 없는 확정 인원, `linkedUpper`는 가능한 사람 수·자리 수·몫별 상한으로 제한한 값이다. 실제로 이 상한에 도달할 수 있는 조합이 반드시 존재하는 것은 아니다.

완전한 기록을 신고한 기관은 확정 인원과 익명의 미정 인원을 합친 명단으로 제111조 제2항을 다시 평가한다. `observer`가 가리키는 규칙의 근거와 결론은 `rules`, `judgments`에서 확인한다. 개별 임명의 공석·자격 자료는 여전히 행별 입력이다. 경합은 기관 구성 판단에서 미정으로 남고 개별 행사의 적법성까지 취소하지 않는다. 정원 판단이 파면이나 임명에 다시 영향을 주지 않도록 역방향 의존을 검사한다. 제113조 제1항의 사건별 참여와 찬성은 독립된 명부를 쓴다.

Lean의 `Application.deriveOccupancy`는 같은 설정과 행, 사건에서 관찰자용 명단을 반영한 사건과 `courtOccupancy` 보고서를 함께 돌려준다. 기존 `Application.occupancy`처럼 계산된 인원에 다른 정원을 적용해 개인별 소속만 다시 표시할 수 없다. [의미론](../../lean/LexKernel/Semantics/Occupancy.lean)에서 한 번 계산한 소속을 확정 인원, 관찰자 명단 및 보고서가 공유한다. [회귀 검사](../../lean/LexKernel/OccupancyReportTests.lean)는 같은 두 임명을 정원 1명과 2명으로 각각 계산해 소속과 명단의 일치를 확인한다. CLI 입력과 응답 필드는 그대로 유지된다.
