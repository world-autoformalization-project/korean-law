# 검증 항목 이관표

기준은 커밋 `f7744d003062d65181609a145f1005e54cf3d23b`의 `tests/*.test.ts` 7개 파일이다. 줄 첫머리의 `test(` 선언을 세면 **92개 그룹**이다. 한 그룹이 여러 반례를 포함하므로 이 수는 개별 단언 수나 이관율을 뜻하지 않는다. 아래 번호는 파일별 선언 순서이며 법 적용 표에서는 기존 제목의 번호를 사용한다.

`npm test`는 Lean 빌드와 Rust·Node 검사를 실행한다. 보고서 일치와 TLC까지 확인하려면 `npm run harness:strict`를 실행한다. 이전 파일은 이력 대조에만 쓴다. 현재 검사는 Git 이력 없이 실행된다.

## 공통 검사 48개 그룹

| 이전 파일과 순번 | 검사한 동작 | 현재 확인 위치와 범위 |
|---|---|---|
| architecture 1–9 | 순수성, 의존 방향, 법령 등록과 계층, 해석 격리, 문서 | [아키텍처 검사](../tests/architecture.test.mjs)의 규칙 1–10과 실패 예시. 소스 패턴 검사는 모든 간접 의존을 증명하지 않는다. |
| domain 1–3 | 상관·대립, 해석 체제, 간주·추정·증명 실패 | [Core](../lean/LexKernel/Core.lean), [지위 정규화](../lean/LexKernel/NormativeIR/Rule.lean). 공개 입력의 간주·추정 직접 지정은 폐지했다. |
| domain 4–7 | 금액·표, 달력, 사건별 효력, 준용 | [법령 회귀](../tests/kernel.test.mjs), [시점 경계](../tests/migration.test.mjs). 범용 구문 치환은 이름 붙인 절의 치환으로 제한했다. |
| domain 8–10 | 충돌·원자성, 생성물 일치, 기초 해석 기록 | [Rust 변이 검사](../rust/src/tests.rs), [보고서 생성](../rust/src/audit.rs), 엄격 검사. 미사용 슬롯 선언의 전수 검출은 별도 공백이다. |
| domain 11–16, 18, 21 | K3, 증명책임, 배제·무효, 순환, 미정 산식 | [커널 정리](../lean/LexKernel/Semantics/KernelTheorems.lean), [순환 사례](../lean/LexKernel/Semantics/Dependencies.lean), [인허가 사례](../lean/LexKernel/LicensingTests.lean). 기존 다섯 의존 모드와 비교식별 증거 API는 폐지했다. |
| domain 17, 19–20, 22–23 | 단계별 수정, 우선순위, 상호 수정 반례 | [변경 경로 검사](../lean/LexKernel/RevisionTests.lean)는 분기와 동순위 거부, 수권자 대체 실패, 지위에 대한 위계별 반박을 확인한다. 필드별 자동 병합과 매개변수 패치의 조합 검사는 이관하지 않았다. |
| domain 24–25 | 구간 정밀도, 배분 상하한 | [구간 정리](../lean/LexKernel/Semantics/IntervalArithmetic.lean), [배분 정리](../lean/LexKernel/Semantics/ProRataSafety.lean), [배분 반례](../tests/adversarial-semantics.test.mjs). 일반 정리의 가정과 등록 사례의 입력 범위를 구별한다. |
| harness 1–2 | 검사 단계, 골격 생성, 해시 고정 | 엄격 검사, [CLI](../tests/cli.test.mjs), Rust 재해시 실패 검사. |
| housing_lease 1–5 | 갱신 민감도, 시행령 버전, 차임·배상액, 준용, 등기 | 법령 회귀와 시점 경계 검사. 책임과 산정, 통지 권능과 해지 결과를 나누어 확인한다. |
| interpretive 1–6 | 요인 평가, 권위 상한, 모드, 간접 영향 | 법령 회귀의 엄격·탐색 비교와 권위 위장 거부. [세 모드와 영향 경로](../tests/interpretation.test.mjs)를 검사한다. 동적 플러그인과 외부 권위 등급 행렬은 지원하지 않는다. |
| model_checker 1 | 프로토콜의 성공 및 지정 반례 | Rust BFS의 예상 불변식·교착 검사와 [독립 TLC 실행](../scripts/run.mjs). |

## legal_application 44개 그룹

| 이전 번호 | 현재 확인 위치와 범위 |
|---|---|
| 1.1–1.7 | [기간 정리](../lean/LexKernel/Theorems.lean)와 시점 경계 검사에서 윤년, 주말, 익일, 역산 마감과 통지 후 3개월을 확인한다. 임의 일수와 만료일 포함 옵션을 받던 공개 계산기는 폐지했다. |
| 2.1–2.3, 3.1–3.3 | 법령 회귀에서 시행일 전후, 4개 지역의 1원 초과, 주택가액 절반, 차임 절사, 세 배상 산식을 검사한다. |
| 4.1–4.2 | 법령 회귀와 [준용 전개](../lean/LexKernel/Semantics/Compile.lean). 중첩·순환과 누락된 절에는 오류를 반환한다. 과거 임의 절 삭제 기능은 폐지했다. |
| 5.1–5.5 | 법령 회귀, [적대적 사건](../tests/adversarial-semantics.test.mjs), [법령별 정리](../lean/LexKernel/StatuteSafety.lean). 등기 경로, 존속, 부분 무효, 증감액, 요약값 우회와 신청·명령의 부담을 검사한다. |
| 5.6–5.8, 5.11–5.13 | 관계별 배분, 미정 참가자, 열린 명단과 상한 불일치는 회귀 검사에 있다. 같은 범위의 [복수 상한](../lean/LexKernel/AllocationTests.lean)을 한 요청에서 독립 계산한다. [상호배제](../lean/LexKernel/Semantics/Relations.lean)에서 지위가 없는 두 관계의 위반과 한 관계의 중복을 검증한다. |
| 5.9–5.10 | [독립 기대값](../tests/vectors), 식별자 중복 검사, 큰 정수 전달과 내보내기 일치로 확인한다. TypeScript에서 Lean 증명을 생성하던 경로는 폐지했다. |
| 5.14–5.19 | 인허가 사례, 커널 정리, 등기·합의·반박 회귀로 다중 근거와 판정 층을 확인한다. 종전 가상 민법 제621조 모듈과 매개변수 순환의 모든 조합은 재현하지 않았다. |
| 5.20–5.22 | 인허가 사례, 근사 정리, 구조화한 키의 충돌 반례와 묵시 갱신 회귀로 확인한다. 두 실행 엔진 간 대조는 폐지했다. |
| 6.1–6.2 | Rust의 배제 간선 제거 검사와 지위 충돌 정리. 임의 행위 효력 조합에 대한 전수 검사는 없다. |
| 7.1–7.4 | 시점 경계 검사와 법령 회귀에서 개별 슬롯 민감도, 증명 실패, 법령 순수성과 배제 전후를 확인한다. [부담자 반례](PHILOSOPHY_REVIEW.md)도 참고한다. |
| 8.1 | 엄격 검사에서 원문 해시, [구절별 기대값](../tests/trace.json), 한국어 대조표와 TLA+ 일치를 확인한다. 원문과 실행식의 법적 의미 일치는 사람의 검토가 필요하다. |

## 구조적 검증의 추가 범위

[구조 개선 검증표](STRUCTURAL_REVIEW.md)에 연혁 공백, 집단 배분, 권능 행사, 판단별 정당화와 영역 간 합성 검사를 정리했다. 개별 사례의 기대값과 보편적으로 증명한 성질의 범위를 구분한다.
