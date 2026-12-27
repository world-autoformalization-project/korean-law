# Contributing to `world-autoformalization-project/korean-law`

Thank you for contributing to the formalization of Korean statutory law. This guide defines the mandatory workflow for both **human contributors** and **AI coding agents**.

> **AI Coding Agents:** Also read [`AGENTS.md`](AGENTS.md) and [`docs/LAW_PORTING_PROCEDURE.md`](docs/LAW_PORTING_PROCEDURE.md) before modifying any file.

---

## 1. Branch Protection & No Direct Pushes to `main`

* **`main` is strictly protected.** Direct pushes to `main` are blocked both locally (`.githooks/pre-commit`) and on GitHub (Branch Protection Rules).
* All work—including documentation, CI updates, and hotfixes—must be submitted via a **Pull Request** from a dedicated feature branch.
* Required CI checks before merge:
  1. TypeCheck, ArchTest, Unit Tests & 7-Gate Harness (Node 24)
  2. Lean 4 Kernel Proof Verification (lake build)
  3. TLA+ TLC Temporal & Normative Model Checking
  4. Docs, Changelog & PR Hygiene

---

## 2. Functional PR Splitting Policy (Small, Atomic PRs)

Following industry best practices (Google Engineering Practices — Small CLs), **every Pull Request must represent exactly ONE cohesive functional concern**.

### Allowed PR Scopes (Split along these boundaries)

| PR Type | Branch Prefix | Scope Example |
| :--- | :--- | :--- |
| **Core Engine Feature** | `feat/core-<topic>` | Adding a new IR primitive or domain evaluator (`lean/LexKernel/NormativeIR/`, `lean/LexKernel/Application/`) |
| **Statute Porting** | `feat/law-<slug>` | Porting one Korean statute or decree (`src/laws/<tier>/<slug>/` + projections + tests) |
| **Legal Amendment Sync** | `fix/law-<slug>-amendment` | Updating `source_texts.json`, hashes, rules, and projections for a promulgated amendment |
| **Formal Proofs / Protocols** | `feat/formal-<topic>` | Adding Lean 4 theorems or TLA+ protocol specs |
| **Adversarial Verification** | `test/legal-<slug>` | Adding boundary/adversarial legal application test cases |
| **Documentation / Guides** | `docs/<topic>` | Updating `README.md`, module READMEs, `CONTRIBUTING.md`, or SOPs |
| **CI / Tooling / Hooks** | `chore/ci-<topic>` | Updating GitHub Actions, pre-commit hooks, or scaffolding CLI |

### Anti-Patterns (Will Be Requested to Split)
* ❌ Mixing a core domain/engine refactor with porting a brand-new statute in the same PR.
* ❌ Mixing mechanical formatting/documentation rewrites with behavioral rule changes.
* ❌ Submitting a mega-PR touching multiple unrelated statutes at once.

### Stacked PR Workflow (When Changes Depend on Each Other)
If a new statute port depends on a core engine feature not yet merged to `main`:
1. Open **PR #1** (`feat/core-xyz` → `main`) containing *only* the core engine change and core unit tests.
2. Branch **PR #2** (`feat/law-abc` → `feat/core-xyz`) containing *only* the statute port using the new engine API.
3. State the stack order in PR #2's description (`Depends on #1`). Once PR #1 merges, retarget PR #2 to `main`.

---

## 3. Commit Message Convention (Conventional Commits 1.0.0)

