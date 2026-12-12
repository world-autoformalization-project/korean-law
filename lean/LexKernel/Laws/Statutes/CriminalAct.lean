import LexKernel.Laws.Statutes.CriminalAct.Slots

namespace LexKernel.Laws.Statutes.CriminalAct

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
  pre := .cmp (u := .scalar) .lt (.input "completedAgeAtActYears") (.const 14)
  primary := noPunishment
  additional := [.institution "under_criminal_age" ["defendant","chargedAct"]]
  interpretiveCommitments := [
    { phrase := "14세되지 아니한", choice := "행위 당시의 만 나이를 정수로 입력"
      rationale := "심리 시점의 나이와 구별하며 생년월일 계산은 외부에서 수행" }]

private def unaware : ConditionExpr :=
  .fact "criminalElementUnawarenessFound" "죄의 성립요소인 사실의 인식 결여가 확인됨"
    none (some "$proponent")

private def specialProvision : ConditionExpr :=
  .fact "criminalSpecialProvisionApplies" "해당 행위에 적용되는 특별한 처벌 규정이 법률에 있음"
    none (some "$proponent")

def RULE_CA_13 : 규범 where
  id := "RULE-CA-13"
  title := "성립요소인 사실을 인식하지 못한 행위의 불처벌"
  source := ⟨"CA-ART-13", "제13조(고의)", ⟨2021, 12, 9⟩, none,
    "452d65b83bef678ed16a73b4fc30b3df61e611cc0d096d22124711adc955409f"⟩
  anchor := "criminalActDate"
  regime := .criminalStrict
  proponent := "court"
  pre := unaware 그리고 .neg specialProvision
  primary := noPunishment
  interpretiveCommitments := [
    { phrase := "인식하지 못한", choice := "인식 결여가 확인된 경우만 입력"
      rationale := "인식의 증명이 부족하다는 이유로 인식 결여를 확정하지 않음" },
    { phrase := "다만, 법률에 특별한 규정이 있는 경우", choice := "적용 가능한 특별규정이 없음을 요건에서 확인"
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
  pre := unaware 그리고 .slot neglectCause 그리고 specialProvision
  primary := .institution "negligence_special_basis" ["defendant","chargedAct"]
  interpretiveCommitments := [
    { phrase := "주의(注意)를 게을리하여", choice := "주의 해태와 불인식의 인과관계를 검사 부담의 단일 슬롯으로 둠"
      rationale := "공소사실의 일부로 심리하는 경우를 상정하고 구체적 주의 기준은 열어 둠"
      status := .openForPlane2 },
    { phrase := "경우에만", choice := "해당 과실행위에 대한 특별규정 요건의 충족까지만 판단"
      rationale := "다른 구성요건과 위법성 및 책임은 별도 검토 대상임" }]

def RULE_CA_21_1 : 규범 where
  id := "RULE-CA-21-1"
  title := "자기 또는 타인의 법익을 위한 정당방위"
  source := ⟨"CA-ART-21-1", "제21조 제1항", ⟨2021, 12, 9⟩, none,
    "c1c3ebff85a8f099cdebc1de52f801ddf70280b1d5772a9b8bf471ffdf105734"⟩
  anchor := "criminalActDate"
  regime := .criminalStrict
  proponent := "court"
  pre := .slot presentAttack 그리고 .slot unlawfulAttack 그리고
    (.fact "defendedOwnInterest" "자기의 법익을 방위하기 위한 행위" none (some "court") 또는
      .fact "defendedAnotherInterest" "타인의 법익을 방위하기 위한 행위" none (some "court")) 그리고
    .slot reasonableDefense
  primary := noPunishment
  additional := [.institution "justified_defense" ["defendant","chargedAct"]]
  interpretiveCommitments := [
    { phrase := "현재의 부당한 침해", choice := "현재성과 부당성을 별개로 판단"
      rationale := "한 쟁점의 판단만으로 다른 쟁점을 확정하지 않음"
      status := .openForPlane2 },
    { phrase := "상당한 이유", choice := "법원의 외부 평가를 사용하고 세 슬롯은 모든 등급의 확정 입력을 수용"
      rationale := "최저 입력 등급은 기술적 하한이며 법정 증명도나 피고인의 증명책임을 정하지 않음"
      status := .openForPlane2 }]

def statute : StatutePackage where
  lawPath := "statutes/criminal_act"
  title := "형법"
  statuteId := "KR-LAW-CRIMINAL-ACT"
  inputs := [.nonnegative "CA-IC-NONNEGATIVE-AGE" ["completedAgeAtActYears"]]
  rules := [RULE_CA_9, RULE_CA_13, RULE_CA_14, RULE_CA_21_1]

end LexKernel.Laws.Statutes.CriminalAct
