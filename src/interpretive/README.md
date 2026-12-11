# Plane 2: Pluggable Interpretive Layer (`src/interpretive/`)

이 디렉토리는 **Plane 2 (판례 · 학설 · 법형성 오버레이 플러그인)** 전용 공간입니다.

## 아키텍처 방화벽 (Architecture Firewall)
* `src/domain/**`, `src/application/**`, `src/laws/**`는 이 디렉토리를 **절대 import할 수 없습니다** (`tests/architecture.test.ts`가 기계적으로 차단).
* 이 디렉토리의 플러그인은 반드시 `src/ports/interpretive_plugin.ts`의 `InterpretivePlugin` 인터페이스를 구현하여 Plane 1의 빈 `StatutorySlot`에 판례 Factor·경험 구간·학설 오버레이를 주입해야 합니다.
* 모든 오버레이는 `src/application/evaluator.ts`의 `validatePlane2PluginCompatibility()`를 통과해 Plane 1의 `InterpretationRegime`(죄형법정주의·조세법률주의 등)과 `ListNature`(한정/예시열거) 가드레일을 준수해야 합니다.
