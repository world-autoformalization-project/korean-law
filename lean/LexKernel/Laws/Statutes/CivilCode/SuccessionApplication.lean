import LexKernel.Laws.PriorApplication
import LexKernel.Laws.Statutes.CivilCode.Succession
import LexKernel.Laws.Statutes.CivilCode.Slots

namespace LexKernel.Laws.Statutes.CivilCode.SuccessionApplication

private def loss : 규범 where
  id := "RULE-CIVIL-ADD-21454-2"
  title := "시행 전 개시된 상속에 대한 상속권 상실 관련 개정규정의 적용"
  source := CIVIL_ADD_21454_2
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  pre := PriorApplication.before CIVIL_ADD_21454_2 "civilLossConductDate" 그리고 .slot lossConduct
  primary := Concepts.priorLossApplies.template
  interpretiveCommitments := [
    { phrase := "제1001조 및 제1010조", choice := "시행 전에 개시된 상속 중 제1004조의2 관련 부분에 한정"
      rationale := "시행 후 개시 사건은 본문 경로가 처리하며 제1008조 단서와 다른 대습 사유를 포함하지 않음" },
    { phrase := "해당하는 행위", choice := "해당 피대습자가 실제로 한 행위의 일자와 각 호 해당성에 관한 법률상 평가를 독립적으로 확인"
      rationale := "행위 일자로 법률상 평가를 대체하거나 행위가 각 호에 해당한다는 이유만으로 상속권 상실을 추론하지 않음" }]

private def prior : PriorApplication where
  event := "successionOpeningDate"
  earliest := ⟨2024,4,25⟩
  authority := loss

def applicability := prior.select.rule

private def separate := some "본문의 일반 경로와 부칙 제2조가 적용되는 시행 전 상속의 경로를 구분함"

private def rankPath := prior.select.extend { RULE_CIVIL_1001 with
  id := "RULE-CIVIL-1001-LOSS-PRIOR"
  title := "부칙에 따라 상속권 상실자의 순위를 갈음하는 직계비속"
  coupledArticleJustification := separate
  primary := Concepts.priorLossTakesRank.template
  interpretiveCommitments := [
    { phrase := "제1004조의2", choice := "적용례와 해당 사람의 상속권 상실을 모두 요구"
      rationale := "선사망과 제1004조 결격은 이 적용례의 요건에 갈음하지 못함" }] }
  (some (predecessorQualified 그리고
    qualified "predecessorLostRight1004_2" "제1004조의2에 따라 상속인이 되지 못함" 그리고
    .cmp .ge (.count substitutes.id ["descendant"]) (.const 1)))

def substitution := rankPath.rule

private def limitPath := rankPath.extend { RULE_CIVIL_1010_1 with
  id := "RULE-CIVIL-1010-1-LOSS-PRIOR"
  title := "시행 전 개시된 상속에서 상속권 상실자의 몫에 의한 배분"
  coupledArticleJustification := separate
  primary := Concepts.priorLossWithinShare.template }
  none [applicability.id]

def limit := limitPath.rule

def soleShare := (limitPath.extend { RULE_CIVIL_1010_1_SOLE with
  id := "RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR"
  title := "시행 전 상속에서 단독으로 대습하는 직계비속의 몫"
  primary := Concepts.priorLossSole.template }
  (some soleMembership)).rule

def shared := (limitPath.extend { RULE_CIVIL_1010_2 with
  id := "RULE-CIVIL-1010-2-LOSS-PRIOR"
  title := "시행 전 상속에서 상속권 상실자의 직계비속 사이의 배분"
  coupledArticleJustification := separate
  primary := Concepts.priorLossSeveral.template
  interpretiveCommitments := [
    { phrase := "직계비속이 수인", choice := "상실자의 직계비속만 확인된 가지 안에서 균분"
      rationale := "배우자 자격은 이 적용례에서 추론하지 않고 배우자를 포함한 명부의 계산은 유보" }] }
  (some (.cmp .ge (.count substitutes.id ["descendant"]) (.const 2) 그리고
    .cmp .eq (.count substitutes.id ["spouse"]) (.const 0)))
  [RULE_CIVIL_1009_1.id]).rule

def rules := [applicability,substitution,limit,soleShare,shared]

end LexKernel.Laws.Statutes.CivilCode.SuccessionApplication
