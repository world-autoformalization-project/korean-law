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
def appealRoute := litigation "annulment_after_review"
def shortPeriod := litigation "annulment_in_ninety_days"
def longPeriod := litigation "annulment_annual_limit_satisfied"
def fixedPeriod := litigation "annulment_ninety_days_peremptory"
def timelyFiling := litigation "annulment_filed_in_time"

end LexKernel.Laws.Statutes.Administration
