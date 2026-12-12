import LexKernel.Laws.Statutes.CivilCode.Agency

namespace LexKernel.Laws.Statutes.CivilCode

private def mistakeGround : Judgment := .institution "voidable_for_mistake" ["civilAct"]
private def inducedGround : Judgment := .institution "voidable_for_fraud_or_duress" ["civilAct"]
private def thirdPartyCondition : Judgment :=
  .institution "third_party_inducement_restriction_cleared" ["counterparty","civilAct"]
private def cancellationPower : Judgment :=
  .position (.power "canceller" "counterparty" {id := "cancel_civil_act"})
private def cancelled : Judgment :=
  .institution "civil_act_cancelled" ["declarant","counterparty","civilAct"]

private def thirdPartyInduced := asserted "thirdPartyInduced" "제삼자가 해당 사기나 강박을 행함"

def RULE_CIVIL_109_1 : 규범 where
  id := "RULE-CIVIL-109-1"
  title := "중요부분의 착오와 중과실 제한"
  source := CIVIL_ART_109_1
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "civilActDate"
  pre := .slot materialMistake 그리고 .neg (.slot grossNegligence)
  primary := mistakeGround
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
    (asserted "counterpartyKnewInducement" "상대방이 해당 사기나 강박을 알았음" 또는 .slot couldKnow)
  primary := thirdPartyCondition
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
  pre := (.slot inducedByFraud 또는 .slot inducedByDuress) 그리고
    판단 thirdPartyCondition
  primary := inducedGround
  interpretiveCommitments := [
    { phrase := "사기나 강박", choice := "상대방 있는 의사표시 한 건과 원인 제공자 한 명을 심사"
      rationale := "행위자가 제삼자인 경우 제2항의 판단 없이는 취소원인을 확정하지 않음" }]

private def actingPersonally :=
  asserted "cancellerIsDeclarant" "해당 표의자 본인" 또는
  asserted "cancellerIsSuccessor" "해당 표의자의 승계인"

def RULE_CIVIL_140 : 규범 where
  id := "RULE-CIVIL-140"
  title := "착오·사기·강박을 이유로 한 취소권자"
  source := CIVIL_ART_140
  regime := .civilFlexible
  category := .competence
  proponent := "canceller"
  anchor := "civilActDate"
  pre := (판단 mistakeGround 또는 판단 inducedGround) 그리고
    (actingPersonally 또는 authorizedAgent) 그리고
    asserted "cancellationPowerPreserved" "추인·기간 경과 등으로 인한 취소권 소멸 없음" 그리고
    .temporal (.window "civilActDate" "civilActDate" 0 0)
  primary := cancellationPower
  interpretiveCommitments := [
    { phrase := "취소할 수 있는 법률행위", choice := "기준일까지 행해진 행위에 관하여 행사 직전의 권능을 검사"
      rationale := "제한능력을 독립 원인으로 삼지 않고 추인과 취소권 기간은 별도 확인을 요구" }]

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

def RULE_CIVIL_142 : 규범 where
  id := "RULE-CIVIL-142"
  title := "확정된 상대방에 대한 취소권 행사"
  source := CIVIL_ART_142
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "cancellationReceiptDate"
  pre := .supportedBy RULE_CIVIL_140.id cancellationPower 그리고
    asserted "civilCounterpartyDetermined" "법률행위의 상대방이 확정됨" 그리고
    ((actingPersonally 그리고 판단 noticeReceived) 또는 판단 representedNotice) 그리고
    .temporal (.onOrBefore "civilActDate" "cancellationReceiptDate")
  primary := cancelled
  interpretiveCommitments := [
    { phrase := "상대방이 확정한 경우", choice := "확정된 상대방에게 원행위일 이후 도달한 포괄적 취소만 심사"
      rationale := "같은 날의 선후는 일 단위에서 구별하지 않으며 상대방 미확정 경로는 범위 밖" }]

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
  pre := 판단 cancelled
  primary := .validity "civil_act_between_parties" .void
  scopedEffect := some {
    persons := ["declarant","counterparty"]
    objectId := "civilAct"
    jurisdiction := "KR"
    beginsEvent := "civilActDate"
    occursEvent := "cancellationReceiptDate" }
  additional := [.institution "civil_act_void_from_inception" ["declarant","counterparty","civilAct"]]
  fiction := some "취소된 행위의 당사자 사이에서 원행위 시점부터 무효로 봄"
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
  pre := 판단 cancelled 그리고
    .fact "declarantHadLimitedCapacity" "원행위 당시 표의자가 제한능력자였음"
      (some .highProbability) (some "counterparty") (some .constitutive) 그리고
    .fact "declarantReceivedBenefit" "해당 행위로 표의자가 상대방으로부터 이익을 받음"
      (some .highProbability) (some "counterparty") (some .constitutive) 그리고
    .slot retainedBenefit
  primary := .position (.duty "declarant" "counterparty" {id := "restore_only_retained_benefit"})
  interpretiveCommitments := [
    { phrase := "이익이 현존하는 한도", choice := "상환을 구하는 상대방이 요건을 증명하면 현존이익 한도 내의 상환의무만 도출"
      rationale := "제한능력자인 원행위자와 취소권 행사자를 구별하고 현존이익의 가액은 산정하지 않음" }]

private def protection (ground : Judgment) (goodFaith : Slot) : ConditionExpr :=
  판단 cancelled 그리고 판단 ground 그리고 .slot protectedThirdParty 그리고 .slot goodFaith

private def immunity (action : String) : Judgment :=
  .position (.immunity "thirdParty" "canceller" {id := action})

private def protectionChoice : Commitment :=
  { phrase := "선의의 제삼자", choice := "보호를 구하는 제삼자가 해당성과 선의를 증명하는 모형"
    rationale := "상대방의 인식과 별개로 해당 취소원인에 대한 선의를 심사하고 대항 제한만 도출" }

def RULE_CIVIL_109_2 : 규범 where
  id := "RULE-CIVIL-109-2"
  title := "착오 취소에 대한 선의의 제삼자 보호"
  source := CIVIL_ART_109_2
  regime := .civilFlexible
  category := .competence
  proponent := "thirdParty"
  anchor := "cancellationReceiptDate"
  pre := protection mistakeGround mistakeGoodFaith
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
  pre := protection inducedGround inducementGoodFaith
  primary := immunity "assert_inducement_cancellation"
  interpretiveCommitments := [protectionChoice]

def cancellationRules := [
  RULE_CIVIL_109_1, RULE_CIVIL_109_2, RULE_CIVIL_110_1, RULE_CIVIL_110_2,
  RULE_CIVIL_110_3, RULE_CIVIL_111_1, RULE_CIVIL_114_1, RULE_CIVIL_140,
  RULE_CIVIL_141, RULE_CIVIL_141_RESTITUTION, RULE_CIVIL_142]

end LexKernel.Laws.Statutes.CivilCode
