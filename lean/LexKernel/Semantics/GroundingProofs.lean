import LexKernel.Semantics.Grounding
import LexKernel.Semantics.Compile

/-! Compilation preserves ground identities and finite quantification. -/
namespace LexKernel.Grounding
open Semantics

theorem compiled_identity (a b : Atom) :
    a.ground.canonical.ir = b.ground.canonical.ir ↔ a = b := by
  rw [← ground_eq]
  rw [Judgment.ir_eq_iff, Judgment.canonical_idem, Judgment.canonical_idem]
  simp [Atom.ground,Judgment.canonical]

private theorem lookup_index (keys : List Judgment) (key : Judgment) (h : key ∈ keys) :
    keys[keys.indexOf key]? = some key := by
  induction keys with
  | nil => contradiction
  | cons head tail ih =>
    by_cases same : head = key
    · subst head; simp [List.indexOf_cons]
    · have rest : key ∈ tail := (List.mem_cons.mp h).resolve_left (Ne.symm same)
      have different : (head == key) = false := by simp [same]
      simpa [List.indexOf_cons,different] using ih rest

/-- Indices, not just exported IR labels, distinguish every registered pair.
    For absent keys indexOf would instead return the same sentinel. -/
theorem lowered_identity (p : Program) (c : Case) (l : EvalLayer)
    (who : String) (neg : Bool) (a b : Atom)
    (ha : a.ground ∈ p.keys) (hb : b.ground ∈ p.keys) :
    p.lower c l who neg (.judgment a.ground) =
    p.lower c l who neg (.judgment b.ground) ↔ a = b := by
  constructor
  · intro h
    change CoreCond.atom (.judgment (p.keys.indexOf a.ground)) =
      CoreCond.atom (.judgment (p.keys.indexOf b.ground)) at h
    have indices := CoreAtom.judgment.inj (CoreCond.atom.inj h)
    have lookup := lookup_index p.keys a.ground ha
    rw [indices, lookup_index p.keys b.ground hb] at lookup
    exact (ground_eq a b).mp (Option.some.inj lookup.symm)
  · rintro rfl; rfl

theorem bind_preserves_identity (s : Signature) (x y : Values s.fields) :
    (s.bind x).ground.canonical.ir = (s.bind y).ground.canonical.ir ↔ x = y := by
  rw [compiled_identity, ← ground_eq, bind_ground]

/-- Preservation at arbitrary WFS bounds, for each procedure and polarity.
    The fold is on approximations, including their error components. -/
theorem expansion_preserves (p : Program) (c : Case) (layer : EvalLayer)
    (who : String) (neg : Bool) (posState negState : List Bool)
    (q : Quantifier) (xs : List α) (body : α → ConditionExpr) :
    let eval := fun a => evalCondPolarity (p.compile c layer) (p.environment c)
      layer who neg posState negState (p.lower c layer who neg a)
    eval (expand q xs body) =
      match q with
      | .every => xs.foldr (fun x acc => abAnd (eval (body x)) acc) (.ok .tTrue)
      | .someMember => xs.foldr (fun x acc => abOr (eval (body x)) acc) (.ok .tFalse) := by
  cases q <;> induction xs with
  | nil => simp only [expand,List.foldr,Program.lower,eval_observation]; rfl
  | cons x xs ih =>
    simp only [expand,List.foldr,Program.lower,eval_cAnd,eval_cOr] at ih ⊢
    rw [ih]

end LexKernel.Grounding
