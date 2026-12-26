# 행정소송법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-ADMIN-LITIGATION · 모듈 statutes/administrative_litigation_act
- 외부 전제로 허용하는 판단 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction)
- 외부 전제로 허용하는 판단 제도적 사실 administrative_party_action_period_set_by_law(plaintiff, partyAction, statutoryPeriod)

## RULE-AL-18-1 · 제18조 제1항 — 다른 법률의 재결 전치 규정이 없는 경우의 직접 제소

> ①취소소송은 법령의 규정에 의하여 당해 처분에 대한 행정심판을 제기할 수 있는 경우에도 이를 거치지 아니하고 제기할 수 있다. 다만, 다른 법률에 당해 처분에 대한 행정심판의 재결을 거치지 아니하면 취소소송을 제기할 수 없다는 규정이 있는 때에는 그러하지 아니하다.

원문 AL-ART-18-1 · SHA-256 47abc617235ffacf0de45e188e05b56d3fc14bc9265593fe89d6b25a93c8461d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 부정(제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 도출 제도적 사실 annulment_review_optional_under_article_18_1(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0 (부정) · 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [openForPlane2] 다른 법률 → 이 사건의 재결 전치 규정은 외부 법률판단으로 확인함 (다른 법률의 미검토를 규정 부재로 보지 않음. 이 항의 적용 여부로 기간 준수나 소송 적법성을 정하지 않음)
- 대조 항목 ‘다른 법률’ → `/pre/args/1/args/0/args/0/args/0` = `annulment_review_required_by_other_act` · 검토 대기
- 대조 항목 ‘거치지 아니하고’ → `/conclusions/0/args/0` = `annulment_review_optional_under_article_18_1` · 검토 대기

## RULE-AL-18-2 · 제18조 제2항 — 심판청구 후 재결을 기다리지 않아도 되는 경우

> ②제1항 단서의 경우에도 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판의 재결을 거치지 아니하고 취소소송을 제기할 수 있다. 1. 행정심판청구가 있은 날로부터 60일이 지나도 재결이 없는 때 2. 처분의 집행 또는 절차의 속행으로 생길 중대한 손해를 예방하여야 할 긴급한 필요가 있는 때 3. 법령의 규정에 의한 행정심판기관이 의결 또는 재결을 하지 못할 사유가 있는 때 4. 그 밖의 정당한 사유가 있는 때

원문 AL-ART-18-2 · SHA-256 6e66e8bd895083588160ad9c06b72a2e038b99ac81e1bd62a4281dafc1ec46dd

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-18-4
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-18-4의 지지 경로로 성립한 판단 (제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction)) 그리고 ((이 처분에 관한 행정심판청구가 있었음 (administrativeAppealFiled) 그리고 (dispositionDate이(가) administrativeAppealDate 당일 또는 그 이전 그리고 administrativeAppealDate ≤ 평가일)) 그리고 ((주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]) 그리고 ((administrativeAppealDate + 61일 ≤ 평가일 그리고 청구일과 재결 부재에 관한 소명 자료가 있음 (reviewDelayShown · 증명도 primaFacie · 부담 plaintiff)) 또는 ((미결 판단 집행 또는 절차 속행으로 예상되는 손해의 발생 경위·규모·시기에 관한 기초 사실이 있음 (AL-SLOT-18-2-URGENT-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 중대한 손해를 예방할 긴급한 필요가 인정되는가 (AL-SLOT-18-2-URGENT-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 심판기관의 의결 또는 재결을 방해하는 것으로 주장된 사정이 있음 (AL-SLOT-18-2-UNABLE-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 그 사정이 법령상 의결 또는 재결을 하지 못할 사유인가 (AL-SLOT-18-2-UNABLE-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 재결을 거치지 않은 이유로 주장된 사정이 있었음 (AL-SLOT-18-2-OTHER-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 그 사정이 재결을 거치지 않을 그 밖의 정당한 사유인가 (AL-SLOT-18-2-OTHER-ASSESSMENT · 근거와 이유 필요))))))))
- 예외 없음
- 도출 제도적 사실 annulment_without_review_decision(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-4 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 재결을 거치지 아니하고 → 처분일 이후의 실제 심판청구부터 재결일 전까지를 확인함 (이미 정본을 송달받았다면 미재결로 보지 않음. 미송달만으로 재결 부재를 추론하지 않음)
- 해석 선택 [modelingAssumption] 60일이 지나도 → 청구일을 제외한 60일이 지난 뒤 재결이 없는지를 확인함 (기간의 경과와 미재결 자료를 모두 요구함. 나머지 세 사유에는 60일을 적용하지 않음)
- 해석 선택 [openForPlane2] 그 밖의 정당한 사유 → 원고의 소명이 필요한 별도 판단으로 둠 (제소기간에 관한 정당한 사유와 공유하지 않음)
- 대조 항목 ‘제1항 단서’ → `/pre/args/0/args/0` = `RULE-AL-18-4` · 검토 대기
- 대조 항목 ‘재결이 없는 때’ → `/pre/args/1/args/1/args/0/args/0/args/0/0` = `reviewDecisionDate` · 검토 대기
- 대조 항목 ‘재결이 없는 때’ → `/pre/args/1/args/1/args/0/args/1/args/0/0` = `reviewServiceDate` · 검토 대기
- 대조 항목 ‘60일이 지나도’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `61` · 검토 대기
- 대조 항목 ‘재결이 없는 때’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/2` = `primaFacie` · 검토 대기
- 대조 항목 ‘긴급한 필요’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-18-2-URGENT-FACTS` · 검토 대기
- 대조 항목 ‘긴급한 필요’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-18-2-URGENT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘의결 또는 재결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-18-2-UNABLE-FACTS` · 검토 대기
- 대조 항목 ‘의결 또는 재결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-18-2-UNABLE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘그 밖의 정당한 사유’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0` = `AL-SLOT-18-2-OTHER-FACTS` · 검토 대기
- 대조 항목 ‘그 밖의 정당한 사유’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-18-2-OTHER-ASSESSMENT` · 검토 대기

## RULE-AL-18-3 · 제18조 제3항 — 심판청구 자체를 생략할 수 있는 경우

> ③제1항 단서의 경우에 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판을 제기함이 없이 취소소송을 제기할 수 있다. 1. 동종사건에 관하여 이미 행정심판의 기각재결이 있은 때 2. 서로 내용상 관련되는 처분 또는 같은 목적을 위하여 단계적으로 진행되는 처분중 어느 하나가 이미 행정심판의 재결을 거친 때 3. 행정청이 사실심의 변론종결후 소송의 대상인 처분을 변경하여 당해 변경된 처분에 관하여 소를 제기하는 때 4. 처분을 행한 행정청이 행정심판을 거칠 필요가 없다고 잘못 알린 때

원문 AL-ART-18-3 · SHA-256 6f7befe1c196725a5e1b332cc57ee39c67cb881cef970665c8eb986bd64b05fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 열거 방식 한정열거
- 참조 RULE-AL-18-4
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-18-4의 지지 경로로 성립한 판단 (제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction)) 그리고 ((주 분기 선택 조건 [관찰(administrativeAppealDate) 중 하나라도 기록에 있음]에 해당하면 [부정(administrativeAppealDate ≤ 평가일)], 그 밖에는 [부정(이 처분에 관한 행정심판청구가 있었음 (administrativeAppealFiled))] 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate, reviewNotDecided) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)]], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate, reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]], 그 밖에는 [1(scalar) = 1(scalar)])) 그리고 ((adminSimilarDecisionDate ≤ 평가일 그리고 (미결 판단 다른 사건에 관하여 행정심판 기각재결이 있었음 (AL-SLOT-18-3-SIMILAR-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 그 기각재결이 동종사건에 관한 것인가 (AL-SLOT-18-3-SIMILAR-ASSESSMENT · 근거와 이유 필요))) 또는 ((adminLinkedDecisionDate ≤ 평가일 그리고 ((미결 판단 해당 재결의 대상 처분과 이 처분의 내용상 연결 근거로 든 구체적 사실이 있음 (AL-SLOT-18-3-LINKED-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 이들 처분이 내용상 서로 관련된 처분인가 (AL-SLOT-18-3-LINKED-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 해당 재결의 대상 처분과 이 처분의 순서·추진 경위에 관한 주장 사실이 있음 (AL-SLOT-18-3-STAGED-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 이들 처분이 같은 목적을 위하여 단계적으로 진행되는 처분인가 (AL-SLOT-18-3-STAGED-ASSESSMENT · 근거와 이유 필요)))) 또는 (((adminHearingClosedDate + 1일 ≤ dispositionDate 또는 (adminHearingClosedDate이(가) dispositionDate 당일 또는 그 이전 그리고 (dispositionDate이(가) adminHearingClosedDate 당일 또는 그 이전 그리고 같은 날 사실심의 변론종결 후에 처분을 변경함 (adminChangedLaterSameDay · 증명도 primaFacie · 부담 plaintiff)))) 그리고 행정청이 종전 소송 대상 처분을 변경하여 그 변경 처분에 관해 제소함 (adminChangedSuit · 증명도 primaFacie · 부담 plaintiff)) 또는 처분청이 행정심판을 거칠 필요가 없다고 잘못 알림 (adminIncorrectBypassNotice · 증명도 primaFacie · 부담 plaintiff))))))
- 예외 없음
- 도출 제도적 사실 annulment_without_review_request(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-4 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 제기함이 없이 → 이 처분에 심판청구를 하지 않은 경우만 다룸 (이 심판의 재결이나 정본 송달이 이미 확인되면 청구 생략을 인정하지 않음. 동종사건이나 관련 처분의 재결은 구별함)
- 해석 선택 [modelingAssumption] 변론종결후 → 처분일은 변경된 처분의 날짜이며 같은 날은 별도 선후 자료를 요구함 (시간 순서만으로 변경된 처분에 대한 소송인지 추론하지 않음)
- 해석 선택 [modelingAssumption] 거칠 필요가 없다고 → 처분청의 전치 불필요 오고지를 별도로 확인함 (심판청구가 가능하다는 오고지와 구별함)
- 대조 항목 ‘제기함이 없이’ → `/pre/args/1/args/0/args/0/args/0/0` = `administrativeAppealDate` · 검토 대기
- 대조 항목 ‘동종사건’ → `/pre/args/1/args/1/args/0/args/1/args/0/args/0` = `AL-SLOT-18-3-SIMILAR-FACTS` · 검토 대기
- 대조 항목 ‘동종사건’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/0` = `AL-SLOT-18-3-SIMILAR-ASSESSMENT` · 검토 대기
- 대조 항목 ‘내용상 관련되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0/args/0/args/0` = `AL-SLOT-18-3-LINKED-FACTS` · 검토 대기
- 대조 항목 ‘내용상 관련되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0/args/1/args/0` = `AL-SLOT-18-3-LINKED-ASSESSMENT` · 검토 대기
- 대조 항목 ‘단계적으로 진행되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/0` = `AL-SLOT-18-3-STAGED-FACTS` · 검토 대기
- 대조 항목 ‘단계적으로 진행되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0` = `AL-SLOT-18-3-STAGED-ASSESSMENT` · 검토 대기
- 대조 항목 ‘변론종결후’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `adminChangedSuit` · 검토 대기
- 대조 항목 ‘거칠 필요가 없다고’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0` = `adminIncorrectBypassNotice` · 검토 대기
- 대조 항목 ‘잘못 알린 때’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/2` = `primaFacie` · 검토 대기

## RULE-AL-18-4 · 제18조 제4항 — 필요적 전치의 예외사유에 관한 소명 기준

> ④제2항 및 제3항의 규정에 의한 사유는 이를 소명하여야 한다.

원문 AL-ART-18-4 · SHA-256 e58d3fc09ec7682af6e3df5381f4bccef6ef3a1199a9749654450d950d0bfafe

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction))
- 예외 없음
- 도출 제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 판단 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [modelingAssumption] 소명하여야 한다 → 전치 예외를 주장하는 원고에게 각 사유별 소명 기준을 적용함 (소명의 필요성과 개별 사유가 실제로 소명되었는지를 구별함)
- 대조 항목 ‘소명하여야 한다’ → `/conclusions/0/args/0` = `annulment_review_exception_showing_required` · 검토 대기

## RULE-AL-18-2-FILED · 제18조 제2항 — 제소 당시의 전치 예외 · 제18조 제2항

> ②제1항 단서의 경우에도 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판의 재결을 거치지 아니하고 취소소송을 제기할 수 있다. 1. 행정심판청구가 있은 날로부터 60일이 지나도 재결이 없는 때 2. 처분의 집행 또는 절차의 속행으로 생길 중대한 손해를 예방하여야 할 긴급한 필요가 있는 때 3. 법령의 규정에 의한 행정심판기관이 의결 또는 재결을 하지 못할 사유가 있는 때 4. 그 밖의 정당한 사유가 있는 때

원문 AL-ART-18-2 · SHA-256 6e66e8bd895083588160ad9c06b72a2e038b99ac81e1bd62a4281dafc1ec46dd

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-18-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-18-2의 지지 경로로 성립한 판단 (제도적 사실 annulment_without_review_decision(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_without_review_decision(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_without_review_decision(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-2 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 취소소송을 제기할 수 있다 → 실제 제소일의 전치 예외 유무만 확인함 (사후의 요건 보완이나 다른 소송요건을 이 결론으로 판단하지 않음)
- 대조 항목 ‘취소소송을 제기’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘재결을 거치지 아니하고’ → `/pre/args/1/args/0` = `RULE-AL-18-2` · 검토 대기

## RULE-AL-18-3-FILED · 제18조 제3항 — 제소 당시의 전치 예외 · 제18조 제3항

> ③제1항 단서의 경우에 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판을 제기함이 없이 취소소송을 제기할 수 있다. 1. 동종사건에 관하여 이미 행정심판의 기각재결이 있은 때 2. 서로 내용상 관련되는 처분 또는 같은 목적을 위하여 단계적으로 진행되는 처분중 어느 하나가 이미 행정심판의 재결을 거친 때 3. 행정청이 사실심의 변론종결후 소송의 대상인 처분을 변경하여 당해 변경된 처분에 관하여 소를 제기하는 때 4. 처분을 행한 행정청이 행정심판을 거칠 필요가 없다고 잘못 알린 때

원문 AL-ART-18-3 · SHA-256 6f7befe1c196725a5e1b332cc57ee39c67cb881cef970665c8eb986bd64b05fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-18-3
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-18-3의 지지 경로로 성립한 판단 (제도적 사실 annulment_without_review_request(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_without_review_request(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_without_review_request(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-3 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 취소소송을 제기할 수 있다 → 실제 제소일의 전치 예외 유무만 확인함 (사후의 요건 보완이나 다른 소송요건을 이 결론으로 판단하지 않음)
- 대조 항목 ‘취소소송을 제기’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘행정심판을 제기함이 없이’ → `/pre/args/1/args/0` = `RULE-AL-18-3` · 검토 대기

## RULE-AL-20-1-APPEAL · 제20조 제1항 — 행정심판에 따른 취소소송 제소기간 기산 특례

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((이 처분에 관한 행정심판청구가 있었음 (administrativeAppealFiled) 그리고 (dispositionDate이(가) administrativeAppealDate 당일 또는 그 이전 그리고 administrativeAppealDate ≤ 평가일)) 그리고 ((주 분기 선택 조건 [판단(제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) 또는 제18조제1항 단서 또는 그 밖의 행정심판청구 가능 사유가 있음 (administrativeAppealAvailable))], 그 밖에는 [제18조제1항 단서 또는 그 밖의 행정심판청구 가능 사유가 있음 (administrativeAppealAvailable)] 또는 행정청이 행정심판청구가 가능하다고 잘못 알림 (incorrectAppealNotice)) 그리고 법률 판단 심판청구기간 등 적용 요건을 검토할 때 이 청구에 제20조 제1항 단서의 기산 특례가 미치는가 (AL-SLOT-20-1-REVIEW · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/1/args/0 (긍정) · 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) · 도출 후보 없음 · 외부 전제 허용
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 제18조제1항 단서에 규정한 경우 → 같은 사건에 전치 규정이 적용되면 심판청구 가능 사유 중 하나로 인정함 (별도 전치 판단이 없으면 단서까지 포함한 청구 가능 자료를 사용함. 임의 전치만으로 청구 가능성을 부정하지 않음)
- 해석 선택 [openForPlane2] 행정심판청구가 있은 때 → 처분일부터 기준일까지의 실제 심판청구와 청구 가능성 또는 오고지를 확인함. 청구기간 등을 고려한 기산 특례의 적용 여부는 별도 법률 판단으로 받음 (심판청구 사실과 그 법적 효과를 구별함. 미결인 적용 여부를 원고의 증명 실패로 처리해 일반 기산점에 따른 도과를 인정하지 않음)
- 대조 항목 ‘취소소송은’ → `/pre/args/0/args/1/args/0` = `annulmentSuit` · 검토 대기
- 대조 항목 ‘처분등’ → `/pre/args/0/args/0/args/0` = `RULE-ADMIN-15-RECORD` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/0/args/1/args/0/args/0/onOrBefore/earlier` = `dispositionDate` · 검토 대기
- 대조 항목 ‘제18조제1항 단서에 규정한 경우’ → `/pre/args/1/args/1/args/0/args/0/args/1/args/0/args/0/args/0` = `annulment_review_required_by_other_act` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/0/args/0/args/0` = `administrativeAppealFiled` · 검토 대기
- 대조 항목 ‘잘못 알린 경우’ → `/pre/args/1/args/1/args/0/args/1/args/0` = `incorrectAppealNotice` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/0/args/1/args/1/args/0/dayLE/earlier/event/key` = `administrativeAppealDate` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/1/args/1/args/0` = `AL-SLOT-20-1-REVIEW` · 검토 대기

## RULE-AL-20-1-UNAWARE · 제20조 제1항 — 일반 기산점인 처분 인지일 전

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 (부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 주 분기 선택 조건 [관찰(dispositionKnownDate) 중 하나라도 기록에 있음]에 해당하면 [(dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 부정(dispositionKnownDate ≤ 평가일))], 그 밖에는 [기준일까지 해당 원고가 처분등이 있음을 알지 못함 (dispositionNotKnown)]))
- 예외 없음
- 도출 제도적 사실 annulment_disposition_knowledge_pending(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘처분등이 있음을 안 날’ → `/pre/args/1/args/1/args/0/0` = `dispositionKnownDate` · 검토 대기
- 대조 항목 ‘안 날부터’ → `/conclusions/0/args/0` = `annulment_disposition_knowledge_pending` · 검토 대기

## RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE · 제20조 제1항 — 일반 기산점인 처분 인지일보다 앞선 제소 기록

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-20-1-UNAWARE
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-20-1-UNAWARE의 지지 경로로 성립한 판단 (제도적 사실 annulment_disposition_knowledge_pending(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_before_recorded_knowledge(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_disposition_knowledge_pending(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-UNAWARE · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 처분등이 있음을 안 날부터 → 제소 당시 기록상 인지 전인지 따로 대조함 (순서의 재확인에만 사용함. 제소 사실로 인지일을 보충하거나 기간 도과를 추론하지 않음)
- 대조 항목 ‘제기하여야 한다’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘안 날부터’ → `/pre/args/1/args/0` = `RULE-AL-20-1-UNAWARE` · 검토 대기

## RULE-AL-20-1-PENDING · 제20조 제1항 — 심판 특례상 90일 기산 전

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]])))
- 예외 없음
- 도출 제도적 사실 annulment_service_pending(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘재결서의 정본을 송달받은 날’ → `/pre/args/1/args/1/args/1/args/0/0` = `reviewServiceDate` · 검토 대기
- 대조 항목 ‘기산한다’ → `/conclusions/0/args/0` = `annulment_service_pending` · 검토 대기

## RULE-AL-20-2-PENDING · 제20조 제2항 — 심판 특례상 1년 기산 전

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]])))
- 예외 없음
- 도출 제도적 사실 annulment_review_decision_pending(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘裁決이 있은 날’ → `/pre/args/1/args/1/args/0/args/0/0` = `reviewDecisionDate` · 검토 대기
- 대조 항목 ‘裁決이 있은 날’ → `/conclusions/0/args/0` = `annulment_review_decision_pending` · 검토 대기

## RULE-AL-20-1-ELAPSED · 제20조 제1항 — 조정 말일을 반영한 90일 도과

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (부정(주 분기 선택 조건 [관찰(dispositionKnownDate) 중 하나라도 기록에 있음]에 해당하면 [(dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 부정(dispositionKnownDate ≤ 평가일))], 그 밖에는 [기준일까지 해당 원고가 처분등이 있음을 알지 못함 (dispositionNotKnown)]) 그리고 (dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 (dispositionKnownDate ≤ 평가일 그리고 부정((dispositionKnownDate ≤ 평가일 그리고 (부정(dispositionKnownDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd)))))))) 또는 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 ((administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전) 그리고 (reviewServiceDate ≤ 평가일 그리고 부정((reviewServiceDate ≤ 평가일 그리고 (부정(reviewServiceDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd))))))))))
- 예외 없음
- 도출 제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘90일 이내’ → `/conclusions/0/args/0` = `annulment_ninety_days_elapsed` · 검토 대기

## RULE-AL-20-1-FILED-LATE · 제20조 제1항 — 취소소송 실제 제소일의 90일 도과

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-20-1-ELAPSED
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-20-1-ELAPSED의 지지 경로로 성립한 판단 (제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-ELAPSED · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 90일 이내 → 실제 제소일에 제1항의 90일이 이미 지났는지를 확인함 (제2항의 1년 도과나 그 정당한 사유의 부재로 이 기간의 도과를 추론하지 않음)
- 대조 항목 ‘제기하여야 한다’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘90일 이내’ → `/pre/args/1/args/0` = `RULE-AL-20-1-ELAPSED` · 검토 대기

## RULE-AL-20-2-ELAPSED · 제20조 제2항 — 정당한 사유와 독립된 1년 도과

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate ≤ 평가일 그리고 부정((부정(dispositionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd))))) 또는 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 (administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 (reviewDecisionDate ≤ 평가일 그리고 부정((부정(reviewDecisionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd)))))))))
- 예외 없음
- 도출 제도적 사실 annulment_year_elapsed(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘1년’ → `/conclusions/0/args/0` = `annulment_year_elapsed` · 검토 대기

## RULE-AL-20-1 · 제20조 제1항 — 안 날 또는 재결서 정본 송달일부터 90일 요건

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL, RULE-AL-20-1-PENDING
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 (dispositionKnownDate ≤ 평가일 그리고 (부정(dispositionKnownDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd))))) 또는 ((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 ((administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전) 그리고 (reviewServiceDate ≤ 평가일 그리고 (부정(reviewServiceDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd)))))) 또는 (RULE-AL-20-1-PENDING의 지지 경로로 성립한 판단 (제도적 사실 annulment_service_pending(plaintiff, disposition, annulmentAction)) 그리고 법률 판단 재결서 정본 송달 전의 이 제소에도 제1항 단서의 기산 유예가 미침 (AL-SLOT-20-1-EARLY · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_service_pending(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-PENDING · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 90일 이내 → 초일을 빼고 90일째까지 인정하며 토요일·공휴일 연장은 검토한 말일을 별도 입력함 (연장 여부가 없으면 통상 기간 경과 후 미정으로 남김)
- 해석 선택 [openForPlane2] 송달받은 날부터 → 송달 전 제소에 기산 유예가 미치는지는 독립된 법률 판단으로 둠 (기산 전에는 기간 도과나 전치 요건 충족을 추론하지 않음)
- 대조 항목 ‘안 날부터’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `dispositionKnownDate` · 검토 대기
- 대조 항목 ‘90일 이내’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `91` · 검토 대기
- 대조 항목 ‘재결서의 정본을 송달받은 날’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `reviewServiceDate` · 검토 대기
- 대조 항목 ‘송달받은 날부터’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-20-1-EARLY` · 검토 대기

## RULE-AL-20-2 · 제20조 제2항 — 처분 또는 재결일부터 1년 요건과 정당한 사유

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL, RULE-AL-20-2-PENDING
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate ≤ 평가일 그리고 ((부정(dispositionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd)) 또는 (미결 판단 제소에 이르기까지 1년을 넘긴 원인으로 주장된 사정이 있었음 (AL-SLOT-20-2-CAUSE-FACTS · highProbability · 부담 plaintiff) 그리고 법률 판단 그 사정이 제20조제2항의 정당한 사유인가 (AL-SLOT-20-2-CAUSE-ASSESSMENT · 근거와 이유 필요))))) 또는 ((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 (administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 (reviewDecisionDate ≤ 평가일 그리고 ((부정(reviewDecisionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd)) 또는 (미결 판단 제소에 이르기까지 1년을 넘긴 원인으로 주장된 사정이 있었음 (AL-SLOT-20-2-CAUSE-FACTS · highProbability · 부담 plaintiff) 그리고 법률 판단 그 사정이 제20조제2항의 정당한 사유인가 (AL-SLOT-20-2-CAUSE-ASSESSMENT · 근거와 이유 필요))))))) 또는 (RULE-AL-20-2-PENDING의 지지 경로로 성립한 판단 (제도적 사실 annulment_review_decision_pending(plaintiff, disposition, annulmentAction)) 그리고 법률 판단 재결 전의 이 제소에도 제2항의 재결일 기산에 따른 기간 보호가 미침 (AL-SLOT-20-2-EARLY · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_review_decision_pending(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-2-PENDING · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 1년 → 초일을 빼고 12개월이 경과하기 전까지 인정하며 토요일·공휴일 연장은 검토한 말일로 받음 (90일 기간의 인지일·송달일과 이 항의 처분일·재결일을 구별함)
- 해석 선택 [openForPlane2] 裁決이 있은 날부터 → 재결 전 제소의 보호 여부는 독립된 법률 판단으로 둠 (재결일이 오지 않은 상태와 이미 1년이 지난 상태를 구별함)
- 해석 선택 [modelingAssumption] 정당한 사유 → 원고 부담의 고도 개연성 슬롯으로 두고 이 항의 1년 요건에만 적용함 (그 사유만으로 제1항의 90일 요건을 면제하지 않음)
- 대조 항목 ‘1년’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0/args/0/args/0/elapsed/months` = `12` · 검토 대기
- 대조 항목 ‘裁決이 있은 날’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `reviewDecisionDate` · 검토 대기
- 대조 항목 ‘裁決이 있은 날’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-20-2-EARLY` · 검토 대기
- 대조 항목 ‘정당한 사유’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/0/args/0` = `AL-SLOT-20-2-CAUSE-FACTS` · 검토 대기
- 대조 항목 ‘정당한 사유’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-20-2-CAUSE-ASSESSMENT` · 검토 대기

## RULE-AL-20-3 · 제20조 제3항 — 취소소송의 90일 기간은 불변기간임

> ③제1항의 규정에 의한 기간은 불변기간으로 한다.

원문 AL-ART-20-3 · SHA-256 778d336c9f3fb4f860a9dd0c06f775d4874ac013b3161b98d737cf10fc6180e4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit))
- 예외 없음
- 도출 제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 해석 선택 [modelingAssumption] 제1항의 규정에 의한 기간 → 불변기간의 성질을 제1항의 90일에만 연결함 (기간 경과 여부나 실제 소송행위 추후보완의 인정 여부를 이 성질로 단정하지 않음)
- 대조 항목 ‘불변기간’ → `/conclusions/0/args/0` = `annulment_ninety_days_peremptory` · 검토 대기

## RULE-AL-20-2-FILED · 제20조 제2항 — 취소소송 제기 당시 두 기간 요건의 충족

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-20-1, RULE-AL-20-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 처분을 대상으로 하는 취소소송 (annulmentSuit) 그리고 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 (RULE-AL-20-1의 지지 경로로 성립한 판단 (제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction)) 그리고 RULE-AL-20-2의 지지 경로로 성립한 판단 (제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction)))))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_in_time(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1 (긍정) · 제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-2 · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 취소소송은 → 같은 처분에 관한 두 기간의 적용 결과를 실제 제소일의 기록에서 함께 확인함 (그 뒤에 기간이 지났다는 사실로 과거 제소의 기간 준수 여부를 바꾸지 않음. 다른 소송요건은 별도임)
- 대조 항목 ‘제기하지 못한다’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘취소소송은’ → `/pre/args/1/args/1/args/1/args/0` = `RULE-AL-20-2` · 검토 대기

## RULE-AL-29-1-CANCEL-2017 · 제29조 제1항 — 취소 확정판결이 미치는 처분 부분

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1-2017 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 adminFinalDate · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminJudgmentDate 당일 또는 그 이전 그리고 (adminJudgmentDate이(가) adminFinalDate 당일 또는 그 이전 그리고 (adminFinalDate ≤ 평가일 그리고 (이 처분을 취소하는 종국판결임 (adminAnnuls) 그리고 (그 판결의 확정과 효력 유지를 확인함 (adminFinal) 그리고 평가하는 처분의 이 부분이 취소 주문에 포함됨 (adminPartCovered)))))))
- 예외 없음
- 도출 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 해석 선택 [modelingAssumption] 취소하는 확정판결 → 확정일과 그 날의 취소 범위에 대해 독립적으로 확인한 재판 기록을 요구함 (확정일로 판본을 선택함. 제소·기간 준수나 본안의 타당성으로 확정 여부를 추론하지 않음)
- 해석 선택 [modelingAssumption] 처분등 → 한 번에 처분 하나의 분리된 부분 하나를 평가함 (취소 범위 밖으로 효력을 전파하지 않으며 취소의 소급 범위는 판단하지 않음)
- 대조 항목 ‘확정판결’ → `/anchor` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘처분등’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `adminPartCovered` · 검토 대기

## RULE-AL-29-1-CANCEL · 제29조 제1항 — 취소 확정판결이 미치는 처분 부분

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 adminFinalDate · 2026-05-12부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminJudgmentDate 당일 또는 그 이전 그리고 (adminJudgmentDate이(가) adminFinalDate 당일 또는 그 이전 그리고 (adminFinalDate ≤ 평가일 그리고 (이 처분을 취소하는 종국판결임 (adminAnnuls) 그리고 (그 판결의 확정과 효력 유지를 확인함 (adminFinal) 그리고 평가하는 처분의 이 부분이 취소 주문에 포함됨 (adminPartCovered)))))))
- 예외 없음
- 도출 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 해석 선택 [modelingAssumption] 취소하는 확정판결 → 확정일과 그 날의 취소 범위에 대해 독립적으로 확인한 재판 기록을 요구함 (확정일로 판본을 선택함. 제소·기간 준수나 본안의 타당성으로 확정 여부를 추론하지 않음)
- 해석 선택 [modelingAssumption] 처분등 → 한 번에 처분 하나의 분리된 부분 하나를 평가함 (취소 범위 밖으로 효력을 전파하지 않으며 취소의 소급 범위는 판단하지 않음)
- 대조 항목 ‘확정판결’ → `/anchor` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘취소하는’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `adminAnnuls` · 검토 대기
- 대조 항목 ‘확정판결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0` = `adminFinal` · 검토 대기
- 대조 항목 ‘처분등’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `adminPartCovered` · 검토 대기

## RULE-AL-29-1-2017 · 제29조 제1항 — 취소 확정판결의 제3자에 대한 효력

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1-2017 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) [instrument] 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 대조 항목 ‘확정판결’ → `/pre/args/0/args/1/args/0/args/0` = `administrative_court_cancelled_part` · 검토 대기
- 대조 항목 ‘제3자’ → `/pre/args/1/args/0` = `adminThirdParty` · 검토 대기

## RULE-AL-29-1-DIRECT-2017 · 제29조 제1항 — 취소 확정판결 자체의 제3자 효력 확인

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1-2017 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 RULE-AL-29-1-2017의 지지 경로로 성립한 판단 (제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-2017 · 외부 전제 불허
- 공통 원문 사유 제2항에 따른 결정의 효력을 제외하고 해당 판본의 제1항 직접 적용만 식별함
- 해석 선택 [modelingAssumption] 확정판결 → 제1항의 해당 판본에서 취소 확정판결로 인한 직접 효력을 확인함 (준용에 의한 결정의 제3자 효력을 취소판결에 대한 재심의 근거로 삼지 않음)
- 대조 항목 ‘확정판결’ → `/pre/args/0` = `RULE-AL-29-1-2017` · 검토 대기

## RULE-AL-29-1-DIRECT · 제29조 제1항 — 취소 확정판결 자체의 제3자 효력 확인

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 RULE-AL-29-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1 · 외부 전제 불허
- 공통 원문 사유 제2항에 따른 결정의 효력을 제외하고 해당 판본의 제1항 직접 적용만 식별함
- 해석 선택 [modelingAssumption] 확정판결 → 제1항의 해당 판본에서 취소 확정판결로 인한 직접 효력을 확인함 (준용에 의한 결정의 제3자 효력을 취소판결에 대한 재심의 근거로 삼지 않음)
- 대조 항목 ‘확정판결’ → `/pre/args/0` = `RULE-AL-29-1` · 검토 대기

## RULE-AL-29-1 · 제29조 제1항 — 취소 확정판결의 제3자에 대한 효력

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) [instrument] 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 대조 항목 ‘확정판결’ → `/pre/args/0/args/1/args/0/args/0` = `administrative_court_cancelled_part` · 검토 대기
- 대조 항목 ‘제3자’ → `/pre/args/1/args/0` = `adminThirdParty` · 검토 대기

## RULE-AL-23-2 · 제23조 제2항 — 해당 처분 부분에 관한 집행정지결정의 효력 확인

> ②취소소송이 제기된 경우에 처분등이나 그 집행 또는 절차의 속행으로 인하여 생길 회복하기 어려운 손해를 예방하기 위하여 긴급한 필요가 있다고 인정할 때에는 본안이 계속되고 있는 법원은 당사자의 신청 또는 직권에 의하여 처분등의 효력이나 그 집행 또는 절차의 속행의 전부 또는 일부의 정지(이하 “執行停止”라 한다)를 결정할 수 있다. 다만, 처분의 효력정지는 처분등의 집행 또는 절차의 속행을 정지함으로써 목적을 달성할 수 있는 경우에는 허용되지 아니한다.

원문 AL-ART-23-2 · SHA-256 e56cf9ea77f7fa95358b2418282501438e93e6ad740be1cd60a1b3a8fffd3479

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-24-1
- 적용 기준 adminStayDate · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminStayDate 당일 또는 그 이전 그리고 (adminStayDate ≤ 평가일 그리고 (제23조 집행정지결정이 해당 처분 부분에 관하여 효력을 가짐 (adminStay) 그리고 주 분기 선택 조건 [관찰(adminLiftDate, adminLift) 중 하나라도 기록에 있음]에 해당하면 [부정(RULE-AL-24-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct)))], 그 밖에는 [1(scalar) = 1(scalar)]))))
- 예외 없음
- 도출 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-24-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 전부 또는 일부의 정지 → 처분의 효력·집행·절차 속행 중 지정된 대상과 범위에 관해 실제 효력이 있는 결정만 확인함 (주문과 효력은 독립 자료임. 발령 요건 충족이나 다른 부분의 정지, 원처분의 취소를 추론하지 않음)
- 해석 선택 [modelingAssumption] 정지 → 같은 부분의 정지 취소 기록이 있으면 효력과 선후를 추가 확인함 (정지와 취소가 같은 날인 경우 별도의 순서 자료를 요구함)
- 대조 항목 ‘정지’ → `/anchor` = `adminStayDate` · 검토 대기
- 대조 항목 ‘전부 또는 일부의 정지’ → `/pre/args/1/args/1/args/1/args/0/args/0` = `adminStay` · 검토 대기
- 대조 항목 ‘정지’ → `/pre/args/1/args/1/args/1/args/1/args/0/1` = `adminLift` · 검토 대기

