# 민법 제768조와 제770조의 혈족 및 촌수

[국가법령정보센터 민법](https://www.law.go.kr/LSW/lsInfoP.do?ancYnChk=0&chrClsCd=010202&efYd=20260317&lsiSeq=284415)의 2026년 3월 17일 시행본에서 제768조와 [제770조 두 항](https://www.law.go.kr/LSW/lsLawLinkInfo.do?chrClsCd=010202&lsJoLnkSeq=900526173)을 이식했다. 이 날짜는 이식한 판본의 적용 시작일이다. 이전 판본은 다루지 않는다.

## 사촌의 예

`node scripts/run.mjs eval`에 다음 한 줄을 입력한다.

```json
{"timeline":{"asOf":"2026-06-01"},"facts":{"bloodDegree":4},"pathQuery":{"name":"civilParent","from":"A","to":"B","openWorld":false,"edges":[{"from":"A","to":"X","included":true},{"from":"B","to":"Y","included":true},{"from":"X","to":"P","included":true},{"from":"Y","to":"P","included":true}]}}
```

간선은 **자녀에서 부모로** 향한다. A에서 X를 거쳐 P까지 두 세대, B에서 Y를 거쳐 P까지 두 세대다. 응답의 `pathQuery.commonLegs`는 [2, 2]다. [민법 규칙](../../lean/LexKernel/Laws/Statutes/CivilCode/Kinship.lean)은 다음과 같이 판정한다.

| 규칙 | 확인 대상 | 결과 |
|---|---|---|
| 제768조 | 직계 경로 또는 공통 직계존속이 있어 혈족인가 | 참 |
| 제770조 제1항 | 직계 관계이고 직계 경로의 세수가 제시한 4촌과 같은가 | 거짓 |
| 제770조 제2항 | 직계가 아닌 혈족이고 공통 직계존속까지의 두 세수를 합하면 4인가 | 참 |

제768조는 한 조문에서 하나의 혈족 판단을 도출한다. 제770조 각 항은 그 판단을 전제로 직계와 방계를 구분한다. 촌수는 무차원 수량으로 비교한다. `bloodDegree`가 없으면 혈족 여부를 판단할 수 있어도 해당 촌수의 일치 여부는 미정이다. `pathQuery`는 법령의 적용 시점과 무관하게 반환하는 [관계 자료의 계산 결과](reachability.md)다.

## 사건별 식별자로 조회하기

위 예에 다음 `grounding` 필드를 추가하면 혈족 및 촌수 판단의 키에 사건과 당사자가 들어간다.

```json
{"grounding":{"profile":"kinship","scope":"family-1","bindings":[{"role":"self","kind":"party","id":"A"},{"role":"relative","kind":"party","id":"B"},{"role":"bloodDegree","kind":"scope","id":"4"}]}}
```

[법령별 연결 선언](../../lean/LexKernel/Laws/Profiles.lean)에 따라 `civilParent`의 `from`은 `self`, `to`는 `relative`와 순서대로 일치해야 한다. 두 사람이 같거나 다른 사람의 경로를 사용하면 오류다. 응답의 `pathQuery.caseScope`는 판단 키와 같은 사건을 가리킨다. 바인딩 배열의 순서는 무관하다.

숫자 관찰이 보이면 `bloodDegree` 역할의 ID는 질문한 촌수의 십진 정수 표기와 같아야 한다. 예컨대 3촌인지 물어 실제 거리가 4라면 ID와 입력값은 각각 `"3"`과 `3`이고 일치 판단은 거짓이다. 관찰이 생략되거나 아직 공개되지 않았으면 ID만으로 그 수치를 채우지 않는다. 기존에 `grounding` 없이 보내던 요청은 같은 형식으로 동작한다.

## 해석과 한계

- 기준일 현재 인정한 법적 부모 관계를 입력한다. 친생, 입양의 성립·종료나 증거의 신뢰도 자체를 여기서 심사하지 않는다. 동일 인물에게는 같은 식별자를 써야 한다.
- 부모 한 명을 공유하는 경우도 형제자매로 본다. 공통 자녀만으로 두 부모 사이의 혈족을 추론하지 않는다. 직계 경로와 공통 직계존속이 함께 있으면 직계를 우선한다. 여러 계통이 겹치면 가장 짧은 세수 합을 사용한다. 모든 계통의 효과를 동시에 판단하지 않는다.
- `openWorld`는 기본 참이다. 누락 가능성이 있으면 자료에 없는 관계를 배제하지 않는다. 확인된 혈족도 미정 간선 때문에 더 가까운 경로가 가능하면 촌수를 확정하지 않는다.
- 제777조의 효력 범위, 인척, 상속순위나 결격 여부를 자동으로 도출하지 않는다. [CLI 검사](../../tests/kinship.test.mjs)는 40세대의 직계, 사촌, 미정 지름길, 중복과 순환 등을 다룬다.
