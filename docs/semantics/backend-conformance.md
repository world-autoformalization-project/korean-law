# Cross-Backend Conformance Specification (`LexKernel` v0.6)

---

## 1. Backend Correspondence Matrix

Every backend implements a well-defined slice of the `docs/semantics/` specification from the single Plane 1 Normative IR:

| Semantic Concern | TypeScript (`src/`) | Lean 4 (`lean/LexKernel/`) | TLA+ (`tla/generated/`) |
|---|---|---|---|
| **Layer 1: Epistemic K3** | `evalConditionCore(mode="epistemic")` → `epistemicTruth` | `evalEpistemic_<R> : Truth3` | — |
| **Layer 2: Adjudicative K3** | `evalConditionCore(mode="procedural")` → `adjudicativeTruth` | `evalAdjudicative_<R> : Truth3` | — |
| **Layer 3: Procedural Closure** | `isBurdenActive(preAdj, excAdj)` → `burdenResolvedActive` | `evalBurdenActive_<R> : Bool` | — |
| **Quantitative `ValueExpr` & `BiTemporalTable`** | `evalValueExpr` (3-state `known`/`unknown`/`error`) | `calc_*` (`Int`) + `opt*` / `lookupTableOptInt` (`Option Int`) | — |
| **Override Fixed-Point** | `solveWellFoundedPackage` (3-valued Van Gelder AFP) | — (roadmap) | `GroundedIter` (`FinalEffectiveSet`, Dung subset) |
| **Temporal / Race Protocols** | `runModelCheck` (BFS over `TemporalProtocolIR`) | Arithmetic boundary theorems (`Theorems.lean`) | TLC exhaustive state-space verification (`*.tla`) |

---

## 2. Exact Single-Rule Equivalence Contract (`TS ≡ Lean 4`)

For every registered statutory rule $r$ and every integer-valued normalized input $\sigma$ (with temporal oracle values pre-evaluated by `temporal_calc.ts` and supplied as `Option Bool`):

$$\begin{aligned}
\text{evalRule}_{\text{TS}}(r, \sigma).\text{epistemicTruth} &= \text{evalEpistemic}_r(\widehat{\sigma}) \\
\text{evalRule}_{\text{TS}}(r, \sigma).\text{adjudicativeTruth} &= \text{evalAdjudicative}_r(\widehat{\sigma}) \\
\text{evalRule}_{\text{TS}}(r, \sigma).\text{burdenResolvedActive} &= \text{evalBurdenActive}_r(\widehat{\sigma})
\end{aligned}$$

where $\widehat{\sigma}$ maps TypeScript inputs to Lean `Input_<R>` literals:
- `undefined` → `.omitted` / `.missing` / `.undecided`
- `null` → `.nullVal`
- integer `n` → `.num n`
- `EpistemicStatus` → `EpistemicInput` / `SlotInput` / `NullableInt.epistemic`

---

## 3. Automated CI Differential Conformance Pipeline

Conformance is verified mechanically on every PR across two coupled CI gates:
1. **Projection & Drift Check (Node 24 — Gate 6):** `projectConformanceToLean4` executes TypeScript `evaluateRule` over every law module's `conformanceVectors` and deterministically emits `lean/LexKernel/Generated/Conformance.lean`, asserting 0% drift against the committed file.
2. **Kernel Proof Check (Lean 4 v4.14.0 — `lake build`):** Lean's kernel checks every generated `conformance_*` theorem via `by decide`, proving that the Lean 4 projected evaluators produce the exact same `(epistemicTruth, adjudicativeTruth, burdenResolvedActive)` triple as TypeScript on every vector. Any single semantic divergence fails CI immediately.

---

## 4. Explicit Verification Boundaries (Non-Overclaim Discipline)

To distinguish **Syntactic**, **Logical**, and **Semantic** correctness honestly:
1. **Integer Domain:** Lean 4 `ValueExpr` proofs operate over mathematical integers (`Int` / `Int.ediv` with positive statutory divisors). Non-integer floats in conformance vectors are explicitly rejected rather than silently truncated.
2. **Calendar Arithmetic Oracle:** Korean Civil Code Art. 157–161 calendar arithmetic (`nextDayZeroHour`, leap-year month-ends, backward windows) is verified by TypeScript unit/boundary suites (`tests/legal_application.test.ts`); Lean receives the resolved `temporal_* : Option Bool` values.
3. **Package-Level WFS & Global Constraints:** Cross-rule 3-valued Van Gelder WFS, two-phase `RuleModification`, and multi-relation `GlobalConstraintSpec` currently execute and are verified in TypeScript (with override-only Dung subsets verified in TLA+ TLC).
4. **Semantic Fidelity:** Cross-backend conformance guarantees `TS ≡ Lean 4 ≡ TLA+` relative to the Plane 1 IR; alignment between the IR and real-world Korean statutory interpretation remains audited via Gate 5 verbatim back-translation and human legal review.
