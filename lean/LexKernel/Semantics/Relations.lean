import LexKernel.NormativeIR.Rule

namespace LexKernel

def bindPosition (f : String → String) : Position → Position :=
  HohfeldPosition.mapTerms f id

theorem bind_correlative (f : String → String) (p : Position) :
    bindPosition f p.correlative = (bindPosition f p).correlative :=
  HohfeldPosition.mapTerms_correlative f id (fun _ => rfl) p

def Position.conflicts (a b : Position) : Bool :=
  let x := canonicalPosition a
  let y := canonicalPosition b
  canonicalPosition x.opposite == y ||
  match x, y with
  | .claim h c t, .claim i d u => h == i && c == d && t == u.flip
  | _, _ => false

/-- Identifying parties may introduce a conflict. Existing conflicts
    survive any common substitution preserving action polarity. -/
theorem Position.conflicts_mapTerms (f : String → String) (t : ActionTerm → ActionTerm)
    (polarity : ∀ a, t a.flip = (t a).flip) (p q : Position)
    (conflict : p.conflicts q = true) :
    Position.conflicts (p.mapTerms f t) (q.mapTerms f t) = true := by
  simp only [Position.conflicts, Bool.or_eq_true, beq_iff_eq] at conflict ⊢
  rw [canonicalPosition_mapTerms f t polarity p, canonicalPosition_mapTerms f t polarity q]
  rcases conflict with h | h
  · left
    rw [← HohfeldPosition.mapTerms_opposite f t polarity,
      canonicalPosition_mapTerms f t polarity, h]
  · right
    generalize canonicalPosition p = x at h ⊢
    generalize canonicalPosition q = y at h ⊢
    cases x <;> cases y <;> simp [HohfeldPosition.mapTerms] at h ⊢
    obtain ⟨⟨rfl,rfl⟩,rfl⟩ := h
    simp [polarity]

example :
    let p : Position := .claim "a" "b" {id := "pay"}
    let q : Position := .noRight "a" "c" {id := "pay"}
    let identify := fun a => if a == "c" then "b" else a
    p.conflicts q = false ∧
      Position.conflicts (p.mapTerms identify id) (q.mapTerms identify id) = true := by decide

/-- A validity conflict concerns the same act. Findings additionally
    require the same issue and target. Arbitrary institutional predicates
    have no built-in contrary, even if their names suggest one. -/
def Judgment.conflicts : Judgment → Judgment → Bool
  | .position p, .position q => p.conflicts q
  | .finding a q v, .finding b r w => a == b && q == r && v != w
  | .validity a .valid, .validity b .void
  | .validity a .void, .validity b .valid => a == b
  | _, _ => false

def StatutoryRule.conflicts (a b : StatutoryRule) : Bool :=
  a.conclusions.any fun k => b.conclusions.any (k.conflicts ·)

/-- Keep the active rule even when no position or act status is projected.
    Mutex constraints range over relations with an active rule. -/
structure BoundRule where
  relation : String
  scope : String
  rule : String
  effects : List Judgment

/-- Only party occurrences in the projected conclusions are role bindings.
    A ground, performance or institutional argument is not a party. -/
def Judgment.boundRoles : Judgment → List String
  | .position p => let (_,a,b,_) := positionParts p; [a,b]
  | .finding _ (.opposability who) _ => [who]
  | _ => []

def StatutoryRule.boundRoles (r : StatutoryRule) := r.conclusions.flatMap Judgment.boundRoles

private def bindEffect (actor : String → String) : Judgment → Option Judgment
  | .position p => some (.position (bindPosition actor p))
  | .finding act q yes => some (.finding act (q.bindParty actor) yes)
  | k@(.validity ..) => some k
  | .institution .. => none

def bindEffects (actor : String → String) (conclusions : List Judgment) : List Judgment :=
  conclusions.filterMap (bindEffect actor)

theorem bindEffects_agree (f g : String → String) (cs : List Judgment)
    (agree : ∀ k ∈ cs.flatMap Judgment.boundRoles, f k = g k) :
    bindEffects f cs = bindEffects g cs := by
  unfold bindEffects
  induction cs with
  | nil => rfl
  | cons c cs ih =>
    have head : ∀ k ∈ c.boundRoles, f k = g k :=
      fun k hk => agree k (by simp [hk])
    have same : bindEffect f c = bindEffect g c := by
      cases c with
      | position p =>
        cases p <;> simp [Judgment.boundRoles,positionParts] at head <;>
          simp [bindEffect,bindPosition,HohfeldPosition.mapTerms,head]
      | finding act q yes =>
        cases q <;> simp [Judgment.boundRoles] at head <;> simp [bindEffect,ActQuestion.bindParty,head]
      | _ => rfl
    have tail := ih fun k hk => agree k (by simp [hk])
    simp [List.filterMap,same,tail]

structure BoundEffect where
  origin : BoundRule
  conclusion : Judgment

def BoundRule.expand (r : BoundRule) : List BoundEffect :=
  r.effects.map (BoundEffect.mk r)

def BoundEffect.conflicts (a b : BoundEffect) : Bool :=
  a.origin.scope == b.origin.scope && a.conclusion.conflicts b.conclusion

def conflictingPairs : List BoundEffect → List (BoundEffect × BoundEffect)
  | [] => []
  | a::rest => (rest.filter (a.conflicts ·)).map (a,·) ++ conflictingPairs rest

def Mutex.excess (m : Mutex) (rules : List BoundRule) : List String :=
  let relevant := rules.filter fun a => m.ruleIds.contains a.rule
  (relevant.map (·.scope)).eraseDups.filter fun s =>
    ((relevant.filter (·.scope == s)).map (·.relation)).eraseDups.length > m.limit

theorem duty_conflicts_with_prohibition :
    Position.conflicts (.claim "a" "b" {id := "pay"}) (.duty "b" "a" {id := "pay", refrain := true}) = true := by decide

theorem different_counterparty_is_distinct :
    Position.conflicts (.claim "a" "b" {id := "pay"}) (.noRight "a" "c" {id := "pay"}) = false := by decide

theorem opposite_validity_same_act (a b : String) :
    (Judgment.validity a .valid).conflicts (.validity b .void) = true ↔ a = b := by
  simp [Judgment.conflicts]

theorem validity_needs_shared_scope (a b : BoundRule) (act : String) :
    (BoundEffect.mk a (.validity act .void)).conflicts
      (BoundEffect.mk b (.validity act .valid)) = true ↔ a.scope = b.scope := by
  simp [BoundEffect.conflicts, Judgment.conflicts]

theorem all_position_conclusions_bind (f : String → String) (p q : Position) :
    bindEffects f [.institution "status" [], .position p, .validity "act" .void, .position q] =
      [.position (bindPosition f p), .validity "act" .void, .position (bindPosition f q)] := rfl

theorem mutex_counts_relations_without_positions :
    let m : Mutex := ⟨["r","s"],1⟩
    let a : BoundRule := ⟨"a","shared","r",[]⟩
    let b : BoundRule := ⟨"a","shared","s",[.validity "act" .void]⟩
    m.excess [a,b] = [] ∧ m.excess [a,b,{a with relation := "b"}] = ["shared"] := by decide

end LexKernel
