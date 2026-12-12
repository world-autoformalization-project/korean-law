# 원문 보관과 법령 선언

계층별 `source_texts.json`은 원문, 식별자, 효력 구간, SHA-256을 보관합니다. 원문을 읽는 책임은 Rust에 있습니다. [Lean 법령 목록](../../lean/LexKernel/Laws/Registry.lean)이 형식화된 규칙과 위임을 연결합니다. [주택임대차 예시](../../lean/LexKernel/Laws/Statutes/HousingLease)는 출처, 슬롯, 산식, 조문군을 나눕니다.

법령을 확장할 때 [7단계 절차](../../docs/LAW_PORTING_PROCEDURE.md)를 따릅니다. 금액·날짜·준용은 공통 표현식으로 작성합니다. 법령에서 구체 해석 플러그인이나 파일 입출력을 호출하지 않습니다.

주택임대차 시행령 제11조의 지역별 보증금 기준은 버전별 독립 판단 `decree_threshold_met`입니다. 모법 제8조와 시행령 제10조는 이를 참조합니다. 대항요건과 후속 임차인 배제 여부는 금액 기준의 진릿값을 바꾸지 않습니다.

[해지 전이](../../lean/LexKernel/Laws/Statutes/HousingLease/Termination.lean)는 통지 권능과 그 행사로 인한 종료를 분리합니다. 갱신요구일이 주어지면 준용 경로에서 그날보다 이른 도달은 제외합니다. 제4조 제2항과 제3조의3 제1항은 독립적으로 관찰된 종료와 이 전이의 결론을 함께 조회합니다.
