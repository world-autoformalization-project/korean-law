import LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
import LexKernel.Laws.Constitution.RepublicOfKorea.Sources
import LexKernel.Laws.Constitution.RepublicOfKorea.Slots

namespace LexKernel.Laws.Constitution.RepublicOfKorea

private def president := 사실 "impeachingPresident" "대통령에 대한 탄핵소추"
private def otherOfficer := .neg president 그리고
  사실 "otherImpeachableOfficer" "제65조 제1항의 대통령 외 공무원에 해당함"
private def officer := president 또는 otherOfficer
private def power : Judgment := .position (.power "assembly" "officer" {id := "vote_impeachment"})
private def vote := "impeachmentVoteDate"
private def decision := "impeachmentDecisionDate"
private def reached (k : String) : ConditionExpr := .temporal (.window k k 0 0)
private def inScope : ConditionExpr := .temporal (.dayLE (.fixed KR_ART_65_2.startDate) (.event vote) 0)
private def granted := 사실 "impeachmentGranted" "해당 공직자에 대하여 탄핵 인용결정이 선고됨"
private def ordered : ConditionExpr := .temporal (.onOrBefore vote decision)

def RULE_KR_65_1 : 규범 where
  id := "RULE-KR-65-1"
  title := "국회의 탄핵소추 의결 권능"
  source := KR_ART_65_1
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "assembly"
  pre := officer 그리고 .slot officialViolation
  primary := power
  interpretiveCommitments := [
    {phrase := "그 직무집행에 있어서 헌법이나 법률을 위배한 때"
     choice := "직무 관련 위배 여부를 국회 부담의 고도 개연성 슬롯으로 둠"
     rationale := "이 조문에 증명도 규정이 없어 실체적 소추 근거를 시험하는 모형의 전제로 한정함"}]

private def roll : RosterSpec where
  id := "impeachmentMembers"
  classes := ["signedYes","signedOther","unsignedYes","unsignedOther"]

private def tally (ks : List String) : ValueExpr .scalar := .count roll.id ks
private def signers := tally ["signedYes","signedOther"]
private def others := tally ["unsignedYes","unsignedOther"]
private def yes := tally ["signedYes","unsignedYes"]
private def nonYes := tally ["signedOther","unsignedOther"]
private def adopted : Judgment := Concepts.impeachmentResolution.template
private def splitVote := some "제2항의 형식상 소추 의결과 제1항의 실체적 근거까지 확인한 권능 행사를 구분"

def RULE_KR_65_2 : 규범 where
  id := "RULE-KR-65-2"
  title := "탄핵소추안의 발의와 의결 정족수 충족"
  source := KR_ART_65_2
  coupledArticleJustification := splitVote
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  roster := some roll
  pre := (inScope 그리고 reached vote) 그리고 .cmp .gt (tally roll.classes) (.const 0) 그리고
    ((otherOfficer 그리고 .cmp .ge (.scale signers 2) others 그리고 .cmp .gt yes nonYes) 또는
     (president 그리고 .cmp .gt signers others 그리고 .cmp .ge yes (.scale nonYes 2)))
  primary := adopted
  references := [RULE_KR_65_1.id]
  interpretiveCommitments := [
    {phrase := "국회재적의원", choice := "발의와 의결의 재적 명단이 같은 한 건을 대상으로 발의자 여부와 찬성 여부를 교차 분류함"
     rationale := "발의와 찬성을 다른 사실로 세며 결석·기권도 재적 분모에 포함함"},
    {phrase := "탄핵소추", choice := "표결일과 정족수로 형식상 의결을 확인하고 실체적 위배 판단은 분리함"
     rationale := "위배 여부가 다투어져도 소추 의결과 후속 심판을 독립적으로 조회하기 위함"}]

def RULE_KR_65_2_EXERCISE : 규범 where
  id := "RULE-KR-65-2-EXERCISE"
  title := "실체적 소추 근거와 특별정족수가 확인된 의결"
  source := KR_ART_65_2
  coupledArticleJustification := splitVote
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  pre := .supportedBy RULE_KR_65_1.id power 그리고 판단 adopted
  primary := Concepts.impeachmentExerciseSupported.template
  references := [RULE_KR_65_1.id,RULE_KR_65_2.id]

