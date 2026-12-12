import LexKernel.NormativeIR.Grounding

/-! Attendance, passage and rejection attach to the same assembly and motion. -/
namespace LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
open Grounding

private def vote (predicate : String) : Signature :=
  ⟨predicate,[⟨"assembly",.party⟩,⟨"motion",.action⟩],by decide⟩

def ordinaryQuorum : Signature := vote "assembly_ordinary_quorum"

def motionPassed : Signature := vote "assembly_motion_passed"

def motionRejectedOnTie : Signature := vote "assembly_motion_rejected_on_tie"

def passedBillReceived : Signature :=
  ⟨"passed_bill_received",[⟨"bill",.action⟩,⟨"government",.party⟩],by decide⟩

def partialOrAmendedReturn : Signature :=
  ⟨"partial_or_amended_return",[⟨"bill",.action⟩],by decide⟩

def reconsiderationRequested : Signature :=
  ⟨"reconsideration_requested",[⟨"bill",.action⟩],by decide⟩

def lawConfirmedOnRevote : Signature :=
  ⟨"law_confirmed_on_revote",[⟨"bill",.action⟩],by decide⟩

def lawConfirmedByInaction : Signature :=
  ⟨"law_confirmed_by_inaction",[⟨"bill",.action⟩],by decide⟩

def confirmedLawRequiresPromulgation : Signature :=
  ⟨"confirmed_law_requires_promulgation",[⟨"bill",.action⟩],by decide⟩

def promulgatedLawInForce : Signature :=
  ⟨"promulgated_law_in_force",[⟨"bill",.action⟩],by decide⟩

def impeachmentResolution : Signature :=
  ⟨"impeachment_resolution",[⟨"assembly",.party⟩,⟨"officer",.party⟩],by decide⟩

def impeachmentExerciseSupported : Signature :=
  ⟨"impeachment_exercise_supported",[⟨"assembly",.party⟩,⟨"officer",.party⟩],by decide⟩

def officialAuthoritySuspended : Signature :=
  ⟨"official_authority_suspended",[⟨"officer",.party⟩],by decide⟩

def fullConstitutionalCourt : Signature :=
  ⟨"full_constitutional_court",[⟨"constitutionalCourt",.party⟩],by decide⟩

def impeachmentConcurrenceThreshold : Signature :=
  ⟨"impeachment_concurrence_threshold",[⟨"officer",.party⟩],by decide⟩

def removedFromOffice : Signature :=
  ⟨"removed_from_office",[⟨"officer",.party⟩],by decide⟩

def noCivilExemptionFromImpeachment : Signature :=
  ⟨"no_civil_exemption_from_impeachment",[⟨"officer",.party⟩],by decide⟩

def noCriminalExemptionFromImpeachment : Signature :=
  ⟨"no_criminal_exemption_from_impeachment",[⟨"officer",.party⟩],by decide⟩

end LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
