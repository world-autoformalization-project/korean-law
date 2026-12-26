# 법령 등 공포에 관한 법률 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-PROMULGATION · 모듈 statutes/promulgation_act

## RULE-PROM-13 · 제13조 — 특별한 규정이 없는 대통령령의 시행 대기기간 경과

> 대통령령, 총리령 및 부령은 특별한 규정이 없으면 공포한 날부터 20일이 경과함으로써 효력을 발생한다.

원문 PROM-ART-13 · SHA-256 8fc8094171f2f1295032f89ac88a8a478b904488c44b0f5b0810fb4bbacf7fc4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 적용 기준 asOf · 2018-10-16부터 (종료일 미정)
- 요건 (이 대통령령의 시행일에 특별한 규정이 없음 (decreeNoSpecialCommencement) 그리고 decreePublicationDate + 21일 ≤ 평가일)
- 예외 없음
- 도출 제도적 사실 decree_default_wait_elapsed(decree)
- 해석 선택 [modelingAssumption] 공포한 날부터 20일이 경과함으로써 → 대통령령에 한해 공포일을 제외한 20일이 지난 다음 날부터 기간 경과를 인정함 (발령 권능, 공포 행위와 시행유예기간 준수는 독립된 문제여서 이 기간 판단으로 인정하지 않음)
- 대조 항목 ‘특별한 규정이 없으면’ → `/pre/args/0/args/0` = `decreeNoSpecialCommencement` · 검토 대기
- 대조 항목 ‘공포한 날부터 20일이 경과’ → `/pre/args/1/args/0/dayLE/days` = `21` · 검토 대기
