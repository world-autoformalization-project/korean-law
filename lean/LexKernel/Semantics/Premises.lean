import LexKernel.NormativeIR.Rule

/-! Occurrence, scope and required premises of statutory conditions. -/
namespace LexKernel

/-- All occurrences, including negated and unselected branches. A named
    clause is addressable independently of the occurrences inside it. -/
def ConditionExpr.leaves : ConditionExpr → List ConditionExpr
  | .both a b | .either a b | .guarded _ a b => a.leaves ++ b.leaves
  | .neg a => a.leaves
  | .clause k a => .clause k a :: a.leaves
  | a => [a]

def StatutoryRule.leaves (r : StatutoryRule) :=
  r.pre.leaves ++ (r.exc.map ConditionExpr.leaves).getD []


/-- A replacement or a contrast must identify exactly one occurrence in
    the entire rule, including exceptions. -/
def StatutoryRule.uniqueClause (r : StatutoryRule) (label : String) : Bool :=
  !isBlankString label &&
    (r.leaves.filter fun | .clause k _ => k == label | _ => false).length == 1

/-- A mandatory positive premise cannot be bypassed by choosing another
    branch. Negation never establishes the presence of such a premise. -/
def ConditionExpr.requiresPositive (matchesPremise : ConditionExpr → Bool) : ConditionExpr → Bool
  | .both a b => requiresPositive matchesPremise a || requiresPositive matchesPremise b
  | .either a b | .guarded _ a b => requiresPositive matchesPremise a && requiresPositive matchesPremise b
  | .neg _ => false
  | clause@(.clause _ body) => matchesPremise clause || requiresPositive matchesPremise body
  | leaf => matchesPremise leaf

/-- Sufficient structural evidence. This does not decide all consequences
    of the conditions, or infer a positive premise through negation.
    The occurrence witnessing a successful alternative may differ between
    alternatives. -/
theorem ConditionExpr.requiresPositive_sound
    (holds : ConditionExpr → Prop)
    (conj : ∀ a b, holds (.both a b) → holds a ∧ holds b)
    (disj : ∀ a b, holds (.either a b) → holds a ∨ holds b)
    (branch : ∀ ks a b, holds (.guarded ks a b) → holds a ∨ holds b)
    (label : ∀ k a, holds (.clause k a) → holds a)
    (test : ConditionExpr → Bool) (e : ConditionExpr)
    (required : e.requiresPositive test = true) (yes : holds e) :
    ∃ x ∈ e.leaves, test x = true ∧ holds x := by
  induction e with
  | both a b ha hb =>
    rw [requiresPositive, Bool.or_eq_true] at required
    obtain ⟨left,right⟩ := conj a b yes
    rw [leaves]
    rcases required with h | h
    · obtain ⟨x,hx,h⟩ := ha h left
      exact ⟨x,List.mem_append_left _ hx,h⟩
    · obtain ⟨x,hx,h⟩ := hb h right
      exact ⟨x,List.mem_append_right _ hx,h⟩
  | either a b ha hb | guarded _ a b ha hb =>
    rw [requiresPositive, Bool.and_eq_true] at required
    have active : holds a ∨ holds b := by
      first | exact disj a b yes | exact branch _ a b yes
    rw [leaves]
    rcases active with h | h
    · obtain ⟨x,hx,h⟩ := ha required.1 h
      exact ⟨x,List.mem_append_left _ hx,h⟩
    · obtain ⟨x,hx,h⟩ := hb required.2 h
      exact ⟨x,List.mem_append_right _ hx,h⟩
  | clause k a ha =>
    rw [requiresPositive, Bool.or_eq_true] at required
    rw [leaves]
    rcases required with h | h
    · exact ⟨_,List.mem_cons_self _ _, h,yes⟩
    · obtain ⟨x,hx,h⟩ := ha h (label k a yes)
      exact ⟨x,List.mem_cons_of_mem _ hx,h⟩
  | neg => simp [requiresPositive] at required
  | _ =>
    exact ⟨_,List.mem_cons_self _ _,required,yes⟩

end LexKernel
