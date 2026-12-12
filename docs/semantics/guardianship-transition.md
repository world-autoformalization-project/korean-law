# 민법 부칙의 금치산·한정치산 경과조치

[법률 제10429호 민법 일부개정법률 부칙](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=110914&viewCls=lsRvsDocInfoR)의 제1조와 제2조 두 항을 [Lean 규칙](../../lean/LexKernel/Laws/Statutes/CivilCode/GuardianshipTransition.lean)으로 작성했다. 한 사람에 대해 기준일 현재 종전 규정이 계속 적용되는지, 종전 선고가 이 부칙에 따라 장래를 향해 실효되었는지를 각각 확인한다.

## 적용 시점

| 기준일과 사건 | 제2조 제1항의 계속 적용 | 제2조 제2항의 실효 |
|---|---|---|
| 2013년 6월 30일까지 | 적용 규칙 없음 | 적용 규칙 없음 |
| 2013년 7월 1일부터 2018년 6월 30일까지, 해당 후견 사건 없음이 확인됨 | 참 | 거짓 |
| 같은 기간에 해당 후견 사건이 발생한 날부터 | 거짓 | 참 |
| 같은 기간에 해당 후견 사건의 발생 여부 미정 | 미정 | 미정 |
| 2018년 7월 1일부터 | 거짓 | 참 |

표는 시행 당시 종전 선고가 유효하고 부칙 밖의 별도 소멸 사유가 없는 경우다. 두 종류의 선고가 모두 없으면 계속 적용도 실효도 거짓이다. 5년 뒤에 종전 선고 여부가 미정이면 계속 적용은 거짓이고 실효 여부는 미정이다.

[원문 참조](../../lean/LexKernel/Laws/Statutes/CivilCode/GuardianshipTransitionSources.lean)의 제2조 제2항에는 같은 문언을 쓰는 보조 경로가 있다. `EVENT`는 후견 사건일에 법이 시행 중인지, 그 날이 기준일을 넘지 않았는지 확인한다. `5Y`는 시행 첫날을 포함해 5년이 지난 2018년 7월 1일부터 활성화한다. 이 경로의 시작일은 기간 경과 조건이 처음 충족되는 날짜다. 개정법의 시행일은 2013년 7월 1일이다. 두 경로는 문언에서 각 시작점이 정해져 있으므로 `closedHistory`로 그 이전의 경로를 닫았다. 이 모델은 장래 실효 시점을 행위 기한처럼 휴일 뒤로 연장하지 않는다.

## 입력 예

`node scripts/run.mjs eval`에서 다음 사례의 종전 한정치산 선고는 2016년 1월 20일부터 실효된다. 같은 자료로 `asOf`만 2016년 1월 19일로 바꾸면 종전 규정이 적용된다.

```json
{"timeline":{"asOf":"2016-01-20","events":{"civil10429FirstEventDate":"2016-01-20"}},"facts":{"quasiInterdictedAt10429Commencement":true,"civil10429SpecificGuardianship":true}}
```

- `interdictedAt10429Commencement`와 `quasiInterdictedAt10429Commencement`는 시행 당시 각각 금치산과 한정치산 선고가 유효했는지 나타낸다. 선고일과 취소 이력은 별도 확인한 사실로 받는다.
- `civil10429FirstEventDate`는 개정법에 따른 최초의 해당 사건일이다. `civil10429AdultGuardianship`, `civil10429LimitedGuardianship`, `civil10429SpecificGuardianship`, `civil10429SupervisorAppointed`는 각각 성년후견 개시, 한정후견 개시, 특정후견 개시, 임의후견감독인 선임을 뜻한다. 사건이 없음을 확인했다면 네 값을 모두 거짓으로 입력한다. 사건 종류가 확인돼도 날짜를 알 수 없으면 발생 시점은 미정이다.
- 선고의 장래 실효로 과거 행위의 효력을 다시 판정하지 않는다. 개별 후견의 성립 요건, 종전 선고의 별도 취소, 다른 법령의 인용에 관한 부칙 제3조는 범위 밖이다.

[검사](../../tests/guardianship-transition.test.mjs)는 시행일, 후견 사건일, 5년 경계의 양쪽과 사건 기록 지연을 확인한다.
