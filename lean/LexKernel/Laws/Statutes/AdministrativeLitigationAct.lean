import LexKernel.Laws.Statutes.Administration.Judgments.Agencies
import LexKernel.Laws.Statutes.Administration.Judgments.Retrial
import LexKernel.Laws.Statutes.Administration.Review
import LexKernel.Laws.Statutes.Administration.Cure

namespace LexKernel.Laws.Statutes.AdministrativeLitigationAct
open Administration

private def para1 : Source :=
  ⟨"AL-ART-20-1","제20조 제1항",⟨2017,7,26⟩,none,
    "018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9"⟩
private def para2 : Source :=
  ⟨"AL-ART-20-2","제20조 제2항",⟨2017,7,26⟩,none,
    "5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568"⟩
private def separate := some "행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함"

/-- The existing aggregate observation includes mandatory review. A separate
    stipulation of that narrower statutory ground is sufficient by itself. -/
private def reviewAvailable : ConditionExpr :=
  let aggregate := 사실 "administrativeAppealAvailable" "제18조제1항 단서 또는 그 밖의 행정심판청구 가능 사유가 있음"
  .guarded [] (판단 reviewRequired.template 또는 aggregate) aggregate

def RULE_AL_20_1_APPEAL : 규범 where
  id := "RULE-AL-20-1-APPEAL"
  title := "행정심판에 따른 취소소송 제소기간 기산 특례"
  source := para1
  coupledArticleJustification := separate
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  pre := appealed 그리고
    .temporal (.dayLE (.event "administrativeAppealDate") .asOf) 그리고
    (reviewAvailable 또는
      사실 "incorrectAppealNotice" "행정청이 행정심판청구가 가능하다고 잘못 알림") 그리고
    .slot applicableReview
  primary := appealRoute.template
  interpretiveCommitments := [
    {phrase := "제18조제1항 단서에 규정한 경우"
     choice := "같은 사건에 전치 규정이 적용되면 심판청구 가능 사유 중 하나로 인정함"
     rationale := "별도 전치 판단이 없으면 단서까지 포함한 청구 가능 자료를 사용함. 임의 전치만으로 청구 가능성을 부정하지 않음"},
    {phrase := "행정심판청구가 있은 때"
     choice := "청구 가능성 또는 오고지와 실제 청구를 요구하고 청구기간 등 적용 전제는 원고 부담의 고도 개연성 슬롯으로 둠"
     rationale := "청구를 접수했다는 사실만으로 기산점을 옮기지 않음"}]

private def target := annulmentTarget
private def appeal := ConditionExpr.supportedBy RULE_AL_20_1_APPEAL.id appealRoute.template

private def available (date : String) := ConditionExpr.temporal (.dayLE (.event date) .asOf)
private def reviewSequence := orderedAppeal 그리고
  .temporal (.onOrBefore "administrativeAppealDate" "reviewDecisionDate")
private def serviceSequence := reviewSequence 그리고
  .temporal (.onOrBefore "reviewDecisionDate" "reviewServiceDate")
private def knowledgeSequence := ConditionExpr.temporal (.onOrBefore "dispositionDate" "dispositionKnownDate")

private def clock (id title : String) (source : Source) (condition : ConditionExpr)
    (result : Judgment) : 규범 where
  id := id
  title := title
  source := source
  coupledArticleJustification := separate
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  pre := target 그리고 condition
  primary := result
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id,RULE_AL_20_1_APPEAL.id]

private def waitingDecision := appeal 그리고 orderedAppeal 그리고 reviewPending
private def waitingKnowledge := ConditionExpr.guarded ["dispositionKnownDate"]
  (knowledgeSequence 그리고 .neg (available "dispositionKnownDate"))
  (사실 "dispositionNotKnown" "기준일까지 해당 원고가 처분등이 있음을 알지 못함")
