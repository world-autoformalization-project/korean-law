import LexKernel.Semantics.Transitions

namespace LexKernel
open Semantics

/-- Small exact decision trees only. Never label a truncated search "irrelevant". -/
inductive Impact where
  | leaf (result : Truth3)
  | branch (id : String) (yes no : Impact)
  deriving DecidableEq

def Impact.critical : Impact → List String
  | .leaf _ => []
  | .branch k a b => (k :: a.critical ++ b.critical).eraseDups

def Program.slotDeclarations (p : Program) : List OpenSlot :=
  slotOccurrences (p.declarationRules.flatMap StatutoryRule.leaves)

def Program.slotSites (p : Program) : List StatutorySlot :=
  p.declarationRules.flatMap StatutoryRule.slotSites

theorem Program.slotSites_questions (p : Program) :
    p.slotSites.map StatutorySlot.question = p.slotDeclarations := by
  unfold slotSites slotDeclarations
  induction p.declarationRules with
  | nil => rfl
  | cons r rest ih =>
    simp only [List.flatMap_cons,List.map_append,StatutoryRule.slotSites_questions,ih]
    simp [slotOccurrences,List.filterMap_append]

def Program.legalSlotIds (p : Program) : List String :=
  (legalQuestions p.slotDeclarations).eraseDups

/-- Hypothetical answers are local to the analysis. Preserve both dates
    and update only the declared channel. -/
def Case.assumeSlots (c : Case) (legal : List String) (answer : String → Option Bool) : Case :=
  {c with
    slot := fun k => if legal.contains k then c.slot k else match answer k with
      | none => c.slot k
      | some true => some (.proved .beyondReasonableDoubt)
      | some false => some (.disproved .beyondReasonableDoubt)
    assessment := fun k => if !legal.contains k then c.assessment k else match answer k with
      | none => c.assessment k
      | some b => some ⟨b,"counterfactual","analysis assumption"⟩}

/-- Every completion supplies all open slots. Guard selection can therefore
    use their presence once, before searching any of the assignments. -/
private def explore (p : Program) (compiled : CoreProgram) (layer : EvalLayer)
    (c : Case) (i : Nat) (legal slots : List String) : Impact :=
  match slots with
  | [] =>
    let actual := if p.editions.any (fun r => r.obligation.any (·.accrual.isSome)) || p.rules.any (fun r => r.premiseDate.isSome || r.transition.any (fun s => (c.timeline.event s.event).isSome ||
      (c.recorded s.event).isSome)) then p.historyLayer c layer else compiled
    .leaf ((refEvalProgram actual (p.environment c) layer).ruleTruth i)
  | k :: rest =>
    let set := fun b => c.assumeSlots legal (fun key => if key == k then some b else none)
    let a := explore p compiled layer (set true) i legal rest
    let b := explore p compiled layer (set false) i legal rest
    if a == b then a else .branch k a b

def Program.openSlots (p : Program) (c : Case) : List String :=
  let c := c.atRecord
  (p.slotDeclarations.filterMap fun s =>
    let v : Truth3 := match s with
      | .proof x => ((c.slot x.id).map (fun (e : EpistemicStatus String) => e.resolvesTo3Opt (some x.standard))).getD .tUnknown
      | .legal k _ => c.legalTruth k
    if v == .tUnknown then some s.id else none).eraseDups

/-- Unanswered questions are retained by openSlots. Permission to vary
    an answer additionally depends on the recorded hearing request. -/
def Program.analysisSlots (p : Program) (c : Case) : List String :=
  (p.openSlots c).filter (Inquiry.permits p.inquiries c.atRecord)

theorem Program.mem_analysisSlots (p : Program) (c : Case) (k : String) :
    k ∈ p.analysisSlots c ↔ k ∈ p.openSlots c ∧
      ∀ g ∈ p.inquiries, k ∈ g.questions → g.selected c.atRecord = true := by
  simp only [analysisSlots,List.mem_filter,Inquiry.permits_iff]

def Program.checkAnalysisSlots (p : Program) (c : Case) (slots : List String) :
    Except String Unit := do
  let openKeys := p.openSlots c
  for k in slots do
    unless openKeys.contains k do
      if p.slotDeclarations.any (·.id == k) then throw ("slot already resolved: " ++ k)
      throw ("unknown analysis slot: " ++ k)
    unless Inquiry.permits p.inquiries c.atRecord k do
      throw ("assessment requires explicit context: " ++ k)

/-- A trial edits the submitted record. It cannot replace an observation
    whose onset or disclosure date lies outside the visible record. -/
def Program.checkTrialSlots (p : Program) (raw : Case) (slots : List String) : Except String Unit := do
  for k in slots do
    unless raw.visibleAtRecord k do throw ("slot not visible at record cutoff: " ++ k)
  p.checkAnalysisSlots raw slots

private def prepareSearch (p : Program) (c : Case) (i : Nat) (slots : List String) :=
  let c := c.atRecord
  let layer := if c.procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative
  let legal := p.legalSlotIds
  let supplied := c.assumeSlots legal (fun k => if slots.contains k then some true else none)
  let (compiled,prior) := p.historyTrace supplied layer
  let deps := slotDependencies compiled compiled.graph i ++ (prior i).slots
  (compiled,layer,supplied,legal,slots.filter deps.contains)

private def search (p : Program) (c : Case) (i : Nat) (slots : List String) : Except String Impact := do
  if i ≥ p.rules.length then throw "unknown sensitivity target"
  let (compiled,layer,supplied,legal,keys) := prepareSearch p c i slots
  if keys.length > 12 then throw s!"search limit: {keys.length} reachable open slots"
  return explore p compiled layer supplied i legal keys

/-- Explicit sensitivity requests must name distinct admissible slots,
    even when a particular column is unreachable from the target. -/
def Program.sensitivity (p : Program) (c : Case) (i : Nat) (slots : List String) :
    Except String Impact := do
  if slots.eraseDups != slots then throw "duplicate sensitivity slot"
  p.checkAnalysisSlots c slots
  search p c i slots

def Program.analyze (p : Program) (c : Case) (i : Nat) : Except String Impact :=
  search p c i (p.analysisSlots c)

/-- Sensitivity ranges over hypothetical answers to the same observable
    questions. Neither the existence nor the value of later evidence may
    affect the reported columns, reachable limit or decision tree. -/
theorem Program.analysisSlots_atRecord (p : Program) (c : Case) :
    p.analysisSlots c.atRecord = p.analysisSlots c := by
  simp [analysisSlots,openSlots]

theorem Program.analyze_atRecord (p : Program) (c : Case) (i : Nat) :
    p.analyze c.atRecord i = p.analyze c i := by
  simp only [analyze,analysisSlots_atRecord,search,prepareSearch,Case.atRecord_idem]

theorem Program.analyze_same_record (p : Program) {x y : Case}
    (h : x.atRecord = y.atRecord) (i : Nat) : p.analyze x i = p.analyze y i := by
  rw [← p.analyze_atRecord x, h, p.analyze_atRecord]

end LexKernel
