import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.Administration

def foreignCure := Slot.legal "AL-SLOT-5-CURE"
  "이 당사자의 이 행위에 대한 보완이 국외에서의 소송행위추완에 해당하는가"
def civilCureApplies := Slot.legal "AL-SLOT-8-CURE"
  "이 행위의 추후보완에 행정소송법상 특별규정이 없는 범위에서 민사소송법 제173조를 준용할 수 있는가"
def foreignRemovalApplies := Slot.legal "AL-SLOT-8-FOREIGN"
  "이 보완에 민사소송법 제173조 제1항 단서의 외국 소재 기준도 준용하는가"

def initialNullity := Slot.legal "ADMIN-SLOT-15-NULLITY"
  "처분이 처음부터 무효임"

def urgentLossFacts : Slot :=
  ⟨"AL-SLOT-18-2-URGENT-FACTS","집행 또는 절차 속행으로 예상되는 손해의 발생 경위·규모·시기에 관한 기초 사실이 있음","plaintiff",.primaFacie⟩

def urgentLoss := Slot.legal "AL-SLOT-18-2-URGENT-ASSESSMENT"
  "중대한 손해를 예방할 긴급한 필요가 인정되는가"

def unableToDecideFacts : Slot :=
  ⟨"AL-SLOT-18-2-UNABLE-FACTS","심판기관의 의결 또는 재결을 방해하는 것으로 주장된 사정이 있음","plaintiff",.primaFacie⟩

def unableToDecide := Slot.legal "AL-SLOT-18-2-UNABLE-ASSESSMENT"
  "그 사정이 법령상 의결 또는 재결을 하지 못할 사유인가"

def otherReviewCauseFacts : Slot :=
  ⟨"AL-SLOT-18-2-OTHER-FACTS","재결을 거치지 않은 이유로 주장된 사정이 있었음","plaintiff",.primaFacie⟩

def otherReviewCause := Slot.legal "AL-SLOT-18-2-OTHER-ASSESSMENT"
  "그 사정이 재결을 거치지 않을 그 밖의 정당한 사유인가"

def similarDismissalFacts : Slot :=
  ⟨"AL-SLOT-18-3-SIMILAR-FACTS","다른 사건에 관하여 행정심판 기각재결이 있었음","plaintiff",.primaFacie⟩

def similarDismissal := Slot.legal "AL-SLOT-18-3-SIMILAR-ASSESSMENT"
  "그 기각재결이 동종사건에 관한 것인가"

def linkedDecisionFacts : Slot :=
  ⟨"AL-SLOT-18-3-LINKED-FACTS","해당 재결의 대상 처분과 이 처분의 내용상 연결 근거로 든 구체적 사실이 있음","plaintiff",.primaFacie⟩

def linkedDecision := Slot.legal "AL-SLOT-18-3-LINKED-ASSESSMENT"
  "이들 처분이 내용상 서로 관련된 처분인가"

def stagedDecisionFacts : Slot :=
  ⟨"AL-SLOT-18-3-STAGED-FACTS","해당 재결의 대상 처분과 이 처분의 순서·추진 경위에 관한 주장 사실이 있음","plaintiff",.primaFacie⟩

def stagedDecision := Slot.legal "AL-SLOT-18-3-STAGED-ASSESSMENT"
  "이들 처분이 같은 목적을 위하여 단계적으로 진행되는 처분인가"

def applicableReview := Slot.legal "AL-SLOT-20-1-REVIEW"
  "심판청구기간 등 적용 요건을 검토할 때 이 청구에 제20조 제1항 단서의 기산 특례가 미치는가"

def earlyService := Slot.legal "AL-SLOT-20-1-EARLY"
  "재결서 정본 송달 전의 이 제소에도 제1항 단서의 기산 유예가 미침"

def earlyDecision := Slot.legal "AL-SLOT-20-2-EARLY"
  "재결 전의 이 제소에도 제2항의 재결일 기산에 따른 기간 보호가 미침"

def justificationFacts : Slot :=
  ⟨"AL-SLOT-20-2-CAUSE-FACTS","제소에 이르기까지 1년을 넘긴 원인으로 주장된 사정이 있었음","plaintiff",.highProbability⟩

def justification := Slot.legal "AL-SLOT-20-2-CAUSE-ASSESSMENT"
  "그 사정이 제20조제2항의 정당한 사유인가"

end LexKernel.Laws.Statutes.Administration
