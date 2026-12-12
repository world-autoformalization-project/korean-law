import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.HousingLease.Observations

def opposition : ConditionExpr :=
  사실 "hasOpposingPower" "심사 대상 임차인의 해당 주택에 대한 대항력 구비"

def registrationCause : ConditionExpr :=
  .fact "causePrimaFacieShown" "임차권등기명령 신청 이유 및 원인 사실 소명"
    (some .primaFacie) (some "tenant") (some .constitutive)

def registration : ConditionExpr :=
  사실 "leaseholdRegistrationCompleted" "심사 대상 주택 또는 해당 부분에 임차권등기명령에 따른 등기 완료"

def namedTenant : ConditionExpr :=
  사실 "registrationNamesTenant" "그 등기가 심사 대상 임차인과 해당 임대차에 관한 것임"

def priorRights : ConditionExpr :=
  사실 "isPriorRegisteredTenant" "등기 이전 해당 임차인의 대항력·우선변제권 기취득 여부"

def subsequentTenant : ConditionExpr :=
  사실 "subsequentToLeaseholdRegOrder" "그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인"

end LexKernel.Laws.Statutes.HousingLease.Observations
