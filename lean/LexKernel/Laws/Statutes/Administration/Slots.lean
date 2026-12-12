import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.Administration

def foreignCure : Slot :=
  ⟨"AL-SLOT-5-CURE","이 당사자의 이 행위에 대한 보완이 국외에서의 소송행위추완에 해당함","cureApplicant",.highProbability⟩
def civilCureApplies : Slot :=
  ⟨"AL-SLOT-8-CURE","이 불변기간의 추후보완에 특별한 규정이 없는 범위에서 민사소송법 제173조를 준용할 수 있음","cureApplicant",.highProbability⟩
def foreignRemovalApplies : Slot :=
  ⟨"AL-SLOT-8-FOREIGN","이 보완에 사유 소멸 당시 외국 소재에 관한 민사소송법 단서도 준용됨","cureApplicant",.highProbability⟩

def initialNullity : Slot :=
  ⟨"ADMIN-SLOT-15-NULLITY","처분이 처음부터 무효임", "challenger",.highProbability⟩

def urgentLoss : Slot :=
  ⟨"AL-SLOT-18-2-URGENT","집행 또는 절차 속행에 따른 중대한 손해를 예방할 긴급한 필요가 있음","plaintiff",.primaFacie⟩

def unableToDecide : Slot :=
  ⟨"AL-SLOT-18-2-UNABLE","법령상 심판기관이 의결 또는 재결을 하지 못할 사유가 있음","plaintiff",.primaFacie⟩

def otherReviewCause : Slot :=
  ⟨"AL-SLOT-18-2-OTHER","재결을 거치지 않을 그 밖의 정당한 사유가 있음","plaintiff",.primaFacie⟩

def similarDismissal : Slot :=
  ⟨"AL-SLOT-18-3-SIMILAR","해당 재결이 동종사건에 관한 행정심판의 기각재결임","plaintiff",.primaFacie⟩

def linkedDecision : Slot :=
  ⟨"AL-SLOT-18-3-LINKED","내용상 관련된 처분 중 하나가 이 재결을 거침","plaintiff",.primaFacie⟩

def stagedDecision : Slot :=
  ⟨"AL-SLOT-18-3-STAGED","같은 목적을 위한 단계적 처분 중 하나가 이 재결을 거침","plaintiff",.primaFacie⟩

def applicableReview : Slot :=
  ⟨"AL-SLOT-20-1-REVIEW","청구기간 등 이 심판청구에 제20조제1항 단서를 적용할 전제가 충족됨","plaintiff",.highProbability⟩

def earlyService : Slot :=
  ⟨"AL-SLOT-20-1-EARLY","재결서 정본 송달 전의 이 제소에도 제1항 단서의 기산 유예가 미침","plaintiff",.highProbability⟩

def earlyDecision : Slot :=
  ⟨"AL-SLOT-20-2-EARLY","재결 전의 이 제소에도 제2항의 재결일 기산에 따른 기간 보호가 미침","plaintiff",.highProbability⟩

def justification : Slot :=
  ⟨"AL-SLOT-20-2-CAUSE","제20조제2항의 1년 경과에도 취소소송을 제기할 정당한 사유가 있음","plaintiff",.highProbability⟩

end LexKernel.Laws.Statutes.Administration
