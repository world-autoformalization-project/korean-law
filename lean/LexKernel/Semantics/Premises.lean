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

/-- A route is one way to support the requested polarity. To satisfy a
    conjunction, both sides are needed. To refute it either will do.
    With an unresolved guard the test must hold for either branch.
    `underNegation` lets a question be needed for either answer, whereas
    an affirmative citation must stay outside negation. -/
def ConditionExpr.requiredOnPaths (test : ConditionExpr → Bool)
    (choose : List String → ConditionExpr → Option Bool) (underNegation negative : Bool) :
    ConditionExpr → Bool
  | .both a b =>
    let l := requiredOnPaths test choose underNegation negative a
    let r := requiredOnPaths test choose underNegation negative b
    if negative then l && r else l || r
  | .either a b =>
    let l := requiredOnPaths test choose underNegation negative a
    let r := requiredOnPaths test choose underNegation negative b
    if negative then l || r else l && r
  | .guarded keys a b =>
    match choose keys a with
    | some true => requiredOnPaths test choose underNegation negative a
    | some false => requiredOnPaths test choose underNegation negative b
    | none => requiredOnPaths test choose underNegation negative a &&
        requiredOnPaths test choose underNegation negative b
  | .neg a => underNegation && requiredOnPaths test choose underNegation (!negative) a
  | clause@(.clause _ body) => test clause || requiredOnPaths test choose underNegation negative body
  | leaf => test leaf

/-- A mandatory positive premise cannot be bypassed by choosing another
    branch. Negation never establishes the presence of such a premise. -/
def ConditionExpr.requiresPositive (matchesPremise : ConditionExpr → Bool) : ConditionExpr → Bool :=
  requiredOnPaths matchesPremise (fun _ _ => none) false false

/-- Any actual route satisfying the requested polarity witnesses the
    necessary occurrence. Neither the test nor the proof requires two-valued
    legal judgments. Positive and negative support are independent inputs. -/
