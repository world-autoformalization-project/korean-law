import LexKernel.Semantics.Case

namespace LexKernel
open Semantics

/-- Named observations in a temporal condition. Fixed dates and the cutoff
    are not caller-supplied events. -/
def TemporalEffect.eventKeys : TemporalEffect → List String
  | .dayLE a b _ => [a,b].filterMap fun | .event k => some k | _ => none
  | .nextDay keys event => keys ++ event.toList
  | .onOrBefore a b | .window a b .. => [a,b]
  | .elapsed k _ => [k]
  | .duration _ => []

/-- A name has one quantity dimension across both branches, outputs, and editions. -/
def ValueExpr.inputs : {u : Dimension} → ValueExpr u → List (String × Dimension)
  | u, .input k => [(k,u)]
  | _, .add a b | _, .least a b | _, .greatest a b | _, .ifAbsent _ a b =>
    a.inputs ++ b.inputs
  | _, .applyRate a b => a.inputs ++ b.inputs
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => a.inputs
  | _, _ => []

def ConditionExpr.inputs : ConditionExpr → List (String × Dimension)
  | .cmp _ x y => x.inputs ++ y.inputs
  | .neg a | .clause _ a => a.inputs
  | .both a b | .either a b | .guarded _ a b => a.inputs ++ b.inputs
  | _ => []

def StatutoryRule.inputs (r : StatutoryRule) :=
  r.pre.inputs ++ (r.exc.map ConditionExpr.inputs).getD [] ++
    r.outputs.flatMap (fun x => x.2.inputs)

def checkDimensions (inputs : List (String × Dimension)) : Except String Unit := do
  for (k,u) in inputs do
    unless !isBlankString k && inputs.lookup k == some u do
      throw ("conflicting quantity dimensions: " ++ k)

/-- Validate both descriptions through one canonical identity. Scopes are
    optional. The parties, act and every supplied qualifier are not. -/
def Judgment.checkIdentity (k : Judgment) : Except String Unit := do
  match k.canonical with
  | .institution name args =>
    if (name :: args).any isBlankString then throw "invalid institutional fact"
  | .validity act status =>
    if isBlankString act then throw "invalid act identity"
    if let .pendingVoid condition := status then
      if isBlankString condition then throw "invalid cure condition"
  | .finding act question _ =>
    if isBlankString act || isBlankString question.parts.2 then throw "invalid act finding"
  | .position p =>
    let (_,a,b,act) := positionParts p
    if [a,b,act.id].any isBlankString then throw "invalid legal relation"
    if act.qualifiers.any (fun (key,value) => isBlankString key || isBlankString value) then
      throw "invalid action qualifier"
    for scope in act.scopes do
      if [scope.office,scope.context].any isBlankString ||
          scope.instanceKey.any (fun (x,y) => !scope.parameter || isBlankString x || isBlankString y) then
        throw "invalid action scope"

theorem Judgment.checkIdentity_correlative (p : Position) :
    checkIdentity (.position p.correlative) = checkIdentity (.position p) := by
  simp only [checkIdentity, Judgment.canonical, correlative_identity]

/-- Only a failed proof can report a burden bearer. -/
def EpistemicStatus.checkObservation : EpistemicStatus String → Except String Unit
  | .proved _ | .disproved _ => pure ()
  | .unproven who _ =>
    if hasVisibleText who then pure () else throw "missing burden bearer"

theorem EpistemicStatus.observation_iff (e : EpistemicStatus String) :
    e.checkObservation = .ok () ↔
    (match e with
      | .proved _ | .disproved _ => True
      | .unproven who _ => hasVisibleText who = true
    ) := by
  cases e <;> simp [checkObservation, pure, Except.pure, throw, Except.error]

/-- Preserve order and multiplicity. Validation must still see conflicting
    declarations. Callers choose the editions before projecting the leaves. -/
def slotOccurrences (leaves : List ConditionExpr) : List OpenSlot :=
  leaves.filterMap fun | .slot s => some s | _ => none

def legalQuestions (slots : List OpenSlot) : List String :=
  slots.filterMap fun | .legal k _ => some k | _ => none

def checkSlotSchema (slots : List OpenSlot) : Except String Unit := do
  for s in slots do
    let valid := match s with
      | .proof p => hasVisibleText p.id && hasVisibleText p.label && hasVisibleText p.bearer
      | .legal id label => hasVisibleText id && hasVisibleText label
    unless valid && slots.all (fun other => other.id != s.id || other == s) do
      throw ("inconsistent slot declaration: " ++ s.id)

/-- One evidence key denotes one question across the selected packages.
    Different questions may use identical display text. Burdens and proof
    standards on a factual premise are local to the consuming rule. -/
def checkObservationSchema (leaves : List ConditionExpr)
    (inputs : List (String × Dimension)) : Except String Unit := do
  let slots := slotOccurrences leaves
  checkSlotSchema slots
  checkDimensions inputs
  let facts := leaves.filterMap fun | .fact k label .. => some (k,label) | _ => none
  for (k,label) in facts do
    unless hasVisibleText k && hasVisibleText label && facts.lookup k == some label do
      throw ("inconsistent fact declaration: " ++ k)
    if (inputs.lookup k).isSome then throw ("quantity used as boolean: " ++ k)
  for s in slots do
    if (facts.lookup s.id).isSome || (inputs.lookup s.id).isSome then
      throw ("slot also used as fact: " ++ s.id)

def checkNumericFacts (rules : List StatutoryRule) (c : Case) : Except String Unit := do
  for (k,u) in (rules.flatMap StatutoryRule.inputs).eraseDups do
    match c.fact k with
    | none | some .absent | some (.number _) => pure ()
    | some (.wonInterval _) => unless u == .won do throw ("expected won input: " ++ k)
    | _ => throw ("expected integer input: " ++ k)

/-- Coexistence of detailed and summary observations says nothing about
    their agreement. A ratio test also needs a nonzero denominator. -/
inductive InputDiagnostic where
  | redundant (id : String)
  | undefinedRatio (id : String)
  | ratioMismatch (id : String)
  deriving DecidableEq, Repr

def InputDiagnostic.contradiction : InputDiagnostic → Option String
  | .ratioMismatch id => some id
  | .redundant _ | .undefinedRatio _ => none

theorem InputDiagnostic.contradiction_iff (ds : List InputDiagnostic) (id : String) :
    id ∈ ds.filterMap InputDiagnostic.contradiction ↔ InputDiagnostic.ratioMismatch id ∈ ds := by
  rw [List.mem_filterMap]
  constructor
  · rintro ⟨d,h,e⟩
    cases d <;> simp [InputDiagnostic.contradiction] at e
    exact e ▸ h
  · intro h
    exact ⟨.ratioMismatch id,h,rfl⟩

end LexKernel
