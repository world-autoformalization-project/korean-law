# 법률 검토가 필요한 규칙

저장소 루트에서 아래 명령으로 원문·실행식·대조 항목·사례를 내보냅니다. [검토와 서명 절차](../rust/README.md#독립-검토용-비교표)를 참고하세요.

| 법령 | 조문 및 규칙 | 상태 | 비교표 내보내기 |
|---|---|---|---|
| [행정기본법](administrative_basic_act/backtranslation_audit.md) | 제15조 행정처분이 현재 유효한 것으로 통용되는지 여부 | pending | `node scripts/run.mjs review RULE-ADMIN-15 --export RULE-ADMIN-15.json` |
| [행정기본법](administrative_basic_act/backtranslation_audit.md) | 제15조 처분의 존재 및 기준일 도래 | pending | `node scripts/run.mjs review RULE-ADMIN-15-RECORD --export RULE-ADMIN-15-RECORD.json` |
| [행정기본법](administrative_basic_act/backtranslation_audit.md) | 제15조 무효인 처분의 처음부터 효력 불발생 | pending | `node scripts/run.mjs review RULE-ADMIN-15-VOID --export RULE-ADMIN-15-VOID.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제18조 제1항 다른 법률의 재결 전치 규정이 없는 경우의 직접 제소 | pending | `node scripts/run.mjs review RULE-AL-18-1 --export RULE-AL-18-1.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제18조 제2항 심판청구 후 재결을 기다리지 않아도 되는 경우 | pending | `node scripts/run.mjs review RULE-AL-18-2 --export RULE-AL-18-2.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제18조 제2항 제소 당시의 전치 예외 · 제18조 제2항 | pending | `node scripts/run.mjs review RULE-AL-18-2-FILED --export RULE-AL-18-2-FILED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제18조 제3항 심판청구 자체를 생략할 수 있는 경우 | pending | `node scripts/run.mjs review RULE-AL-18-3 --export RULE-AL-18-3.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제18조 제3항 제소 당시의 전치 예외 · 제18조 제3항 | pending | `node scripts/run.mjs review RULE-AL-18-3-FILED --export RULE-AL-18-3-FILED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제18조 제4항 필요적 전치의 예외사유에 관한 소명 기준 | pending | `node scripts/run.mjs review RULE-AL-18-4 --export RULE-AL-18-4.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제1항 안 날 또는 재결서 정본 송달일부터 90일 요건 | pending | `node scripts/run.mjs review RULE-AL-20-1 --export RULE-AL-20-1.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제1항 행정심판에 따른 취소소송 제소기간 기산 특례 | pending | `node scripts/run.mjs review RULE-AL-20-1-APPEAL --export RULE-AL-20-1-APPEAL.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제1항 조정 말일을 반영한 90일 도과 | pending | `node scripts/run.mjs review RULE-AL-20-1-ELAPSED --export RULE-AL-20-1-ELAPSED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제1항 일반 기산점인 처분 인지일보다 앞선 제소 기록 | pending | `node scripts/run.mjs review RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE --export RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제1항 취소소송 실제 제소일의 90일 도과 | pending | `node scripts/run.mjs review RULE-AL-20-1-FILED-LATE --export RULE-AL-20-1-FILED-LATE.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제1항 심판 특례상 90일 기산 전 | pending | `node scripts/run.mjs review RULE-AL-20-1-PENDING --export RULE-AL-20-1-PENDING.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제1항 일반 기산점인 처분 인지일 전 | pending | `node scripts/run.mjs review RULE-AL-20-1-UNAWARE --export RULE-AL-20-1-UNAWARE.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제2항 처분 또는 재결일부터 1년 요건과 정당한 사유 | pending | `node scripts/run.mjs review RULE-AL-20-2 --export RULE-AL-20-2.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제2항 정당한 사유와 독립된 1년 도과 | pending | `node scripts/run.mjs review RULE-AL-20-2-ELAPSED --export RULE-AL-20-2-ELAPSED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제2항 취소소송 제기 당시 두 기간 요건의 충족 | pending | `node scripts/run.mjs review RULE-AL-20-2-FILED --export RULE-AL-20-2-FILED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제2항 심판 특례상 1년 기산 전 | pending | `node scripts/run.mjs review RULE-AL-20-2-PENDING --export RULE-AL-20-2-PENDING.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제20조 제3항 취소소송의 90일 기간은 불변기간임 | pending | `node scripts/run.mjs review RULE-AL-20-3 --export RULE-AL-20-3.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제23조 제2항 해당 처분 부분에 관한 집행정지결정의 효력 확인 | pending | `node scripts/run.mjs review RULE-AL-23-2 --export RULE-AL-23-2.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제23조 제6항 집행정지결정에 대한 행정청 기속 규정의 준용 | pending | `node scripts/run.mjs review RULE-AL-23-6 --export RULE-AL-23-6.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제23조 제6항 집행정지결정에 대한 행정청 기속 규정의 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-23-6-APPLIED --export RULE-AL-23-6-APPLIED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제24조 제1항 해당 처분 부분에 관한 집행정지 취소결정의 효력 확인 | pending | `node scripts/run.mjs review RULE-AL-24-1 --export RULE-AL-24-1.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제1항 취소 확정판결의 제3자에 대한 효력 | pending | `node scripts/run.mjs review RULE-AL-29-1 --export RULE-AL-29-1.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제1항 취소 확정판결의 제3자에 대한 효력 | pending | `node scripts/run.mjs review RULE-AL-29-1-2017 --export RULE-AL-29-1-2017.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제1항 취소 확정판결이 미치는 처분 부분 | pending | `node scripts/run.mjs review RULE-AL-29-1-CANCEL --export RULE-AL-29-1-CANCEL.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제1항 취소 확정판결이 미치는 처분 부분 | pending | `node scripts/run.mjs review RULE-AL-29-1-CANCEL-2017 --export RULE-AL-29-1-CANCEL-2017.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제1항 취소 확정판결 자체의 제3자 효력 확인 | pending | `node scripts/run.mjs review RULE-AL-29-1-DIRECT --export RULE-AL-29-1-DIRECT.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제1항 취소 확정판결 자체의 제3자 효력 확인 | pending | `node scripts/run.mjs review RULE-AL-29-1-DIRECT-2017 --export RULE-AL-29-1-DIRECT-2017.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제24조 집행정지 취소결정의 제3자 효력 준용 | pending | `node scripts/run.mjs review RULE-AL-29-2-LIFT --export RULE-AL-29-2-LIFT.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제24조 집행정지 취소결정의 제3자 효력 준용 | pending | `node scripts/run.mjs review RULE-AL-29-2-LIFT-2017 --export RULE-AL-29-2-LIFT-2017.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제24조 집행정지 취소결정의 제3자 효력 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-29-2-LIFT-2017-APPLIED --export RULE-AL-29-2-LIFT-2017-APPLIED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제24조 집행정지 취소결정의 제3자 효력 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-29-2-LIFT-APPLIED --export RULE-AL-29-2-LIFT-APPLIED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제23조 집행정지결정의 제3자 효력 준용 | pending | `node scripts/run.mjs review RULE-AL-29-2-STAY --export RULE-AL-29-2-STAY.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제23조 집행정지결정의 제3자 효력 준용 | pending | `node scripts/run.mjs review RULE-AL-29-2-STAY-2017 --export RULE-AL-29-2-STAY-2017.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제23조 집행정지결정의 제3자 효력 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-29-2-STAY-2017-APPLIED --export RULE-AL-29-2-STAY-2017-APPLIED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제29조 제2항 제23조 집행정지결정의 제3자 효력 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-29-2-STAY-APPLIED --export RULE-AL-29-2-STAY-APPLIED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제1항 해당 취소 사건에 관하여 기속되는 행정청 | pending | `node scripts/run.mjs review RULE-AL-30-1 --export RULE-AL-30-1.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제1항 후속 처분 당시 취소판결로 기속되는 행정청 | pending | `node scripts/run.mjs review RULE-AL-30-1-AT-ACT --export RULE-AL-30-1-AT-ACT.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제1항 후속 처분의 해당 사유와 취소판결의 기속력 저촉 | pending | `node scripts/run.mjs review RULE-AL-30-1-CONFLICT --export RULE-AL-30-1-CONFLICT.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제2항 신청에 대한 거부처분 취소의 재처분 근거 | pending | `node scripts/run.mjs review RULE-AL-30-2 --export RULE-AL-30-2.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제2항 재처분 사안에서 해당 처분청의 권한 확인 | pending | `node scripts/run.mjs review RULE-AL-30-2-AUTHORITY --export RULE-AL-30-2-AUTHORITY.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제2항 처분청의 이전 신청에 대한 재처분의무 | pending | `node scripts/run.mjs review RULE-AL-30-2-DUTY --export RULE-AL-30-2-DUTY.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제2항 판결 취지에 따른 이전 신청의 실제 재처분 | pending | `node scripts/run.mjs review RULE-AL-30-2-PERFORM --export RULE-AL-30-2-PERFORM.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제3항 신청에 따른 처분이 절차 위법으로 취소된 경우의 준용 | pending | `node scripts/run.mjs review RULE-AL-30-3 --export RULE-AL-30-3.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제30조 제3항 신청에 따른 처분이 절차 위법으로 취소된 경우의 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-30-3-APPLIED --export RULE-AL-30-3-APPLIED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제31조 제1항 소송에 참가하지 못한 제3자의 재심사유 | pending | `node scripts/run.mjs review RULE-AL-31-1 --export RULE-AL-31-1.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제31조 제1항 해당 확정판결에 대한 제3자의 기간 내 재심청구 가능 | pending | `node scripts/run.mjs review RULE-AL-31-1-POWER --export RULE-AL-31-1-POWER.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제31조 제2항 제3자 재심의 인지 후 30일 또는 국외 60일과 확정 후 1년 | pending | `node scripts/run.mjs review RULE-AL-31-2 --export RULE-AL-31-2.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제31조 제2항 제3자의 재심청구 당시 재심사유와 두 기간 확인 | pending | `node scripts/run.mjs review RULE-AL-31-2-FILED --export RULE-AL-31-2-FILED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제31조 제2항 제3자 재심의 실제 청구일에 이미 지난 불변기간 | pending | `node scripts/run.mjs review RULE-AL-31-2-FILED-LATE --export RULE-AL-31-2-FILED-LATE.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제31조 제3항 제3자 재심 두 기간의 불변기간 성질 | pending | `node scripts/run.mjs review RULE-AL-31-3 --export RULE-AL-31-3.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제41조 당사자소송에 관하여 법령으로 정해진 제소기간의 불변기간 성질 | pending | `node scripts/run.mjs review RULE-AL-41 --export RULE-AL-41.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제5조 국외에서의 소송행위추완에 대한 30일 적용 | pending | `node scripts/run.mjs review RULE-AL-5-CURE --export RULE-AL-5-CURE.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제5조 국외 제3자 재심청구의 인지 후 60일 | pending | `node scripts/run.mjs review RULE-AL-5-PERIOD --export RULE-AL-5-PERIOD.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제5조 국외에서의 제3자 재심청구에 대한 특례 적용 | pending | `node scripts/run.mjs review RULE-AL-5-RETRIAL --export RULE-AL-5-RETRIAL.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제8조 제2항 행정소송 불변기간 도과와 추후보완 규정의 준용 범위 | pending | `node scripts/run.mjs review RULE-AL-8-2-BASIS --export RULE-AL-8-2-BASIS.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제8조 제2항 행정소송 추후보완 기간을 대입한 민사소송법 제173조 제1항의 준용 | pending | `node scripts/run.mjs review RULE-AL-8-2-CURE --export RULE-AL-8-2-CURE.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제8조 제2항 행정소송 추후보완 기간을 대입한 민사소송법 제173조 제1항의 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-8-2-CURE-APPLIED --export RULE-AL-8-2-CURE-APPLIED.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제8조 제2항 행정소송 추후보완 기간에 대한 민사소송법 제173조 제2항의 준용 | pending | `node scripts/run.mjs review RULE-AL-8-2-EXCLUSION --export RULE-AL-8-2-EXCLUSION.json` |
| [행정소송법](administrative_litigation_act/backtranslation_audit.md) | 제8조 제2항 행정소송 추후보완 기간에 대한 민사소송법 제173조 제2항의 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-AL-8-2-EXCLUSION-APPLIED --export RULE-AL-8-2-EXCLUSION-APPLIED.json` |
| [형법](criminal_act/backtranslation_audit.md) | 제13조(고의) 성립요소인 사실을 인식하지 못한 행위의 불처벌 | pending | `node scripts/run.mjs review RULE-CA-13 --export RULE-CA-13.json` |
| [형법](criminal_act/backtranslation_audit.md) | 제14조(과실) 과실에 의한 불인식과 특별규정 요건의 충족 | pending | `node scripts/run.mjs review RULE-CA-14 --export RULE-CA-14.json` |
| [형법](criminal_act/backtranslation_audit.md) | 제21조 제1항 자기 또는 타인의 법익을 위한 정당방위 | pending | `node scripts/run.mjs review RULE-CA-21-1 --export RULE-CA-21-1.json` |
| [형법](criminal_act/backtranslation_audit.md) | 제9조(형사미성년자) 형사미성년자의 행위에 대한 불처벌 | pending | `node scripts/run.mjs review RULE-CA-9 --export RULE-CA-9.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제1항 위헌결정의 기관 기속 | pending | `node scripts/run.mjs review RULE-CCA-47-1 --export RULE-CCA-47-1.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제2항 위헌결정일로부터의 효력 상실 | pending | `node scripts/run.mjs review RULE-CCA-47-2 --export RULE-CCA-47-2.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제3항 형벌 조항의 효력 상실과 전부 소급 | pending | `node scripts/run.mjs review RULE-CCA-47-3 --export RULE-CCA-47-3.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제3항 종전 합헌결정 다음 날부터의 효력 상실 | pending | `node scripts/run.mjs review RULE-CCA-47-3-LIMIT --export RULE-CCA-47-3-LIMIT.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제4항 유죄 확정판결에 대한 재심 청구 가능성 | pending | `node scripts/run.mjs review RULE-CCA-47-4 --export RULE-CCA-47-4.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제4항 형벌 조항의 소급 실효와 유죄판결의 시간상 중복 가능성 | pending | `node scripts/run.mjs review RULE-CCA-47-4-SCOPE --export RULE-CCA-47-4-SCOPE.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제5항 위헌결정으로 인한 재심 청구의 형사절차 준용 | pending | `node scripts/run.mjs review RULE-CCA-47-5 --export RULE-CCA-47-5.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제5항 이유 없는 청구의 기각결정 의무에 관한 규정 준용 | pending | `node scripts/run.mjs review RULE-CCA-47-5-DISMISS --export RULE-CCA-47-5-DISMISS.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제5항 이유 없는 청구의 기각결정 의무에 관한 규정 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-CCA-47-5-DISMISS-APPLIED --export RULE-CCA-47-5-DISMISS-APPLIED.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제5항 위헌결정으로 인한 재심 청구의 형사절차 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-CCA-47-5-FORUM --export RULE-CCA-47-5-FORUM.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제5항 동일한 이유의 재청구 제한에 관한 규정 준용 | pending | `node scripts/run.mjs review RULE-CCA-47-5-REPEAT --export RULE-CCA-47-5-REPEAT.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제5항 동일한 이유의 재청구 제한에 관한 규정 준용 (준용 전개) | pending | `node scripts/run.mjs review RULE-CCA-47-5-REPEAT-APPLIED --export RULE-CCA-47-5-REPEAT-APPLIED.json` |
| [헌법재판소법](constitutional_court_act/backtranslation_audit.md) | 제47조 제5항 위헌결정과 해당 유죄판결을 특정한 실제 재심청구 | pending | `node scripts/run.mjs review RULE-CCA-47-5-REQUEST --export RULE-CCA-47-5-REQUEST.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1001조 (대습상속) 상속할 직계비속 또는 형제자매의 순위를 갈음하는 직계비속 | pending | `node scripts/run.mjs review RULE-CIVIL-1001 --export RULE-CIVIL-1001.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1001조 (대습상속) 부칙에 따라 상속권 상실자의 순위를 갈음하는 직계비속 | pending | `node scripts/run.mjs review RULE-CIVIL-1001-LOSS-PRIOR --export RULE-CIVIL-1001-LOSS-PRIOR.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1003조 제2항 (배우자의 상속순위) 상속개시 전 사망한 피대습자의 배우자 자격 | pending | `node scripts/run.mjs review RULE-CIVIL-1003-2 --export RULE-CIVIL-1003-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1009조 제1항 (법정상속분) 배우자 가산이 없는 동순위 공동상속인의 균분 | pending | `node scripts/run.mjs review RULE-CIVIL-1009-1 --export RULE-CIVIL-1009-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1009조 제2항 (법정상속분) 직계비속 또는 직계존속과 공동상속하는 배우자의 가산 | pending | `node scripts/run.mjs review RULE-CIVIL-1009-2 --export RULE-CIVIL-1009-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1010조 제1항 (대습상속분) 피대습자 몫을 기준으로 하는 대습상속분 | pending | `node scripts/run.mjs review RULE-CIVIL-1010-1 --export RULE-CIVIL-1010-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1010조 제1항 (대습상속분) 시행 전 개시된 상속에서 상속권 상실자의 몫에 의한 배분 | pending | `node scripts/run.mjs review RULE-CIVIL-1010-1-LOSS-PRIOR --export RULE-CIVIL-1010-1-LOSS-PRIOR.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1010조 제1항 (대습상속분) 배우자 없이 단독으로 대습하는 직계비속의 몫 | pending | `node scripts/run.mjs review RULE-CIVIL-1010-1-SOLE --export RULE-CIVIL-1010-1-SOLE.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1010조 제1항 (대습상속분) 시행 전 상속에서 단독으로 대습하는 직계비속의 몫 | pending | `node scripts/run.mjs review RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR --export RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1010조 제2항 (대습상속분) 피대습자의 몫 안에서 직계비속 또는 배우자의 대습상속분 | pending | `node scripts/run.mjs review RULE-CIVIL-1010-2 --export RULE-CIVIL-1010-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제5편 제1장 제1010조 제2항 (대습상속분) 시행 전 상속에서 상속권 상실자의 직계비속 사이의 배분 | pending | `node scripts/run.mjs review RULE-CIVIL-1010-2-LOSS-PRIOR --export RULE-CIVIL-1010-2-LOSS-PRIOR.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제2절 제109조 제1항 (착오로 인한 의사표시) 중요부분의 착오와 중과실 제한 | pending | `node scripts/run.mjs review RULE-CIVIL-109-1 --export RULE-CIVIL-109-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제2절 제109조 제2항 (착오로 인한 의사표시) 착오 취소에 대한 선의의 제삼자 보호 | pending | `node scripts/run.mjs review RULE-CIVIL-109-2 --export RULE-CIVIL-109-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제2절 제110조 제1항 (사기, 강박에 의한 의사표시) 상대방 있는 의사표시의 사기·강박 취소원인 | pending | `node scripts/run.mjs review RULE-CIVIL-110-1 --export RULE-CIVIL-110-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제2절 제110조 제2항 (사기, 강박에 의한 의사표시) 제삼자 사기·강박에 관한 취소 제한의 통과 여부 | pending | `node scripts/run.mjs review RULE-CIVIL-110-2 --export RULE-CIVIL-110-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제2절 제110조 제3항 (사기, 강박에 의한 의사표시) 사기·강박 취소에 대한 선의의 제삼자 보호 | pending | `node scripts/run.mjs review RULE-CIVIL-110-3 --export RULE-CIVIL-110-3.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제2절 제111조 제1항 (의사표시의 효력발생시기) 취소 의사표시의 도달 | pending | `node scripts/run.mjs review RULE-CIVIL-111-1 --export RULE-CIVIL-111-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제3절 제114조 제1항 (대리행위의 효력) 대리인의 취소 의사표시가 직접 본인에게 미치는 효과 | pending | `node scripts/run.mjs review RULE-CIVIL-114-1 --export RULE-CIVIL-114-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제4절 제140조 (법률행위의 취소권자) 미성년자의 동의 흠결 또는 착오·사기·강박을 이유로 한 취소권자 | pending | `node scripts/run.mjs review RULE-CIVIL-140 --export RULE-CIVIL-140.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제4절 제141조 (취소의 효과) 취소된 법률행위의 당사자 사이 소급무효 | pending | `node scripts/run.mjs review RULE-CIVIL-141 --export RULE-CIVIL-141.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제4절 제141조 (취소의 효과) 제한능력자의 현존이익 한도 상환책임 | pending | `node scripts/run.mjs review RULE-CIVIL-141-RESTITUTION --export RULE-CIVIL-141-RESTITUTION.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제4절 제142조 (취소의 상대방) 확정된 상대방에 대한 취소권 행사 | pending | `node scripts/run.mjs review RULE-CIVIL-142 --export RULE-CIVIL-142.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제4절 제142조 (취소의 상대방) 사기·강박에 따른 취소권 행사 | pending | `node scripts/run.mjs review RULE-CIVIL-142-INDUCEMENT --export RULE-CIVIL-142-INDUCEMENT.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제4절 제142조 (취소의 상대방) 미성년자의 동의 흠결에 따른 취소권 행사 | pending | `node scripts/run.mjs review RULE-CIVIL-142-MINOR --export RULE-CIVIL-142-MINOR.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제5장 제4절 제142조 (취소의 상대방) 착오에 따른 취소권 행사 | pending | `node scripts/run.mjs review RULE-CIVIL-142-MISTAKE --export RULE-CIVIL-142-MISTAKE.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제2장 제1절 제17조 제1항 (제한능력자의 속임수) 미성년자의 행위능력에 관한 속임수 | pending | `node scripts/run.mjs review RULE-CIVIL-17-1 --export RULE-CIVIL-17-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제2장 제1절 제17조 제2항 (제한능력자의 속임수) 미성년자의 법정대리인 동의에 관한 속임수 | pending | `node scripts/run.mjs review RULE-CIVIL-17-2 --export RULE-CIVIL-17-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제2장 제1절 제4조(성년기) 성년기 도달의 종전 기준 | pending | `node scripts/run.mjs review RULE-CIVIL-4-1960 --export RULE-CIVIL-4-1960.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제2장 제1절 제4조(성년) 성년 도달 기준 | pending | `node scripts/run.mjs review RULE-CIVIL-4-2013 --export RULE-CIVIL-4-2013.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제2장 제1절 제5조 제1항 (미성년자의 능력) 미성년자 법률행위의 동의 요건 | pending | `node scripts/run.mjs review RULE-CIVIL-5-1 --export RULE-CIVIL-5-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제2장 제1절 제5조 제2항 (미성년자의 능력) 동의를 받지 않은 미성년자 행위의 취소 가능성 | pending | `node scripts/run.mjs review RULE-CIVIL-5-2 --export RULE-CIVIL-5-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제1편 제2장 제1절 제6조(처분을 허락한 재산) 처분 허락 범위 안의 독자 처분 | pending | `node scripts/run.mjs review RULE-CIVIL-6 --export RULE-CIVIL-6.json` |
| [민법](civil_code/backtranslation_audit.md) | 제3편 제2장 제7절 제618조 (임대차의 의의) 민법 일반 임대차의 의의 및 성립 효력 | pending | `node scripts/run.mjs review RULE-CIVIL-618 --export RULE-CIVIL-618.json` |
| [민법](civil_code/backtranslation_audit.md) | 제4편 제1장 제768조 (혈족의 정의) 직계 또는 방계 혈족의 성립 | pending | `node scripts/run.mjs review RULE-CIVIL-768 --export RULE-CIVIL-768.json` |
| [민법](civil_code/backtranslation_audit.md) | 제4편 제1장 제770조 제1항 (혈족의 촌수의 계산) 직계혈족의 촌수 확인 | pending | `node scripts/run.mjs review RULE-CIVIL-770-1 --export RULE-CIVIL-770-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 제4편 제1장 제770조 제2항 (혈족의 촌수의 계산) 방계혈족의 촌수 확인 | pending | `node scripts/run.mjs review RULE-CIVIL-770-2 --export RULE-CIVIL-770-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 제4편 제3장 제4절 제1관 제826조의2(성년의제) 혼인에 따른 성년의제 | pending | `node scripts/run.mjs review RULE-CIVIL-826_2 --export RULE-CIVIL-826_2.json` |
| [민법](civil_code/backtranslation_audit.md) | 부칙 <법률 제10429호, 2011. 3. 7.> 제1조 (시행일) 법률 제10429호 시행 | pending | `node scripts/run.mjs review RULE-CIVIL-ADD-10429-1 --export RULE-CIVIL-ADD-10429-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제1항 (금치산자 등에 관한 경과조치) 종전 금치산·한정치산 규정의 적용 | pending | `node scripts/run.mjs review RULE-CIVIL-ADD-10429-2-1 --export RULE-CIVIL-ADD-10429-2-1.json` |
| [민법](civil_code/backtranslation_audit.md) | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치) 종전 금치산·한정치산 선고의 장래 실효 | pending | `node scripts/run.mjs review RULE-CIVIL-ADD-10429-2-2 --export RULE-CIVIL-ADD-10429-2-2.json` |
| [민법](civil_code/backtranslation_audit.md) | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치, 5년 경과 시점) 시행일부터 5년 경과 | pending | `node scripts/run.mjs review RULE-CIVIL-ADD-10429-2-2-5Y --export RULE-CIVIL-ADD-10429-2-2-5Y.json` |
| [민법](civil_code/backtranslation_audit.md) | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치) 시행 후 최초 후견 개시 또는 임의후견감독인 선임 | pending | `node scripts/run.mjs review RULE-CIVIL-ADD-10429-2-2-EVENT --export RULE-CIVIL-ADD-10429-2-2-EVENT.json` |
| [민법](civil_code/backtranslation_audit.md) | 부칙 <법률 제21454호, 2026. 3. 17.> 제2조 (상속권 상실 선고 등에 관한 적용례) 시행 전 개시된 상속에 대한 상속권 상실 관련 개정규정의 적용 | pending | `node scripts/run.mjs review RULE-CIVIL-ADD-21454-2 --export RULE-CIVIL-ADD-21454-2.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제173조 제1항 불변기간을 놓친 당사자의 소송행위 추후보완 가능성 | pending | `node scripts/run.mjs review RULE-CIVPROC-173-1 --export RULE-CIVPROC-173-1.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제173조 제1항 추후보완의 장애 사유가 없어진 날의 도래 | pending | `node scripts/run.mjs review RULE-CIVPROC-173-1-START --export RULE-CIVPROC-173-1-START.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제173조 제2항 추후보완 기간에 대한 제172조 적용 배제 | pending | `node scripts/run.mjs review RULE-CIVPROC-173-2 --export RULE-CIVPROC-173-2.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제216조 제1항 확정판결의 주문에 포함된 판단 | pending | `node scripts/run.mjs review RULE-CIVPROC-216-1 --export RULE-CIVPROC-216-1.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제216조 제2항 상계로 대항한 금액 한도 내의 기판력 | pending | `node scripts/run.mjs review RULE-CIVPROC-216-2 --export RULE-CIVPROC-216-2.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제216조 제2항 상계 청구 조회액 전부에 관한 기판력의 객관적 범위 | pending | `node scripts/run.mjs review RULE-CIVPROC-216-2-FULL --export RULE-CIVPROC-216-2-FULL.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제216조 제1항 해당 후소의 사람과 쟁점 전부에 대한 기판력 확인 | pending | `node scripts/run.mjs review RULE-CIVPROC-216-BIND --export RULE-CIVPROC-216-BIND.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제1항 당사자·기준시점 후 승계인·목적물 소지자에 대한 효력 | pending | `node scripts/run.mjs review RULE-CIVPROC-218-1 --export RULE-CIVPROC-218-1.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제2항 승계사실 미진술에 따른 승계 시기의 추정 | pending | `node scripts/run.mjs review RULE-CIVPROC-218-2 --export RULE-CIVPROC-218-2.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제3항 다른 사람을 위한 소송의 그 다른 사람에 대한 효력 | pending | `node scripts/run.mjs review RULE-CIVPROC-218-3 --export RULE-CIVPROC-218-3.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제4항 이 사람에 대한 가집행 선고의 인적 효력 확인 | pending | `node scripts/run.mjs review RULE-CIVPROC-218-4 --export RULE-CIVPROC-218-4.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제4항 가집행 선고에 대한 준용 · 제218조 제1항 | pending | `node scripts/run.mjs review RULE-CIVPROC-218-4-1 --export RULE-CIVPROC-218-4-1.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제4항 가집행 선고에 대한 준용 · 제218조 제1항 (준용 전개) | pending | `node scripts/run.mjs review RULE-CIVPROC-218-4-1-APPLIED --export RULE-CIVPROC-218-4-1-APPLIED.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제4항 가집행 선고에 대한 준용 · 제218조 제2항 | pending | `node scripts/run.mjs review RULE-CIVPROC-218-4-2 --export RULE-CIVPROC-218-4-2.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제4항 가집행 선고에 대한 준용 · 제218조 제2항 (준용 전개) | pending | `node scripts/run.mjs review RULE-CIVPROC-218-4-2-APPLIED --export RULE-CIVPROC-218-4-2-APPLIED.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제4항 가집행 선고에 대한 준용 · 제218조 제3항 | pending | `node scripts/run.mjs review RULE-CIVPROC-218-4-3 --export RULE-CIVPROC-218-4-3.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제218조 제4항 가집행 선고에 대한 준용 · 제218조 제3항 (준용 전개) | pending | `node scripts/run.mjs review RULE-CIVPROC-218-4-3-APPLIED --export RULE-CIVPROC-218-4-3-APPLIED.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제498조 상소기간이 지난 민사판결 부분의 확정 확인 | pending | `node scripts/run.mjs review RULE-CIVPROC-498 --export RULE-CIVPROC-498.json` |
| [민사소송법](civil_procedure_act/backtranslation_audit.md) | 제498조 상소기간 또는 기간 내 적법한 상소에 따른 확정 차단 | pending | `node scripts/run.mjs review RULE-CIVPROC-498-BAR --export RULE-CIVPROC-498-BAR.json` |
| [형사소송법](criminal_procedure_act/backtranslation_audit.md) | 제307조 제1항 범죄사실 인정의 증거 기초 | pending | `node scripts/run.mjs review RULE-CPA-307-1 --export RULE-CPA-307-1.json` |
| [형사소송법](criminal_procedure_act/backtranslation_audit.md) | 제307조 제2항 합리적인 의심이 없는 정도의 범죄사실 증명 | pending | `node scripts/run.mjs review RULE-CPA-307-2 --export RULE-CPA-307-2.json` |
| [형사소송법](criminal_procedure_act/backtranslation_audit.md) | 제325조(무죄의 판결) 범죄 불성립 또는 범죄사실 증명 부족에 따른 무죄 선고 의무 | pending | `node scripts/run.mjs review RULE-CPA-325 --export RULE-CPA-325.json` |
| [형사소송법](criminal_procedure_act/backtranslation_audit.md) | 제423조 재심 청구의 관할 | pending | `node scripts/run.mjs review RULE-CPA-423 --export RULE-CPA-423.json` |
| [형사소송법](criminal_procedure_act/backtranslation_audit.md) | 제434조 제1항 재심청구 전체가 이유 없다고 인정한 법원의 기각결정 의무 | pending | `node scripts/run.mjs review RULE-CPA-434-1 --export RULE-CPA-434-1.json` |
| [형사소송법](criminal_procedure_act/backtranslation_audit.md) | 제434조 제2항 이유 없다는 기각결정 뒤 동일한 이유의 재심청구 제한 | pending | `node scripts/run.mjs review RULE-CPA-434-2 --export RULE-CPA-434-2.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제10조 편면적 강행규정 (임차인 불리 위법 약정 부분 무효) | pending | `node scripts/run.mjs review RULE-HL-10 --export RULE-HL-10.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제11조 명백한 일시사용 목적의 임대차 제외 | pending | `node scripts/run.mjs review RULE-HL-11 --export RULE-HL-11.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제2조 주거용 건물의 임대차에 대한 보호법 적용 | pending | `node scripts/run.mjs review RULE-HL-2 --export RULE-HL-2.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조 제1항 대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력) | pending | `node scripts/run.mjs review RULE-HL-3-1 --export RULE-HL-3-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조 제4항 양수인의 임대인 지위 당연 승계 (간주) | pending | `node scripts/run.mjs review RULE-HL-3-4 --export RULE-HL-3-4.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조의2 제2항 확정일자부 우선변제권 | pending | `node scripts/run.mjs review RULE-HL-3_2-2 --export RULE-HL-3_2-2.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조의3 제1항·제2항 임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준) | pending | `node scripts/run.mjs review RULE-HL-3_3-1-APPLY --export RULE-HL-3_3-1-APPLY.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조의3 제1항·제2항 관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항) | pending | `node scripts/run.mjs review RULE-HL-3_3-1-ORDER --export RULE-HL-3_3-1-ORDER.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조의3 제5항 임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문) | pending | `node scripts/run.mjs review RULE-HL-3_3-5-ACQUIRE --export RULE-HL-3_3-5-ACQUIRE.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조의3 제5항 임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서) | pending | `node scripts/run.mjs review RULE-HL-3_3-5-PRESERVE --export RULE-HL-3_3-5-PRESERVE.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제3조의3 제6항 임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항) | pending | `node scripts/run.mjs review RULE-HL-3_3-6 --export RULE-HL-3_3-6.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제4조 제1항 최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항) | pending | `node scripts/run.mjs review RULE-HL-4-1 --export RULE-HL-4-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제4조 제2항 임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항) | pending | `node scripts/run.mjs review RULE-HL-4-2 --export RULE-HL-4-2.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조 제1항·제3항 묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항) | pending | `node scripts/run.mjs review RULE-HL-6-1 --export RULE-HL-6-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조 제1항·제3항 (종전 규정) 종전 계약의 한 달 전 기한에 따른 묵시적 갱신 | pending | `node scripts/run.mjs review RULE-HL-6-1-PRIOR --export RULE-HL-6-1-PRIOR.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조 제1항·제3항 (종전 규정) 체결·갱신일 미상인 시행 전 만료 계약의 묵시적 갱신 | pending | `node scripts/run.mjs review RULE-HL-6-1-PRIOR-EXPIRY --export RULE-HL-6-1-PRIOR-EXPIRY.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조 제2항 묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항) | pending | `node scripts/run.mjs review RULE-HL-6-2 --export RULE-HL-6-2.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의2 제1항·제2항 묵시적 갱신 후 해지 효력 발생 | pending | `node scripts/run.mjs review RULE-HL-6_2-1 --export RULE-HL-6_2-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의2 제1항·제2항 묵시적 갱신 임차인의 계약해지 통지 권능 | pending | `node scripts/run.mjs review RULE-HL-6_2-NOTICE --export RULE-HL-6_2-NOTICE.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의3 제1항·제2항 적법한 계약갱신요구의 도달과 임대인의 거절 금지 | pending | `node scripts/run.mjs review RULE-HL-6_3-1 --export RULE-HL-6_3-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의3 제1항·제2항 해당 시점에 행사 가능한 1회 계약갱신요구권 | pending | `node scripts/run.mjs review RULE-HL-6_3-1-POWER --export RULE-HL-6_3-1-POWER.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의3 제1항·제2항 갱신요구에 따라 갱신된 임대차의 2년 존속기간 | pending | `node scripts/run.mjs review RULE-HL-6_3-2 --export RULE-HL-6_3-2.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의3 제4항 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항) | pending | `node scripts/run.mjs review RULE-HL-6_3-4 --export RULE-HL-6_3-4.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의3 제4항 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항) (준용 전개) | pending | `node scripts/run.mjs review RULE-HL-6_3-4-DERIVED --export RULE-HL-6_3-4-DERIVED.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의3 제5항·제6항 제3자 임대에 따른 손해배상 책임 | pending | `node scripts/run.mjs review RULE-HL-6_3-5 --export RULE-HL-6_3-5.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제6조의3 제5항·제6항 손해배상액 예정 합의 부재 시 법정 산정 | pending | `node scripts/run.mjs review RULE-HL-6_3-6 --export RULE-HL-6_3-6.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제7조 제1항·제2항 차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한) | pending | `node scripts/run.mjs review RULE-HL-7-1 --export RULE-HL-7-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제7조 제1항·제2항 차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용) | pending | `node scripts/run.mjs review RULE-HL-7-1-REDUCE --export RULE-HL-7-1-REDUCE.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 제8조 제1항·제3항 소액임차인 최우선변제권 (대통령령 위임 근거 조항) | pending | `node scripts/run.mjs review RULE-HL-8-1 --export RULE-HL-8-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 부칙 <법률 제17363호, 2020. 6. 9.> 제2조 (계약 갱신에 관한 적용례) 계약 체결·갱신 시점에 따른 두 달 전 통지기한 적용 | pending | `node scripts/run.mjs review RULE-HL-ADD-17363-2 --export RULE-HL-ADD-17363-2.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제1항 시행 당시 존속하던 임대차에 대한 갱신요구 및 차임 규정의 적용 | pending | `node scripts/run.mjs review RULE-HL-ADD-17470-2-1 --export RULE-HL-ADD-17470-2-1.json` |
| [주택임대차보호법](housing_lease/backtranslation_audit.md) | 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제2항 시행 전 갱신거절과 제3자 계약의 적용 제외 | pending | `node scripts/run.mjs review RULE-HL-ADD-17470-2-2 --export RULE-HL-ADD-17470-2-2.json` |
| [주택임대차보호법 시행령](housing_lease_decree/backtranslation_audit.md) | 제10조·제11조 (2021.5.11. 시행) 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준) | pending | `node scripts/run.mjs review RULE-HL-DEC-10-11-2021 --export RULE-HL-DEC-10-11-2021.json` |
| [주택임대차보호법 시행령](housing_lease_decree/backtranslation_audit.md) | 제10조·제11조 (2023.2.21. 시행) 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행) | pending | `node scripts/run.mjs review RULE-HL-DEC-10-11-2023 --export RULE-HL-DEC-10-11-2023.json` |
| [주택임대차보호법 시행령](housing_lease_decree/backtranslation_audit.md) | 제10조·제11조 (2021.5.11. 시행) 시행령 제11조 지역별 보증금 기준 충족 | pending | `node scripts/run.mjs review RULE-HL-DEC-11-2021 --export RULE-HL-DEC-11-2021.json` |
| [주택임대차보호법 시행령](housing_lease_decree/backtranslation_audit.md) | 제10조·제11조 (2023.2.21. 시행) 시행령 제11조 지역별 보증금 기준 충족 | pending | `node scripts/run.mjs review RULE-HL-DEC-11-2023 --export RULE-HL-DEC-11-2023.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제111조 제1항 소추된 사건의 헌법재판소 탄핵심판 관할 | pending | `node scripts/run.mjs review RULE-KR-111-1-2 --export RULE-KR-111-1-2.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제111조 제2항 법관 자격과 대통령 임명을 갖춘 재판관 9인의 구성 | pending | `node scripts/run.mjs review RULE-KR-111-2 --export RULE-KR-111-2.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제111조 제2항 헌법재판소 재판관에 대한 대통령의 임명 권능 | pending | `node scripts/run.mjs review RULE-KR-111-2-APPOINT --export RULE-KR-111-2-APPOINT.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제111조 제2항 재판관 임명일의 권능 행사 확인 | pending | `node scripts/run.mjs review RULE-KR-111-2-EXERCISE --export RULE-KR-111-2-EXERCISE.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제111조 제3항 헌법재판소 재판관 후보자의 자리별 선출·지명 요건 | pending | `node scripts/run.mjs review RULE-KR-111-3 --export RULE-KR-111-3.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제111조 제3항 국회 선출·대법원장 지명 재판관 후보자에 대한 임명 의무 | pending | `node scripts/run.mjs review RULE-KR-111-3-DUTY --export RULE-KR-111-3-DUTY.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제111조 제4항 국회 동의를 받은 재판관의 헌법재판소장 임명 권능 | pending | `node scripts/run.mjs review RULE-KR-111-4 --export RULE-KR-111-4.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제6장 헌법재판소 제113조 제1항 탄핵결정에 필요한 재판관 6인 이상의 찬성 | pending | `node scripts/run.mjs review RULE-KR-113-1 --export RULE-KR-113-1.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제49조 일반 의결의 출석의원 과반수 찬성 | pending | `node scripts/run.mjs review RULE-KR-49-PASS --export RULE-KR-49-PASS.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제49조 일반 의결의 재적의원 과반수 출석 | pending | `node scripts/run.mjs review RULE-KR-49-QUORUM --export RULE-KR-49-QUORUM.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제49조 일반 의결의 가부동수 부결 의제 | pending | `node scripts/run.mjs review RULE-KR-49-TIE --export RULE-KR-49-TIE.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제1항 국회의 일반 의결을 거쳐 정부에 이송된 법률안의 공포 원칙 | pending | `node scripts/run.mjs review RULE-KR-53-1 --export RULE-KR-53-1.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제1항 최초 기한 내 대통령의 법률안 공포 | pending | `node scripts/run.mjs review RULE-KR-53-1-PUBLISH --export RULE-KR-53-1-PUBLISH.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제2항 이의서를 붙인 환부와 재의 요구 | pending | `node scripts/run.mjs review RULE-KR-53-2 --export RULE-KR-53-2.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제2항 이의 있는 법률안 전부의 재의 요구 권능 | pending | `node scripts/run.mjs review RULE-KR-53-2-POWER --export RULE-KR-53-2-POWER.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제3항 일부 또는 수정 재의 요구의 금지 | pending | `node scripts/run.mjs review RULE-KR-53-3 --export RULE-KR-53-3.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제4항 재의에서 원안 재의결로 법률 확정 | pending | `node scripts/run.mjs review RULE-KR-53-4 --export RULE-KR-53-4.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제4항 재의 요구에 따른 국회의 재의 의무 발생 | pending | `node scripts/run.mjs review RULE-KR-53-4-DUTY --export RULE-KR-53-4-DUTY.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제4항 환부된 법률안의 국회 재표결 | pending | `node scripts/run.mjs review RULE-KR-53-4-RECONSIDER --export RULE-KR-53-4-RECONSIDER.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제5항 대통령의 공포와 재의 요구 없이 기간이 지난 법률안의 확정 | pending | `node scripts/run.mjs review RULE-KR-53-5 --export RULE-KR-53-5.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제6항 재의결 또는 부작위로 확정된 법률의 공포 의무 발생 | pending | `node scripts/run.mjs review RULE-KR-53-6 --export RULE-KR-53-6.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제6항 확정된 법률의 대통령 공포 | pending | `node scripts/run.mjs review RULE-KR-53-6-PUBLISH --export RULE-KR-53-6-PUBLISH.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제6항 5일의 공포 기한이 지난 뒤 국회의장의 공포 | pending | `node scripts/run.mjs review RULE-KR-53-6-SPEAKER --export RULE-KR-53-6-SPEAKER.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제6항 확정된 법률의 국회의장 공포 | pending | `node scripts/run.mjs review RULE-KR-53-6-SPEAKER-PUBLISH --export RULE-KR-53-6-SPEAKER-PUBLISH.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제53조 제7항 특별규정이 없는 공포 법률의 효력 발생 | pending | `node scripts/run.mjs review RULE-KR-53-7 --export RULE-KR-53-7.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제65조 제1항 국회의 탄핵소추 의결 권능 | pending | `node scripts/run.mjs review RULE-KR-65-1 --export RULE-KR-65-1.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제65조 제2항 탄핵소추안의 발의와 의결 정족수 충족 | pending | `node scripts/run.mjs review RULE-KR-65-2 --export RULE-KR-65-2.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제65조 제2항 실체적 소추 근거와 특별정족수가 확인된 의결 | pending | `node scripts/run.mjs review RULE-KR-65-2-EXERCISE --export RULE-KR-65-2-EXERCISE.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제65조 제3항 탄핵소추 의결 후 심판 전 권한행사의 정지 | pending | `node scripts/run.mjs review RULE-KR-65-3 --export RULE-KR-65-3.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제3장 국회 제65조 제4항 탄핵결정에 따른 파면과 민사·형사책임 불면제 | pending | `node scripts/run.mjs review RULE-KR-65-4 --export RULE-KR-65-4.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제4장 정부 제1절 대통령 제71조 대통령 권한대행의 개시와 순서 | pending | `node scripts/run.mjs review RULE-KR-71 --export RULE-KR-71.json` |
| [대한민국헌법](republic_of_korea/backtranslation_audit.md) | 제4장 정부 제75조 구체적으로 위임받은 사항에 대한 대통령령 발령 권능 | pending | `node scripts/run.mjs review RULE-KR-75 --export RULE-KR-75.json` |
| [국회법](national_assembly_act/backtranslation_audit.md) | 제11장 탄핵소추 제134조 제1항 탄핵소추 의결에 따른 국회의장의 소추의결서 정본·등본 송달 의무 발생 | pending | `node scripts/run.mjs review RULE-NA-134-1 --export RULE-NA-134-1.json` |
| [국회법](national_assembly_act/backtranslation_audit.md) | 제11장 탄핵소추 제134조 제2항 소추의결서 송달에 따른 권한행사 정지의 기산 | pending | `node scripts/run.mjs review RULE-NA-134-2 --export RULE-NA-134-2.json` |
| [국회법](national_assembly_act/backtranslation_audit.md) | 제11장 탄핵소추 제134조 제2항 송달에 따른 임명권자의 사직원 접수 금지와 해임 금지 발생 | pending | `node scripts/run.mjs review RULE-NA-134-2-PROHIBITIONS --export RULE-NA-134-2-PROHIBITIONS.json` |
| [법령 등 공포에 관한 법률](promulgation_act/backtranslation_audit.md) | 제13조 특별한 규정이 없는 대통령령의 시행 대기기간 경과 | pending | `node scripts/run.mjs review RULE-PROM-13 --export RULE-PROM-13.json` |
| [도로법](road_act/backtranslation_audit.md) | 제6장 도로의 점용 제61조 제1항 민간의 신규 점용신청에 대한 도로관리청의 허가 권능 | pending | `node scripts/run.mjs review RULE-ROAD-61-1 --export RULE-ROAD-61-1.json` |
| [도로법](road_act/backtranslation_audit.md) | 제6장 도로의 점용 제61조 제1항 신규 도로점용허가 처분의 행사 근거 | pending | `node scripts/run.mjs review RULE-ROAD-61-1-PERMIT --export RULE-ROAD-61-1-PERMIT.json` |
| [도로법](road_act/backtranslation_audit.md) | 제6장 도로의 점용 제61조 제3항 도로점용허가 대상 시설 종류에 관한 위임 | pending | `node scripts/run.mjs review RULE-ROAD-61-3 --export RULE-ROAD-61-3.json` |
| [도로법](road_act/backtranslation_audit.md) | 제6장 도로의 점용 제61조 제3항 위임받은 도로점용 대상 시설 종류에 관한 대통령령 공포 | pending | `node scripts/run.mjs review RULE-ROAD-61-3-ISSUE --export RULE-ROAD-61-3-ISSUE.json` |
| [도로법](road_act/backtranslation_audit.md) | 제6장 도로의 점용 제61조 제3항 도로점용 대상 시설 종류에 관한 위임명령의 일반 시행 경로 | pending | `node scripts/run.mjs review RULE-ROAD-61-3-START --export RULE-ROAD-61-3-START.json` |
| [도로법 시행령](road_act_decree/backtranslation_audit.md) | 제55조 본문 및 제1호 도로점용허가 대상 시설 중 제1호 해당 여부 | pending | `node scripts/run.mjs review RULE-ROAD-DEC-55-1 --export RULE-ROAD-DEC-55-1.json` |
