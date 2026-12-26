# 헌법재판소법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CONSTITUTIONAL-COURT-ACT · 모듈 statutes/constitutional_court_act

## RULE-CCA-47-1 · 제47조 제1항 — 위헌결정의 기관 기속

> 법률의 위헌결정은 법원과 그 밖의 국가기관 및 지방자치단체를 기속(羈束)한다.

원문 CCA-ART-47-1 · SHA-256 5c57550cd6511aa41fc28ea00badd2f97793f0d4a53d93ccbc2437e536885a9f

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (이 기관은 법원임 (reviewBodyIsCourt) 또는 (이 기관은 그 밖의 국가기관임 (reviewBodyIsStateOrgan) 또는 이 기관은 지방자치단체임 (reviewBodyIsLocalGovernment))))
- 예외 없음
- 도출 제도적 사실 invalidity_binds_body(decision, reviewedNorm, body)
- 해석 선택 [modelingAssumption] 기속 → 위헌결정의 존재와 대상 및 수범기관을 연결함 (판단 이유의 타당성이나 개별인의 유무죄를 도출하지 않음)
- 해석 선택 [modelingAssumption] 위헌결정 → 결정일로 기속 및 효력 상실 조항의 판본을 선택함 (수록 전 결정은 판본 공백으로 두고 결정이 없었다고 보지 않음)
- 대조 항목 ‘위헌결정’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘기속’ → `/conclusions/0/args/0` = `invalidity_binds_body` · 검토 대기

## RULE-CCA-47-2 · 제47조 제2항 — 위헌결정일로부터의 효력 상실

> 위헌으로 결정된 법률 또는 법률의 조항은 그 결정이 있는 날부터 효력을 상실한다.

원문 CCA-ART-47-2 · SHA-256 26c59574532bb36697f938d52f40bcd6d2c334f44f823fe2cb9025875c4de3ef

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 부정(법률 판단 위헌으로 결정된 대상이 형벌에 관한 법률 또는 조항인지 (CCA-SLOT-47-PENAL · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 invalid_from_decision(decision, reviewedNorm)
- 해석 선택 [modelingAssumption] 결정이 있는 날부터 → 제3항이 적용되지 않는 대상은 결정일을 포함함 (형벌 관련성 미확정은 비형벌 규정으로 간주하지 않음)
- 대조 항목 ‘그 결정이 있는 날’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘결정이 있는 날부터’ → `/conclusions/0/args/0` = `invalid_from_decision` · 검토 대기

## RULE-CCA-47-3 · 제47조 제3항 — 형벌 조항의 효력 상실과 전부 소급

> 제2항에도 불구하고 형벌에 관한 법률 또는 법률의 조항은 소급하여 그 효력을 상실한다. 다만, 해당 법률 또는 법률의 조항에 대하여 종전에 합헌으로 결정한 사건이 있는 경우에는 그 결정이 있는 날의 다음 날로 소급하여 효력을 상실한다.

원문 CCA-ART-47-3 · SHA-256 ed82367abcf4787450c891074093068d895623235c3c9815d71d40b802f9d466

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (법률 판단 위헌으로 결정된 대상이 형벌에 관한 법률 또는 조항인지 (CCA-SLOT-47-PENAL · 근거와 이유 필요) 그리고 (부정(같은 대상에 대한 선행 합헌결정이 있음 (priorConstitutionality)) 그리고 주 분기 선택 조건 [관찰(priorConstitutionalityDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [0(scalar) = 0(scalar)])))
- 예외 없음
- 도출 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm)
- 공통 원문 사유 전부 소급과 종전 합헌결정 다음 날까지의 소급은 효력 상실의 기산점이 다름
- 해석 선택 [modelingAssumption] 소급하여 → 종전 합헌결정의 부재가 확인되어야 전부 소급함 (자료 공백으로 소급 범위를 넓히지 않음)
- 대조 항목 ‘소급하여’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘소급하여’ → `/conclusions/0/args/0` = `penal_invalid_ab_initio` · 검토 대기

## RULE-CCA-47-3-LIMIT · 제47조 제3항 — 종전 합헌결정 다음 날부터의 효력 상실

> 제2항에도 불구하고 형벌에 관한 법률 또는 법률의 조항은 소급하여 그 효력을 상실한다. 다만, 해당 법률 또는 법률의 조항에 대하여 종전에 합헌으로 결정한 사건이 있는 경우에는 그 결정이 있는 날의 다음 날로 소급하여 효력을 상실한다.

원문 CCA-ART-47-3 · SHA-256 ed82367abcf4787450c891074093068d895623235c3c9815d71d40b802f9d466

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (법률 판단 위헌으로 결정된 대상이 형벌에 관한 법률 또는 조항인지 (CCA-SLOT-47-PENAL · 근거와 이유 필요) 그리고 (같은 대상에 대한 선행 합헌결정이 있음 (priorConstitutionality) 그리고 priorConstitutionalityDate + 1일 ≤ unconstitutionalityDate)))
- 예외 없음
- 도출 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm)
- 공통 원문 사유 전부 소급과 종전 합헌결정 다음 날까지의 소급은 효력 상실의 기산점이 다름
- 해석 선택 [modelingAssumption] 그 결정이 있는 날의 다음 날 → 해당 대상에 관하여 적용할 종전 합헌결정의 날짜를 확인함 (같은 날이나 장래의 결정을 선행 결정으로 쓰지 않으며 복수 결정 간 선택은 입력에서 밝힘)
- 대조 항목 ‘제2항에도 불구하고’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘다음 날’ → `/conclusions/0/args/0` = `penal_invalid_after_prior_decision` · 검토 대기

