# 법정상속분과 대습상속분

[실행 규칙](../../lean/LexKernel/Laws/Statutes/CivilCode/Succession.lean)은 일반 공동상속인 명단과 한 피대습자의 대습상속인 명단을 따로 평가한다. **같은 3/7이라도 전자는 상속재산 전체에 대한 지분이고 후자는 피대습자 몫 중의 지분이다.** 두 명단을 결합해 가계도를 추론하거나 전체 재산에 대한 대습자의 지분을 산출하지 않는다.

## 판본과 입력 범위

[민법 법률 제21454호](https://www.law.go.kr/LSW/lsInfoP.do?ancYnChk=0&chrClsCd=010202&efYd=20260317&lsiSeq=284415)의 2026-03-17 시행본에서 여섯 항·조를 [원문 기록](../../src/laws/statutes/civil_code/source_texts.json)에 동결했다. 이 날짜는 해당 판본의 시작일이다. 일반 경로는 상속개시일 successionOpeningDate가 이 날부터 사건 기준일까지인 경우를 다룬다. 날짜 누락은 미정이며 이 판본의 적용 범위 밖에서는 해당 명단 자체가 비활성으로 거절될 수 있다.

[개정법 부칙 제2조](https://www.law.go.kr/lsRvsDocListP.do?lsId=001706)는 2024년 4월 25일 이후 상속이 개시되고 시행 전에 제1004조의2 제1항 또는 제3항의 해당 행위가 있었던 경우에도 제1001조와 제1010조 중 상속권 상실 부분을 적용한다. 부칙 제4조의 청구기간, 제1008조 단서 및 구법 전체는 이식하지 않았다. 시행일 전 명단을 거절한 결과로 상속권이 없다고 판단해서는 안 된다.

## 상속권 상실에 관한 적용례

[법률 제21454호 부칙 제2조](https://www.law.go.kr/LSW/lsInfoR.do?ancYnChk=0&chrClsCd=010202&efYd=20260317&lsiSeq=284415)의 [적용 판단](../../lean/LexKernel/Laws/Statutes/CivilCode/SuccessionApplication.lean)은 사건의 평가일을 기준으로 개정법 시행 여부를 확인한다. 시행일을 기준으로 하는 규범 선택과 이미 일어난 사건에 그 규범을 적용할 근거를 분리했다.

1. 평가일이 2026년 3월 17일 이후여야 새 규범을 사용할 수 있다.
2. 이 경로는 상속이 2024년 4월 25일부터 2026년 3월 16일까지 개시된 경우만 다룬다. 시행일부터 개시된 사건은 본문 경로가 처리한다.
3. `civilLossConductDate`는 피대습자가 실제로 한 행위의 날짜다. 그 행위가 [제1004조의2 제1항 또는 제3항 각 호](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1032403131)에 해당하는지는 `CIVIL-SLOT-LOSS-CONDUCT`에 법률상 평가로 입력한다. `kind: "assessment"`, `value`, `basis`, `reason`에 판단 결과와 해당 호의 근거 및 이유를 기록한다. 증명 객체는 이 평가를 대신할 수 없으며 입력이 없으면 해당성은 미정으로 남는다.
4. 적용례의 명명된 지지와 상속권 상실 사실 `predecessorLostRight1004_2`가 모두 있어야 직계비속 대습과 지분 계산으로 이어진다. 선사망, 결격 또는 행위 자체는 상실 선고를 대신하지 않는다. 이 경로에서는 배우자가 포함된 명부의 배분을 유보한다.

[경계 검사](../../tests/succession-application.test.mjs)는 이 경로의 성립과 실효를 확인한다. 이 경로가 거짓이어도 구법상 상속 자격이 없다는 뜻은 아니다.

### 다른 적용례에서 재사용하는 범위

[PriorApplication](../../lean/LexKernel/Laws/PriorApplication.lean)은 시행 전 사건에 개정 규정의 일부를 적용하는 선언이다. `select`는 부칙의 추가 요건에 사건일의 포함 하한과 시행일의 제외 상한을 `dayLE`로 결합한다. 위 사례에서 하한은 상속개시일에만 적용한다. 행위일에는 별도로 시행 전이라는 상한만 둔다.

`Path.extend`는 본문과 같은 사건 키를 쓰며 부칙과 위계·시행 기간이 일치하는 조문을 받는다. 적용례 경로의 기준일은 부칙과 같은 `asOf`다. 직전 규칙이 주결론을 지지하는지 `supportedBy`로 확인한다. 작성자가 해당 부분의 실체 요건을 따로 지정하며 `none`은 직전 경로의 지지만으로 충분하다는 뜻이다.

[prior_application_requires_period](../../lean/LexKernel/StatuteSafety.lean)는 컴파일된 적용례 본문이 확정되려면 두 날짜 조건이 모두 확인되어야 함을 보인다. 등록된 개별 규정의 실체 요건이나 다른 부칙과의 우선순위는 별도 검토 대상이다.

## 법적 질문과 반례

| 원문 | 판단에 필요한 자료와 결과 |
|---|---|
| [제1009조 제1항·제2항](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1031182197) | civilCoheirs에서 coheirsSameRank를 확인한다. 배우자 없이 peer가 둘 이상이면 균분한다. 배우자와 함께 상속하려면 peersAreDescendants와 peersAreAscendants 중 하나가 참이고 다른 하나가 거짓이어야 한다. 두 명이 모두 직계비속이거나 모두 직계존속이면 각 2/7, 배우자 3/7이다. |
| [제1001조](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1026990663) | 피대습자가 실제로 상속할 직계비속 또는 형제자매였고, 선사망·제1004조 결격·제1004조의2 상속권 상실 중 하나가 성립해야 한다. civilSubstitutes에서 그 직계비속이 한 명 이상이면 순위 대습을 인정한다. 상속포기만으로 이 판단을 만들 수 없다. |
| [제1003조 제2항](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1026990683) | 해당 피대습자의 배우자에게는 선사망을 별도로 요구한다. predecessorDeathDate가 상속개시일과 같을 때만 predecessorDiedEarlierSameDay로 선후를 확인한다. 일자만 같으면 미정이다. |
| [제1010조 제1항·제2항](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1026990851) | 피대습자의 몫을 기준으로 직계비속 둘 이상이면 균분하고, 제2항 후문에 따라 배우자 경로도 검사한다. 선사망한 사람의 배우자와 직계비속 한 명이면 3/5와 2/5, 배우자만 있으면 3/3이다. 배우자 없이 직계비속 한 명만 있을 때는 제1항의 단독 대습 경로에서 피대습자 몫의 1/1을 표시한다. 명부가 열려 있거나 다른 상속인 후보가 미정이면 단독 지분을 확정하지 않는다. |

[사건 벡터](../../tests/vectors/civil_code.json)의 CIVIL_COHERITANCE와 CIVIL_SUBSTITUTION이 입력 예시다. [반례 검사](../../tests/succession.test.mjs)는 중복된 개인, 두 번째 배우자 후보, 상충하는 친족관계, 상속개시일 전후, 선사망과 결격의 차이를 검사한다.

## 명단이 증명하지 않는 것

- 각 명단의 included는 자격을 검토한 결과다. 대습 명단에는 한 피대습자에 관하여 순위와 촌수를 확인한 같은 순위의 적격 직계비속과 그 피대습자의 배우자만 넣는다. substitutesSameBranch로 이 범위를 확인한다. 가족관계, 최근친, 결격 사실과 상속권 상실 선고의 효력은 외부에서 검토해야 한다.
- openWorld의 기본값은 참이다. 추가 구성원이 가능하면 알려진 사람의 지분 하한은 0까지 내려간다. 닫힌 명단에서도 개별 소속이 미정일 수 있다. 예를 들어 직계비속 두 명과 배우자가 확정되고 직계비속 한 명이 미정이면 배우자 지분은 3/9부터 3/7까지다. 각자의 상한이 동시에 실현되지는 않는다.
- 사망한 사람의 배우자와 피상속인의 배우자는 서로 다른 명단의 역할이다. 한 명단 안에서는 단일 배우자를 검사하지만 명단 사이의 신원·관계 모순이나 반복 대습은 검증하지 않는다. 특별수익·기여분·유류분과 최종 분할액도 산출하지 않는다.
