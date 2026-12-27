import LexKernel.Laws.Statutes.CivilCode.Concepts
import LexKernel.Laws.Statutes.CivilCode.Agency
import LexKernel.Laws.Statutes.CivilCode.Capacity

namespace LexKernel.Laws.Statutes.CivilCode

private def cancellationPower : Judgment :=
  .position (.power "canceller" "counterparty" {id := "cancel_civil_act"})

private def thirdPartyInduced := asserted "thirdPartyInduced" "제삼자가 해당 사기나 강박을 행함"

def RULE_CIVIL_109_1 : 규범 where
  id := "RULE-CIVIL-109-1"
  title := "중요부분의 착오와 중과실 제한"
  source := CIVIL_ART_109_1
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "civilActDate"
  pre := (.both (.slot materialMistakeFacts) (.slot materialMistake)) 그리고 .neg ((.both (.slot grossNegligenceFacts) (.slot grossNegligence)))
  primary := Concepts.mistakeGround.template
  additional := [Concepts.groundKey .mistake CIVIL_ART_109_1]
  interpretiveCommitments := [
    { phrase := "중대한 과실", choice := "상대방 부담의 부정 요건으로 둠"
      rationale := "명시적인 증명 실패와 미입력을 구별하고 미입력만으로 단서가 해소되지 않게 함" }]

def RULE_CIVIL_110_2 : 규범 where
  id := "RULE-CIVIL-110-2"
  title := "제삼자 사기·강박에 관한 취소 제한의 통과 여부"
  source := CIVIL_ART_110_2
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "civilActDate"
  pre := .neg thirdPartyInduced 또는
    (asserted "counterpartyKnewInducement" "상대방이 해당 사기나 강박을 알았음" 또는 (.both (.slot couldKnowFacts) (.slot couldKnow)))
  primary := Concepts.thirdPartyRestrictionCleared.template
  interpretiveCommitments := [
    { phrase := "경우에 한하여", choice := "제삼자가 원인을 제공하지 않았거나 상대방의 인식 또는 인식 가능성이 있으면 통과"
      rationale := "상대방이 알고 있었다면 행위자가 미상이어도 이 제한은 해소됨" }]

def RULE_CIVIL_110_1 : 규범 where
  id := "RULE-CIVIL-110-1"
  title := "상대방 있는 의사표시의 사기·강박 취소원인"
  source := CIVIL_ART_110_1
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "civilActDate"
  pre := ((.both (.slot inducedByFraudFacts) (.slot inducedByFraud)) 또는 (.both (.slot inducedByDuressFacts) (.slot inducedByDuress))) 그리고
    .supportedBy RULE_CIVIL_110_2.id RULE_CIVIL_110_2.primary
  references := [RULE_CIVIL_110_2.id]
  primary := Concepts.fraudOrDuressGround.template
  additional := [Concepts.groundKey .inducement CIVIL_ART_110_1]
  interpretiveCommitments := [
    { phrase := "사기나 강박", choice := "상대방 있는 의사표시 한 건과 원인 제공자 한 명을 심사"
      rationale := "행위자가 제삼자인 경우 제2항의 판단 없이는 취소원인을 확정하지 않음" }]

/-- Pair a cause with the one declaration that can establish it. -/
private structure Origin where
  id : String
  cause : Concepts.CancellationCause
  rule : StatutoryRule
  label : String

private def minority : Origin where
  id := "RULE-CIVIL-142-MINOR"
  cause := .minor
  rule := RULE_CIVIL_5_2
  label := "미성년자의 동의 흠결"

private def mistake : Origin where
  id := "RULE-CIVIL-142-MISTAKE"
  cause := .mistake
  rule := RULE_CIVIL_109_1
  label := "착오"

private def inducement : Origin where
  id := "RULE-CIVIL-142-INDUCEMENT"
  cause := .inducement
  rule := RULE_CIVIL_110_1
  label := "사기·강박"

private def otherOrigins := [mistake,inducement]
private def origins := minority :: otherOrigins

private def Origin.ground (o : Origin) : ConditionExpr :=
  .supportedBy o.rule.id (Concepts.groundKey o.cause o.rule.source)

private def anyOrigin (condition : Origin → ConditionExpr) : ConditionExpr :=
  otherOrigins.foldr (fun o rest => .either (condition o) rest) (condition minority)

