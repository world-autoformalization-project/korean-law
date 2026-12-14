import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CivilCode

def materialMistake : Slot :=
  ⟨"CIVIL-SLOT-MATERIAL-MISTAKE", "법률행위 내용의 중요부분에 관한 착오", "canceller", .highProbability⟩

def grossNegligence : Slot :=
  ⟨"CIVIL-SLOT-GROSS-NEGLIGENCE", "표의자의 중대한 과실로 인한 착오", "counterparty", .highProbability⟩

def inducedByFraud : Slot :=
  ⟨"CIVIL-SLOT-FRAUD", "사기에 의한 의사표시", "canceller", .highProbability⟩

def inducedByDuress : Slot :=
  ⟨"CIVIL-SLOT-DURESS", "강박에 의한 의사표시", "canceller", .highProbability⟩

def couldKnow : Slot :=
  ⟨"CIVIL-SLOT-COULD-KNOW", "상대방이 사기나 강박 사실을 알 수 있었음", "canceller", .highProbability⟩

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

def retainedBenefit : Slot :=
  ⟨"CIVIL-SLOT-RETAINED-BENEFIT", "해당 법률행위로 받은 이익의 전부 또는 일부가 현존함", "counterparty", .highProbability⟩

def capacityTrick : Slot :=
  ⟨"CIVIL-SLOT-CAPACITY-TRICK", "속임수로 행위능력이 있다고 믿게 함", "counterparty", .highProbability⟩

def consentTrick : Slot :=
  ⟨"CIVIL-SLOT-CONSENT-TRICK", "속임수로 법정대리인의 동의가 있다고 믿게 함", "counterparty", .highProbability⟩

def dispositionScope : Slot :=
  ⟨"CIVIL-SLOT-DISPOSITION-SCOPE", "미성년자의 해당 처분이 법정대리인이 정한 허락 범위에 속함", "counterparty", .highProbability⟩

def lossConduct := Slot.legal "CIVIL-SLOT-LOSS-CONDUCT"
  "기록된 행위가 제1004조의2 제1항 각 호 또는 제3항 각 호의 행위에 해당하는가"

end LexKernel.Laws.Statutes.CivilCode
