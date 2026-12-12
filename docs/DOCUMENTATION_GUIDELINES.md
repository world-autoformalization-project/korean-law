# Documentation & Changelog Guidelines

This document standardizes how documentation and changelogs are structured, written, and verified across `world-autoformalization-project/korean-law`. Both human contributors and AI agents must follow these rules (enforced by **ArchRule 10** and **CI**).

---

## 1. Distributed Documentation Architecture

Avoid monolithic READMEs. Documentation follows the **one-boundary, one-README** principle:

| Location | Audience | Required Content | Must NOT Contain |
| :--- | :--- | :--- | :--- |
| Root `README.md` | First-time visitors, researchers, evaluators | Purpose, 2-Plane philosophy, high-level architecture diagram, quickstart, module map links, governance links | Detailed internal function signatures, per-article implementation notes, version history |
| `<module>/README.md` | Contributors working inside that layer/module | Layer responsibility, allowed/forbidden dependencies, key files & exports, extension pattern | Duplicated global project pitch or unrelated layer details |
| `AGENTS.md` | AI coding agents | Hard architectural invariants, commands, pointers to SOPs & guidelines | Long prose tutorials |
| `CONTRIBUTING.md` | All contributors | Branch protection (`main` push forbidden), Functional PR Splitting Policy, Conventional Commits, pre-commit setup | Statute-specific porting details |
| `docs/LAW_PORTING_PROCEDURE.md` | Statute authors | 7-stage law porting SOP & Plane 1 checklist | General Git/PR etiquette |
| `CHANGELOG.md` | Maintainers & downstream users | Concise release & `[Unreleased]` change log | Raw git commit dumps or verbose essays |

### Required Module `README.md` Files (Enforced by ArchRule 10)
Every core boundary must maintain its own `README.md`:
* `src/domain/README.md`
* `src/ports/README.md`
* `src/application/README.md`
* `src/infrastructure/README.md`
* `src/laws/README.md`
* `src/interpretive/README.md`
* `src/harness/README.md`
* `lean/README.md`
* `rust/README.md`
* `tla/README.md`

---

## 2. Writing Style (Big Tech / Best OSS Standard)

* **Declarative, concise, and scannable:** Lead with the purpose in 1–2 sentences, then use structured tables, lists, and code blocks.
* **No marketing fluff or stale metrics:** Prefer exact verifiable facts (file paths, commands, invariant names) over subjective superlatives.
* **Cross-link instead of copy-paste:** When a rule is defined in `CONTRIBUTING.md` or `docs/LAW_PORTING_PROCEDURE.md`, link to it rather than duplicating paragraphs.
* **Bilingual clarity:** Technical identifiers, types, commands, and standard section headings stay in crisp English; Korean statutory terms and legal explanations use exact Republic of Korea statutory terminology.

---

## 3. `CHANGELOG.md` Specification (Keep a Changelog 1.1.0)

`CHANGELOG.md` is mechanically checked by `npm run check:changelog` and CI.

### Required Structure
```markdown
# Changelog

## [Unreleased]

### Added
- <Single concise sentence describing a user/contributor-visible addition.>

### Changed
- <Single concise sentence describing a behavioral or architectural change.>

### Fixed
- <Single concise sentence describing a bug or formalization fix.>
```

### Strict Rules
1. **`## [Unreleased]` must always exist** at the top above released versions.
2. **Allowed subsection headings only:** `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed`, `### Security`.
3. **One bullet = one concise line (≤ 180 chars recommended):** State *what* changed and *why/impact*, not internal commit noise.
4. **PR Gate:** Every PR modifying code, laws, proofs, or docs must update `## [Unreleased]` unless labeled `skip-changelog`.
5. **Release Cut:** When tagging `vX.Y.Z`, move entries from `## [Unreleased]` into `## [X.Y.Z] - YYYY-MM-DD` and leave an empty `## [Unreleased]` section at the top.
