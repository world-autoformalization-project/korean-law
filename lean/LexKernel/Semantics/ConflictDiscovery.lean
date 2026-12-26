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
def candidatesBy {α : Type} (key : α → Judgment) : List α → List (α × α)
  | [] => []
  | a :: rest => (rest.filter fun b => (key a).conflicts (key b)).map (a,·) ++ candidatesBy key rest

theorem candidatesBy_iff {α : Type} (key : α → Judgment) (xs : List α) (a b : α) :
    ((a,b) ∈ candidatesBy key xs ∨ (b,a) ∈ candidatesBy key xs) ↔
      a ∈ xs ∧ b ∈ xs ∧ (key a).conflicts (key b) = true := by
  induction xs with
  | nil => simp [candidatesBy]
  | cons x xs ih =>
    simp only [candidatesBy,List.mem_append,List.mem_map,List.mem_filter,Prod.mk.injEq,
      List.mem_cons,← and_assoc,exists_eq_right]
    simp only [and_assoc]
    have ab : a = b → (key a).conflicts (key b) ≠ true := by
      rintro rfl
      simp [irreflexive]
    have s := symmetric (key a) (key b)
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

theorem candidatesBy_map {α β : Type} (key : β → Judgment) (f : α → β) (xs : List α) :
    candidatesBy key (xs.map f) =
      (candidatesBy (key ∘ f) xs).map (fun (a,b) => (f a,f b)) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons,candidatesBy,List.filter_map,List.map_map,List.map_append,ih]
    rfl

def candidates := candidatesBy Path.key

theorem candidates_iff (xs : List Path) (a b : Path) :
    ((a,b) ∈ candidates xs ∨ (b,a) ∈ candidates xs) ↔
      a ∈ xs ∧ b ∈ xs ∧ a.key.conflicts b.key = true :=
  candidatesBy_iff Path.key xs a b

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

private def compareAt (t : EventTimeline) (a : Path)
    (anchor exercise : String) (extent : Truth3) : Truth3 :=
  k3And [sameDate t a.rule.anchor anchor,
    sameDate t (a.rule.exerciseAt.getD "asOf") exercise, extent]

def sameScope (t : EventTimeline) (a b : Path) : Truth3 :=
  compareAt t a b.rule.anchor (b.rule.exerciseAt.getD "asOf") (overlap t a b)

/-- A current argument has no retrospective exercise or independent
    effect scope. It cannot certify a match to a scoped or historical effect. -/
def sameObservation (t : EventTimeline) (a : Path) : Truth3 :=
  compareAt t a "asOf" "asOf" (if a.requiresHistory || a.scope.isSome then .tUnknown else .tTrue)

def jointSupport (scope left right : Truth3) : Truth3 :=
  k3And2 scope (k3And2 left right)

theorem jointSupport_iff (scope left right : Truth3) :
    jointSupport scope left right = .tTrue ↔ scope = .tTrue ∧ left = .tTrue ∧ right = .tTrue := by
  cases scope <;> cases left <;> cases right <;> decide

def coSupported (p : Program) [p.OriginTable] (t : EventTimeline)
    (result : RefEvalResult) (a b : Path) : Truth3 :=
  jointSupport (sameScope t a b)
    (p.supportTruth result a.rule a.key) (p.supportTruth result b.rule b.key)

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
  simp only [candidates_iff,mem_paths,coSupported,jointSupport_iff,and_assoc]

end LexKernel.ConflictDiscovery