## RULE-AL-24-1 · 제24조 제1항 — 해당 처분 부분에 관한 집행정지 취소결정의 효력 확인

> ①집행정지의 결정이 확정된 후 집행정지가 공공복리에 중대한 영향을 미치거나 그 정지사유가 없어진 때에는 당사자의 신청 또는 직권에 의하여 결정으로써 집행정지의 결정을 취소할 수 있다.

원문 AL-ART-24-1 · SHA-256 1c2690daee6895a4bc5ef10caef4386e24a34bb5598a5d0ff17c8ecf9f2373b2

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 adminLiftDate · 2017-07-26부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(adminStayDate) 중 하나라도 기록에 있음]에 해당하면 [(adminStayDate + 1일 ≤ adminLiftDate 또는 (adminStayDate이(가) adminLiftDate 당일 또는 그 이전 그리고 (adminLiftDate이(가) adminStayDate 당일 또는 그 이전 그리고 같은 날 이 집행정지결정 뒤에 정지 취소결정이 있었음 (adminLiftLaterSameDay))))], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminLiftDate 당일 또는 그 이전 그리고 (adminLiftDate ≤ 평가일 그리고 제24조 집행정지 취소결정이 해당 처분 부분에 관하여 효력을 가짐 (adminLift)))))
- 예외 없음
- 도출 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 해석 선택 [modelingAssumption] 집행정지의 결정을 취소 → 해당 정지결정을 취소하는 실제 결정의 효력을 확인함 (공공복리나 사유 소멸만으로 취소결정을 추정하지 않음. 정지결정의 확정과 취소 요건 심사는 범위 밖임)
- 대조 항목 ‘집행정지의 결정을 취소’ → `/anchor` = `adminLiftDate` · 검토 대기
- 대조 항목 ‘결정으로써’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `adminLift` · 검토 대기