def RULE_CIVIL_140 : 규범 where
  id := "RULE-CIVIL-140"
  title := "미성년자의 동의 흠결 또는 착오·사기·강박을 이유로 한 취소권자"
  source := CIVIL_ART_140
  regime := .civilFlexible
  category := .competence
  proponent := "canceller"
  anchor := "civilActDate"
  pre := anyOrigin Origin.ground 그리고
    (actingPersonally 또는 authorizedAgent) 그리고
    asserted "cancellationPowerPreserved" "추인·기간 경과 등으로 인한 취소권 소멸 없음" 그리고
    .temporal (.window "civilActDate" "civilActDate" 0 0)
  primary := cancellationPower
  references := origins.map (·.rule.id)
  interpretiveCommitments := [
    { phrase := "대리인", choice := "대리의 근거 사실과 해당 취소 권한의 법률상 평가를 제114조 제1항과 공통으로 확인"
      rationale := "본인이나 승계인이 직접 취소하는 경우에는 대리 관련 입력을 요구하지 않음" },
    { phrase := "취소할 수 있는 법률행위", choice := "한 표시에서 본인·승계인·대리인 중 한 자격을 명시하고 같은 행위의 취소 원인과 해당 권능을 심사"
      rationale := "미성년자의 동의 흠결도 포함하며 포괄적 취소에 관해 추인과 취소권 기간은 별도 확인을 요구" }]

def RULE_CIVIL_111_1 : 규범 where
  id := "RULE-CIVIL-111-1"
  title := "취소 의사표시의 도달"
  source := CIVIL_ART_111_1
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "cancellationReceiptDate"
  pre := asserted "cancellationDirectedToCounterparty" "해당 상대방에 대한 취소 의사표시" 그리고
    .temporal (.window "cancellationReceiptDate" "cancellationReceiptDate" 0 0)
  primary := noticeReceived
  interpretiveCommitments := [
    { phrase := "도달한 때", choice := "상대방에게 실제 도달한 날짜를 양 끝으로 삼은 0개월 구간을 검사"
      rationale := "발송만으로는 부족하며 도달 당일을 포함하고 미래 도달은 제외" }]

private def separateExercises :=
  some "제142조의 한 표시를 취소 원인별로 심사하고 성립한 경로를 모아 당사자 사이의 취소를 판단"

private def exercise (o : Origin) : 규범 where
  id := o.id
  title := o.label ++ "에 따른 취소권 행사"
  source := CIVIL_ART_142
  coupledArticleJustification := separateExercises
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "cancellationReceiptDate"
  exerciseAt := some "cancellationReceiptDate"
  pre := .supportedBy RULE_CIVIL_140.id cancellationPower 그리고 o.ground 그리고
    asserted "civilCounterpartyDetermined" "법률행위의 상대방이 확정됨" 그리고
    ((actingPersonally 그리고 .supportedBy RULE_CIVIL_111_1.id noticeReceived) 또는
      .supportedBy RULE_CIVIL_114_1.id representedNotice) 그리고
    .temporal (.onOrBefore "civilActDate" "cancellationReceiptDate")
  primary := Concepts.cancellationKey o.cause o.rule.source
  references := [RULE_CIVIL_140.id,o.rule.id,RULE_CIVIL_111_1.id,RULE_CIVIL_114_1.id]
  interpretiveCommitments := [
    { phrase := "상대방이 확정한 경우", choice := "확정된 상대방에게 원행위일 이후 도달한 포괄적 취소만 심사"
      rationale := "도달 당시 권능과 해당 원인을 확인하며 같은 날의 선후와 상대방 미확정 경로는 범위 밖" }]

private def exercised (o : Origin) : ConditionExpr :=
  .supportedBy (exercise o).id (exercise o).primary

def RULE_CIVIL_142 : 규범 where
  id := "RULE-CIVIL-142"
  title := "확정된 상대방에 대한 취소권 행사"
  source := CIVIL_ART_142
  coupledArticleJustification := separateExercises
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "cancellationReceiptDate"
  pre := anyOrigin exercised
  primary := Concepts.cancelled.template
  references := origins.map (·.id)
  interpretiveCommitments := [
    { phrase := "그 취소", choice := "포괄적 취소의 원인별 행사 중 하나 이상이 성립하면 취소를 인정"
      rationale := "개별 원인을 구별해 제삼자에 대한 대항 제한을 다른 경로로 확장하지 않음" }]

private def cancelled := ConditionExpr.supportedBy RULE_CIVIL_142.id RULE_CIVIL_142.primary

private def separateRestitution := some "같은 조문에서 소급무효와 제한능력자의 조건부 상환책임을 각각 심사"

