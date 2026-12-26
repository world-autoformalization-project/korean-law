# 증명책임을 보존하는 규칙 분할

한 규칙의 요건 A ∨ B를 서로 다른 두 경로로 나누어도 될까. 같은 문언과 결론, 같은 사건에서의 승패만으로는 부족하다. 증거가 불충분할 때 누가 그 위험을 지는지, 선행 지지를 반박했을 때도 같은 결론에 이르는지 확인한다.

## 두 가지 반론

[Prakken과 Sartor](https://www.horty.umiacs.io/courses/readings/prakken-sartor-2006-presumptions.pdf)는 자료 제시, 설득, 소송 전략에 관한 부담을 구별한다. [민법상 요건사실에 관한 연구](https://kci.go.kr/kciportal/ci/sereArticleSearch/ciSereArtiView.kci?sereArticleSearchBean.artiId=ART002242059)는 같은 사실이 청구원인과 항변에서 어떤 역할을 하는지 검토한다. 법적 의미가 최종 승패에서 소진된다고 보면, 증명에 성공한 사건에서 부담자를 바꾼 오류가 드러나지 않는다. 따라서 **입력값을 대입하기 전의 선언**도 비교한다. 전략적 부담의 변화까지 계산하지는 않는다.

반대 방향의 위험도 있다. 문장 구조나 추론 단계가 달라졌다는 이유만으로 법적 의미도 바뀌었다고 결론지을 수는 없다. [강한 동치 논의](https://www.cs.utexas.edu/~vl/papers/ht.pdf)에서 제기한 주변 규칙과의 결합 문제를 참고해, 여기서는 실제 WFS 연산에 임의의 양·음 상태를 넣었을 때를 비교한다. 이 조건은 현재 두 프로그램에 대한 충분조건이다. 안정 모델에 관한 정리를 이 엔진에 그대로 적용하거나, 향후 추가할 모든 법률에 대한 동치를 주장하지 않는다.

## 일반 정리

[`Semantics.Simulation`](../../lean/LexKernel/Semantics/Frame.lean)은 두 `Semantics.Frame`의 상태를 연결하는 임의의 관계 R을 받는다. 두 프로그램의 크기는 달라도 된다. [규칙 분할](../../lean/LexKernel/Semantics/RulePartition.lean)과 [순환 합성](cyclic-composition.md)은 이 관계의 보존 정리를 공유한다.

기존 `RulePartition.Evaluation`은 `Semantics.Frame`, `RulePartition.Simulation`은 `Semantics.Simulation`으로 옮겼다. 상태와 경계 쌍의 약칭은 각각 `Semantics.Frame.Bits`, `Semantics.Frame.Bounds`다.

1. 두 공집합과 두 전체집합이 각각 R로 연결된다. 연결된 상태는 해당 프로그램의 크기에 맞는다.
2. 양의 입력끼리, 음의 입력끼리 각각 R로 연결되면 하한과 상한 각각에서 `stepProgram`의 결과도 R로 연결된다.
3. `Simulation.close`는 내부 최소 고정점으로, `Simulation.transport`는 외부 교대 고정점까지 관계를 운반한다. 두 반복에서 먼저 끝난 쪽은 고정점 정리를 써서 같은 상태로 연장한다. `Simulation.compose`로 연속된 분할도 결합한다.

기본 사영은 분할된 경로의 비트를 논리합으로 읽는다. 하한과 상한을 **각각** 합친 뒤 `Projection.truth`로 세 진리값을 읽을 수 있다. `split_body`는 양쪽 요건 평가에 오류가 없고 단서를 유지할 때 논리합 분할의 본문 등식을 보인다. 공격 대상이나 지지 경로까지 자동으로 바꿔 주지는 않는다.

## 실행 검사

[Lean 예제](../../lean/LexKernel/RulePartitionTests.lean)의 `inspect`와 `named`를 참조한다. `lean/`에서 `lake build LexKernel.RulePartitionTests`로 실행한다.

```lean
-- before와 after는 StatutePackage 목록이며 record는 같은 원시 사건이다.
let report ← RulePartition.audit before after record [("one", ["left", "right"])] 7
have preserved := report.preserved
```

`Report before after record cuts`는 두 법령 묶음과 사건, 분할 지정을 인자로 받는다. `old`와 `revised`는 각각 원본 사건을 선택하고 이력 검사를 통과한 `Assessment`다. `report.preserved`는 두 결과의 `decision`에 직접 적용된다.

[검사기](../../lean/LexKernel/Application/RulePartition.lean)는 양쪽 프로그램을 구성하고 합의와 이력 입력을 검증한다. 명시하지 않은 규칙은 같은 ID를 유지한다. 분할 경로는 겹치거나 빠질 수 없다. 공적 판단은 정규화된 키로, 내부 지지는 생산자와 판단의 쌍으로 대응시킨다. 이름이 붙은 규범의 소비자는 분할된 각 경로의 지지를 읽는다.

| 반례 또는 변경 | 판정 근거 |
| --- | --- |
| 원문 판본·해석 체제·모형화 선택만 변경 | 경로마다 `sameAuthority`에서 거부 |
| 제출 증거가 같고 부담자만 바뀜 | 사실과 슬롯의 선언 비교에서 거부 |
| 단서 X를 요건 ¬X로 이동 | 극성이 같아도 절차상 위치가 달라 거부 |
| 단서가 거짓인 사건에서 한 분기의 단서를 삭제 | 각 분기의 단서 구조가 달라 거부 |
| 공적 판단에 가려지는 반박 경로를 추가 | 양방향 지지 경로 대조에서 거부 |
| 규칙의 적용 배제를 무효화로 변경 | 공격의 대상, 유형, 근거를 대조해 거부 |
| 부정 순환을 양의 순환으로 바꿈 | 한 단계의 상태 대응이 깨져 거부 |
| 같은 단서 아래 요건을 나누고 순서를 바꿈 | 선언과 모든 상태 대응이 유지된 예제에서 승인 |

`sameBurdens_iff`는 주장자와 발생 위치의 집합을 비교한다. 위치에는 질문, 본문·단서, 부정 극성, 조건부 입력의 분기가 포함된다. 같은 위치의 반복 횟수는 세지 않는다. `sameRoutes`는 본문의 최상위 논리합을 나눈 각 대안과 단서의 질문 구조도 비교한다. `exception_on_every_path`는 분할 경로마다 단서의 질문 구조가 보존되는 성질이다. 증명이나 해석 질문을 포함하지 않는 지지식의 내부 연결은 고정점 검사에서 다룬다. 한 사건에서 같은 판단에 합의를 두 번 주는 입력은 두 순서 모두 거부한다. [단서의 일부를 독립된 규칙으로 옮기는 경우](burden-of-proof.md#단서와-다른-규칙의-미결-판단)에는 주의가 필요하다.

`Projection.check_iff`는 지정한 사영에 대해 한 단계 모의 관계가 성립할 필요충분조건이다. 실패해도 그 사건의 최종 판단이 다르다고 추론할 수 없다. 검사 폭 n은 새 프로그램의 규칙과 내부 지지를 포함한 판단 수의 합이다. 각 층에서 최대 4ⁿ쌍을 검사하므로 작은 모듈에 사용한다. 요청한 폭을 넘으면 검사를 중단한다. 일반 정리는 전수 검사를 요구하지 않는다.

규칙 ID는 분할 지정에 따라 바꿀 수 있고 표제도 바꿀 수 있다. 같은 법령을 여러 묶음으로 나눠도 된다. 각 활성 경로의 소속 법령 ID와 근거 원문 ID·조문·시행 기간·해시, 위계, 수권·준용 선언, 강행 여부, 해석 체제와 해석 기록은 유지해야 한다. 해석 기록의 근거나 상태, 목록 순서도 같은지 확인한다. `Report.owner`는 소속 법령을, `Certificate.authority`와 `sameAuthority.preserves`는 근거와 해석의 일치를 보인다. 개정이나 새로운 해석을 반영하는 변경은 이 분할 검사의 대상에서 제외한다.

## 보장의 범위

성공한 실행 인증은 **주어진 사건과 해당 시점의 이력**에 대한 규칙 채택과 판단 지지를 보존한다. 다른 사건 전체에 적용하려면 그 사건들에 대해 단계 조건을 다시 증명해야 한다. 판본 선택, 지지 이유의 서술, 산식 출력, 동일 행위의 횟수, 별도 상태 변경의 동치는 이 정리로 따라오지 않는다. 예컨대 둘 다 채택된 두 경로를 하나의 변제로 세려면 [별도의 사건 식별](transitions.md)이 필요하다.
