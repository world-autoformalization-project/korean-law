# 원문 보관과 법령 선언

계층별 `source_texts.json`은 원문, 식별자, 효력 구간, SHA-256을 보관합니다. 원문을 읽는 책임은 Rust에 있습니다. [Lean 법령 목록](../../lean/LexKernel/Laws/Registry.lean)이 형식화된 규칙과 위임을 연결합니다. [주택임대차 예시](../../lean/LexKernel/Laws/Statutes/HousingLease)는 출처, 슬롯, 산식, 조문군을 나눕니다.

법령을 확장할 때 [7단계 절차](../../docs/LAW_PORTING_PROCEDURE.md)를 따릅니다. 금액·날짜·준용은 공통 표현식으로 작성합니다. 법령에서 구체 해석 플러그인이나 파일 입출력을 호출하지 않습니다.

행정기본법의 원시무효와 행정소송법상 [기속 범위 및 기간 특례](../../docs/semantics/administrative-judgments.md)는 증거 등급으로 결정하지 않습니다.

주택임대차 시행령 제11조의 지역별 보증금 기준은 버전별 독립 판단 `decree_threshold_met`입니다. 모법 제8조와 시행령 제10조는 이를 참조합니다. 대항요건과 후속 임차인 배제 여부는 금액 기준의 진릿값을 바꾸지 않습니다.

헌법재판소법 제47조의 형벌 관련성, 효력 상실 범위와 절차 적용 여부는 [독립된 법률 판단](../../docs/semantics/constitutional-review.md)으로 남습니다.

[해지 전이](../../lean/LexKernel/Laws/Statutes/HousingLease/Termination.lean)는 통지 권능과 그 행사로 인한 종료를 분리합니다. 갱신요구일이 주어지면 준용 경로에서 그날보다 이른 도달은 제외합니다. 제4조 제2항과 제3조의3 제1항은 독립적으로 관찰된 종료와 이 전이의 결론을 함께 조회합니다.

시행령 제10조 제4항의 [공동생활 배분 단위](../../docs/semantics/relations.md)는 동일 주택 안에서 임차인 또는 공동생활 집단 식별자로 묶습니다. 동일한 주소만으로 공동생활을 추정하지 않습니다.

조례 상한의 `0`은 증액 한도가 0이라는 입력입니다. `null`은 조례 부재를, 생략은 자료 미확정을 뜻합니다. [경계 검사](../../tests/kernel.test.mjs)에서 금액 경로와 비율 경로를 대조합니다.

[민법상 취소와 대리](../../docs/semantics/civil-cancellation.md)는 취소권, 표시의 도달, 당사자 사이의 소급무효와 제삼자 보호를 따로 검사한다.

[형사법](../../docs/semantics/criminal-proof.md)은 불처벌 근거, 증거에 의한 사실인정과 증명 부족에 따른 무죄 선고 의무를 구분한다. 정당방위에서 침해 시점은 증거로 확인하고 침해의 부당성과 방위의 상당성은 별개의 법률 판단으로 받는다.
[재심청구의 관할과 기각](../../docs/semantics/constitutional-review.md)은 청구사유, 원판결 법원의 관할, 기각결정 의무와 동일한 이유의 재청구 제한을 각각 확인한다. 직접 적용과 준용 모두 실제 기각결정과 이유의 동일성에 관한 법률 판단을 따로 받는다.

[헌법 제49조](../../docs/semantics/assembly-vote.md)는 동일한 명부로 출석정족수와 찬성정족수를 각각 계산하고 가부동수를 구별한다.

[민법상 상속과 대습](../../docs/semantics/succession.md)은 상속인별 가중치와 피대습자 몫 안에서의 분배를 분리한다.

제141조의 소급무효는 [기록 시점에 따른 효력 조회](../../docs/semantics/civil-cancellation.md)로 당사자 사이에 한해 확인한다.

[민법상 성년과 미성년자 동의](../../docs/semantics/civil-capacity.md)는 행위일별 제4조 연혁과 제5조·제6조·제17조·제826조의2를 조합한다.

