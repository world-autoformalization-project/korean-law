import LexKernel.Application.SlotAnalysis

namespace LexKernel.InquiryAnalysisTests
open Application

private def raw : Case where
  timeline := ⟨⟨2026,4,1⟩,fun _ => none⟩
  fact _ := none
  slot _ := none

private def focus : StatutoryRule where
  id := "focus"
  title := "focus"
  proponent := "applicant"
  source := ⟨"source","1",⟨2026,1,1⟩,none,"sample"⟩
  pre := .slot (.legal "question" "characterization")
  primary := .institution "applies" []

-- A second rule reads the request and an independent, unconditional question.
private def linked := {focus with
  id := "linked",primary := .institution "other" []
  pre := .both (.fact "hearing" "requested") (.slot (.legal "ordinary" "separate issue"))}

private def laws : List StatutePackage := [{
  lawPath := "test",statuteId := "test",title := "test"
  rules := [focus,linked],inputs := [.assessmentContext "question" "hearing"]}]

private def hearing : Case := {raw with
  fact := fun k => if k == "hearing" then some (.flag true) else none}
private def later := {hearing with
  disclosed := fun k => if k == "hearing" then some ⟨2026,4,2⟩ else none}

private def trials (c : Case) (key := "question") :=
  (SlotAnalysis.prepareTrials laws c focus.id [key]).toOption.isSome

#guard !trials raw && !trials later
#guard trials raw "ordinary" && trials hearing
#guard !trials hearing "absent"

private def compare (c : Case) : Except String Bool := do
  let p ← buildProgram laws c
  let admitted := (p.analysisSlots c).contains "question"
  let tree ← p.analyze c 0
  return (p.openSlots c).contains "question" && admitted == trials c &&
    (tree.critical.contains "question" == admitted) &&
    ((p.sensitivity c 0 ["question"]).toOption.isSome == admitted) &&
    (p.sensitivity c 0 ["ordinary","ordinary"]).toOption.isNone &&
    (p.sensitivity c 0 ["unknown"]).toOption.isNone &&
    (p.sensitivity c 2 []).toOption.isNone

#guard (compare raw).toOption == some true
#guard (compare hearing).toOption == some true
#guard (compare later).toOption == some true

end LexKernel.InquiryAnalysisTests
