import LexKernel.Semantics.Justification

/-! Synthetic fixtures. No conclusion here is a registered legal rule. -/
namespace LexKernel.JustificationTests
open Semantics.Justification

private def hearing : Context := ⟨"coverage", "review"⟩
private def broad := Judgment.institution "included" ["case"]
private def narrow := Judgment.institution "excluded" ["case"]
private def broadPath : Argument := {id := "z", inference := "purpose", conclusion := broad}
private def narrowPath : Argument := {id := "a", inference := "literal", conclusion := narrow}
private def debate : Dispute := {
  arguments := [broadPath,narrowPath]
  attacks := [⟨"z",.conclusion narrow⟩,⟨"a",.conclusion broad⟩] }

private def outcome (d : Dispute) (k : Judgment) (ctx := hearing) :=
  (d.resolve ctx k).toOption

set_option maxRecDepth 4096
set_option maxHeartbeats 1000000

example : outcome debate broad = some .tUnknown ∧ outcome debate narrow = some .tUnknown ∧
    outcome {debate with arguments := debate.arguments.reverse} broad = some .tUnknown := by decide

private def p : Preference := ⟨hearing,"z","a","more specific scope"⟩
private def preferred := {debate with preferences := [p]}
example : outcome preferred broad = some .tTrue ∧ outcome preferred narrow = some .tFalse ∧
    outcome preferred broad ⟨"other", "review"⟩ = some .tUnknown ∧
    outcome preferred broad ⟨"coverage","initial"⟩ = some .tUnknown := by decide

example : outcome {debate with preferences := [p,⟨hearing,"a","z","later rule"⟩]} narrow =
    some .tUnknown := by decide

private def contract := Judgment.institution "contract" ["party"]
private def second : Preference := ⟨hearing,"a","b","time"⟩
private def third : Preference := ⟨hearing,"b","z","scope"⟩
private def cyclic := [p,second,third]

#guard !prefer hearing [p,second] "z" "b"
#guard prefer hearing [p,second] "z" "a"
#guard cyclic.all fun edge => !prefer hearing cyclic edge.stronger edge.weaker
#guard prefer hearing [p,second,{third with context := ⟨"coverage","initial"⟩}] "z" "a"
#guard prefer hearing [p,second,{third with context := ⟨"elsewhere","review"⟩}] "z" "a"
#guard prefer hearing [p,second,{third with ground := " "}] "z" "a"
#guard prefer hearing (⟨hearing,"z","d","independent"⟩ :: cyclic) "z" "d"

private def loop : Dispute := {
  arguments := [broadPath,narrowPath,{id := "b",inference := "basis",conclusion := contract}]
  attacks := [⟨"a",.conclusion broad⟩,⟨"b",.conclusion narrow⟩,⟨"z",.conclusion contract⟩]
  preferences := cyclic }
#guard [contract,broad,narrow].all fun k =>
  outcome loop k == some .tUnknown && outcome {loop with preferences := cyclic.reverse} k == some .tUnknown

private def routes (target : Target) : Dispute := {
  arguments := [{id := "base",inference := "formation",conclusion := contract},
    {broadPath with premises := [contract]}, narrowPath,
    {id := "alt",inference := "independent",conclusion := broad}]
  attacks := [⟨"a",target⟩] }

example : outcome (routes (.premise contract)) broad = some .tTrue ∧
    outcome (routes (.inference "purpose")) broad = some .tTrue ∧
    outcome (routes (.conclusion broad)) broad = some .tFalse := by decide

private def singleRoute (target : Target) : Dispute :=
  let d := routes target
  {d with arguments := d.arguments.take 3}

example : outcome (singleRoute (.premise contract)) broad = some .tFalse ∧
    outcome (singleRoute (.premise contract)) contract = some .tTrue ∧
    outcome (singleRoute (.inference "purpose")) broad = some .tFalse ∧
    outcome (singleRoute (.conclusion contract)) contract = some .tFalse := by decide

private def charge : Context := ⟨"offense","trial"⟩
private def initial : Context := ⟨"offense","initial"⟩
private def allegation := EvidenceRef.fact "act"
private def trial : Dispute := {
  arguments := [{id := "request", conclusion := broad, inference := "positive allegation",
                 evidenceReferences := [allegation]}]
  attacks := []
  burdens := [⟨initial,allegation,"applicant",some .primaFacie⟩,
              ⟨charge,allegation,"prosecutor",some .beyondReasonableDoubt⟩]
  evidence := [(allegation,.proved .highProbability)] }

example : (assess trial.burdens charge allegation (trial.evidence.lookup allegation)).toOption =
    some ⟨.tUnknown,some "prosecutor"⟩ ∧
    outcome trial broad charge = some .tFalse ∧ outcome trial broad initial = some .tTrue ∧
    outcome {trial with evidence := []} broad charge = some .tUnknown := by decide

#guard (trial.resolve charge broad .epistemic).toOption == some .tUnknown
#guard (trial.resolve charge broad .adjudicative).toOption == some .tFalse
#guard (singleRoute (.path "base" contract) |>.resolveAll hearing).toOption.isNone

example (_mode : Attribution) : Except String Finding := by
  fail_if_success exact assess trial.burdens charge allegation (some _mode)
  exact assess trial.burdens charge allegation none

#guard [EpistemicStatus.unproven " " .primaFacie].all fun e =>
  (assess trial.burdens charge allegation (some e)).toOption.isNone &&
  (outcome {trial with evidence := [(allegation,e)]} broad charge).isNone &&
  (outcome {trial with evidence := (.fact "unused",e) :: trial.evidence} broad charge).isNone

end LexKernel.JustificationTests
