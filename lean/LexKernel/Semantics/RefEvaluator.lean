import LexKernel.Semantics.JudgmentIR

/-!
# LexKernel.Semantics.RefEvaluator — Hybrid `List Bool` AFT Judgment-WFS Reference Evaluator (v0.7 S6)

Implements the canonical, executable, law-agnostic Well-Founded Semantics over
`CoreProgram` using a **hybrid `List Bool` finite lattice**:
- **Execution representation:** `mkBoolList n f : List Bool` materializes each step as a concrete
  list for evaluation and reduction by `decide`.
- **Proof interface:** total lookup `getBool xs i`, pointwise order `stateLe n a b`, and lattice
  height measure `countUpTo k xs` support the proof of `aft_wfs_converges_and_consistent`
  in `KernelTheorems` for well-formed programs and environments.

State encoding for a `CoreProgram` with `n = prog.rules.length` and `m = prog.judgments.length`:
- Total lattice size `N = n + m`.
- Index `i < n` represents **rule `i` is accepted** (`IN` in `L`, `IN ∪ UNDECIDED` in `U`).
- Index `n + j` (`j < m`) represents **judgment `j` is established** (`must` in `L`, `may` in `U`).
-/

namespace LexKernel.Semantics

/-! ## 1. Hybrid `List Bool` Finite Lattice & 4 Core Lemmas -/

def mkBoolListAux (offset : Nat) : Nat → (Nat → Bool) → List Bool
  | 0, _     => []
  | k + 1, f => f offset :: mkBoolListAux (offset + 1) k f

/-- Materialize `f 0, f 1, ..., f (n - 1)` as a concrete `List Bool`. -/
def mkBoolList (n : Nat) (f : Nat → Bool) : List Bool :=
  mkBoolListAux 0 n f

/-- Total boolean lookup into a `List Bool` (out-of-bounds = `false`). -/
def getBool : List Bool → Nat → Bool
  | [], _          => false
  | b :: _, 0      => b
  | _ :: bs, i + 1 => getBool bs i

/-- Pointwise order `a ≤ b` on the first `n` indices of a `List Bool`. -/
def stateLe (n : Nat) (a b : List Bool) : Prop :=
  ∀ i, i < n → getBool a i = true → getBool b i = true

/-- Pointwise equality on the first `n` indices. -/
def stateEq (n : Nat) (a b : List Bool) : Prop :=
  ∀ i, i < n → getBool a i = getBool b i

/-- Number of `true` bits among indices `0 .. k - 1` (lattice height measure). -/
def countUpTo : Nat → List Bool → Nat
  | 0, _      => 0
  | k + 1, xs => countUpTo k xs + (if getBool xs k then 1 else 0)

def allFalse (n : Nat) : List Bool := mkBoolList n (fun _ => false)
def allTrue  (n : Nat) : List Bool := mkBoolList n (fun _ => true)

private theorem getBool_mkBoolListAux (offset n : Nat) (f : Nat → Bool) (i : Nat) (hi : i < n) :
    getBool (mkBoolListAux offset n f) i = f (offset + i) := by
  induction n generalizing offset i with
  | zero => omega
  | succ k ih =>
    cases i with
    | zero =>
      simp [mkBoolListAux, getBool]
    | succ i' =>
      simp only [mkBoolListAux, getBool]
      have h := ih (offset + 1) i' (by omega)
      rw [h]
      have hEq : offset + 1 + i' = offset + (i' + 1) := by omega
      rw [hEq]

/-- Lemma 1: Indexing into `mkBoolList n f` returns `f i` for all `i < n`. -/
theorem getBool_mkBoolList (n : Nat) (f : Nat → Bool) (i : Nat) (hi : i < n) :
    getBool (mkBoolList n f) i = f i := by
  unfold mkBoolList
  rw [getBool_mkBoolListAux 0 n f i hi, Nat.zero_add]

private theorem length_mkBoolListAux (offset n : Nat) (f : Nat → Bool) :
    (mkBoolListAux offset n f).length = n := by
  induction n generalizing offset with
  | zero => rfl
  | succ k ih => simp [mkBoolListAux, ih]

/-- Length of `mkBoolList n f` is `n`. -/
theorem length_mkBoolList (n : Nat) (f : Nat → Bool) :
    (mkBoolList n f).length = n :=
  length_mkBoolListAux 0 n f

/-- Pointwise equality on length-`n` `List Bool`s implies structural equality (`=`). -/
theorem stateEq_imp_eq {n : Nat} {a b : List Bool}
    (ha : a.length = n) (hb : b.length = n) (heq : stateEq n a b) : a = b := by
  induction n generalizing a b with
  | zero =>
    cases a with
    | nil =>
      cases b with
      | nil => rfl
      | cons _ _ => simp at hb
    | cons _ _ => simp at ha
  | succ k ih =>
    cases a with
    | nil => simp at ha
    | cons x xs =>
      cases b with
      | nil => simp at hb
      | cons y ys =>
        have hxy : x = y := heq 0 (by omega)
        have htail : xs = ys := ih (by simpa using ha) (by simpa using hb) (fun i hi => by
          have := heq (i + 1) (by omega)
          simpa [getBool] using this)
        rw [hxy, htail]

theorem stateLe_refl (n : Nat) (a : List Bool) : stateLe n a a :=
  fun _ _ h => h

