import LexKernel.Laws.Statutes.CivilCode.CapacitySources
import LexKernel.Laws.Statutes.CivilCode.Slots

namespace LexKernel.Laws.Statutes.CivilCode

private def age : ValueExpr .scalar := .input "completedCivilAgeAtAct"
private def actDated : ConditionExpr := .temporal (.window "civilActDate" "civilActDate" 0 0)
private def ageMajority := Judgment.institution "civil_age_majority" ["declarant","civilAct"]
private def marriedMajority := Judgment.institution "civil_deemed_majority" ["declarant","civilAct"]
private def minor : ConditionExpr :=
  actDated 그리고 .cmp .ge age (.const 0) 그리고 .neg (판단 ageMajority) 그리고 .neg (판단 marriedMajority)

def RULE_CIVIL_4_1960 : 규범 where
  id := "RULE-CIVIL-4-1960"
  title := "성년기 도달의 종전 기준"
  source := CIVIL_ART_4_1960
  regime := .civilFlexible
  category := .constitutive
  anchor := "civilActDate"
  proponent := "counterparty"
  pre := actDated 그리고 .cmp .ge age (.const 20)
  primary := ageMajority
  interpretiveCommitments := [
    { phrase := "만20세", choice := "행위일에 이미 완성한 연수를 입력"
      rationale := "조회일의 연령과 구별하고 생년월일 계산은 별도 확인" }]

def RULE_CIVIL_4_2013 : 규범 where
  id := "RULE-CIVIL-4-2013"
  title := "성년 도달 기준"
  source := CIVIL_ART_4_2013
  regime := .civilFlexible
  category := .constitutive
  anchor := "civilActDate"
  proponent := "counterparty"
  pre := actDated 그리고 .cmp .ge age (.const 19)
  primary := ageMajority
  interpretiveCommitments := [
    { phrase := "19세", choice := "행위일에 이미 완성한 연수를 입력"
      rationale := "개정 시행일 당일부터 새 연령을 적용" }]

def RULE_CIVIL_826_2 : 규범 where
  id := "RULE-CIVIL-826_2"
  title := "혼인에 따른 성년의제"
  source := CIVIL_ART_826_2
  anchor := "civilActDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "counterparty"
  pre := actDated 그리고 .fact "validMarriageAsMinorByAct" "행위 당시까지 미성년자로서 유효한 혼인을 함" none (some "counterparty")
  primary := marriedMajority
  fiction := some "미성년자의 혼인에 의한 민사상 성년의제"
  interpretiveCommitments := [
    { phrase := "혼인을 한 때", choice := "혼인의 성립과 시점은 별도 확인"
      rationale := "혼인의 유효성이나 같은 날의 선후를 날짜만으로 추론하지 않음" }]

def RULE_CIVIL_6 : 규범 where
  id := "RULE-CIVIL-6"
  title := "처분 허락 범위 안의 독자 처분"
  source := CIVIL_ART_6
  anchor := "civilActDate"
  regime := .civilFlexible
  category := .competence
  proponent := "counterparty"
  pre := minor 그리고 .fact "dispositionWithinPermission" "행위 당시 법정대리인이 처분을 허락한 재산과 범위에 해당" none (some "counterparty")
  primary := .institution "independent_disposition" ["declarant","civilAct"]
  interpretiveCommitments := [
    { phrase := "범위를 정하여", choice := "해당 행위 시점에 유효한 처분 허락을 전제"
      rationale := "허락의 취소나 재산의 동일성은 외부 확인" }]

def RULE_CIVIL_5_1 : 규범 where
  id := "RULE-CIVIL-5-1"
  title := "미성년자 법률행위의 동의 요건"
  source := CIVIL_ART_5_1
  anchor := "civilActDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "declarant"
  pre := minor
  exc := some (.fact "onlyAcquiresRights" "권리만을 얻는 행위" none (some "counterparty") 또는
    .fact "onlyReleasedFromDuty" "의무만을 면하는 행위" none (some "counterparty") 또는 판단 RULE_CIVIL_6.primary)
  references := [RULE_CIVIL_6.id,RULE_CIVIL_826_2.id]
  primary := .institution "representative_consent_required" ["declarant","civilAct"]
  interpretiveCommitments := [
    { phrase := "동의를 얻어야", choice := "제6조의 허락 범위에서는 개별 동의 요구를 제외"
      rationale := "별도 영업 허락 등 다른 특칙이 없는 본인의 행위만 심사" }]

def RULE_CIVIL_17_1 : 규범 where
  id := "RULE-CIVIL-17-1"
  title := "미성년자의 행위능력에 관한 속임수"
  source := CIVIL_ART_17_1
  anchor := "civilActDate"
  regime := .civilFlexible
  proponent := "counterparty"
  pre := minor 그리고 .slot capacityTrick
  primary := .institution "capacity_trick_precludes_rescission" ["declarant","civilAct"]
  overrides := [⟨"RULE-CIVIL-5-2",.exclude,.lexSpecialis⟩]
  interpretiveCommitments := [
    { phrase := "그 행위를 취소할 수 없다", choice := "미성년을 이유로 한 취소만 제한"
      rationale := "착오 또는 사기에 의한 별도 취소 경로에 전파하지 않음" }]

def RULE_CIVIL_17_2 : 규범 where
  id := "RULE-CIVIL-17-2"
  title := "미성년자의 법정대리인 동의에 관한 속임수"
  source := CIVIL_ART_17_2
  anchor := "civilActDate"
  regime := .civilFlexible
  proponent := "counterparty"
  pre := minor 그리고 .slot consentTrick
  primary := .institution "consent_trick_precludes_rescission" ["declarant","civilAct"]
  overrides := [⟨"RULE-CIVIL-5-2",.exclude,.lexSpecialis⟩]
  interpretiveCommitments := [
    { phrase := "제1항과 같다", choice := "동의가 있다고 믿게 한 경우도 같은 취소 근거만 배제"
      rationale := "미성년자 부분만 이식하고 피한정후견인은 제외" }]

def RULE_CIVIL_5_2 : 규범 where
  id := "RULE-CIVIL-5-2"
  title := "동의를 받지 않은 미성년자 행위의 취소 가능성"
  source := CIVIL_ART_5_2
  anchor := "civilActDate"
  regime := .civilFlexible
  category := .competence
  proponent := "declarant"
  pre := 판단 RULE_CIVIL_5_1.primary 그리고
    .neg (.fact "representativeConsentAtAct" "행위 당시 유효한 법정대리인의 동의" none (some "counterparty"))
  primary := .institution "voidable_for_minor_consent" ["civilAct"]
  references := [RULE_CIVIL_5_1.id]
  interpretiveCommitments := [
    { phrase := "취소할 수 있다", choice := "행위 당시 본인이 주장할 수 있는 취소 원인만 표시"
      rationale := "실제 행사와 도달, 사후 추인 및 기간 경과는 별도 검토" },
    { phrase := "전항의 규정에 위반", choice := "동의와 동의 요건을 없애는 사정의 증명 위험을 상대방에 배정"
      rationale := "미성년을 원인으로 취소를 주장하는 본인과 다투는 상황의 모형 가정이며 미입력은 미정으로 유지" }]

def capacityRules := [RULE_CIVIL_4_1960, RULE_CIVIL_4_2013, RULE_CIVIL_826_2,
  RULE_CIVIL_6, RULE_CIVIL_5_1, RULE_CIVIL_5_2, RULE_CIVIL_17_1, RULE_CIVIL_17_2]

end LexKernel.Laws.Statutes.CivilCode
