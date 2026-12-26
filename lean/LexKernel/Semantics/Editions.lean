import LexKernel.Semantics.Relations
import LexKernel.Semantics.Program
import LexKernel.Semantics.Norms

/-! Edition projection for a record and for historical replay. -/
namespace LexKernel

/-- A partial historical series is an evidence gap. Explicit test slices
    intentionally close their boundary. Both selections use the same policy. -/
def coverageAt (allRules rules : List StatutoryRule)
    (keys : List Judgment) (closedSlice : Bool) : List (Judgment × List String) :=
  if closedSlice then [] else keys.filterMap fun k => do
    guard (!rules.any (fun r => r.claims.contains k))
    let missing := allRules.filter fun r => !r.closedHistory && r.claims.contains k
    guard (!missing.isEmpty)
    return (k, (missing.map (·.source.id)).eraseDups)

def StatutoryRule.activeAt (r : StatutoryRule) (c : Case) : Bool :=
  r.source.isEffectiveOn (c.anchor r.anchor)

/-- The declared anchor selects the edition. Even a scheduled anchor
    cannot make that edition available before its commencement. -/
def StatutoryRule.availableAtOccurrence (r : StatutoryRule) (atCase : Case) : Bool :=
  r.source.startDate.le atCase.timeline.asOf && r.activeAt atCase

theorem StatutoryRule.explicit_anchor_preserved (r : StatutoryRule) (c : Case)
    (anchor occurrence : Date) (named : r.anchor ≠ "asOf")
    (chosen : c.timeline.event r.anchor = some anchor)
    (begun : r.source.startDate.le occurrence = true) :
    r.availableAtOccurrence (c.atExercise occurrence) = r.activeAt c := by
  simp [availableAtOccurrence, activeAt, Case.atExercise, Case.anchor, named, chosen, begun]

def Judgment.assessesAct : Judgment → Bool
  | .finding .. | .validity _ .valid | .validity _ .void => true
  | _ => false

/-- Complete the public vocabulary for the implicit two-sided reads made
    by act assessments. Undeclared alternatives remain unsupported. -/
def opposingActKeys (keys : List Judgment) (editions : List StatutoryRule) : List Judgment :=
  let questions := keys.filter Judgment.assessesAct
  (editions.flatMap StatutoryRule.claims).filter fun k =>
    k.assessesAct && questions.any (k.conflicts ·)

theorem opposingActKeys_iff (keys : List Judgment) (editions : List StatutoryRule) (k : Judgment) :
    k ∈ opposingActKeys keys editions ↔
      (∃ r ∈ editions, k ∈ r.claims) ∧ k.assessesAct = true ∧
      ∃ q, (q ∈ keys ∧ q.assessesAct = true) ∧ k.conflicts q = true := by
  simp only [opposingActKeys, List.mem_filter, List.mem_flatMap, Bool.and_eq_true, List.any_eq_true]

/-- Keep the earlier indices when selecting rules at an occurrence. -/
def selectionKeys (editions rules : List StatutoryRule)
    (external retained : List Judgment) : List Judgment :=
  let reads := rules.flatMap fun r => r.claims ++ r.rebuts.map Judgment.canonical ++
    r.leaves.filterMap (fun | .judgment k | .supportedBy _ k => some k.canonical | _ => none)
  let current := reads ++ external.filter Judgment.assessesAct
  let opponents := opposingActKeys (retained ++ current) editions
  retained ++ ((current ++ opponents).filter (!retained.contains ·)).eraseDups

theorem selectionKeys_retains (editions rules : List StatutoryRule)
    (external retained : List Judgment) (i : Nat) (h : i < retained.length) :
    (selectionKeys editions rules external retained)[i]? = retained[i]? := by
  simp only [selectionKeys, List.getElem?_append_left h]


/-- Both clocks project the same declaration set. The caller supplies the
    date test. Norm binding, question order and open history use the same
    process, including when no edition remains active. -/