theorem stateLe_trans {n : Nat} {a b c : List Bool}
    (h1 : stateLe n a b) (h2 : stateLe n b c) : stateLe n a c :=
  fun i hi ha => h2 i hi (h1 i hi ha)

theorem stateLe_antisymm {n : Nat} {a b : List Bool}
    (h1 : stateLe n a b) (h2 : stateLe n b a) : stateEq n a b := by
  intro i hi
  cases ha : getBool a i with
  | false =>
    cases hb : getBool b i with
    | false => rfl
    | true =>
      have := h2 i hi hb
      rw [ha] at this; cases this
  | true =>
    exact (h1 i hi ha).symm

theorem stateLe_allFalse (n : Nat) (a : List Bool) : stateLe n (allFalse n) a := by
  intro i hi h
  unfold allFalse at h
  rw [getBool_mkBoolList n _ i hi] at h
  cases h

theorem stateLe_allTrue (n : Nat) (a : List Bool) : stateLe n a (allTrue n) := by
  intro i hi _
  unfold allTrue
  rw [getBool_mkBoolList n _ i hi]

/-- Lemma 2: `countUpTo k xs ≤ k`. -/
theorem countUpTo_le (k : Nat) (xs : List Bool) : countUpTo k xs ≤ k := by
  induction k with
  | zero => simp [countUpTo]
  | succ j ih =>
    simp only [countUpTo]
    cases getBool xs j <;> simp <;> omega

/-- Lemma 3: `stateLe k a b → countUpTo k a ≤ countUpTo k b`. -/
theorem countUpTo_mono {k : Nat} {a b : List Bool} (hle : stateLe k a b) :
    countUpTo k a ≤ countUpTo k b := by
  induction k with
  | zero => simp [countUpTo]
  | succ j ih =>
    simp only [countUpTo]
    have ih' := ih (fun i hi ha => hle i (by omega) ha)
    cases ha : getBool a j with
    | false =>
      cases getBool b j <;> simp <;> omega
    | true =>
      have hb := hle j (by omega) ha
      rw [hb]; simp; omega

/-- Lemma 4: If `a ≤ b` and `countUpTo k a = countUpTo k b`, then `stateEq k a b`! -/
theorem countUpTo_eq_imp {k : Nat} {a b : List Bool}
    (hle : stateLe k a b) (heq : countUpTo k a = countUpTo k b) :
    stateEq k a b := by
  induction k with
  | zero => intro i hi; omega
  | succ j ih =>
    simp only [countUpTo] at heq
    have hleJ : stateLe j a b := fun i hi ha => hle i (by omega) ha
    have hMonoJ : countUpTo j a ≤ countUpTo j b := countUpTo_mono hleJ
    have hBitEq : getBool a j = getBool b j := by
      cases ha : getBool a j with
      | false =>
        cases hb : getBool b j with
        | false => rfl
        | true => rw [ha, hb] at heq; simp at heq; omega
      | true =>
        exact (hle j (by omega) ha).symm
    have hCountEq : countUpTo j a = countUpTo j b := by
      rw [hBitEq] at heq; omega
    have hPrev := ih hleJ hCountEq
    intro i hi
    by_cases hij : i = j
    · subst hij; exact hBitEq
    · exact hPrev i (by omega)

/-! ## 2. Generic AFT Alternating Fixed-Point Engine over `List Bool` -/

/-- Monotone inner fixed-point loop `lfp(F)` starting from `cur` (`allFalse n`). -/
def lfpLoop (F : List Bool → List Bool) : Nat → List Bool → List Bool
  | 0, cur        => cur
  | fuel + 1, cur =>
    let nxt := F cur
    if nxt == cur then cur else lfpLoop F fuel nxt

/-- For monotone, length-preserving F on n bits, this is the least fixed
    point. See `computeLfp_spec` for the hypotheses. -/
def computeLfp (n : Nat) (F : List Bool → List Bool) : List Bool :=
  lfpLoop F n (allFalse n)

/-! ## 3. CoreProgram Condition & Judgment-WFS Operator `Γ_prog` -/

/-- Returns `true` iff some active rule `k ∈ state` invalidates `rIdx`. -/
def ruleInvalidated (prog : CoreProgram) (rIdx : Nat) (state : List Bool) : Bool :=
  (List.range prog.rules.length).any (fun k =>
    match prog.rules[k]? with
    | none => false
    | some rk => getBool state k && rk.invalidates.contains rIdx)

/-- Exact AFT 3-valued condition evaluation under split polarity `(posState, negState)`:
    - `posState` supplies positive `judgment`/`normValid` lookups (monotone).
    - `negState` supplies negative `judgment`/`normValid` lookups (anti-monotone).
    - `negated`: global polarity (`false` on top-level `pre`, `true` on top-level `exc`, flipped by `cNot`),
      so `resolveUnprovenUnderBurden` receives `branch := .preconditions, negatedInBranch := negated`
      with ZERO double-negation! -/