private def waitingService := appeal 그리고 orderedAppeal 그리고
  .guarded ["reviewServiceDate"] (serviceSequence 그리고 .neg (available "reviewServiceDate"))
    (waitingDecision 또는 사실 "reviewNotServed" "기준일까지 이 심판의 재결서 정본이 송달되지 않음")

def RULE_AL_20_1_UNAWARE : 규범 := clock "RULE-AL-20-1-UNAWARE"
  "일반 기산점인 처분 인지일 전" para1
  (.neg appeal 그리고 waitingKnowledge) knowledgePending.template

def RULE_AL_20_1_FILED_BEFORE_KNOWLEDGE : 규범 where
  id := "RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE"
  title := "일반 기산점인 처분 인지일보다 앞선 제소 기록"
  source := para1
  coupledArticleJustification := separate
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  establishedAt := some "annulmentFilingDate"
  pre := 사실 "annulmentFiled" "이 원고가 실제 취소소송을 제기함" 그리고
    .supportedBy RULE_AL_20_1_UNAWARE.id knowledgePending.template
  primary := filedBeforeKnowledge.template
  references := [RULE_AL_20_1_UNAWARE.id]
  interpretiveCommitments := [
    {phrase := "처분등이 있음을 안 날부터", choice := "제소 당시 기록상 인지 전인지 따로 대조함"
     rationale := "순서의 재확인에만 사용함. 제소 사실로 인지일을 보충하거나 기간 도과를 추론하지 않음"}]

def RULE_AL_20_1_PENDING : 규범 := clock "RULE-AL-20-1-PENDING"
  "심판 특례상 90일 기산 전" para1 waitingService shortPending.template
def RULE_AL_20_2_PENDING : 규범 := clock "RULE-AL-20-2-PENDING"
  "심판 특례상 1년 기산 전" para2 waitingDecision longPending.template

/-- An exceptional calendar day needs independent verification. Once
    ordinary time has elapsed, silence about the calendar remains unknown. -/
private def extension (event confirmation label : String) : ConditionExpr :=
  사실 confirmation label 그리고 .temporal (.dayLE .asOf (.event event))

private def ninety (event : String) :=
  available event 그리고 (.neg (pastDue event 90) 또는
    extension "annulmentShortAdjustedEnd" "shortPeriodExtended" "90일 말일의 토요일·공휴일 연장 및 조정 말일 확인")

private def shortExpired (event : String) := available event 그리고 .neg (ninety event)

def RULE_AL_20_1_ELAPSED : 규범 := clock "RULE-AL-20-1-ELAPSED"
  "조정 말일을 반영한 90일 도과" para1
  ((.neg appeal 그리고 .neg waitingKnowledge 그리고 knowledgeSequence 그리고 shortExpired "dispositionKnownDate") 또는
   (appeal 그리고 .neg waitingService 그리고 serviceSequence 그리고 shortExpired "reviewServiceDate")) shortElapsed.template

def RULE_AL_20_1_FILED_LATE : 규범 where
  id := "RULE-AL-20-1-FILED-LATE"
  title := "취소소송 실제 제소일의 90일 도과"
  source := para1
  coupledArticleJustification := separate
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  establishedAt := some "annulmentFilingDate"
  pre := 사실 "annulmentFiled" "이 원고가 실제 취소소송을 제기함" 그리고
    .supportedBy RULE_AL_20_1_ELAPSED.id shortElapsed.template
  primary := shortElapsedAtFiling.template
  references := [RULE_AL_20_1_ELAPSED.id]
  interpretiveCommitments := [
    {phrase := "90일 이내", choice := "실제 제소일에 제1항의 90일이 이미 지났는지를 확인함"
     rationale := "제2항의 1년 도과나 그 정당한 사유의 부재로 이 기간의 도과를 추론하지 않음"}]

