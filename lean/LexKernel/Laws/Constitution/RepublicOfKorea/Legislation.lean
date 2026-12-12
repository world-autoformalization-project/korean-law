import LexKernel.Laws.Constitution.RepublicOfKorea.Impeachment
import LexKernel.Laws.Constitution.RepublicOfKorea.Sources

namespace LexKernel.Laws.Constitution.RepublicOfKorea

private def receipt := "billGovernmentReceiptDate"
private def returned := "billReturnDate"
private def revote := "billRevoteDate"
private def again := "confirmedBillReceiptDate"
private def published := "billPromulgationDate"

private def occurred (k : String) : ConditionExpr := .temporal (.window k k 0 0)
private def byDate (a b : String) : ConditionExpr := .temporal (.onOrBefore a b)
private def bill := 사실 "assemblyMotionIsBill" "제49조 일반 의결 안건이 이 법률안임" 그리고
  .guarded ["courtPresidentConsentMotion"]
    (.neg (사실 "courtPresidentConsentMotion" "일반 표결의 안건이 해당 후보자의 임명동의안임"))
    (.cmp (u := .scalar) .eq (.const 0) (.const 0))
private def received := Concepts.passedBillReceived.template
private def inPeriod (date : String) :=
  byDate receipt date 그리고 .neg (pastDue receipt 15 (.event date)) 그리고 occurred date
private def speaker := 사실 "billPromulgatedBySpeaker" "이 법률의 공포 주체가 국회의장임"
private def promulgated := Concepts.lawPromulgated.template
private def requested := Concepts.reconsiderationRequested.template
private def missed := Concepts.initialPromulgationDeadlineMissed.template
private def noPublicationYet := undatedAbsence published
  (사실 "noBillPublicationAsOf" "기준일까지 이 법률안의 공포가 없었음")
private def publication (producer : String) : DutyEvent := ⟨producer,promulgated⟩
private def firstPublication := publication "RULE-KR-53-1-PUBLISH"
private def laterPublication := publication "RULE-KR-53-6-PUBLISH"
private def speakerPublication := publication "RULE-KR-53-6-SPEAKER-PUBLISH"
private def noTimelyReturn := 사실 "noBillReturnWithin15Days" "15일 기한 내 재의 요구 없음"
private def initialDuty : ObligationSpec where
  duty := .duty "president" "assembly"
    { (Concepts.presidential "promulgate_unless_returned" "bill").action true with qualifiers := [("withinDays","15")]}
  objectId := "bill"
  jurisdiction := "KR"
  accrual := some {trigger := {event := receipt}, onExpiry := .unresolved, violationAfter := some 16}
  performances := [firstPublication,laterPublication]
  releases := [⟨"RULE-KR-53-2",requested⟩,speakerPublication]
  violation := some ("RULE-KR-53-5",missed)
private def firstPower := Concepts.firstPublication.template "assembly"
private def firstScope := some "제1항의 정부 이송에 따른 공포 의무·권능과 공포일의 실제 행사를 구분함"

def RULE_KR_53_1 : 규범 where
  id := "RULE-KR-53-1"
  title := "국회의 일반 의결을 거쳐 정부에 이송된 법률안의 공포 원칙"
  source := KR_ART_53_1
  coupledArticleJustification := firstScope
  rank := .constitution
  regime := .literalOnly
  category := .conduct
  proponent := "assembly"
  pre := bill 그리고 판단 Concepts.motionPassed.template 그리고
    occurred receipt 그리고 byDate "billVoteDate" receipt 그리고
    .temporal (.dayLE (.fixed KR_ART_53_1.startDate) (.event "billVoteDate") 0)
  primary := received
  additional := [.position initialDuty.duty,firstPower]
  obligation := some initialDuty
  references := ["RULE-KR-49-PASS"]
  interpretiveCommitments := [
    {phrase := "국회에서 의결된 법률안", choice := "제49조 일반 의결을 거친 법률안 한 건의 의결일과 정부 이송일을 확인함"
     rationale := "이 헌법 시행 전 의결, 다른 의안의 가결이나 아직 이송되지 않은 법률안에 공포 기한을 적용하지 않음"},
    {phrase := "15일 이내", choice := "정부 수령일에 행사할 수 있고 수령일은 일수에서 제외하여 15일 뒤까지 허용함"
     rationale := "날짜 단위로 계산하며 이 조의 각 기간에서 주말·공휴일로 말일을 연장하지 않음"},
    {phrase := "대통령이 공포한다", choice := "유효한 환부 또는 의장 공포로 처음 의무가 해소되고 대통령의 늦은 공포는 기한 위반과 함께 기록함"
     rationale := "공포 의무의 발생과 지금도 이행해야 하는지, 기한 안에 이행했는지를 구분함"}]

