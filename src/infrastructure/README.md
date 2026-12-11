# `src/infrastructure/` — Imperative Shell (I/O Adapters)

Isolates all filesystem reads/writes, SHA-256 hashing, and external CLI process execution behind the ports defined in `src/ports/`.

## Adapters

| File | Implements | Responsibility |
| :--- | :--- | :--- |
| `fs_source_repository.ts` | `SourceRepositoryPort` | Loads `src/laws/<tier>/<slug>/source_texts.json`, computes normalized UTF-8 SHA-256 hashes, and reads Lean source files. |
| `codegen_writer.ts` | `CodegenOutputPort` | Writes projected Lean 4 / TLA+ artifacts (`sync-projections`) and performs byte-level zero-drift checks in Gate 6. |
| `report_writer.ts` | — | Persists per-law and system-wide audit artifacts under `reports/<lawSlug>/` and `reports/harness_report.json`. |
| `external_prover_adapter.ts` | `ExternalProverPort` | Invokes `lake build` (Lean 4) and `tlc` (TLA+) when installed locally. |
