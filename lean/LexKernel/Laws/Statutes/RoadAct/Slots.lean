import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.RoadAct

def additionalConditionsFacts : Slot :=
  ⟨"ROAD-SLOT-61-CONDITIONS-FACTS", "신청된 점용의 구체적 내용과 신청·처리 경과가 주장한 사실과 일치함", "applicant",.highProbability⟩

def additionalConditions := Slot.legal "ROAD-SLOT-61-CONDITIONS-ASSESSMENT"
  "별도로 판단한 요건을 제외한 이 허가의 적용 기준과 절차 요건을 모두 충족하는가"

def similarKind := Slot.legal "ROAD-SLOT-55-SIMILAR"
  "이 시설이 도로법 시행령 제55조 제1호에 열거된 시설과 유사한 것에 해당하는가"

end LexKernel.Laws.Statutes.RoadAct
