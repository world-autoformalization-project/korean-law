# 법령별 개념과 관계의 선언

규칙에서 주고받는 제도적 판단은 각 법령의 `Concepts.lean`에 선언한다. [Signature](../../lean/LexKernel/NormativeIR/Grounding.lean)는 술어 이름, 순서가 있는 역할 목록과 각 역할의 개체 종류를 고정한다. 같은 서명에 한 역할을 두 번 선언할 수 없다. 하나의 개체가 여러 역할을 맡는 것은 허용한다.

| 선언 위치 | 구별하는 대상 |
|---|---|
| [주택임대차](../../lean/LexKernel/Laws/Statutes/HousingLease/Concepts.lean) | 임차인·주택별 대항력, 보증금 기준, 우선변제 자격, 임대인을 포함한 갱신·종료 |
| [민법](../../lean/LexKernel/Laws/Statutes/CivilCode/Concepts.lean) | 행위별 취소 원인, 통지의 도달과 본인 귀속, 친족, 피대습자별 대습상속 가지 |
| [형법](../../lean/LexKernel/Laws/Statutes/CriminalAct/Concepts.lean) | 피고인과 심판 대상 행위별 불처벌 근거 |
| [형사소송법](../../lean/LexKernel/Laws/Statutes/CriminalProcedureAct/Concepts.lean) | 공소사실에 대한 증거 기초와 해당 피고인에 대한 사실인정 |
| [헌법](../../lean/LexKernel/Laws/Constitution/RepublicOfKorea/Concepts.lean) | 같은 국회에서 서로 다른 의안의 출석정족수·가결·동수 부결, 법률안별 재의·공포, 탄핵소추 대상자별 정지와 파면 |

둘 이상의 법령에서 같은 명제를 주고받으면 공통 서명을 가져온다. [시행령](../../lean/LexKernel/Laws/Decrees/HousingLeaseDecree.lean)이 지지하는 보증금 기준과 [모법](../../lean/LexKernel/Laws/Statutes/HousingLease/Protection.lean)이 요건으로 읽는 기준은 같은 `decreeThresholdMet`이다. 우선변제 자격인 `superPriorityEligible`과는 구별한다. 어느 규칙이 명제를 성립시키고 누가 그 경로를 반박할 수 있는지는 규칙에서 계속 정한다.

## 역할 이름과 구체적 식별자

- `s.template`은 기존 판정·내보내기 형식인 `.institution s.name (s.fields.map Field.role)`이다. 종류와 실제 개체 ID는 들어 있지 않다. 역할 이름이 같고 종류만 다른 두 서명도 이 형식에서는 같을 수 있다.
- `s.ground values`는 서명의 순서·종류에 맞춰 작성한 값으로 [유형이 있는 판단](relations.md)을 만든다. 술어, 역할, 종류, 개체 ID를 모두 보존한다. 같은 서명에서 값이 하나라도 다르면 서로 다른 판단이다.
- `s.instantiate row`는 순서를 모르는 `List Argument`를 역할로 정렬해 같은 형식의 판단을 만든다. `s.resolve`는 성공한 바인딩이 입력을 재배열한 것이라는 증명을 함께 준다. 역할 누락·중복·추가, 잘못된 종류, 빈 식별자는 오류다. 직접 작성한 `Entity`의 문자열이 실재하는 개체를 가리키는지는 따로 확인한다.
- `s.within`으로 기존 역할과 겹치지 않는 맥락을 추가할 수 있다. 예를 들어 대항력의 기존 역할은 임차인과 주택이다. 같은 임차인·주택에 여러 계약이 있으면 계약 식별자도 명시한다.

```lean
open LexKernel Grounding Laws.Statutes

def perLease := HousingLease.Concepts.opposingPower.within ⟨"lease", .contract⟩ (by decide)

def opposition (contract : Entity .contract) (tenant : Entity .party) (house : Entity .asset) :=
  perLease.ground (contract, tenant, house, ())
```

`Signature.same_signature`는 구체화한 판단이 같으면 서명도 같음을, `Signature.scoped_identity`는 추가한 맥락과 원래 인수가 모두 같아야 같은 판단이 됨을 증명한다. 동일 판단의 생산자와 소비자는 같은 서명과 구체화 방식을 사용해야 한다.

[법령 사례 검사](../../lean/LexKernel/LawVocabularyTests.lean)는 실제 규칙의 요건에 자료 적용 대상을 구별하는 조건을 붙이고, 선택한 결론 하나를 구체화해 한 프로그램에서 평가한다. 두 계약, 두 행위, 두 의안에서 첫 대상의 결론이 둘째 대상에 전파되지 않는지 확인한다. 같은 키를 두 번 쓰면 공통 판단을 함께 읽는 대조군도 있다. 이 검사는 별도 Lean 작성 사례다. 일반 사건 입력의 역할 바인딩이 모든 법령 요건·기간·증거를 개체별로 자동 분할한다는 뜻은 아니다.

## 같은 말이 같은 판단을 뜻하는지 확인하는 법

표시 문구는 식별자가 아니다. 이름이 같아도 의미를 공유하려면 조문의 질문, 대상, 역할, 시간 구간과 법적 효과가 맞아야 한다. 같은 어휘가 다른 뜻이면 키와 선언을 분리한다. 같은 사실을 두 규칙이 서로 다른 증명도로 심사할 수 있으므로 그 차이만으로 사실의 정체성을 바꾸지 않는다.

| 구분 | 선언과 검증 |
|---|---|
| 관찰 사실 | 동일한 사실 키에는 같은 질문만 허용한다. 같은 문구에 여러 키를 두는 것은 허용한다. |
| 평가가 필요한 표현 | 별도 슬롯에 질문·증명책임자·증명도를 적는다. 같은 슬롯 키에 하나라도 다른 선언이 있으면 거절한다. |
| 수량 | 같은 키는 하나의 차원만 허용한다. 차원이 같아도 서로 다른 시점의 양이면 별도로 기록한다. |
| 제도적 판단 | 법령별 서명을 사용한다. 동일 판단을 여러 경로로 얻어도 특정 근거가 필요할 때는 그 생산자를 명시한다. |

[선언 검사](../../lean/LexKernel/Semantics/InputSchema.lean)는 적용일을 선택하기 전에 여러 법령·판본의 선언을 함께 검사한다. [입력 검사](../../lean/LexKernel/Ports/CaseInput.lean)는 이미 등록된 평가 슬롯을 일반 사실란에 쓰는 것도 막는다. 두 입력이 같은 증거 일자를 잘못 나누어 쓰지 않도록 한다.

검사는 같은 키와 문구를 복사한 두 선언의 실제 뜻이 다른지 판별하지 못한다. 이식자는 한쪽만 참인 사건을 구성해 실제로 분리되는지 확인하고, 분리할 필요가 없다고 보았다면 공유하는 질문과 적용 범위를 명시한다. 평가를 맡기는 것과 평가 결과가 정당함을 검증하는 일도 구별한다. 자료가 없을 때의 미정과 증명 실패에 따른 절차적 결론은 서로 다른 상태다.
