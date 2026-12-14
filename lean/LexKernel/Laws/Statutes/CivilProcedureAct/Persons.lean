import LexKernel.Laws.Statutes.CivilProcedureAct.Finality

namespace LexKernel.Laws.Statutes.CivilProcedureAct

private def withoutArgument := 사실 "civilWithoutArgument" "변론 없이 선고한 판결임"
private def closed := "civilArgumentCloseDate"
private def succeeded := "civilSuccessionDate"

/-- A supplied date is the adjudicated date of an actual succession. A tie
    between dates requires explicit evidence of order within the day. -/
private def later (act : String) (sameDay : ConditionExpr) (event : String) : ConditionExpr :=
  pastDue event 0 (.event act) 또는
    (beforeOrOn event act 그리고 beforeOrOn act event 그리고 sameDay)

private def afterCutoff := later succeeded
  (사실 "civilLaterSameDay" "승계가 같은 날의 법정 기준시각보다 뒤임")
private def stated := "civilSuccessionStatementDate"
private def reportedLate := later stated
  (사실 "civilStatementLaterSameDay" "최초 진술이 같은 날의 법정 기준시각보다 뒤임")

private def byProcedure (condition : String → ConditionExpr) : ConditionExpr :=
  (withoutArgument 그리고 condition announced) 또는
  (.neg withoutArgument 그리고 beforeOrOn closed announced 그리고 condition closed)

private def succession := .slot successor 그리고
  .guarded [succeeded] (occurred succeeded)
    (사실 "civilSuccessionOccurred" "기준일까지 이 청구에 관하여 승계가 이루어짐")

private def instrument : ConditionExpr := .clause "instrument" finality

def RULE_CIVPROC_218_2 : 규범 where
  id := "RULE-CIVPROC-218-2"
  title := "승계사실 미진술에 따른 승계 시기의 추정"
  source := CIVPROC_ART_218_2
  regime := .literalOnly
  category := .evidentiary
  proponent := "proponent"
  pre := instrument 그리고 succession 그리고
    byProcedure (fun k => .guarded [stated]
      (occurred stated 그리고 reportedLate k)
      (사실 "civilSuccessionNotStated" "해당 기준시각까지 당사자가 이 승계사실을 진술하지 않았음")) 그리고
    .guarded [succeeded] (byProcedure afterCutoff)
      (.cmp (u := .scalar) .eq (.const 1) (.const 1))
  exc := undatedAbsence succeeded
    (사실 "civilEarlierSuccessionEstablished" "기준시각 이전 또는 그 시각에 이미 승계한 것으로 확인됨")
  primary := Concepts.presumedLater.template
  references := [RULE_CIVPROC_498.id]
  interpretiveCommitments := [
    {phrase := "진술하지 아니한 때", choice := "진술 날짜를 제시하면 최초 진술의 실제 일시로 확인함"
     rationale := "예정된 진술이나 당일의 불명확한 선후로 미진술을 확정하지 않음"},
    {phrase := "추정한다", choice := "승계 자체와 미진술을 먼저 확인하고 승계 시기에 대한 반증을 허용함"
     rationale := "이미 확정된 승계일을 추정으로 바꾸지 않으며 무자료를 진술 부재로 읽지 않음"}]

private def direct := 사실 "civilNamedParty" "이 효력 대상자가 소송의 당사자임" 또는
  (.slot possession 그리고 .slot custodian)

/-- The temporal premise only concerns successors. When the statute is
    applied by analogy its timing witness must come from the same path. -/
private def timedScope (gate : ConditionExpr) (presumption : String) :=
  gate 그리고 (direct 또는 .guarded [succeeded] (byProcedure afterCutoff)
    (.supportedBy presumption Concepts.presumedLater.template))

