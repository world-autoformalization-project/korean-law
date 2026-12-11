# Korean Law Formalization (`LexKernel`)

[![CI](https://github.com/world-autoformalization-project/korean-law/actions/workflows/ci.yml/badge.svg)](https://github.com/world-autoformalization-project/korean-law/actions/workflows/ci.yml)
[![Lean 4](https://img.shields.io/badge/Lean_4-v4.14.0-blue.svg)](lean/README.md)
[![TLA+](https://img.shields.io/badge/TLA%2B-TLC_Verified-purple.svg)](tla/README.md)
[![Node.js](https://img.shields.io/badge/Node.js-24%2B_(Zero_Deps)-339933.svg)](package.json)
[![Keep a Changelog](https://img.shields.io/badge/changelog-Keep_a_Changelog_1.1-E05735.svg)](CHANGELOG.md)

[한국어](README.md) | **English**

> [!WARNING]
> **DISCLAIMER**
> This repository is an **AI-Native project**, primarily designed, formalized, and implemented with AI agents.
> **No professional legal philosopher or legal practitioner has been involved**, so the jurisprudential modeling, statutory interpretation, and formalization results **may contain many inaccuracies or omissions.**
> This project is for research and experimental purposes only and does not constitute legal advice. Corrections and contributions from domain experts (via Issues or PRs) are welcome.

**Machine-checked, jurisprudentially grounded formalization of the statutory laws of the Republic of Korea.**

`world-autoformalization-project/korean-law` moves beyond shallow statutory link-checkers and unstructured legal RAG. It formalizes the **first-order normative meaning** of enacted Korean statutes into a single, immutable **Normative IR**—and projects that single source of truth into **Lean 4 proofs**, **TLA+ temporal models**, **Dispositive Cut-Set analyzers**, and **1:1 Korean back-translations** with **zero drift**.

---

## Why This Exists

Existing legal AI and formalization projects tend to fall into one of two failure modes:

1. **Shallow Structural Linkers:** Wrapping statutory prose as opaque strings checks cross-references, but leaves operative rules, quantities, deadlines, and normative conflicts untouched.
2. **Unstructured Legal RAG / End-to-End LLMs:** Chunking severs statutory rules from their provisos (`다만`) and exceptions, while multi-step statutory reasoning hits a sharp accuracy ceiling and hallucinates legal premises.

**LexKernel** addresses both through two architectural commitments:

* **2-Plane Separation — Explicit Interpretive Commitments (Plane 1) + Case-Law Isolation (Plane 2):**
  * Formalizing statutory prose inevitably involves baseline interpretive choices (e.g., *"그 다음 날부터"* → next day 00:00, *"20분의 1"* → KRW floor truncation). Rather than pretending to achieve zero interpretation, **Plane 1 (`LexKernel Core` + `src/laws/`)** records baseline formalization choices explicitly in `interpretiveCommitments` for auditability while isolating open-textured concepts (*"정당한 사유"*, *"실제 거주 목적"*, *"현저한 위반"*) as typed empty slots (`StatutorySlot`) free of case-law contamination.
  * **Plane 2 (`src/interpretive/`):** Supreme Court precedents, judicial factor tests, and scholarly doctrines attach externally via the [`InterpretivePlugin`](src/ports/interpretive_plugin.ts) port without modifying Plane 1 statutory code.
* **Single Source of Truth → Multi-Backend Verification (`0% IR-to-Artifact Sync Drift`):** One declarative Normative IR drives static linting, quantitative `ValueExpr` evaluation, Korean Civil Code period computation (Art. 157–161), `MutatisMutandis` (준용) expansion, Hohfeldian implicit conflict detection, explicit-state BFS model checking, and synchronized codegen to Lean 4 and TLA+.
  * *Three Kinds of Correctness:* Codegen sync and SHA-256 locking guarantee **syntactic soundness** and **0% IR-to-artifact sync drift**; Lean 4 and TLA+ verify **internal logical soundness** of the formal model. **Semantic fidelity** between real Korean law and the IR remains an independent legal-audit obligation supported by Gate 5 back-translation and expert review.

---

## Architecture Overview

```mermaid
flowchart LR
    SRC["Official Korean Statutes<br/>(SHA-256 Locked XML/JSON)"] --> IR["Plane 1 Normative IR<br/>(src/domain + src/laws)"]
    IR --> EXP["MutatisMutandis Expander<br/>& Implicit Conflict Detector"]
    EXP --> EVAL["Evaluator & Cut-Set Analyzer<br/>(ValueExpr + EventTimeline + Non Liquet)"]
    IR --> LEAN["Lean 4 Kernel<br/>(lean/LexKernel/Generated/*.lean)"]
    IR --> TLA["TLA+ / TLC & Built-in BFS<br/>(tla/generated/*.tla)"]
    IR --> BACK["Deterministic Korean<br/>Back-Translator (1:1 Audit)"]
    P2["Plane 2: InterpretivePlugin<br/>(Case Law & Doctrine — Isolated)"] -.->|"Resolves StatutorySlot"| EVAL
```

### Core Engine Pillars

| Pillar | What It Solves | Reference |
| :--- | :--- | :--- |
| **3-Axis Non-Boolean Legal Types** | Replaces flat `Unknown` with `LegalValidity` (유효/무효/취소가능/유동적무효/상대효력), `EpistemicStatus` (간주/추정/진위불명 입증책임 + 본증·소명), and typed `StatutorySlot`s. | [`src/domain/README.md`](src/domain/README.md) |
| **Korean Civil Code Period & Multi-Anchor Timeline** | Implements Civil Code Art. 157–161 (초일 불산입, 역법 월·윤년, 공휴일 연장) and per-rule `temporalAnchorKey` (`EventTimeline`) so a single case evaluates 2021 decree (mortgage date) and 2024 statute simultaneously. | [`src/domain/README.md`](src/domain/README.md) |
| **Hohfeld (1913) Polarity & Implicit Conflict Detection** | Typed `ActionTerm` (`do`/`refrain`) automatically catches un-overridden conflicts (`DIRECT_OPPOSITE`, `CORRELATIVE_OPPOSITE`, `DEONTIC_POLARITY_CONFLICT`, `VALIDITY_LATTICE_CONFLICT`). | [`src/application/README.md`](src/application/README.md) |
| **Executable `MutatisMutandis` (준용) & `ValueExpr`** | Automatically expands `~에 준용한다` into derived rules with term/override substitution, and evaluates statutory arithmetic (5% cap, 1/2 house value cap, 3-formula damages) directly inside IR. | [`src/application/README.md`](src/application/README.md) |
| **7-Gate Verification Harness & ArchUnit Guardrails** | Enforces SHA-256 provenance, Plane 1 purity, Hexagonal boundaries, zero-drift Lean 4 / TLA+ projections, and 1:1 Korean back-translation audits on every PR. | [`src/harness/README.md`](src/harness/README.md) |

---

## Quickstart

Requires **Node.js 24+** (native TypeScript execution, **zero runtime npm dependencies**).

```bash
# 1. Clone and install local Git hooks (blocks direct commits to main & enforces Conventional Commits)
git clone https://github.com/world-autoformalization-project/korean-law.git
cd korean-law
npm run hooks:install

# 2. Run Architecture Fitness Tests (ArchRules 1–10)
npm run test:arch

# 3. Run full test suite (Domain, Statutes, Model Checker, Harness, Adversarial Legal Cases)
npm test

# 4. Run the Law-Agnostic 7-Gate Formal Verification Harness
npm run harness
```

Optional local formal provers (enforced automatically in [GitHub Actions CI](.github/workflows/ci.yml)):

```bash
npm run lean:build            # Lean 4.14.0 kernel proof verification
npm run tla:check-current     # TLA+ TLC: exposes Art. 3(1) Jeonse-fraud race condition
npm run tla:check-amendment   # TLA+ TLC: proves immediate opposing-power amendment (0 violations)
```

---

## Repository & Module Documentation Map

Documentation is intentionally distributed to each architectural boundary so every module stays self-describing:

| Directory | Responsibility | Module Guide |
| :--- | :--- | :--- |
| `src/domain/` | Pure, immutable jurisprudential core (zero I/O) | [`src/domain/README.md`](src/domain/README.md) |
| `src/ports/` | Hexagonal contracts (`LawModule`, `InterpretivePlugin`, `SourceRepositoryPort`) | [`src/ports/README.md`](src/ports/README.md) |
| `src/application/` | Pure verification, evaluation, expansion, conflict detection, back-translation & codegen | [`src/application/README.md`](src/application/README.md) |
| `src/infrastructure/` | Imperative shell (FS, SHA-256, report/codegen writers, prover CLI adapters) | [`src/infrastructure/README.md`](src/infrastructure/README.md) |
| `src/laws/` | Korean legal hierarchy corpus (`statutes/`, `decrees/`, `registry.ts`) | [`src/laws/README.md`](src/laws/README.md) |
| `src/interpretive/` | Plane 2 firewall space for case-law and scholarly plugins | [`src/interpretive/README.md`](src/interpretive/README.md) |
| `src/harness/` | Law-agnostic 7-Gate CLI & `port-law` / `sync-projections` tooling | [`src/harness/README.md`](src/harness/README.md) |
| `lean/` | Lean 4 core kernel, Housing Lease theorems & zero-drift generated modules | [`lean/README.md`](lean/README.md) |
| `tla/` | TLA+ temporal protocol specs (handcrafted & auto-projected) | [`tla/README.md`](tla/README.md) |
| `docs/semantics/` | Formal mathematical specifications (Normative, K3 Epistemic, Burden, WFS, Backend Conformance) | [`normative-semantics.md`](docs/semantics/normative-semantics.md) · [`backend-conformance.md`](docs/semantics/backend-conformance.md) |

---

## Currently Formalized Korean Corpus

| Tier | Law | Scope | Verification Highlights |
| :--- | :--- | :--- | :--- |
| `statutes/` | **민법** (`civil_code`) | 제3편 제2장 제7절 임대차 (제618조) | General civil law baseline overridden by special statutes (`lexSpecialis`) |
| `statutes/` | **주택임대차보호법** (`housing_lease`) | 제3조 ~ 제10조 (1항 = 1원자규범) | Exposes Art. 3(1) Jeonse-fraud same-day mortgage race via TLA+/BFS; proves Art. 10 asymmetric invalidation; expands Art. 6-3(4) `MutatisMutandis`; Cut-Set & `Non Liquet` analysis |
| `decrees/` | **주택임대차보호법 시행령** (`housing_lease_decree`) | 제10조 · 제11조 (2021 & 2023 전 4개 권역) | Cross-tier Kelsen delegation (`RULE-HL-8-1`), Bi-Temporal `earliestMortgageDate` lookup & 1/2 house value cap |

---

## Contributing & Governance

* **Direct pushes to `main` are prohibited.** All changes must enter via functionally scoped Pull Requests that pass CI.
* **Humans:** Read [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`docs/DOCUMENTATION_GUIDELINES.md`](docs/DOCUMENTATION_GUIDELINES.md).
* **AI Coding Agents:** Start with [`AGENTS.md`](AGENTS.md) and [`docs/LAW_PORTING_PROCEDURE.md`](docs/LAW_PORTING_PROCEDURE.md).
* **Release History:** See [`CHANGELOG.md`](CHANGELOG.md).
