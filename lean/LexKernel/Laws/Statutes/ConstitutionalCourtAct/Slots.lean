import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.ConstitutionalCourtAct

def penal : Slot :=
  ⟨"CCA-SLOT-47-PENAL","위헌으로 결정된 대상이 형벌에 관한 법률 또는 조항인지","applicant",.highProbability⟩

def withinLimitedLoss : Slot :=
  ⟨"CCA-SLOT-47-4-SCOPE","종전 합헌결정 다음 날부터의 효력 상실이 이 유죄판결의 해당 조항 적용에 미침",
    "applicant",.highProbability⟩

end LexKernel.Laws.Statutes.ConstitutionalCourtAct
