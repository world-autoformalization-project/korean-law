import LexKernel.Laws.Statutes.CivilCode.KinshipSources
import LexKernel.NormativeIR.PathQuery

namespace LexKernel.Laws.Statutes.CivilCode.Kinship

/-- A directed edge is one admitted legal parent-child link, child first. -/
def parents : Reachability.Projection := ⟨"civilParent"⟩

private def ascendant := parents.test .forward "상대방이 자기의 직계존속"
private def descendant := parents.test .reverse "상대방이 자기의 직계비속"
private def common := parents.test .common "자기와 상대방에게 공통의 직계존속이 있음"
private def blood : Judgment := .institution "blood_relative" ["self","relative"]
private def degreeEq (n : ValueExpr .scalar) : ConditionExpr := .cmp .eq (.input "bloodDegree") n

def RULE_CIVIL_768 : 규범 where
  id := "RULE-CIVIL-768"
  title := "직계 또는 방계 혈족의 성립"
  source := CIVIL_ART_768
  regime := .civilFlexible
  category := .constitutive
  proponent := "self"
  pre := ascendant 또는 descendant 또는 common
  primary := blood
  interpretiveCommitments := [
    { phrase := "직계존속과 직계비속", choice := "기준일에 인정된 자녀에서 부모로의 관계를 한 세대 이상 따라감"
      rationale := "관계의 성립 자체를 별도로 확인하고 자기 자신을 제외함" },
    { phrase := "형제자매", choice := "부모 한 명 이상을 공유하면 형제자매이고 비직계 두 사람이 직계존속을 공유하면 방계로 봄"
      rationale := "공통 직계존속에서 두 갈래로 이어지는 경로로 형제자매와 양쪽의 직계비속을 포괄함" }]

def RULE_CIVIL_770_1 : 규범 where
  id := "RULE-CIVIL-770-1"
  title := "직계혈족의 촌수 확인"
  source := CIVIL_ART_770_1
  regime := .civilFlexible
  category := .constitutive
  proponent := "self"
  pre := 판단 blood 그리고
    ((ascendant 그리고 degreeEq (parents.distance .forwardDistance)) 또는
     (descendant 그리고 degreeEq (parents.distance .reverseDistance)))
  primary := .institution "lineal_degree_matches" ["self","relative","bloodDegree"]
  references := [RULE_CIVIL_768.id]
  interpretiveCommitments := [
    { phrase := "그 세수를 정한다", choice := "직계 경로에서 부모와 자녀 사이를 1로 세고 최단 세수와 제시된 촌수를 비교함"
      rationale := "경로가 여럿이면 가장 가까운 관계 한 건만 확인함" }]

def RULE_CIVIL_770_2 : 규범 where
  id := "RULE-CIVIL-770-2"
  title := "방계혈족의 촌수 확인"
  source := CIVIL_ART_770_2
  regime := .civilFlexible
  category := .constitutive
  proponent := "self"
  pre := 판단 blood 그리고 .neg (ascendant 또는 descendant) 그리고 common 그리고
    degreeEq (.add (parents.distance .firstLeg) (parents.distance .secondLeg))
  primary := .institution "collateral_degree_matches" ["self","relative","bloodDegree"]
  references := [RULE_CIVIL_768.id]
  interpretiveCommitments := [
    { phrase := "방계혈족", choice := "두 사람 사이에 직계 경로가 없을 때에만 공통 직계존속을 거친 경로를 사용함"
      rationale := "직계 관계에서 그보다 윗세대도 공유하는 경우의 중복을 막음" },
    { phrase := "통산하여", choice := "하나의 공통 직계존속까지 양쪽 세수를 더하고 가장 작은 합과 제시된 촌수를 비교함"
      rationale := "공통 직계존속별 합을 구분하고 여러 경로의 세수를 중복하여 합산하지 않음" }]

def rules := [RULE_CIVIL_768,RULE_CIVIL_770_1,RULE_CIVIL_770_2]

end LexKernel.Laws.Statutes.CivilCode.Kinship
