# Burden of Proof & Plane 2 Authority Policy (`LexKernel` v0.6)

---

## 1. Rosenberg Proposition Roles & Non-Mutating Per-Occurrence Resolution

Objective burden of proof (객관적 증명책임 분배 규범설) classifies statutory propositions into four roles:

| `PropositionRole` | Korean Term | `BurdenRole` | Party Bearing Non Liquet Risk |
|---|---|---|---|
| `"constitutive"` | 권리발생사실 | `"proponent"` | Party asserting rule activation (`proponentActor`) |
| `"impeditive"` | 권리장애사실 | `"opponent"` | Party opposing rule activation |
| `"extinctive"` | 권리소멸사실 | `"opponent"` | Party opposing rule activation |
| `"inhibitive"` | 권리저지사실 | `"opponent"` | Party opposing rule activation |

where `proponentActor = rule.proponentParty ?? getPositionBeneficiary(rule.effect)`.

### Canonical Non-Overlapping Precedence (Static Statute > Caller Input)

When a leaf (`fact`, `cmp`, or `slot`) is explicitly `unproven` or fails `effectiveStd` (under-proved), its burden bearer is resolved in strict precedence order (identical in TS and Lean 4):
1. **Tier 1 (Occurrence Spec):** `expr.burdenOfProof` (`bearer` + `role.toBurdenRole()`). Gate 2 (`INCONSISTENT_BURDEN_OF_PROOF_SPEC`) statically verifies that `bearer` matches `role` relative to `proponentActor`.
2. **Tier 2 (Statutory Slot Definition):** `slot.slotKind.burdenBearer` (for `normativeSlot`). Caller runtime input can NEVER hijack a Plane 1 statutory slot burden bearer.
3. **Tier 3 (Caller Input Fallback):** `inp.burdenBearer` ONLY when Tiers 1 and 2 are unspecified.

### Per-Occurrence Polarity Rule (No Global Fact Mutation)

At AST position with `(branch ∈ {preconditions, exceptions}, negatedInBranch ∈ Bool)`:

$$\text{effectiveNegated} = (\text{branch} = \text{exceptions}) \oplus \text{negatedInBranch}$$

$$\text{resolveUnproven} = \begin{cases} \text{effectiveNegated} & \text{if } \text{wantsRuleActive} = \text{true (proponent bears burden)} \\ \neg \text{effectiveNegated} & \text{if } \text{wantsRuleActive} = \text{false (opponent bears burden)} \end{cases}$$

Because resolution is computed **per AST occurrence** without mutating `FactMap`, a proponent bearing the burden on `unproven` $X$ fails **both** $X$ (`false`) and $\neg X$ (`false`), preventing tautological collapse of $X \lor \neg X \mapsto \text{true}$.

---

## 2. Omitted Inputs vs Explicit `unproven`: Layer 2 vs Layer 3 Truth Table

- **Omitted facts** (`undefined` / `.omitted` / `.missing`) and **`"undecided"` slots** ALWAYS remain $\mathbf{u}$ in **both** Layer 1 (`evalEpistemic`) and Layer 2 (`evalAdjudicative`).
- ONLY explicit `unproven` or insufficient `ProofStandard` triggers `resolveUnproven`.
- Consequently, the **Epistemic-to-Adjudicative Refinement Theorem** holds unconditionally:

$$\forall r, \sigma: \quad \llbracket r \rrbracket_{\text{epi}}(\sigma) \sqsubseteq \llbracket r \rrbracket_{\text{adj}}(\sigma)$$

| $\text{pre}_{\text{adj}}$ | $\text{exc}_{\text{adj}}$ | Layer 2 `evalAdjudicative` ($\text{pre}_{\text{adj}} \land_{K3} \neg_{K3} \text{exc}_{\text{adj}}$) | Layer 3 `evalBurdenActive` ($\text{pre}_{\text{adj}} = \mathbf{t} \land \text{exc}_{\text{adj}} \neq \mathbf{t}$) |
|---|---|---|---|
| $\mathbf{t}$ | $\mathbf{f}$ | $\mathbf{t}$ | `true` |
| $\mathbf{t}$ | $\mathbf{u}$ | $\mathbf{u}$ (open/omitted exception flagged) | `true` (civil pleading closure: unpleaded defense) |
| $\mathbf{t}$ | $\mathbf{t}$ | $\mathbf{f}$ | `false` |
| $\mathbf{u}$ | $\mathbf{f}$ / $\mathbf{u}$ | $\mathbf{u}$ | `false` |
| $\mathbf{u}$ | $\mathbf{t}$ | $\mathbf{f}$ | `false` |
| $\mathbf{f}$ | any | $\mathbf{f}$ | `false` |

---

## 3. Plane 2 Authority Model & `ExecutionMode` Enforcement

Plane 2 separates **institutional provenance** (`SourceTier`, WHO authored the citation) from **epistemic justification** (`ReasoningAuthority`, HOW the reasoning step is grounded) with **zero overlapping tags**:

- `SourceTier`: `"statute" | "supremeCourtEnBanc" | "constitutionalCourt" | "supremeCourtPanel" | "lowerCourt" | "agencyRuling" | "scholarlyCommentary" | "pluginInternal"`.
- `ReasoningAuthority` (ranked): `"experimentalHeuristic"(1) < "modelingAssumption"(2) < "scholarlyDoctrine"(3) < "judicialReasoning"(4) < "judicialHolding"(5) < "statutoryText"(6)`.
- Anti-authority-laundering invariant:
  1. `effectiveAuthority ≤ min(factorAuthority, aggregationAuthority)`.
  2. Heuristic `AggregationMethod` (`countScorecard`, `weightedThreshold`, `deterministicThreshold`) requires `aggregationAuthority ∈ {modelingAssumption, experimentalHeuristic}` and `sourceTier ∈ {pluginInternal, scholarlyCommentary}`.
  3. Any judicial `SourceTier` or `ReasoningAuthority ∈ {judicialHolding, judicialReasoning}` MUST cite a Korean court case number.

### Execution Modes (`evaluatePackageWithPlugin`)

| `ExecutionMode` | Allowed `effectiveAuthority` | Allowed `SourceTier` | Allowed `AggregationMethod` | Inadmissible Slot Handling |
|---|---|---|---|---|
| **`"strict"`** (default) | `statutoryText`, `judicialHolding` | `statute`, `supremeCourtEnBanc`, `constitutionalCourt`, `supremeCourtPanel` | `directRule`, `manualAdjudication` | Downgraded to `"undecided"` (stays $\mathbf{u}$ in L1/L2) + recorded in `downgradedSlots` |
| **`"interpretive"`** | `+ judicialReasoning`, `scholarlyDoctrine` | All except `pluginInternal` | `directRule`, `manualAdjudication` | Downgraded to `"undecided"` + recorded in `downgradedSlots` |
| **`"exploratory"`** | All valid (non-laundered) | All | All | Accepted; marks `heuristicDependent = true` whenever authority ≤ `modelingAssumption` |

### Transitive Authority Taint Propagation

Every `RuleEvaluationResult` records `effectiveAuthorityCeiling` and `heuristicDependent`:
- Directly from every accepted slot in the rule's `preconditions`, `exceptions`, or `quantitativeOutputs`.
- Transitively across `ruleEffective` dependencies and active `override`/`modify` attackers (`ceiling(target) := min(ceiling(target), ceiling(source))`), preventing heuristic conclusions from being laundered through downstream rules.
