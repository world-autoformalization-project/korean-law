import LexKernel.Semantics.SlotEvidence

namespace LexKernel.SlotEvidenceTests
open SlotEvidence

private def low : Slot := ⟨"initial","credential","applicant",.primaFacie⟩
private def high : Slot := ⟨"review","credential","applicant",.highProbability⟩
private def grant (s : Slot) : StatutoryRule where
  id := "authority"
  title := "authority"
  source := ⟨"test","1",⟨2020,1,1⟩,none,"fixture"⟩
  proponent := "applicant"
  pre := .slot s
  primary := .position (.power "applicant" "panel" {id := "file"})

private def act := {grant low with
  id := "exercise"
  pre := .supportedBy (grant low).id (grant low).primary
  exerciseAt := some "filing"
  primary := .institution "filed" []}

private def stage (name : String) (s : Slot) (procedure : Procedure) : Stage :=
  ⟨name,[{lawPath := "fixture",title := name,statuteId := name,rules := [grant s,act]}],s,procedure⟩

private def initial := stage "initial" low .openRecord
private def review := stage "review" high .civilPleading
private def stages := [initial,review]
private def evidenceKey := "submission"
private def day (d : Nat) : Date := ⟨2026,4,d⟩
private def date (id : String) (d : Nat) (k : String) := if k == id then some (day d) else none

private def raw (v : Option (EpistemicStatus String)) : Case where
  timeline := ⟨day 10,date "filing" 3⟩
  fact _ := none
  slot k := if k == evidenceKey then v else none

private def proof := raw (some (.proved .primaFacie))
private def results (c : Case) (ss := stages) := do
  let assessments ← SlotEvidence.compare evidenceKey c ss
  return assessments.map fun (r : Assessment evidenceKey c) =>
    (r.decision.epistemic.ruleTruth 0,r.decision.epistemic.ruleTruth 1,r.decision.closure.ruleTruth 1)

private def accepted := (Truth3.tTrue,Truth3.tTrue,Truth3.tTrue)
private def weak := (Truth3.tUnknown,Truth3.tUnknown,Truth3.tFalse)
private def missing := (Truth3.tUnknown,Truth3.tUnknown,Truth3.tUnknown)

#guard (results proof).toOption == some [accepted,weak]
#guard (results proof stages.reverse).toOption == some [weak,accepted]
#guard (results (raw (some (.proved .highProbability)))).toOption == some [accepted,accepted]
#guard (results (raw (some (.disproved .primaFacie)))).toOption ==
  some [(.tFalse,.tFalse,.tFalse),weak]
#guard (results (raw (some (.unproven "outsider" .primaFacie)))).toOption == some [weak,weak]
#guard (results (raw none)).toOption == some [missing,missing]
private def opponent := stage "other" {high with bearer := "$opponent"} .openRecord
#guard (results proof [initial,opponent]).toOption ==
  some [accepted,(.tUnknown,.tUnknown,.tTrue)]

-- A late disclosure of old evidence differs from evidence that first
-- applies after the exercise. Neither can be read before disclosure.
#guard (results {proof with disclosed := date evidenceKey 10}).toOption == some [accepted,weak]
#guard (results {proof with disclosed := date evidenceKey 11}).toOption == some [missing,missing]
#guard (results {proof with evidenceFrom := date evidenceKey 11}).toOption == some [missing,missing]
#guard (results {proof with evidenceFrom := date evidenceKey 4}).toOption ==
  some [(.tTrue,.tUnknown,.tUnknown),missing]
#guard (results {proof with evidenceFrom := date evidenceKey 3}).toOption == some [accepted,weak]
#guard !(initial.input evidenceKey proof).present evidenceKey
#guard !(initial.input evidenceKey proof).present high.id
#guard !(review.input evidenceKey proof).present low.id

-- No policy changes, missing destinations, collisions or aliases.
#guard (results proof [initial,{review with target := low}]).toOption.isNone
#guard (results proof [initial,{review with name := initial.name}]).toOption.isNone
#guard (results proof [{initial with target := {low with standard := .highProbability}}]).toOption.isNone
#guard (results proof [{review with target := {high with bearer := "other"}}]).toOption.isNone
#guard (results proof [{review with target := {high with id := "absent"}}]).toOption.isNone
#guard (results proof [stage "alias" {low with id := evidenceKey} .openRecord]).toOption.isNone
#guard (results {proof with slot := fun _ => some (.proved .primaFacie)}).toOption.isNone
#guard (results {proof with fact := fun k => if k == low.id then some (.flag true) else none}).toOption.isNone
#guard (results {proof with disclosed := date high.id 12}).toOption.isNone
#guard (results {proof with recorded := date low.id 12}).toOption.isNone
#guard (results {proof with evidenceFrom := date evidenceKey 31}).toOption.isNone
#guard (results {proof with timeline := ⟨day 10,date "asOf" 3⟩}).toOption.isNone
#guard (results {raw none with disclosed := date evidenceKey 3}).toOption.isNone
#guard (results {proof with fact := fun k => if k == evidenceKey then some (.flag false) else none}).toOption.isNone
#guard (results {proof with timeline := ⟨day 10,date high.id 8⟩}).toOption.isNone
#guard (results {proof with derivedKeys := ["unrelated"]}).toOption.isNone
#guard (results {proof with stipulations := [(act.primary,.tTrue)]}).toOption.isNone
example (_effect : Attribution) : Case := by
  fail_if_success exact raw (some _effect)
  exact raw none

-- Different destinations cannot hide a conflicting reuse of an ID in
-- an inactive edition of the other proceeding.
private def dormant := {grant {low with standard := .highProbability} with
  id := "old", source := {act.source with endDate := some (day 1)}}
private def conflict := {review with
  laws := review.laws.map fun (p : StatutePackage) => {p with rules := dormant :: p.rules}}
#guard (results proof [initial,conflict]).toOption.isNone

private def panel : RosterSpec := ⟨"panel",["juror"],[],[]⟩
private def withPanel := {review with laws := review.laws.map fun (p : StatutePackage) =>
  {p with rules := p.rules.map (fun (r : StatutoryRule) => {r with roster := some panel})}}
private def roll := {proof with rosters := [("panel",rosterOf [⟨"A","juror",.tTrue⟩] false)]}
#guard (results roll [initial,withPanel]).toOption == (results proof [initial,withPanel]).toOption
#guard (results roll [initial,withPanel]).toOption.isSome
#guard (results roll).toOption.isNone
#guard (results {proof with rosters := [("panel",rosterOf [⟨"A","outsider",.tTrue⟩] false)]}
  [initial,withPanel]).toOption.isNone

-- Even an unobserved named event belongs to the event channel.
private def noFiling := {raw none with timeline := ⟨day 10,fun _ => none⟩}
#guard (SlotEvidence.compare "filing" noFiling stages).toOption.isNone
#guard (SlotEvidence.compare "unrelated" noFiling stages).toOption.isSome

end LexKernel.SlotEvidenceTests
