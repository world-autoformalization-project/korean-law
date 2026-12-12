# LexKernel

한국 성문법의 요건, 예외, 증명책임, 규범 충돌을 실행 가능한 Lean 4 규칙으로 작성하고 검증합니다. 헌법의 의결·입법·탄핵, 민법의 취소·대리·임대차·상속, 형법과 형사소송법의 일부 조문, 주택임대차보호법과 시행령, 도로점용·민사소송·행정소송·위헌결정 관련 조문을 선별해 수록했습니다. [검증 결과와 적용 한계](docs/LEAN_NATIVE_REVIEW.md), [입법부터 재판까지의 검증 범위](docs/INSTITUTIONAL_REVIEW.md), [한국 법학 논문 60편과의 대조](docs/KOREAN_LEGAL_THEORY.md)를 확인하세요. [English](README.en.md)

```text
원문 기록 ── SHA-256 대조 ───────────────────────────────┐
Lean 법령 DSL → 규칙·판단 → 세 층위의 고정점 판정 → JSONL │
             └→ 실행식 내보내기 → Rust 감사·그래프·TLA+ ←┘
별도 해석 모듈 → 선택한 탐색에 한해 미결 판단 입력 → Lean
```

Plane 1은 법령과 명시한 해석 선택을 담습니다. Plane 2는 해석 제안의 근거와 적용 여부를 기록합니다. 원문 대조 보고서의 **검토 대기**는 법적 동등성에 관한 사람의 검토가 남았다는 뜻입니다.

법령 작성자는 조건을 한국어로 조합합니다. 커널에서 같은 뜻으로 축약할 수 있는 부분과 독립적으로 남겨야 하는 구분은 [표현력과 법철학 감사](docs/PHILOSOPHY_REVIEW.md)에 정리했습니다.

## 시작하기

Node.js 24, elan과 [지정 Lean 버전](lean/lean-toolchain), Rust stable 및 Cargo가 필요합니다. TLC 검사에는 Java 21과 `TLA_JAR` 또는 저장소 루트의 `tla2tools.jar`가 필요합니다.

```sh
npm run build
npm test
npm run harness
npm run harness:strict
```

한 줄에 한 사건을 넘깁니다. `eval --mode`의 선택지는 `strict`(기본), `interpretive`, `exploratory`입니다. 현재 해석 제안 두 가지는 탐색 모드에서만 적용합니다. 다음 입력은 해지 통지 권능과 해지 효력을 따로 보여 줍니다.

```sh
echo '{"timeline":{"asOf":"2026-04-30","events":{"terminationNoticeReceiptDate":"2026-01-31"}},"facts":{"renewedByImpliedRenewal":true,"tenantSentTerminationNotice":true}}' | node scripts/run.mjs eval
```

[Lean 입력·결과](lean/README.md) · [Rust 도구](rust/README.md) · [법령 작성](docs/LAW_PORTING_PROCEDURE.md) · [해석](src/interpretive/README.md) · [TLA+](tla/README.md) · [검증 범위와 이전 안내](docs/semantics/backend-conformance.md) · [이관표](docs/MIGRATION_COVERAGE.md) · [구조 개선과 검증 범위](docs/STRUCTURAL_REVIEW.md) · [적대적 감사](docs/ADVERSARIAL_AUDIT.md) · [원문 대조](reports/_legal_system/backtranslation_audit.md) · [기여](CONTRIBUTING.md) · [변경 이력](CHANGELOG.md)
