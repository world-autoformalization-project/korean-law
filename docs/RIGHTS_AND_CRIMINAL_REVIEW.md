# 법적 지위·논증·형사법에서 무엇을 합칠 수 있는가

[종합 검토](KOREAN_LEGAL_THEORY.md) 중 18편의 KCI 개별 서지와 공개 초록을 대조했다. 아래 가운데 열은 연구가 다루는 문제의 요약이다. 오른쪽은 해당 연구를 바탕으로 프로젝트에 던진 질문이며, 연구자가 이 엔진의 설계를 지지한다는 뜻은 아니다.

## 법적 지위와 법적 정당화

| 문헌 | 쟁점 | 구현과 판별 사례 |
|---|---|---|
| 김연미, [호펠드의 권리범주에 대한 법철학적 연구(Ⅰ)](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART001315149), 법학논집 2003 | 여러 기본 관계의 묶음으로서의 권리 | [상관 관계 정규화](../lean/LexKernel/NormativeIR/Rule.lean)는 같은 청구권을 상대방의 의무로 읽어도 하나로 합친다. 같은 당사자 사이의 권능과 청구권은 합치지 않는다. 복합 권리 전부를 자동 분해하지는 않는다. |
| 김도균, [권리담론의 세 차원: 개념분석, 정당화, 제도화](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART000937894), 법철학연구 2004 | 권리 개념을 분석하는 일, 그것을 정당화하는 일, 제도로 만드는 일의 구분 | [관계의 대칭적 서술](../lean/LexKernel/Core.lean)이 증명돼도 그 청구권이 왜 생겼는지 결정되지 않는다. 발생 규칙과 논증의 근거가 따로 필요하다. |
| 양천수, [권리의 형성 메커니즘](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART001763753), 법철학연구 2013 | 새로운 권리가 만들어지고 정착하는 과정 | 입력된 권능의 효력 이력은 다루지만 정당한 권리의 사회적 형성을 자동으로 도출하지 않는다. 새 이익이 제기된 사실만으로 권리를 생성하면 안 된다. |
| 양천수, [실정법철학의 가능성과 방법: 민법학을 예로 하여](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART002836349), 법학논총 2022 | 구체적인 실정법 문제에서 법철학적 문제를 포착하는 방법 | [취소 원인](semantics/civil-cancellation.md)별로 제삼자에게 미치는 결과가 달라질 수 있다. 결과 하나에 원인을 압축하기 전에 실제 후속 질문으로 구별을 시험한다. |
| 오세혁, [법적 정당화 과정으로서의 법 적용](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART002913433), 중앙법학 2022 | 개별 사실과 해석의 상호작용 속에서의 법 적용 | [경쟁 해석](semantics/competing-readings.md)의 설명문만 바꿔서는 전제가 달라지지 않는다. 설명이 반대인 경우도 계산값이 같을 수 있다. 텍스트의 구속력을 검증했다고 말할 수 없다. |
| 김도균, [법적 이익형량의 구조와 정당화문제](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART001252928), 서울대학교 법학 2007 | 형량의 구조와 이유 제시, 질적 비교의 가능성 | [논증망](semantics/justification.md)의 쟁점별 선호는 비교를 기록한다. 수단의 적합성이나 대안의 필요성을 자동으로 증명하지 않는다. 다수 선호의 순환은 따로 검사해야 한다. |
| 유승익, [인공지능의 추론방식을 활용한 법적 논증 - 폐기가능성, 비단조논리, 형량 -](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART002118125), 원광법학 2016 | 새로운 근거에 의해 철회되는 논증과 비단조 추론의 가능성 및 한계 | [공동 고정점](semantics/statutory-arguments.md)은 근거의 추가와 공격을 계산한다. 어떤 공격을 선언해야 하는지, 두 이유가 정말 비교 가능한지는 별도 문제다. |
| 강우예, [영미법의 유추적 방법에 대한 분석적 고찰](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART002584174), 법철학연구 2020 | 유사점과 차이점 중 법적으로 중요한 것을 찾는 유추 | 사건 이름이나 용어가 같아도 유사성은 확정되지 않는다. 당사자 역할과 권한, 적용 시점 중 하나를 바꿨을 때에도 같은 근거가 유효한지 따져야 한다. |
| 정승영, [세법상 법률 인공지능의 한계와 그 영향에 관한 試論的 考察](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART002585800), 조세법연구 2020 | 세법에서 법률 인공지능이 할 수 있는 추론의 범위 | 정책에 조세 분야가 있다는 점과 실제 조세법령의 이식은 구별된다. [현재 등록부](../lean/LexKernel/Laws/Registry.lean)로 조세 판정의 정확성을 검증할 수 없다. |

## 형사법에서 사실과 평가를 가르는 시험