def RULE_AL_20_1 : 규범 where
  id := "RULE-AL-20-1"
  title := "안 날 또는 재결서 정본 송달일부터 90일 요건"
  source := para1
  coupledArticleJustification := separate
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  pre := target 그리고
    ((.neg appeal 그리고 knowledgeSequence 그리고 ninety "dispositionKnownDate") 또는
     (appeal 그리고 .neg waitingService 그리고 serviceSequence 그리고 ninety "reviewServiceDate") 또는
     (.supportedBy RULE_AL_20_1_PENDING.id shortPending.template 그리고 .slot earlyService))
  primary := shortPeriod.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id,RULE_AL_20_1_APPEAL.id,RULE_AL_20_1_PENDING.id]
  interpretiveCommitments := [
    {phrase := "90일 이내"
     choice := "초일을 빼고 90일째까지 인정하며 토요일·공휴일 연장은 검토한 말일을 별도 입력함"
     rationale := "연장 여부가 없으면 통상 기간 경과 후 미정으로 남김"},
    {phrase := "송달받은 날부터", choice := "송달 전 제소에 기산 유예가 미치는지는 원고 부담의 고도 개연성 슬롯으로 둠"
     rationale := "기산 전에는 기간 도과나 전치 요건 충족을 추론하지 않음",status := .openForPlane2}]

private def annualWindow (event : String) := ConditionExpr.neg (.temporal (.elapsed event 12)) 또는
  extension "annulmentLongAdjustedEnd" "longPeriodExtended" "1년 말일의 토요일·공휴일 연장 및 조정 말일 확인"

private def longExpired (event : String) := available event 그리고 .neg (annualWindow event)

def RULE_AL_20_2_ELAPSED : 규범 := clock "RULE-AL-20-2-ELAPSED"
  "정당한 사유와 독립된 1년 도과" para2
  ((.neg appeal 그리고 longExpired "dispositionDate") 또는
   (appeal 그리고 .neg waitingDecision 그리고 reviewSequence 그리고 longExpired "reviewDecisionDate")) longElapsed.template

private def year (event : String) :=
  available event 그리고 (annualWindow event 또는 .slot justification)

def RULE_AL_20_2 : 규범 where
  id := "RULE-AL-20-2"
  title := "처분 또는 재결일부터 1년 요건과 정당한 사유"
  source := para2
  coupledArticleJustification := separate
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  pre := target 그리고
    ((.neg appeal 그리고 year "dispositionDate") 또는
      (appeal 그리고 .neg waitingDecision 그리고 reviewSequence 그리고 year "reviewDecisionDate") 또는
      (.supportedBy RULE_AL_20_2_PENDING.id longPending.template 그리고 .slot earlyDecision))
  primary := longPeriod.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id,RULE_AL_20_1_APPEAL.id,RULE_AL_20_2_PENDING.id]
  interpretiveCommitments := [
    {phrase := "1년"
     choice := "초일을 빼고 12개월이 경과하기 전까지 인정하며 토요일·공휴일 연장은 검토한 말일로 받음"
     rationale := "90일 기간의 인지일·송달일과 이 항의 처분일·재결일을 구별함"},
    {phrase := "裁決이 있은 날부터", choice := "재결 전 제소의 보호 여부는 원고 부담의 고도 개연성 슬롯으로 둠"
     rationale := "재결일이 오지 않은 상태와 이미 1년이 지난 상태를 구별함",status := .openForPlane2},
    {phrase := "정당한 사유"
     choice := "원고 부담의 고도 개연성 슬롯으로 두고 이 항의 1년 요건에만 적용함"
     rationale := "그 사유만으로 제1항의 90일 요건을 면제하지 않음"}]

