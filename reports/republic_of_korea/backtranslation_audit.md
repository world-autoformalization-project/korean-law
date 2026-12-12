# 대한민국헌법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-KR-49-QUORUM · 제3장 국회 제49조 — 일반 의결의 재적의원 과반수 출석

> 국회는 헌법 또는 법률에 특별한 규정이 없는 한 재적의원 과반수의 출석과 출석의원 과반수의 찬성으로 의결한다. 가부동수인 때에는 부결된 것으로 본다.

원문 KR-ART-49 · SHA-256 9bb71d086533dae5d462b21d977813d0f65adb5f67c872b45998769d7ea93d14

- 적용 기준 asOf · 1988-02-25부터 미정까지(종료일 제외)
- 요건 (헌법 또는 법률에 특별한 규정이 없는 표결 (assemblyOrdinaryVote · 부담 assembly) 그리고 명단 assemblyMembers의 ["yes","no","abstain"] 소속 인원 > 명단 assemblyMembers의 ["absent"] 소속 인원)
- 예외 없음
- 명단 assemblyMembers · 분류 ["yes","no","abstain","absent"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 assembly_ordinary_quorum(assembly, motion)
- 공통 원문 사유 한 조문의 출석정족수, 가결 요건, 동수 부결 의제를 별도 판단으로 추적
- 해석 선택 [modelingAssumption] 특별한 규정이 없는 한 → 특별규정 부재를 확인한 한 건의 표결을 입력 (특별규정 검토 누락을 일반 정족수의 적용 근거로 삼지 않음)
- 해석 선택 [modelingAssumption] 재적의원 과반수의 출석 → 출석자가 결석자보다 많은지 비교 (표결 당시 재적의원 명단에서 각 의원은 한 분류에만 속함)
- 대조 항목 ‘헌법 또는 법률에 특별한 규정이 없는 한’ → `/pre/args/0/args/0` = `assemblyOrdinaryVote` · 검토 대기
- 대조 항목 ‘재적의원 과반수’ → `/pre/args/1/args/0` = `gt` · 검토 대기
- 대조 항목 ‘출석’ → `/pre/args/1/args/1/args/1` = `["yes","no","abstain"]` · 검토 대기
- 대조 항목 ‘재적의원’ → `/pre/args/1/args/2/args/1` = `["absent"]` · 검토 대기

## RULE-KR-49-PASS · 제3장 국회 제49조 — 일반 의결의 출석의원 과반수 찬성

> 국회는 헌법 또는 법률에 특별한 규정이 없는 한 재적의원 과반수의 출석과 출석의원 과반수의 찬성으로 의결한다. 가부동수인 때에는 부결된 것으로 본다.

원문 KR-ART-49 · SHA-256 9bb71d086533dae5d462b21d977813d0f65adb5f67c872b45998769d7ea93d14

- 적용 기준 asOf · 1988-02-25부터 미정까지(종료일 제외)
- 요건 (제도적 사실 assembly_ordinary_quorum(assembly, motion) 그리고 명단 assemblyMembers의 ["yes"] 소속 인원 > 명단 assemblyMembers의 ["no","abstain"] 소속 인원)
- 예외 없음
- 명단 assemblyMembers · 분류 ["yes","no","abstain","absent"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 assembly_motion_passed(assembly, motion)
- 공통 원문 사유 한 조문의 출석정족수, 가결 요건, 동수 부결 의제를 별도 판단으로 추적
- 해석 선택 [modelingAssumption] 출석의원 과반수의 찬성 → 찬성 수가 반대와 기권의 합보다 커야 함 (기권한 출석의원도 출석의원 수에 포함함)
- 대조 항목 ‘재적의원 과반수의 출석’ → `/pre/args/0/args/0/args/0` = `assembly_ordinary_quorum` · 검토 대기
- 대조 항목 ‘출석의원 과반수’ → `/pre/args/1/args/0` = `gt` · 검토 대기
- 대조 항목 ‘찬성’ → `/pre/args/1/args/1/args/1` = `["yes"]` · 검토 대기
- 대조 항목 ‘출석의원’ → `/pre/args/1/args/2/args/1` = `["no","abstain"]` · 검토 대기

## RULE-KR-49-TIE · 제3장 국회 제49조 — 일반 의결의 가부동수 부결 의제

> 국회는 헌법 또는 법률에 특별한 규정이 없는 한 재적의원 과반수의 출석과 출석의원 과반수의 찬성으로 의결한다. 가부동수인 때에는 부결된 것으로 본다.

원문 KR-ART-49 · SHA-256 9bb71d086533dae5d462b21d977813d0f65adb5f67c872b45998769d7ea93d14

- 적용 기준 asOf · 1988-02-25부터 미정까지(종료일 제외)
- 요건 (제도적 사실 assembly_ordinary_quorum(assembly, motion) 그리고 명단 assemblyMembers의 ["yes"] 소속 인원 = 명단 assemblyMembers의 ["no"] 소속 인원)
- 예외 없음
- 명단 assemblyMembers · 분류 ["yes","no","abstain","absent"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 assembly_motion_rejected_on_tie(assembly, motion)
- 간주 가부동수인 때에는 부결된 것으로 본다.
- 공통 원문 사유 한 조문의 출석정족수, 가결 요건, 동수 부결 의제를 별도 판단으로 추적
- 해석 선택 [modelingAssumption] 가부동수 → 출석정족수가 충족된 표결에서 찬성과 반대 수가 같은 경우로 한정 (기권은 가부 양쪽에서 제외하고 전원 기권도 수적 동수로 처리)
- 대조 항목 ‘가부동수’ → `/pre/args/1/args/0` = `eq` · 검토 대기
- 대조 항목 ‘가부동수’ → `/pre/args/1/args/2/args/1` = `["no"]` · 검토 대기
- 대조 항목 ‘부결된 것으로 본다’ → `/conclusions/0/args/0` = `assembly_motion_rejected_on_tie` · 검토 대기