## RULE-CCA-47-4-SCOPE · 제47조 제4항 — 형벌 조항의 소급 실효와 유죄판결의 시간상 중복 가능성

> 제3항의 경우에 위헌으로 결정된 법률 또는 법률의 조항에 근거한 유죄의 확정판결에 대하여는 재심을 청구할 수 있다.

원문 CCA-ART-47-4 · SHA-256 75c04f676ce52db4da42f32ba25d82042b895da9cabfec273e2814ed38c162fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 applicant
- 참조 RULE-CCA-47-3, RULE-CCA-47-3-LIMIT
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (이 조항에 근거한 해당 유죄판결이 확정됨 (finalConvictionBasedOnReviewedNorm) 그리고 (convictionFinalDate ≤ 평가일 그리고 (주 분기 선택 조건 [관찰(convictionJudgmentDate) 중 하나라도 기록에 있음]에 해당하면 [convictionJudgmentDate이(가) convictionFinalDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (RULE-CCA-47-3의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm)) 또는 (RULE-CCA-47-3-LIMIT의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm)) 그리고 priorConstitutionalityDate + 1일 ≤ convictionFinalDate)))))
- 예외 없음
- 도출 제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction)
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3-LIMIT · 외부 전제 불허
- 공통 원문 사유 소급 기간과 겹칠 가능성이 있는 유죄 확정판결과 해당 판결에 대한 실제 청구사유를 구별함
- 해석 선택 [modelingAssumption] 제3항의 경우 → 전부 소급 또는 제한 소급의 성립을 해당 근거에서 확인함 (해당 조항을 적용한 판결이 소급 기간이 시작되기 전에 이미 확정되었으면 시간상 겹칠 수 없음)
- 해석 선택 [openForPlane2] 근거한 → 이미 확정된 뒤 시작하는 소급 구간은 제외하고, 제한 소급이 미치는지는 별도 심사함 (범행일·선고일·확정일 중 어느 하나만으로 구체적 포섭을 긍정하지 않음)
- 대조 항목 ‘근거한 유죄의 확정판결’ → `/pre/args/0/args/0` = `finalConvictionBasedOnReviewedNorm` · 검토 대기
- 대조 항목 ‘제3항의 경우’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `RULE-CCA-47-3-LIMIT` · 검토 대기
- 대조 항목 ‘확정판결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/dayLE/later/event/key` = `convictionFinalDate` · 검토 대기
- 대조 항목 ‘제3항의 경우’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/dayLE/days` = `1` · 검토 대기

