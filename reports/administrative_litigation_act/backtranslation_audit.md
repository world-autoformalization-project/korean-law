# 행정소송법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-AL-20-1-APPEAL · 제20조 제1항 — 행정심판에 따른 취소소송 제소기간 기산 특례

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 적용 기준 asOf · 2026-05-12부터 미정까지(종료일 제외)
- 요건 (이 처분에 관한 행정심판청구가 있었음 (administrativeAppealFiled) 그리고 (administrativeAppealDate ≤ 평가일 그리고 ((제18조제1항 단서 또는 그 밖의 행정심판청구 가능 사유가 있음 (administrativeAppealAvailable) 또는 행정청이 행정심판청구가 가능하다고 잘못 알림 (incorrectAppealNotice)) 그리고 미결 판단 청구기간 등 이 심판청구에 제20조제1항 단서를 적용할 전제가 충족됨 (AL-SLOT-20-1-REVIEW · highProbability · 부담 plaintiff))))
- 예외 없음
- 도출 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 행정심판청구가 있은 때 → 청구 가능성 또는 오고지와 실제 청구를 요구하고 청구기간 등 적용 전제는 원고 부담의 고도 개연성 슬롯으로 둠 (청구를 접수했다는 사실만으로 기산점을 옮기지 않음)
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/0/args/0` = `administrativeAppealFiled` · 검토 대기
- 대조 항목 ‘잘못 알린 경우’ → `/pre/args/1/args/1/args/0/args/1/args/0` = `incorrectAppealNotice` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/0/args/0/dayLE/earlier/event/key` = `administrativeAppealDate` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/1/args/1/args/0` = `AL-SLOT-20-1-REVIEW` · 검토 대기

## RULE-AL-20-1 · 제20조 제1항 — 안 날 또는 재결서 정본 송달일부터 90일 요건

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 적용 기준 asOf · 2026-05-12부터 미정까지(종료일 제외)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 (dispositionKnownDate ≤ 평가일 그리고 (부정(dispositionKnownDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd))))) 또는 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 ((dispositionDate이(가) administrativeAppealDate 당일 또는 그 이전 그리고 administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전) 그리고 (reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전 그리고 (reviewServiceDate ≤ 평가일 그리고 (부정(reviewServiceDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd))))))))
- 예외 없음
- 도출 제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction)
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 90일 이내 → 초일을 빼고 90일째까지 인정하며 토요일·공휴일 연장은 검토한 말일을 별도 입력함 (연장 여부가 없으면 통상 기간 경과 후 미정으로 남김. 송달 전 제소는 이 경로에서 판단하지 않음)
- 대조 항목 ‘안 날부터’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `dispositionKnownDate` · 검토 대기
- 대조 항목 ‘90일 이내’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `91` · 검토 대기
- 대조 항목 ‘재결서의 정본을 송달받은 날’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `reviewServiceDate` · 검토 대기

## RULE-AL-20-2 · 제20조 제2항 — 처분 또는 재결일부터 1년 요건과 정당한 사유

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 적용 기준 asOf · 2026-05-12부터 미정까지(종료일 제외)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate ≤ 평가일 그리고 (부정(dispositionDate부터 12개월 경과 (초일 불산입)) 또는 ((1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd) 또는 미결 판단 제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음 (AL-SLOT-20-2-CAUSE · highProbability · 부담 plaintiff))))) 또는 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 ((dispositionDate이(가) administrativeAppealDate 당일 또는 그 이전 그리고 administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전) 그리고 (reviewDecisionDate ≤ 평가일 그리고 (부정(reviewDecisionDate부터 12개월 경과 (초일 불산입)) 또는 ((1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd) 또는 미결 판단 제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음 (AL-SLOT-20-2-CAUSE · highProbability · 부담 plaintiff))))))))
- 예외 없음
- 도출 제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction)
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 1년 → 초일을 빼고 12개월이 경과하기 전까지 인정하며 토요일·공휴일 연장은 검토한 말일로 받음 (90일 기간의 인지일·송달일과 이 항의 처분일·재결일을 구별함)
- 해석 선택 [modelingAssumption] 정당한 사유 → 원고 부담의 고도 개연성 슬롯으로 두고 이 항의 1년 요건에만 적용함 (그 사유만으로 제1항의 90일 요건을 면제하지 않음)
- 대조 항목 ‘1년’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0/args/0/elapsed/months` = `12` · 검토 대기
- 대조 항목 ‘裁決이 있은 날’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `reviewDecisionDate` · 검토 대기
- 대조 항목 ‘정당한 사유’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-20-2-CAUSE` · 검토 대기

## RULE-AL-20-3 · 제20조 제3항 — 취소소송의 90일 기간은 불변기간임

> ③제1항의 규정에 의한 기간은 불변기간으로 한다.

원문 AL-ART-20-3 · SHA-256 778d336c9f3fb4f860a9dd0c06f775d4874ac013b3161b98d737cf10fc6180e4

- 적용 기준 asOf · 2026-05-12부터 미정까지(종료일 제외)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit))
- 예외 없음
- 도출 제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction)
- 해석 선택 [modelingAssumption] 제1항의 규정에 의한 기간 → 불변기간의 성질을 제1항의 90일에만 연결함 (기간 경과 여부나 실제 소송행위 추후보완의 인정 여부를 이 성질로 단정하지 않음)
- 대조 항목 ‘불변기간’ → `/conclusions/0/args/0` = `annulment_ninety_days_peremptory` · 검토 대기

## RULE-AL-20-2-FILED · 제20조 제2항 — 취소소송 제기 당시 두 기간 요건의 충족

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 적용 기준 asOf · 2026-05-12부터 미정까지(종료일 제외)
- 요건 (이 처분을 대상으로 하는 취소소송 (annulmentSuit) 그리고 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 (RULE-AL-20-1의 지지 경로로 성립한 판단 (제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction)) 그리고 RULE-AL-20-2의 지지 경로로 성립한 판단 (제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction)))))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_in_time(plaintiff, disposition, annulmentAction)
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 취소소송은 → 같은 처분에 관한 두 기간의 적용 결과를 실제 제소일의 기록에서 함께 확인함 (그 뒤에 기간이 지났다는 사실로 과거 제소의 기간 준수 여부를 바꾸지 않음. 다른 소송요건은 별도임)
- 대조 항목 ‘제기하지 못한다’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘취소소송은’ → `/pre/args/1/args/1/args/1/args/0` = `RULE-AL-20-2` · 검토 대기
