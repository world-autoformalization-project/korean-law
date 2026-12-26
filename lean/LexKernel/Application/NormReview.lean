import LexKernel.Application.Assessment
import LexKernel.Ports.Export
import LexKernel.Semantics.CessationSet

namespace LexKernel.Application
open Lean

/-- The reviewed text owns its declarations and the paths generated from
    them. Borrowing another text does not make that model a reviewed rule. -/
private def reviewedRuleIds (laws : List StatutePackage) (e : Cessation.Edition) : List String :=
  laws.flatMap fun m => ({m with rules := m.rules.filter (e.matches m)} : StatutePackage).declaredRuleIds

/-- The producer, support and boundary event belong to one accepted full
    assessment. The entire review record must be free of stipulations,
    including judgments permitted in an ordinary dispute. -/
private def Assessment.reviewAuthority {laws : List StatutePackage} {c : Case}
    (result : Assessment laws c []) (paths : List Cessation.Path) (e : Cessation.Edition) :
    Except String ({ o : Cessation.Outcome // o.endDate.all Date.isValid = true } × StatutoryRule) := do
  unless c.stipulations.isEmpty do throw "stipulated review judgment"
  unless c.timeline.asOf.isValid && (c.timeline.event "asOf").isNone do
    throw "invalid or shadowed review cutoff"
  e.validate laws
  let ids := reviewedRuleIds laws {e with norm := none}
  if paths.any (fun p => ids.contains p.producer) then throw "self-review requires independent authority"
  let authority := result.program.authorityAtRecord result.execution.input
  let decision ← result.execution.authorityDecision
  let mut chosen := none
  let mut unresolved := false
  for path in paths do
    let some r := authority.rules.find? (·.id == path.producer)
      | throw "unavailable cessation authority"
    match authority.sharedSupport decision.val r r.primary with
    | .tTrue =>
      if chosen.isSome then throw "incompatible cessation grounds"
      chosen := some (Cessation.Outcome.mk r.id (← path.boundary.read result.input),r)
    | .tFalse => pure ()
    | .tUnknown => unresolved := true
  if unresolved then throw "undetermined cessation boundary"
  let some (o,r) := chosen | throw "no supported loss of force"
  if h : o.endDate.all Date.isValid = true then return (⟨o,h⟩,r)
  throw "invalid review boundary"

def Assessment.resolveReview {laws : List StatutePackage} {c : Case}
    (result : Assessment laws c []) (paths : List Cessation.Path) (e : Cessation.Edition) :
    Except String { o : Cessation.Outcome // o.endDate.all Date.isValid = true } :=
  Prod.fst <$> result.reviewAuthority paths e

theorem Assessment.resolveReview_unstipulated {laws c paths e o}
    (a : Assessment laws c []) (h : a.resolveReview paths e = .ok o) :
    c.stipulations = [] := by
  cases hs : c.stipulations with
  | nil => rfl
  | cons =>
    unfold resolveReview reviewAuthority at h
    rw [hs] at h
    cases h

/-- The author identifies the effect and the reviewed edition. Each record
    must independently establish a ground on the same unmodified corpus. -/
structure ReviewRecord where
  id : String
  edition : Cessation.Edition
  input : Case

private def checkFinding (laws : List StatutePackage) (paths : List Cessation.Path)
    (asOf : Date) (row : ReviewRecord) : Except String (Cessation.Finding × StatutoryRule) := do
  let recorded := row.input.timeline.asOf
  if isBlankString row.id then throw "empty review record ID"
  unless asOf.isValid && recorded.isValid do throw "invalid review cutoff"
  unless recorded.le asOf do throw "future review record"
  let (⟨o,h⟩,r) ← (← assess laws row.input).reviewAuthority paths row.edition
  return (⟨row.id,row.edition,recorded,o,h⟩,r)

/-- The erased witness ties the limit to all authority paths, the original
    text and its executable rules, the cutoff and the submitted record. -/
structure ReviewedFinding (laws : List StatutePackage) (paths : List Cessation.Path)
    (asOf : Date) where
  private mk ::
  record : ReviewRecord
  finding : Cessation.Finding
  authority : StatutoryRule
  verified : checkFinding laws paths asOf record = .ok (finding,authority)

theorem ReviewedFinding.same_record {laws paths asOf}
    (a b : ReviewedFinding laws paths asOf) (h : a.record = b.record) :
    a.finding = b.finding := by
  have checked := a.verified
  rw [h,b.verified] at checked
  exact congrArg Prod.fst (Except.ok.inj checked).symm

def reviewFinding (laws : List StatutePackage) (paths : List Cessation.Path)
    (asOf : Date) (row : ReviewRecord) : Except String (ReviewedFinding laws paths asOf) := do
  let ⟨f,h⟩ ← certifyResult (checkFinding laws paths asOf row)
  return ⟨row,f.1,f.2,h⟩

def projectReviewed {laws : List StatutePackage} {paths : List Cessation.Path}
    {asOf : Date} (fs : List (ReviewedFinding laws paths asOf)) :
    Except String (List StatutePackage) :=
  Cessation.Hypothetical.projectMany laws (fs.map (·.finding))

/-- For one verified finding covering the full text, the single-record
    projection agrees on the entire corpus, including support histories. -/
theorem projectReviewed_singleton {laws paths asOf} (f : ReviewedFinding laws paths asOf)
    (whole : f.finding.edition.norm = none)
    {out} (ok : projectReviewed [f] = .ok out) :
    Cessation.Hypothetical.project laws f.finding.edition.target (some f.finding.outcome)
      f.finding.edition.fromDate = .ok out := by
  unfold projectReviewed Cessation.Hypothetical.projectMany at ok
  simp only [List.map_singleton] at ok
  split at ok
  · rename_i accepted
    have e : Cessation.Edition.mk f.finding.edition.target f.finding.edition.fromDate none =
        f.finding.edition := by rw [← whole]
    unfold Cessation.Hypothetical.project
    simp only [e]
    cases result : f.finding.edition.validate laws with
    | error => simp [Cessation.admissible, result, Except.isOk, Except.toBool] at accepted
    | ok _ => exact ok
  · contradiction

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

/-- Report membership in the same full selection used to render the dispute.
    An adapted path uses its invoking provision's edition anchor. -/
def evaluationPaths {laws c} (selected : Selection laws c []) (e : Cessation.Edition) : Json :=
  let ids := reviewedRuleIds laws e
  let p := selected.program
  toJson (p.editions.filterMap fun r => do
    guard (ids.contains r.id)
    return Json.mkObj ([("rule",.str r.id),("sourceId",.str r.source.id),
      ("derivedFrom",toJson r.derivedFrom),("anchorKey",.str r.anchor),
      ("selected",toJson (p.rules.any (·.id == r.id)))] ++ Ports.ruleAnchorFields selected.input r))

/-- This operation consumes only the registered paths. It cannot import a
    replacement rule, a cutoff date, a truth value or a judgment from JSON. -/
def selectAfterReview (laws : List StatutePackage) (c : Case) (paths : List Cessation.Path)
    (target : Cessation.Target) (editionFrom : Option Date := none) :
    Except String (Σ revised : List StatutePackage, Selection revised c [] × Json) := do
  let e := Cessation.Edition.mk target editionFrom none
  let ⟨o,_⟩ ← (← assess laws c).resolveReview paths e
  let revised ← Cessation.Hypothetical.project laws target (some o) editionFrom
  let changed := reviewedEditions revised e
  let selected ← selectProgram revised c
  return ⟨revised,selected,Json.mkObj [("producer",.str o.producer),
    ("statuteId",.str target.statute),("sourceId",toJson target.source),
    ("boundary",toJson (o.endDate.map Date.iso)),("recordDate",.str c.timeline.asOf.iso),
    ("editions",toJson changed),("evaluationPaths",evaluationPaths selected e)]⟩

def normReview (laws : List StatutePackage) (c : Case) (paths : List Cessation.Path)
    (target : Cessation.Target) (editionFrom : Option Date := none) :
    Except String (List StatutePackage × Json) := do
  let ⟨revised,_,report⟩ ← selectAfterReview laws c paths target editionFrom
  return (revised,report)

end LexKernel.Application