## RULE-CCA-47-4 · 제47조 제4항 — 유죄 확정판결에 대한 재심 청구 가능성

> 제3항의 경우에 위헌으로 결정된 법률 또는 법률의 조항에 근거한 유죄의 확정판결에 대하여는 재심을 청구할 수 있다.

원문 CCA-ART-47-4 · SHA-256 75c04f676ce52db4da42f32ba25d82042b895da9cabfec273e2814ed38c162fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 applicant
- 참조 RULE-CCA-47-4-SCOPE, RULE-CCA-47-3, RULE-CCA-47-3-LIMIT
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-4-SCOPE의 지지 경로로 성립한 판단 (제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction)) 그리고 (RULE-CCA-47-3의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm)) 또는 (RULE-CCA-47-3-LIMIT의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm)) 그리고 법률 판단 종전 합헌결정 다음 날부터의 효력 상실이 이 유죄판결의 해당 조항 적용에 미침 (CCA-SLOT-47-4-SCOPE · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction) · 도출 후보 RULE-CCA-47-4-SCOPE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3-LIMIT · 외부 전제 불허
- 공통 원문 사유 소급 기간과 겹칠 가능성이 있는 유죄 확정판결과 해당 판결에 대한 실제 청구사유를 구별함
- 해석 선택 [openForPlane2] 유죄의 확정판결 → 제한 소급인 경우 시간상 중복 가능성에 더해 해당 판결에 대한 구체적 적용을 별도 확인함 (청구사유가 인정되어도 재심 개시나 본안 결론을 도출하지 않음)
- 대조 항목 ‘제3항의 경우’ → `/pre/args/0/args/0` = `RULE-CCA-47-4-SCOPE` · 검토 대기
- 대조 항목 ‘근거한 유죄의 확정판결’ → `/pre/args/1/args/1/args/1/args/0` = `CCA-SLOT-47-4-SCOPE` · 검토 대기
- 대조 항목 ‘재심을 청구’ → `/conclusions/0/args/0` = `statutory_retrial_available` · 검토 대기

## RULE-CCA-47-5-REQUEST · 제47조 제5항 — 위헌결정과 해당 유죄판결을 특정한 실제 재심청구

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 retrialRequestDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (해당 유죄판결에 대하여 이 위헌결정을 들어 제4항의 재심을 실제 청구함 (constitutionalRetrialRequested) 그리고 (unconstitutionalityDate이(가) retrialRequestDate 당일 또는 그 이전 그리고 (convictionFinalDate이(가) retrialRequestDate 당일 또는 그 이전 그리고 retrialRequestDate ≤ 평가일))))
- 예외 없음
- 도출 제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial)
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [modelingAssumption] 제4항의 재심 → 위헌결정과 확정 후 제4항을 원용한 특정 청구의 기록을 확인함 (청구 사실은 위헌결정이 이 유죄판결에 실제로 미치는지에 대한 판단과 구별함)
- 대조 항목 ‘제4항의 재심’ → `/anchor` = `retrialRequestDate` · 검토 대기
- 대조 항목 ‘제4항의 재심’ → `/pre/args/1/args/0/args/0` = `constitutionalRetrialRequested` · 검토 대기

## RULE-CCA-47-5 · 제47조 제5항 — 위헌결정으로 인한 재심 청구의 형사절차 준용

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-CCA-47-5-REQUEST, RULE-CCA-47-4, RULE-CPA-423
- 준용 대상 RULE-CPA-423 · 대체할 요건 retrialBasis · 전개 규칙 RULE-CCA-47-5-FORUM
- 적용 기준 retrialRequestDate · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5-REQUEST의 지지 경로로 성립한 판단 (제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial)) 그리고 (RULE-CCA-47-4의 지지 경로로 성립한 판단 (제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction)) 또는 법률 판단 제4항의 청구사유 인정과 별도로 이 청구가 제5항의 절차상 심사 대상임 (CCA-SLOT-47-5-PROCEDURE · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 criminal_retrial_procedure_applies(conviction, retrial)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial) · 도출 후보 RULE-CCA-47-5-REQUEST · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction) · 도출 후보 RULE-CCA-47-4 · 외부 전제 불허
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [openForPlane2] 준용한다 → 제4항의 사유가 성립하거나 해당 청구의 절차상 포섭을 별도로 확인한 때에 관할 규정을 준용함 (청구사유 부정만으로 관할을 부정하지 않으며 청구 사실만으로 특별 절차의 적용을 단정하지 않음)
- 대조 항목 ‘제4항의 재심’ → `/pre/args/1/args/1/args/0` = `CCA-SLOT-47-5-PROCEDURE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/conclusions/0/args/0` = `criminal_retrial_procedure_applies` · 검토 대기

