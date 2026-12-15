import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CriminalAct

def neglectCauseFacts : Slot :=
  ⟨"CA-SLOT-14-NEGLECT-FACTS", "피고인이 해당 성립요소인 사실을 인식하지 못한 경위에 관하여 주장된 사실이 있음",
    "prosecutor", .beyondReasonableDoubt⟩

def neglectCause := Slot.legal "CA-SLOT-14-NEGLECT-ASSESSMENT"
  "그 불인식이 정상적인 주의를 게을리함으로 인한 것인가"

def presentAttackFacts : Slot :=
  ⟨"CA-SLOT-21-1-PRESENT-FACTS", "해당 침해와 방위행위의 시간적 관계에 관해 주장된 사실이 있음", "court", .primaFacie⟩

def presentAttack := Slot.legal "CA-SLOT-21-1-PRESENT-ASSESSMENT"
  "방위행위 당시 해당 침해의 현재성이 인정되는가"

def unlawfulAttack := Slot.legal "CA-SLOT-21-1-UNLAWFUL"
  "해당 방위행위의 대상인 동일 침해의 부당성"

def reasonableDefense := Slot.legal "CA-SLOT-21-1-REASONABLE"
  "해당 침해에 대한 이 방위행위의 상당한 이유"

end LexKernel.Laws.Statutes.CriminalAct