private def invalidForm := Concepts.partialOrAmendedReturn.template

def RULE_KR_53_3 : 규범 where
  id := "RULE-KR-53-3"
  title := "일부 또는 수정 재의 요구의 금지"
  source := KR_ART_53_3
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "assembly"
  pre := 판단 received 그리고
    (사실 "billReturnPartial" "법률안 일부만 재의 요구" 또는
      사실 "billReturnAmended" "법률안을 수정하여 재의 요구")
  primary := .position (.disability "president" "assembly"
    ((Concepts.presidential "return_partial_or_amended_bill" "bill").action true))
  additional := [invalidForm]
  references := [RULE_KR_53_1.id]

private def objection := 사실 "billObjection" "대통령이 해당 법률안에 이의가 있음"

private def reconsiderationPower :=
  Concepts.returnForReconsideration.template "assembly"
private def requestScope := some "재의 요구의 권능과 이미 행사한 요구의 기한·형식을 다른 시점에서 검사함"

def RULE_KR_53_2_POWER : 규범 where
  id := "RULE-KR-53-2-POWER"
  title := "이의 있는 법률안 전부의 재의 요구 권능"
  source := KR_ART_53_2
  coupledArticleJustification := requestScope
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "president"
  pre := 판단 received 그리고 objection 그리고 .neg (pastDue receipt 15)
  primary := reconsiderationPower
  references := [RULE_KR_53_1.id]
  interpretiveCommitments := [
    {phrase := "재의를 요구할 수 있다", choice := "정부 이송과 이의를 전제로 15일 말일까지의 권능을 확인함"
     rationale := "대통령직의 권능과 특정인의 실제 행사 가능성을 분리함"}]

def RULE_KR_53_2 : 규범 where
  id := "RULE-KR-53-2"
  title := "이의서를 붙인 환부와 재의 요구"
  source := KR_ART_53_2
  coupledArticleJustification := requestScope
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "president"
  exerciseAt := some returned
  exc := undatedAbsence returned noTimelyReturn
  pre := .supportedBy RULE_KR_53_2_POWER.id reconsiderationPower 그리고 objection 그리고 inPeriod returned 그리고
    사실 "billReturnedWithWrittenObjection" "이의서를 붙여 국회로 환부하고 재의를 요구함" 그리고
    .neg (판단 invalidForm) 그리고
    .guarded [published] (byDate returned published) (.cmp (u := .scalar) .eq (.const 0) (.const 0)) 그리고
    presidentialExerciseAt returned "재의 요구" "billReturnByImpeachedOfficer" "billReturnAlternativeAuthorized"
      "request_reconsideration_of_bill" Concepts.returnForReconsideration
  primary := requested
  references := [RULE_KR_53_2_POWER.id,RULE_KR_53_3.id,RULE_KR_65_2.id,RULE_KR_65_3.id,
    RULE_KR_71.id,"RULE-NA-134-2"]
  interpretiveCommitments := [
    {phrase := "기간내에", choice := "수령일부터 15일 기한 말일까지 원안 전부를 환부한 재의 요구의 행사 여부를 확인함"
     rationale := "폐회 중에도 같은 조건을 적용하고 환부일 당시의 기한 준수를 나중에도 조회함"},
    {phrase := "대통령은", choice := "공포 후의 환부를 배제하고 소추 사건 병합 시 환부 당시 행사자를 구별함"
     rationale := "소추 대상자의 권한행사 정지를 다른 행사자에게 확장하지 않음"}]

private def repeatRoll : RosterSpec where
  id := "billRevoteMembers"
  classes := ["yes","no","abstain","absent"]

private def votes (ks : List String) : ValueExpr .scalar := .count repeatRoll.id ks
private def confirmedAgain := Concepts.lawConfirmedOnRevote.template
private def confirmedSilence := Concepts.lawConfirmedByInaction.template

