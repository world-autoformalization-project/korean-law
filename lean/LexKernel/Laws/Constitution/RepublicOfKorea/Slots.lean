import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Constitution.RepublicOfKorea

def officialViolation := Slot.legal "KR-SLOT-65-1-VIOLATION"
  "이 소추 대상자가 직무집행에서 헌법 또는 법률을 위배했는가"

def presidentialInabilityFacts : Slot :=
  ⟨"KR-SLOT-71-INABILITY-FACTS", "대통령의 직무 수행을 방해한 것으로 주장된 사정이 발생함", "substitute", .highProbability⟩

def presidentialInability := Slot.legal "KR-SLOT-71-INABILITY-ASSESSMENT"
  "그 사정으로 제71조의 사고로 인한 직무 수행 불능이 인정되는가"

def suspensionReachesSubstitute := Slot.legal "KR-SLOT-71-SUSPENSION"
  "대행자 본래 직위의 권한행사 정지가 이 대행 권한에도 미치는가"

def decreeSpecificity := Slot.legal "KR-SLOT-75-SPECIFIC"
  "법률의 위임 범위가 구체적이고 이 대통령령안이 그 범위에 속하는가"

end LexKernel.Laws.Constitution.RepublicOfKorea
