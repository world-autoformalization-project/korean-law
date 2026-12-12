# AGENTS.md — LexKernel AI Agent Contribution Contract (v0.3)

> **READ FIRST.** This repository enforces **2-Plane Separation**, **Hexagonal/DDD Architecture**, **Korean Legal Hierarchy Alignment**, **Functional PR Splitting**, and **Documentation/Changelog Hygiene**. Every rule below is mechanically enforced by `npm run test:arch` (ArchRules 1–10), `.githooks/`, and CI.

---

## 1. Mandatory Reference Documents (Do Not Duplicate — Always Consult)

* **Git, Branch Protection (`main` push forbidden) & Functional PR Splitting:** [`CONTRIBUTING.md`](CONTRIBUTING.md)
* **Formal Semantic Specifications (Single Mathematical Source of Truth):** [`docs/semantics/normative-semantics.md`](docs/semantics/normative-semantics.md), [`epistemic-semantics.md`](docs/semantics/epistemic-semantics.md), [`burden-of-proof.md`](docs/semantics/burden-of-proof.md), [`well-founded-semantics.md`](docs/semantics/well-founded-semantics.md), [`backend-conformance.md`](docs/semantics/backend-conformance.md)
* **Modular README & Keep a Changelog Rules:** [`docs/DOCUMENTATION_GUIDELINES.md`](docs/DOCUMENTATION_GUIDELINES.md)
* **7-Stage Korean Statute Porting SOP:** [`docs/LAW_PORTING_PROCEDURE.md`](docs/LAW_PORTING_PROCEDURE.md)
* **Release & Unreleased Change History:** [`CHANGELOG.md`](CHANGELOG.md)
* **Module Internals:** Read the local `README.md` inside any module (`src/domain/`, `src/ports/`, `src/application/`, `src/infrastructure/`, `src/laws/`, `src/interpretive/`, `src/harness/`, `lean/`, `tla/`) before editing it.

---

## Lean implementation map

The following boundaries remain in force after the language migration. Historical TypeScript path names below identify responsibilities. The executable equivalents are `lean/LexKernel/Core.lean`, `NormativeIR/`, `Semantics/`, `Ports/`, `Application/` and `Laws/Registry.lean`. The Lean registry is the only registry. Slot declarations live in Lean. Law source records remain in `src/laws/`. Rust owns the filesystem, source audit, protocol projections and CLI. Plane 2 stays under `src/interpretive/`. Consult [rust/README.md](rust/README.md) before editing adapters.

## 2. Hard Architectural Invariants (Mechanically Enforced)

1. **Explicit Interpretive Commitments & Case-Law Isolation (Plane 1 Discipline):**
   * `src/laws/**` and `lean/LexKernel/**` encode **enacted statutory rules** with **explicit, traceable baseline `interpretiveCommitments`** whenever prose formalization requires a concrete modeling choice (e.g., `익일 0시`, `divFloor`).
   * **NEVER** leak case law citations (`대법원`, `전원합의체`, `헌재`, `판례`, `2020다12345`) or scholarly doctrine (`다수설`, `소수설`, `통설`, `학설`) into *any* Plane 1 string field (`title`, `label`, `koreanSummaryTemplate`, `slots`, `interpretiveCommitments`).
   * Keep open-textured concepts as empty `StatutorySlot`s in `Slots.lean`; Plane 2 plugins belong exclusively in `src/interpretive/`.

2. **Korean Legal Hierarchy & Atomic Rules (`src/laws/<tier>/<slug>/`):**
   * `constitution/` (`constitution`) · `statutes/` (`statute`) · `decrees/` (`presidentialDecree` + `delegatedFrom`) · `ministerial_rules/` (`ministerialRule` + `delegatedFrom`).
   * **1 Paragraph = 1 Atomic Rule:** Never merge multiple paragraphs (`제5항·제6항`) unless explicitly justified via `coupledArticleJustification`.
   * **Zero Dual-Track Hacks:** Express quantitative formulas via `ValueExpr` + `BiTemporalTable` (no standalone `calculators.ts`), dates/deadlines via `EventTimeline` + `temporalAnchorKey` + `TemporalEffect`, and `~에 준용한다` via `MutatisMutandis` (auto-expanded by `MutatisMutandisExpander`).
   * Every `HohfeldPosition` MUST use typed `ActionTerm` (`do` | `refrain`).

3. **Hexagonal Dependency Boundaries (ArchRules 1–9):**
   * `src/domain/**`: Pure only (zero `node:*`, zero outer layers).
   * `src/ports/**`: Contracts only (may import only `domain/` or `ports/`).
   * `src/application/**` (incl. `projectors/**`): Pure only (zero `node:fs`/`child_process`, zero `infrastructure/`/`laws/`/`harness/`/`interpretive/`).
   * `src/laws/**`: Zero I/O (must load source texts via injected `SourceRepositoryPort`).
   * `src/harness/**`: Law-agnostic (import only `LexKernel.Laws.Registry`).
   * **Plane 1 → Plane 2 Firewall:** `domain/`, `ports/`, `application/`, `laws/` NEVER import `src/interpretive/`.
   * Every law directory MUST be registered in `lean/LexKernel/Laws/Registry.lean` and follow the SRP file layout.

4. **PR Splitting, Documentation & Changelog Rules (ArchRule 10 + CI):**
   * **Never push directly to `main`.** Always work on a scoped feature branch.
   * For every requested improvement, open a PR, verify all required GitHub checks on the current head, then squash-merge through GitHub and verify the result on `main`. Preserve branch protections and resolve failures before merging.
   * **1 PR = 1 Functional Concern:** Split core engine changes, statute porting, docs, and CI/tooling into separate (or stacked) PRs per [`CONTRIBUTING.md`](CONTRIBUTING.md).
   * **Conventional Commits 1.0.0** are enforced on commits (`.githooks/commit-msg`) and PR titles (CI).
   * Update `## [Unreleased]` in [`CHANGELOG.md`](CHANGELOG.md) concisely on every functional PR.
   * Keep root `README.md` concise; document module-specific behavior inside `<module>/README.md`.

---

## 3. Standard Commands

```bash
# Install local pre-commit & commit-msg hooks (run once after clone)
npm run hooks:install

# Scaffold a new Korean law module
npm run port-law -- --tier statutes --id labor_standards --statute-id KR-LAW-LABOR --title "근로기준법" --regime protectiveTeleological

# Lock SHA-256 hashes & review the Lean anchors and regenerate reports and TLA+
npm run port-law -- --lock-all
npm run sync-projections

# Verification commands (all run automatically in pre-commit & CI)
npm run check:changelog
npm run test:arch
npm test
npm run harness
```