def RULE_AL_20_3 : 규범 where
  id := "RULE-AL-20-3"
  title := "취소소송의 90일 기간은 불변기간임"
  source := ⟨"AL-ART-20-3","제20조 제3항",⟨2017,7,26⟩,none,
    "778d336c9f3fb4f860a9dd0c06f775d4874ac013b3161b98d737cf10fc6180e4"⟩
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  pre := target
  primary := fixedPeriod.template
  references := [AdministrativeBasicAct.RULE_ADMIN_15_RECORD.id,RULE_AL_20_1.id]
  interpretiveCommitments := [
    {phrase := "제1항의 규정에 의한 기간"
     choice := "불변기간의 성질을 제1항의 90일에만 연결함"
     rationale := "기간 경과 여부나 실제 소송행위 추후보완의 인정 여부를 이 성질로 단정하지 않음"}]

def RULE_AL_20_2_FILED : 규범 where
  id := "RULE-AL-20-2-FILED"
  title := "취소소송 제기 당시 두 기간 요건의 충족"
  source := para2
  coupledArticleJustification := separate
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  establishedAt := some "annulmentFilingDate"
  pre := 사실 "annulmentSuit" "이 처분을 대상으로 하는 취소소송" 그리고
    사실 "annulmentFiled" "이 원고가 실제 취소소송을 제기함" 그리고
    .supportedBy RULE_AL_20_1.id shortPeriod.template 그리고
    .supportedBy RULE_AL_20_2.id longPeriod.template
  primary := timelyFiling.template
  references := [RULE_AL_20_1.id,RULE_AL_20_2.id]
  interpretiveCommitments := [
    {phrase := "취소소송은"
     choice := "같은 처분에 관한 두 기간의 적용 결과를 실제 제소일의 기록에서 함께 확인함"
     rationale := "그 뒤에 기간이 지났다는 사실로 과거 제소의 기간 준수 여부를 바꾸지 않음. 다른 소송요건은 별도임"}]

def RULE_AL_41 : 규범 where
  id := "RULE-AL-41"
  title := "당사자소송에 관하여 법령으로 정해진 제소기간의 불변기간 성질"
  source := ⟨"AL-ART-41","제41조",⟨2017,7,26⟩,none,
    "1fbeb10d4bd669c268294ccd945f453fc728ccd7b83ece19384fdfa916a314b4"⟩
  category := .constitutive
  regime := .literalOnly
  proponent := "plaintiff"
  pre := 사실 "adminPartyAction" "이 원고의 해당 소송이 행정상 당사자소송임" 그리고
    판단 partyPeriodSet.template
  primary := partyPeriodFixed.template
  interpretiveCommitments := [
    {phrase := "법령에 제소기간이 정하여져 있는 때", choice := "이 당사자소송에 적용되는 해당 법정 제소기간을 외부 법률판단으로 확인함"
     rationale := "해당 법령의 미검토를 기간 부재로 취급하지 않음. 취소소송과 제3자 재심의 일수나 기산점을 적용하지 않음"
     status := .openForPlane2}]

def statute : StatutePackage where
  lawPath := "statutes/administrative_litigation_act"
  title := "행정소송법"
  statuteId := "KR-LAW-ADMIN-LITIGATION"
  stipulable := [reviewRequired.template,partyPeriodSet.template]
  rules := priorReview ++ [RULE_AL_20_1_APPEAL,RULE_AL_20_1_UNAWARE,RULE_AL_20_1_FILED_BEFORE_KNOWLEDGE,
    RULE_AL_20_1_PENDING,RULE_AL_20_2_PENDING,
    RULE_AL_20_1_ELAPSED,RULE_AL_20_1_FILED_LATE,RULE_AL_20_2_ELAPSED,RULE_AL_20_1,RULE_AL_20_2,
    RULE_AL_20_3,RULE_AL_20_2_FILED] ++ Judgments.effects ++ Judgments.agencies ++ Judgments.retrial ++
    Cure.rules RULE_AL_20_3 RULE_AL_20_1_ELAPSED RULE_AL_20_1_FILED_LATE ++ [RULE_AL_41]

end LexKernel.Laws.Statutes.AdministrativeLitigationAct
