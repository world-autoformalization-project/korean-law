import LexKernel.Laws.Statutes.CriminalAct.Concepts
import LexKernel.Laws.Statutes.CriminalAct.Slots

namespace LexKernel.Laws.Statutes.CriminalAct

private def actDated : ConditionExpr :=
  .temporal (.dayLE (.event "criminalActDate") .asOf)

private def noPunishment : Judgment :=
  .position (.duty "court" "defendant" { id := "punish_charged_act", refrain := true })

def RULE_CA_9 : 규범 where
  id := "RULE-CA-9"
  title := "형사미성년자의 행위에 대한 불처벌"
  source := ⟨"CA-ART-9", "제9조(형사미성년자)", ⟨2021, 12, 9⟩, none,
    "c4b23e823abe705038ad1839052176638f460f3f410ebe855987e3935b55d548"⟩
  anchor := "criminalActDate"
  regime := .criminalStrict
  proponent := "court"
  pre := actDated 그리고 .cmp (u := .scalar) .lt (.input "completedAgeAtActYears") (.const 14)
  primary := noPunishment
  additional := [Concepts.underCriminalAge.template]
  interpretiveCommitments := [
    { phrase := "14세되지 아니한", choice := "기준일까지 발생한 해당 행위 당시 피고인의 만 나이를 정수로 입력"
      rationale := "심리 시점의 나이와 구별하며 생년월일 계산은 외부에서 수행" }]

private def unaware : ConditionExpr :=
  .fact "criminalElementUnawarenessFound" "해당 피고인이 이 행위에서 해당 성립요소인 사실을 인식하지 못했음이 확인됨"
    none (some "$proponent")

private def exceptionApplies := 판단 Concepts.unawarenessException.template

def RULE_CA_13 : 규범 where
  id := "RULE-CA-13"
  title := "성립요소인 사실을 인식하지 못한 행위의 불처벌"
  source := ⟨"CA-ART-13", "제13조(고의)", ⟨2021, 12, 9⟩, none,
    "452d65b83bef678ed16a73b4fc30b3df61e611cc0d096d22124711adc955409f"⟩
  anchor := "criminalActDate"
  regime := .criminalStrict
  proponent := "court"
  pre := actDated 그리고 unaware 그리고 .neg exceptionApplies
  primary := noPunishment
  interpretiveCommitments := [
    { phrase := "인식하지 못한", choice := "인식 결여가 확인된 경우만 입력"
      rationale := "인식의 증명이 부족하다는 이유로 인식 결여를 확정하지 않음" },
    { phrase := "다만, 법률에 특별한 규정이 있는 경우", choice := "해당 성립요소에 대한 불인식에도 적용하는 예외가 없다는 외부 법률평가를 요구"
      rationale := "민사 절차의 단서 종결로 법률 검토의 누락을 보충하지 않음" }]

def RULE_CA_14 : 규범 where
  id := "RULE-CA-14"
  title := "과실에 의한 불인식과 특별규정 요건의 충족"
  source := ⟨"CA-ART-14", "제14조(과실)", ⟨2021, 12, 9⟩, none,
    "03da1758faa4e33d3bdfe9d098cb865190f7a154350ef324bc4e035c2abb66b1"⟩
  anchor := "criminalActDate"
  regime := .criminalStrict
  category := .constitutive
  proponent := "prosecutor"
  pre := actDated 그리고 unaware 그리고 (.both (.slot neglectCauseFacts) (.slot neglectCause)) 그리고
    exceptionApplies 그리고 판단 Concepts.negligenceProvision.template
  references := [RULE_CA_13.id]
  primary := Concepts.negligenceBasis.template
  interpretiveCommitments := [
    { phrase := "주의(注意)를 게을리하여", choice := "주의 해태와 불인식의 인과관계를 검사 부담의 단일 슬롯으로 둠"
      rationale := "공소사실의 일부로 심리하는 경우를 상정하고 구체적 주의 기준은 열어 둠"
      status := .openForPlane2 },
    { phrase := "경우에만", choice := "불인식 예외와 이 과실행위를 처벌하는 특별규정의 적용을 각각 확인"
      rationale := "일반적 예외 판단만으로 과실처벌 규정을 추론하지 않으며 다른 구성요건과 위법성 및 책임도 별도 검토함" }]

def RULE_CA_21_1 : 규범 where
  id := "RULE-CA-21-1"
  title := "자기 또는 타인의 법익을 위한 정당방위"
  source := ⟨"CA-ART-21-1", "제21조 제1항", ⟨2021, 12, 9⟩, none,
    "c1c3ebff85a8f099cdebc1de52f801ddf70280b1d5772a9b8bf471ffdf105734"⟩
  anchor := "criminalActDate"
  regime := .criminalStrict
  proponent := "court"
  pre := actDated 그리고 (.both (.slot presentAttackFacts) (.slot presentAttack)) 그리고 .slot unlawfulAttack 그리고
    (.fact "defendedOwnInterest" "해당 피고인이 자신의 법익을 방위하려고 한 행위" none (some "court") 또는
      .fact "defendedAnotherInterest" "해당 피고인이 타인의 법익을 방위하려고 한 행위" none (some "court")) 그리고
    .slot reasonableDefense
  primary := noPunishment
  additional := [Concepts.justifiedDefense.template]
  interpretiveCommitments := [
    { phrase := "현재의 부당한 침해", choice := "방위행위 당시 침해의 현재성은 시점에 관한 증거로 확인하고 같은 침해의 부당성은 근거와 이유가 있는 법률 판단으로 받음"
      rationale := "시점 확인만으로 부당성을 정하지 않으며 현재성의 최저 입력 등급은 법정 증명도나 피고인의 증명책임을 정하지 않음"
      status := .openForPlane2 },
    { phrase := "상당한 이유", choice := "해당 침해에 대한 이 방위행위의 상당한 이유를 별도의 근거와 이유가 있는 법률 판단으로 받음"
      rationale := "침해의 부당성이나 자료의 증명도만으로 방위행위의 상당성을 정하지 않음"
      status := .openForPlane2 }]

def statute : StatutePackage where
  lawPath := "statutes/criminal_act"
  title := "형법"
  statuteId := "KR-LAW-CRIMINAL-ACT"
  stipulable := [Concepts.unawarenessException.template,Concepts.negligenceProvision.template]
  inputs := [.retired "criminalSpecialProvisionApplies" ["ca_13_unawareness_exception","ca_14_negligence_penalty"],
    .nonnegative "CA-IC-NONNEGATIVE-AGE" ["completedAgeAtActYears"]]
  rules := [RULE_CA_9, RULE_CA_13, RULE_CA_14, RULE_CA_21_1]

end LexKernel.Laws.Statutes.CriminalAct