def evalAtomPolarity
    (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (proponent : String) (negated : Bool)
    (posState negState : List Bool) : CoreAtom → ApproxResult ApproxBool
  | .fact key burdenOpt roleOpt =>
    let base := env.factVal key
    match layer with
    | .epistemic => base
    | .adjudicative | .pleadingClosure =>
      if env.factExplicitUnproven key && base.val == some .tUnknown then
        if burdenOpt.isNone && roleOpt.isNone then
          base
        else
          let resolvedBool :=
            resolveUnprovenUnderBurden
              burdenOpt proponent .preconditions negated (roleOpt.map PropositionRole.toBurdenRole)
          { val := some (if resolvedBool then .tTrue else .tFalse), canErr := base.canErr }
      else base
  | .assessment slotId => env.slotVal slotId
  | .fixedJudgment v => .ok v
  | .slot slotId _ bearer roleOpt =>
    let base := env.slotVal slotId
    match layer with
    | .epistemic => base
    | .adjudicative | .pleadingClosure =>
      if env.slotExplicitUnproven slotId && base.val == some .tUnknown then
        let resolvedBool :=
          resolveUnprovenUnderBurden
            (some bearer) proponent .preconditions negated (roleOpt.map PropositionRole.toBurdenRole)
        { val := some (if resolvedBool then .tTrue else .tFalse), canErr := base.canErr }
      else base
  | .judgment jIdx =>
    let n := prog.rules.length
    let bit := if negated then getBool negState (n + jIdx) else getBool posState (n + jIdx)
    ApproxResult.ok (if bit then .tTrue else .tFalse)
  | .normValid rIdx =>
    -- A rule `rIdx` is valid iff it exists in `prog.rules` AND no active `invalidate` attacker targets `rIdx`.
    -- Positively requiring `normValid rIdx` is anti-monotone in attackers (reads `negState`);
    -- under `negated = true`, it flips to monotone (`posState`)!
    if rIdx < prog.rules.length then
      let attackerState := if negated then posState else negState
      ApproxResult.ok (if ruleInvalidated prog rIdx attackerState then .tFalse else .tTrue)
    else
      ApproxResult.ok .tFalse

/-- Recursive split-polarity evaluation of `CoreCond` over `ApproxResult ApproxBool`. -/
def evalCondPolarity
    (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (proponent : String) (negated : Bool)
    (posState negState : List Bool) : CoreCond → ApproxResult ApproxBool
  | .cConst v   => v
  | .atom a     => evalAtomPolarity prog env layer proponent negated posState negState a
  | .nand a b => abNot (abAnd
      (evalCondPolarity prog env layer proponent (!negated) posState negState a)
      (evalCondPolarity prog env layer proponent (!negated) posState negState b))

section
variable (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) (who : String)
  (n : Bool) (x y : List Bool) (a b : CoreCond)

theorem abAnd_true (v : ApproxResult ApproxBool) :
    abAnd v (.ok .tTrue) = v := by
  rcases v with ⟨_|⟨_|_|_⟩,f⟩ <;> cases f <;> rfl

theorem neg_twice (v : ApproxResult ApproxBool) : abNot (abNot v) = v := by
  rcases v with ⟨_|⟨_|_|_⟩,f⟩ <;> rfl

theorem deMorgan_exact (a b : ApproxResult ApproxBool) :
    abNot (abAnd (abNot a) (abNot b)) = abOr a b := by
  rcases a with ⟨_|⟨_|_|_⟩,ea⟩ <;> rcases b with ⟨_|⟨_|_|_⟩,eb⟩ <;>
    cases ea <;> cases eb <;> rfl

@[simp] theorem eval_cNot :
    evalCondPolarity p e l who n x y a.cNot =
      abNot (evalCondPolarity p e l who (!n) x y a) := by
  simp only [CoreCond.cNot, evalCondPolarity, abAnd_true]

@[simp] theorem eval_cAnd :
    evalCondPolarity p e l who n x y (a.cAnd b) =
      abAnd (evalCondPolarity p e l who n x y a) (evalCondPolarity p e l who n x y b) := by
  simp only [CoreCond.cAnd, eval_cNot, evalCondPolarity, Bool.not_not, abAnd_true, neg_twice]

@[simp] theorem eval_cOr :
    evalCondPolarity p e l who n x y (a.cOr b) =
      abOr (evalCondPolarity p e l who n x y a) (evalCondPolarity p e l who n x y b) := by
  simp only [CoreCond.cOr, evalCondPolarity, eval_cNot, Bool.not_not, abAnd_true, deMorgan_exact]
end

/-- Extracts the boolean activation predicate from a rule's `(pre, exc)` under `EvalLayer` and
    bound mode (`isUpper = false` for `Γ_L` lower/must bound, `isUpper = true` for `Γ_U` upper/may bound):
    - `epistemic` & `adjudicative`:
      - Lower (`must`): `pre` is definitely `.tTrue` (`!canErr ∧ val = some .tTrue`) AND `exc` (if any) is definitely `.tFalse` (`!canErr ∧ val = some .tFalse`).
      - Upper (`may`): `pre` can be `.tTrue` (`approxBoolHasTrue pre.val`) AND `exc` (if any) can be `.tFalse` (`approxBoolHasFalse exc.val`).
    - `pleadingClosure` leaves questions of law open at the lower bound.
      A definite error cannot discharge an exception.
    Notice `mustActive(L1) → mustActive(L2) → mustActive(L3)` and `mayActive(L3) → mayActive(L2) → mayActive(L1)`! -/
def isDefTrue (r : ApproxResult ApproxBool) : Bool :=
  !r.canErr && r.val == some .tTrue

def isDefFalse (r : ApproxResult ApproxBool) : Bool :=
  !r.canErr && r.val == some .tFalse

def canBeTrue (r : ApproxResult ApproxBool) : Bool :=
  match r.val with
  | some .tTrue    => true
  | some .tUnknown => true
  | _              => false

def canBeFalse (r : ApproxResult ApproxBool) : Bool :=
  match r.val with
  | some .tFalse   => true
  | some .tUnknown => true
  | _              => false

/-- At the lower civil bound an unanswered question of law must still be
    allowed to block adoption. Test each occurrence at the adverse endpoint,
    reversing polarity through NAND. This is a bound, never an answer. -/
def CoreCond.reserve (e : CaseEnv) (negative : Bool) : CoreCond → CoreCond
  | .atom (.fixedJudgment .tUnknown) => .cConst (.ok (if negative then .tTrue else .tFalse))
  | .atom (.assessment k) =>
    if (e.slotVal k).val == some .tUnknown then
      .cConst (.ok (if negative then .tTrue else .tFalse))
    else .atom (.assessment k)
  | .nand x y => .nand (x.reserve e (!negative)) (y.reserve e (!negative))
  | x => x

theorem CoreCond.reserve_wf (e : CaseEnv) (n : Bool) (x : CoreCond) (h : x.wf) :
    (x.reserve e n).wf := by
  induction x generalizing n with
  | cConst => exact h
  | atom a =>
    cases a <;> try exact True.intro
    · simp only [reserve]
      split
      · exact .inl rfl
      · exact True.intro
    · rename_i v
      cases v <;> first | exact True.intro | exact .inl rfl
  | nand x y hx hy => exact ⟨hx _ h.1,hy _ h.2⟩

def ruleBodyActive
    (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (isUpper : Bool) (rule : CoreRule) (posState negState : List Bool) : Bool :=
  let preVal := evalCondPolarity prog env layer rule.proponent false posState negState rule.pre
  let preOk := if isUpper then canBeTrue preVal else isDefTrue preVal
  let excOk :=
    match rule.exc with
    | none => true
    | some excCond =>
      -- Exceptions appear negatively in `pre ∧ ¬exc`, so `negated = true` tracks BOTH polarity swap & burden negation!
      let excVal := evalCondPolarity prog env layer rule.proponent true posState negState excCond
      match layer with
      | .epistemic | .adjudicative =>
        if isUpper then canBeFalse excVal else isDefFalse excVal
      | .pleadingClosure =>
        if isUpper then canBeFalse excVal else
          canBeFalse (evalCondPolarity prog env layer rule.proponent true posState negState
            (excCond.reserve env true))
  preOk && excOk

/-- A public rebuttal targets a judgment and does not attack the rule. -/
def CoreRule.targetsRule (r : CoreRule) (i : Nat) : Bool :=
  r.excludes.contains i || r.invalidates.contains i

/-- Checks whether any active `exclude` or `invalidate` attacker in `negState` defeats rule `rIdx`. -/
def ruleDefeatedBy (prog : CoreProgram) (rIdx : Nat) (negState : List Bool) : Bool :=
  (List.range prog.rules.length).any (fun k =>
    match prog.rules[k]? with
    | none => false
    | some rk => getBool negState k && rk.targetsRule rIdx)

/-- Checks whether any active `rebut` attacker in `negState` with `rankLevel ≥ producerRank`
    rebuts judgment `jIdx`. -/
def judgmentRebuttedAtRank (prog : CoreProgram) (jIdx producerRank : Nat) (negState : List Bool) : Bool :=
  (List.range prog.rules.length).any (fun k =>
    match prog.rules[k]? with
    | none => false
    | some rk => getBool negState k && rk.rebuts.contains jIdx && decide (NormRank.coversLevel rk.rankLevel producerRank))

/-- Single-step AFT Judgment-WFS consequence operator `Γ_prog(isUpper, posState, negState)`:
    - For `idx < n` (rule `idx`): active body AND not defeated by `exclude`/`invalidate` in `negState`.
    - For `idx = n + j` (judgment `j`): stipulated OR derived by some `r ∈ posState` whose
      rank is NOT rebutted by an equal/higher-rank `k ∈ negState`! -/
def stepProgram
    (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer) (isUpper : Bool)
    (posState negState : List Bool) : List Bool :=
  let n := prog.rules.length
  let m := prog.judgments.length
  mkBoolList (n + m) (fun idx =>
    if idx < n then
      match prog.rules[idx]? with
      | none => false
      | some rule =>
        ruleBodyActive prog env layer isUpper rule posState negState &&
        !ruleDefeatedBy prog idx negState
    else
      let j := idx - n
      let derivedOk :=
        (List.range n).any (fun rIdx =>
          match prog.rules[rIdx]? with
          | none => false
          | some r =>
            getBool posState rIdx &&
            r.conclusions.contains j &&
            !judgmentRebuttedAtRank prog j r.rankLevel negState)
      match env.stipulated j with
      | none => derivedOk
      | some stipVal =>
        let stipGate := if isUpper then canBeTrue stipVal else isDefTrue stipVal
        let stipUnrebutted := !judgmentRebuttedAtRank prog j 0 negState
        stipGate && (stipUnrebutted || derivedOk))

/-! Executable specialization of the same step. A state can be shorter or
    longer than the program. Preserve the total lookup convention in either
    case. No well-formedness or density assumption is needed for this rewrite. -/
private def activeRules (rules : List CoreRule) (state : List Bool) : List CoreRule :=
  (rules.zip state).filterMap fun (r,b) => if b then some r else none

private theorem active_any (rules : List CoreRule) (state : List Bool) (p : CoreRule → Bool) :
    (activeRules rules state).any p =
      (List.range rules.length).any (fun i =>
        match rules[i]? with
        | none => false
        | some r => getBool state i && p r) := by
  induction rules generalizing state with
  | nil => simp [activeRules]
  | cons r rs ih =>
    cases state with
    | nil =>
      simp only [activeRules, List.zip_nil_right, List.filterMap_nil, List.any_nil]
      symm
      apply List.any_eq_false.mpr
      intro i _
      cases (r::rs)[i]? <;> simp [getBool]
    | cons b bs =>
      unfold activeRules at *
      cases b <;> simp [List.range_succ_eq_map, List.any_map, Function.comp_def, getBool, ih]

/-- Consume the rule and state lists together, avoiding two linked-list
    lookups per attacker. This includes short and oversize input states. -/
private def invalidatedByActive (p : CoreProgram) (i : Nat) (s : List Bool) : Bool :=
  (activeRules p.rules s).any (·.invalidates.contains i)

@[csimp] theorem ruleInvalidated_eq_active : @ruleInvalidated = @invalidatedByActive := by
  funext p i s
  exact (active_any p.rules s (·.invalidates.contains i)).symm

/-- Use one shared list of active attack targets, including invalidations. -/
private def defeats (rows : List CoreRule) : List Nat :=
  rows.flatMap (fun r => r.excludes ++ r.invalidates)

private theorem defeats_eq (p : CoreProgram) (neg : List Bool) (i : Nat) :
    (defeats (activeRules p.rules neg)).contains i = ruleDefeatedBy p i neg := by
  simp only [defeats, ruleDefeatedBy, CoreRule.targetsRule, List.contains_eq_any_beq, List.any_flatMap,
    List.any_append, active_any]

private def rebuts (rows : List CoreRule) (j rank : Nat) : Bool :=
  rows.any (fun r => r.rebuts.contains j && decide (NormRank.coversLevel r.rankLevel rank))

private theorem rebuts_eq (p : CoreProgram) (neg : List Bool) (j rank : Nat) :
    rebuts (activeRules p.rules neg) j rank = judgmentRebuttedAtRank p j rank neg := by
  simp only [rebuts, judgmentRebuttedAtRank, active_any, Bool.and_assoc]

/-- Test each conclusion at its own producer's rank, then pool surviving paths. -/
private def supported (pos neg : List CoreRule) : List Nat :=
  pos.flatMap (fun r => r.conclusions.filter (fun j => !rebuts neg j r.rankLevel))

private theorem supported_eq (p : CoreProgram) (pos neg : List Bool) (j : Nat) :
    (supported (activeRules p.rules pos) (activeRules p.rules neg)).contains j =
      (List.range p.rules.length).any (fun i =>
        match p.rules[i]? with
        | none => false
        | some r => getBool pos i && r.conclusions.contains j &&
            !judgmentRebuttedAtRank p j r.rankLevel neg) := by
  have eq (rs : List CoreRule) :
      (supported rs (activeRules p.rules neg)).contains j =
      rs.any (fun r => r.conclusions.contains j &&
          !judgmentRebuttedAtRank p j r.rankLevel neg) := by
    simp only [supported, List.contains_eq_any_beq, List.any_flatMap]
    apply congrArg (List.any _)
    funext r
    apply Bool.eq_iff_iff.mpr
    simp [List.any_eq_true, List.mem_filter, rebuts_eq]
  simp only [eq, active_any, Bool.and_assoc]

/-- Only rules declaring rebuttals can defeat a path at any rank. -/
private def rebutters (attackers : List CoreRule) :=
  attackers.filter (fun r => !r.rebuts.isEmpty)

private theorem rebuts_filtered (attackers : List CoreRule) (j rank : Nat) :
    rebuts (rebutters attackers) j rank = rebuts attackers j rank := by
  simp only [rebuts, rebutters, List.any_filter]
  apply congrArg (List.any _)
  funext r
  cases h : r.rebuts <;> simp

/-- The lattice remains a list. Only repeated lookups within this step
    use an array, with the same total out-of-domain value. -/
private theorem bit_eq (state : List Bool) (i : Nat) :
    (state.toArray[i]?).getD false = getBool state i := by
  rw [List.getElem?_toArray]
  induction state generalizing i with
  | nil => simp [getBool]
  | cons _ _ ih =>
    cases i with
    | zero => simp [getBool]
    | succ i => simpa [getBool] using ih i

/-- Resolve judgment leaves at their current polarity. Other atoms and
    all procedural choices still go through the reference evaluator. -/
private def bindJudgments (n : Nat) (pos neg : Array Bool)
    (negative : Bool) : CoreCond → CoreCond
  | .atom (.judgment j) =>
    let v := if negative then (neg[n+j]?).getD false else (pos[n+j]?).getD false
    .cConst (.ok (if v then .tTrue else .tFalse))
  | .nand a b => .nand (bindJudgments n pos neg (!negative) a) (bindJudgments n pos neg (!negative) b)
  | c => c

private theorem bind_eval (p : CoreProgram) (e : CaseEnv) (l : EvalLayer)
    (who : String) (pos neg : List Bool) (b : Bool) (c : CoreCond) :
    evalCondPolarity p e l who b pos neg (bindJudgments p.rules.length pos.toArray neg.toArray b c) =
      evalCondPolarity p e l who b pos neg c := by
  induction c generalizing b with
  | cConst => rfl
  | atom a =>
    cases a <;> first | rfl | simp only [bindJudgments, evalCondPolarity, evalAtomPolarity, bit_eq]
  | nand a b ha hb => simp only [bindJudgments, evalCondPolarity, ha, hb]

private theorem reserve_bind (e : CaseEnv) (m : Nat) (x y : Array Bool) (n : Bool) (t : CoreCond) :
    (bindJudgments m x y n t).reserve e n = bindJudgments m x y n (t.reserve e n) := by
  induction t generalizing n with
  | cConst => rfl
  | atom a =>
    cases a <;> try rfl
    · simp only [bindJudgments,CoreCond.reserve]
      split <;> rfl
    · rename_i v
      cases v <;> rfl
  | nand _ _ hx hy => simp only [bindJudgments,CoreCond.reserve,hx,hy]

private def boundRule (n : Nat) (pos neg : Array Bool) (r : CoreRule) : CoreRule :=
  { r with pre := bindJudgments n pos neg false r.pre, exc := r.exc.map (bindJudgments n pos neg true) }

private theorem bound_active (p : CoreProgram) (e : CaseEnv) (l : EvalLayer)
    (r : CoreRule) (pos neg : List Bool) (u : Bool) :
    ruleBodyActive p e l u (boundRule p.rules.length pos.toArray neg.toArray r) pos neg =
    ruleBodyActive p e l u r pos neg := by
  unfold ruleBodyActive
  cases h : r.exc <;> simp only [boundRule, h, Option.map, reserve_bind, bind_eval]

/-- A finite index is an execution detail. Even malformed targets outside
    the program do not allocate space and keep their original answer. -/
private structure Targets where
  entries : List Nat
  marks : Array Bool

private def fillTargets : List Nat → Array Bool → Array Bool
  | [], a => a
  | j :: rest, a =>
    fillTargets rest (if h : j < a.size then a.set ⟨j,h⟩ true else a)

private theorem fill_targets (xs : List Nat) (a : Array Bool) (i : Nat) :
    (fillTargets xs a)[i]? =
      if xs.contains i && decide (i < a.size) then some true else a[i]? := by
  induction xs generalizing a with
  | nil => simp [fillTargets]
  | cons x xs ih =>
    simp only [fillTargets, ih, List.contains_cons]
    by_cases same : x = i
    · subst x
      by_cases h : i < a.size
      · have hit : (a.set ⟨i,h⟩ true)[i]? = some true := Array.getElem?_set_eq a ⟨i,h⟩ true
        simp [h,hit]
      · simp [h]
    · split
      · rename_i h
        rw [Array.getElem?_set_ne _ _ _ same]
        simp [Ne.symm same]
      · simp [Ne.symm same]

private def targets (size : Nat) (xs : List Nat) : Targets :=
  ⟨xs, fillTargets xs (Array.mkArray size false)⟩

private def Targets.contains (index : Targets) (i : Nat) : Bool :=
  match index.marks[i]? with
  | some v => v
  | none => index.entries.contains i

private theorem contains_target (size : Nat) (xs : List Nat) (i : Nat) :
    (targets size xs).contains i = xs.contains i := by
  simp only [Targets.contains, targets, fill_targets, Array.getElem?_mkArray, Array.size_mkArray]
  cases h : xs.contains i <;> by_cases hi : i < size <;> simp [hi]

/-- All targets invalidated by one approximation of the active rules.
    Captured by the explanation of the same evaluation. -/
def CoreProgram.invalidations (p : CoreProgram) (state : List Bool) : Nat → Bool :=
  let index := targets p.rules.length ((activeRules p.rules state).flatMap (·.invalidates))
  fun i => index.contains i

theorem invalidations_exact (p : CoreProgram) (state : List Bool) (i : Nat) :
    p.invalidations state i = ruleInvalidated p i state := by
  simp only [CoreProgram.invalidations, contains_target, ruleInvalidated_eq_active,
    invalidatedByActive, List.contains_eq_any_beq, List.any_flatMap]

private def stepIndexed (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (upper : Bool) (pos neg : List Bool) : List Bool :=
  let n := prog.rules.length
  let rules := prog.rules.toArray
  let posBits := pos.toArray
  let negBits := neg.toArray
  let attackers := activeRules prog.rules neg
  let excluded := targets n (defeats attackers)
  let challenges := rebutters attackers
  let established := targets prog.judgments.length (supported (activeRules prog.rules pos) challenges)
  mkBoolList (n + prog.judgments.length) fun idx =>
    if idx < n then
      match rules[idx]? with
      | none => false
      | some r =>
        ruleBodyActive prog env layer upper (boundRule n posBits negBits r) pos neg &&
          !excluded.contains idx
    else
      let j := idx - n
      match env.stipulated j with
      | none => established.contains j
      | some v =>
        (if upper then canBeTrue v else isDefTrue v) &&
          (!rebuts challenges j 0 || established.contains j)

@[csimp] theorem stepProgram_eq_indexed : @stepProgram = @stepIndexed := by
  funext p e l upper pos neg
  have hs : supported (activeRules p.rules pos) (rebutters (activeRules p.rules neg)) =
      supported (activeRules p.rules pos) (activeRules p.rules neg) := by
    simp only [supported, rebuts_filtered]
  simp only [stepIndexed, stepProgram, contains_target, List.getElem?_toArray, bound_active, defeats_eq,
    hs, supported_eq, rebuts_filtered, rebuts_eq]

/-- Asymmetric AFT Judgment-WFS alternating loop using `Γ_L = stepProgram false` (must)
    and `Γ_U = stepProgram true` (may).
    For well-formed programs and environments, starting at
    `(allFalse N, allTrue N)` suffices for convergence in `N + 1` steps. -/
def refWfsLoop
    (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer) :
    Nat → List Bool → List Bool → List Bool × List Bool
  | 0, L, U => (L, U)
  | fuel + 1, L, U =>
    let N := prog.rules.length + prog.judgments.length
    let L' := computeLfp N (fun cur => stepProgram prog env layer false cur U)
    let U' := computeLfp N (fun cur => stepProgram prog env layer true cur L)
    if L' == L && U' == U then (L, U) else refWfsLoop prog env layer fuel L' U'

/-- Canonical reference evaluation result for a `CoreProgram` at a given `EvalLayer`. -/
structure RefEvalResult where
  lower : List Bool
  upper : List Bool
  deriving Repr, DecidableEq

/-- Execute the universal Lean 4 AFT Judgment-WFS reference evaluator at `layer`. -/
def refEvalProgram (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer) : RefEvalResult :=
  let N := prog.rules.length + prog.judgments.length
  let (L, U) := refWfsLoop prog env layer (N + 1) (allFalse N) (allTrue N)
  { lower := L, upper := U }

/-- Query the 3-valued (`Truth3`) acceptance status of rule `rIdx` from `RefEvalResult`. -/
def RefEvalResult.ruleTruth (res : RefEvalResult) (rIdx : Nat) : Truth3 :=
  match getBool res.lower rIdx, getBool res.upper rIdx with
  | true, true   => .tTrue
  | false, false => .tFalse
  | _, _         => .tUnknown

/-- Query the 3-valued (`Truth3`) establishment status of judgment `jIdx` from `RefEvalResult`. -/
def RefEvalResult.judgmentTruth (prog : CoreProgram) (res : RefEvalResult) (jIdx : Nat) : Truth3 :=
  let idx := prog.rules.length + jIdx
  match getBool res.lower idx, getBool res.upper idx with
  | true, true   => .tTrue
  | false, false => .tFalse
  | _, _         => .tUnknown

/-- Stipulations are fixed throughout the iteration. Capture the table in
    the environment so the closure only reads it, with the original total
    function as fallback outside the judgment range. -/
private def cachedEnv (n : Nat) (e : CaseEnv) : CaseEnv :=
  let cache := ((List.range n).map e.stipulated).toArray
  { e with stipulated := fun i => match cache[i]? with
      | some v => v
      | none => e.stipulated i }

private theorem cachedEnv_eq (n : Nat) (e : CaseEnv) : cachedEnv n e = e := by
  have h : (cachedEnv n e).stipulated = e.stipulated := by
    funext i
    simp only [cachedEnv, List.getElem?_toArray, List.getElem?_map]
    by_cases hi : i < n
    · rw [List.getElem?_range hi]; rfl
    · rw [List.getElem?_eq_none (by rw [List.length_range]; omega)]; rfl
  change {e with stipulated := (cachedEnv n e).stipulated} = e
  rw [h]

/-! Facts, slots and constant subtrees do not read either approximation.
    Resolve them once at their actual polarity for this layer and record.
    Retain dynamic judgments and norm-validity queries at every iteration. -/
private def foldNand : CoreCond → CoreCond → CoreCond
  | .cConst x, .cConst y => .cConst (abNot (abAnd x y))
  | x, y => .nand x y

private def foldBody (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) (who : String)
    (n : Bool) : CoreCond → CoreCond
  | .atom a@(.fact ..) | .atom a@(.slot ..) => .cConst (evalAtomPolarity p e l who n [] [] a)
  | .nand x y => foldNand (foldBody p e l who (!n) x) (foldBody p e l who (!n) y)
  | t => t

private def foldRule (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) (r : CoreRule) :=
  { r with pre := foldBody p e l r.proponent false r.pre,
           exc := r.exc.map (foldBody p e l r.proponent true) }

private def foldProgram (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) :=
  { p with rules := p.rules.map (foldRule p e l) }

section
variable (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) (u : Bool) (a b : List Bool)

private theorem fold_invalid (i : Nat) (s : List Bool) :
    ruleInvalidated (foldProgram p e l) i s = ruleInvalidated p i s := by
  simp only [ruleInvalidated, foldProgram, List.length_map, List.getElem?_map]
  apply congrArg (List.any _)
  funext k
  cases p.rules[k]? <;> rfl

private theorem fold_defeat (i : Nat) :
    ruleDefeatedBy (foldProgram p e l) i b = ruleDefeatedBy p i b := by
  simp only [ruleDefeatedBy, foldProgram, List.length_map, List.getElem?_map]
  apply congrArg (List.any _)
  funext k
  cases p.rules[k]? <;> rfl

private theorem fold_rebut (j rank : Nat) :
    judgmentRebuttedAtRank (foldProgram p e l) j rank b = judgmentRebuttedAtRank p j rank b := by
  simp only [judgmentRebuttedAtRank, foldProgram, List.length_map, List.getElem?_map]
  apply congrArg (List.any _)
  funext k
  cases p.rules[k]? <;> rfl

private theorem fold_nand (who : String) (n : Bool) (x y : CoreCond) :
    evalCondPolarity p e l who n a b (foldNand x y) = evalCondPolarity p e l who n a b (.nand x y) := by
  cases x <;> cases y <;> rfl

private theorem fold_eval (who : String) (n : Bool) (t : CoreCond) :
    evalCondPolarity (foldProgram p e l) e l who n a b (foldBody p e l who n t) =
    evalCondPolarity p e l who n a b t := by
  have hlen : (foldProgram p e l).rules.length = p.rules.length := by simp [foldProgram]
  induction t generalizing n with
  | cConst => rfl
  | atom x =>
    cases x <;> first | rfl | simp only [foldBody, evalCondPolarity, evalAtomPolarity, hlen, fold_invalid]
  | nand x y hx hy =>
    simp only [foldBody, fold_nand, evalCondPolarity, hx, hy]

private theorem reserve_fold_nand (who : String) (n : Bool) (x y : CoreCond) :
    evalCondPolarity (foldProgram p e l) e l who n a b ((foldNand x y).reserve e n) =
      evalCondPolarity (foldProgram p e l) e l who n a b ((CoreCond.nand x y).reserve e n) := by
  cases x <;> cases y <;> rfl

private theorem reserve_fold (who : String) (n : Bool) (t : CoreCond) :
    evalCondPolarity (foldProgram p e l) e l who n a b ((foldBody p e l who n t).reserve e n) =
    evalCondPolarity p e l who n a b (t.reserve e n) := by
  induction t generalizing n with
  | cConst => rfl
  | atom x =>
    have hlen : (foldProgram p e l).rules.length = p.rules.length := by simp [foldProgram]
    cases x <;> first | rfl | simp only [foldBody, CoreCond.reserve, evalCondPolarity, evalAtomPolarity, hlen, fold_invalid]
    · split <;> rfl
    · rename_i v
      cases v <;> rfl
  | nand x y hx hy =>
    simp only [foldBody,reserve_fold_nand,CoreCond.reserve,evalCondPolarity,hx,hy]

private theorem fold_active (r : CoreRule) :
    ruleBodyActive (foldProgram p e l) e l u (foldRule p e l r) a b =
    ruleBodyActive p e l u r a b := by
  unfold ruleBodyActive
  cases h : r.exc <;> simp only [foldRule, h, Option.map, fold_eval,reserve_fold]

private theorem fold_step :
    stepProgram (foldProgram p e l) e l u a b = stepProgram p e l u a b := by
  have hr : (foldProgram p e l).rules = p.rules.map (foldRule p e l) := rfl
  have hj : (foldProgram p e l).judgments = p.judgments := rfl
  simp only [stepProgram, hr, hj, List.length_map, List.getElem?_map, fold_defeat, fold_rebut]
  apply congrArg (mkBoolList _)
  funext i
  split
  · cases p.rules[i]? <;> simp only [Option.map, fold_active]
  · have hd (j : Nat) :
        (List.range p.rules.length).any (fun k =>
          match (p.rules[k]?).map (foldRule p e l) with
          | none => false
          | some r => getBool a k && r.conclusions.contains j && !judgmentRebuttedAtRank p j r.rankLevel b) =
        (List.range p.rules.length).any (fun k =>
          match p.rules[k]? with
          | none => false
          | some r => getBool a k && r.conclusions.contains j && !judgmentRebuttedAtRank p j r.rankLevel b) := by
        apply congrArg (List.any _)
        funext k
        cases p.rules[k]? <;> rfl
    simp only [hd]

private theorem fold_loop (fuel : Nat) :
    refWfsLoop (foldProgram p e l) e l fuel a b = refWfsLoop p e l fuel a b := by
  have hlen : (foldProgram p e l).rules.length = p.rules.length := by simp [foldProgram]
  have hj : (foldProgram p e l).judgments = p.judgments := rfl
  induction fuel generalizing a b with
  | zero => rfl
  | succ n ih => simp only [refWfsLoop, hlen, hj, fold_step, ih]

private theorem fold_correct :
    refEvalProgram (foldProgram p e l) e l = refEvalProgram p e l := by
  have hlen : (foldProgram p e l).rules.length = p.rules.length := by simp [foldProgram]
  have hj : (foldProgram p e l).judgments = p.judgments := rfl
  simp only [refEvalProgram, hlen, hj, fold_loop]
end

private def refEvalCached (p : CoreProgram) (e : CaseEnv) (l : EvalLayer) : RefEvalResult :=
  let env := cachedEnv p.judgments.length e
  refEvalProgram (foldProgram p env l) env l

@[csimp] theorem refEvalProgram_eq_cached : @refEvalProgram = @refEvalCached := by
  funext p e l
  unfold refEvalCached
  simp only [cachedEnv_eq, fold_correct]

end LexKernel.Semantics