## RULE-AL-29-2-STAY-2017 · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-23-2
- 준용 대상 RULE-AL-29-1-2017 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-STAY-2017-APPLIED
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 RULE-AL-23-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_order(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-2 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘집행정지의 결정’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-29-1-2017` · 검토 대기

## RULE-AL-29-2-LIFT-2017 · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-24-1
- 준용 대상 RULE-AL-29-1-2017 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-LIFT-2017-APPLIED
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 RULE-AL-24-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-24-1 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘취소결정’ → `/pre/args/0` = `RULE-AL-24-1` · 검토 대기

## RULE-AL-29-2-STAY · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-23-2
- 준용 대상 RULE-AL-29-1 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-STAY-APPLIED
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 RULE-AL-23-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_order(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-2 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘집행정지의 결정’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-29-1` · 검토 대기

## RULE-AL-29-2-LIFT · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-24-1
- 준용 대상 RULE-AL-29-1 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-LIFT-APPLIED
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 RULE-AL-24-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-24-1 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘취소결정’ → `/pre/args/0` = `RULE-AL-24-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-29-1` · 검토 대기

## RULE-AL-30-1 · 제30조 제1항 — 해당 취소 사건에 관하여 기속되는 행정청

> ①처분등을 취소하는 확정판결은 그 사건에 관하여 당사자인 행정청과 그 밖의 관계행정청을 기속한다.

원문 AL-ART-30-1 · SHA-256 e04d8ca4135d7c0bb0ee895fcf3dfc7c6118d1ccc5c446063ac2fc4d13d60b8d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) [instrument] 그리고 (평가하는 행정청이 이 취소소송의 당사자임 (adminAgencyIsParty) 또는 법률 판단 이 사건에 관하여 기속되는 다른 관계행정청임 (AL-SLOT-30-RELATED · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 대상 행정청과 후속 처분의 일부 사유에 대한 저촉 판단을 분리함
- 해석 선택 [openForPlane2] 그 밖의 관계행정청 → 이 사건과 행정청의 관계를 별도 심사함 (제3자에게 미치는 처분 취소의 효과만으로 그 사람에게 행정청의 의무를 지우지 않음)
- 대조 항목 ‘당사자인 행정청’ → `/pre/args/1/args/0/args/0` = `adminAgencyIsParty` · 검토 대기
- 대조 항목 ‘관계행정청’ → `/pre/args/1/args/1/args/0` = `AL-SLOT-30-RELATED` · 검토 대기
- 대조 항목 ‘확정판결’ → `/pre/args/0/args/1/args/0/args/0` = `administrative_court_cancelled_part` · 검토 대기

## RULE-AL-23-6 · 제23조 제6항 — 집행정지결정에 대한 행정청 기속 규정의 준용

> ⑥제30조제1항의 규정은 제2항의 규정에 의한 집행정지의 결정에 이를 준용한다.

원문 AL-ART-23-6 · SHA-256 1f0a1918dd6332100c87c7d84043d6a04849b48c7fe8284577c55c058429f1df

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-23-2, RULE-AL-30-1
- 준용 대상 RULE-AL-30-1 · 대체할 요건 instrument · 전개 규칙 RULE-AL-23-6-APPLIED
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 RULE-AL-23-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_invokes_agency_binding(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 제30조제1항 → 취소 확정판결 요건만 집행정지결정으로 교체하고 기속 대상은 그대로 확인함 (제3자 효력이나 확정판결을 요구하지 않음. 재처분의무와 취소판결에만 관한 저촉 판단은 준용하지 않음)
- 대조 항목 ‘제2항’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기
- 대조 항목 ‘제30조제1항’ → `/mutatis/targetRuleId` = `RULE-AL-30-1` · 검토 대기
- 대조 항목 ‘집행정지의 결정’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기

## RULE-AL-30-1-AT-ACT · 제30조 제1항 — 후속 처분 당시 취소판결로 기속되는 행정청

> ①처분등을 취소하는 확정판결은 그 사건에 관하여 당사자인 행정청과 그 밖의 관계행정청을 기속한다.

원문 AL-ART-30-1 · SHA-256 e04d8ca4135d7c0bb0ee895fcf3dfc7c6118d1ccc5c446063ac2fc4d13d60b8d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-1
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-30-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency)) 그리고 (adminFinalDate이(가) adminLaterActDate 당일 또는 그 이전 그리고 평가하는 행정청이 확정 후 이 사건에 관한 후속 처분을 함 (adminLaterAct)))
- 예외 없음
- 지위 개시 당시 요건 adminLaterActDate
- 도출 제도적 사실 administrative_agency_bound_at_later_act(disposition, part, judicialAct, boundAgency, laterDisposition)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency) · 도출 후보 RULE-AL-30-1 · 외부 전제 불허
- 공통 원문 사유 대상 행정청과 후속 처분의 일부 사유에 대한 저촉 판단을 분리함
- 해석 선택 [modelingAssumption] 그 사건에 관하여 → 저촉 여부를 판단할 때 후속 처분 당시의 기속 대상을 확인함 (확정일과 같으면 확정 후에 한 처분이라는 별도 확인이 필요함. 후일 생긴 관계는 소급하지 않음)
- 대조 항목 ‘그 사건에 관하여’ → `/establishedAt` = `adminLaterActDate` · 검토 대기
- 대조 항목 ‘기속한다’ → `/pre/args/0/args/0` = `RULE-AL-30-1` · 검토 대기

