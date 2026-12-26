import LexKernel.Semantics.Relations
import LexKernel.Semantics.Transitions

namespace LexKernel.ConflictDiscovery
open Semantics

/-- The second kind of incompatibility is a duty to act and a duty to
    refrain, including either party's description of the relation. -/
def ContraryDuties (p q : Position) : Prop :=
  ∃ h c t, canonicalPosition p = .claim h c t ∧ canonicalPosition q = .claim h c t.flip

theorem position_iff (p q : Position) :
    p.conflicts q = true ↔
      (p.opposite = q ∨ p.opposite = q.correlative) ∨ ContraryDuties p q := by
  have same : canonicalPosition (canonicalPosition p).opposite = canonicalPosition p.opposite := by
    cases p <;> simp [canonicalPosition, HohfeldPosition.opposite, HohfeldPosition.correlative]
  unfold Position.conflicts ContraryDuties
  simp only [same, Bool.or_eq_true, beq_iff_eq, canonicalPosition_eq_iff]
  apply or_congr Iff.rfl
  cases canonicalPosition p <;> cases canonicalPosition q <;> simp
  rename_i x y t u v w
  have flip : t = w.flip ↔ w = t.flip := by
    constructor <;> rintro rfl <;> simp
  rw [flip]
  constructor
  · rintro ⟨⟨a,b⟩,c⟩
    exact ⟨u,v,t,⟨a,b,rfl⟩,rfl,rfl,c⟩
  · rintro ⟨_,_,_,⟨rfl,rfl,rfl⟩,rfl,rfl,rfl⟩
    exact ⟨⟨rfl,rfl⟩,rfl⟩

private theorem symmetric (a b : Judgment) :
    a.conflicts b = true ↔ b.conflicts a = true := by
  cases a <;> cases b <;> simp [Judgment.conflicts]
  · rename_i p q
    apply Bool.eq_iff_iff.mpr
    rw [position_iff, position_iff]
    apply or_congr
    · have opp : ∀ x y : Position, x.opposite = y ↔ y.opposite = x := by
        intro x y
        constructor <;> rintro rfl <;> exact hohfeld_opposite_involution _
      rw [opp p q,opp p q.correlative,← jural_square]
      exact or_congr Iff.rfl ⟨fun h => by rw [← h,hohfeld_correlative_involution],
        fun h => by rw [h,hohfeld_correlative_involution]⟩
    · constructor <;> rintro ⟨h,c,t,l,r⟩ <;> exact ⟨h,c,t.flip,r,by simpa using l⟩
  · rename_i x y u v
    cases y <;> cases v <;> simp [Judgment.conflicts] <;> apply Bool.eq_iff_iff.mpr <;>
      simp only [beq_iff_eq] <;> exact eq_comm
  · exact and_congr (and_congr eq_comm eq_comm) ne_comm

private theorem irreflexive (a : Judgment) : a.conflicts a = false := by
  cases a <;> simp [Judgment.conflicts]
  · rename_i p
    cases p <;> simp [Position.conflicts, canonicalPosition, HohfeldPosition.opposite,
      HohfeldPosition.correlative, ActionTerm.flip] <;>
      intro h <;> have bad := congrArg ActionTerm.refrain h <;> simp at bad

structure Path where
  rule : StatutoryRule
  key : Judgment

def paths (rules : List StatutoryRule) : List Path :=
  rules.flatMap fun r => r.conclusions.map (Path.mk r)

/-- No requirement for a priority edge, rebuttal, distinct rules or named norms. -/
def candidates : List Path → List (Path × Path)
  | [] => []
  | a :: rest => (rest.filter (a.key.conflicts ·.key)).map (a,·) ++ candidates rest