private def resubmission := some "제4항 재의 의무와 재표결 실시, 재의결에 의한 확정을 나누어 확인함"
private def reconsiderPower := Concepts.reconsider.template "president"
private def reconsidered := Concepts.billReconsidered.template
private def reconsiderDuty : ObligationSpec where
  duty := .duty "assembly" "president" (Concepts.reconsider.action true)
  objectId := "bill"
  jurisdiction := "KR"
  accrual := some {trigger := {event := returned}, onExpiry := .unresolved}
  performances := [⟨"RULE-KR-53-4-RECONSIDER",reconsidered⟩]

def RULE_KR_53_4_DUTY : 규범 where
  id := "RULE-KR-53-4-DUTY"
  title := "재의 요구에 따른 국회의 재의 의무 발생"
  source := KR_ART_53_4
  coupledArticleJustification := resubmission
  rank := .constitution
  regime := .literalOnly
  category := .conduct
  proponent := "president"
  pre := 판단 requested
  primary := .position reconsiderDuty.duty
  additional := [reconsiderPower]
  obligation := some reconsiderDuty
  references := [RULE_KR_53_2.id]
  interpretiveCommitments := [
    {phrase := "재의의 요구", choice := "적법한 환부일을 재의 의무 발생일로 둠"
     rationale := "뒤의 재표결과 그 결과를 발생 요건에 섞지 않음"}]

def RULE_KR_53_4_RECONSIDER : 규범 where
  id := "RULE-KR-53-4-RECONSIDER"
  title := "환부된 법률안의 국회 재표결"
  source := KR_ART_53_4
  coupledArticleJustification := resubmission
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  exerciseAt := some revote
  exc := undatedAbsence revote (사실 "noBillRevoteAsOf" "기준일까지 국회 재표결이 없었음")
  pre := .supportedBy RULE_KR_53_4_DUTY.id reconsiderPower 그리고 byDate returned revote 그리고
    사실 "billRevoteSameText" "전과 같은 법률안으로 재의결"
  primary := reconsidered
  references := [RULE_KR_53_4_DUTY.id]
  interpretiveCommitments := [
    {phrase := "재의에 붙이고", choice := "같은 법률안의 재표결일을 재의 의무의 이행일로 봄"
     rationale := "재표결을 하여도 출석 또는 찬성 수가 부족하면 법률로 확정되지 않음"}]

def RULE_KR_53_4 : 규범 where
  id := "RULE-KR-53-4"
  title := "재의에서 원안 재의결로 법률 확정"
  source := KR_ART_53_4
  coupledArticleJustification := resubmission
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  roster := some repeatRoll
  pre := 판단 requested 그리고 .supportedBy RULE_KR_53_4_RECONSIDER.id reconsidered 그리고
    .cmp .gt (votes ["yes","no","abstain"]) (votes ["absent"]) 그리고
    .cmp .ge (votes ["yes"]) (.scale (votes ["no","abstain"]) 2)
  primary := confirmedAgain
  references := [RULE_KR_53_2.id,RULE_KR_53_4_RECONSIDER.id]
  interpretiveCommitments := [
    {phrase := "출석의원 3분의 2 이상의 찬성", choice := "재의 명단에서 찬성이 반대와 기권 합의 두 배 이상인지 확인함"
     rationale := "결석은 재적 분모에만 넣으며 최초 표결 명단을 재사용하지 않음"}]

private def noReturn : ConditionExpr := .guarded [returned] (pastDue receipt 15 (.event returned)) noTimelyReturn
private def noPriorReturn : ConditionExpr := .guarded [returned]
  (.temporal (.dayLE (.event published) (.event returned) 1)) noTimelyReturn
private def noPublication : ConditionExpr := .guarded [published] (pastDue receipt 15 (.event published))
  (사실 "noBillPublicationWithin15Days" "15일 기한 내 공포 없음")

private def presidentPublishes (grant : Office.Power) : ConditionExpr := .neg speaker 그리고
  presidentialExerciseAt published "법률 공포" "billPublicationByImpeachedOfficer" "billPublicationAlternativeAuthorized"
    "promulgate_law" grant

def RULE_KR_53_1_PUBLISH : 규범 where
  id := "RULE-KR-53-1-PUBLISH"
  title := "최초 기한 내 대통령의 법률안 공포"
  source := KR_ART_53_1
  coupledArticleJustification := firstScope
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "president"
  exerciseAt := some published
  exc := noPublicationYet
  pre := .supportedBy RULE_KR_53_1.id firstPower 그리고 inPeriod published 그리고 noPriorReturn 그리고
    presidentPublishes Concepts.firstPublication
  primary := promulgated
  references := [RULE_KR_53_1.id,RULE_KR_65_2.id,RULE_KR_65_3.id,RULE_KR_71.id,"RULE-NA-134-2"]
  interpretiveCommitments := [
    {phrase := "공포한다", choice := "공포일보다 늦은 환부는 이미 이루어진 공포에 영향을 주지 않으며 같은 날에는 환부가 먼저라고 봄"
     rationale := "하루 안의 선후는 직접 확인할 수 없어 재의 요구와 최초 공포에 같은 순서를 적용함"}]

