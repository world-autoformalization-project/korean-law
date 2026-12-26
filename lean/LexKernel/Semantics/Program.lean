import LexKernel.Semantics.JudgmentLinks
import LexKernel.Semantics.Inquiries

/-! Statutory program data and provenance. A program can be studied without running it. -/
namespace LexKernel

structure Program where
  rules : List StatutoryRule
  keys : List Judgment
  tables : List BiTemporalTable
  /-- A missing version of a registered producer is a gap in this corpus. -/
  uncovered : List (Judgment × List String) := []
  /-- All source editions permitted by this request, prior to temporal selection. -/
  editions : List StatutoryRule := []
  closedSlice : Bool := false
  /-- Declared inputs without a producer in any registered edition. These
      are open questions, not missing historical versions. -/
  externalPremises : List Judgment := []
  /-- Set only in dated compilation. Legal inputs cannot stipulate a private path. -/
  accrued : List ((String × Judgment) × Truth3) := []
  /-- Questions share the procedural context declared by their package. -/
  inquiries : List Inquiry := []

/-- Questions remain addressable across editions, even when an earlier rule
    is no longer selected. Only selected proof slots supply a threshold. -/
def Program.declarationRules (p : Program) : List StatutoryRule :=
  if p.editions.isEmpty then p.rules else p.editions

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

/-- Private witnesses are ordinary judgment rows. Public stipulations cannot write them. -/
def Program.origins (p : Program) : List (String × Judgment) :=
  let queried := (p.rules.flatMap StatutoryRule.leaves).filterMap (fun
    | .supportedBy id k => some (id,k.canonical)
    | _ => none)
  let attacked := (p.rules.flatMap (·.rebuts)).map Judgment.canonical
  let contested := p.rules.flatMap fun r =>
    (r.claims.filter (attacked.contains ·)).map (r.id,·)
  (queried ++ contested).eraseDups

/-- Share the ordered witness list within a compilation or projection.
    Indexing by the program prevents reusing today's witnesses at an earlier
    exercise or in a different slice. Every instance has exactly one value. -/
class Program.OriginTable (p : Program) where
  paths : List (String × Judgment)
  exactPaths : paths = p.origins

instance Program.originTable (p : Program) : p.OriginTable := ⟨p.origins, rfl⟩

theorem Program.originTable_unique (p : Program) (t : p.OriginTable) :
    t = p.originTable := by
  cases t with
  | mk paths h => subst paths; rfl

/-- A gap concerns a declared edition absent from this selection. -/
def Program.missingEdition (p : Program) (id : String) (matchesRule : StatutoryRule → Bool) : Bool :=
  !p.closedSlice && !p.rules.any (·.id == id) &&
    p.editions.any (fun r => !r.closedHistory && r.id == id && matchesRule r)

/-- An alternative producer of the public conclusion cannot supply the named witness. -/
def Program.missingOrigin (p : Program) (id : String) (k : Judgment) : Bool :=
  p.missingEdition id (fun r => r.claims.contains k.canonical)

def Program.openPremise (p : Program) (k : Judgment) : Bool :=
  p.externalPremises.contains k || p.uncovered.any (·.1 == k)

/-- An ordinary projection may include texts selected by a scheduled
    anchor. A present authority or transfer can use only commenced texts. -/
def Program.commencedBy (p : Program) (day : Date) : Bool :=
  p.rules.all (fun r => r.source.startDate.le day)

end LexKernel
