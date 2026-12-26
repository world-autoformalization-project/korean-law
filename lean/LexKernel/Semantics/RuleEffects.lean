import LexKernel.Semantics.Transitions

/-! Rule-level amounts, shares and attribution in one evaluated layer. -/
namespace LexKernel

/-- A closed population is necessary even if every reported row has a
    fixed share. An absent roster has no rows to publish. -/
inductive ShareReading where
  | notApplicable
  | missing
  | reported (rows : List ShareRange) (openWorld : Bool)

def ShareReading.read (c : Case) (r : StatutoryRule) : ShareReading := Id.run do
  let some spec := r.roster | return .notApplicable
  if spec.weights.isEmpty then return .notApplicable
  let some roster := c.rosters.lookup spec.id | return .missing
  return .reported (spec.shares roster) roster.openWorld

def ShareReading.determined : ShareReading → Bool
  | .notApplicable => true
  | .missing => false
  | .reported rows openWorld => !openWorld && rows.all fun x =>
    x.lower.numerator * x.upper.denominator == x.upper.numerator * x.lower.denominator

def ShareReading.rows? : ShareReading → Option (List ShareRange)
  | .reported xs _ => some xs
  | _ => none

/-- Only the producing rule and its own support in this execution can
    supply a fiction, monetary outputs or a weighted roster. -/
structure RuleEffect where
  private mk ::
  rule : StatutoryRule
  support : RuleSupport
  attribution : Attribution
  amounts : List (String × AmountReading)
  shares : ShareReading

def RuleEffect.quantitiesDetermined (e : RuleEffect) : Bool :=
  e.shares.determined && e.amounts.all (·.2.determined)

def RuleEffect.fullyDetermined (e : RuleEffect) : Truth3 :=
  k3And (e.support.primarySupport ::
    (if e.quantitiesDetermined then .tTrue else .tUnknown) ::
    e.support.additional.map Prod.snd)

theorem RuleEffect.fullyDetermined_iff (e : RuleEffect) :
    e.fullyDetermined = .tTrue ↔
      e.support.primarySupport = .tTrue ∧ e.quantitiesDetermined = true ∧
      ∀ claim ∈ e.support.additional, claim.2 = .tTrue := by
  have step (a b : Truth3) : k3And2 a b = .tTrue ↔ a = .tTrue ∧ b = .tTrue := by
    cases a <;> cases b <;> decide
  have allTrue (xs : List (Judgment × Truth3)) :
      k3And (xs.map Prod.snd) = .tTrue ↔ ∀ x ∈ xs, x.2 = .tTrue := by
    induction xs with
    | nil => simp [k3And]
    | cons x xs ih => simp [k3And,step,ih]
  simp [fullyDetermined,k3And,step,allTrue]

/-- Incomplete amounts or shares cannot turn an otherwise supported
    conclusion into a rejection. -/
theorem RuleEffect.rejected_iff (e : RuleEffect) :
    e.fullyDetermined = .tFalse ↔
      e.support.primarySupport = .tFalse ∨
      ∃ claim ∈ e.support.additional, claim.2 = .tFalse := by
  have step (a b : Truth3) : k3And2 a b = .tFalse ↔ a = .tFalse ∨ b = .tFalse := by
    cases a <;> cases b <;> decide
  have anyFalse (xs : List (Judgment × Truth3)) :
      k3And (xs.map Prod.snd) = .tFalse ↔ ∃ x ∈ xs, x.2 = .tFalse := by
    induction xs with
    | nil => simp [k3And]
    | cons x xs ih => simp [k3And,step,ih]
  cases h : e.quantitiesDetermined <;> simp [fullyDetermined,h,k3And,step,anyFalse]

/-- Resolve the rule and all supporting data within one sealed layer.
    Share the origin table across its selected producers. -/
@[nospecialize] def HistoryEffects.ruleEffects (h : HistoryEffects)
    [table : h.current.program.OriginTable] : List RuleEffect :=
  let p := h.current.program
  let c := h.current.input
  p.rules.map fun r =>
    let support := @Program.ruleSupport p table h.result r
    if support.primarySupport == .tTrue then
      let amounts := r.outputs.map fun (k,v) => (k,AmountReading.read (v.eval c p.tables))
      ⟨r,support,r.attribution,amounts,.read c r⟩
    else ⟨r,support,.ordinary,[],.notApplicable⟩

/-- Report indices continue to address the very same selected producers. -/
theorem HistoryEffects.ruleEffects_order (h : HistoryEffects)
    [h.current.program.OriginTable] :
    h.ruleEffects.map (·.rule) = h.current.program.rules := by
  rw [HistoryEffects.ruleEffects,List.map_map]
  refine (List.map_congr_left (g := id) ?_).trans (List.map_id _)
  intro r _
  simp only [Function.comp_apply]
  split <;> rfl

end LexKernel
