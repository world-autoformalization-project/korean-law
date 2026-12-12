import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CriminalAct

def neglectCause : Slot :=
  ⟨"CA-SLOT-14-NEGLECT", "정상적 주의의 해태로 인하여 해당 사실을 인식하지 못함",
    "prosecutor", .beyondReasonableDoubt⟩

def presentAttack : Slot :=
  ⟨"CA-SLOT-21-1-PRESENT", "침해의 현재성", "court", .primaFacie⟩

def unlawfulAttack : Slot :=
  ⟨"CA-SLOT-21-1-UNLAWFUL", "침해의 부당성", "court", .primaFacie⟩

def reasonableDefense : Slot :=
  ⟨"CA-SLOT-21-1-REASONABLE", "방위행위의 상당한 이유", "court", .primaFacie⟩

end LexKernel.Laws.Statutes.CriminalAct
