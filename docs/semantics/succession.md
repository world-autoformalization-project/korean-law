# 법정상속분과 대습상속분

[실행 규칙](../../lean/LexKernel/Laws/Statutes/CivilCode/Succession.lean)은 일반 공동상속인 명단과 한 피대습자의 대습상속인 명단을 따로 평가한다. **같은 3/7이라도 전자는 상속재산 전체에 대한 지분이고 후자는 피대습자 몫 중의 지분이다.** 두 명단을 결합해 가계도를 추론하거나 전체 재산에 대한 대습자의 지분을 산출하지 않는다.

## 판본과 입력 범위

[민법 법률 제21454호](https://www.law.go.kr/LSW/lsInfoP.do?ancYnChk=0&chrClsCd=010202&efYd=20260317&lsiSeq=284415)의 2026-03-17 시행본에서 여섯 항·조를 [원문 기록](../../src/laws/statutes/civil_code/source_texts.json)에 동결했다. 이 날짜는 해당 판본의 시작일이다. 상속개시일 successionOpeningDate가 이 날부터 사건 기준일까지인 경우만 다룬다. 날짜 누락은 미정이며 이 판본의 적용 범위 밖에서는 해당 명단 자체가 비활성으로 거절될 수 있다.

[개정법 부칙 제2조](https://www.law.go.kr/lsRvsDocListP.do?lsId=001706)는 2024년 4월 25일 이후 상속이 개시되고 시행 전에 제1004조의2 제1항 또는 제3항의 해당 행위가 있었던 경우에도 제1001조와 제1010조 중 상속권 상실 부분을 적용한다. 이 특례 및 부칙 제4조의 청구기간, 이전 판본은 구현 범위 밖이다. 시행일 전 명단을 거절한 결과로 상속권이 없다고 판단해서는 안 된다.

## 법적 질문과 반례

| 원문 | 판단에 필요한 자료와 결과 |
|---|---|
| [제1009조 제1항·제2항](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1031182197) | civilCoheirs에서 coheirsSameRank를 확인한다. 배우자 없이 peer가 둘 이상이면 균분한다. 배우자와 함께 상속하려면 peersAreDescendants와 peersAreAscendants 중 하나가 참이고 다른 하나가 거짓이어야 한다. 두 명이 모두 직계비속이거나 모두 직계존속이면 각 2/7, 배우자 3/7이다. |
| [제1001조](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1026990663) | 피대습자가 실제로 상속할 직계비속 또는 형제자매였고, 선사망·제1004조 결격·제1004조의2 상속권 상실 중 하나가 성립해야 한다. civilSubstitutes에서 그 직계비속이 한 명 이상이면 순위 대습을 인정한다. 상속포기만으로 이 판단을 만들 수 없다. |
| [제1003조 제2항](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1026990683) | 해당 피대습자의 배우자에게는 선사망을 별도로 요구한다. predecessorDeathDate가 상속개시일과 같을 때만 predecessorDiedEarlierSameDay로 선후를 확인한다. 일자만 같으면 미정이다. |
| [제1010조 제1항·제2항](https://www.law.go.kr/LSW/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1026990851) | 피대습자의 몫을 기준으로 직계비속 둘 이상이면 균분하고, 제2항 후문에 따라 배우자 경로도 검사한다. 선사망한 사람의 배우자와 직계비속 한 명이면 3/5와 2/5, 배우자만 있으면 3/3이다. 배우자 없이 직계비속 한 명만 있을 때는 제1항의 기준만 표시한다. |

[사건 벡터](../../tests/vectors/civil_code.json)의 CIVIL_COHERITANCE와 CIVIL_SUBSTITUTION이 입력 예시다. [반례 검사](../../tests/succession.test.mjs)는 중복된 개인, 두 번째 배우자 후보, 상충하는 친족관계, 상속개시일 전후, 선사망과 결격의 차이를 검사한다.

## 명단이 증명하지 않는 것

- 각 명단의 included는 자격을 검토한 결과다. 대습 명단에는 한 피대습자에 관하여 순위와 촌수를 확인한 같은 순위의 적격 직계비속과 그 피대습자의 배우자만 넣는다. substitutesSameBranch로 이 범위를 확인한다. 가족관계, 최근친, 결격 사실과 상속권 상실 선고의 효력은 외부에서 검토해야 한다.
- openWorld의 기본값은 참이다. 추가 구성원이 가능하면 알려진 사람의 지분 하한은 0까지 내려간다. 닫힌 명단에서도 개별 소속이 미정일 수 있다. 예를 들어 직계비속 두 명과 배우자가 확정되고 직계비속 한 명이 미정이면 배우자 지분은 3/9부터 3/7까지다. 각자의 상한이 동시에 실현되지는 않는다.
- 사망한 사람의 배우자와 피상속인의 배우자는 서로 다른 명단의 역할이다. 한 명단 안에서는 단일 배우자를 검사하지만 명단 사이의 신원·관계 모순이나 반복 대습은 검증하지 않는다. 특별수익·기여분·유류분과 최종 분할액도 산출하지 않는다.