## RULE-AL-30-1-CONFLICT · 제30조 제1항 — 후속 처분의 해당 사유와 취소판결의 기속력 저촉

> ①처분등을 취소하는 확정판결은 그 사건에 관하여 당사자인 행정청과 그 밖의 관계행정청을 기속한다.

원문 AL-ART-30-1 · SHA-256 e04d8ca4135d7c0bb0ee895fcf3dfc7c6118d1ccc5c446063ac2fc4d13d60b8d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-1-AT-ACT, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (RULE-AL-30-1-AT-ACT의 지지 경로로 성립한 판단 (제도적 사실 administrative_agency_bound_at_later_act(disposition, part, judicialAct, boundAgency, laterDisposition)) 그리고 ((미결 판단 취소된 부분과 후속 처분의 해당 부분에서 공통으로 문제 된 행위·기간 등의 사실이 있음 (AL-SLOT-30-OVERLAP-FACTS · highProbability · 부담 applicant) 그리고 법률 판단 이 부분의 처분 사유와 기간은 앞서 취소된 부분의 기초 사실과 중복되는가 (AL-SLOT-30-OVERLAP-ASSESSMENT · 근거와 이유 필요)) 그리고 법률 판단 이 부분의 후속 처분이 주문과 그 전제가 된 위법사유에 관한 판단에 저촉됨 (AL-SLOT-30-CONFLICT · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 administrative_repeat_conflict(disposition, part, judicialAct, boundAgency, laterDisposition)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_agency_bound_at_later_act(disposition, part, judicialAct, boundAgency, laterDisposition) · 도출 후보 RULE-AL-30-1-AT-ACT · 외부 전제 불허
- 공통 원문 사유 대상 행정청과 후속 처분의 일부 사유에 대한 저촉 판단을 분리함
- 해석 선택 [openForPlane2] 그 사건에 관하여 → 후속 처분의 사유와 기간을 분리하고 사실관계 중복과 판결 취지 저촉을 함께 심사함 (같은 대상에 대한 새 처분이라는 이유만으로 모든 사유를 배제하거나 새 소송의 허부를 단정하지 않음)
- 대조 항목 ‘그 사건에 관하여’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-30-OVERLAP-FACTS` · 검토 대기
- 대조 항목 ‘그 사건에 관하여’ → `/pre/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-30-OVERLAP-ASSESSMENT` · 검토 대기
- 대조 항목 ‘기속한다’ → `/pre/args/1/args/1/args/1/args/0` = `AL-SLOT-30-CONFLICT` · 검토 대기

## RULE-AL-30-2 · 제30조 제2항 — 신청에 대한 거부처분 취소의 재처분 근거

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임 (adminPriorApplication) 그리고 이전 신청에 대한 거부처분임 (adminRefusal) [cause]))
- 예외 없음
- 지위 개시 당시 요건 adminFinalDate
- 도출 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [modelingAssumption] 판결에 의하여 취소되는 처분 → 확정일에 해당 부분의 신청과 취소 사유를 함께 확인함 (확정일 뒤에 비로소 충족한 사정을 이전의 의무 발생 근거로 사용하지 않음)
- 대조 항목 ‘판결에 의하여 취소되는 처분’ → `/establishedAt` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘신청을 거부’ → `/pre/args/1/args/1/args/1/args/0` = `adminRefusal` · 검토 대기
- 대조 항목 ‘이전의 신청’ → `/pre/args/1/args/0/args/0` = `adminPriorApplication` · 검토 대기

## RULE-AL-30-3 · 제30조 제3항 — 신청에 따른 처분이 절차 위법으로 취소된 경우의 준용

> ③제2항의 규정은 신청에 따른 처분이 절차의 위법을 이유로 취소되는 경우에 준용한다.

원문 AL-ART-30-3 · SHA-256 a7a71ceb64308e7d1a0e307a542e181804545f1314ce91530448b8218615be67

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-2, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 준용 대상 RULE-AL-30-2 · 대체할 요건 cause · 전개 규칙 RULE-AL-30-3-APPLIED
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임 (adminPriorApplication) 그리고 이 부분의 취소 이유가 절차의 위법임 (adminProceduralGround)))
- 예외 없음
- 지위 개시 당시 요건 adminFinalDate
- 도출 제도적 사실 administrative_procedural_cancellation(disposition, part, judicialAct, agency, priorApplication, applicant)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 해석 선택 [modelingAssumption] 신청에 따른 처분 → 신청과 취소의 연결을 유지하고 거부처분 요건을 절차 위법 사유로 바꿈 (직권 처분의 취소까지 신청에 대한 재처분의무를 확장하지 않음)
- 대조 항목 ‘절차의 위법’ → `/pre/args/1/args/1/args/0` = `adminProceduralGround` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-30-2` · 검토 대기

## RULE-AL-30-2-DUTY · 제30조 제2항 — 처분청의 이전 신청에 대한 재처분의무

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-2, RULE-AL-30-3-APPLIED, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (RULE-AL-30-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant)) 또는 RULE-AL-30-3-APPLIED의 지지 경로로 성립한 판단 (제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant))))
- 예외 없음
- 추적 의무 지위 의무 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] · 대상 priorApplication · 관할 KR
- 발생 기준 adminFinalDate + 0일 · 판본 종료 후 존속 여부 미정 (unresolved) · 위반 확인 경과일 미지정
- 이행 경로 RULE-AL-30-2-PERFORM · 제도적 사실 administrative_reconsideration_performed(disposition, part, judicialAct, agency, priorApplication, applicant)
- 도출 제도적 사실 administrative_reconsideration_duty(disposition, part, judicialAct, agency, priorApplication, applicant)
- 도출 지위 의무 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 대조용 표준 지위 · 지위 청구권 · applicant → agency · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 대조용 대립 지위 · 지위 자유 · agency → applicant · 부작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant) · 도출 후보 RULE-AL-30-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant) · 도출 후보 RULE-AL-30-3-APPLIED · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [modelingAssumption] 다시 이전의 신청에 대한 처분 → 해당 신청과 처분청에 관해 확정일에 발생하는 단일 의무로 기록함 (거부와 절차 위법이 겹쳐도 같은 재처분을 두 번 요구하지 않음. 인용 여부와 이행 기한은 확정하지 않음)
- 대조 항목 ‘거부’ → `/pre/args/1/args/0/args/0` = `RULE-AL-30-2` · 검토 대기
- 대조 항목 ‘다시 이전의 신청’ → `/conclusions/0/args/0` = `administrative_reconsideration_duty` · 검토 대기

