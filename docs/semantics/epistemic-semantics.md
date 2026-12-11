# Epistemic Semantics Specification (`LexKernel` v0.6)

---

## 1. Kleene Strong Three-Valued Logic ($K_3$)

All Layer-1 epistemic evaluations map into $\mathbb{T}_3 = \{\mathbf{t}, \mathbf{f}, \mathbf{u}\}$ ordered by the information lattice $\mathbf{u} \sqsubseteq \mathbf{t}$ and $\mathbf{u} \sqsubseteq \mathbf{f}$:

- $\neg_{K3}(\mathbf{t}) = \mathbf{f}$, $\neg_{K3}(\mathbf{f}) = \mathbf{t}$, $\neg_{K3}(\mathbf{u}) = \mathbf{u}$.
- $a \land_{K3} b = \mathbf{f}$ if either is $\mathbf{f}$; $\mathbf{t}$ if both are $\mathbf{t}$; else $\mathbf{u}$.
- $a \lor_{K3} b = \mathbf{t}$ if either is $\mathbf{t}$; $\mathbf{f}$ if both are $\mathbf{f}$; else $\mathbf{u}$.

Every connective is monotone with respect to $\sqsubseteq$ and satisfies involution ($\neg\neg a = a$) and De Morgan laws (mechanically proved in [`lean/LexKernel/Core.lean`](../../lean/LexKernel/Core.lean)).

---

## 2. Proof Standard Hierarchy & Single Precedence Rule

`ProofStandard` forms a strict total order:

$$\text{primaFacie}(1) < \text{highProbability}(2) < \text{beyondReasonableDoubt}(3)$$

`meetsProofStandard(actual, required) ⇔ level(actual) ≥ level(required)`.

**Canonical Effective Proof Standard (identical in TS Epistemic, TS Adjudicative, and Lean 4):**
- On `op: "fact"` / `op: "cmp"`: `effectiveStd = expr.burdenOfProof?.standard ?? expr.requiredProofStandard`.
- On `op: "slot"`: `effectiveStd = expr.burdenOfProof?.standard ?? slot?.proofStandard`.
- Gate 2 (`CONFLICTING_PROOF_STANDARD`) rejects any node declaring contradictory standards.

For any `EpistemicStatus` input:
- `proved(std)` → $\mathbf{t}$ if `meetsProofStandard(std, effectiveStd)`, else $\mathbf{u}$.
- `disproved(std)` → $\mathbf{f}$ if `meetsProofStandard(std, effectiveStd)`, else $\mathbf{u}$.
- `legalFiction` / `presumed` → $\mathbf{t}$.
- `unproven` / omitted (`undefined`) / `"undecided"` slot → $\mathbf{u}$.

---

## 3. Three-State Nullable Values & Conservative Partial `ValueExpr`

Numeric fact inputs distinguish **three** states (preventing JS `null → 0` coercion and silent omission):
1. **`.missing` (`undefined`)**: Unknown / omitted → yields `status: "unknown"` (`none` in Lean).
2. **`.nullVal` (`null`)**: Confirmed absence (e.g., no municipal ordinance enacted) → `!= null` evaluates to $\mathbf{f}$, `== null` evaluates to $\mathbf{t}$, relational operators (`<, <=, >, >=`) yield $\mathbf{u}$.
3. **`.num(v)` (concrete number, incl. `0`)**: Confirmed numeric value (e.g., `0 bps` rent freeze ordinance) → `!= null` evaluates to $\mathbf{t}$.

### `ValueExpr.if` (`optIf`): K3 Conservative Partial Evaluation with Identical-Branch Collapse

When `cond` evaluates to $\mathbf{u}$:
- If **both** `thenExpr` and `elseExpr` evaluate to `known` with the **exact same value** $v$, `if` collapses to `known(v)`.
- Otherwise, `if` returns `unknown` carrying the union of `unknownDependencies`.

> **Important Scope Clarification (Not Full Supervaluation):**
> This rule is **$O(1)$ compositional K3 conservative partial evaluation with identical-branch collapse**, NOT van Fraassen supervaluation over shared variables. For example, $( \text{if } P \text{ then } 100 \text{ else } 0 ) + ( \text{if } P \text{ then } 0 \text{ else } 100 )$ with $P = \mathbf{u}$ evaluates conservatively to $\mathbf{u}$ (not $100$). Soundness is strictly preserved (never produces a false determinate value); completeness over correlated symbolic variables is deferred to SMT/symbolic backends.

---

## 4. `guardedFallback` Anti-Bypass Semantics

For `{ op: "guardedFallback", canonicalKeys, disablePolicy, primary, fallback }`:
- Let $\mathit{present}(k)$ hold iff `facts[k] !== undefined || timeline.events[k] !== undefined` (in Lean: `isPresent` / `hasEvent_k`).
- `canonicalPresent` is $\bigvee_{k \in \text{canonicalKeys}} \mathit{present}(k)$ under `"anyPresentDisablesFallback"` (default), or $\bigwedge_{k} \mathit{present}(k)$ under `"allPresentDisablesFallback"`.
- Evaluation:

$$\llbracket \text{guardedFallback}(p, f) \rrbracket = \begin{cases} \llbracket p \rrbracket & \text{if } \text{canonicalPresent} = \text{true} \\ \llbracket f \rrbracket & \text{if } \text{canonicalPresent} = \text{false} \end{cases}$$

Once canonical inputs are present, `fallback` is completely unreachable—preventing coarse ratios or approximate month counts from bypassing statutory caps or calendar windows.

---

## 5. Layer-1 Rule Equation

$$\llbracket r \rrbracket_{\text{epi}}(\sigma) = \llbracket r.\text{preconditions} \rrbracket_{\text{epi}}(\sigma) \land_{K3} \neg_{K3} \llbracket r.\text{exceptions} \rrbracket_{\text{epi}}(\sigma)$$

(where absent `exceptions` defaults to $\mathbf{f}$).