def RULE_KR_53_5 : 규범 where
  id := "RULE-KR-53-5"
  title := "대통령의 공포와 재의 요구 없이 기간이 지난 법률안의 확정"
  source := KR_ART_53_5
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  pre := initialDuty.missed RULE_KR_53_1.id (pastDue receipt 15) (noReturn 그리고 noPublication)
  primary := confirmedSilence
  additional := [missed]
  references := [RULE_KR_53_1.id]
  interpretiveCommitments := [
    {phrase := "공포나 재의의 요구를 하지 아니한 때", choice := "15일 기한의 말일 다음 날부터 두 부작위를 각각 확인함"
     rationale := "사건일이 있으면 그 날짜를 우선하고 누락만으로 부작위를 확정하지 않음"},
    {phrase := "기간내에", choice := "제1항의 기한 내 공포와 환부가 모두 없는 때 공포 기한 위반을 별도로 표시함"
     rationale := "기한 도과만을 가리키며 책임의 성립이나 사후 공포의 무효를 추론하지 않음"}]

private def commonDuty := some "같은 제6항에서 대통령의 즉시 공포 의무와 별도 기한 경과 후 국회의장의 공포를 나누어 확인함"
private def immediate := Concepts.confirmedLawRequiresPromulgation.template
private def confirmed := 판단 confirmedAgain 또는 판단 confirmedSilence
private def laterPower := Concepts.laterPublication.template "assembly"
private def laterDuty : ObligationSpec where
  duty := .duty "president" "assembly" ((Concepts.presidential "promulgate_without_delay" "bill").action true)
  objectId := "bill"
  jurisdiction := "KR"
  accrual := some {
    trigger := {event := receipt, days := 16}, onExpiry := .unresolved
    alternative := some {event := returned, withinDays := 15, trigger := {event := revote}}}
  performances := [laterPublication]
  releases := [speakerPublication]

def RULE_KR_53_6 : 규범 where
  id := "RULE-KR-53-6"
  title := "재의결 또는 부작위로 확정된 법률의 공포 의무 발생"
  source := KR_ART_53_6
  coupledArticleJustification := commonDuty
  rank := .constitution
  regime := .literalOnly
  category := .conduct
  proponent := "assembly"
  pre := confirmed
  primary := .position laterDuty.duty
  additional := [immediate,laterPower]
  obligation := some laterDuty
  references := [RULE_KR_53_4.id,RULE_KR_53_5.id]
  interpretiveCommitments := [
    {phrase := "확정된 법률", choice := "기한 내 환부 기록이 있으면 재의결일, 그 밖에는 정부 수령 16일 뒤의 확정 여부를 검사함"
     rationale := "기한 도과 또는 재표결 일자만으로 확정되었다고 보지 않고 각 경로의 요건도 확인함"}]

private def speakerPower := Concepts.speakerPublication.template "assembly"
private def retransferred := 판단 confirmedAgain 그리고 byDate revote again 그리고 occurred again
private def speakerDuty : ObligationSpec where
  duty := .duty "speaker" "assembly" (Concepts.speakerPublication.action true)
  objectId := "bill"
  jurisdiction := "KR"
  accrual := some {
    trigger := {event := receipt, days := 22}, onExpiry := .unresolved
    alternative := some {event := returned, withinDays := 15, trigger := {event := again, days := 6}}}
  performances := [speakerPublication]
  releases := [laterPublication]

/-- A recorded publication inside the five-day period defeats a conflicting omission. -/
private def speakerPeriod (start : String) (days : Nat) : ConditionExpr :=
  pastDue start days 그리고
    .guarded [published] (pastDue start days (.event published))
      (.cmp (u := .scalar) .eq (.const 0) (.const 0))

