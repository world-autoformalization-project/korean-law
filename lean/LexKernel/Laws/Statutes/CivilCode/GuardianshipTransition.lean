import LexKernel.Laws.Statutes.CivilCode.GuardianshipTransitionSources

namespace LexKernel.Laws.Statutes.CivilCode.GuardianshipTransition

private def commenced : Judgment := .institution "civil_10429_commenced" []
private def replacement : Judgment := .institution "civil_10429_guardianship_event" ["person"]
private def elapsed : Judgment := .institution "civil_10429_five_years_elapsed" []
private def event := "civil10429FirstEventDate"

private def alreadyDeclared : ConditionExpr :=
  사실 "interdictedAt10429Commencement" "시행 당시 종전 금치산 선고의 효력이 있었음" 또는
  사실 "quasiInterdictedAt10429Commencement" "시행 당시 종전 한정치산 선고의 효력이 있었음"

private def trigger : ConditionExpr := 판단 replacement 또는 판단 elapsed

private def separateGrounds := some
  "제2항에서 후견 개시·감독인 선임과 시행 후 5년 경과를 각각의 기준일에 검사하고 장래 실효 판단에서 결합함"

def RULE_CIVIL_ADD_10429_1 : 규범 where
  id := "RULE-CIVIL-ADD-10429-1"
  title := "법률 제10429호 시행"
  source := CIVIL_ADD_10429_1
  category := .constitutive
  regime := .civilFlexible
  proponent := "person"
  pre := .cmp (u := .scalar) .eq (.const 0) (.const 0)
  primary := commenced
  interpretiveCommitments := [
    { phrase := "2013년 7월 1일부터", choice := "시행일 당일부터 날짜별 적용 규칙에 포함함"
      rationale := "시행일은 법률에서 정한 고정일이므로 사건 입력으로 변경하지 않음" }]

def RULE_CIVIL_ADD_10429_2_2_EVENT : 규범 where
  id := "RULE-CIVIL-ADD-10429-2-2-EVENT"
  title := "시행 후 최초 후견 개시 또는 임의후견감독인 선임"
  source := CIVIL_ADD_10429_2_2
  coupledArticleJustification := separateGrounds
  category := .constitutive
  regime := .civilFlexible
  proponent := "person"
  anchor := event
  closedHistory := true
  pre := 판단 commenced 그리고
    (사실 "civil10429AdultGuardianship" "성년후견 개시" 또는
     사실 "civil10429LimitedGuardianship" "한정후견 개시" 또는
     사실 "civil10429SpecificGuardianship" "특정후견 개시" 또는
     사실 "civil10429SupervisorAppointed" "임의후견감독인 선임") 그리고
    .temporal (.window event event 0 0)
  primary := replacement
  references := [RULE_CIVIL_ADD_10429_1.id]
  interpretiveCommitments := [
    { phrase := "이 법에 따라", choice := "시행일 이후 같은 사람에게 처음 발생한 해당 사건의 종류와 일자를 확인함"
      rationale := "시행 전 사건은 이 법에 따른 사유가 될 수 없으며 개시·선임일 당일부터 반영함" }]

def RULE_CIVIL_ADD_10429_2_2_5Y : 규범 where
  id := "RULE-CIVIL-ADD-10429-2-2-5Y"
  title := "시행일부터 5년 경과"
  source := CIVIL_ADD_10429_2_2_5Y
  coupledArticleJustification := separateGrounds
  category := .constitutive
  regime := .civilFlexible
  proponent := "person"
  closedHistory := true
  pre := 판단 commenced
  primary := elapsed
  references := [RULE_CIVIL_ADD_10429_1.id]
  interpretiveCommitments := [
    { phrase := "이 법 시행일부터 5년이 경과한 때", choice := "2013년 7월 1일 0시부터 5년이 지난 2018년 7월 1일 0시를 이 경로의 시작으로 둠"
      rationale := "시행 첫날을 포함하며 행위 기한의 휴일 연장 없이 효력이 바뀌는 고정일로 처리함" }]

private def cohort := 판단 commenced 그리고 alreadyDeclared
private def grounds := [RULE_CIVIL_ADD_10429_1.id,RULE_CIVIL_ADD_10429_2_2_EVENT.id,
  RULE_CIVIL_ADD_10429_2_2_5Y.id]

def RULE_CIVIL_ADD_10429_2_1 : 규범 where
  id := "RULE-CIVIL-ADD-10429-2-1"
  title := "종전 금치산·한정치산 규정의 적용"
  source := CIVIL_ADD_10429_2_1
  category := .constitutive
  regime := .civilFlexible
  proponent := "person"
  pre := cohort 그리고 .neg trigger
  primary := .institution "civil_10429_former_rules_apply" ["person"]
  references := grounds
  interpretiveCommitments := [
    { phrase := "이미 금치산 또는 한정치산의 선고를 받은 사람", choice := "시행 당시 효력이 있는 종전 선고를 확인함"
      rationale := "선고 청구와 이미 효력을 잃은 선고를 제외함" },
    { phrase := "종전의 규정을 적용한다", choice := "제2항의 실효 사유가 없을 때에만 계속 적용을 확인함"
      rationale := "후견 개시나 선임이 미정일 때 절차 종결만으로 부존재를 인정하지 않음" }]

def RULE_CIVIL_ADD_10429_2_2 : 규범 where
  id := "RULE-CIVIL-ADD-10429-2-2"
  title := "종전 금치산·한정치산 선고의 장래 실효"
  source := CIVIL_ADD_10429_2_2
  coupledArticleJustification := separateGrounds
  category := .constitutive
  regime := .civilFlexible
  proponent := "person"
  pre := cohort 그리고 trigger
  primary := .institution "civil_10429_declaration_lapsed" ["person"]
  references := RULE_CIVIL_ADD_10429_2_1.id :: grounds
  interpretiveCommitments := [
    { phrase := "장래를 향하여", choice := "기준일에 실효 사유가 이미 발생했는지만 확인함"
      rationale := "종전 규정의 부적용만으로 선고의 실효나 과거 행위의 효력 변동을 추론하지 않음" }]

def rules := [RULE_CIVIL_ADD_10429_1, RULE_CIVIL_ADD_10429_2_1,
  RULE_CIVIL_ADD_10429_2_2_EVENT, RULE_CIVIL_ADD_10429_2_2_5Y, RULE_CIVIL_ADD_10429_2_2]

end LexKernel.Laws.Statutes.CivilCode.GuardianshipTransition
