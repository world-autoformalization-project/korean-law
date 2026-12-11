# Well-Founded Semantics & Two-Phase Modification (`LexKernel` v0.6)

---

## 1. Unified Fixed-Point Normative Semantics

`solveWellFoundedPackage` (`src/application/wfs_solver.ts`) is the **sole canonical fixed-point solver** for inter-rule dependencies and defeasible overrides. When a rule set contains only `override` edges and 2-valued bodies, Van Gelder's Well-Founded Semantics coincides identically with Dung's Grounded Extension (`resolveGroundedOverrides` is retained strictly as a thin backward-compatible adapter).

---

## 2. Three-Valued Product Lattice $\mathcal{P}(R)^4$ & Typed `NormDependency`

Every `op: "ruleEffective"` condition carries an explicit `dependency?: NormDependency` (default `"normAccepted"`):

| `NormDependency` | Meaning | WFS Component |
|---|---|---|
| `"normValid"` | Rule is in force and not defeated by an `IN` `invalidate` edge | Derived from `invalidatorsOf(r)` and $A$ |
| `"conditionsSatisfied"` | Pure Layer-1 K3 satisfaction (`preK3 = t ∧ excK3 = f`) without burden or overrides | $C \in [L_C, U_C]$ |
| `"procedurallyEstablished"` | Layer-2/3 procedural body (`preAdj`, `excAdj`) WITHOUT defeat by `override` edges | $P \in [L_P, U_P]$ |
| `"normAccepted"` (default) | Procedurally established, passing `preActivation` modifiers, and NOT defeated by any `exclude`/`rebut`/`invalidate` attacker | $A \in [L_A, U_A]$ |
| `"legalEffectObtained"` | `normAccepted`, no blocking `postActivation` invalidation/conflict, and no error/unknown quantitative outputs | $E \in [L_E, U_E]$ |

### Three-Valued Body Bounds (Preventing `unknown → OUT` False Activation)

For each rule $r$:
- **Lower (definite) body** $\text{body}_L(r, \text{pos}, \text{neg})$: requires $\text{pre}_{\text{adj}} = \mathbf{t} \land \text{exc}_{\text{adj}} \neq \mathbf{t}$.
- **Upper (possible) body** $\text{body}_U(r, \text{pos}, \text{neg})$: requires $\text{pre}_{\text{adj}} \neq \mathbf{f} \land \text{exc}_{\text{adj}} \neq \mathbf{t}$.

Because $\text{body}_L \implies \text{body}_U$, an omitted precondition fact ($\text{pre}_{\text{adj}} = \mathbf{u}$) places $r$ into $U \setminus L = \text{UNDECIDED}$ (NEVER `OUT`). Consequently, any downstream rule $C := \neg \text{ruleEffective}(r)$ also remains `UNDECIDED` rather than falsely firing as `IN`.

---

## 3. Interval-Monotonic `preActivation` Modification Inside WFS

When `OverrideEdge` with `kind = "modify"` supplies a `preActivation` payload (`additionalPreconditions`, `additionalExceptions`, or `parameterMods` targeting `target.parameters`):
- **In $\Gamma_L(U_k)$ (definite acceptance):**
  - Restrictive guards (`additionalPreconditions`, `additionalExceptions`) are evaluated assuming all modifiers in $U_k$ apply (anti-monotone in $U_k$).
  - Undecided parameter modifiers $\Delta = (U_k \cap \text{ParamMod}(r)) \setminus \text{cur}_A$ are universally quantified ($\forall W \subseteq \Delta$, target must satisfy $\text{body}_L$).
- **In $\Gamma_U(L_k)$ (possible acceptance):**
  - Restrictive guards are evaluated assuming only definitely accepted modifiers in $L_k$ apply (anti-monotone in $L_k$).
  - Undecided parameter modifiers $\Delta = ((L_k \cup \text{cur}_A) \cap \text{ParamMod}(r)) \setminus L_k$ are existentially quantified ($\exists W \subseteq \Delta$, target satisfies $\text{body}_U$).

By Knaster–Tarski on the finite product lattice $\mathcal{P}(R)^4$, alternating iteration preserves:

$$\emptyset = L_0 \subseteq L_1 \subseteq \dots \subseteq L^* \subseteq U^* \subseteq \dots \subseteq U_1 \subseteq U_0 \subseteq R$$

and terminates in at most $4|R| + 1$ outer iterations on the 4-component product lattice $\mathcal{P}(R)^4$ (height $4|R|$) with zero parity bias; the implementation enforces a fail-fast convergence assertion at ceiling $4|R| + 2$.

---

## 4. Honest Parity-Exact Cycle Classification

Tarjan SCC decomposition over the signed dependency graph (`pos` vs `neg` edges) classifies the converged `undecidedSet` ($U_A^* \setminus L_A^*$) in polynomial time via parity-doubled BFS on $V \times \{0, 1\}$:

| `ConvergenceStatus` | Exact Mathematical Condition |
|---|---|
| `"CONVERGED"` | `undecidedSet` is empty ($L_A^* = U_A^*$). |
| `"EPISTEMICALLY_UNDECIDED"` | `undecidedSet` is non-empty, with **zero** negative cycles inside `undecidedSet` (caused purely by omitted facts / undecided slots). |
| `"WELL_FOUNDED_UNDECIDED"` | Every negative SCC in `undecidedSet` contains **only even-parity negative cycles** (may admit multiple 2-valued total stable models, e.g., mutual defeat $A \leftrightarrow B$). |
| `"ODD_CYCLE_UNDECIDED"` | At least one SCC in the converged `undecidedSet` contains an **odd-parity negative cycle** (e.g., $A \xrightarrow{+} B \xrightarrow{-} A$). Note: in general logic programs, an odd negative cycle does not by itself rule out a global 2-valued stable model when an external `IN` or undecided branch breaks the cycle; however, any node already defeated by a definitely `IN` attacker is eliminated from `undecidedSet` prior to classification, so `ODD_CYCLE_UNDECIDED` specifically flags an undefeated residual odd negative cycle inside the well-founded undecided core. |
