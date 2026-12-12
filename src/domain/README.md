# Domain

법적 지위, 증명도, 해석 제약은 [Core.lean](../../lean/LexKernel/Core.lean), 법령 문법은 [Rule.lean](../../lean/LexKernel/NormativeIR/Rule.lean)에 있습니다. 단위가 다른 산식의 비교와 0으로 나누기는 구성 단계에서 차단합니다. 새 개념은 순수 타입으로 정의하고 [Semantics](../../lean/LexKernel/Semantics)에서 해석합니다. 파일 접근과 구체 법령 참조는 외부에 둡니다.
