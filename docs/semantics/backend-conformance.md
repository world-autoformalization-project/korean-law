# 검증 경계와 이전 안내

## 실행 계약

| 산출물 | 기준 | 확인 수단 |
|---|---|---|
| 법령 DSL | [Lean 규칙](../../lean/LexKernel/NormativeIR/Rule.lean) | 단위 검사, 위임, 선언별 원문 식별자 |
| 판정과 산식 | [Lean 프로그램](../../lean/LexKernel/Semantics/Compile.lean) | 일반 정리, 독립 기대값, 전체 사건 회귀 |
| 한국어 감사 | `lexkernel/1`과 동결한 원문 | SHA-256, 원문 구절과 노드 대조, 보고서 재생성 |
| 유한 시간 모형 | [프로토콜 선언](../../tla/protocols.json) | Rust BFS, 별도 TLC 실행 |
| 규범 충돌 모형 | Lean에서 내보낸 충돌 쌍과 배제 관계 | 모듈별 유한 부분집합 TLC 검사 |

`npm run harness:strict`가 현재 빌드와 생성 파일 일치 여부를 검사합니다. [상세 검사 단계](../../src/harness/README.md)를 참고하세요. `reports/harness_report.json`에는 규칙 수, 대조 항목 수, BFS 상태 수, 최초 반례가 들어갑니다. 이 파일은 CI의 성공 증명서로 사용하지 않습니다.

## 컴파일 이후의 보장

[CompiledSafety](../../lean/LexKernel/Semantics/CompiledSafety.lean)의 `Program.compile_wf`와 `Program.environment_wf`는 실제 컴파일러와 사건 환경이 고정점 정리의 전제를 충족함을 보입니다. `Program.compiled_partiality`는 **동일한 프로그램의 환경 구체화**에 대한 결과입니다. 사건 시점 변경으로 법령이 교체되거나 조건식의 분기가 바뀌면 이 정리의 전제를 다시 확인해야 합니다.

[구조적 검증표](../STRUCTURAL_REVIEW.md)는 등록 법령의 실행 검사와 합성 사례를 구별합니다. [배분 대조](../../tests/relational-refinement.test.mjs)는 두 인터페이스의 일치와 미정 구간의 보존을 각각 확인합니다. 두 인터페이스는 같은 Lean 실행기를 사용합니다.

## 이전 경계

이전 공개 TypeScript 모듈을 호출하던 코드는 [JSONL 계약](../../lean/README.md)으로 전환합니다. 추가 엔진은 Rust에 있습니다. Node는 명령 실행과 독립 테스트만 담당합니다.

- `evaluatePackageDetailed` 호출은 `lexctl eval` 한 줄로 대체합니다. 원문·해석·판정의 근거를 확인하려면 `source`, `judgments[].paths`, `interpretation`을 함께 확인합니다. 단일 규칙 격리는 테스트용입니다.
- 판정 키는 구조로 비교합니다. 구분자로 합친 문자열은 과거 기대값을 읽을 때만 사용합니다. 직접적인 규칙 ID 의존은 법적 명제나 `normValid`로 작성합니다.
- [조건부 변경](well-founded-semantics.md#같은-판본-안의-조건부-변경)의 `Revision.authority`에는 규칙 ID를 지정합니다. 기존 `trigger`를 제거하고 수권 규칙의 결론에 `Judgment.revision 원규칙ID 변경경로ID`를 선언합니다. 원규칙의 `revisions`에 고유한 `priority`와 `consequence`를 선언합니다. 금액 변경은 `.amend`, 효과 교체는 `.replace`를 사용합니다. 생성된 행과 원규칙 자체에 대한 선택 조건은 외부에서 주입할 수 없습니다.
- 해석기의 `strict`, `interpretive`, `exploratory`는 허용하는 근거의 범위가 다릅니다. 현재 실험적 제안은 마지막 모드에만 적용합니다. 외부 권위 레이블을 신뢰해 판정하는 경로는 없습니다. `roleBindings`는 관계 안에서 역할별 식별자를 연결합니다. 한 번의 배분 요청은 공동 상한 체계 한 개를 사용합니다.
- [고정 기대값](../../tests/vectors)은 단일 규칙 31건과 복수 규칙 6건입니다. 기존 5건 중 제6조의3 배제 사례는 기준일을 만료 후로 옮겨 기존 기대값을 유지했습니다. 당초 만료 전 입력도 별도로 남기고 제6조와 그 파생 판단의 기대값을 거짓으로 바로잡았습니다. 별도 인허가 4건은 [Lean 사례](../../lean/LexKernel/LicensingTests.lean)입니다. [이전 92개 검사 그룹의 이관 범위](../MIGRATION_COVERAGE.md)에 차이를 기록했습니다. 이전 테스트 전체와 증명 전체의 일대일 동등성은 입증하지 않았습니다.

## 결과가 보장하는 범위

일반 정리는 각각 명시된 전제 아래 추상 프로그램의 고정점, 충돌 방지, 근사 연산과 배분의 성질을 다룹니다. 사례 테스트는 지정된 입력에만 해당합니다. 원문 해시는 저장한 기록의 동일성을 확인합니다. 공식 원문 최신성, 모든 법령·부칙의 포괄성, 한국어와 형식식 사이의 의미 동등성은 별도 검토 대상입니다.