## RULE-CCA-47-5-DISMISS · 제47조 제5항 — 이유 없는 청구의 기각결정 의무에 관한 규정 준용

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CCA-47-5-FORUM, RULE-CPA-434-1
- 준용 대상 RULE-CPA-434-1 · 대체할 요건 forum · 전개 규칙 RULE-CCA-47-5-DISMISS-APPLIED
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 RULE-CCA-47-5-FORUM의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial))
- 예외 없음
- 도출 제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CCA-47-5-FORUM · 외부 전제 불허
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 대조 항목 ‘준용한다’ → `/pre/args/0` = `RULE-CCA-47-5-FORUM` · 검토 대기
- 대조 항목 ‘형사소송법’ → `/mutatis/targetRuleId` = `RULE-CPA-434-1` · 검토 대기

## RULE-CCA-47-5-REPEAT · 제47조 제5항 — 동일한 이유의 재청구 제한에 관한 규정 준용

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CCA-47-5-FORUM, RULE-CPA-434-2
- 준용 대상 RULE-CPA-434-2 · 대체할 요건 forum · 전개 규칙 RULE-CCA-47-5-REPEAT-APPLIED
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 RULE-CCA-47-5-FORUM의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial))
- 예외 없음
- 도출 제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CCA-47-5-FORUM · 외부 전제 불허
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 대조 항목 ‘준용한다’ → `/pre/args/0` = `RULE-CCA-47-5-FORUM` · 검토 대기
- 대조 항목 ‘형사소송법’ → `/mutatis/targetRuleId` = `RULE-CPA-434-2` · 검토 대기

## RULE-CCA-47-5-FORUM · 제47조 제5항 — 위헌결정으로 인한 재심 청구의 형사절차 준용 (준용 전개)

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-CPA-423, RULE-CCA-47-5
- 적용 기준 retrialRequestDate · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5의 지지 경로로 성립한 판단 (제도적 사실 criminal_retrial_procedure_applies(conviction, retrial)) 그리고 (해당 재심 대상 원판결을 한 법원임 (isOriginalJudgmentCourt) 그리고 retrialRequestDate ≤ 평가일))
- 예외 없음
- 도출 제도적 사실 retrial_original_court(conviction, originalCourt, retrial)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 criminal_retrial_procedure_applies(conviction, retrial) · 도출 후보 RULE-CCA-47-5 · 외부 전제 불허
- 원규칙 RULE-CPA-423
- 준용을 정한 규칙 RULE-CCA-47-5 · 원문 CCA-ART-47-5 · 판본 기준 retrialRequestDate · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [openForPlane2] 준용한다 → 제4항의 사유가 성립하거나 해당 청구의 절차상 포섭을 별도로 확인한 때에 관할 규정을 준용함 (청구사유 부정만으로 관할을 부정하지 않으며 청구 사실만으로 특별 절차의 적용을 단정하지 않음)
- 준용한 원규칙 RULE-CPA-423 · 원문 CPA-ART-423 · 판본 기준 retrialRequestDate · 형사 엄격해석 · 열거 방식 미분류
- 원형 요건 retrialBasis은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 원판결의 법원 → 해당 청구일을 기준으로 대상 판결과 심사할 법원의 일치 여부를 확인함 (청구의 당부 및 재심개시와 관할을 분리함)
- 대조 항목 ‘준용한다’ → `/conclusions/0/args/0` = `retrial_original_court` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-CPA-423` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CCA-47-5` · 검토 대기