theorem candidates_iff (xs : List Path) (a b : Path) :
    ((a,b) ∈ candidates xs ∨ (b,a) ∈ candidates xs) ↔
      a ∈ xs ∧ b ∈ xs ∧ a.key.conflicts b.key = true := by
  induction xs with
  | nil => simp [candidates]
  | cons x xs ih =>
    simp only [candidates,List.mem_append,List.mem_map,List.mem_filter,Prod.mk.injEq,
      List.mem_cons,← and_assoc,exists_eq_right]
    simp only [and_assoc]
    have ab : a = b → a.key.conflicts b.key ≠ true := by
      rintro rfl
      simp [irreflexive]
    have s := symmetric a.key b.key
    constructor
    · rintro ((⟨hb,h,rfl⟩ | h) | ⟨ha,h,rfl⟩ | h)
      · exact ⟨.inl rfl,.inr hb,h⟩
      · obtain ⟨ha,hb,hc⟩ := ih.mp (.inl h)
        exact ⟨.inr ha,.inr hb,hc⟩
      · exact ⟨.inr ha,.inl rfl,s.mpr h⟩
      · obtain ⟨ha,hb,hc⟩ := ih.mp (.inr h)
        exact ⟨.inr ha,.inr hb,hc⟩
    · rintro ⟨rfl | ha,rfl | hb,h⟩
      · exact False.elim (ab rfl h)
      · exact .inl (.inl ⟨hb,h,rfl⟩)
      · exact .inr (.inl ⟨ha,s.mp h,rfl⟩)
      · exact (ih.mpr ⟨ha,hb,h⟩).imp Or.inr Or.inr

private theorem mem_paths (xs : List StatutoryRule) (a : Path) :
    a ∈ paths xs ↔ a.rule ∈ xs ∧ a.key ∈ a.rule.conclusions := by
  cases a
  simp [paths]

/-- A missing event never establishes co-occurrence by the edition
    selector's fallback. A dated exercise is a separate comparison. -/
private def sameDate (t : EventTimeline) (a b : String) : Truth3 :=
  let date := fun k => if k == "asOf" then some t.asOf else t.event k
  match date a, date b with
  | some x, some y => if x == y then .tTrue else .tFalse
  | _, _ => .tUnknown

private def Path.scope (a : Path) :=
  if a.key == a.rule.primary then a.rule.scopedEffect else none

private def Path.requiresHistory (a : Path) :=
  (a.key == a.rule.primary && a.rule.transition.isSome) ||
    a.rule.obligation.any (fun o => a.key.canonical == (Judgment.position o.duty).canonical)

private def overlap (t : EventTimeline) (a b : Path) : Truth3 :=
  if a.requiresHistory || b.requiresHistory then .tUnknown else
  match a.scope, b.scope with
  | none, none => .tTrue
  | some x, some y =>
    match x.persons.find? y.persons.contains with
    | none => .tFalse
    | some person =>
      let q : EffectQuery := ⟨t.asOf,person,x.objectId,x.jurisdiction⟩
      k3And2 (x.applies t .tTrue q) (y.applies t .tTrue q)
  | _, _ => .tUnknown

def sameScope (t : EventTimeline) (a b : Path) : Truth3 :=
  k3And [sameDate t a.rule.anchor b.rule.anchor,
    sameDate t (a.rule.exerciseAt.getD "asOf") (b.rule.exerciseAt.getD "asOf"), overlap t a b]

def coSupported (p : Program) [p.OriginTable] (t : EventTimeline)
    (result : RefEvalResult) (a b : Path) : Truth3 :=
  k3And2 (sameScope t a b)
    (k3And2 (p.supportTruth result a.rule a.key) (p.supportTruth result b.rule b.key))

/-- Exact for selected paths, the stated conflict relation and a common
    observation. The truth of a public judgment alone is insufficient. -/
theorem discovered_iff (p : Program) [p.OriginTable] (t : EventTimeline)
    (result : RefEvalResult) (a b : Path) :
    let found := candidates (paths p.rules)
    ((a,b) ∈ found ∨ (b,a) ∈ found) ∧ coSupported p t result a b = .tTrue ↔
      (a.rule ∈ p.rules ∧ a.key ∈ a.rule.conclusions) ∧
      (b.rule ∈ p.rules ∧ b.key ∈ b.rule.conclusions) ∧
      a.key.conflicts b.key = true ∧ sameScope t a b = .tTrue ∧
      p.supportTruth result a.rule a.key = .tTrue ∧
      p.supportTruth result b.rule b.key = .tTrue := by
  have both (x y : Truth3) : k3And2 x y = .tTrue ↔ x = .tTrue ∧ y = .tTrue := by
    cases x <;> cases y <;> decide
  simp only [candidates_iff,mem_paths,coSupported,both,and_assoc]

end LexKernel.ConflictDiscovery
