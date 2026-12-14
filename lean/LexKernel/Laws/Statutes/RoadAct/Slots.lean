import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.RoadAct

def additionalConditions : Slot :=
  ⟨"ROAD-SLOT-61-CONDITIONS", "이 신규 도로점용허가의 나머지 기준·절차 요건 충족", "applicant",.highProbability⟩

def similarKind := Slot.legal "ROAD-SLOT-55-SIMILAR"
  "이 시설이 도로법 시행령 제55조 제1호에 열거된 시설과 유사한 것에 해당하는가"

end LexKernel.Laws.Statutes.RoadAct