def RULE_KR_65_3 : 규범 where
  id := "RULE-KR-65-3"
  title := "탄핵소추 의결 후 심판 전 권한행사의 정지"
  source := KR_ART_65_3
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  pre := 판단 adopted 그리고
    .guarded [decision] (ordered 그리고 .neg (reached decision))
      (사실 "impeachmentStillPending" "기준일 현재 탄핵심판이 끝나지 않음")
  primary := .position (.disability "officer" "state" {id := "exercise_official_authority"})
  additional := [Concepts.officialAuthoritySuspended.template]
  references := [RULE_KR_65_2.id]
  interpretiveCommitments := [
    {phrase := "탄핵심판이 있을 때까지", choice := "소추 의결일부터 심판일 전날까지 정지로 표시하고 심판일 미입력 시 계속 중인지 확인함"
     rationale := "심판 결과와 정지의 종기를 구별하고 일자만으로 당일 선후를 추정하지 않음"}]

/-- Identity is act-specific. Check the act date even if the inquiry is later. -/
def presidentialExerciseAt (event actLabel sameActor otherAuthority : String) : ConditionExpr :=
  let same := 사실 sameActor (actLabel ++ " 행위자가 이 탄핵소추 대상자와 동일함")
  let other := 사실 otherAuthority ("소추 대상자와 다른 행위자에게 당시 " ++ actLabel ++ " 권한이 확인됨")
  let beforeVote := ConditionExpr.temporal (.dayLE (.event event) (.event vote) 1)
  let released := .neg (판단 Concepts.officialAuthoritySuspended.template) 그리고
    ordered 그리고 .temporal (.dayLE (.event decision) (.event event) 1) 그리고 .neg granted
  -- Without actor evidence, retain the office-level assumption for an unaffected act.
  let assumedOffice := ConditionExpr.cmp (u := .scalar) .eq (.const 0) (.const 0)
  let presidentAct := ConditionExpr.guarded [sameActor,otherAuthority] (same 그리고 president) assumedOffice
  let unaffected := beforeVote 또는 (inScope 그리고 .neg (판단 adopted))
  .guarded [vote,decision,"impeachingPresident","otherImpeachableOfficer","impeachmentStillPending",
      "impeachmentGranted",sameActor,otherAuthority]
    ((unaffected 그리고 presidentAct) 또는
      (.neg same 그리고 other) 또는 (same 그리고 president 그리고 released))
    assumedOffice

private def jurisdiction : Judgment :=
  .position (.power "constitutionalCourt" "officer" {id := "adjudicate_impeachment"})

def RULE_KR_111_1_2 : 규범 where
  id := "RULE-KR-111-1-2"
  title := "소추된 사건의 헌법재판소 탄핵심판 관할"
  source := KR_ART_111_1
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "constitutionalCourt"
  pre := 판단 adopted
  primary := jurisdiction
  references := [RULE_KR_65_2.id]
  interpretiveCommitments := [
    {phrase := "탄핵의 심판", choice := "제2호에 한하여 해당 소추 의결로 특정한 사건의 관할을 판단함"
     rationale := "소추 의결 사건의 사물관할만 표시하며 실제 접수·계속 여부나 종국결정 후 재심판 권한을 도출하지 않음"}]

private def court : RosterSpec where
  id := "constitutionalJustices"
  classes := ["concur","other","notParticipating"]

private def size : ValueExpr .scalar := .count court.id court.classes
private def credentials := 사실 "justicesQualifiedAndAppointed" "명단 전원이 법관 자격을 갖추고 대통령이 임명한 재판관"
private def full := Concepts.fullConstitutionalCourt.template

private def composition := some "개별 재판관의 임명 권능과 재판소 정원 충족의 판단 단위가 다름"

def RULE_KR_111_2_APPOINT : 규범 where
  id := "RULE-KR-111-2-APPOINT"
  title := "헌법재판소 재판관에 대한 대통령의 임명 권능"
  source := KR_ART_111_2
  coupledArticleJustification := composition
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "president"
  pre := 사실 "justiceCandidateQualified" "후보자에게 법관 자격이 있음" 그리고
    사실 "justiceSeatAvailable" "해당 재판관 자리에 임명이 가능함" 그리고
    사실 "justiceSelectionSatisfied" "해당 후보자와 자리에 필요한 선출·지명 절차의 충족 여부가 별도로 확인됨"
  primary := .position (.power "president" "candidate" {id := "appoint_constitutional_justice"})
  interpretiveCommitments := [
    {phrase := "재판관은 대통령이 임명한다", choice := "임명 가능한 자리와 해당 후보자의 자격·선정 절차를 별도로 확인함"
     rationale := "대통령직의 권능으로 한정하며 특정인의 권한행사 가능성은 별도로 확인함"}]