## RULE-AL-30-2-AUTHORITY · 제30조 제2항 — 재처분 사안에서 해당 처분청의 권한 확인

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-AL-30-2-DUTY, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-30-2-DUTY의 지지 경로로 성립한 판단 (지위 의무 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]) 그리고 (법률 판단 이전 신청을 다시 처리할 권한이 해당 처분청에 있음 (AL-SLOT-30-COMPETENCE · 근거와 이유 필요) 그리고 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)))
- 예외 없음
- 도출 지위 권능 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 대조용 대립 지위 · 지위 면책 · applicant → agency · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 청구권 · applicant → agency · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] · 도출 후보 RULE-AL-30-2-DUTY · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [openForPlane2] 그 처분을 행한 행정청 → 확정일에 발생한 해당 의무와 심사 시점의 권한을 각각 확인함 (당시 발생하지 않은 의무는 이행 근거가 될 수 없음. 재처분 시점의 권한은 별도임)
- 대조 항목 ‘처분을 하여야 한다’ → `/pre/args/0/args/0` = `RULE-AL-30-2-DUTY` · 검토 대기
- 대조 항목 ‘그 처분을 행한 행정청’ → `/pre/args/1/args/0/args/0` = `AL-SLOT-30-COMPETENCE` · 검토 대기
- 대조 항목 ‘처분을 하여야 한다’ → `/conclusions/0/args/0/action` = `decide_prior_application` · 검토 대기

## RULE-AL-30-2-PERFORM · 제30조 제2항 — 판결 취지에 따른 이전 신청의 실제 재처분

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-AL-30-2-AUTHORITY
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-30-2-AUTHORITY의 지지 경로로 성립한 판단 (지위 권능 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]) 그리고 (adminFinalDate이(가) adminReconsideredDate 당일 또는 그 이전 그리고 (해당 처분청이 확정 후 동일한 신청에 대해 재처분함 (adminSameApplication) 그리고 법률 판단 이 재처분이 판결 취지에 부합함 (AL-SLOT-30-COMPLIANCE · 근거와 이유 필요))))
- 예외 주 분기 선택 조건 [관찰(adminReconsideredDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준일까지 이 신청에 대한 재처분이 없음 (adminNoReconsideration)]
- 행사 당시 권능과 요건 adminReconsideredDate
- 도출 제도적 사실 administrative_reconsideration_performed(disposition, part, judicialAct, agency, priorApplication, applicant)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] · 도출 후보 RULE-AL-30-2-AUTHORITY · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [openForPlane2] 판결의 취지에 따라 → 동일 신청의 재처분인지와 그 내용이 판결 취지에 맞는지 별도로 심사함 (다른 신청의 처리나 취소된 처분의 단순 반복으로 이 의무를 이행한 것으로 보지 않음)
- 대조 항목 ‘판결의 취지에 따라’ → `/pre/args/1/args/1/args/1/args/0` = `AL-SLOT-30-COMPLIANCE` · 검토 대기
- 대조 항목 ‘이전의 신청’ → `/pre/args/1/args/1/args/0/args/0` = `adminSameApplication` · 검토 대기

## RULE-AL-5-RETRIAL · 제5조 — 국외에서의 제3자 재심청구에 대한 특례 적용

> 이 법에 의한 기간의 계산에 있어서 국외에서의 소송행위추완에 있어서는 그 기간을 14일에서 30일로, 제3자에 의한 재심청구에 있어서는 그 기간을 30일에서 60일로, 소의 제기에 있어서는 그 기간을 60일에서 90일로 한다.

원문 AL-ART-5 · SHA-256 4f0b474eec555c2d5c192a9ee8bc8aa5e7f0cc2823db5b92360bf6ad0e60eea4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) 그리고 법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요))
- 예외 없음
- 도출 제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 공통 원문 사유 국외 재심청구의 해당 여부와 60일 충족, 별도 소송행위추완의 30일 적용을 구분함
- 해석 선택 [openForPlane2] 국외에서의 → 청구 주체와 해당 재심청구에 관한 별도 판단을 요구함 (단순 체류·주소·국적이나 다른 당사자의 사정으로 추론하지 않음)
- 대조 항목 ‘국외에서의’ → `/pre/args/1/args/0` = `AL-SLOT-5-RETRIAL` · 검토 대기
- 대조 항목 ‘제3자에 의한 재심청구’ → `/conclusions/0/args/0` = `administrative_third_party_retrial_abroad` · 검토 대기

## RULE-AL-5-PERIOD · 제5조 — 국외 제3자 재심청구의 인지 후 60일

> 이 법에 의한 기간의 계산에 있어서 국외에서의 소송행위추완에 있어서는 그 기간을 14일에서 30일로, 제3자에 의한 재심청구에 있어서는 그 기간을 30일에서 60일로, 소의 제기에 있어서는 그 기간을 60일에서 90일로 한다.

