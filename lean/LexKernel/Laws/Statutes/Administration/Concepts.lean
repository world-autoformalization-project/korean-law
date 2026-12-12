import LexKernel.NormativeIR.Grounding

namespace LexKernel.Laws.Statutes.Administration
open Grounding

private def disposition (predicate : String) : Signature :=
  ⟨predicate,[⟨"agency",.party⟩,⟨"recipient",.party⟩,⟨"disposition",.action⟩],by decide⟩

private def litigation (predicate : String) : Signature :=
  ⟨predicate,[⟨"plaintiff",.party⟩,⟨"disposition",.action⟩,⟨"annulmentAction",.action⟩],by decide⟩

def recorded := disposition "administrative_disposition_recorded"
def operative := disposition "administrative_disposition_operative"
def voidInitially := disposition "administrative_disposition_void_initially"
def reviewRequired := litigation "annulment_review_required_by_other_act"
def reviewOptional := litigation "annulment_review_optional_under_article_18_1"
def showingRequired := litigation "annulment_review_exception_showing_required"
def withoutDecision := litigation "annulment_without_review_decision"
def withoutAppeal := litigation "annulment_without_review_request"
def filedWithoutDecision := litigation "annulment_filed_without_review_decision"
def filedWithoutAppeal := litigation "annulment_filed_without_review_request"
def appealRoute := litigation "annulment_after_review"
def knowledgePending := litigation "annulment_disposition_knowledge_pending"
def filedBeforeKnowledge := litigation "annulment_filed_before_recorded_knowledge"
def shortPending := litigation "annulment_service_pending"
def longPending := litigation "annulment_review_decision_pending"
def shortElapsed := litigation "annulment_ninety_days_elapsed"
def shortElapsedAtFiling := litigation "annulment_filed_after_ninety_days"
def longElapsed := litigation "annulment_year_elapsed"
def shortPeriod := litigation "annulment_in_ninety_days"
def longPeriod := litigation "annulment_annual_limit_satisfied"
def fixedPeriod := litigation "annulment_ninety_days_peremptory"
def timelyFiling := litigation "annulment_filed_in_time"

private def partyPeriod (name : String) : Signature :=
  ⟨name,[⟨"plaintiff",.party⟩,⟨"partyAction",.action⟩,⟨"statutoryPeriod",.scope⟩],by decide⟩

def partyPeriodSet := partyPeriod "administrative_party_action_period_set_by_law"
def partyPeriodFixed := partyPeriod "administrative_party_action_period_peremptory"

private def cure (name : String) : Signature :=
  ⟨name,[⟨"cureApplicant",.party⟩,⟨"missedAct",.action⟩],by decide⟩

def cureAbroad := cure "administrative_cure_abroad"
def cureBasis := cure "administrative_cure_basis"
def cureAdapted := cure "administrative_cure_period_condition"
def cureExclusion := cure "administrative_cure_adjustment_referral"

end LexKernel.Laws.Statutes.Administration
