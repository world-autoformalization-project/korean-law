import LexKernel.Expressiveness
import LexKernel.Semantics.Compile

/-!
Specialize a statutory condition to the source language of the NAND proof.
Only this proof module uses the source formula. The evaluator still runs
`Program.lower` directly. The correspondence fixes the same atomic evidence,
calendar, quantity operations and judgment indices on both sides.
-/

namespace LexKernel
open Semantics Expressiveness

private def observation (derived : Bool) (v : ApproxResult ApproxBool) : Formula :=
  if derived then
    match v with
    | ⟨some b,false⟩ => .atom (.fixedJudgment b)
    | ⟨some .tUnknown,true⟩ =>
      .both (.atom (.fixedJudgment .tUnknown)) (.constant (.mayErr .tTrue))
    | _ => .constant v
  else .constant v

private theorem compile_observation (d : Bool) (v : ApproxResult ApproxBool) :
    (observation d v).compile = CoreCond.observation d v := by
  rcases v with ⟨_|⟨_ | _ | _⟩,err⟩ <;> cases d <;> cases err <;> rfl

/-- Retain the propositional structure before the NAND translation. Facts
    already depend on the polarity at their occurrence. Slots and judgment
    references are observed later, at each pair of WFS bounds. -/
noncomputable def Program.sourceFormula (p : Program) (c : Case) (l : EvalLayer) (who : String)
    (negative : Bool) : ConditionExpr → Formula
  | .fact k _ standard bearer role fallback =>
    observation (c.derivedKeys.contains k) (.ok (match evidence c k with
      | none => .tUnknown
      | some e => match l with
        | .epistemic => e.resolvesTo3Opt standard
        | .adjudicative | .pleadingClosure =>
          fallback.assess e standard bearer role who negative))
  | .slot s => .atom s.atom
  | .judgment k => .atom (.judgment (p.keys.indexOf k.canonical))
  | .normValid id => .atom (.normValid ((p.rules.map (·.id)).indexOf id))
  | .supportedBy id k =>
    if let some v := p.resolvedOrigin id k then .atom (.fixedJudgment v)
    else .atom (.judgment (p.keys.length + p.origins.indexOf (id,k.canonical)))
  | .absent k => .constant (.ok (c.absent k))
  | .cmp op a b => observation (c.derivedComparison a b)
      (compareAmounts op (a.eval c p.tables) (b.eval c p.tables))
  | .temporal t => .constant (.ok (optBoolToTruth3 (t.holds c.timeline)))
  | .neg a => .neg (p.sourceFormula c l who (!negative) a)
  | .both a b => .both (p.sourceFormula c l who negative a) (p.sourceFormula c l who negative b)
  | .either a b => .either (p.sourceFormula c l who negative a) (p.sourceFormula c l who negative b)
  | .guarded keys a b =>
    let stipulated := a.leaves.any fun
      | .judgment k => (c.stipulations.lookup k.canonical).isSome
      | _ => false
    if (keys.any c.present || keys.any c.deferred) || stipulated then p.sourceFormula c l who negative a
    else p.sourceFormula c l who negative b
  | .clause _ a => p.sourceFormula c l who negative a

/-- Structural equality of the generated trees, including private witnesses
    for producer-specific support. Guards specialize before compilation. -/
theorem Program.lower_eq_compile (p : Program) (c : Case) (l : EvalLayer)
    (who : String) (negative : Bool) (e : ConditionExpr) :
    p.lower c l who negative e = (p.sourceFormula c l who negative e).compile := by
  induction e generalizing negative with
  | fact k _ _ _ _ _ =>
    simp only [Program.lower, Program.sourceFormula, compile_observation]
    cases evidence c k <;> cases l <;> rfl
  | cmp _ _ _ => exact (compile_observation _ _).symm
  | slot _ | judgment _ | normValid _ | absent _ | temporal _ => rfl
  | supportedBy id k =>
    simp only [Program.lower, Program.sourceFormula]
    cases p.resolvedOrigin id k <;> rfl
  | neg a ih => simp only [Program.lower, Program.sourceFormula, Formula.compile, ih]
  | both a b ha hb | either a b ha hb =>
    simp only [Program.lower, Program.sourceFormula, Formula.compile, ha, hb]
  | clause _ a ih => exact ih negative
  | guarded keys a b ha hb =>
    have selected : a.stipulationKeys.any (fun k => (c.stipulations.lookup k).isSome) =
        (a.leaves.any fun | .judgment k => (c.stipulations.lookup k.canonical).isSome | _ => false) := by
      rw [ConditionExpr.stipulationKeys, List.any_filterMap]
      apply congrArg (List.any a.leaves)
      funext x
      cases x <;> rfl
    simp only [Program.lower, Program.sourceFormula, Program.guardSelected, selected, ha, hb]
    rw [Bool.or_comm, apply_ite Formula.compile]