원문 AL-ART-5 · SHA-256 4f0b474eec555c2d5c192a9ee8bc8aa5e7f0cc2823db5b92360bf6ad0e60eea4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-5-RETRIAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-5-RETRIAL의 지지 경로로 성립한 판단 (제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty)) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 (부정(adminFinalKnownDate + 61일 ≤ 평가일) 또는 (60일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialForeignExtended) 그리고 평가일 ≤ adminRetrialForeignEnd)))))
- 예외 없음
- 도출 제도적 사실 administrative_retrial_within_sixty_days_abroad(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-5-RETRIAL · 외부 전제 불허
- 공통 원문 사유 국외 재심청구의 해당 여부와 60일 충족, 별도 소송행위추완의 30일 적용을 구분함
- 해석 선택 [modelingAssumption] 30일에서 60일로 → 제31조의 확정판결 인지일을 제외하고 60일째까지로 변경함 (확정 후 1년은 유지함. 제20조의 90일과 제18조의 재결 대기 기간은 60일의 제소기간에 해당하지 않음)
- 대조 항목 ‘제3자에 의한 재심청구’ → `/pre/args/0/args/0` = `RULE-AL-5-RETRIAL` · 검토 대기
- 대조 항목 ‘30일에서 60일로’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `61` · 검토 대기

## RULE-AL-31-1 · 제31조 제1항 — 소송에 참가하지 못한 제3자의 재심사유

> ①처분등을 취소하는 판결에 의하여 권리 또는 이익의 침해를 받은 제3자는 자기에게 책임없는 사유로 소송에 참가하지 못함으로써 판결의 결과에 영향을 미칠 공격 또는 방어방법을 제출하지 못한 때에는 이를 이유로 확정된 종국판결에 대하여 재심의 청구를 할 수 있다.

원문 AL-ART-31-1 · SHA-256 7b3c0fabaccb426e8410a0bddecc9e383a03e9f31ff852be30b7ee9d6dddf71a

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) 그리고 ((미결 판단 취소판결의 해당 부분으로 제삼자의 지위나 이익에 주장된 변화가 발생함 (AL-SLOT-31-INJURY-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 그 변화가 이 제삼자의 권리 또는 이익의 침해에 해당하는가 (AL-SLOT-31-INJURY-ASSESSMENT · 근거와 이유 필요)) 그리고 (이 소송에 참가할 수 없었음 (adminCouldNotParticipate) 그리고 ((미결 판단 이 제삼자가 참가하지 못한 원인으로 주장된 사정이 있었음 (AL-SLOT-31-EXCUSE-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 그 사정은 이 제삼자에게 책임 없는 사유인가 (AL-SLOT-31-EXCUSE-ASSESSMENT · 근거와 이유 필요)) 그리고 (참가하지 못해 해당 공격 또는 방어방법을 제출하지 못함 (adminMissedSubmission) 그리고 (미결 판단 이 제삼자가 제시하려는 구체적인 공격 또는 방어방법의 내용에 관한 사실이 있음 (AL-SLOT-31-MATERIAL-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 그 방법이 판결 결과에 영향을 미칠 수 있는가 (AL-SLOT-31-MATERIAL-ASSESSMENT · 근거와 이유 필요)))))))
- 예외 없음
- 도출 제도적 사실 administrative_third_party_retrial_ground(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 공통 원문 사유 취소판결로 침해받은 제3자의 재심사유와 기간 내 청구 가능성을 구별함
- 해석 선택 [openForPlane2] 판결의 결과에 영향을 미칠 → 권리·이익 침해, 참가 불능의 귀책, 누락된 방법의 영향 가능성을 각각 확인함 (제3자라는 사정이나 집행정지결정의 효력만으로 재심사유를 인정하지 않음)
- 대조 항목 ‘처분등을 취소하는 판결’ → `/pre/args/0/args/0/args/0` = `administrative_cancellation_reaches_third_party` · 검토 대기
- 대조 항목 ‘권리 또는 이익의 침해’ → `/pre/args/1/args/0/args/0/args/0` = `AL-SLOT-31-INJURY-FACTS` · 검토 대기
- 대조 항목 ‘권리 또는 이익의 침해’ → `/pre/args/1/args/0/args/1/args/0` = `AL-SLOT-31-INJURY-ASSESSMENT` · 검토 대기
- 대조 항목 ‘책임없는 사유’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-31-EXCUSE-FACTS` · 검토 대기
- 대조 항목 ‘책임없는 사유’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-31-EXCUSE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘참가하지 못함’ → `/pre/args/1/args/1/args/0/args/0` = `adminCouldNotParticipate` · 검토 대기
- 대조 항목 ‘영향을 미칠’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0` = `AL-SLOT-31-MATERIAL-FACTS` · 검토 대기
- 대조 항목 ‘영향을 미칠’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-31-MATERIAL-ASSESSMENT` · 검토 대기
- 대조 항목 ‘제출하지 못한’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `adminMissedSubmission` · 검토 대기

## RULE-AL-31-2 · 제31조 제2항 — 제3자 재심의 인지 후 30일 또는 국외 60일과 확정 후 1년

> ②제1항의 규정에 의한 청구는 확정판결이 있음을 안 날로부터 30일 이내, 판결이 확정된 날로부터 1년 이내에 제기하여야 한다.

원문 AL-ART-31-2 · SHA-256 47da4240db450f24f87666dfb38318159e2f2662bdde93eb89b1dddbe3d85626

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017, RULE-AL-5-RETRIAL, RULE-AL-5-PERIOD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 ((부정(adminFinalKnownDate + 31일 ≤ 평가일) 또는 (((부정(RULE-AL-5-RETRIAL의 지지 경로로 성립한 판단 (제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty))) 또는 부정(adminFinalKnownDate + 61일 ≤ 평가일)) 그리고 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialShortExtended) 그리고 평가일 ≤ adminRetrialShortEnd)) 또는 RULE-AL-5-PERIOD의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_within_sixty_days_abroad(disposition, part, judicialAct, thirdParty)))) 그리고 (부정(adminFinalDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialLongExtended) 그리고 평가일 ≤ adminRetrialLongEnd))))))
- 예외 없음
- 도출 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/0/args/0/args/0/args/0 (부정) · 제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-5-RETRIAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 administrative_retrial_within_sixty_days_abroad(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-5-PERIOD · 외부 전제 불허
- 공통 원문 사유 제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함
- 해석 선택 [modelingAssumption] 안 날로부터 30일 이내 → 확정판결을 안 날을 제외하여 30일째까지 인정함 (국외 특례의 60일 안에도 통상 기간을 충족하면 공통으로 인정함. 각 말일의 연장 자료는 분리함)
- 해석 선택 [modelingAssumption] 확정된 날로부터 1년 이내 → 확정일의 초일을 제외하고 12개월 경과 전까지로 한정함 (해당 단기 기간과 함께 충족해야 하며 말일 연장 여부가 미상인 채 기간이 지나면 미정으로 남김)
- 대조 항목 ‘안 날’ → `/pre/args/1/args/0/args/0/onOrBefore/later` = `adminFinalKnownDate` · 검토 대기
- 대조 항목 ‘30일’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0/args/0/dayLE/days` = `31` · 검토 대기
- 대조 항목 ‘확정된 날’ → `/pre/args/1/args/0/args/0/onOrBefore/earlier` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘1년’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0/args/0/elapsed/months` = `12` · 검토 대기

## RULE-AL-31-3 · 제31조 제3항 — 제3자 재심 두 기간의 불변기간 성질

> ③제2항의 규정에 의한 기간은 불변기간으로 한다.

원문 AL-ART-31-3 · SHA-256 9be2d3031612ccfd4dabc87b2b975a40df30577963956ad5a062c8cc2c998495

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-2, RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 예외 없음
- 도출 제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 해석 선택 [modelingAssumption] 불변기간 → 두 기간 모두의 성질을 표시함 (기간 준수나 소송행위 추후보완의 성립과 구별함)
- 대조 항목 ‘불변기간’ → `/conclusions/0/args/0` = `administrative_retrial_periods_peremptory` · 검토 대기

## RULE-AL-31-1-POWER · 제31조 제1항 — 해당 확정판결에 대한 제3자의 기간 내 재심청구 가능

> ①처분등을 취소하는 판결에 의하여 권리 또는 이익의 침해를 받은 제3자는 자기에게 책임없는 사유로 소송에 참가하지 못함으로써 판결의 결과에 영향을 미칠 공격 또는 방어방법을 제출하지 못한 때에는 이를 이유로 확정된 종국판결에 대하여 재심의 청구를 할 수 있다.

원문 AL-ART-31-1 · SHA-256 7b3c0fabaccb426e8410a0bddecc9e383a03e9f31ff852be30b7ee9d6dddf71a

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-1, RULE-AL-31-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-31-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_third_party_retrial_ground(disposition, part, judicialAct, thirdParty)) 그리고 RULE-AL-31-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty)))
- 예외 없음
- 도출 제도적 사실 administrative_retrial_available(disposition, part, judicialAct, thirdParty)
- 도출 지위 권능 · thirdParty → court · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct]
- 대조용 대립 지위 · 지위 면책 · court → thirdParty · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct]
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_third_party_retrial_ground(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2 · 외부 전제 불허
- 공통 원문 사유 취소판결로 침해받은 제3자의 재심사유와 기간 내 청구 가능성을 구별함
- 해석 선택 [modelingAssumption] 재심의 청구를 할 수 있다 → 이 조의 사유와 두 기간을 충족한 때의 청구 가능성을 표시함 (다른 소송요건이나 재심의 인용 여부를 판단하지 않음)
- 대조 항목 ‘재심의 청구’ → `/pre/args/0/args/0` = `RULE-AL-31-1` · 검토 대기
- 대조 항목 ‘청구를 할 수 있다’ → `/conclusions/0/args/0` = `administrative_retrial_available` · 검토 대기

## RULE-AL-31-2-FILED · 제31조 제2항 — 제3자의 재심청구 당시 재심사유와 두 기간 확인

> ②제1항의 규정에 의한 청구는 확정판결이 있음을 안 날로부터 30일 이내, 판결이 확정된 날로부터 1년 이내에 제기하여야 한다.

원문 AL-ART-31-2 · SHA-256 47da4240db450f24f87666dfb38318159e2f2662bdde93eb89b1dddbe3d85626

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-1-POWER
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-31-1-POWER의 지지 경로로 성립한 판단 (지위 권능 · thirdParty → court · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct]) 그리고 이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled))
- 예외 없음
- 행사 당시 권능과 요건 adminRetrialDate
- 도출 제도적 사실 administrative_retrial_filed(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · thirdParty → court · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct] · 도출 후보 RULE-AL-31-1-POWER · 외부 전제 불허
- 공통 원문 사유 제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함
- 해석 선택 [modelingAssumption] 제기하여야 한다 → 실제 청구일에 두 기간과 사유를 함께 확인함 (청구일에 적용되는 제29조제1항의 직접 효력을 사용함. 청구 자체로 취소판결의 효력을 제거하거나 처분을 되살리지 않음)
- 대조 항목 ‘제기하여야 한다’ → `/pre/args/1/args/0` = `adminRetrialFiled` · 검토 대기
- 대조 항목 ‘제1항의 규정에 의한 청구’ → `/pre/args/0/args/0` = `RULE-AL-31-1-POWER` · 검토 대기

## RULE-AL-31-2-FILED-LATE · 제31조 제2항 — 제3자 재심의 실제 청구일에 이미 지난 불변기간

> ②제1항의 규정에 의한 청구는 확정판결이 있음을 안 날로부터 30일 이내, 판결이 확정된 날로부터 1년 이내에 제기하여야 한다.

원문 AL-ART-31-2 · SHA-256 47da4240db450f24f87666dfb38318159e2f2662bdde93eb89b1dddbe3d85626

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-3, RULE-AL-31-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled) 그리고 (RULE-AL-31-3의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty)) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 (부정(RULE-AL-31-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty))) 그리고 부정(((부정(adminFinalKnownDate + 31일 ≤ 평가일) 또는 (((부정(법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요)) 또는 부정(adminFinalKnownDate + 61일 ≤ 평가일)) 그리고 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialShortExtended) 그리고 평가일 ≤ adminRetrialShortEnd)) 또는 (법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요) 그리고 (부정(adminFinalKnownDate + 61일 ≤ 평가일) 또는 (60일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialForeignExtended) 그리고 평가일 ≤ adminRetrialForeignEnd))))) 그리고 (부정(adminFinalDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialLongExtended) 그리고 평가일 ≤ adminRetrialLongEnd)))))))))
- 예외 없음
- 지위 개시 당시 요건 adminRetrialDate
- 도출 제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2 · 외부 전제 불허
- 공통 원문 사유 제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함
- 해석 선택 [modelingAssumption] 제기하여야 한다 → 확정과 인지의 순서를 확인한 뒤 실제 재심청구일에 제2항 중 한 기간이라도 지났는지 확인함 (기간 준수의 증명 실패만으로 도과를 인정하지 않으며 날짜와 연장 사유를 도과의 관점에서 다시 확인함)
- 대조 항목 ‘제기하여야 한다’ → `/establishedAt` = `adminRetrialDate` · 검토 대기
- 대조 항목 ‘제1항의 규정에 의한 청구’ → `/pre/args/0/args/0` = `adminRetrialFiled` · 검토 대기

## RULE-AL-5-CURE · 제5조 — 국외에서의 소송행위추완에 대한 30일 적용

> 이 법에 의한 기간의 계산에 있어서 국외에서의 소송행위추완에 있어서는 그 기간을 14일에서 30일로, 제3자에 의한 재심청구에 있어서는 그 기간을 30일에서 60일로, 소의 제기에 있어서는 그 기간을 60일에서 90일로 한다.

원문 AL-ART-5 · SHA-256 4f0b474eec555c2d5c192a9ee8bc8aa5e7f0cc2823db5b92360bf6ad0e60eea4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (((추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment) 그리고 (주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)])) 또는 (추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial) 그리고 (주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)]))) 그리고 법률 판단 이 당사자의 이 행위에 대한 보완이 국외에서의 소송행위추완에 해당하는가 (AL-SLOT-5-CURE · 근거와 이유 필요))
- 예외 없음
- 도출 제도적 사실 administrative_cure_abroad(cureApplicant, missedAct)
- 공통 원문 사유 국외 재심청구의 해당 여부와 60일 충족, 별도 소송행위추완의 30일 적용을 구분함
- 해석 선택 [openForPlane2] 국외에서의 소송행위추완 → 해당 당사자와 보완 행위의 장소 등 자료를 검토한 국외 추완 해당성을 법률 판단으로 받음 (원래의 제3자 재심청구에 관한 판단과 장애 소멸 당시의 국외 체류 사실을 구별함)
- 대조 항목 ‘국외에서의 소송행위추완’ → `/pre/args/1/args/0` = `AL-SLOT-5-CURE` · 검토 대기

## RULE-AL-8-2-BASIS · 제8조 제2항 — 행정소송 불변기간 도과와 추후보완 규정의 준용 범위

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-AL-20-3, RULE-AL-20-1-ELAPSED, RULE-AL-20-1-FILED-LATE, RULE-AL-31-3, RULE-AL-31-2, RULE-AL-31-2-FILED-LATE
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (법률 판단 이 행위의 추후보완에 행정소송법상 특별규정이 없는 범위에서 민사소송법 제173조를 준용할 수 있는가 (AL-SLOT-8-CURE · 근거와 이유 필요) 그리고 (해당 당사자가 이 소송행위의 원래 불변기간을 실제로 놓침 (adminCureActMissed) 그리고 (((추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment) 그리고 (주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 (RULE-AL-20-3의 지지 경로로 성립한 판단 (제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction)) 그리고 (RULE-AL-20-1-ELAPSED의 지지 경로로 성립한 판단 (제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction)) 그리고 주 분기 선택 조건 [관찰(annulmentFilingDate) 중 하나라도 기록에 있음]에 해당하면 [((이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 (annulmentFilingDate ≤ 평가일 그리고 RULE-AL-20-1-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction)))) 또는 (부정(이 원고가 실제 취소소송을 제기함 (annulmentFiled)) 그리고 부정(annulmentFilingDate ≤ 평가일)))], 그 밖에는 [주 분기 선택 조건 [관찰(annulmentFiled) 중 하나라도 기록에 있음]에 해당하면 [(부정(이 원고가 실제 취소소송을 제기함 (annulmentFiled)) 또는 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 (annulmentFilingDate ≤ 평가일 그리고 RULE-AL-20-1-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction)))))], 그 밖에는 [1(scalar) = 1(scalar)]]))) 또는 ((추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial) 그리고 (주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 ((RULE-AL-31-3의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty)) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 (부정(RULE-AL-31-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty))) 그리고 부정(((부정(adminFinalKnownDate + 31일 ≤ 평가일) 또는 (((부정(법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요)) 또는 부정(adminFinalKnownDate + 61일 ≤ 평가일)) 그리고 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialShortExtended) 그리고 평가일 ≤ adminRetrialShortEnd)) 또는 (법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요) 그리고 (부정(adminFinalKnownDate + 61일 ≤ 평가일) 또는 (60일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialForeignExtended) 그리고 평가일 ≤ adminRetrialForeignEnd))))) 그리고 (부정(adminFinalDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialLongExtended) 그리고 평가일 ≤ adminRetrialLongEnd)))))))) 그리고 주 분기 선택 조건 [관찰(adminRetrialDate) 중 하나라도 기록에 있음]에 해당하면 [((이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled) 그리고 (adminRetrialDate ≤ 평가일 그리고 RULE-AL-31-2-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty)))) 또는 (부정(이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled)) 그리고 부정(adminRetrialDate ≤ 평가일)))], 그 밖에는 [주 분기 선택 조건 [관찰(adminRetrialFiled) 중 하나라도 기록에 있음]에 해당하면 [(부정(이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled)) 또는 (이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled) 그리고 (adminRetrialDate ≤ 평가일 그리고 RULE-AL-31-2-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty)))))], 그 밖에는 [1(scalar) = 1(scalar)]])))))
- 예외 없음
- 지지 규범 NORM-AL-CURE-SCOPE · 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 도출 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/0 (긍정) · 제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-ELAPSED · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-FILED-LATE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/1/args/1/args/2/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-FILED-LATE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2-FILED-LATE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2-FILED-LATE · 외부 전제 불허
- 공통 원문 사유 특별규정의 유무와 추후보완 기간 및 신축 배제의 준용 경로를 각각 확인함
- 해석 선택 [openForPlane2] 특별한 규정이 없는 사항 → 해당 불변기간의 추후보완에 관한 특별규정의 유무와 준용 범위를 독립된 법률 판단으로 받음 (소송행위를 놓친 사실이나 기간의 도과만으로 준용 범위를 정할 수 없음)
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/norms/0/id` = `NORM-AL-CURE-SCOPE` · 검토 대기
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/pre/args/0/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/pre/args/0/args/0` = `AL-SLOT-8-CURE` · 검토 대기
- 대조 항목 ‘행정소송’ → `/pre/args/1/args/0/args/0` = `adminCureActMissed` · 검토 대기

## RULE-AL-8-2-CURE · 제8조 제2항 — 행정소송 추후보완 기간을 대입한 민사소송법 제173조 제1항의 준용

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-AL-5-CURE, RULE-CIVPROC-173-1-START, RULE-CIVPROC-173-1
- 준용 대상 RULE-CIVPROC-173-1 · 대체할 요건 period · 전개 규칙 RULE-AL-8-2-CURE-APPLIED
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 (부정(cureObstacleEndedDate + 15일 ≤ 평가일) 또는 (((부정((RULE-AL-5-CURE의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_abroad(cureApplicant, missedAct)) 또는 (사유가 없어진 당시 이 당사자가 외국에 있었음 (curePartyAbroadAtRemoval) 그리고 법률 판단 이 보완에 민사소송법 제173조 제1항 단서의 외국 소재 기준도 준용하는가 (AL-SLOT-8-FOREIGN · 근거와 이유 필요)))) 또는 (부정(cureObstacleEndedDate + 31일 ≤ 평가일) 또는 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureThirtyExtended) 그리고 평가일 ≤ cureThirtyAdjustedEnd))) 그리고 (2주 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureTwoWeeksExtended) 그리고 평가일 ≤ cureTwoWeeksAdjustedEnd)) 또는 ((RULE-AL-5-CURE의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_abroad(cureApplicant, missedAct)) 또는 (사유가 없어진 당시 이 당사자가 외국에 있었음 (curePartyAbroadAtRemoval) 그리고 법률 판단 이 보완에 민사소송법 제173조 제1항 단서의 외국 소재 기준도 준용하는가 (AL-SLOT-8-FOREIGN · 근거와 이유 필요))) 그리고 (부정(cureObstacleEndedDate + 31일 ≤ 평가일) 또는 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureThirtyExtended) 그리고 평가일 ≤ cureThirtyAdjustedEnd))))))
- 예외 없음
- 추가 요건으로 지지를 요구하는 규범 NORM-AL-CURE-SCOPE · 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 준용 전개 경로가 지지하는 규범 NORM-AL-CURE-AVAILABLE · 제도적 사실 procedural_cure_available(cureApplicant, missedAct)
- 도출 제도적 사실 administrative_cure_period_condition(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/0/args/0/args/0/args/0 (부정) · 제도적 사실 administrative_cure_abroad(cureApplicant, missedAct) · 도출 후보 RULE-AL-5-CURE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 administrative_cure_abroad(cureApplicant, missedAct) · 도출 후보 RULE-AL-5-CURE · 외부 전제 불허
- 공통 원문 사유 특별규정의 유무와 추후보완 기간 및 신축 배제의 준용 경로를 각각 확인함
- 해석 선택 [openForPlane2] 민사소송법 → 국외 추완과 별개로 민사소송법 제173조 제1항 단서의 준용 여부를 법률 판단으로 받음 (사유 소멸 당시 당사자가 외국에 있었다는 사실과 그 사실에 30일을 적용할 근거를 구분함)
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/normPremises/0/id` = `NORM-AL-CURE-SCOPE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/adaptedNorms/0/id` = `NORM-AL-CURE-AVAILABLE` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/0/args/0` = `RULE-CIVPROC-173-1-START` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0` = `RULE-AL-5-CURE` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0/args/0` = `curePartyAbroadAtRemoval` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0` = `AL-SLOT-8-FOREIGN` · 검토 대기

## RULE-AL-8-2-EXCLUSION · 제8조 제2항 — 행정소송 추후보완 기간에 대한 민사소송법 제173조 제2항의 준용

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-2
- 준용 대상 RULE-CIVPROC-173-2 · 대체할 요건 missed · 전개 규칙 RULE-AL-8-2-EXCLUSION-APPLIED
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 ((추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment) 그리고 (주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)])) 또는 (추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial) 그리고 (주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)])))
- 예외 없음
- 추가 요건으로 지지를 요구하는 규범 NORM-AL-CURE-SCOPE · 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 준용 전개 경로가 지지하는 규범 NORM-AL-CURE-NO-ADJUSTMENT · 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct)
- 도출 제도적 사실 administrative_cure_adjustment_referral(cureApplicant, missedAct)
- 공통 원문 사유 특별규정의 유무와 추후보완 기간 및 신축 배제의 준용 경로를 각각 확인함
- 해석 선택 [modelingAssumption] 준용한다 → 대상이 된 행정소송의 추후보완 기간에 신축과 부가기간 배제를 적용함 (원래 소송행위의 기간에 적용할 규정은 별도임)
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/normPremises/0/id` = `NORM-AL-CURE-SCOPE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/adaptedNorms/0/id` = `NORM-AL-CURE-NO-ADJUSTMENT` · 검토 대기

## RULE-AL-41 · 제41조 — 당사자소송에 관하여 법령으로 정해진 제소기간의 불변기간 성질

> 당사자소송에 관하여 법령에 제소기간이 정하여져 있는 때에는 그 기간은 불변기간으로 한다.

원문 AL-ART-41 · SHA-256 1fbeb10d4bd669c268294ccd945f453fc728ccd7b83ece19384fdfa916a314b4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고의 해당 소송이 행정상 당사자소송임 (adminPartyAction) 그리고 제도적 사실 administrative_party_action_period_set_by_law(plaintiff, partyAction, statutoryPeriod))
- 예외 없음
- 도출 제도적 사실 administrative_party_action_period_peremptory(plaintiff, partyAction, statutoryPeriod)
- 판단 참조 /pre/args/1 (긍정) · 제도적 사실 administrative_party_action_period_set_by_law(plaintiff, partyAction, statutoryPeriod) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [openForPlane2] 법령에 제소기간이 정하여져 있는 때 → 이 당사자소송에 적용되는 해당 법정 제소기간을 외부 법률판단으로 확인함 (해당 법령의 미검토를 기간 부재로 취급하지 않음. 취소소송과 제3자 재심의 일수나 기산점을 적용하지 않음)
- 대조 항목 ‘당사자소송’ → `/pre/args/0/args/0` = `adminPartyAction` · 검토 대기
- 대조 항목 ‘법령에 제소기간이 정하여져 있는 때’ → `/pre/args/1/args/0/args/0` = `administrative_party_action_period_set_by_law` · 검토 대기
- 대조 항목 ‘불변기간’ → `/conclusions/0/args/0` = `administrative_party_action_period_peremptory` · 검토 대기

## RULE-AL-29-2-STAY-2017-APPLIED · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-29-2-STAY-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (RULE-AL-29-2-STAY-2017의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_order(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_order(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-STAY-2017 · 외부 전제 불허
- 원규칙 RULE-AL-29-1-2017
- 준용을 정한 규칙 RULE-AL-29-2-STAY-2017 · 원문 AL-ART-29-2-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1-2017 · 원문 AL-ART-29-1-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1-2017` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-STAY-2017` · 검토 대기

## RULE-AL-29-2-LIFT-2017-APPLIED · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-29-2-LIFT-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (RULE-AL-29-2-LIFT-2017의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-LIFT-2017 · 외부 전제 불허
- 원규칙 RULE-AL-29-1-2017
- 준용을 정한 규칙 RULE-AL-29-2-LIFT-2017 · 원문 AL-ART-29-2-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1-2017 · 원문 AL-ART-29-1-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1-2017` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-LIFT-2017` · 검토 대기

## RULE-AL-29-2-STAY-APPLIED · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-29-2-STAY
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 (RULE-AL-29-2-STAY의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_order(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_order(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-STAY · 외부 전제 불허
- 원규칙 RULE-AL-29-1
- 준용을 정한 규칙 RULE-AL-29-2-STAY · 원문 AL-ART-29-2 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1 · 원문 AL-ART-29-1 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-STAY` · 검토 대기

