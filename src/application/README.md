# `src/application/` — Pure Verification, Evaluation & Codegen Services

Stateless application use cases implementing Gates 1–6 of the LexKernel verification pipeline.

## Architectural Constraints (ArchRules 3 & 9)
* **Allowed imports:** `src/domain/` and `src/ports/` only.
* **Forbidden:** `node:fs`, `node:child_process`, `src/infrastructure/`, `src/laws/`, `src/harness/`, `src/interpretive/`.

## Services

| File | Gate / Role | Key Capabilities |
| :--- | :---: | :--- |
| `validator.ts` | **Gates 1 & 2** | `source_texts.json` schema validation, SHA-256 provenance lock, Lean hash sync, Kelsen delegation/rank checks, `UNUSED_DECLARED_SLOT`, `MULTI_PARAGRAPH_AGGREGATION`, `UNTYPED_ACTION_TERM`, `IMPLICIT_HOHFELD_CONFLICT`, and full-field Plane 1 purity checks. |
| `expander.ts` | **Pre-Eval / Gate 2** | `MutatisMutandisExpander` — clones target rule AST, applies `termSubstitutions`/`factKeySubstitutions`/`overrideTargetSubstitutions`, strips `excludedClauses`, detects cycles. |
| `conflict_detector.ts` | **Gates 2 & 3** | `ImplicitConflictDetector` — detects `DIRECT_OPPOSITE`, `CORRELATIVE_OPPOSITE`, `DEONTIC_POLARITY_CONFLICT`, and `VALIDITY_LATTICE_CONFLICT` across active rules; marks mutual override cycles as `UNRESOLVED`. |
| `evaluator.ts` | **Gate 3** | Multi-anchor `EventTimeline` evaluation, `ValueExpr` quantitative computation, `Non Liquet` burden-of-proof resolution, exact `2^k` Dispositive Cut-Set classification (`CRITICAL` vs `IRRELEVANT`), `evaluateLegalSystem`, `evaluateMultiRelationCase`, and Plane 2 `ExecutionMode` / authority taint propagation. |
| `wfs_solver.ts` | **Gate 3 (WFS)** | 3-valued Van Gelder Alternating Fixed-Point over `(A, P, C, E)`, component-indexed Tarjan SCC + parity-doubled negative-cycle analysis, and Knaster–Tarski interval duality for 2-phase `RuleModification`. |
| `judgment_wfs.ts` | **Gate 3 (S2 Judgment-WFS)** | Parametric 3-layer (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`) AFT Judgment-WFS solving decoupled `JudgmentKey` conclusions, rank-guarded `rebuts`, `stipulatedJudgments`, and lossless `DerivationRef[]`. |
| `global_constraints.ts` | **Gate 3 (Cross-Relation)** | Law-agnostic `GlobalConstraintSpec` (`proRataAggregateCap` with AFT `ApproxInt`/`ApproxSet` interval bounds, `exclusivityMutex`) evaluated via commutative join-semilattice with exact `BigInt` floor arithmetic. |
| `model_checker.ts` | **Gate 4** | Explicit-state BFS temporal model checker producing shortest counterexample traces and deadlock checks. |
| `backtranslator.ts` | **Gate 5** | Deterministic Korean back-translator rendering IR rules (incl. `ValueExpr`, `TemporalEffect`, derived rules, `ActionTerm`, empty slots) 1:1 alongside verbatim statutory text. |
| `projection.ts` | **Gate 6** | Unified cross-statute dependency/override/delegation/mutatis-mutandis graph projection, cycle detection, and Mermaid rendering. |
| `projectors/lean_projector.ts` | **Gate 6 (Codegen)** | Deterministically projects `StatutePackage` → `lean/LexKernel/Generated/*.lean` using unified `ApproxResult ApproxInt` / `ApproxResult ApproxBool` 4-layer evaluators. |
| `projectors/core_program_projector.ts` | **Gate 6/7 (CoreProgram)** | Compiles multi-rule statute slices & cross-domain fixtures into Lean 4 `CoreProgram` / `CaseEnv` and emits 3-layer `refEvalProgram` `by decide` conformance proofs. |
| `projectors/conformance_projector.ts` | **Gate 6/7 (Conformance)** | Projects single-rule `conformanceVectors` and multi-rule `coreProgramConformanceVectors` → `lean/LexKernel/Generated/Conformance.lean` (`by decide`). |
| `projectors/tla_projector.ts` | **Gate 6 (Codegen)** | Deterministically projects `TemporalProtocolIR` and normative conflict invariants → `tla/generated/*.{tla,cfg}`. |
