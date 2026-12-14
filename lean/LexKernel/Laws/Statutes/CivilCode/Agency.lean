import LexKernel.Laws.Statutes.CivilCode.Concepts
import LexKernel.Laws.Statutes.CivilCode.CancellationSources
import LexKernel.Laws.Statutes.CivilCode.Slots

namespace LexKernel.Laws.Statutes.CivilCode

def asserted (key label : String) : ConditionExpr :=
  .fact key label (some .highProbability) (some "canceller") (some .constitutive)

private def originalParty := asserted "cancellerIsDeclarant" "이번 표시에 표의자 본인 자격으로 행위"
private def successorParty := asserted "cancellerIsSuccessor" "이번 표시에 승계인 자격으로 행위"
private def agentParty := asserted "cancellerIsAgent" "이번 표시에 표의자의 대리인 자격으로 행위"

def actingPersonally : ConditionExpr :=
  .neg agentParty 그리고 ((originalParty 그리고 .neg successorParty) 또는
    (successorParty 그리고 .neg originalParty))

def authorizedAgent : ConditionExpr :=
  agentParty 그리고 .neg originalParty 그리고 .neg successorParty 그리고
    .slot agencyBasis 그리고 .slot authorityScope

def noticeReceived : Judgment :=
  Concepts.noticeReceived.template

def representedNotice : Judgment :=
  Concepts.representedNotice.template

def RULE_CIVIL_114_1 : 규범 where
  id := "RULE-CIVIL-114-1"
  title := "대리인의 취소 의사표시가 직접 본인에게 미치는 효과"
  source := CIVIL_ART_114_1
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "cancellationReceiptDate"
  pre := authorizedAgent 그리고
    asserted "cancellationDisclosedPrincipal" "본인을 위한 취소임을 표시함" 그리고
    .supportedBy "RULE-CIVIL-111-1" noticeReceived
  references := ["RULE-CIVIL-111-1"]
  primary := representedNotice
  interpretiveCommitments := [
    { phrase := "권한내에서", choice := "취소권 행사자가 대리의 근거 사실을 증명하고 이 취소가 권한 범위에 드는지는 별도로 평가"
      rationale := "대리인으로 행위한 사실이나 권한 수여 사실만으로 해당 취소의 권한을 확정하지 않음" },
    { phrase := "직접 본인에게", choice := "도달한 대리인의 취소 의사표시를 표의자 본인에게 귀속"
      rationale := "귀속과 본래의 취소원인 및 취소권 존속을 구별하고 현명한 능동대리만 심사" }]

end LexKernel.Laws.Statutes.CivilCode
