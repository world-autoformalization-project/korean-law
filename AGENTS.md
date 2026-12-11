# AGENTS.md — LexKernel AI Agent Contribution Contract (v0.3)

> **READ FIRST.** This repository enforces strict **2-Plane Separation**, **Hexagonal/DDD Architecture**, **Korean Legal Hierarchy Alignment**, and **Zero-Drift Codegen Projection**. Every rule below is mechanically enforced by `npm run test:arch` (`tests/architecture.test.ts`) and `npm run harness`. Violations fail CI automatically.

---

## 1. Golden Architectural Rules (Mechanically Enforced)

1. **Plane 1 Purity (`Zero Interpretive Leakage`):**
   * `src/laws/**` and `lean/LexKernel/**` encode **ONLY 1st-order statutory text meaning**.
   * **NEVER** embed Supreme Court case citations (`대법원`, `전원합의체`, `헌재`, `판례`, case numbers like `2020다12345`), scholarly doctrines (`다수설`, `소수설`, `통설`, `학설`), or judicial factor lists inside ANY field of `src/laws/**` (`title`, `koreanSummaryTemplate`, `slot.label`, `condition.label`, `valueExpr.label`, `epistemicDevice.statement`, `validityEffect.reason`).
   * Leave open-textured statutory concepts as empty typed `StatutorySlot`s in `slots.ts`. Every declared slot MUST be used in `preconditions`, `exceptions`, or `quantitativeOutputs` (ghost slots fail Gate 2 with `UNUSED_DECLARED_SLOT`).
   * All case law / scholarly plugins belong exclusively in `src/interpretive/` (Plane 2) implementing `src/ports/interpretive_plugin.ts`.

2. **1 Paragraph = 1 Atomic Norm & Structured v0.3 Normative IR:**
   * **Atomic Norm Granularity:** Split distinct paragraphs with different subjects, Hohfeldian positions, or override/mutatis-mutandis roles into individual rules (`MULTI_PARAGRAPH_AGGREGATION` fails Gate 2 unless an inseparable norm carries an explicit `coupledArticleJustification`).
   * **Declarative Quantitative IR (`ValueExpr` & `BiTemporalTable`):** NEVER leave statutory math or decree tables in detached imperative TS calculators. Encode them declaratively in `StatutePackage.tables`, `ConditionExpr` (`cmpExpr`), and `StatutoryRule.quantitativeOutputs`.
   * **Multi-Anchor Bi-Temporal Evaluation (`EventTimeline` & `temporalAnchorKey`):** Declare `temporalAnchorKey` (e.g., `"earliestMortgageDate"`) on rules whose effective version depends on a specific legal event rather than dispute `asOf`.
   * **Civil Code Period Calculation (`TemporalEffect` & `temporal` condition):** Use 1st-class `src/domain/temporal_calc.ts` (민법 제157~161조) instead of manual boolean flags (`nextDayZeroHourReached`, `monthsBeforeExpiry`).
   * **Active Mutatis Mutandis (`MutatisMutandisExpander`):** Keep target rules pure; declare `mutatisMutandis` (with `termSubstitutions`, `factKeySubstitutions`, `excludedClauses`) so `expandMutatisMutandis` generates concrete derived rules automatically.
   * **Typed `ActionTerm` & Implicit Conflict Freedom:** Always use structured `actionTerm(actionId, "do" | "refrain", ...)` on `HohfeldPosition`. Any unresolved Hohfeldian (`DIRECT_OPPOSITE`, `CORRELATIVE_OPPOSITE`, `DEONTIC_POLARITY_CONFLICT`) or `LegalValidity` conflict without an explicit `overrides` edge fails Gate 2 (`IMPLICIT_HOHFELD_CONFLICT`).

3. **Korean Legal Hierarchy Alignment (`src/laws/<tier>/<slug>/`):**
   * Mirror the Republic of Korea statutory hierarchy strictly:
     * `src/laws/constitution/<slug>/` → every rule MUST have `rank: "constitution"`
     * `src/laws/statutes/<slug>/` → every rule MUST have `rank: "statute"`
     * `src/laws/decrees/<slug>/` → every rule MUST have `rank: "presidentialDecree"` AND a valid `delegatedFrom` pointing to a parent statute rule
     * `src/laws/ministerial_rules/<slug>/` → every rule MUST have `rank: "ministerialRule"` AND a valid `delegatedFrom`
   * Inside each law folder, split rules by real Korean statutory chapters/parts (`part*_*.ts`, `art*_*.ts`) — **NEVER** put an entire statute into a single God file.

