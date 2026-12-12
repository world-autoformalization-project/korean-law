import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CriminalAct

def neglectCause : Slot :=
  ⟨"CA-SLOT-14-NEGLECT", "해당 피고인이 정상적 주의를 게을리하여 이 행위의 해당 성립요소인 사실을 인식하지 못함",
    "prosecutor", .beyondReasonableDoubt⟩

def presentAttack : Slot :=
  ⟨"CA-SLOT-21-1-PRESENT", "이 방위행위 당시 해당 법익 침해의 현재성", "court", .primaFacie⟩

def unlawfulAttack : Slot :=
  ⟨"CA-SLOT-21-1-UNLAWFUL", "해당 방위행위의 대상인 동일 침해의 부당성", "court", .primaFacie⟩

def reasonableDefense : Slot :=
  ⟨"CA-SLOT-21-1-REASONABLE", "해당 침해에 대한 이 방위행위의 상당한 이유", "court", .primaFacie⟩

end LexKernel.Laws.Statutes.CriminalAct
