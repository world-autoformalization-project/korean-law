import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.Administration

def initialNullity : Slot :=
  ⟨"ADMIN-SLOT-15-NULLITY","처분이 처음부터 무효임", "challenger",.highProbability⟩

def applicableReview : Slot :=
  ⟨"AL-SLOT-20-1-REVIEW","청구기간 등 이 심판청구에 제20조제1항 단서를 적용할 전제가 충족됨","plaintiff",.highProbability⟩

def earlyService : Slot :=
  ⟨"AL-SLOT-20-1-EARLY","재결서 정본 송달 전의 이 제소에도 제1항 단서의 기산 유예가 미침","plaintiff",.highProbability⟩

def earlyDecision : Slot :=
  ⟨"AL-SLOT-20-2-EARLY","재결 전의 이 제소에도 제2항의 재결일 기산에 따른 기간 보호가 미침","plaintiff",.highProbability⟩

def justification : Slot :=
  ⟨"AL-SLOT-20-2-CAUSE","제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음","plaintiff",.highProbability⟩

end LexKernel.Laws.Statutes.Administration
