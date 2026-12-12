# Infrastructure

[Rust 조립 지점](../../rust/src/main.rs)이 Lean 하위 프로세스, JSONL 및 원문 읽기를 담당합니다. [projections.rs](../../rust/src/projections.rs)가 보고서와 TLA+ 파일을 저장하거나 대조합니다. 파일 내용은 감사 함수에 값으로 주입합니다. 도메인 규칙과 금액 계산을 어댑터에 추가하지 않습니다.
