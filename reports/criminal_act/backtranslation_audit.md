# 형법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-CA-9 · 제9조(형사미성년자) — 형사미성년자의 행위에 대한 불처벌

> 14세되지 아니한 자의 행위는 벌하지 아니한다.

원문 CA-ART-9 · SHA-256 c4b23e823abe705038ad1839052176638f460f3f410ebe855987e3935b55d548

- 적용 기준 criminalActDate · 2021-12-09부터 미정까지(종료일 제외)
- 요건 completedAgeAtActYears(scalar) < 14(scalar)
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 도출 제도적 사실 under_criminal_age(defendant, chargedAct)
- 해석 선택 [modelingAssumption] 14세되지 아니한 → 행위 당시의 만 나이를 정수로 입력 (심리 시점의 나이와 구별하며 생년월일 계산은 외부에서 수행)
- 대조 항목 ‘14세되지 아니한’ → `/pre/args/0` = `lt` · 검토 대기
- 대조 항목 ‘14세’ → `/pre/args/2/args/0` = `14` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기

## RULE-CA-13 · 제13조(고의) — 성립요소인 사실을 인식하지 못한 행위의 불처벌

> 죄의 성립요소인 사실을 인식하지 못한 행위는 벌하지 아니한다. 다만, 법률에 특별한 규정이 있는 경우에는 예외로 한다.

원문 CA-ART-13 · SHA-256 452d65b83bef678ed16a73b4fc30b3df61e611cc0d096d22124711adc955409f

- 적용 기준 criminalActDate · 2021-12-09부터 미정까지(종료일 제외)
- 요건 (죄의 성립요소인 사실의 인식 결여가 확인됨 (criminalElementUnawarenessFound · 부담 $proponent) 그리고 부정(해당 행위에 적용되는 특별한 처벌 규정이 법률에 있음 (criminalSpecialProvisionApplies · 부담 $proponent)))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 해석 선택 [modelingAssumption] 인식하지 못한 → 인식 결여가 확인된 경우만 입력 (인식의 증명이 부족하다는 이유로 인식 결여를 확정하지 않음)
- 해석 선택 [modelingAssumption] 다만, 법률에 특별한 규정이 있는 경우 → 적용 가능한 특별규정이 없음을 요건에서 확인 (민사 절차의 단서 종결로 법률 검토의 누락을 보충하지 않음)
- 대조 항목 ‘인식하지 못한’ → `/pre/args/0/args/0` = `criminalElementUnawarenessFound` · 검토 대기
- 대조 항목 ‘예외로 한다’ → `/pre/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기

## RULE-CA-14 · 제14조(과실) — 과실에 의한 불인식과 특별규정 요건의 충족

> 정상적으로 기울여야 할 주의(注意)를 게을리하여 죄의 성립요소인 사실을 인식하지 못한 행위는 법률에 특별한 규정이 있는 경우에만 처벌한다.

원문 CA-ART-14 · SHA-256 03da1758faa4e33d3bdfe9d098cb865190f7a154350ef324bc4e035c2abb66b1

- 적용 기준 criminalActDate · 2021-12-09부터 미정까지(종료일 제외)
- 요건 (죄의 성립요소인 사실의 인식 결여가 확인됨 (criminalElementUnawarenessFound · 부담 $proponent) 그리고 (미결 판단 정상적 주의의 해태로 인하여 해당 사실을 인식하지 못함 (CA-SLOT-14-NEGLECT · beyondReasonableDoubt · 부담 prosecutor) 그리고 해당 행위에 적용되는 특별한 처벌 규정이 법률에 있음 (criminalSpecialProvisionApplies · 부담 $proponent)))
- 예외 없음
- 도출 제도적 사실 negligence_special_basis(defendant, chargedAct)
- 해석 선택 [openForPlane2] 주의(注意)를 게을리하여 → 주의 해태와 불인식의 인과관계를 검사 부담의 단일 슬롯으로 둠 (공소사실의 일부로 심리하는 경우를 상정하고 구체적 주의 기준은 열어 둠)
- 해석 선택 [modelingAssumption] 경우에만 → 해당 과실행위에 대한 특별규정 요건의 충족까지만 판단 (다른 구성요건과 위법성 및 책임은 별도 검토 대상임)
- 대조 항목 ‘주의(注意)를 게을리하여’ → `/pre/args/1/args/0/args/0` = `CA-SLOT-14-NEGLECT` · 검토 대기
- 대조 항목 ‘법률에 특별한 규정이 있는 경우에만’ → `/pre/args/1/args/1/args/0` = `criminalSpecialProvisionApplies` · 검토 대기

## RULE-CA-21-1 · 제21조 제1항 — 자기 또는 타인의 법익을 위한 정당방위

> 현재의 부당한 침해로부터 자기 또는 타인의 법익(法益)을 방위하기 위하여 한 행위는 상당한 이유가 있는 경우에는 벌하지 아니한다.

원문 CA-ART-21-1 · SHA-256 c1c3ebff85a8f099cdebc1de52f801ddf70280b1d5772a9b8bf471ffdf105734

- 적용 기준 criminalActDate · 2021-12-09부터 미정까지(종료일 제외)
- 요건 (미결 판단 침해의 현재성 (CA-SLOT-21-1-PRESENT · primaFacie · 부담 court) 그리고 (미결 판단 침해의 부당성 (CA-SLOT-21-1-UNLAWFUL · primaFacie · 부담 court) 그리고 ((자기의 법익을 방위하기 위한 행위 (defendedOwnInterest · 부담 court) 또는 타인의 법익을 방위하기 위한 행위 (defendedAnotherInterest · 부담 court)) 그리고 미결 판단 방위행위의 상당한 이유 (CA-SLOT-21-1-REASONABLE · primaFacie · 부담 court))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 도출 제도적 사실 justified_defense(defendant, chargedAct)
- 해석 선택 [openForPlane2] 현재의 부당한 침해 → 현재성과 부당성을 별개로 판단 (한 쟁점의 판단만으로 다른 쟁점을 확정하지 않음)
- 해석 선택 [openForPlane2] 상당한 이유 → 법원의 외부 평가를 사용하고 세 슬롯은 모든 등급의 확정 입력을 수용 (최저 입력 등급은 기술적 하한이며 법정 증명도나 피고인의 증명책임을 정하지 않음)
- 대조 항목 ‘현재의’ → `/pre/args/0/args/0` = `CA-SLOT-21-1-PRESENT` · 검토 대기
- 대조 항목 ‘부당한 침해’ → `/pre/args/1/args/0/args/0` = `CA-SLOT-21-1-UNLAWFUL` · 검토 대기
- 대조 항목 ‘자기 또는 타인’ → `/pre/args/1/args/1/args/0/op` = `or` · 검토 대기
- 대조 항목 ‘상당한 이유’ → `/pre/args/1/args/1/args/1/args/0` = `CA-SLOT-21-1-REASONABLE` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기
