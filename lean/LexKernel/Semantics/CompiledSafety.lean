import LexKernel.Semantics.KernelTheorems
import LexKernel.Semantics.Compile

namespace LexKernel
open Semantics

/-- An arbitrary completion of missing numeric observations. Table and input
    observations are shared across occurrences. No completion changes a known
    amount, a known absence or a definite error. -/
structure NumericWorld where
  members : String → List String → Int := fun _ _ => 0
  value : String → Int := fun _ => 0
  absent : String → Bool := fun _ => false
  lookup : String → String → String → String → Int := fun _ _ _ _ => 0

namespace NumericWorld
private def choose (fallback : Int) (a : Amount) : Option Int :=
  a.val.map fun i => i.lo.getD fallback

private def resolve (fallback : Bool) : Truth3 → Option Bool
  | .tTrue => some true
  | .tFalse => some false
  | .tUnknown => some fallback

private theorem amount_mem (x : Int) : (amount x).inGamma ApproxInt.mem (some x) :=
  ⟨_, rfl, Int.le_refl _, Int.le_refl _⟩

private theorem choose_top (x : Int) :
    (ApproxResult.ok ApproxInt.top).inGamma ApproxInt.mem (some x) :=
  ⟨_,rfl,True.intro,True.intro⟩

private theorem resolve_mem (b : Bool) (t : Truth3) :
    (ApproxResult.ok t).inGamma ApproxBool.mem (resolve b t) := by
  cases t <;> simp [resolve, ApproxResult.inGamma, ApproxResult.ok, ApproxBool.mem]

private def sample (x : Int) (i : ApproxInt) : Int :=
  let lower := i.lo.elim x (max x)
  i.hi.elim lower (min lower)

theorem sample_mem (x : Int) (i : ApproxInt) (h : i.wf) :
    ApproxInt.mem (sample x i) i := by
  rcases i with ⟨_|l, _|u⟩ <;>
    simp [sample, ApproxInt.wf, ApproxInt.mem, leLo, leHi, Option.elim] at * <;> omega

/-- Point semantics for the quantitative DSL, used only in proofs. -/
def evaluate (w : NumericWorld) (c : Case) (ts : List BiTemporalTable) :
    {u : Dimension} → ValueExpr u → Option Int
  | _, .const v => some v
  | _, .count id ks => some (sample (w.members id ks) (countRange (c.rosters.lookup id) ks).val)
  | u, .input k =>
    match c.fact k with
    | some (.wonInterval i) =>
      if u == .won then some (sample (w.value k) i.val) else none
    | some (.number n) => some n
    | none | some .absent => some (w.value k)
    | _ => none
  | _, .add a b => cIntAdd (evaluate w c ts a) (evaluate w c ts b)
  | _, .least a b => cIntMin (evaluate w c ts a) (evaluate w c ts b)
  | _, .greatest a b => cIntMax (evaluate w c ts a) (evaluate w c ts b)
  | _, .scale a n => cIntMul (evaluate w c ts a) (some n)
  | _, .divFloor a d _ => cIntFdiv (evaluate w c ts a) (some d)
  | _, .applyRate a b => cIntFdiv (cIntMul (evaluate w c ts a) (evaluate w c ts b)) (some 10000)
  | _, .percentToBps a => cIntMul (evaluate w c ts a) (some 100)
  | _, .ifAbsent k a b =>
      cIntIf (resolve (w.absent k) (c.absent k)) (evaluate w c ts a) (evaluate w c ts b)
  | _, e@(.lookup id col reg anchor) => choose (w.lookup id col reg anchor) (e.eval c ts)

theorem evaluation_sound (w : NumericWorld) (c : Case) (ts : List BiTemporalTable)
    {u : Dimension} (e : ValueExpr u) :
    (e.eval c ts).inGamma ApproxInt.mem (evaluate w c ts e) := by
  induction e with
  | const v => exact amount_mem v
  | count id ks => exact ⟨_, rfl, sample_mem _ _ (countRange (c.rosters.lookup id) ks).property⟩
  | input k =>
    cases h : c.fact k with
    | none => simp only [evaluate, ValueExpr.eval, h]; exact choose_top _
    | some f =>
      cases f <;> simp only [evaluate, ValueExpr.eval, h] <;>
        first | exact amount_mem _ | exact choose_top _ | rfl | skip
      rename_i i
      split
      · exact ⟨_, rfl, sample_mem _ _ i.property⟩
      · rfl
  | add _ _ a b => exact aiAdd_gamma_sound _ _ _ _ a b
  | least _ _ a b => exact aiMin_gamma_sound _ _ _ _ a b
  | greatest _ _ a b => exact aiMax_gamma_sound _ _ _ _ a b
  | scale _ n a => exact aiMul_gamma_sound _ _ _ _ a (amount_mem n)
  | divFloor _ d _ a => exact aiFdiv_gamma_sound _ _ _ _ a (amount_mem d)
  | applyRate _ _ a b =>
    exact aiFdiv_gamma_sound _ _ _ _ (aiMul_gamma_sound _ _ _ _ a b) (amount_mem 10000)
  | percentToBps _ a => exact aiMul_gamma_sound _ _ _ _ a (amount_mem 100)
  | ifAbsent k _ _ a b =>
    exact aiIf_gamma_sound _ _ _ _ _ _ (resolve_mem (w.absent k) (c.absent k)) a b
  | lookup id col reg anchor =>
    simp only [evaluate, ValueExpr.eval]
    split
    · split
      · exact choose_top _
      · unfold lookupTableApproxInt
        simp only
        repeat' first | exact choose_top _ | exact amount_mem _ | rfl | split
    · exact choose_top _
    · rfl