def RULE_KR_53_6_SPEAKER : 규범 where
  id := "RULE-KR-53-6-SPEAKER"
  title := "5일의 공포 기한이 지난 뒤 국회의장의 공포"
  source := KR_ART_53_6
  coupledArticleJustification := commonDuty
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "speaker"
  pre := laterDuty.missed RULE_KR_53_6.id
    ((retransferred 그리고 speakerPeriod again 5) 또는
      (판단 confirmedSilence 그리고 speakerPeriod receipt (16 + 5)))
    (사실 "noPresidentialPublicationWithin5Days" "별도 5일 기한 내 대통령 공포가 없었음")
  primary := speakerPower
  additional := [.position speakerDuty.duty]
  obligation := some speakerDuty
  references := [RULE_KR_53_4.id,RULE_KR_53_5.id,RULE_KR_53_6.id]
  interpretiveCommitments := [
    {phrase := "5일 이내에", choice := "재이송일 또는 최초 수령 16일 뒤의 부작위 확정일을 제외하고 5일이 지나면 국회의장이 공포함"
     rationale := "기산 원인이 다르므로 재의결일을 정부 이송일로 간주하지 않음"},
    {phrase := "지체없이", choice := "별도 5일은 의장 권능의 발생 기준으로만 사용함"
     rationale := "대통령의 지체 여부를 이 기간으로 확정하거나 권능 이전을 추론하지 않음"}]

def RULE_KR_53_6_PUBLISH : 규범 where
  id := "RULE-KR-53-6-PUBLISH"
  title := "확정된 법률의 대통령 공포"
  source := KR_ART_53_6
  coupledArticleJustification := commonDuty
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "president"
  exerciseAt := some published
  exc := noPublicationYet
  pre := .supportedBy RULE_KR_53_6.id laterPower 그리고 presidentPublishes Concepts.laterPublication 그리고
    ((retransferred 그리고 byDate again published) 또는
      (판단 confirmedSilence 그리고 pastDue receipt 15 (.event published)))
  primary := promulgated
  references := [RULE_KR_53_6.id,RULE_KR_53_4.id,RULE_KR_53_5.id,RULE_KR_65_2.id,RULE_KR_65_3.id,
    RULE_KR_71.id,"RULE-NA-134-2"]
  interpretiveCommitments := [
    {phrase := "확정된 법률", choice := "재의결의 경우 정부 재수령 후의 공포를 확인하고 의장의 권능 발생 뒤에도 대통령의 공포가 가능하다고 둠"
     rationale := "의장 권능의 발생만으로 대통령의 공포가 무효가 된다는 요건을 추가하지 않음"}]

def RULE_KR_53_6_SPEAKER_PUBLISH : 규범 where
  id := "RULE-KR-53-6-SPEAKER-PUBLISH"
  title := "확정된 법률의 국회의장 공포"
  source := KR_ART_53_6
  coupledArticleJustification := commonDuty
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "speaker"
  exerciseAt := some published
  exc := noPublicationYet
  pre := .supportedBy RULE_KR_53_6_SPEAKER.id speakerPower 그리고 speaker
  primary := promulgated
  references := [RULE_KR_53_6_SPEAKER.id]

def RULE_KR_53_7 : 규범 where
  id := "RULE-KR-53-7"
  title := "특별규정이 없는 공포 법률의 효력 발생"
  source := KR_ART_53_7
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  pre := 판단 promulgated 그리고 사실 "noSpecialCommencement" "효력 발생일의 특별규정이 없음" 그리고
    pastDue published 20
  primary := Concepts.promulgatedLawInForce.template
  references := [RULE_KR_53_1_PUBLISH.id,RULE_KR_53_6_PUBLISH.id,RULE_KR_53_6_SPEAKER_PUBLISH.id]
  interpretiveCommitments := [
    {phrase := "공포한 날로부터 20일을 경과함으로써", choice := "공포 당일을 빼고 20일이 경과한 다음 날부터 효력이 발생함"
     rationale := "대통령직을 통한 공포는 소추 사건 병합 시 공포일의 행사 자격을 환부와 별도로 확인함"}]

def legislationRules := [RULE_KR_53_1,RULE_KR_53_1_PUBLISH,RULE_KR_53_2_POWER,RULE_KR_53_2,RULE_KR_53_3,
  RULE_KR_53_4_DUTY,RULE_KR_53_4_RECONSIDER,RULE_KR_53_4,RULE_KR_53_5,RULE_KR_53_6,
  RULE_KR_53_6_SPEAKER,RULE_KR_53_6_PUBLISH,RULE_KR_53_6_SPEAKER_PUBLISH,RULE_KR_53_7]

end LexKernel.Laws.Constitution.RepublicOfKorea
