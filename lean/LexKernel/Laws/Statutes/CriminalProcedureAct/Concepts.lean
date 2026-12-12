import LexKernel.NormativeIR.Grounding

/-! The evidence basis concerns a set of charged facts.
    The separate proof judgment also identifies the defendant. -/
namespace LexKernel.Laws.Statutes.CriminalProcedureAct.Concepts
open Grounding

def evidenceBasis : Signature :=
  ⟨"evidence_basis",[⟨"chargedFacts",.scope⟩],by decide⟩

def chargedFactsEstablished : Signature :=
  ⟨"charged_facts_established",[⟨"defendant",.party⟩,⟨"chargedFacts",.scope⟩],by decide⟩

end LexKernel.Laws.Statutes.CriminalProcedureAct.Concepts