def RULE_CIVIL_141 : 규범 where
  id := "RULE-CIVIL-141"
  title := "취소된 법률행위의 당사자 사이 소급무효"
  source := CIVIL_ART_141
  coupledArticleJustification := separateRestitution
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "cancellationReceiptDate"
  references := [RULE_CIVIL_142.id]
  pre := cancelled
  primary := .validity "civil_act_between_parties" .void
  scopedEffect := some {
    persons := ["declarant","counterparty"]
    objectId := "civilAct"
    jurisdiction := "KR"
    beginsEvent := "civilActDate"
    occursEvent := "cancellationReceiptDate" }
  additional := [Concepts.voidFromInception.template]
  attribution := .legalFiction "취소된 행위의 당사자 사이에서 원행위 시점부터 무효로 봄"
  interpretiveCommitments := [
    { phrase := "처음부터", choice := "취소 도달이 확인된 기록에서 원행위일 이후의 당사자 사이 효력을 조회"
      rationale := "원행위 당시의 당사자와 취소를 행사한 대리인 또는 승계인을 구별하고 과거 기록을 변경하지 않음" },
    { phrase := "처음부터 무효", choice := "원행위의 당사자 사이 효력과 소급의제를 함께 표시"
      rationale := "제삼자에 대한 대항 여부와 제한능력자의 상환 한도는 이 결론에서 도출하지 않음" }]

def RULE_CIVIL_141_RESTITUTION : 규범 where
  id := "RULE-CIVIL-141-RESTITUTION"
  title := "제한능력자의 현존이익 한도 상환책임"
  source := CIVIL_ART_141
  coupledArticleJustification := separateRestitution
  regime := .civilFlexible
  proponent := "counterparty"
  anchor := "cancellationReceiptDate"
  references := [RULE_CIVIL_142.id,minority.id]
  pre := cancelled 그리고
    (.fact "declarantHadLimitedCapacity" "원행위 당시 표의자가 제한능력자였음"
      (some .highProbability) (some "counterparty") (some .constitutive) 또는 exercised minority) 그리고
    .fact "declarantReceivedBenefit" "해당 행위로 표의자가 상대방으로부터 이익을 받음"
      (some .highProbability) (some "counterparty") (some .constitutive) 그리고
    (.both (.slot retainedBenefitFacts) (.slot retainedBenefit))
  primary := .position (.duty "declarant" "counterparty" {id := "restore_only_retained_benefit"})
  interpretiveCommitments := [
    { phrase := "제한능력자", choice := "독립된 관찰 또는 미성년을 이유로 성립한 취소로 원행위자의 제한능력을 확인"
      rationale := "부정 관찰 하나로 원인별 행사를 소거하지 않으며 충돌 여부는 요건별 기록을 대조" },
    { phrase := "이익이 현존하는 한도", choice := "상환을 구하는 상대방이 요건을 증명하면 현존이익 한도 내의 상환의무만 도출"
      rationale := "제한능력자인 원행위자와 취소권 행사자를 구별하고 현존이익의 가액은 산정하지 않음" }]

private def protection (o : Origin) (goodFaith : Slot) : ConditionExpr :=
  cancelled 그리고 exercised o 그리고
    (.slot thirdPartyFacts 그리고 .slot protectedThirdParty) 그리고 .slot goodFaith

private def immunity (action : String) : Judgment :=
  .position (.immunity "thirdParty" "canceller" {id := action})

private def protectionChoice : Commitment :=
  { phrase := "선의의 제삼자", choice := "보호를 구하는 자의 관여 사실과 원인별 선의는 그가 증명하고 제삼자 해당성은 법률상 평가로 확인"
    rationale := "관여 사실만으로 보호 범위를 정하지 않고 상대방의 인식과 구분하여 대항 제한만 도출" }

def RULE_CIVIL_109_2 : 규범 where
  id := "RULE-CIVIL-109-2"
  title := "착오 취소에 대한 선의의 제삼자 보호"
  source := CIVIL_ART_109_2
  regime := .civilFlexible
  category := .competence
  proponent := "thirdParty"
  anchor := "cancellationReceiptDate"
  references := [RULE_CIVIL_142.id,mistake.id]
  pre := protection mistake mistakeGoodFaith
  primary := immunity "assert_mistake_cancellation"
  interpretiveCommitments := [protectionChoice]

def RULE_CIVIL_110_3 : 규범 where
  id := "RULE-CIVIL-110-3"
  title := "사기·강박 취소에 대한 선의의 제삼자 보호"
  source := CIVIL_ART_110_3
  regime := .civilFlexible
  category := .competence
  proponent := "thirdParty"
  anchor := "cancellationReceiptDate"
  references := [RULE_CIVIL_142.id,inducement.id]
  pre := protection inducement inducementGoodFaith
  primary := immunity "assert_inducement_cancellation"
  interpretiveCommitments := [protectionChoice]

def cancellationRules := [
  RULE_CIVIL_109_1, RULE_CIVIL_109_2, RULE_CIVIL_110_1, RULE_CIVIL_110_2,
  RULE_CIVIL_110_3, RULE_CIVIL_111_1, RULE_CIVIL_114_1, RULE_CIVIL_140,
  RULE_CIVIL_141, RULE_CIVIL_141_RESTITUTION, RULE_CIVIL_142] ++ origins.map exercise

end LexKernel.Laws.Statutes.CivilCode
