# 민법 취소와 대리의 표현 범위

## 원문과 적용 범위

[민법 법률 제21454호 시행본](https://www.law.go.kr/LSW/lsInfoP.do?ancYnChk=0&chrClsCd=010202&efYd=20260317&lsiSeq=284415)에서 취소와 대리에 관한 열 개 항·조를 [원문 기록](../../src/laws/statutes/civil_code/source_texts.json)에 고정했다. 시작일 2026-03-17은 이 판본의 적용 시작일이다. 이전 연혁과 경과 규정을 채우지 않았으므로 원행위와 도달이 모두 이 판본에 속하는 사건만 검토한다. 이전 판본의 취소권 규칙이 빠진 경우 제142조가 참조한 권능 경로는 미정이다. 다른 요건이 거짓이면 별도로 배제될 수 있다.

| 국가법령정보센터 조문 | [실행 규칙](../../lean/LexKernel/Laws/Statutes/CivilCode/Cancellation.lean)에서 확인하는 질문 |
|---|---|
| [제5조 제2항](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0005&lsiSeq=284415&urlMode=lsScJoRltInfoR)과 [제17조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0017&lsiSeq=284415&urlMode=lsScJoRltInfoR) | [미성년자의 동의 흠결](civil-capacity.md)이 있고 속임수에 의한 배제가 없는가. |
| [제109조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0109&lsiSeq=284415&urlMode=lsScJoRltInfoR) | 중요부분 착오인가. 표의자의 중과실로 인한 것인가. 착오 취소에 대해 보호되는 제삼자인가. |
| [제110조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0110&lsiSeq=284415&urlMode=lsScJoRltInfoR) | 사기·강박이 원인인가. 제삼자가 행한 경우 상대방이 알았거나 알 수 있었는가. 이 취소에 관해 선의인 제삼자인가. |
| [제140조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0140&lsiSeq=284415&urlMode=lsScJoRltInfoR) | 행사 당시 미성년자 등 원행위자, 대리인 또는 승계인에게 취소권이 있는가. |
| [제111조 제1항](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0111&lsiSeq=284415&urlMode=lsScJoRltInfoR)과 [제114조 제1항](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0114&lsiSeq=284415&urlMode=lsScJoRltInfoR) | 취소 표시가 도달했는가. [권한 내에서 현명한 대리인](../../lean/LexKernel/Laws/Statutes/CivilCode/Agency.lean)의 표시를 본인에게 귀속할 수 있는가. |
| [제142조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0142&lsiSeq=284415&urlMode=lsScJoRltInfoR)와 [제141조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0141&lsiSeq=284415&urlMode=lsScJoRltInfoR) | 권능을 가진 자가 확정된 상대방에게 행사했는가. 당사자 사이 원행위를 처음부터 무효로 보는가. 제한능력자인 원행위자가 받은 이익이 남아 있는가. |

## 한 행위에 여러 취소 원인이 있는 경우

[개념 선언](../../lean/LexKernel/Laws/Statutes/CivilCode/Concepts.lean)의 `rescission_ground`는 행위·원인·원문 ID를 구분한다. 제5조 제2항, 제109조 제1항과 제110조 제1항이 각각 기존의 취소 가능성 판단과 함께 이 관계를 생산한다. 제140조는 그중 하나 이상의 명명된 근거와 행사자의 지위 및 권능 존속을 확인한다. 공개 권능은 기존 `cancel_civil_act` 하나다.

| 원인 | 제142조의 행사 경로 | 이 경로로 검토하는 추가 효과 |
|---|---|---|
| 미성년자의 동의 흠결 | `RULE-CIVIL-142-MINOR` | 제141조 단서의 제한능력 |
| 착오 | `RULE-CIVIL-142-MISTAKE` | 제109조 제2항의 제삼자 보호 |
| 사기·강박 | `RULE-CIVIL-142-INDUCEMENT` | 제110조 제3항의 제삼자 보호 |

세 경로는 [행사일 평가](transitions.md)를 공유한다. `exerciseAt`으로 지정한 취소 표시 도달일에 제140조의 권능, 그 경로의 원인과 도달을 함께 확인한다. 대리 행사에는 제114조 제1항의 귀속이 필요하다. 각 결론은 원인과 출전 외에 행사자·상대방·도달 사건도 구별한다. `RULE-CIVIL-142`는 성공한 경로가 하나라도 있는지 판단한다. 제141조는 이 취소에 근거한다. 원인별 제삼자 보호는 취소와 해당 경로를 모두 요구한다. 도달 후 생긴 다른 원인이나 다른 생산자가 추가한 같은 명제로 그 경로를 대신할 수 없다.

`CIVIL_MINOR_CANCELLATION`은 18세인 본인이 4월 1일에 한 행위를 6월 15일에 취소하는 예다. 6월 30일의 기록에 6월 16일 이후부터 유효한 대리권 자료만 있으면 15일의 대리 행사는 확정되지 않는다. 당시에 유효했고 16일에 공개된 자료는 사용할 수 있다. 나이가 미입력이면 다른 증거 없이 성년으로 처리하지 않는다.

[사건 벡터](../../tests/vectors/civil_code.json)의 CIVIL_THIRD_PARTY_FRAUD에서 상대방은 사기를 몰랐으나 알 수 있었다. 취소가 도달한 6월 15일에는 당사자 사이 소급무효와 선의의 제삼자에 대한 대항 제한이 함께 성립한다. [반례 검사](../../tests/civil-cancellation.test.mjs)는 도달 전날, 원행위 전 도달, 상대방 인식 가능성 미상, 현명 누락, 원인별 선의가 다른 경우를 분리한다. 중과실은 상대방, 선의는 보호를 주장하는 자가 부담하도록 설정했다. 이는 절차 모형의 선택이다.

제110조 제2항의 참은 취소 제한이 해소됐다는 뜻이다. 제삼자 관여를 X, 상대방의 인식 또는 인식 가능성을 Y로 두면 식은 ¬X ∨ Y다. ¬X ∨ (X ∧ Y)로 쓰면 X가 미상이고 Y가 참일 때 미정으로 남는다. 행위자가 누구라도 이 제한을 통과하는 사건에서 불필요한 증명을 요구하는 오류를 반례 검사로 막았다.

제141조 단서는 소급무효와 별개로 상환의무를 심사한다. 원행위자가 제한능력자이고 이익을 받았으며 그 이익이 남았을 때 그 한도로 상환할 의무를 표시한다. 대리인이 취소한 경우에도 상환 주체는 제한능력자다. 제한능력은 독립된 관찰 또는 미성년을 이유로 성립한 취소로 확인한다. 이때 별도 입력 `declarantHadLimitedCapacity`가 거짓이어도 이미 성립한 미성년 경로는 남는다. 충돌은 제141조 단서 경로의 `evidenceReferences`와 `premises`에 각각 남으며 자동으로 해소하지 않는다. 현존이익의 가액과 다른 상환 근거는 계산하지 않는다.

## 제삼자와 대리인에 관한 입력

두 질문 모두 `slotInputs`에서 증거와 법률상 평가를 구분한다. 평가에는 `kind: "assessment"`와 참·거짓인 `value`, 근거 `basis`, 사건에 적용한 이유 `reason`을 적는다. 기존 증명 객체는 법률상 평가 자리에 넣을 수 없다. 평가를 생략하면 그 질문은 미정으로 남는다.

| 검토할 경로 | 증명할 사실 | 법률상 평가 |
|---|---|---|
| 제109조 제2항과 제110조 제3항 | 보호를 구하는 자의 후속 거래 등 관여 사실 `CIVIL-SLOT-THIRD-PARTY-FACTS` | 이 사람이 보호되는 제삼자인지 `CIVIL-SLOT-THIRD-PARTY` |
| 제114조 제1항과 제140조 | 행사자가 주장한 권한 수여 등 대리의 근거 사실 `CIVIL-SLOT-AGENCY-BASIS` | 이 취소까지 대리권 범위에 드는지 `CIVIL-SLOT-CANCELLATION-AUTHORITY` |

관여 사실은 보호를 구하는 자, 대리의 근거 사실은 취소를 주장하는 자에게 증명 부담을 배정했다. 문서 형식이나 특정한 거래 유형은 요구하지 않는다. 한 기록에서는 보호를 구하는 한 사람에 대해 제삼자 해당성 평가를 공통으로 쓰고, 선의는 취소 원인별로 증명한다. 사기나 강박을 한 자가 제삼자인지는 `thirdPartyInduced`로 따로 확인한다.

예를 들어 위임 사실이 증명돼도 대금 수령만을 위임했다고 법률상 평가하면 대리 취소 경로가 성립하지 않는다. 반대로 권한 범위 평가가 긍정이어도 근거 사실의 증명 부족을 보완하지 않는다. 본인과 승계인의 직접 행사에는 이 두 입력이 필요하지 않다. [취소 시나리오](../../tests/civil-cancellation.test.mjs)는 두 입력이 각각 누락되거나 행사일 이후부터 적용되는 경우를 검사한다.

## 반례로 본 한계

- 권능 보유, 행사, 법률효과는 별개다. 대리인이 권한 내에서 통지해도 현명이 빠지면 제114조 제1항의 귀속 경로는 실패한다. 제115조, 수동대리, 표현대리, 무권대리의 추인을 다루지 않으므로 이 실패만으로 본인이 구속되지 않는다고 결론 내릴 수 없다.
- 동일한 취소에 관해 당사자와 제삼자의 지위가 다르다. 단일 유효성 값으로 양쪽을 설명하면 보호받는 제삼자의 지위가 사라진다. 이 모형은 상대방 사이의 무효와 원인별 대항 제한을 나누지만 권리 이전 사슬, 취득 시점별 선의, 물권 귀속을 계산하지 않는다. 제삼자 보호 경로가 실패해도 대항 가능성이 도출되지 않는다.
- 소급무효는 도달 이후에 성립하는 제도적 판단이다. JSONL은 두 시점의 법률관계를 다시 계산하거나 제618조 등의 과거 결론을 철회하지 않는다. 월 단위 전이의 0개월은 익일이므로 동일 사건일을 양 끝에 둔 기간 검사로 도달 당일을 포함했다. 원행위와 도달의 같은 날 순서는 알 수 없다.
- 한 사건은 원행위 한 건, 사기·강박 행위자 한 명, 포괄적 취소 표시 한 건, 보호를 구하는 제삼자 한 명을 가정한다. 역할의 동일성, 중요부분, 대리권 범위와 선의는 입력에 의존한다. 추인과 취소권 소멸 기간은 `cancellationPowerPreserved`로 별도 확인한다. 원인별 선택적 행사나 소멸, 미성년자의 동의 흠결 외에 다른 제한능력에 따른 취소는 범위 밖이다. 이 모형의 실행 성공은 이러한 판단 자체의 정당성을 입증하지 않는다.

## 민법 제141조의 효력 기준일 조회

[회귀 검사](../../tests/civil-retroactivity.test.mjs)는 취소 표시의 도달 전후 기록을 사용한다. 같은 4월 1일의 당사자 사이 법률관계를 묻더라도 도달 전 기록으로는 취소에 따른 소급무효가 성립하지 않는다. 도달 후 요건이 확인된 기록으로는 원행위 당일부터 소급무효 경로가 적용된다. 다음 필드를 사건에 추가한다.

    "effectQuery": {"legalDate":"2026-04-01","person":"declarant","objectId":"civilAct","jurisdiction":"KR"}

[조회 결과](transitions.md)의 적용 범위에는 표의자와 상대방만 들어간다. 보호받는 제삼자의 지위와 상환 의무는 별도 규칙에서 확인해야 한다.

`grounding.profile`이 `capacity`이면 위 조회의 `person`과 `objectId`에는 사건에서 지정한 식별자를 쓴다. 예컨대 표의자 A, 상대방 B, 원행위 N이면 A 또는 B에 대해 N을 조회한다. 이때 `declarant`와 `civilAct`는 그 문자열 자체가 해당 식별자일 때만 일치한다. `scopedEffect.spec`에도 같은 두 사람과 원행위가 표시된다. 도달 사건과 원행위일은 기존 시간표의 키로 조회하며 취소권 행사자라는 사정만으로 적용 대상을 늘리지 않는다.

이 입력은 한 통의 표시에서 행사한 자격을 묻는다. 같은 사람에게 여러 지위가 있을 수 있지만 이 표시에서는 본인·승계인·대리인 중 하나만 긍정하고 나머지는 명시적으로 부정한다. 자격이 겹치면 어느 경로로도 효과를 인정하지 않고, 다른 자격 여부가 미정이면 이를 부정으로 간주하지 않는다. 복수 자격의 별도 표시는 사건을 분리한다.

단일 사건을 `capacity`로 구체화하면 [프로필의 동일인 조건](../../lean/LexKernel/Laws/Profiles.lean)에 따라 기록에 보이는 `cancellerIsDeclarant`의 적극적 주장(`true` 또는 `proved`)과 두 인물의 ID를 함께 확인한다. 예를 들어 원행위자 `declarant`가 A이고 통지자 `canceller`가 X인데 X가 A 본인으로 표시했다고 주장하면 입력 오류다. 증명도를 비교하기 전의 입력 검사이므로 낮은 증명도로도 이 불일치를 우회할 수 없다. 이는 취소의 효력에 관한 판단을 내리기 전 단계다.

두 ID가 같아도 본인 자격을 추가하지 않는다. 자료의 누락이나 미증명 역시 그대로 보존한다. 통지자 X가 본인 자격을 명시적으로 부정한 경우 대리·승계는 각자의 요건에 따라 평가한다. 다른 프로필이나 구체화하지 않은 사건에 이 연결을 유추하지 않는다. ID는 한 사건 안에서 인물을 일관되게 식별한다는 전제를 두며 별명이나 신분 기록을 대조하는 기능은 없다. Lean에서 `Grounding.specialize`를 직접 호출할 때는 심사할 조건을 `links`로 넘긴다. 등록 법령의 평가에서는 `Laws.partyConstraints`를 사용한다.

제110조 제2항의 `counterpartyKnewInducement`는 상대방이 실제로 알았는지에 관한 증거다. 상대방이 알 수 있었는지는 `CIVIL-SLOT-COULD-KNOW-FACTS`와 `CIVIL-SLOT-COULD-KNOW-ASSESSMENT`에서 평가한다. 보호를 구하는 제삼자의 선의는 별개의 사람과 쟁점에 관한 슬롯이다.
