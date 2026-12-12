import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Constitution.RepublicOfKorea

def officialViolation : Slot :=
  ⟨"KR-SLOT-65-1-VIOLATION", "직무집행에서 헌법 또는 법률을 위배함", "assembly", .highProbability⟩

def presidentialInability : Slot :=
  ⟨"KR-SLOT-71-INABILITY", "사고로 인하여 대통령이 직무를 수행할 수 없음", "substitute", .highProbability⟩

def suspensionReachesSubstitute : Slot :=
  ⟨"KR-SLOT-71-SUSPENSION", "대행자 본래 직위의 권한행사 정지가 이 대행 권한에도 미침", "assembly", .highProbability⟩

def decreeSpecificity : Slot :=
  ⟨"KR-SLOT-75-SPECIFIC", "이 대통령령안에 대한 법률의 위임 범위가 구체적이고 안건이 그 범위에 속함", "president",.highProbability⟩

end LexKernel.Laws.Constitution.RepublicOfKorea