## RULE-AL-29-2-LIFT-APPLIED · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-29-2-LIFT
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 (RULE-AL-29-2-LIFT의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-LIFT · 외부 전제 불허
- 원규칙 RULE-AL-29-1
- 준용을 정한 규칙 RULE-AL-29-2-LIFT · 원문 AL-ART-29-2 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1 · 원문 AL-ART-29-1 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-LIFT` · 검토 대기

## RULE-AL-23-6-APPLIED · 제23조 제6항 — 집행정지결정에 대한 행정청 기속 규정의 준용 (준용 전개)

> ⑥제30조제1항의 규정은 제2항의 규정에 의한 집행정지의 결정에 이를 준용한다.

원문 AL-ART-23-6 · SHA-256 1f0a1918dd6332100c87c7d84043d6a04849b48c7fe8284577c55c058429f1df

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-1, RULE-AL-23-6
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-23-6의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_invokes_agency_binding(disposition, part, judicialAct)) 그리고 (평가하는 행정청이 이 취소소송의 당사자임 (adminAgencyIsParty) 또는 법률 판단 이 사건에 관하여 기속되는 다른 관계행정청임 (AL-SLOT-30-RELATED · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_invokes_agency_binding(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-6 · 외부 전제 불허
- 원규칙 RULE-AL-30-1
- 준용을 정한 규칙 RULE-AL-23-6 · 원문 AL-ART-23-6 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 제30조제1항 → 취소 확정판결 요건만 집행정지결정으로 교체하고 기속 대상은 그대로 확인함 (제3자 효력이나 확정판결을 요구하지 않음. 재처분의무와 취소판결에만 관한 저촉 판단은 준용하지 않음)
- 준용한 원규칙 RULE-AL-30-1 · 원문 AL-ART-30-1 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [openForPlane2] 그 밖의 관계행정청 → 이 사건과 행정청의 관계를 별도 심사함 (제3자에게 미치는 처분 취소의 효과만으로 그 사람에게 행정청의 의무를 지우지 않음)
- 대조 항목 ‘제30조제1항’ → `/derivedFrom` = `RULE-AL-30-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/0/args/0` = `adminAgencyIsParty` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `AL-SLOT-30-RELATED` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-23-6` · 검토 대기

## RULE-AL-30-3-APPLIED · 제30조 제3항 — 신청에 따른 처분이 절차 위법으로 취소된 경우의 준용 (준용 전개)

> ③제2항의 규정은 신청에 따른 처분이 절차의 위법을 이유로 취소되는 경우에 준용한다.

원문 AL-ART-30-3 · SHA-256 a7a71ceb64308e7d1a0e307a542e181804545f1314ce91530448b8218615be67

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-2, RULE-AL-30-3
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임 (adminPriorApplication) 그리고 RULE-AL-30-3의 지지 경로로 성립한 판단 (제도적 사실 administrative_procedural_cancellation(disposition, part, judicialAct, agency, priorApplication, applicant))))
- 예외 없음
- 지위 개시 당시 요건 adminFinalDate
- 도출 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_procedural_cancellation(disposition, part, judicialAct, agency, priorApplication, applicant) · 도출 후보 RULE-AL-30-3 · 외부 전제 불허
- 원규칙 RULE-AL-30-2
- 준용을 정한 규칙 RULE-AL-30-3 · 원문 AL-ART-30-3 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 신청에 따른 처분 → 신청과 취소의 연결을 유지하고 거부처분 요건을 절차 위법 사유로 바꿈 (직권 처분의 취소까지 신청에 대한 재처분의무를 확장하지 않음)
- 준용한 원규칙 RULE-AL-30-2 · 원문 AL-ART-30-2 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 cause은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 판결에 의하여 취소되는 처분 → 확정일에 해당 부분의 신청과 취소 사유를 함께 확인함 (확정일 뒤에 비로소 충족한 사정을 이전의 의무 발생 근거로 사용하지 않음)
- 대조 항목 ‘취소되는 경우’ → `/establishedAt` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘신청에 따른 처분’ → `/pre/args/1/args/0/args/0` = `adminPriorApplication` · 검토 대기
- 대조 항목 ‘제2항’ → `/derivedFrom` = `RULE-AL-30-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `RULE-AL-30-3` · 검토 대기

## RULE-AL-8-2-CURE-APPLIED · 제8조 제2항 — 행정소송 추후보완 기간을 대입한 민사소송법 제173조 제1항의 준용 (준용 전개)

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-1, RULE-AL-8-2-CURE
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 ((미결 판단 해당 장애 때문에 당사자가 기간 안에 이 소송행위를 할 수 없었음 (CIVPROC-173-OBSTACLE · highProbability · 부담 cureApplicant) 그리고 법률 판단 이 장애가 당사자에게 책임을 돌릴 수 없는 사유에 해당하는가 (CIVPROC-173-UNAVOIDABLE · 근거와 이유 필요)) 그리고 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 RULE-AL-8-2-CURE의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_period_condition(cureApplicant, missedAct))))
- 예외 없음
- 지지 규범 NORM-AL-CURE-AVAILABLE · 제도적 사실 procedural_cure_available(cureApplicant, missedAct)
- 도출 제도적 사실 procedural_cure_available(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_cure_period_condition(cureApplicant, missedAct) · 도출 후보 RULE-AL-8-2-CURE · 외부 전제 불허
- 원규칙 RULE-CIVPROC-173-1
- 준용을 정한 규칙 RULE-AL-8-2-CURE · 원문 AL-ART-8-2 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [openForPlane2] 민사소송법 → 국외 추완과 별개로 민사소송법 제173조 제1항 단서의 준용 여부를 법률 판단으로 받음 (사유 소멸 당시 당사자가 외국에 있었다는 사실과 그 사실에 30일을 적용할 근거를 구분함)
- 준용한 원규칙 RULE-CIVPROC-173-1 · 원문 CIVPROC-ART-173-1 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 원형 요건 period은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [openForPlane2] 책임질 수 없는 사유 → 해당 장애로 기간을 지킬 수 없었던 사실과 그 사유의 귀책에 관한 법률 판단을 구분함 (장애의 증명만으로 무귀책을 인정하지 않으며 귀책 판단에 증명책임을 적용하지 않음)
- 원형 해석 참고 [modelingAssumption] 그 사유가 없어진 날부터 → 사유 소멸일을 제외한 14일 또는 30일과 확인된 휴일 연장을 적용함 (불변기간의 원래 말일과 추후보완 기간의 기산 원인을 구별함. 실제 보완이나 상소의 적법성은 별도임)
- 원형 해석 참고 [modelingAssumption] 외국에 있던 당사자 → 사유 소멸 당시 해당 당사자의 소재를 확인함 (주소·거소, 신청 시점의 체류와 구분함)
- 대조 항목 ‘준용한다’ → `/norms/0/id` = `NORM-AL-CURE-AVAILABLE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-CIVPROC-173-1` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/0/args/1/args/0` = `CIVPROC-173-UNAVOIDABLE` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/0/args/0/args/0` = `CIVPROC-173-OBSTACLE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `RULE-AL-8-2-CURE` · 검토 대기

