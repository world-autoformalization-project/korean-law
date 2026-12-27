import LexKernel.Semantics.Premises

/-! Public vocabulary and link integrity before any temporal selection. -/
namespace LexKernel

def StatutoryRule.claims (r : StatutoryRule) :=
  r.conclusions.map Judgment.canonical

/-- Keys owned by a declaration. Ordinary premises may also read other rows. -/
def StatutoryRule.localKeys (r : StatutoryRule) : List Judgment :=
  let events := r.obligation.toList.flatMap fun s =>
    [.position s.duty] ++ (s.performances ++ s.releases ++ s.transfers.map (·.path)).map (·.result) ++
      s.violation.toList.map Prod.snd
  r.conclusions ++ r.rebuts ++ r.requiredClauses.map Prod.fst ++
    (r.norms ++ r.normPremises ++ r.adaptedNorms).map NormRef.key ++ events

/-- A role-specific specification can bind either declaration of the
    underlying relation without changing the actor assigned to that role. -/
def StatutoryRule.declaresPosition (r : StatutoryRule) (p : Position) : Bool :=
  r.claims.contains (Judgment.position p).canonical

theorem StatutoryRule.declaresPosition_correlative (r : StatutoryRule) (p : Position) :
    r.declaresPosition p.correlative = r.declaresPosition p := by
  simp [StatutoryRule.declaresPosition,Judgment.canonical,correlative_identity]

/-- Public references may be supplied by a producer or an external premise.
    A private named support path is never a stipulable judgment. -/
def ConditionExpr.stipulationKeys (a : ConditionExpr) : List Judgment :=
  a.leaves.filterMap fun | .judgment k => some k.canonical | _ => none

def StatutoryRule.publicPremises (r : StatutoryRule) :=
  r.pre.stipulationKeys ++ (r.exc.map ConditionExpr.stipulationKeys).getD []

/-- Check all public reads against the declared vocabulary, before
    selecting a date or a test slice. This adds no support to a program. -/
def checkJudgmentLinks (rules : List StatutoryRule) (declared : List Judgment) : Except String Unit :=
  let keys := rules.flatMap StatutoryRule.claims ++ declared.map Judgment.canonical
  match rules.find? (fun r => !r.publicPremises.all keys.contains) with
  | some r => .error ("missing judgment producer: " ++ r.id)
  | none => .ok ()

theorem checkJudgmentLinks_iff (rules : List StatutoryRule) (declared : List Judgment) :
    checkJudgmentLinks rules declared = .ok () ↔
      ∀ r ∈ rules, ∀ k ∈ r.publicPremises,
        (∃ p ∈ rules, k ∈ p.claims) ∨ ∃ e ∈ declared, e.canonical = k := by
  let keys := rules.flatMap StatutoryRule.claims ++ declared.map Judgment.canonical
  refine Iff.trans (b := rules.find? (fun r => !r.publicPremises.all keys.contains) = none) ?_ ?_
  · simp only [checkJudgmentLinks, keys]
    split <;> rename_i h <;> rw [h] <;> simp
  · have mem (k : Judgment) : keys.contains k = true ↔ k ∈ keys := by simp
    simp only [List.find?_eq_none, Bool.not_eq_true', Bool.not_eq_false, List.all_eq_true, mem]
    simp only [keys, List.mem_append, List.mem_flatMap, List.mem_map]

end LexKernel
