import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CriminalProcedureAct

def sameReason : Slot :=
  ⟨"CPA-SLOT-434-2-SAME","이 판결에 대해 다시 주장하려는 이유가 기각결정에서 판단한 이유와 동일함",
    "court",.highProbability⟩

def chargedFacts : Slot :=
  ⟨"CPA-SLOT-307-2-CHARGED-FACTS", "심리 대상 범죄사실 전체의 증명",
    "prosecutor", .beyondReasonableDoubt⟩

end LexKernel.Laws.Statutes.CriminalProcedureAct
