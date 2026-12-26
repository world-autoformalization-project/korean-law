# 한 행위에 대한 독립 판단

[합성 사례](../../lean/LexKernel/ActFindingTests.lean)의 계약은 유효하고 취소권도 있다.
당사자 사이에서는 인도의 효과가 존속하지만 특정 매수인에게 대항할 수 없고 인도를 강제할 수도 없다.
각 결론의 지지 근거와 판단 시점을 분리한다. 이 사례는 연산을 검증하기 위한 가정이다.

## 규칙 작성

[Judgment](../../lean/LexKernel/NormativeIR/Rule.lean)의 결론은 `primary`와 `additional`에 선언한다.
판단 간 충돌은 [`Judgment.conflicts`](../../lean/LexKernel/Semantics/Relations.lean)로 확인한다. 지위만 직접 비교하던 Lean 호출은 `LexKernel.conflict p q`에서 `p.conflicts q`로 이전한다.
근거와 요건이 다른 결론은 별도 규칙에서 도출한다. 행위의 유효성은 `.valid`, `.void`,
`.pendingVoid cureCondition` 중 하나로 표시한다. 취소권은 권리자와 상대방, 대상 행위를
지정한 권능이다. 같은 취소권에 서로 다른 기한이 있으면 각각의 수권 경로에 시간 조건을 둔다.

```lean
import LexKernel.Semantics.Transitions
open LexKernel

def contractValid : Judgment := .validity "contract" .valid
def powerToRevoke := Judgment.revocationPower "contract" "A" "B"
def deadline : ConditionExpr := .temporal (.dayLE .asOf (.fixed ⟨2026,3,1⟩))
def usePower : ConditionExpr :=
  .both (.supportedBy "grant" powerToRevoke) (.fact "received" "행사 통지 도달")

def notOpposable : Judgment := .finding "contract" (.opposability "buyer") false
def noEnforcement : Judgment := .finding "contract" (.enforceability "delivery") false
def inForce : Judgment := .finding "contract" (.operativeness "delivery") true
def noDefect : Judgment := .finding "contract" (.invalidatingGround "defect") false
```

위 예에서 `grant` 규칙은 `deadline`을 전제로 `powerToRevoke`를 지지한다.
행사 규칙에는 `pre := usePower`와 `exerciseAt := some "receipt"`를 선언한다.
행사일에 성립했던 권능은 조회일에 기한이 지났어도 당시 행사에 사용할 수 있다.
권능의 존재만으로 행사나 무효를 도출하지 않는다.

| 질문 | 질문별 인자 |
|---|---|
| `.opposability` | 대항하려는 제3자 |
| `.enforceability` | 강제하려는 급부 |
| `.operativeness` | 현재 통용 여부를 묻는 효과 |
| `.invalidatingGround` | 특정 무효 사유의 식별자 |
| `.lawfulness` | 준수 여부를 묻는 기준 |
| `.reviewability` | 심사 또는 불복의 수단 |

제도적 사실은 기존 [개념 서명](vocabulary.md)으로 선언한다. 서명은 역할과 인자의 종류를
검사한다. 서로 다른 두 술어 이름만으로는 긍정과 부정의 관계를 알 수 없다.
`.finding act question affirmed`는 행위·질문·대상이 같고 부호가 반대일 때
[충돌](../../lean/LexKernel/Semantics/Relations.lean)을 표시한다.
예를 들어 다른 매수인에 대한 긍정 판단은 `notOpposable`와 충돌하지 않는다.
`noDefect`도 계약 전체의 유효성을 지지하지 않는다.

## 한 평가층에서 읽기

```lean
def inspect (p : Program) (c : Case) (recorded : InstitutionalAct) (q : StateQuery) :=
  let h := p.effectsAt c .epistemic
  let act := recorded.assess h "contract" "notice" "delivery"
  (act.existsAt q.knownAt, act.authorizedExercise q.knownAt, act.lawful,
   act.valid q.knownAt, act.effective q, h.finding "contract" (.enforceability "delivery"))
```

- `HistoryEffects.finding`은 [같은 평가층](effect-layers.md)에서 긍정과 부정의 지지를 각각 읽는다.
  한쪽이 참이고 다른 쪽의 지지가 거짓일 때만 답이 정해진다. 두 결론이 모두 없거나,
  둘 다 성립하거나, 한쪽의 지지가 미정이면 답은 미정이다. 양쪽의 지지 경로는 `judgments[].paths`에 남는다.
- [`opposingActKeys_iff`](../../lean/LexKernel/Semantics/Selection.lean)는 지정된 행위의 질문과 충돌하는 선언을 조회 범위에 포함하는 조건을 보인다. 예를 들어 유효성을 지지하는 규칙이 선택되고 무효를 지지하는 규칙의 판본에 이력 공백이 있으면 답은 미정이다. 무효를 읽는 다른 조문을 추가해도 이 답은 바뀌지 않는다. 행위·질문·대상이 다르거나, 반대 근거가 전혀 선언되지 않은 경우에는 이력 공백을 만들지 않는다.
- [InstitutionalAct.assess](../../lean/LexKernel/Semantics/Transitions.lean)는 독립적으로 기록한 행위에 쓴다.
  호출자가 같은 사건의 행위·시점·권능·범위를 연결하고 `q.knownAt`을 평가 기록일과 일치시킨다.
  `existsAt`은 행사 사실과 발생일 및 공개일을 확인한다. `authorizedExercise`는 권능과 형식도 요구한다.
  적법성은 지정한 기준에서, 유효성은 행위의 유효·무효 판단에서, 통용 여부는 지정한 효과에서 읽는다.
  유동적 무효만 주어지면 확정 유효 여부는 미정이다.
- 일반 전이는 기존대로 수권을 요구한다. `assess`가 만드는 별도 평가 결과는
  [전이 이력](transitions.md)이나 고정점을 바꾸지 않는다. `effective`는 통용 여부와 함께
  입력한 범위·기간·지지를 검사한다. 규칙의 주결론을 특정인에게 적용할 때는
  `scopedEffect`와 `effectQuery`로 그 규칙의 지지 경로와 적용 범위를 따로 확인한다.

감사 출력의 `finding` 인수 순서는 행위, 질문 종류, 대상, 긍정 여부다.
`false`는 명시적인 부정 결론이다. 그 결론이 실제로 채택되었는지는 해당 경로의 지지값을 읽는다.
관계별 결과는 `boundFindings`에 모인다. 대항력의 제3자는 관계별 역할에 따라 결합된다.

## 판단의 기준과 시점

[호펠드의 권리 분석](https://plato.stanford.edu/entries/rights/)에 따르면 권능의 상대방은 그 행사에 따라 법적 지위가 달라질 수 있다. 따라서 이 모형에서 취소 권능을 도출해도 당사자의 행사나 거래의 소멸을 추론하지 않는다. 대항력과 집행가능성도 각각 누구에게 어떤 효과가 미치는지 특정한 뒤 묻는다. 이 분류만으로 개별 사건에서 취소가 유효한지는 결정할 수 없다.

평가할 때 사용한 기록의 기준일은 `HistoryEffects.observedAt`에 남는다. 행위가 어제 이미 존재했다고 하더라도 오늘의 평가만으로 어제까지 알 수 있던 유효성과 통용 여부를 확정하지 않는다. 이전 기록 기준으로 확정하려면 그날까지 공개된 자료로 다시 평가한다. 과거의 법률관계를 오늘의 기록으로 조회할 때는 법적 기준일과 기록 기준일을 따로 지정한다.
