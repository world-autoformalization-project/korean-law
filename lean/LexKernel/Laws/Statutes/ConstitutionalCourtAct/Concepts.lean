import LexKernel.NormativeIR.Grounding

namespace LexKernel.Laws.Statutes.ConstitutionalCourtAct.Concepts
open Grounding

private def onNorm (name : String) : Signature :=
  ⟨name,[⟨"decision",.action⟩,⟨"reviewedNorm",.scope⟩],by decide⟩

def binds : Signature :=
  ⟨"invalidity_binds_body",[⟨"decision",.action⟩,⟨"reviewedNorm",.scope⟩,⟨"body",.party⟩],by decide⟩
def prospective := onNorm "invalid_from_decision"
def retroactive := onNorm "penal_invalid_ab_initio"
def limited := onNorm "penal_invalid_after_prior_decision"
private def onConviction (name : String) : Signature :=
  ⟨name,[⟨"decision",.action⟩,⟨"reviewedNorm",.scope⟩,⟨"conviction",.action⟩],by decide⟩
def temporalOverlap := onConviction "penal_loss_overlap_possible"
def retrialAvailable := onConviction "statutory_retrial_available"
def retrialInvoked : Signature :=
  ⟨"constitutional_retrial_requested",[⟨"decision",.action⟩,⟨"reviewedNorm",.scope⟩,
    ⟨"conviction",.action⟩,⟨"retrial",.action⟩],by decide⟩
def adaptedProcedure : Signature :=
  ⟨"criminal_retrial_procedure_applies",[⟨"conviction",.action⟩,⟨"retrial",.action⟩],by decide⟩
def refersDismissal : Signature :=
  ⟨"constitutional_retrial_refers_dismissal",retrialInvoked.fields,retrialInvoked.rolesUnique⟩
def refersRepeat : Signature :=
  ⟨"constitutional_retrial_refers_repeat_bar",retrialInvoked.fields,retrialInvoked.rolesUnique⟩

end LexKernel.Laws.Statutes.ConstitutionalCourtAct.Concepts
