# `src/domain/` — Pure Jurisprudential Core

Pure, immutable (`readonly`) domain model representing the first-order normative primitives of Korean statutory law.

## Architectural Constraints (ArchRule 1)
* **Allowed imports:** Other files in `src/domain/` only.
* **Forbidden imports:** Any `node:*` built-in, `src/ports/`, `src/application/`, `src/infrastructure/`, `src/laws/`, `src/harness/`, `src/interpretive/`.

## Module Breakdown

| File | Responsibility |
| :--- | :--- |
| `value_objects.ts` | `IsoDate`, `SourceSpan`, `EventTimeline`, `TemporalAnchorKey`, `NormRank` (Kelsen), `OverrideReason`, `InterpretationRegime`, `ListNature`, `MutatisMutandis`, date overlap helpers. |
| `non_boolean.ts` | 3-axis non-boolean legal types: `LegalValidity` lattice, `EpistemicStatus` + `ProofStandard` (간주·추정·진위불명 입증책임), and empty Plane 1 `StatutorySlot`. |
| `hohfeld.ts` | Typed `ActionTerm` (`actionId`, `polarity: "do" \| "refrain"`) and Hohfeld (1913) 8 fundamental legal positions with commuting `correlative`/`opposite` involutions. |
| `value_expr.ts` | Declarative `ValueExpr` AST (`add`, `sub`, `mul`, `divFloor`, `min`, `max`, `clamp`, `if`, `tableLookup`) and `BiTemporalTable` evaluator. |
| `temporal_calc.ts` | Korean Civil Code Art. 157–161 period computation (초일 불산입, 0시 단서, 역법 월·윤년, 공휴일 연장) and first-class `TemporalEffect` IR. |
| `condition.ts` | Declarative `ConditionExpr` AST (`fact`, `slot`, `cmp`, `cmpExpr`, `temporal`, `not`, `and`, `or`) with `clauseId` tagging for `excludedClauses`. |
| `regime_guard.ts` | `allowInterpretiveOp` (죄형법정주의·조세법률주의 비대칭 가드) and `allowEContrario` (`exhaustive` vs `illustrative`). |
| `norm.ts` | Aggregate roots `StatutoryRule` and `StatutePackage`. |
| `temporal.ts` | Declarative `TemporalProtocolIR` and `compileProtocolIRToModel` (single source for BFS + TLA+). |
