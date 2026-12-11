# `src/ports/` — Hexagonal Architecture Ports

Explicit TypeScript contracts decoupling the pure core (`domain/`, `application/`) from concrete statutes, filesystem I/O, external provers, and Plane 2 interpretive plugins.

## Architectural Constraints (ArchRule 2)
* **Allowed imports:** `src/domain/` and sibling files in `src/ports/` only.
* **Forbidden:** Any runtime I/O or concrete implementation imports.

## Port Contracts

| File | Contract | Purpose |
| :--- | :--- | :--- |
| `law_module.ts` | `LawModule`, `LegalHierarchyTier`, `SemanticVerificationScenario`, `LeanHashBinding` | Open-Closed contract implemented by every law under `src/laws/<tier>/<slug>/index.ts`. |
| `interpretive_plugin.ts` | `InterpretivePlugin`, `SlotResolution`, `InterpretiveOverlay` | Plane 2 firewall contract allowing case-law and scholarly plugins to resolve `StatutorySlot`s without modifying Plane 1 code. |
| `source_repository.ts` | `SourceRepositoryPort` | Dependency inversion port for loading `source_texts.json`, computing SHA-256 hashes, and reading Lean files. |
| `codegen_port.ts` | `CodegenOutputPort`, `GeneratedArtifact`, `ArtifactSyncResult` | Port for writing and zero-drift checking projected Lean 4 and TLA+ files. |
| `external_prover.ts` | `ExternalProverPort`, `ExternalProverResult` | Port for invoking external formal provers (`lake build`, `tlc`). |