/-- Before disclosure the answer and its reasons are both invisible. -/
theorem Case.withheld_assessment_irrelevant (c : Case) (k : String) (value : LegalAssessment)
    (later : (c.disclosed k).any c.timeline.asOf.lt = true) :
    ({c with assessment := fun j => if j = k then some value else c.assessment j} : Case).atRecord =
      c.atRecord := by
  simp only [atRecord, visibleAtRecord]
  congr 1
  funext j
  by_cases h : j = k <;> simp [h,later]

/-- Bare facts receive exactly the same reading across parties and
    polarities. No higher layer can supply a missing allocation. -/
theorem Program.unassigned_reading (p : Program) (c : Case) (l : EvalLayer)
    (who k label : String) (std : Option ProofStandard) (negative : Bool) :
    p.lower c l who negative (.fact k label std) =
      .observation (c.derivedKeys.contains k)
        (.ok (((evidence c k).map (·.resolvesTo3Opt std)).getD .tUnknown)) := by
  simp only [Program.lower]
  cases evidence c k <;> cases l <;> rfl

/-- At any two bounds, an unallocated observation cannot establish both
    the positive and negative literal, even for opposing proponents. -/
theorem Program.unassigned_consistent (p : Program) (c : Case) (l : EvalLayer)
    (a b k label : String) (std : Option ProofStandard) (x y x' y' : List Bool) :
    let v := fun (who : String) (pos neg : List Bool) (e : ConditionExpr) =>
      evalCondPolarity (p.compile c l) (p.environment c) l who false pos neg
        (p.lower c l who false e)
    let fact := ConditionExpr.fact k label std
    isDefTrue (v a x y fact) = true → isDefTrue (v b x' y' (.neg fact)) = false := by
  dsimp only
  rw [show p.lower c l b false (.neg (.fact k label std)) =
      (p.lower c l b true (.fact k label std)).cNot from rfl]
  rw [eval_cNot, unassigned_reading, unassigned_reading]
  simp only [eval_observation]
  cases ((evidence c k).map (·.resolvesTo3Opt std)).getD .tUnknown <;> decide

/-- All components of the result agree, even when arithmetic can fail.
    The input polarity applies to both fact specialization and WFS lookup. -/
theorem Program.lower_correct (p : Program) (c : Case) (l : EvalLayer)
    (who : String) (pos neg : List Bool) (negative : Bool) (e : ConditionExpr) :
    evalCondPolarity (p.compile c l) (p.environment c) l who negative pos neg
        (p.lower c l who negative e) =
      (p.sourceFormula c l who negative e).eval
        (fun n => evalAtomPolarity (p.compile c l) (p.environment c) l who n pos neg) negative := by
  rw [Program.lower_eq_compile, compile_correct]

/-- Compilation uses positive polarity at prerequisites and negative polarity
    at exceptions. Absence of an exception remains absence in the result. -/
theorem Program.compiled_conditions_correct (p : Program) (c : Case) (l : EvalLayer)
    (pos neg : List Bool) (i : Nat) (r : StatutoryRule) (h : p.rules[i]? = some r) :
    let prog := p.compile c l
    let env := p.environment c
    let observe := fun n => evalAtomPolarity prog env l r.proponent n pos neg
    ∃ row, prog.rules[i]? = some row ∧ row.proponent = r.proponent ∧
      evalCondPolarity prog env l row.proponent false pos neg row.pre =
        (p.sourceFormula c l r.proponent false r.pre).eval observe false ∧
      row.exc.map (evalCondPolarity prog env l row.proponent true pos neg) =
        r.exc.map (fun e => (p.sourceFormula c l r.proponent true e).eval observe true) := by
  dsimp only
  have rows : ∃ row, (p.compile c l).rules[i]? = some row ∧ row.proponent = r.proponent ∧
      row.pre = p.lower c l r.proponent false r.pre ∧
      row.exc = r.exc.map (p.lower c l r.proponent true) := by
    simp only [Program.compile, List.getElem?_map, h, Option.map]
    exact ⟨_,rfl,rfl,rfl,rfl⟩
  obtain ⟨row, found, who, pre, exc⟩ := rows
  refine ⟨row, found, who, ?_, ?_⟩
  · rw [who, pre, Program.lower_correct]
  · rw [who, exc]
    cases r.exc with
    | none => rfl
    | some e => simp only [Option.map, Program.lower_correct]

/-- The private block starts beyond the public keys, even if an input
    stipulates the same proposition as the designated producer. -/
theorem Program.private_support_not_stipulable (p : Program) (c : Case) (offset : Nat) :
    (p.environment c).stipulated (p.keys.length + offset) = none := by
  have h : p.keys[p.keys.length + offset]? = none := List.getElem?_eq_none (by omega)
  simp [Program.environment, h]

end LexKernel
