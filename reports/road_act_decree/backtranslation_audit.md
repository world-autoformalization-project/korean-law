# 도로법 시행령 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-ROAD-DEC-55-1 · 제55조 본문 및 제1호 — 도로점용허가 대상 시설 중 제1호 해당 여부

> 법 제61조제3항에 따라 도로점용허가(법 제107조에 따라 국가 또는 지방자치단체가 시행하는 사업에 관계되는 점용인 경우에는 협의 또는 승인을 말한다)를 받아 도로를 점용할 수 있는 공작물ㆍ물건, 그 밖의 시설의 종류는 다음 각 호와 같다.
1. 전봇대ㆍ전선, 공중선, 가로등, 변압탑, 지중배전용기기함, 무선전화기지국, 종합유선방송용단자함, 발신전용휴대전화기지국, 교통량검지기, 주차측정기, 전기자동차 충전시설, 태양광발전시설, 태양열발전시설, 풍력발전시설, 우체통, 소화전, 모래함, 제설용구함, 공중전화, 송전탑, 그 밖에 이와 유사한 것

원문 ROAD-DEC-55-1 · SHA-256 897ba1cec9b45b1db132c21e36d5639ade7e21e5d50b43e153e3233fe0b362a4

- 적용 기준 asOf · 2026-09-18부터 미정까지(종료일 제외)
- 요건 (신청 시설이 가로등임 (roadFacilityIsLamp) 또는 (가로등 외에 제1호에 명시적으로 열거된 종류임 (roadFacilityOtherNamedKind) 또는 미결 판단 제1호에 열거된 것과 유사한 시설 (ROAD-SLOT-55-SIMILAR · highProbability · 부담 applicant)))
- 예외 없음
- 도출 제도적 사실 road_listed_facility(facility, roadApplication)
- 위임 근거 {"parentId":"RULE-ROAD-61-3","scope":"도로점용허가 대상 공작물·물건 및 시설의 종류","subject":"roadFacilityKinds"}
- 해석 선택 [modelingAssumption] 그 밖에 이와 유사한 것 → 가로등·나머지 명시 열거·유사성을 독립 경로로 두고 유사성은 신청인 부담 슬롯으로 둠 (제1호 불해당만으로 다른 호의 대상까지 부정하지 않음)
- 대조 항목 ‘법 제61조제3항’ → `/delegation/parentId` = `RULE-ROAD-61-3` · 검토 대기
- 대조 항목 ‘가로등’ → `/pre/args/0/args/0` = `roadFacilityIsLamp` · 검토 대기
- 대조 항목 ‘그 밖에 이와 유사한 것’ → `/pre/args/1/args/1/args/0` = `ROAD-SLOT-55-SIMILAR` · 검토 대기
