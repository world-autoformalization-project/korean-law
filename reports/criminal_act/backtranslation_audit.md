# 형법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CRIMINAL-ACT · 모듈 statutes/criminal_act
- 입력 조건 폐기 입력 criminalSpecialProvisionApplies · 대체 입력 ca_13_unawareness_exception, ca_14_negligence_penalty
- 입력 조건 CA-IC-NONNEGATIVE-AGE · 음수 금지 completedAgeAtActYears
- 외부 전제로 허용하는 판단 제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement)
- 외부 전제로 허용하는 판단 제도적 사실 ca_14_negligence_penalty(defendant, chargedAct, offenceElement)

## RULE-CA-9 · 제9조(형사미성년자) — 형사미성년자의 행위에 대한 불처벌

> 14세되지 아니한 자의 행위는 벌하지 아니한다.

원문 CA-ART-9 · SHA-256 c4b23e823abe705038ad1839052176638f460f3f410ebe855987e3935b55d548

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 completedAgeAtActYears(scalar) < 14(scalar))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 도출 제도적 사실 under_criminal_age(defendant, chargedAct)
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 부작위 punish_charged_act
- 대조용 대립 지위 · 지위 자유 · court → defendant · 작위 punish_charged_act
- 해석 선택 [modelingAssumption] 14세되지 아니한 → 기준일까지 발생한 해당 행위 당시 피고인의 만 나이를 정수로 입력 (심리 시점의 나이와 구별하며 생년월일 계산은 외부에서 수행)
- 대조 항목 ‘14세되지 아니한’ → `/pre/args/1/args/0` = `lt` · 검토 대기
- 대조 항목 ‘14세’ → `/pre/args/1/args/2/args/0` = `14` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기

## RULE-CA-13 · 제13조(고의) — 성립요소인 사실을 인식하지 못한 행위의 불처벌

> 죄의 성립요소인 사실을 인식하지 못한 행위는 벌하지 아니한다. 다만, 법률에 특별한 규정이 있는 경우에는 예외로 한다.

