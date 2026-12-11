# `lean/` — Lean 4 Kernel Formalization & Proofs

Self-contained **Lean 4 (`v4.14.0`)** project with zero external library dependencies (no Mathlib download overhead; compiles in ~13 seconds in CI).

## Module Structure

| File | Source | Contents |
| :--- | :---: | :--- |
| `LexKernel/Core.lean` | Handcrafted | Plane 1 IR types mirrored 1:1 with `src/domain/`, plus 8 meta-theorems (Hohfeld involutions, `legalFiction` irrebuttability, criminal/tax regime guards, Kelsen rank order, `a fortiori` monotonicity). |
| `LexKernel/HousingLease.lean` | Handcrafted | Housing Lease Protection Act core functions, 2021 & 2023 all-4-region decree brackets, and SHA-256 anchored `StatutorySlot`. |
| `LexKernel/Theorems.lean` | Handcrafted | 10 machine-checked proofs: Art. 10 asymmetric invalidation, Art. 3(1) same-day mortgage race existence & immediate-amendment elimination, Art. 8 1/2 house value cap, Art. 3-3(6) exclusion, Art. 7 5% cap, Art. 6-3 1-time limit / `Non Liquet` renewal / 3-formula damages lower bounds. |
| `LexKernel/Generated/*.lean` | **Auto-Projected** | Deterministically generated from Plane 1 IR by `lean_projector.ts`. **Do not edit manually** — run `npm run sync-projections`. |

## Verification

```bash
npm run lean:build   # runs `lake --dir=lean build`
```
