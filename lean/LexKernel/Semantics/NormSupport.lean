import LexKernel.Semantics.Norms
import LexKernel.Semantics.Compile

namespace LexKernel
open Semantics

/-- Read one norm from an existing result. External stipulations, other
    public producers and unrelated conclusions do not supply a witness. -/
def Program.normSupport (p : Program) [p.OriginTable] (result : RefEvalResult)
    (n : NormRef) : Truth3 :=
  let selected := p.rules.filter n.matches
  if selected.any (fun r => p.supportTruth result r n.key == .tTrue) then .tTrue
  else if selected.any (fun r => p.supportTruth result r n.key == .tUnknown) ||
      (selected.isEmpty && !p.closedSlice && p.editions.any (fun r => n.matches r && !r.closedHistory)) then
    .tUnknown
  else .tFalse

theorem Program.norm_has_ground (p : Program) [p.OriginTable] (result : RefEvalResult)
    (n : NormRef) (h : p.normSupport result n = .tTrue) :
    ∃ r ∈ p.rules, n.matches r = true ∧ n.key.canonical ∈ r.claims ∧
      p.supportTruth result r n.key = .tTrue := by
  unfold normSupport at h
  dsimp only at h
  split at h
  · rename_i supported
    obtain ⟨r,inSet,v⟩ := List.any_eq_true.mp supported
    obtain ⟨hr,hmatch⟩ := List.mem_filter.mp inSet
    have v := eq_of_beq v
    refine ⟨r,hr,hmatch,?_,v⟩
    by_cases member : n.key.canonical ∈ r.claims
    · exact member
    · simp [supportTruth,member] at v
  · split at h <;> contradiction

/-- The compiler evaluates the exact disjunction of producer-specific
    paths at either polarity and arbitrary WFS approximants. -/
theorem NormRef.disjunction (n : NormRef) (p : Program) (c : Case) (layer : EvalLayer)
    (who : String) (negative : Bool) (pos neg : List Bool)
    (r : StatutoryRule) (rs : List StatutoryRule) :
    let eval := fun e => evalCondPolarity (p.compile c layer) (p.environment c)
      layer who negative pos neg (p.lower c layer who negative e)
    eval (n.anyPath (r :: rs)) =
      (r :: rs).foldr (fun s a => abOr (eval (.supportedBy s.id n.key)) a) (.ok .tFalse) := by
  dsimp only
  induction rs generalizing r with
  | nil =>
    simp only [NormRef.anyPath,List.foldr]
    generalize evalCondPolarity _ _ _ _ _ _ _ _ = v
    rcases v with ⟨_ | (_ | _ | _),_ | _⟩ <;> rfl
  | cons s rest ih =>
    simp only [NormRef.anyPath,Program.lower,eval_cOr,ih,List.foldr]

end LexKernel
