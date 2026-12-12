import LexKernel.Laws.Statutes.CivilCode.SuccessionSources

namespace LexKernel.Laws.Statutes.CivilCode

private def qualified (key label : String) : ConditionExpr :=
  .fact key label (some .highProbability) (some "heir") (some .constitutive)

private def opened : ConditionExpr :=
  .temporal (.window "successionOpeningDate" "successionOpeningDate" 0 0)

private def coheirs : RosterSpec where
  id := "civilCoheirs"
  classes := ["peer","spouse"]
  unique := ["spouse"]

private def substitutes : RosterSpec where
  id := "civilSubstitutes"
  classes := ["descendant","spouse"]
  unique := ["spouse"]

private def spouseWeights (peer : String) : List (String × Nat) :=
  [(peer,2),("spouse",3)]

private def sameRank : ConditionExpr :=
  qualified "coheirsSameRank" "명단의 공동상속인이 동순위임"

private def linealPeers : ConditionExpr :=
  let descendants := qualified "peersAreDescendants" "비배우자 전원이 피상속인의 직계비속"
  let ascendants := qualified "peersAreAscendants" "비배우자 전원이 피상속인의 직계존속"
  (descendants 또는 ascendants) 그리고 .neg (descendants 그리고 ascendants)

def RULE_CIVIL_1009_1 : 규범 where
  id := "RULE-CIVIL-1009-1"
  title := "배우자 가산이 없는 동순위 공동상속인의 균분"
  source := CIVIL_ART_1009_1
  anchor := "successionOpeningDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  roster := some {coheirs with weights := [("peer",1),("spouse",1)]}
  pre := opened 그리고 sameRank 그리고
    .cmp .ge (.count coheirs.id ["peer"]) (.const 2) 그리고
    .cmp .eq (.count coheirs.id ["spouse"]) (.const 0)
  primary := .institution "equal_statutory_shares" ["estate"]
  interpretiveCommitments := [
    { phrase := "균분", choice := "배우자 없는 명단에서 비배우자 각자의 가중치를 1로 둠"
      rationale := "배우자가 함께 상속하는 경우 제2항에서 비배우자의 균분과 배우자 가산을 함께 산출" }]

def RULE_CIVIL_1009_2 : 규범 where
  id := "RULE-CIVIL-1009-2"
  title := "직계비속 또는 직계존속과 공동상속하는 배우자의 가산"
  source := CIVIL_ART_1009_2
  anchor := "successionOpeningDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  roster := some {coheirs with weights := spouseWeights "peer"}
  pre := opened 그리고 sameRank 그리고
    linealPeers 그리고
    .cmp .ge (.count coheirs.id ["peer"]) (.const 1) 그리고
    .cmp .ge (.count coheirs.id ["spouse"]) (.const 1)
  primary := .institution "statutory_shares_with_spouse" ["estate"]
  references := [RULE_CIVIL_1009_1.id]
  interpretiveCommitments := [
    { phrase := "공동으로 상속", choice := "비배우자의 직계비속·직계존속 두 분류 중 정확히 하나만 성립해야 함"
      rationale := "같은 명단을 직계비속과 직계존속 양쪽으로 입력한 경우 지분 산출을 막음" },
    { phrase := "5할을 가산", choice := "직계혈족 한 사람의 가중치 2에 대해 배우자 한 사람의 가중치 3"
      rationale := "균분의 기준을 유지하면서 분모를 전체 가중치 합으로 두어 절사 없이 지분을 표시" }]

private def predecessorQualified : ConditionExpr :=
  opened 그리고
  (qualified "wouldInheritAsDescendant" "피상속인의 직계비속으로서 상속할 사람이었음" 또는
   qualified "wouldInheritAsSibling" "피상속인의 형제자매로서 상속할 사람이었음") 그리고
  qualified "substitutesSameBranch" "명단이 해당 피대습자 한 사람의 직계비속과 배우자에 한정됨"

private def predeceased : ConditionExpr :=
  .temporal (.nextDay ["predecessorDeathDate"] (some "successionOpeningDate")) 또는
  (.temporal (.onOrBefore "predecessorDeathDate" "successionOpeningDate") 그리고
   .temporal (.onOrBefore "successionOpeningDate" "predecessorDeathDate") 그리고
   qualified "predecessorDiedEarlierSameDay" "같은 날 피대습자가 상속개시보다 먼저 사망했음")

private def substitution : Judgment :=
  .institution "descendants_take_predecessor_rank" ["civilSubstitutes","predecessor"]

private def spouseEligible : Judgment :=
  .institution "predeceased_spouse_substitutes" ["civilSubstitutes","predecessor"]

private def branchLimit : Judgment :=
  .institution "limited_to_predecessor_share" ["civilSubstitutes","predecessor"]

def RULE_CIVIL_1001 : 규범 where
  id := "RULE-CIVIL-1001"
  title := "상속할 직계비속 또는 형제자매의 순위를 갈음하는 직계비속"
  source := CIVIL_ART_1001
  anchor := "successionOpeningDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  roster := some substitutes
  pre := predecessorQualified 그리고
    (predeceased 또는
     qualified "predecessorDisqualified1004" "제1004조에 따른 상속결격" 또는
     qualified "predecessorLostRight1004_2" "제1004조의2에 따라 상속인이 되지 못함") 그리고
    .cmp .ge (.count substitutes.id ["descendant"]) (.const 1)
  primary := substitution
  interpretiveCommitments := [
    { phrase := "상속개시전에", choice := "사망일이 앞서거나 같은 날 선사망이 확인된 경우에 인정"
      rationale := "같은 날 발생한 두 사건의 선후가 미정이면 일자만으로 판단하지 않음" },
    { phrase := "상속인이 될", choice := "순위, 결격과 상속권 상실은 별도 확인한 사실로 받음"
      rationale := "친족 명칭만으로 순위나 자격을 추론하지 않고 포기를 결격과 구분" }]

