# 유한 관계의 재귀적 도달성

[Reachability](../../lean/LexKernel/Semantics/Reachability.lean)의 `closure`는 시작점에서 간선을 하나 이상 따라갈 수 있는 모든 끝점을 탐색 깊이별로 나열한다. 매 단계에서 이번에 도달한 출발점들의 간선을 모두 소비한다. 한 단계에 적어도 한 간선을 소비하거나 탐색을 마치므로 입력 간선 수만큼의 단계로 충분하다.

- `closure_iff`는 순환이 있는 경우까지 포함해 귀납적으로 정의한 임의 길이의 경로가 존재할 필요충분조건을 증명한다. 자기 자신은 돌아오는 경로가 있어야 포함한다.
- `true_iff`는 확인된 간선으로 도달하는 경우를, `false_iff`는 닫힌 관계에서 미정 간선을 모두 포함해도 도달하지 못하는 경우를 다룬다. 열린 관계에서 알려진 경로가 없으면 미정이다.
- [사례 검사](../../lean/LexKernel/ReachabilityTests.lean)는 80단계, 순환, 미정 지름길, 공통 도착점과 입력 순서 등을 확인한다. 최단 거리와 공통 도착점 선택은 사례 검증 범위다. 무한 영역에 대한 일반 양화나 임의 재귀식의 결정 가능성을 주장하지 않는다.

## 단일 사건에서 두 당사자 비교

`node scripts/run.mjs eval`에 다음 한 줄을 입력한다.

```json
{"timeline":{"asOf":"2026-06-01"},"facts":{},"pathQuery":{"name":"example","from":"A","to":"B","openWorld":false,"edges":[{"from":"A","to":"P","included":true},{"from":"B","to":"P","included":true}]}}
```

[입력 포트](../../lean/LexKernel/Ports/PathQuery.lean)는 기준일에 주어진 당사자 간 비순환 관계 하나를 읽는다. `included`는 참, 거짓, 미정(생략 또는 null)이다. `openWorld` 기본값은 참이다. 중복 간선, 빈 ID, 같은 두 조회 대상, 미정 간선까지 합쳤을 때의 순환을 거부한다. 간선별 효력일과 증명도는 별도로 계산하지 않는다. 조회 결과는 기준일 이전의 권능 행사 판단에 소급하지 않는다. 조회 대상은 `from`과 `to`가 정하므로 별도 `roleBindings`나 분배 요청과 결합할 수 없다.

응답의 `pathQuery`에는 정방향과 역방향 도달 여부, 공통 도착점의 존재 여부가 각각 `forward`, `reverse`, `common`으로 표시된다. 한 방향이 확인되면 비순환 제약상 역방향은 거짓이다. 미정은 null이다. 위 예시의 공통 도착점 P까지 두 거리는 `commonLegs: [1,1]`이다.

양방향의 최단 거리는 `forwardDistance`와 `reverseDistance`다. 공통 도착점은 두 거리 합이 최소인 곳을 선택하며 동률이면 첫 거리가 더 짧은 쪽을 택한다. 확인 간선만 쓴 결과와 미정 간선까지 쓴 결과가 다르면 해당 거리를 확정하지 않는다. 열린 관계에서는 한 단계로 확인된 거리만 확정한다. 같은 합이라도 거리 쌍이 달라지면 두 거리 모두 미정으로 둔다.

법령은 [Projection](../../lean/LexKernel/NormativeIR/PathQuery.lean)에 이름을 정하고 `test`로 조건식을, `distance`로 무차원 수량식을 작성한다. 도달 결과를 기존 사실과 수량으로 고정한 뒤 일반 고정점 평가를 수행한다. 요청의 `facts`에서 `pathQuery/`로 시작하는 키를 직접 설정할 수 없다.
