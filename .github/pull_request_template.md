## Summary
<!-- Describe WHAT changed and WHY in 2–4 concise bullets. Follow docs/DOCUMENTATION_GUIDELINES.md. -->
- Scope / Target Module:
- Change Category (select **ONE** primary concern — see `CONTRIBUTING.md` Functional PR Splitting Policy):
  - [ ] `feat(core)` Core engine / IR / evaluator / projector
  - [ ] `feat(law)` New Korean statute or decree port (Plane 1)
  - [ ] `fix(law)` Statutory amendment sync or formalization fix
  - [ ] `test(legal)` Adversarial legal application verification
  - [ ] `docs` README / module docs / guidelines / changelog
  - [ ] `chore(ci)` CI / pre-commit / tooling
- Stacked PR dependency (if applicable): `None` *(or `Depends on #<PR>`)*

## Mandatory Verification Checklist (Humans & AI Agents)
- [ ] **Functional PR Scope:** This PR covers a single cohesive concern without mixing unrelated engine, statute, or docs changes.
- [ ] **Plane 1 Purity:** No case-law citations or scholarly doctrine leaked into `src/laws/**` or `lean/LexKernel/**`.
- [ ] **Korean Legal Hierarchy:** Directory tier matches `NormRank` and subordinate decrees/rules declare `delegatedFrom`.
- [ ] **Hashes & Zero-Drift Projections:** `npm run port-law -- --lock-all` and `npm run sync-projections` run with 0 drift.
- [ ] **Documentation & Changelog:** Relevant module `README.md` updated and concise bullet added under `## [Unreleased]` in `CHANGELOG.md` (or PR labeled `skip-changelog`).
- [ ] **Local Gates Passed:** `npm run check:changelog`, `npm run test:arch`, `npm test`, and `npm run harness` all green.
- [ ] **Back-Translation Audit:** Reviewed `reports/<lawSlug>/backtranslation_audit.md` against verbatim statutory text (if statute IR changed).