[혈족과 촌수](../../docs/semantics/kinship.md)는 민법 제768조와 제770조를 유한 친자관계에 적용한다.

[민법 부칙 제10429호](../../docs/semantics/guardianship-transition.md)는 구 선고의 효력 상실과 경과조치를 다룬다.

[대습상속분](../../docs/semantics/succession.md)은 피대습자 한 사람의 몫 안에서 단독 대습과 공동 배분을 구분한다.

[개념과 관계](../../docs/semantics/vocabulary.md)의 역할과 타입은 각 영역의 Concepts.lean에서 관리한다. 새로운 법적 판단을 도입하기 전 동일한 역할과 의미를 가진 기존 서명이 있는지 확인한다.

[민법상 취소](../../docs/semantics/civil-cancellation.md)는 공통 취소권과 각각의 원인에 의한 행사를 구별한다.

[민법 부칙 제21454호 제2조](../../docs/semantics/succession.md)는 시행 전 상속의 상속권 상실 부분을 별도 경로로 선택한다.

[헌법상 입법·탄핵](../../docs/semantics/constitutional-institutions.md)은 기관의 권한과 개별 행사, 정족수와 실제 결정을 구별한다.

[미성년자의 처분](../../docs/semantics/civil-capacity.md)에서 처분 허락 사실과 허락 범위 판단은 별도 입력이다.

[형사법의 전제](../../docs/semantics/criminal-proof.md)에서 범죄사실의 증명과 그 사실의 법적 평가를 따로 취급한다.

[주택임대차의 입력 구분](../../docs/semantics/housing-context.md)은 등기 당사자, 연체의 시기, 증액과 감액의 평가를 분리한다.

헌법 제53조와 제111조의 개별 행사는 제71조의 권한대행 및 소추 대상자와의 동일성을 확인한다. 제65조 제3항의 정지 기산에는 [국회법 제134조 제2항](../../lean/LexKernel/Laws/Statutes/NationalAssemblyAct.lean)의 송달 판단이 필요하므로 두 패키지를 함께 불러온다.
의장의 정본·등본 송달 의무와 임명권자의 사직원 접수·해임 금지 발생은 같은 조의 독립 경로로 둔다.

[도로점용허가](../../docs/semantics/road-delegation.md)는 위임 법률의 제정, 대통령령 공포·시행 및 도로관리청의 처분을 각각 별도 사건으로 평가한다.

[민사소송법](../../docs/semantics/civil-procedure.md)은 추후보완, 상소에 따른 확정 장애, 주문과 상계의 효력 범위, 효력이 미치는 사람을 구분하고 가집행 선고에 주관적 범위를 준용한다.

[행정처분과 취소소송](../../docs/semantics/administrative-remedies.md)은 처분의 통용과 무효, 재결 전치, 제소기간 기산 전과 말일 도과, 제소일의 기간 준수를 구분한다.
[행정심판 전치 예외](../../lean/LexKernel/Laws/Statutes/Administration/Review.lean)는 재결 대기와 심판청구 자체의 생략을 나누어 각 사유의 소명을 확인한다.
[당사자소송의 제소기간](../../docs/semantics/administrative-remedies.md#당사자소송의-별도-제소기간)은 그 소송에 적용할 법정 기간이 별도로 확인된 때에만 불변기간으로 판단한다.

[취소판결과 집행정지의 효력](../../docs/semantics/administrative-judgments.md)은 확정일 판본에서 취소 부분을 확인한다. 판본 공백과 취소 부존재를 구별하고 집행정지에 따른 행정청 기속, 제3자 효력, 취소판결에 따른 재처분과 제3자 재심을 따로 추적한다.

[위헌결정과 재심](../../docs/semantics/constitutional-review.md)은 기관 기속과 규범 효력을 구별한다. 제한 소급의 기간과 유죄판결이 겹칠 수 있어도 개별 판결에 적용되는지를 따로 확인한 뒤 청구사유와 관할을 판단한다.