def RULE_KR_111_2 : 규범 where
  id := "RULE-KR-111-2"
  title := "법관 자격과 대통령 임명을 갖춘 재판관 9인의 구성"
  source := KR_ART_111_2
  coupledArticleJustification := composition
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "constitutionalCourt"
  roster := some court
  pre := credentials 그리고 .cmp .eq size (.const 9)
  primary := full
  interpretiveCommitments := [
    {phrase := "9인의 재판관", choice := "제2항의 정원 충족과 명단의 자격·임명 사실만 확인함"
     rationale := "개별 선출·지명 절차와 결원 시 심판 가능 여부를 별도 문제로 둠"}]

def RULE_KR_111_4 : 규범 where
  id := "RULE-KR-111-4"
  title := "국회 동의를 받은 재판관의 헌법재판소장 임명 권능"
  source := KR_ART_111_4
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "president"
  pre := .guarded ["assemblyMotionIsBill"]
      (.neg (사실 "assemblyMotionIsBill" "제49조 일반 의결 안건이 이 법률안임"))
      (.cmp (u := .scalar) .eq (.const 0) (.const 0)) 그리고
    사실 "courtPresidentConsentMotion" "일반 표결의 안건이 해당 후보자의 임명동의안임" 그리고
    사실 "courtPresidentIsJustice" "소장 임명동의 대상자가 이미 헌법재판소 재판관임" 그리고
    판단 Concepts.motionPassed.template 그리고
    .temporal (.dayLE (.fixed KR_ART_111_4.startDate) (.event "courtPresidentConsentDate") 0) 그리고
    reached "courtPresidentConsentDate"
  primary := .position (.power "president" "candidate" {id := "appoint_constitutional_court_president"})
  references := ["RULE-KR-49-PASS"]
  interpretiveCommitments := [
    {phrase := "국회의 동의", choice := "동의안에 일반 의결 요건이 적용되고 이 헌법 시행 이후 동의일이 도래한 경우를 연결함"
     rationale := "재판관 자격과 국회 동의가 있어도 대통령의 실제 임명은 별도로 확인해야 함"}]

private def threshold := Concepts.impeachmentConcurrenceThreshold.template

def RULE_KR_113_1 : 규범 where
  id := "RULE-KR-113-1"
  title := "탄핵결정에 필요한 재판관 6인 이상의 찬성"
  source := KR_ART_113_1
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "constitutionalCourt"
  roster := some court
  pre := credentials 그리고 .cmp .ge (.const 9) size 그리고 .cmp .ge (.count court.id ["concur"]) (.const 6)
  primary := threshold
  references := [RULE_KR_111_2.id]
  interpretiveCommitments := [
    {phrase := "탄핵의 결정", choice := "입력 명단의 탄핵 인용 찬성 수만 확인하고 관할과 실제 결정은 파면 단계에서 확인함"
     rationale := "정원 초과 명단을 배제하고 결원 시에도 6인 기준은 유지하며 찬성 수만으로 결정의 선고를 추론하지 않음"}]

def RULE_KR_65_4 : 규범 where
  id := "RULE-KR-65-4"
  title := "탄핵결정에 따른 파면과 민사·형사책임 불면제"
  source := KR_ART_65_4
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "constitutionalCourt"
  pre := (.supportedBy RULE_KR_111_1_2.id jurisdiction 그리고 판단 threshold) 그리고
    ordered 그리고 reached decision 그리고 granted
  primary := Concepts.removedFromOffice.template
  additional := [Concepts.noCivilExemptionFromImpeachment.template,
    Concepts.noCriminalExemptionFromImpeachment.template]
  references := [RULE_KR_111_1_2.id,RULE_KR_113_1.id]
  interpretiveCommitments := [
    {phrase := "면제되지는 아니한다", choice := "탄핵결정 자체를 원인으로 한 책임 면제를 부정함"
     rationale := "민사·형사책임의 실제 성립은 각 요건에 따라 따로 심사함"}]

def impeachmentRules := [RULE_KR_65_1,RULE_KR_65_2,RULE_KR_65_2_EXERCISE,
  RULE_KR_65_3,RULE_KR_65_4,RULE_KR_111_1_2,RULE_KR_111_2_APPOINT,RULE_KR_111_2,RULE_KR_111_4,RULE_KR_113_1]

end LexKernel.Laws.Constitution.RepublicOfKorea
