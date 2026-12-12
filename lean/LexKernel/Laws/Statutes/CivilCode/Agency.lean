import LexKernel.Laws.Statutes.CivilCode.CancellationSources
import LexKernel.Laws.Statutes.CivilCode.Slots

namespace LexKernel.Laws.Statutes.CivilCode

def asserted (key label : String) : ConditionExpr :=
  .fact key label (some .highProbability) (some "canceller") (some .constitutive)

def authorizedAgent : ConditionExpr :=
  asserted "cancellerIsAgent" "해당 표의자의 대리인" 그리고 .slot authorityScope

def noticeReceived : Judgment :=
  .institution "cancellation_notice_received" ["canceller","counterparty","civilAct"]

def representedNotice : Judgment :=
  .institution "cancellation_notice_attributed_to_principal" ["declarant","counterparty","civilAct"]

def RULE_CIVIL_114_1 : 규범 where
  id := "RULE-CIVIL-114-1"
  title := "대리인의 취소 의사표시가 직접 본인에게 미치는 효과"
  source := CIVIL_ART_114_1
  regime := .civilFlexible
  category := .constitutive
  proponent := "canceller"
  anchor := "cancellationReceiptDate"
  pre := authorizedAgent 그리고
    asserted "cancellationDisclosedPrincipal" "본인을 위한 취소임을 표시함" 그리고 판단 noticeReceived
  primary := representedNotice
  interpretiveCommitments := [
    { phrase := "직접 본인에게", choice := "도달한 대리인의 취소 의사표시를 표의자 본인에게 귀속"
      rationale := "귀속과 본래의 취소원인 및 취소권 존속을 구별하고 현명한 능동대리만 심사" }]

end LexKernel.Laws.Statutes.CivilCode