def RULE_CIVPROC_218_1 : 규범 where
  id := "RULE-CIVPROC-218-1"
  title := "당사자·기준시점 후 승계인·목적물 소지자에 대한 효력"
  source := CIVPROC_ART_218_1
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := .clause "instrument" (timedScope finality RULE_CIVPROC_218_2.id) 그리고
    (direct 또는 succession)
  primary := Concepts.reachesPerson.template
  references := [RULE_CIVPROC_498.id,RULE_CIVPROC_218_2.id]
  interpretiveCommitments := [
    {phrase := "종결한 뒤", choice := "변론 종결 뒤인지 확인하고 변론 없는 판결은 선고 시각을 기준으로 삼음"
     rationale := "승계일이 기준일과 같으면 시각의 선후를 추가 확인함"},
    {phrase := "승계인", choice := "승계인 해당성은 법률 판단으로 받고 승계사실 및 발생 시기와 구분함"
     rationale := "승계의 발생이나 시기의 추정이 곧 효력 대상자 자격을 정하지 않음",status := .openForPlane2},
    {phrase := "그를 위하여", choice := "소지 사실을 증명한 뒤 당사자나 효력이 미치는 승계인을 위한 것인지 별도 법률 판단으로 받음"
     rationale := "현실적인 점유만으로 효력 범위를 넓히지 않음",status := .openForPlane2}]

def RULE_CIVPROC_218_3 : 규범 where
  id := "RULE-CIVPROC-218-3"
  title := "다른 사람을 위한 소송의 그 다른 사람에 대한 효력"
  source := CIVPROC_ART_218_3
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := instrument 그리고 .slot litigant 그리고 .slot beneficiary
  primary := Concepts.reachesPerson.template
  references := [RULE_CIVPROC_498.id]
  interpretiveCommitments := [
    {phrase := "다른 사람을 위하여", choice := "소송수행 사실과 그 소송이 해당 타인을 위한 것인지에 관한 법률 판단을 구분함"
     rationale := "일반적 이해관계만으로 타인의 소송에 구속되지 않도록 함",status := .openForPlane2}]

private def provisionalGate := withinEdition 그리고
  사실 "civilProvisionalEnforcement" "이 부분에 가집행 선고가 있고 그 효력이 유지됨"

/-- Retain a different producer path for each adaptation. A provisional
    declaration and a final decision can concern the same person. -/
private def adaptation (id : String) (target : StatutoryRule) (k : Judgment)
    (gate := provisionalGate) : 규범 where
  id := id
  title := "가집행 선고에 대한 준용 · " ++ target.source.article
  source := CIVPROC_ART_218_4
  coupledArticleJustification := some "준용 대상인 제1항·제2항·제3항의 전개 경로와 적용 결과를 구분함"
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := gate
  primary := k
  references := [target.id]
  mutatis := some ⟨target.id,id ++ "-APPLIED","instrument",none⟩
  interpretiveCommitments := [
    {phrase := "가집행의 선고", choice := "확정판결 요건을 현존하는 가집행 선고로 바꾸어 인적 범위만 확인함"
     rationale := "가집행으로 확정판결의 기판력이 생긴다고 보지 않음"}]

def RULE_CIVPROC_218_4_1 : 규범 := adaptation "RULE-CIVPROC-218-4-1" RULE_CIVPROC_218_1
  Concepts.provisional.template (timedScope provisionalGate "RULE-CIVPROC-218-4-2-APPLIED")
def RULE_CIVPROC_218_4_2 : 규범 := adaptation "RULE-CIVPROC-218-4-2" RULE_CIVPROC_218_2 Concepts.applyTiming.template
def RULE_CIVPROC_218_4_3 : 규범 := adaptation "RULE-CIVPROC-218-4-3" RULE_CIVPROC_218_3 Concepts.applyBeneficiary.template

def reaches (a b : String) := .supportedBy a Concepts.reachesPerson.template 또는
  .supportedBy b Concepts.reachesPerson.template

def RULE_CIVPROC_218_4 : 규범 where
  id := "RULE-CIVPROC-218-4"
  title := "이 사람에 대한 가집행 선고의 인적 효력 확인"
  source := CIVPROC_ART_218_4
  coupledArticleJustification := RULE_CIVPROC_218_4_1.coupledArticleJustification
  regime := .literalOnly
  category := .constitutive
  proponent := "proponent"
  pre := reaches "RULE-CIVPROC-218-4-1-APPLIED" "RULE-CIVPROC-218-4-3-APPLIED"
  primary := Concepts.provisionallyCovered.template
  references := ["RULE-CIVPROC-218-4-1-APPLIED","RULE-CIVPROC-218-4-3-APPLIED"]

end LexKernel.Laws.Statutes.CivilProcedureAct