대조 대상은 [형법 모듈](../lean/LexKernel/Laws/Statutes/CriminalAct.lean), [형사소송법 모듈](../lean/LexKernel/Laws/Statutes/CriminalProcedureAct.lean)과 [실행 검사](../tests/criminal-proof.test.mjs)다. 형법상 [형사미성년](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1026790571)과 [정당방위](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1027547981), [형사소송법](https://www.law.go.kr/LSW/lsInfoP.do?ancYnChk=0&chrClsCd=010202&efYd=20260701&lsiSeq=281865&urlMode=lsInfoP)의 사실인정과 판결 의무를 나누어 읽는다.

| 문헌 | 쟁점 | 구현과 판별 사례 |
|---|---|---|
| 김준성, [형법 제13조 ‘고의(故意)’개념의 재해석과 적용문제](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART003023566), 연세법학 2023 | 고의에서 인식과 의사의 관계에 관한 재해석과 입법 제안 | 제13조의 인식 결여가 확인되지 않았다는 사실은 고의가 확인됐다는 뜻이 아니다. 현 구현은 의욕·용인을 따로 분류하지 않는다. 입법 제안을 성문 요건으로 추가하지 않는다. |
| 이진국·노수환, [규범적 구성요건요소와 고의](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART003164620), 형사법연구 2024 | 규범적 구성요건 요소에 대한 사실 인식과 사회적·법적 의미의 이해 | 대상 물건의 소재를 아는 것과 그 물건이 타인의 것이라는 의미를 아는 것은 다르다. 현재 외부 입력 한 개로는 그 차이가 어떻게 평가되었는지 복원할 수 없다. |
| 손미숙, [한국 형법의 정당방위](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART001888114), 형사법연구 2014 | 정당방위의 체계적 위치와 요건의 관계 | 제21조 제1항의 현재성·부당성·상당성은 [서로 다른 슬롯](../lean/LexKernel/Laws/Statutes/CriminalAct/Slots.lean)이다. 공통 불처벌 효과만 보면 위법성과 책임 중 어느 층에서 문제가 해결됐는지 알 수 없다. |
| 박정난, [이른바 ‘절도범 뇌사 사건’ 판결에 비추어 본정당방위⋅과잉방위에 관한 비판적 고찰-대법원 2016. 5. 12. 선고 2016도2794 판결(원심 판결: 서울고등법원 2016. 1. 29. 선고 2015노11 판결)-](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART002402857), 일감법학 2018 | 방위행위의 시간적 단위와 과잉방위의 경계 | 일련의 행위를 한 사건으로 보거나 둘로 나누면 현재성 평가 자체가 달라질 수 있다. 현재는 주어진 방위행위 단위가 전제다. 제2항·제3항의 결론을 자동 확장하지 않는다. |
| 김두식, [위법성조각사유와 책임조각사유의 증명책임 –형사소송법 제307조 제2항과 증거제출책임 논의를 중심으로–](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART002567639), 강원법학 2020 | 조각사유를 쟁점으로 만들기 위한 자료 제출과 최종 증명 부담의 구별 | [형법상 슬롯](../lean/LexKernel/Laws/Statutes/CriminalAct/Slots.lean)의 입력 하한으로 피고인의 증명책임을 결정할 수 없다. 쟁점이 아직 제기되지 않은 사건과 충분히 다투고도 증명이 실패한 사건을 같은 값으로 넣으면 이 논쟁을 시험할 수 없다. |
| 강동우, [형사법상 합리적 의심에 관한 연구](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART001748588), 홍익법학 2013 | 합리적 의심이라는 표현의 의미와 판단 기준 | 증명 등급은 최저 기준과의 비교에 쓰인다. 구체적 의심이 왜 합리적인지 판단하는 증거법적 추론은 외부에서 온다. |
| 이민열, [무죄추정원칙의 의무론적 이해 -합리적인 의심이 없는 정도의 증명 기준을 중심으로-](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART003129045), 성균관법학 2024 | 무죄추정에 근거한 의무론적 해석과 순수 확률적 해석의 차이 | 수치 확률이 같아도 대안 설명이 반박됐는지에 따라 판단이 달라질 수 있다. [증명도](semantics/criminal-proof.md)에 숫자를 붙인다고 해소되지 않는다. |
| 선종수, [‘문언의 가능한 의미’에 관한 대법원 판례의 고찰](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART003362671), 형사법연구 2026 | 문언상 가능한 의미와 유추의 경계 | [방법 허용 검사](../lean/LexKernel/Semantics/StatutoryArguments.lean)는 선언한 해석 방법을 확인한다. 실제로 문언의 한계를 넘었는지는 판정하지 않는다. |
| 오세혁, [형사소송법의 해석 방법론 - 법의 흠결 및 그 보충방법으로서 유추를 중심으로 -](https://www.kci.go.kr/kciportal/landing/article.kci?arti_id=ART003287922), 중앙법학 2025 | 형사절차의 흠결 보충이 실체형법과 언제 다르게 다뤄지는가 | 현재 등록된 형사소송법 규칙에는 일괄적으로 엄격한 해석 정책이 지정되어 있다. 기술적 절차 규칙까지 확장할 때도 같은 제약이 맞는지는 별도로 논증해야 한다. |

### 두 가지 반론

**먼저 요건을 더 세분해야 하지 않는가.** 질의가 인식과 용인의 차이를 묻는다면 그렇다. 현재는 해당 요소별 증거를 받지 않으므로 출력 형식만 늘리면 정보가 생기지 않는다. 그 차이가 결과 또는 이유에 영향을 미치는 사건, 필요한 추가 자료, 경쟁하는 해석을 먼저 명시한다.

**공통 결론을 버리고 모든 원인을 따로 유지하면 안전하지 않은가.** 그러면 어떤 원인이든 살아 있으면 충분한 후속 규칙을 원인 수만큼 되풀이해야 한다. [검사](../lean/LexKernel/ObservationTests.lean)는 공통 효과와 근거별 경로를 함께 유지하고, 효과만으로 충분한 질의와 근거를 요구하는 질의를 나누는 이유를 보인다.
