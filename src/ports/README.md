# Ports

[CaseInput](../../lean/LexKernel/Ports/CaseInput.lean)과 [Export](../../lean/LexKernel/Ports/Export.lean)는 JSON 값과 도메인 값의 경계입니다. JSONL 전송은 [Main](../../lean/Main.lean)에서 처리합니다. 형식이 바뀌면 내보내기 버전, Rust 소비자와 실패 사례를 함께 확인합니다. 포트에서 파일 시스템이나 구체 법령을 참조하지 않습니다.