원문 CA-ART-13 · SHA-256 452d65b83bef678ed16a73b4fc30b3df61e611cc0d096d22124711adc955409f

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (해당 피고인이 이 행위에서 해당 성립요소인 사실을 인식하지 못했음이 확인됨 (criminalElementUnawarenessFound · 부담 $proponent) 그리고 부정(제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 부작위 punish_charged_act
- 대조용 대립 지위 · 지위 자유 · court → defendant · 작위 punish_charged_act
- 판단 참조 /pre/args/1/args/1/args/0 (부정) · 제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [modelingAssumption] 인식하지 못한 → 인식 결여가 확인된 경우만 입력 (인식의 증명이 부족하다는 이유로 인식 결여를 확정하지 않음)
- 해석 선택 [modelingAssumption] 다만, 법률에 특별한 규정이 있는 경우 → 해당 성립요소에 대한 불인식에도 적용하는 예외가 없다는 외부 법률평가를 요구 (민사 절차의 단서 종결로 법률 검토의 누락을 보충하지 않음)
- 대조 항목 ‘인식하지 못한’ → `/pre/args/1/args/0/args/0` = `criminalElementUnawarenessFound` · 검토 대기
- 대조 항목 ‘예외로 한다’ → `/pre/args/1/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기
- 대조 항목 ‘법률에 특별한 규정이 있는 경우’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `ca_13_unawareness_exception` · 검토 대기

## RULE-CA-14 · 제14조(과실) — 과실에 의한 불인식과 특별규정 요건의 충족

> 정상적으로 기울여야 할 주의(注意)를 게을리하여 죄의 성립요소인 사실을 인식하지 못한 행위는 법률에 특별한 규정이 있는 경우에만 처벌한다.

원문 CA-ART-14 · SHA-256 03da1758faa4e33d3bdfe9d098cb865190f7a154350ef324bc4e035c2abb66b1

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 prosecutor
- 참조 RULE-CA-13
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (해당 피고인이 이 행위에서 해당 성립요소인 사실을 인식하지 못했음이 확인됨 (criminalElementUnawarenessFound · 부담 $proponent) 그리고 ((미결 판단 피고인이 해당 성립요소인 사실을 인식하지 못한 경위에 관하여 주장된 사실이 있음 (CA-SLOT-14-NEGLECT-FACTS · beyondReasonableDoubt · 부담 prosecutor) 그리고 법률 판단 그 불인식이 정상적인 주의를 게을리함으로 인한 것인가 (CA-SLOT-14-NEGLECT-ASSESSMENT · 근거와 이유 필요)) 그리고 (제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement) 그리고 제도적 사실 ca_14_negligence_penalty(defendant, chargedAct, offenceElement)))))
- 예외 없음
- 도출 제도적 사실 negligence_special_basis(defendant, chargedAct)
- 판단 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement) · 도출 후보 없음 · 외부 전제 허용
- 판단 참조 /pre/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 ca_14_negligence_penalty(defendant, chargedAct, offenceElement) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [openForPlane2] 주의(注意)를 게을리하여 → 주의 해태와 불인식의 인과관계를 검사 부담의 단일 슬롯으로 둠 (공소사실의 일부로 심리하는 경우를 상정하고 구체적 주의 기준은 열어 둠)
- 해석 선택 [modelingAssumption] 경우에만 → 불인식 예외와 이 과실행위를 처벌하는 특별규정의 적용을 각각 확인 (일반적 예외 판단만으로 과실처벌 규정을 추론하지 않으며 다른 구성요건과 위법성 및 책임도 별도 검토함)
- 대조 항목 ‘주의(注意)를 게을리하여’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `CA-SLOT-14-NEGLECT-FACTS` · 검토 대기
- 대조 항목 ‘주의(注意)를 게을리하여’ → `/pre/args/1/args/1/args/0/args/1/args/0` = `CA-SLOT-14-NEGLECT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘법률에 특별한 규정이 있는 경우에만’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `ca_14_negligence_penalty` · 검토 대기

## RULE-CA-21-1 · 제21조 제1항 — 자기 또는 타인의 법익을 위한 정당방위

> 현재의 부당한 침해로부터 자기 또는 타인의 법익(法益)을 방위하기 위하여 한 행위는 상당한 이유가 있는 경우에는 벌하지 아니한다.

원문 CA-ART-21-1 · SHA-256 c1c3ebff85a8f099cdebc1de52f801ddf70280b1d5772a9b8bf471ffdf105734

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 ((미결 판단 해당 침해와 방위행위의 시간적 관계에 관해 주장된 사실이 있음 (CA-SLOT-21-1-PRESENT-FACTS · primaFacie · 부담 court) 그리고 법률 판단 방위행위 당시 해당 침해의 현재성이 인정되는가 (CA-SLOT-21-1-PRESENT-ASSESSMENT · 근거와 이유 필요)) 그리고 (법률 판단 해당 방위행위의 대상인 동일 침해의 부당성 (CA-SLOT-21-1-UNLAWFUL · 근거와 이유 필요) 그리고 ((해당 피고인이 자신의 법익을 방위하려고 한 행위 (defendedOwnInterest · 부담 court) 또는 해당 피고인이 타인의 법익을 방위하려고 한 행위 (defendedAnotherInterest · 부담 court)) 그리고 법률 판단 해당 침해에 대한 이 방위행위의 상당한 이유 (CA-SLOT-21-1-REASONABLE · 근거와 이유 필요)))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 도출 제도적 사실 justified_defense(defendant, chargedAct)
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 부작위 punish_charged_act
- 대조용 대립 지위 · 지위 자유 · court → defendant · 작위 punish_charged_act
- 해석 선택 [openForPlane2] 현재의 부당한 침해 → 방위행위 당시 침해의 현재성은 시점에 관한 증거로 확인하고 같은 침해의 부당성은 근거와 이유가 있는 법률 판단으로 받음 (시점 확인만으로 부당성을 정하지 않으며 현재성의 최저 입력 등급은 법정 증명도나 피고인의 증명책임을 정하지 않음)
- 해석 선택 [openForPlane2] 상당한 이유 → 해당 침해에 대한 이 방위행위의 상당한 이유를 별도의 근거와 이유가 있는 법률 판단으로 받음 (침해의 부당성이나 자료의 증명도만으로 방위행위의 상당성을 정하지 않음)
- 대조 항목 ‘현재의’ → `/pre/args/1/args/0/op` = `and` · 검토 대기
- 대조 항목 ‘현재의’ → `/pre/args/1/args/0/args/0/args/0` = `CA-SLOT-21-1-PRESENT-FACTS` · 검토 대기
- 대조 항목 ‘현재의’ → `/pre/args/1/args/0/args/1/args/0` = `CA-SLOT-21-1-PRESENT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘부당한 침해’ → `/pre/args/1/args/1/args/0/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘부당한 침해’ → `/pre/args/1/args/1/args/0/args/0` = `CA-SLOT-21-1-UNLAWFUL` · 검토 대기
- 대조 항목 ‘자기 또는 타인’ → `/pre/args/1/args/1/args/1/args/0/op` = `or` · 검토 대기
- 대조 항목 ‘상당한 이유’ → `/pre/args/1/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘상당한 이유’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `CA-SLOT-21-1-REASONABLE` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기