## RULE-CCA-47-5-DISMISS-APPLIED · 제47조 제5항 — 이유 없는 청구의 기각결정 의무에 관한 규정 준용 (준용 전개)

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CPA-434-1, RULE-CCA-47-5-DISMISS
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5-DISMISS의 지지 경로로 성립한 판단 (제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial)) 그리고 (이 법원이 해당 재심청구의 이유에 관하여 결정할 단계에 있음 (retrialMeritsDecisionDue) 그리고 이 법원이 이 재심청구 전체에 이유가 없다고 인정함 (retrialCourtFoundNoReason)))
- 예외 없음
- 도출 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)
- 도출 지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 표준 지위 · 지위 청구권 · retrialApplicant → originalCourt · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 대립 지위 · 지위 자유 · originalCourt → retrialApplicant · 부작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial) · 도출 후보 RULE-CCA-47-5-DISMISS · 외부 전제 불허
- 원규칙 RULE-CPA-434-1
- 준용을 정한 규칙 RULE-CCA-47-5-DISMISS · 원문 CCA-ART-47-5 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 준용한 원규칙 RULE-CPA-434-1 · 원문 CPA-ART-434-1 · 판본 기준 asOf · 형사 엄격해석 · 열거 방식 미분류
- 원형 요건 forum은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 이유없다고 인정한 때 → 해당 청구 전체에 대한 법원의 판단을 별도 기록으로 확인함 (특정 재심사유의 부정·자료 누락·방식 위반으로 이유 없음을 추론하지 않음)
- 원형 해석 참고 [modelingAssumption] 결정으로 기각 → 청구인에 대한 법원의 기각결정 의무를 표시함 (의무의 발생만으로 실제 결정을 도출하지 않음)
- 대조 항목 ‘형사소송법’ → `/derivedFrom` = `RULE-CPA-434-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `retrialCourtFoundNoReason` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CCA-47-5-DISMISS` · 검토 대기

## RULE-CCA-47-5-REPEAT-APPLIED · 제47조 제5항 — 동일한 이유의 재청구 제한에 관한 규정 준용 (준용 전개)

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CPA-434-2, RULE-CCA-47-5-REPEAT
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5-REPEAT의 지지 경로로 성립한 판단 (제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial)) 그리고 (retrialRequestDate이(가) retrialDismissalDate 당일 또는 그 이전 그리고 (retrialDismissalDate ≤ 평가일 그리고 (이 청구에 대해 제434조 제1항의 기각결정이 실제 있었고 효력이 유지됨 (effectiveReasonDismissal) 그리고 법률 판단 이 판결에 대해 다시 주장하려는 이유가 기각결정에서 판단한 이유와 동일함 (CPA-SLOT-434-2-SAME · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial) · 도출 후보 RULE-CCA-47-5-REPEAT · 외부 전제 불허
- 원규칙 RULE-CPA-434-2
- 준용을 정한 규칙 RULE-CCA-47-5-REPEAT · 원문 CCA-ART-47-5 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 준용한 원규칙 RULE-CPA-434-2 · 원문 CPA-ART-434-2 · 판본 기준 retrialDismissalDate · 형사 엄격해석 · 열거 방식 미분류
- 원형 요건 forum은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 전항의 결정 → 이유 없다는 실제 기각결정의 존재·효력을 확인함 (재심청구 취하나 다른 사유의 기각은 이 경로에 포함하지 않음)
- 원형 해석 참고 [openForPlane2] 누구든지 동일한 이유 → 청구인의 동일성을 요구하지 않고 같은 판결에 대한 두 이유의 동일성을 근거와 이유가 있는 별도 법률 판단으로 받음 (기각결정의 존재만으로 새로운 이유나 사정 변경에까지 제한을 전파하지 않음)
- 대조 항목 ‘형사소송법’ → `/derivedFrom` = `RULE-CPA-434-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `CPA-SLOT-434-2-SAME` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CCA-47-5-REPEAT` · 검토 대기
