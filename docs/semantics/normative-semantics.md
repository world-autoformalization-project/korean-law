# Normative Semantics Specification (`LexKernel` v0.6)

> **Single Mathematical Source of Truth.** TypeScript (`src/`), Lean 4 (`lean/LexKernel/`), and TLA+ (`tla/generated/`) are conforming backends implementing the semantics specified in `docs/semantics/`.

---

## 1. Plane 1 Atomic Norm Tuple

A Plane 1 `StatutoryRule` is a pure tuple:

$$r = \langle \mathit{id}, \mathit{rank}, \mathit{cat}, \mathit{regime}, \tau, \mathit{anc}, \mathit{params}, \mathit{pre}, \mathit{exc}, \mathit{slots}, \mathit{eff}, \mathit{prop}, \mathit{val}, \mathit{quant}, \mathit{ov}, \mathit{mm} \rangle$$

where:
- $\mathit{rank} \in \{\text{contract}(1) < \text{localOrdinance}(2) < \text{ministerialRule}(3) < \text{presidentialDecree}(4) < \text{statute}(5) < \text{constitution}(6)\}$ (Kelsenian norm hierarchy).
- $\mathit{cat} \in \{\text{conduct}, \text{constitutive}, \text{competence}, \text{evidentiary}\}$ is orthogonal to defeasibility.
- $\tau = [\tau_{\text{from}}, \tau_{\text{to}})$ is a half-open bi-temporal effective interval evaluated against `resolveAnchorDate(timeline, anc)`.
- $\mathit{params}$ declares modifiable named parameters (`ValueExpr.op = "param"`) referenced by $\mathit{pre}$ / $\mathit{exc}$ / $\mathit{quant}$.
- $\mathit{eff}$ is a typed Hohfeldian position over structured `ActionTerm(actionId, polarity ∈ {do, refrain}, qualifiers)`.
- $\mathit{prop} = r.\text{proponentParty} \mathbin{??} \text{getPositionBeneficiary}(r.\text{eff})$ is the procedural proponent role.
- $\mathit{val} \in \text{LegalValidity} \cup \{\text{null}\}$ separates norm-specific non-invalidation (`notInvalidated(r)`) from global validity (`valid`).

---

## 2. Four-Layer Normative Evaluation Pipeline

Every evaluation separates four distinct judgments so factual uncertainty, procedural burden of proof, defeasible norm conflict, and post-activation legal effects are never conflated:

| Layer | Function | Codomain | Semantics |
|---|---|---|---|
| **L1. Epistemic** | $\llbracket r \rrbracket_{\text{epi}}(\sigma)$ | $\mathbb{T}_3$ | Pure Kleene $K_3$ over facts, slots, `guardedFallback`, and conservative partial `ValueExpr` ([`epistemic-semantics.md`](epistemic-semantics.md)). |
| **L2. Adjudicative** | $\llbracket r \rrbracket_{\text{adj}}(\sigma)$ | $\mathbb{T}_3$ | Per-occurrence Rosenberg burden resolution on explicit `unproven` / under-proved inputs; omitted facts & `"undecided"` slots stay $\mathbf{u}$ ([`burden-of-proof.md`](burden-of-proof.md)). |
| **L3. Procedural & WFS Applicability** | $\text{WFS}(R, \sigma)$ | $\{\text{IN}, \text{OUT}, \text{UNDECIDED}\}$ | Civil pleading closure (`preAdj = t ∧ excAdj ≠ t`) + 3-valued Van Gelder AFP over `(A, P, C, E)` product lattice & `preActivation` modifiers ([`well-founded-semantics.md`](well-founded-semantics.md)). |
| **L4. Legal Effect & Global Constraints** | $\text{Effect}(R, \sigma)$ | Bound `HohfeldPosition` + adjusted `ComputedValues` | `postActivation` modifiers (unified priority), post-modification conflict detection, concrete `LegalEntity` binding, and multi-relation `GlobalConstraintSpec`. |

---

## 3. Non-Overlapping Boundaries: `exceptions` vs `OverrideKind` vs `RuleModification`

To eliminate semantic overlap between intra-rule provisos, inter-rule defeat, and norm modification:

1. **Intra-Rule `exceptions` (Statutory Proviso / 단서):**
   - Fact/slot carve-outs belonging to the *same* atomic norm (no independent `NormRank` or `HohfeldPosition`).
   - Omitted exception facts yield $\mathbf{u}$ in L1/L2 and do not defeat L3 civil pleading closure unless affirmatively proved ($\mathbf{t}$) or resolved $\mathbf{t}$ under Non Liquet.
2. **Inter-Rule Defeating `OverrideEdge` (`kind ∈ {exclude, rebut, invalidate}`):**
   - **`exclude`** (default): Conditional/special-law non-application (`lexSpecialis`, `notwithstandingClause`). Target remains `normValid`; status becomes `OVERRIDDEN`.
   - **`rebut`**: Direct normative contradiction (`checkHohfeldContradiction` OR `describeValidityIncompatibility` on the same actor pair & base action). Enforced by Gate 2 (`REBUT_WITHOUT_CONFLICT_USE_EXCLUDE`).
   - **`invalidate`**: Destroys norm validity (`normValid = f`, status `INVALIDATED`, carries `invalidationScope ∈ {abInitio, prospective, interPartes}`). Requires $\mathit{rank}(\text{attacker}) \ge \mathit{rank}(\text{target})$ or $\mathit{cat}(\text{attacker}) = \text{competence}$.
3. **Inter-Rule Non-Defeating `OverrideEdge` (`kind = "modify"`):**
   - Never masks an unresolved Hohfeld contradiction in `conflict_detector.ts`.
   - Split cleanly into two disjoint phases:
     - **`preActivation`** (`additionalPreconditions`, `additionalExceptions`, `parameterMods` targeting `target.parameters` only): evaluated **inside** L3 WFS before target acceptance.
     - **`postActivation`** (`actionPatch`, `quantitativeMods` targeting `target.quantitativeOutputs` only, `validityOverride`): evaluated **after** L3 acceptance.
   - **Unified Priority Policy:** Active modifiers are sorted descending by `(NORM_RANK_LEVEL[rank], effectiveFrom, id asc)`. Across **all** `ActionTermModification` fields (`actionId`, `polarity`, `verb`, `object`, `label`, `qualifiersPatch[k]`), `validityOverride`, and `replace` quantitative mods, the highest-priority writer wins; equal-priority writers with unequal values emit an explicit `ModificationConflict`.
   - **Gate 2 Disjointness:** A single rule may not emit both a defeating edge and a `modify` edge to the same `targetRuleId` (`CONFLICTING_OVERRIDE_KINDS`).

---

## 4. Hohfeldian Involution & Post-Modification Conflict Detection

For any Hohfeldian position $p$, correlative $\mathsf{C}$ and opposite $\mathsf{O}$ satisfy:

$$\mathsf{C}(\mathsf{C}(p)) = p, \qquad \mathsf{O}(\mathsf{O}(p)) = p, \qquad \mathsf{C}(\mathsf{O}(p)) = \mathsf{O}(\mathsf{C}(p))$$

Runtime conflict detection (`detectRuntimeConflicts` and `evaluateMultiRelationCase`) ALWAYS inspects **post-modification** effective positions `withReplacedPositionAction(r.effect, effectiveActionSpec)` and `effectiveValidity`.

---

## 5. Multi-Relation Instantiation & Global Constraints

Plane 1 rules remain role-abstract (`tenant`, `landlord`, `court`). `evaluateMultiRelationCase` evaluates each `LegalRelationInstance` in abstract role space, applies post-modification effects, binds concrete `LegalEntity` IDs via `RelationBinding`, and enforces declarative `GlobalConstraintSpec`s over shared scopes (`objectBindings[scopeObjectRole]`):
- **`proRataAggregateCap`:** Whenever $\sum_{i=1}^n a_i > C$ on a shared scope, each allocation is reduced via exact integer floor arithmetic (`BigInt`):
  $$a'_i = \left\lfloor \frac{a_i \cdot C}{\sum_{j=1}^n a_j} \right\rfloor \implies \sum_{i=1}^n a'_i \le C$$
  Missing/unknown values yield `UNKNOWN_DEPENDENCIES`; disagreeing caps under `requireEqual` yield `CAP_DISAGREEMENT`.
- **`exclusivityMutex`:** Flags or resolves concurrent activations exceeding `maxConcurrent` on a shared object/entity scope.