Both commit messages (enforced by `.githooks/commit-msg`) and PR titles (enforced by CI) must follow [Conventional Commits 1.0.0](https://www.conventionalcommits.org/):

```text
<type>(<optional-scope>): <concise imperative summary>
```

* **Allowed types:** `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `ci`, `perf`, `build`, `revert`
* **Examples:**
  * `feat(law): formalize Housing Lease Protection Act Art. 3-3 atomic rules`
  * `fix(temporal): handle leap-year February month-end under Civil Code Art. 160`
  * `docs(readme): distribute module READMEs and add CHANGELOG guidelines`
  * `ci(harness): enforce changelog update and Conventional PR title`

---

## 4. Local Setup & Pre-commit Hooks

After cloning, enable the repository's Git hooks immediately:

```bash
npm run hooks:install
```

This sets `git config core.hooksPath .githooks` and activates:
* **`.githooks/pre-commit`:**
  1. Blocks accidental commits directly on `main`.
  2. Runs `npm run test:arch` (ArchRules 1–10: Hexagonal boundaries, Plane 1/2 firewall, Korean hierarchy, doc coverage).
  3. Runs `npm test` (full unit, scenario, model-checker, and adversarial legal suite).
  4. Runs `npm run harness` (7-Gate verification + Lean export and zero-drift report/TLA+ check).
  5. Validates `CHANGELOG.md` formatting (`npm run check:changelog`).
* **`.githooks/commit-msg`:** Rejects commit messages that violate Conventional Commits 1.0.0.

If you use the Python [`pre-commit`](https://pre-commit.com/) framework, `.pre-commit-config.yaml` is also provided (`pre-commit install`).

---

### Running the CI suites locally

The [verification action](.github/actions/verification-tools/action.yml) installs [elan v4.5.0](https://github.com/leanprover/elan/releases/tag/v4.5.0) on Linux. The TLC job uses Java 21 and Ant to build the [upstream sources](https://github.com/tlaplus/tlaplus/tree/cc8aa015febd8504d74f19b475da489848af9de9/tlatools/org.lamport.tlatools) at the revision recorded in the previously verified v1.8.0 binary. The release service can replace that binary under the same URL. The action verifies the SHA-256 of the commit archive before extraction. To upgrade, check the upstream changes, update both the revision and archive digest, then use the resulting JAR to run `npm run tla:check` including the expected counterexamples. A failed digest check stops the build. Lean itself follows [lean-toolchain](lean/lean-toolchain). Only downloads and transient installation failures are retried. Proof, scenario and model-checking failures are final for the attempt.

`npm test` still builds both engines and runs the full Rust and Node test inventory. The hook runs that command in full. CI partitions the same Node files once per workflow. [The test plan](scripts/verification.mjs) assigns toolchain users to the native job, independent scenarios to workers, and kernel and adversarial tests to the final harness. It checks that all files occur exactly once before dispatch. Keep tests that invoke a compiler or rebuild the CLI in the native group. Scenario files are assigned by descending cost to the lightest group. These estimates affect scheduling only. New filenames default to one unit. Revisit the estimates after sustained changes in the scenario job timings. The local full suite and CI scenarios pass ordered file lists to Node’s process-isolated test runner so long cases can start early.

The native CI job runs `npm run test:arch -- --native-suite` and `npm test -- --native-suite`. Each builds the production executable and Rust adapter. The architecture suite still inspects all Lean source files. The separate required Lean job runs the full default `lake build`, including proofs and regression modules. Local verification commands without the suite flag retain the full build. The `eval` and `enact` wrappers build the same executable as the native job.

After a successful local build, use `node scripts/run.mjs test-suites` to list the scenario groups and `npm test -- --scenario-suite suite-1` to reproduce a single group. `npm run harness` builds locally and checks projections and integration tests. The CI jobs consume only the two tested binaries by artifact ID from the same run. The required harness job fails if the build or any group did not succeed. Lean proofs, TLC and repository hygiene keep separate required checks.

## 5. Changelog & Documentation Updates

* Every PR that changes code, laws, proofs, tooling, or documentation **must add a concise 1-line bullet under `## [Unreleased]` in `CHANGELOG.md`** (unless explicitly labeled `skip-changelog` for trivial typo/CI-only fixes).
* Follow [`docs/DOCUMENTATION_GUIDELINES.md`](docs/DOCUMENTATION_GUIDELINES.md): keep root `README.md` high-level and place module-specific details in the corresponding `<module>/README.md`.

---

## 6. Submitting a Pull Request

1. Ensure your branch is up to date with `main` (or your base branch in a stack).
2. If you edited `source_texts.json` or IR rules, run:
   ```bash
   npm run port-law -- --lock-all
   npm run sync-projections
   npm run harness
   ```
3. Inspect the generated `reports/<lawSlug>/backtranslation_audit.md` against the verbatim statutory text.
4. Open a PR using `.github/pull_request_template.md`, complete every checkbox honestly, and wait for all CI checks to pass.
5. Confirm the latest head is up to date, all four required checks succeeded on that revision and required reviews are satisfied. Squash-merge through GitHub, then verify the merge on `main`. If the head changes, recheck CI.
