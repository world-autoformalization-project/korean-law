import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.RoadAct

def additionalConditions : Slot :=
  ⟨"ROAD-SLOT-61-CONDITIONS", "이 신규 도로점용허가의 나머지 기준·절차 요건 충족", "applicant",.highProbability⟩

def similarKind : Slot :=
  ⟨"ROAD-SLOT-55-SIMILAR", "제1호에 열거된 것과 유사한 시설", "applicant",.highProbability⟩

end LexKernel.Laws.Statutes.RoadAct