end NumericWorld

private theorem inhabited {α D : Type} {mem : D → α → Prop} {r : ApproxResult α}
    {x : Option D} (h : r.inGamma mem x) : r.nonEmpty := by
  cases x with
  | none => exact .inr h
  | some _ =>
    obtain ⟨_,hv,_⟩ := h
    exact .inl (by rw [hv]; rfl)

theorem comparison_nonempty (c : Case) (ts : List BiTemporalTable) (op : CmpOp)
    {u : Dimension} (a b : ValueExpr u) :
    (compareAmounts op (a.eval c ts) (b.eval c ts)).nonEmpty := by
  have ha := NumericWorld.evaluation_sound {} c ts a
  have hb := NumericWorld.evaluation_sound {} c ts b
  have ab := aiLe_gamma_sound _ _ _ _ ha hb
  have ba := aiLe_gamma_sound _ _ _ _ hb ha
  have eq := abAnd_gamma_sound _ _ _ _ ab ba
  cases op with
  | le => exact inhabited ab
  | ge => exact inhabited ba
  | lt => exact inhabited (abNot_gamma_sound _ _ ba)
  | gt => exact inhabited (abNot_gamma_sound _ _ ab)
  | eq => exact inhabited eq
  | ne => exact inhabited (abNot_gamma_sound _ _ eq)

private theorem observation_wf (d : Bool) (v : ApproxResult ApproxBool) (h : v.nonEmpty) :
    (CoreCond.observation d v).wf := by
  rcases v with ⟨_|⟨_ | _ | _⟩,err⟩ <;> cases d <;> cases err <;>
    first | exact h | exact True.intro | exact ⟨⟨True.intro, .inl rfl⟩, .inl rfl⟩

theorem Program.lower_wf (p : Program) (c : Case) (l : EvalLayer)
    (who : String) (n : Bool) (e : ConditionExpr) : (p.lower c l who n e).wf := by
  induction e generalizing n with
  | fact _ _ _ _ _ _ => apply observation_wf; exact Or.inl rfl
  | temporal _ | absent _ => exact Or.inl rfl
  | slot _ | judgment _ | normValid _ => exact True.intro
  | supportedBy _ _ =>
    rw [Program.lower]
    split <;> exact True.intro
  | cmp op a b => exact observation_wf _ _ (comparison_nonempty c p.tables op a b)
  | neg _ a => exact ⟨a (!n), .inl rfl⟩
  | both _ _ a b => exact ⟨⟨a n,b n⟩,.inl rfl⟩
  | either _ _ a b => exact ⟨⟨a n,.inl rfl⟩,⟨b n,.inl rfl⟩⟩
  | guarded _ _ _ a b =>
    rw [Program.lower]
    split
    · exact a n
    · exact b n
  | clause _ _ a => exact a n

theorem Program.compile_wf (p : Program) (c : Case) (l : EvalLayer) :
    (p.compile c l).wf := by
  intro row h
  simp only [Program.compile, List.mem_map] at h
  obtain ⟨r,_,rfl⟩ := h
  refine ⟨p.lower_wf c l r.proponent false r.pre, ?_⟩
  simp only
  cases r.exc with
  | none => exact True.intro
  | some exc => exact p.lower_wf c l r.proponent true exc

theorem Program.environment_wf (p : Program) (c : Case) : (p.environment c).wf := by
  refine ⟨fun _ => Or.inl rfl, fun _ => Or.inl rfl, ?_⟩
  intro j r h
  simp only [Program.environment] at h
  cases hkey : p.keys[j]? with
  | none => simp [hkey] at h
  | some k =>
    cases hs : c.stipulations.find? (fun s => s.1.canonical == k) with
    | some pair =>
      simp [hkey, hs] at h
      subst r
      exact .inl rfl
    | none =>
      cases hg : p.openPremise k <;>
        simp [hkey, hs, hg, guard] at h
      · contradiction
      subst r
      exact .inl rfl

/-- Instantiation on actual DSL programs, with no caller-supplied well-formedness
    premise. The alternating bounds are consistent fixed points. -/
theorem Program.compiled_convergence (p : Program) (c : Case) (l : EvalLayer) :
    let prog := p.compile c l
    let env := p.environment c
    let r := refEvalProgram prog env l
    stateLe (prog.rules.length + prog.judgments.length) r.lower r.upper ∧
    stepProgram prog env l false r.lower r.upper = r.lower ∧
    stepProgram prog env l true r.upper r.lower = r.upper := by
  have h := aft_wfs_converges_and_consistent _ (p.compile_wf c l) _ (p.environment_wf c) l
  exact ⟨h.2.2.1,h.2.2.2.2.2⟩

/-- A concrete refinement at fixed program, source selection and guards cannot
    reverse a definite epistemic answer for any judgment. -/
theorem Program.compiled_partiality (p : Program) (c : Case) (w : CaseEnv)
    (hw : w.wf) (hγ : (p.environment c).inGamma w) :
    let prog := p.compile c .epistemic
    let current := (p.decideSnapshot c).epistemic
    let exactResult := refEvalProgram prog w .epistemic
    ∀ j, j < prog.judgments.length →
      (current.judgmentTruth prog j = .tTrue → exactResult.judgmentTruth prog j = .tTrue) ∧
      (current.judgmentTruth prog j = .tFalse → exactResult.judgmentTruth prog j = .tFalse) :=
  (epistemic_partiality_soundness _ (p.compile_wf c .epistemic) (p.environment_wf c) hw hγ).2

end LexKernel
