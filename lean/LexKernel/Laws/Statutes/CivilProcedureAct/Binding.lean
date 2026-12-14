import LexKernel.Laws.Statutes.CivilProcedureAct.Persons

namespace LexKernel.Laws.Statutes.CivilProcedureAct

private def setOff := 사실 "civilSetOffIssue" "조회 대상은 상계를 주장한 청구의 성립 여부임"
private def raised : Money := .input "civilSetOffOpposedWon"
private def requested : Money := .input "civilSetOffQueryWon"

def RULE_CIVPROC_216_1 : 규범 where
  id := "RULE-CIVPROC-216-1"
  title := "확정판결의 주문에 포함된 판단"
  source := CIVPROC_ART_216_1
  coupledArticleJustification := some "주문 범위와 특정 후소 당사자에 대한 구속을 분리함"
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := finality 그리고 .neg setOff 그리고 .slot orderText 그리고 .slot operativePart
  primary := Concepts.operativeScope.template
  references := [RULE_CIVPROC_498.id]
  interpretiveCommitments := [
    {phrase := "주문에 포함된 것", choice := "주문 문언의 증명과 그 범위에 관한 법률 판단을 나누고 상계 판단은 제2항 경로로 별도 심사함"
     rationale := "이유에 언급되는 모든 사실에 효력을 확장하거나 상계의 한도를 우회하지 않음"
     status := .openForPlane2}]

def RULE_CIVPROC_216_2 : 규범 where
  id := "RULE-CIVPROC-216-2"
  title := "상계로 대항한 금액 한도 내의 기판력"
  source := CIVPROC_ART_216_2
  coupledArticleJustification := some "조회액 중 구속되는 액수와 조회액 전부의 포섭을 분리함"
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := finality 그리고 setOff 그리고
    사실 "civilSetOffDecided" "상계로 주장한 이 청구의 성립 여부를 실제로 판단함" 그리고
    .cmp .gt raised (.const 0) 그리고 .cmp .gt requested (.const 0)
  primary := Concepts.setOffScope.template
  outputs := [("civilSetOffCoveredWon",.least requested raised)]
  references := [RULE_CIVPROC_498.id]
  interpretiveCommitments := [
    {phrase := "대항한 액수에 한하여", choice := "상계 청구의 처음부터 산정한 조회액과 대항액 중 작은 원화 금액만 객관적으로 포섭함"
     rationale := "상계 주장이 인용되었는지와 청구의 성립 여부가 판단되었는지를 구분함"}]

def RULE_CIVPROC_216_2_FULL : 규범 where
  id := "RULE-CIVPROC-216-2-FULL"
  title := "상계 청구 조회액 전부에 관한 기판력의 객관적 범위"
  source := CIVPROC_ART_216_2
  coupledArticleJustification := RULE_CIVPROC_216_2.coupledArticleJustification
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := .supportedBy RULE_CIVPROC_216_2.id Concepts.setOffScope.template 그리고 .cmp .le requested raised
  primary := Concepts.setOffCovered.template
  references := [RULE_CIVPROC_216_2.id]

/-- Only paths of the final judgment count here. The adapted judgment
    concerning provisional enforcement cannot supply this premise. -/
def RULE_CIVPROC_216_BIND : 규범 where
  id := "RULE-CIVPROC-216-BIND"
  title := "해당 후소의 사람과 쟁점 전부에 대한 기판력 확인"
  source := CIVPROC_ART_216_1
  coupledArticleJustification := RULE_CIVPROC_216_1.coupledArticleJustification
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := (.supportedBy RULE_CIVPROC_216_1.id Concepts.operativeScope.template 또는
    .supportedBy RULE_CIVPROC_216_2_FULL.id Concepts.setOffCovered.template) 그리고
    reaches RULE_CIVPROC_218_1.id RULE_CIVPROC_218_3.id 그리고 .slot sameIssue
  primary := Concepts.binding.template
  references := [RULE_CIVPROC_216_1.id,RULE_CIVPROC_216_2_FULL.id,
    RULE_CIVPROC_218_1.id,RULE_CIVPROC_218_3.id]
  interpretiveCommitments := [
    {phrase := "기판력", choice := "전소 판단과 저촉되는 후소 쟁점의 동일성은 증명도와 별개인 법률 판단으로 받음"
     rationale := "선행 판단의 정당성이나 후소의 구체적 재판 형식을 이 판단에서 도출하지 않음"
     status := .openForPlane2}]

end LexKernel.Laws.Statutes.CivilProcedureAct
