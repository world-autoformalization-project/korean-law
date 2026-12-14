import LexKernel.Laws.Statutes.CivilCode.Concepts
import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.HousingLease.Sources
import LexKernel.Laws.Statutes.HousingLease.Slots

namespace LexKernel.Laws.Statutes.HousingLease.Scope

private def direct := ["agreedUseAndProfit","agreedRentPayment"]
private def keys := direct ++ ["existingHousingLease","housingUseDisputed",residential.id,temporary.id]
private def yes := ConditionExpr.cmp (u := .scalar) .eq (.const 1) (.const 1)
private def formed := 판단 CivilCode.Concepts.leaseFormed.template
private def existing := 사실 "existingHousingLease" "동일 당사자와 주택에 관해 이미 성립한 임대차가 별도 근거로 확인됨"

private def basis : ConditionExpr :=
  .guarded ["existingHousingLease"]
    (existing 또는 .guarded direct formed (.neg yes))
    (.guarded direct formed yes)

/-- The public input schema treats an undecided slot as unanswered.
    When use is expressly in dispute neither default should decide it. -/
private def disputed := 사실 "housingUseDisputed" "이번 임대차의 주거용 또는 일시사용 해당 여부가 쟁점임"

private def dwelling : ConditionExpr :=
  .guarded [residential.id] (.slot residential)
    (.guarded ["housingUseDisputed"] (.neg disputed 또는 .slot residential) yes)

private def temporaryUse : ConditionExpr :=
  let exclusion := 판단 Concepts.temporaryExclusion.template
  .guarded [temporary.id] exclusion
    (.guarded ["housingUseDisputed"] (disputed 그리고 exclusion) (.neg yes))

def excluded : 규범 where
  id := "RULE-HL-11"
  title := "명백한 일시사용 목적의 임대차 제외"
  source := HL_ART_11
  category := .constitutive
  proponent := "landlord"
  pre := .slot temporary
  primary := Concepts.temporaryExclusion.template
  interpretiveCommitments := [
    {phrase := "일시사용하기 위한 임대차임이 명백한 경우"
     choice := "제외를 주장하는 임대인 측 평가를 별도 확인함"
     rationale := "짧은 계약기간만으로 일시사용 목적을 정하지 않음", status := .openForPlane2}]

def covered : 규범 where
  id := "RULE-HL-2"
  title := "주거용 건물의 임대차에 대한 보호법 적용"
  source := HL_ART_2
  category := .constitutive
  proponent := "tenant"
  pre := .guarded keys (basis 그리고 dwelling) existing
  exc := some temporaryUse
  primary := Concepts.housingScope.template
  references := ["RULE-CIVIL-618",excluded.id]
  interpretiveCommitments := [
    {phrase := "임대차"
     choice := "종전 요약 입력은 주택임대차 사건을 전제함. 약정 자료가 주어지면 민법 제618조의 성립 또는 해당 주택의 독립된 기존 임대차 근거가 필요함"
     rationale := "이번 약정의 성립 여부와 승계 등의 이유로 이미 확인된 임대차를 구별하고 반대 자료가 있으면 추정하지 않음"},
    {phrase := "주거용 건물"
     choice := "용도에 다툼이 있으면 두 요건을 모두 심사하고, 개별 평가만 주어지면 해당 쟁점의 요약 전제를 교체함"
     rationale := "주거 외 겸용이나 기간만으로 적용 여부를 추단하지 않음", status := .openForPlane2}]

/-- Legacy requests presuppose a protected housing lease and do not by
    themselves establish a new finding on scope. Any contrary detail
    switches the substantive provisions to the express scope judgment. -/
def applicable : ConditionExpr := .guarded keys (판단 Concepts.housingScope.template) yes

end LexKernel.Laws.Statutes.HousingLease.Scope
