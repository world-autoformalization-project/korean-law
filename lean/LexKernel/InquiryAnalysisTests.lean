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

private def withheld (answer disclosure : Bool) : Case :=
  let later := fun k : String => if k == "question" then some (Date.mk 2026 4 2) else none
  {hearing with
    assessment := fun k => if k == "question" then some ⟨answer,"rule","late"⟩ else none
    evidenceFrom := if disclosure then fun _ => none else later
    disclosed := if disclosure then later else fun _ => none}

/-- The base decision and the sensitivity are functions of the visible
    record. Actual assignments also require permission to edit a column. -/
private def editing (c : Case) : Except String Bool := do
  let base ← assess laws c
  let p := base.program
  let q : Ports.SlotAnalysis.Query := ⟨focus.id,["question"],some [],[],false⟩
  let reference ← p.analyze hearing 0
  let visible ← p.sensitivity c 0 q.slots
  return reference == visible && reference == (← p.analyze c 0) &&
    (p.analysisSlots c).contains "question" &&
    (SlotAnalysis.analyze base q).toOption.isNone && !trials c &&
    (SlotAnalysis.analyze base {q with slots := ["ordinary"]}).isOk && trials c "ordinary"

#guard [true,false].all fun answer => [true,false].all fun disclosure =>
  (editing (withheld answer disclosure)).toOption == some true

private def malformed : Ports.SlotAnalysis.Query := ⟨focus.id,["ordinary"],some [],["question"],false⟩
#guard malformed.choices.toOption.isNone
#guard {malformed with undecided := ["ordinary","ordinary"]}.choices.toOption.isNone

end LexKernel.InquiryAnalysisTests
