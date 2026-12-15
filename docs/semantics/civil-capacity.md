# 민법상 성년과 동의

[제정본 제4조](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=58431)와 [개정 본문과 법률 제10429호 부칙 제1조](https://www.law.go.kr/LSW/lsInfoR.do?ancYnChk=0&chrClsCd=010202&efYd=20260317&lsiSeq=284415)를 대조했다. 행위일 `civilActDate`이 2013년 7월 1일 전이면 만 20세, 그날부터는 19세를 기준으로 같은 성년 판단을 생산한다. 생년월일로부터 계산한 만 나이 `completedCivilAgeAtAct`와 혼인의 유효성은 입력 전제다. 제5조·제6조·제17조·제826조의2는 이번 이식 범위가 2013년 7월 1일부터다. 그 이전의 효력을 부정하지 않는다.

성년이나 혼인에 따른 성년의제가 성립하지 않아야 미성년 규칙으로 진행한다. 권리만 얻거나 의무만 면하는 행위 및 제6조 범위 내의 처분은 개별 동의 요구에서 제외한다. 동의 및 예외 사정의 증명 위험을 상대방에게 배정한 것은 모형 선택이다. 미입력과 명시적 증명 실패를 구분한다. 전체 레지스트리로 평가해야 하며 생산자를 임의로 생략하는 닫힌 테스트 조각은 실제 사건에 쓰지 않는다.

## 처분 허락과 그 범위

[제6조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0006&lsiSeq=284415&urlMode=lsScJoRltInfoR)는 한 미성년자가 한 재산에 관해 한 행위를 대상으로 한다. [실행 규칙](../../lean/LexKernel/Laws/Statutes/CivilCode/Capacity.lean)은 행위 당시의 허락과 허락 범위에 관한 판단을 따로 받는다.

| 질문 | 입력 |
|---|---|
| 법정대리인이 그 재산의 처분을 허락했고 행위 당시에도 그 허락이 있었는가 | `facts.dispositionPermissionAtAct` |
| 이 처분이 허락에서 정한 범위에 드는가 | [빈 슬롯](../../lean/LexKernel/Laws/Statutes/CivilCode/Slots.lean) `CIVIL-SLOT-DISPOSITION-SCOPE-FACTS`와 `CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT` |
| 법정대리인이 이 개별 법률행위에 동의했는가 | 제5조 제2항의 `facts.representativeConsentAtAct` |
| 이번 대리의 근거가 되는 사실이 있었는가 | 제114조와 제140조의 증명 슬롯 `CIVIL-SLOT-AGENCY-BASIS` |
| 대리인의 취소가 대리권 범위에 드는가 | 제114조와 제140조의 법률상 평가 `CIVIL-SLOT-CANCELLATION-AUTHORITY` |

제6조의 허락과 처분에 관한 사실에 상대방 부담과 고도의 개연성 기준을 적용한 것은 모형 선택이다. 처분이 허락 범위에 드는지에 관한 법률 평가에는 증명도를 적용하지 않는다. 허락의 효력과 재산의 동일성은 외부에서 확인한다. 액수나 재산 명칭으로 허락의 범위를 추정하지 않는다. 종전의 단일 키 `dispositionWithinPermission`은 사용하지 않는다. 종전 값이 거짓이었다면 허락 자체가 없었는지, 실제 처분이 범위를 벗어났는지 자료에 따라 구분해야 한다.

[사건 벡터](../../tests/vectors/civil_code.json)의 `CIVIL_CAPACITY_IN_SCOPE`는 허락이 있고 범위 안이라는 평가가 증명된 경우다. 이때 제5조 제1항의 개별 동의 요구는 성립하지 않는다. 같은 사건에서 범위 입력을 빼면 제6조는 미정이다. 다른 예외가 없는 경우 제5조 제1항은 증거 층, 재판 층과 [민사 종결](burden-of-proof.md) 모두에서 미정이다. 제5조가 제6조의 결론을 참조하므로 [고정점](well-founded-semantics.md)에서 그 결론의 성립과 불성립 가능성이 함께 남는다. 개별 동의만 확인되면 동의 요구가 있어도 동의 흠결은 성립하지 않는다.

## 취소 원인과 행사

제5조 제2항의 결과는 행위 당시의 취소 원인이다. 제17조 두 항의 속임수는 각각 독립된 슬롯이며 해당 원인만 배제한다. 이 원인을 [제140조의 취소권과 제142조의 행사](civil-cancellation.md)에 연결했다. 제17조가 미성년을 이유로 한 취소를 막아도 제109조·제110조의 원인은 별도로 성립할 수 있다. 영업 허락 등 다른 특칙과 후견은 이 경로에서 다루지 않는다. 추인 및 취소권 기간 경과 여부는 행사일을 기준으로 별도 입력한다. 역번역과 회귀 검사는 독립적인 법률 검토를 대신하지 않는다.