def RULE_CIVIL_1003_2 : 규범 where
  id := "RULE-CIVIL-1003-2"
  title := "상속개시 전 사망한 피대습자의 배우자 자격"
  source := CIVIL_ART_1003_2
  anchor := "successionOpeningDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  roster := some substitutes
  pre := predecessorQualified 그리고 predeceased 그리고
    .cmp .ge (.count substitutes.id ["spouse"]) (.const 1)
  primary := spouseEligible
  references := [RULE_CIVIL_1001.id]
  interpretiveCommitments := [
    { phrase := "상속개시전에 사망한 사람의 배우자", choice := "선사망을 확인한 경우에만 해당 배우자의 대습 자격을 인정"
      rationale := "직계비속 유무와 관계없이 공통되는 자격만 도출하며 결격이나 상속권 상실만으로 인정하지 않음" }]

private def firstParagraphPaths := some
  "제1항의 공통 배분 기준과 배우자가 없는 단독 직계비속의 구체적 지분을 분리하여 제2항의 공동 배분과 중복되지 않게 함"

def RULE_CIVIL_1010_1 : 규범 where
  id := "RULE-CIVIL-1010-1"
  title := "피대습자 몫을 기준으로 하는 대습상속분"
  source := CIVIL_ART_1010_1
  coupledArticleJustification := firstParagraphPaths
  anchor := "successionOpeningDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  pre := 판단 substitution
  primary := branchLimit
  references := [RULE_CIVIL_1001.id]
  interpretiveCommitments := [
    { phrase := "사람의 상속분에 의한다", choice := "해당 피대습자의 상속분을 배분 기준으로 지정"
      rationale := "다른 피대습자의 몫과 상속재산 전체를 이 명단의 분모에 포함하지 않음" }]

def RULE_CIVIL_1010_1_SOLE : 규범 where
  id := "RULE-CIVIL-1010-1-SOLE"
  title := "배우자 없이 단독으로 대습하는 직계비속의 몫"
  source := CIVIL_ART_1010_1
  coupledArticleJustification := firstParagraphPaths
  anchor := "successionOpeningDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  roster := some {substitutes with weights := [("descendant",1),("spouse",1)]}
  pre := .supportedBy RULE_CIVIL_1010_1.id branchLimit 그리고
    .cmp .eq (.count substitutes.id ["descendant"]) (.const 1) 그리고
    .cmp .eq (.count substitutes.id ["spouse"]) (.const 0)
  primary := .institution "sole_descendant_takes_predecessor_share" ["civilSubstitutes","predecessor"]
  references := [RULE_CIVIL_1010_1.id]
  interpretiveCommitments := [
    { phrase := "사람의 상속분에 의한다", choice := "적격 배우자 없이 직계비속 한 명만 확인되면 피대습자 몫의 전부를 표시"
      rationale := "단독 대습의 분모는 해당 가지이며 상속재산 전체의 지분은 별도 계산" }]

def RULE_CIVIL_1010_2 : 규범 where
  id := "RULE-CIVIL-1010-2"
  title := "피대습자의 몫 안에서 직계비속 또는 배우자의 대습상속분"
  source := CIVIL_ART_1010_2
  anchor := "successionOpeningDate"
  regime := .civilFlexible
  category := .constitutive
  proponent := "heir"
  roster := some {substitutes with weights := spouseWeights "descendant"}
  pre := (판단 branchLimit 그리고
    .cmp .ge (.count substitutes.id ["descendant"]) (.const 2) 그리고
    (.cmp .eq (.count substitutes.id ["spouse"]) (.const 0) 또는 predeceased)) 또는
    판단 spouseEligible
  primary := .institution "relative_shares_within_predecessor_share" ["civilSubstitutes","predecessor"]
  references := [RULE_CIVIL_1010_1.id,RULE_CIVIL_1003_2.id,RULE_CIVIL_1009_1.id,RULE_CIVIL_1009_2.id]
  interpretiveCommitments := [
    { phrase := "제1009조에 의하여", choice := "직계비속에게 균분하고 공동상속하는 배우자에게 5할 가산"
      rationale := "제1009조와 같은 비율을 피대습자 한 사람의 몫에만 적용하고 전체 재산 지분으로 환산하지 않음" },
    { phrase := "제1003조제2항의 경우에도 또한 같다", choice := "배우자 경로는 직계비속의 수와 무관하게 적용"
      rationale := "배우자와 직계비속 한 명의 공동상속 및 배우자 단독상속을 모두 포함" }]

def successionRules := [
  RULE_CIVIL_1001, RULE_CIVIL_1003_2, RULE_CIVIL_1009_1, RULE_CIVIL_1009_2,
  RULE_CIVIL_1010_1, RULE_CIVIL_1010_1_SOLE, RULE_CIVIL_1010_2]

end LexKernel.Laws.Statutes.CivilCode
