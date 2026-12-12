import LexKernel.NormativeIR.Grounding

/-! The evidence basis concerns a set of charged facts.
    The separate proof judgment also identifies the defendant. -/
namespace LexKernel.Laws.Statutes.CriminalProcedureAct.Concepts
open Grounding

def evidenceBasis : Signature :=
  ⟨"evidence_basis",[⟨"chargedFacts",.scope⟩],by decide⟩

def chargedFactsEstablished : Signature :=
  ⟨"charged_facts_established",[⟨"defendant",.party⟩,⟨"chargedFacts",.scope⟩],by decide⟩

/-- A legal assessment of this case, independent of the sufficiency of proof. -/
def legallyNotCrime : Signature :=
  ⟨"cpa_325_case_not_criminal",chargedFactsEstablished.fields,chargedFactsEstablished.rolesUnique⟩

def retrialForum : Signature :=
  ⟨"retrial_original_court",[⟨"conviction",.action⟩,⟨"originalCourt",.party⟩,⟨"retrial",.action⟩],by decide⟩

def dismissalDue : Signature :=
  ⟨"retrial_dismissal_for_no_reason_due",retrialForum.fields,retrialForum.rolesUnique⟩
def repeatBar : Signature :=
  ⟨"retrial_same_ground_bar",retrialForum.fields,retrialForum.rolesUnique⟩

end LexKernel.Laws.Statutes.CriminalProcedureAct.Concepts
