# `lean/` — Lean 4 Kernel Formalization & Proofs

Self-contained **Lean 4 (`v4.14.0`)** project with zero external library dependencies (no Mathlib download overhead; compiles in ~13 seconds in CI).

## Module Structure

| File | Source | Contents |
| :--- | :---: | :--- |
| `LexKernel/Core.lean` | Handcrafted | Plane 1 IR types mirrored 1:1 with `src/domain/`, plus 8 meta-theorems (Hohfeld involutions, `legalFiction` irrebuttability, criminal/tax regime guards, Kelsen rank order, `a fortiori` monotonicity). |
| `LexKernel/Semantics/Approx.lean` | Handcrafted | Common AFT partial-information algebra (`ApproxResult`, `ApproxBool`, `ApproxInt`, `ApproxDate`, `ApproxSet`, `evalProRataInterval`) with γ-soundness, precision monotonicity, and allocation cap proofs. |
| `LexKernel/Semantics/{JudgmentIR,RefEvaluator,KernelTheorems}.lean` | Handcrafted | Law-agnostic `CoreProgram` IR, hybrid `List Bool` AFT Judgment-WFS reference evaluator (`refEvalProgram`), and universal convergence/monotonicity/reinstatement/conflict-safety theorems. |
| `LexKernel/HousingLease.lean` | Handcrafted | Housing Lease Protection Act core functions, 2021 & 2023 all-4-region decree brackets, and SHA-256 anchored `StatutorySlot`. |
| `LexKernel/Theorems.lean` | Handcrafted | 25 machine-checked proofs across handcrafted and auto-projected IR (incl. Art. 7 AFT 5% ceiling refutation even under missing ordinance, Art. 6-3 Rosenberg burden separation, Art. 3-3 separation & exclusion). |
| `LexKernel/Generated/*.lean` | **Auto-Projected** | Deterministically generated from Plane 1 IR by `lean_projector.ts`, `core_program_projector.ts`, and `conformance_projector.ts` (`Conformance.lean` proves `TS ≡ Lean 4` via `by decide`). **Do not edit manually** — run `npm run sync-projections`. |

## Verification

```bash
npm run lean:build   # runs `lake --dir=lean build`
```

## Typed rule kernel

The pure rule language lives in `LexKernel/NormativeIR`. `Semantics/Compile.lean` constructs signed rule and judgment dependencies. `LoweringSafety.lean` connects the actual condition translation to the expressiveness proof. The existing generated declarations stay isolated under `LexKernel.Generated` until the registry switches over.