private def Program.projectEditions (p : Program) (available : StatutoryRule → Bool) : Program :=
  let source := p.declarationRules
  let rules := bindNorms source (source.filter available)
  let keys := selectionKeys source rules p.externalPremises p.keys
  let uncovered := coverageAt source rules keys p.closedSlice
  {p with rules,keys,uncovered}

/-- Initial projection from an already linked corpus, with no replay rows. -/
def programAtRecord (editions : List StatutoryRule) (tables : List BiTemporalTable)
    (external : List Judgment) (inquiries : List Inquiry) (closed : Bool) (c : Case) : Program :=
  let base : Program := {
    rules := [], keys := [], tables, editions, closedSlice := closed
    externalPremises := external, inquiries }
  base.projectEditions (·.activeAt c)

/-- The record clock cannot be reused as an exercise clock. Even an
    explicitly anchored edition must have commenced by the exercise. -/
def Program.atOccurrence (p : Program) (c : Case) (date : Date) : Program × Case :=
  let atCase := c.atExercise date
  (p.projectEditions (·.availableAtOccurrence atCase),atCase)

/-- Restrict an already selected record using the occurrence policy.
    Rebind named premises and gaps together, preserving scheduled events
    in the record and all declarations for historical replay. -/
def Program.authorityAtRecord (p : Program) (c : Case) : Program :=
  if p.commencedBy c.timeline.asOf then p else (p.atOccurrence c c.timeline.asOf).1

theorem Program.authorityAtRecord_started (p : Program) (c : Case) (r : StatutoryRule)
    (h : r ∈ (p.authorityAtRecord c).rules) :
    r.source.startDate.le c.timeline.asOf = true := by
  unfold authorityAtRecord at h
  split at h
  · rename_i started
    exact List.all_eq_true.mp started r h
  · let rows := p.declarationRules.filter (·.availableAtOccurrence (c.atExercise c.timeline.asOf))
    have begun : ∀ x ∈ rows, x.source.startDate.le c.timeline.asOf = true := by
      intro x hx
      exact (Bool.and_eq_true_iff.mp (List.mem_filter.mp hx).2).1
    change r ∈ bindNorms p.declarationRules rows at h
    unfold bindNorms at h
    split at h
    · exact begun r h
    · obtain ⟨x,hx,rfl⟩ := List.mem_map.mp h
      split <;> exact begun x hx

theorem Program.atOccurrence_retains (p : Program) (c : Case) (date : Date) (i : Nat)
    (h : i < p.keys.length) : (p.atOccurrence c date).1.keys[i]? = p.keys[i]? :=
  selectionKeys_retains _ _ _ _ i h

theorem Program.atOccurrence_record (p : Program) (c : Case) (date : Date) :
    (p.atOccurrence c date).2 = c.atExercise date ∧
    (p.atOccurrence c date).1.editions = p.editions ∧
    (p.atOccurrence c date).1.closedSlice = p.closedSlice ∧
    (p.atOccurrence c date).1.tables = p.tables := ⟨rfl,rfl,rfl,rfl⟩

/-- Binding a named norm adds premises, never a producer or a new ID. -/
theorem bindNorms_ids (source selected : List StatutoryRule) :
    (bindNorms source selected).map (·.id) = selected.map (·.id) := by
  unfold bindNorms
  split
  · rfl
  · rw [List.map_map]
    apply List.map_congr_left
    intro r _
    simp only [Function.comp_apply]
    split <;> rfl

theorem programAtRecord_ids (editions : List StatutoryRule) (tables : List BiTemporalTable)
    (external : List Judgment) (inquiries : List Inquiry) (closed : Bool) (c : Case) :
    (programAtRecord editions tables external inquiries closed c).rules.map (·.id) =
      (editions.filter (·.activeAt c)).map (·.id) := by
  simp only [programAtRecord,Program.projectEditions,bindNorms_ids]
  cases editions <;> rfl

theorem Program.atOccurrence_ids (p : Program) (c : Case) (date : Date) :
    (p.atOccurrence c date).1.rules.map (·.id) =
      (p.declarationRules.filter (·.availableAtOccurrence (c.atExercise date))).map (·.id) :=
  bindNorms_ids _ _

end LexKernel
