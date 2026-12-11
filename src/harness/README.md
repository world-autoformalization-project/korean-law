# `src/harness/` — Law-Agnostic Verification Harness & Porting CLI

CLI orchestration layer that discovers all registered `LawModule`s via `src/laws/registry.ts` and runs the 7-Gate Formal Verification pipeline.

## Architectural Constraint (ArchRule 6)
* **Law-Agnostic (OCP):** Files in `src/harness/` MUST NEVER import a concrete law folder (`../laws/statutes/...`); they may only import `../laws/registry.ts`.

## Commands

| Script | Entrypoint | Purpose |
| :--- | :--- | :--- |
| `npm run harness` | `runner.ts` | Executes Gates 1–7 across all registered laws and writes audit reports under `reports/`. |
| `npm run harness:strict` | `runner.ts --strict` | Fails if external formal provers (`lake`, `tlc`) are unavailable. |
| `npm run sync-projections` | `runner.ts --sync-projections` | Regenerates all zero-drift Lean 4 (`lean/LexKernel/Generated/`) and TLA+ (`tla/generated/`) artifacts from IR. |
| `npm run port-law -- --lock-all` | `port_law.ts` | Recomputes and locks SHA-256 `verbatimHash` values across all `source_texts.json` files. |
| `npm run port-law -- --tier ...` | `port_law.ts` | Scaffolds a compliant SRP law module + Lean 4 & TLA+ stubs. |
