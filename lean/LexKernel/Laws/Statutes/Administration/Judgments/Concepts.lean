import LexKernel.NormativeIR.Profile

namespace LexKernel.Laws.Statutes.Administration.Judgments
open Grounding

private def part (name : String) : Signature :=
  ⟨name,[⟨"disposition",.action⟩,⟨"part",.scope⟩,⟨"judicialAct",.action⟩],by decide⟩

private def person (name : String) : Signature :=
  ⟨name,[⟨"disposition",.action⟩,⟨"part",.scope⟩,⟨"judicialAct",.action⟩,⟨"thirdParty",.party⟩],by decide⟩

private def office (name : String) : Signature :=
  ⟨name,[⟨"disposition",.action⟩,⟨"part",.scope⟩,⟨"judicialAct",.action⟩,⟨"boundAgency",.party⟩],by decide⟩

private def application (name : String) : Signature :=
  ⟨name,[⟨"disposition",.action⟩,⟨"part",.scope⟩,⟨"judicialAct",.action⟩,⟨"agency",.party⟩,
    ⟨"priorApplication",.action⟩,⟨"applicant",.party⟩],by decide⟩

def cancelledPart := part "administrative_court_cancelled_part"
def effect := person "administrative_order_reaches_third_party"
def effectiveStay := part "administrative_stay_in_force"
def agencyAdaptation := part "administrative_stay_invokes_agency_binding"
def stay := part "administrative_stay_order"
def lift := part "administrative_stay_lifted"
def bound := office "administrative_binding_on_agency"
def conflict : Signature :=
  ⟨"administrative_repeat_conflict",[⟨"disposition",.action⟩,⟨"part",.scope⟩,
    ⟨"judicialAct",.action⟩,⟨"boundAgency",.party⟩,⟨"laterDisposition",.action⟩],by decide⟩
def reconsider := application "administrative_reconsideration_required"
def procedural := application "administrative_procedural_cancellation"
def dutyArises := application "administrative_reconsideration_duty"
def performed := application "administrative_reconsideration_performed"
def standing := person "administrative_third_party_retrial_ground"
def foreignRetrial := person "administrative_third_party_retrial_abroad"
def foreignWindow := person "administrative_retrial_within_sixty_days_abroad"
def timely := person "administrative_retrial_in_time"
def filedLate := person "administrative_retrial_filed_late"
def fixed := person "administrative_retrial_periods_peremptory"
def canFile := person "administrative_retrial_available"
def filed := person "administrative_retrial_filed"

def profile : Profile := ⟨"administrativeJudgment",[cancelledPart,effect,effectiveStay,agencyAdaptation,stay,lift,bound,conflict,
  reconsider,procedural,dutyArises,performed,standing,foreignRetrial,foreignWindow,timely,filedLate,fixed,canFile,filed]⟩

end LexKernel.Laws.Statutes.Administration.Judgments