4. **Hexagonal Dependency Direction (Enforced by `tests/architecture.test.ts`):**
   * `src/domain/**`: **PURE ONLY.** NO `node:*`, `src/infrastructure/**`, `src/application/**`, `src/laws/**`, `src/harness/**`, `src/interpretive/**`, `src/ports/**`.
   * `src/ports/**`: **CONTRACTS ONLY.** May import ONLY `src/domain/**` and `src/ports/**`.
   * `src/application/**` (including `src/application/projectors/**`): **PURE USE CASES & PROJECTORS.** NO `node:fs`, `node:child_process`, `src/infrastructure/**`, `src/laws/**`, `src/harness/**`, `src/interpretive/**`.
   * `src/laws/**`: **ZERO I/O.** NO `node:fs` or `node:child_process`. Load `source_texts.json` strictly via injected `SourceRepositoryPort`.
   * `src/harness/**`: **LAW-AGNOSTIC (OCP).** NEVER import a specific law folder (`../laws/statutes/...`); import ONLY `../laws/registry.ts`.
   * **Plane 1 → Plane 2 Firewall:** `domain/`, `ports/`, `application/`, `laws/` MUST NEVER import `src/interpretive/**`.

5. **Zero-Drift Formal Projection (`Lean 4` & `TLA+`):**
   * `lean/LexKernel/Generated/*.lean` is deterministically projected from `StatutePackage` via `projectToLean4`.
   * `tla/generated/*.tla` & `.cfg` are deterministically projected from `TemporalProtocolIR` (`projectToTlaPlus`) and `StatutePackage` (`projectStatuteNormsToTla`).
   * **NEVER** hand-edit files under `lean/LexKernel/Generated/` or `tla/generated/`. Regenerate via harness and verify zero drift in Gate 6.

6. **Mandatory Registry & Modular SRP Layout:**
   * Every directory under `src/laws/<tier>/<slug>/` MUST contain: `source_texts.json`, `slots.ts`, `rules/index.ts`, `protocols.ts`, `scenarios.ts`, `index.ts`.
   * Every law module MUST be registered in `src/laws/registry.ts` (unregistered folders fail `tests/architecture.test.ts`).

---

## 2. Standard Commands

```bash
# 1. Scaffold a new Korean law module (statutes | decrees | ministerial_rules | constitution)
npm run port-law -- --tier statutes --id labor_standards --statute-id KR-LAW-LABOR --title "근로기준법" --regime protectiveTeleological

# 2. Lock SHA-256 verbatim hashes after editing source_texts.json
npm run port-law -- --lock-all
# or single law:
npm run port-law -- --lock-hashes statutes/housing_lease

# 3. Run Architecture Fitness Tests (dependency boundaries, Plane 1 purity, projector purity, registry check)
npm run test:arch

# 4. Run full unit, legal-application, scenario, model-checker, and harness test suite
npm test

# 5. Run 7-Gate Formal Verification Harness, regenerate reports/ & generated Lean/TLA+ artifacts
npm run harness
```

---

## 3. Mandatory Pre-Commit Checklist (Agents & Humans)

- [ ] `source_texts.json` conforms to `schemas/source_texts.schema.json` and hashes are locked (`--lock-all`).
- [ ] All rules use typed `ActionTerm`, declarative `ValueExpr`/`TemporalEffect`, `temporalAnchorKey`, and have 0 `UNUSED_DECLARED_SLOT` and 0 `IMPLICIT_HOHFELD_CONFLICT`.
- [ ] Generated `lean/LexKernel/Generated/*.lean` and `tla/generated/*.tla` are 100% synchronized with Plane 1 IR.
- [ ] `npm run test:arch` passes (0 architecture or hierarchy violations).
- [ ] `npm test` passes (100% green).
- [ ] `npm run harness` passes Gates 1–6 (and Gate 7 in CI: `lean4-verify`, `tla-verify`, `typecheck`).
- [ ] Review generated `reports/<lawSlug>/backtranslation_audit.md` against the verbatim statutory text.
- [ ] Full SOP: see `docs/LAW_PORTING_PROCEDURE.md`.