theorem ConditionExpr.requiredOnPaths_sound
    (holds : Bool → ConditionExpr → Prop)
    (choose : List String → ConditionExpr → Option Bool) (underNegation : Bool)
    (both : ∀ a b, holds false (.both a b) → holds false a ∧ holds false b)
    (notBoth : ∀ a b, holds true (.both a b) → holds true a ∨ holds true b)
    (either : ∀ a b, holds false (.either a b) → holds false a ∨ holds false b)
    (neither : ∀ a b, holds true (.either a b) → holds true a ∧ holds true b)
    (branch : ∀ s ks a b, holds s (.guarded ks a b) →
      match choose ks a with
      | some true => holds s a
      | some false => holds s b
      | none => holds s a ∨ holds s b)
    (flip : underNegation = true → ∀ s a, holds s (.neg a) → holds (!s) a)
    (label : ∀ s k a, holds s (.clause k a) → holds s a)
    (test : ConditionExpr → Bool) (negative : Bool) (e : ConditionExpr)
    (required : e.requiredOnPaths test choose underNegation negative = true)
    (yes : holds negative e) :
    ∃ x ∈ e.leaves, test x = true ∧ ∃ sign, holds sign x := by
  induction e generalizing negative with
  | both a b ha hb =>
    rw [leaves]
    cases negative
    · obtain ⟨h,k⟩ := both _ _ yes
      simp only [requiredOnPaths, Bool.false_eq_true, ↓reduceIte, Bool.or_eq_true] at required
      rcases required with q | q
      · obtain ⟨x,hx,w⟩ := ha _ q h
        exact ⟨x,List.mem_append_left _ hx,w⟩
      · obtain ⟨x,hx,w⟩ := hb _ q k
        exact ⟨x,List.mem_append_right _ hx,w⟩
    · have active := notBoth _ _ yes
      simp only [requiredOnPaths, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true] at required
      rcases active with l | r
      · obtain ⟨x,hx,w⟩ := ha _ required.1 l
        exact ⟨x,List.mem_append_left _ hx,w⟩
      · obtain ⟨x,hx,w⟩ := hb _ required.2 r
        exact ⟨x,List.mem_append_right _ hx,w⟩
  | either a b ha hb =>
    rw [leaves]
    cases negative
    · have active := either _ _ yes
      simp only [requiredOnPaths, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true] at required
      rcases active with l | r
      · obtain ⟨x,hx,w⟩ := ha _ required.1 l
        exact ⟨x,List.mem_append_left _ hx,w⟩
      · obtain ⟨x,hx,w⟩ := hb _ required.2 r
        exact ⟨x,List.mem_append_right _ hx,w⟩
    · obtain ⟨h,k⟩ := neither _ _ yes
      simp only [requiredOnPaths, Bool.false_eq_true, ↓reduceIte, Bool.or_eq_true] at required
      rcases required with q | q
      · obtain ⟨x,hx,w⟩ := ha _ q h
        exact ⟨x,List.mem_append_left _ hx,w⟩
      · obtain ⟨x,hx,w⟩ := hb _ q k
        exact ⟨x,List.mem_append_right _ hx,w⟩
  | guarded ks a b ha hb =>
    rw [leaves]
    have active := branch _ _ _ _ yes
    rw [requiredOnPaths] at required
    cases sel : choose ks a with
    | none =>
      simp only [sel, Bool.and_eq_true] at active required
      rcases active with h | h
      · obtain ⟨x,hx,w⟩ := ha _ required.1 h
        exact ⟨x,List.mem_append_left _ hx,w⟩
      · obtain ⟨x,hx,w⟩ := hb _ required.2 h
        exact ⟨x,List.mem_append_right _ hx,w⟩
    | some pick =>
      cases pick <;> simp only [sel] at active required
      · obtain ⟨x,hx,w⟩ := hb _ required active
        exact ⟨x,List.mem_append_right _ hx,w⟩
      · obtain ⟨x,hx,w⟩ := ha _ required active
        exact ⟨x,List.mem_append_left _ hx,w⟩
  | neg a ha =>
    rw [requiredOnPaths, Bool.and_eq_true] at required
    exact ha _ required.2 (flip required.1 _ _ yes)
  | clause k a ha =>
    rw [requiredOnPaths, Bool.or_eq_true] at required
    rw [leaves]
    rcases required with h | h
    · exact ⟨_,List.mem_cons_self _ _, h,negative,yes⟩
    · obtain ⟨x,hx,w⟩ := ha _ h (label _ _ _ yes)
      exact ⟨x,List.mem_cons_of_mem _ hx,w⟩
  | _ =>
    exact ⟨_,List.mem_cons_self _ _,required,negative,yes⟩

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
  let support := fun s a => s = false ∧ holds a
  have hit := requiredOnPaths_sound support (fun _ _ => none) false
    (fun a b h => ⟨⟨rfl,(conj a b h.2).1⟩,⟨rfl,(conj a b h.2).2⟩⟩)
    (fun _ _ h => nomatch h.1)
    (fun a b h => (disj a b h.2).imp (And.intro rfl) (And.intro rfl))
    (fun _ _ h => nomatch h.1)
    (fun _ ks a b h => (branch ks a b h.2).imp (And.intro h.1) (And.intro h.1))
    (fun h => nomatch h) (fun _ k a h => ⟨h.1,label k a h.2⟩)
    test false e required ⟨rfl,yes⟩
  obtain ⟨x,hx,w,_,_,h⟩ := hit
  exact ⟨x,hx,w,h⟩

/-- Path through positive conjunctions to a marker and its body.
    False selects the left conjunct, true the right. A mandatory unique
    occurrence can never be under a choice or a negation. -/
def ConditionExpr.conjunct (name : String) : ConditionExpr → Option (List Bool × ConditionExpr)
  | .clause k a => if k == name then some ([],a) else a.conjunct name
  | .both a b =>
    match a.conjunct name with
    | some (path,x) => some (false :: path,x)
    | none => (b.conjunct name).map fun (path,x) => (true :: path,x)
  | _ => none

def StatutoryRule.requiredClause (r : StatutoryRule) (key : Judgment) : Option String :=
  (r.requiredClauses.find? (fun e => e.1.canonical == key.canonical)).map Prod.snd

def StatutoryRule.requiredCondition (r : StatutoryRule) (key : Judgment) : Option ConditionExpr := do
  let label ← r.requiredClause key
  return (← r.pre.conjunct label).2

theorem ConditionExpr.conjunct_required (e : ConditionExpr) (label : String)
    (found : (e.conjunct label).isSome) :
    e.requiresPositive (fun | .clause k _ => k == label | _ => false) := by
  induction e <;> simp only [conjunct] at found <;> try contradiction
  case clause k a ih =>
    apply (Bool.or_eq_true _ _).mpr
    split at found
    · exact .inl (by assumption)
    · exact .inr (ih found)
  case both a b ha hb =>
    apply (Bool.or_eq_true _ _).mpr
    split at found
    · rename_i path x left
      exact .inl (ha (by rw [left]; rfl))
    · exact .inr (hb (by simpa using found))

end LexKernel
