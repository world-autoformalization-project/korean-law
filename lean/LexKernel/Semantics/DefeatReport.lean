import LexKernel.Semantics.RefEvaluator

/-! The public defeat explanation uses the same compiled rules as the fixed
    point. An exclusion blocks one application. Only invalidation bears on
    validity. A rebuttal of a judgment is neither operation. -/

namespace LexKernel.Semantics

structure DefeatReport where
  definite : List String
  possible : List String
  validity : Truth3
  deriving DecidableEq, Repr

/-- Read the status of each potential source once, in program order. -/
private def attackers (p : CoreProgram) (result : RefEvalResult) :=
  ((p.rules.zip (List.range p.rules.length))).filterMap fun (r,j) =>
    if r.invalidates.isEmpty && r.excludes.isEmpty then none
    else some (r,result.ruleTruth j)

private def names (rows : List (CoreRule × Truth3)) (target : Nat) (status : Truth3) :=
  rows.filterMap fun (r,v) =>
    if v == status && r.targetsRule target then some r.id else none

/-- Direct specification indexed by the order in the compiled program. -/
def CoreProgram.overridersAt (p : CoreProgram) (result : RefEvalResult)
    (target : Nat) (status : Truth3) :=
  (p.rules.zip (List.range p.rules.length)).filterMap fun (r,j) =>
    if result.ruleTruth j == status && r.targetsRule target then some r.id else none

private theorem names_exact (p : CoreProgram) (result : RefEvalResult) (i : Nat) (v : Truth3) :
    names (attackers p result) i v = p.overridersAt result i v := by
  simp only [names, attackers, List.filterMap_filterMap, CoreProgram.overridersAt]
  apply congrArg (fun f => (p.rules.zip (List.range p.rules.length)).filterMap f)
  funext row
  rcases row with ⟨r,j⟩
  cases hx : r.excludes <;> cases hy : r.invalidates <;>
    simp [hx,hy,CoreRule.targetsRule]

/-- Build once per result. Keeping a function inside this structure avoids
    rebuilding its captured arrays for each queried target. -/
structure DefeatIndex (p : CoreProgram) (result : RefEvalResult) where
  private mk ::
  atRule : Fin p.rules.length → DefeatReport
  validity_exact : ∀ i, (atRule i).validity =
    if ruleInvalidated p i result.lower then .tFalse
    else if ruleInvalidated p i result.upper then .tUnknown else .tTrue
  definite_exact : ∀ i, (atRule i).definite = p.overridersAt result i .tTrue
  possible_exact : ∀ i, (atRule i).possible = p.overridersAt result i .tUnknown

def CoreProgram.defeatIndex (p : CoreProgram) (r : RefEvalResult) : DefeatIndex p r :=
  let rows := attackers p r
  let lower := p.invalidations r.lower
  let upper := p.invalidations r.upper
  let read := fun (target : Fin p.rules.length) =>
    let i := target.val
    { definite := names rows i .tTrue, possible := names rows i .tUnknown
      validity := if lower i then .tFalse else if upper i then .tUnknown else .tTrue : DefeatReport }
  ⟨read, fun _ => by simp only [read, lower, upper, invalidations_exact],
    fun i => names_exact p r i .tTrue, fun i => names_exact p r i .tUnknown⟩

/-- Absence of a target cannot establish the validity of a rule. -/
def DefeatIndex.lookup {p : CoreProgram} {result : RefEvalResult}
    (index : DefeatIndex p result) (i : Nat) : Option DefeatReport :=
  if h : i < p.rules.length then some (index.atRule ⟨i,h⟩) else none

theorem DefeatIndex.lookup_missing {p : CoreProgram} {result : RefEvalResult}
    (index : DefeatIndex p result) {i : Nat} (h : p.rules.length ≤ i) :
    index.lookup i = none := by simp [lookup, Nat.not_lt.mpr h]

end LexKernel.Semantics
