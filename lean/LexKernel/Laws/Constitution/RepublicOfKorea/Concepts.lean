import LexKernel.NormativeIR.Office

/-! Attendance, passage and rejection attach to the same assembly and motion. -/
namespace LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
open Grounding

/-- Statutory powers name the institution, office and action parameter independently.
    A mandate for publication can cover two distinct statutory grants. -/
def presidential (act matter : String) : Office.Power :=
  ⟨⟨⟨"president"⟩,⟨"presidency"⟩⟩,{id := act},⟨matter⟩⟩

def assemblyPower (act matter : String) : Office.Power :=
  ⟨⟨⟨"assembly"⟩,⟨"plenary"⟩⟩,{id := act},⟨matter⟩⟩

def firstPublication := presidential "promulgate_passed_bill" "bill"
def laterPublication := presidential "promulgate_confirmed_law" "bill"
def speakerPublication : Office.Power :=
  ⟨⟨⟨"speaker"⟩,⟨"assemblySpeaker"⟩⟩,{id := "promulgate_law"},⟨"bill"⟩⟩
def returnForReconsideration := presidential "request_reconsideration_of_bill" "bill"
def reconsider := assemblyPower "reconsider_bill" "bill"
def appointJustice := presidential "appoint_constitutional_justice" "justiceAppointment"
def tryImpeachment : Office.Power :=
  ⟨⟨⟨"constitutionalCourt"⟩,⟨"fullBench"⟩⟩,{id := "adjudicate_impeachment"},⟨"impeachmentMotion"⟩⟩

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

def billReconsidered : Signature :=
  ⟨"bill_reconsidered",[⟨"bill",.action⟩],by decide⟩

def initialPromulgationDeadlineMissed : Signature :=
  ⟨"initial_promulgation_deadline_missed",[⟨"bill",.action⟩],by decide⟩

def lawPromulgated : Signature :=
  ⟨"law_promulgated",[⟨"bill",.action⟩],by decide⟩

def lawConfirmedOnRevote : Signature :=
  ⟨"law_confirmed_on_revote",[⟨"bill",.action⟩],by decide⟩

def lawConfirmedByInaction : Signature :=
  ⟨"law_confirmed_by_inaction",[⟨"bill",.action⟩],by decide⟩

def confirmedLawRequiresPromulgation : Signature :=
  ⟨"confirmed_law_requires_promulgation",[⟨"bill",.action⟩],by decide⟩

def promulgatedLawInForce : Signature :=
  ⟨"promulgated_law_in_force",[⟨"bill",.action⟩],by decide⟩

private def resolution (name : String) : Signature :=
  ⟨name,[⟨"assembly",.party⟩,⟨"officer",.party⟩,⟨"office",.scope⟩,⟨"impeachmentMotion",.action⟩],by decide⟩

private def impeachment (name : String) : Signature :=
  ⟨name,[⟨"officer",.party⟩,⟨"office",.scope⟩,⟨"impeachmentMotion",.action⟩],by decide⟩

def impeachmentResolution : Signature :=
  resolution "impeachment_resolution"

def impeachmentExerciseSupported : Signature :=
  resolution "impeachment_exercise_supported"

def resolutionServed : Signature :=
  impeachment "impeachment_resolution_served"

def officialAuthoritySuspended : Signature :=
  impeachment "official_authority_suspended"

def fullConstitutionalCourt : Signature :=
  ⟨"full_constitutional_court",[⟨"constitutionalCourt",.party⟩],by decide⟩

def impeachmentConcurrenceThreshold : Signature :=
  impeachment "impeachment_concurrence_threshold"

def removedFromOffice : Signature :=
  impeachment "removed_from_office"

def noCivilExemptionFromImpeachment : Signature :=
  impeachment "no_civil_exemption_from_impeachment"

def noCriminalExemptionFromImpeachment : Signature :=
  impeachment "no_criminal_exemption_from_impeachment"

def actingPresidency : Signature :=
  ⟨"acting_presidency_started",[⟨"president",.party⟩,⟨"substitute",.party⟩,⟨"actingTerm",.scope⟩],by decide⟩

def justiceSelected : Signature :=
  ⟨"justice_selection_supported",[⟨"candidate",.party⟩,⟨"justiceSeat",.scope⟩],by decide⟩

def justiceAppointed : Signature :=
  ⟨"justice_appointment_supported",[⟨"candidate",.party⟩,⟨"justiceSeat",.scope⟩,
    ⟨"justiceAppointment",.action⟩],by decide⟩

end LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