## RULE-AL-8-2-EXCLUSION-APPLIED · 제8조 제2항 — 행정소송 추후보완 기간에 대한 민사소송법 제173조 제2항의 준용 (준용 전개)

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-2, RULE-AL-8-2-EXCLUSION
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 RULE-AL-8-2-EXCLUSION의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_adjustment_referral(cureApplicant, missedAct)))
- 예외 없음
- 지지 규범 NORM-AL-CURE-NO-ADJUSTMENT · 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct)
- 도출 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 administrative_cure_adjustment_referral(cureApplicant, missedAct) · 도출 후보 RULE-AL-8-2-EXCLUSION · 외부 전제 불허
- 원규칙 RULE-CIVPROC-173-2
- 준용을 정한 규칙 RULE-AL-8-2-EXCLUSION · 원문 AL-ART-8-2 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 대상이 된 행정소송의 추후보완 기간에 신축과 부가기간 배제를 적용함 (원래 소송행위의 기간에 적용할 규정은 별도임)
- 준용한 원규칙 RULE-CIVPROC-173-2 · 원문 CIVPROC-ART-173-2 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 원형 요건 missed은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 제1항의 기간 → 추후보완 기간에 한해 신축 및 부가기간 규정의 적용 배제를 표시함 (원래의 불변기간이나 휴일에 따른 말일 계산에 전이하지 않음)
- 대조 항목 ‘준용한다’ → `/norms/0/id` = `NORM-AL-CURE-NO-ADJUSTMENT` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-CIVPROC-173-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/0` = `RULE-AL-8-2-EXCLUSION` · 검토 대기
