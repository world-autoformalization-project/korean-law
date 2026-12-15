import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CivilCode

def materialMistakeFacts : Slot :=
  ⟨"CIVIL-SLOT-MATERIAL-MISTAKE-FACTS", "표의자가 법률행위 내용에 관해 실제와 다르게 인식한 사항이 있음", "canceller", .highProbability⟩

def materialMistake := Slot.legal "CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT"
  "그 착오가 법률행위 내용의 중요부분에 관한 것인가"

def grossNegligenceFacts : Slot :=
  ⟨"CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS", "이 착오를 낳은 표의자의 확인 경위와 행동에 관한 주장 사실이 있음", "counterparty", .highProbability⟩

def grossNegligence := Slot.legal "CIVIL-SLOT-GROSS-NEGLIGENCE-ASSESSMENT"
  "그 착오가 표의자의 중대한 과실로 인한 것인가"

def inducedByFraudFacts : Slot :=
  ⟨"CIVIL-SLOT-FRAUD-FACTS", "주장된 말이나 행동으로 표의자가 잘못 믿고 의사표시를 함", "canceller", .highProbability⟩

def inducedByFraud := Slot.legal "CIVIL-SLOT-FRAUD-ASSESSMENT"
  "그 경위가 사기에 의한 의사표시에 해당하는가"

def inducedByDuressFacts : Slot :=
  ⟨"CIVIL-SLOT-DURESS-FACTS", "주장된 말이나 행동으로 두려움을 느껴 의사표시를 함", "canceller", .highProbability⟩

def inducedByDuress := Slot.legal "CIVIL-SLOT-DURESS-ASSESSMENT"
  "그 경위가 강박에 의한 의사표시에 해당하는가"

def couldKnowFacts : Slot :=
  ⟨"CIVIL-SLOT-COULD-KNOW-FACTS", "상대방의 인식 가능성을 뒷받침한다고 주장된 당시 사정이 있었음", "canceller", .highProbability⟩

def couldKnow := Slot.legal "CIVIL-SLOT-COULD-KNOW-ASSESSMENT"
  "그 사정에서 상대방이 사기나 강박 사실을 알 수 있었다고 평가되는가"

def thirdPartyFacts : Slot :=
  ⟨"CIVIL-SLOT-THIRD-PARTY-FACTS", "보호를 구하는 자가 주장한 원행위 관련 거래 등 관여 사실이 있었음", "thirdParty", .highProbability⟩

def protectedThirdParty := Slot.legal "CIVIL-SLOT-THIRD-PARTY"
  "이 관여 사실에 비추어 취소에 대한 보호를 구하는 자가 해당 조항의 제삼자에 해당하는가"

def mistakeGoodFaith : Slot :=
  ⟨"CIVIL-SLOT-MISTAKE-GOOD-FAITH", "착오에 관한 제삼자의 선의", "thirdParty", .highProbability⟩

def inducementGoodFaith : Slot :=
  ⟨"CIVIL-SLOT-INDUCEMENT-GOOD-FAITH", "사기·강박에 관한 제삼자의 선의", "thirdParty", .highProbability⟩

def agencyBasis : Slot :=
  ⟨"CIVIL-SLOT-AGENCY-BASIS", "권한 수여 등 이번 대리의 근거로 주장한 사실이 있었음", "canceller", .highProbability⟩

def authorityScope := Slot.legal "CIVIL-SLOT-CANCELLATION-AUTHORITY"
  "이 근거에서 인정되는 대리권 범위에 해당 취소가 포함되는가"

def retainedBenefitFacts : Slot :=
  ⟨"CIVIL-SLOT-RETAINED-BENEFIT-FACTS", "그 행위로 받은 급부의 수령과 그 후의 보유·사용 등에 관해 주장한 사실이 있음", "counterparty", .highProbability⟩

def retainedBenefit := Slot.legal "CIVIL-SLOT-RETAINED-BENEFIT-ASSESSMENT"
  "이 경위에서 해당 행위로 받은 이익이 전부 또는 일부 현존한다고 볼 수 있는가"

def capacityTrickFacts : Slot :=
  ⟨"CIVIL-SLOT-CAPACITY-TRICK-FACTS", "제한능력자의 말이나 행동으로 상대방이 행위능력이 있다고 믿었음", "counterparty", .highProbability⟩

def capacityTrick := Slot.legal "CIVIL-SLOT-CAPACITY-TRICK-ASSESSMENT"
  "그 믿음을 일으킨 수단이 제17조제1항의 속임수인가"

def consentTrickFacts : Slot :=
  ⟨"CIVIL-SLOT-CONSENT-TRICK-FACTS", "미성년자나 피한정후견인의 말이나 행동으로 상대방이 법정대리인의 동의가 있다고 믿었음", "counterparty", .highProbability⟩

def consentTrick := Slot.legal "CIVIL-SLOT-CONSENT-TRICK-ASSESSMENT"
  "그 믿음을 일으킨 수단이 제17조제2항의 속임수인가"

def dispositionScopeFacts : Slot :=
  ⟨"CIVIL-SLOT-DISPOSITION-SCOPE-FACTS", "법정대리인이 허락한 내용과 미성년자가 한 처분에 관해 주장한 사실이 있음", "counterparty", .highProbability⟩

def dispositionScope := Slot.legal "CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT"
  "그 처분이 허락 범위에 속하는가"

def lossConduct := Slot.legal "CIVIL-SLOT-LOSS-CONDUCT"
  "기록된 행위가 제1004조의2 제1항 각 호 또는 제3항 각 호의 행위에 해당하는가"

end LexKernel.Laws.Statutes.CivilCode
