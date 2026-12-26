import LexKernel.Application.Assessment
import LexKernel.Semantics.CessationSet

namespace LexKernel.Application
open Lean

/-- The producer, support and boundary event belong to one accepted full
    assessment. An isolated fixture cannot establish cessation authority. -/
def Assessment.resolveReview {laws : List StatutePackage} {c : Case}
    (result : Assessment laws c []) (paths : List Cessation.Path) (e : Cessation.Edition) :
    Except String { o : Cessation.Outcome // o.endDate.all Date.isValid = true } := do
  unless c.timeline.asOf.isValid && (c.timeline.event "asOf").isNone do
    throw "invalid or shadowed review cutoff"
  let allowed := laws.flatMap (·.stipulable)
  unless c.stipulations.all (fun (k,_) => allowed.contains k) do
    throw "non-stipulable judgment"
  e.validate laws
  let text := {e with norm := none}
  for m in laws do
    if m.rules.any (fun r => text.matches m r && paths.any fun p =>
        p.producer == r.id || r.mutatis.any (·.derivedRuleId == p.producer)) then
      throw "self-review requires independent authority"
  let mut chosen := none
  let mut unresolved := false
  for path in paths do
    let some r := result.program.rules.find? (·.id == path.producer)
      | throw "unavailable cessation authority"
    match result.program.sharedSupport result.decision r r.primary with
    | .tTrue =>
      if chosen.isSome then throw "incompatible cessation grounds"
      chosen := some (Cessation.Outcome.mk r.id (← path.boundary.read result.input))
    | .tFalse => pure ()
    | .tUnknown => unresolved := true
  if unresolved then throw "undetermined cessation boundary"
  let some o := chosen | throw "no supported loss of force"
  if h : o.endDate.all Date.isValid = true then return ⟨o,h⟩
  throw "invalid review boundary"

/-- The author identifies the effect and the reviewed edition. Each record
    must independently establish a ground on the same unmodified corpus. -/
structure ReviewRecord where
  id : String
  edition : Cessation.Edition
  input : Case

private def checkFinding (laws : List StatutePackage) (paths : List Cessation.Path)
    (asOf : Date) (row : ReviewRecord) : Except String Cessation.Finding := do
  let recorded := row.input.timeline.asOf
  if isBlankString row.id then throw "empty review record ID"
  unless asOf.isValid && recorded.isValid do throw "invalid review cutoff"
  unless recorded.le asOf do throw "future review record"
  unless row.input.stipulations.isEmpty do throw "stipulated review judgment"
  let ⟨o,h⟩ ← (← assess laws row.input).resolveReview paths row.edition
  return ⟨row.id,row.edition,recorded,o,h⟩

/-- The erased witness ties the limit to all authority paths, the original
    text and its executable rules, the cutoff and the submitted record. -/
structure ReviewedFinding (laws : List StatutePackage) (paths : List Cessation.Path)
    (asOf : Date) where
  private mk ::
  record : ReviewRecord
  finding : Cessation.Finding
  verified : checkFinding laws paths asOf record = .ok finding

theorem ReviewedFinding.same_record {laws paths asOf}
    (a b : ReviewedFinding laws paths asOf) (h : a.record = b.record) :
    a.finding = b.finding := by
  have checked := a.verified
  rw [h,b.verified] at checked
  exact (Except.ok.inj checked).symm

def reviewFinding (laws : List StatutePackage) (paths : List Cessation.Path)
    (asOf : Date) (row : ReviewRecord) : Except String (ReviewedFinding laws paths asOf) := do
  let ⟨f,h⟩ ← certifyResult (checkFinding laws paths asOf row)
  return ⟨row,f,h⟩

def projectReviewed {laws : List StatutePackage} {paths : List Cessation.Path}
    {asOf : Date} (fs : List (ReviewedFinding laws paths asOf)) :
    Except String (List StatutePackage) :=
  Cessation.Hypothetical.projectMany laws (fs.map (·.finding))

def normReviews (laws : List StatutePackage) (paths : List Cessation.Path) (asOf : Date)
    (records : List ReviewRecord) :
    Except String (List StatutePackage × List (ReviewedFinding laws paths asOf)) := do
  unless asOf.isValid do throw "invalid review cutoff"
  let findings ← records.mapM (reviewFinding laws paths asOf)
  return (← projectReviewed findings,findings)

def reviewedEditions (laws : List StatutePackage) (e : Cessation.Edition) : List Json :=
  laws.flatMap fun m => m.rules.filterMap fun r => do
    guard (e.matches m r)
    return Json.mkObj [("rule",.str r.id),("anchor",.str r.anchor),
      ("sourceId",.str r.source.id),("fromInclusive",.str r.source.startDate.iso),
      ("sha256",.str r.source.sha256),("untilExclusive",toJson (r.source.endDate.map Date.iso))]

/-- This operation consumes only the registered paths. It cannot import a
    replacement rule, a cutoff date, a truth value or a judgment from JSON. -/
def normReview (laws : List StatutePackage) (c : Case) (paths : List Cessation.Path)
    (target : Cessation.Target) (editionFrom : Option Date := none) :
    Except String (List StatutePackage × Json) := do
  let e := Cessation.Edition.mk target editionFrom none
  let ⟨o,_⟩ ← (← assess laws c).resolveReview paths e
  let revised ← Cessation.Hypothetical.project laws target (some o) editionFrom
  let changed := reviewedEditions revised e
  return (revised,Json.mkObj [("producer",.str o.producer),
    ("statuteId",.str target.statute),("sourceId",toJson target.source),
    ("boundary",toJson (o.endDate.map Date.iso)),("recordDate",.str c.timeline.asOf.iso),("editions",toJson changed)])

end LexKernel.Application
