import LexKernel.NormativeIR.Office
import LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
import LexKernel.Laws.Constitution.RepublicOfKorea.Sources
import LexKernel.Laws.Constitution.RepublicOfKorea.Slots

namespace LexKernel.Laws.Constitution.RepublicOfKorea

private def prime := 사실 "substituteIsPrimeMinister" "대행 후보자가 국무총리임"
private def available := 사실 "primeMinisterAvailable" "국무총리가 대행할 수 있음"
private def actingStart := "actingPresidencyStart"
private def actingEnd := "actingPresidencyEnd"
private def vacancy := 사실 "presidencyVacant" "대통령 궐위" 또는 (.both (.slot presidentialInabilityFacts) (.slot presidentialInability))
private def yes : ConditionExpr := .cmp (u := .scalar) .eq (.const 0) (.const 0)
private def termOrdered : ConditionExpr := .guarded [actingEnd]
  (.temporal (.dayLE (.event actingStart) (.event actingEnd) 1)) yes

def RULE_KR_71 : 규범 where
  id := "RULE-KR-71"
  title := "대통령 권한대행의 개시와 순서"
  source := KR_ART_71
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "substitute"
  establishedAt := some actingStart
  pre := vacancy 그리고
    ((prime 그리고 available) 또는
      (.neg prime 그리고 .neg available 그리고
        사실 "substituteIsCouncilMember" "대행 후보자가 국무위원임" 그리고
        사실 "substituteNextInOrder" "법률상 국무위원 순서에서 후보자보다 앞서 대행할 수 있는 사람이 없음")) 그리고
    .temporal (.dayLE (.fixed KR_ART_71.startDate) (.event actingStart) 0) 그리고
    .temporal (.dayLE (.event actingStart) .asOf 0) 그리고 termOrdered
  primary := Concepts.actingPresidency.template
  interpretiveCommitments := [
    {phrase := "사고로 인하여 직무를 수행할 수 없을 때"
     choice := "개시일의 사고로 인한 직무수행 불능은 대행 후보자 부담의 고도 개연성 슬롯으로 둠"
     rationale := "소추 사실만으로 직무수행 불능이나 특정인의 대행 자격을 정하지 않음"},
    {phrase := "국무총리, 법률이 정한 국무위원의 순서"
     choice := "국무총리의 대행 가능성을 먼저 확인하고 후순위 국무위원의 법정 순위 충족은 개시일의 별도 입력으로 둠"
     rationale := "별도 법률의 직명별 순서를 가정하지 않음"},
    {phrase := "그 권한을 대행한다"
     choice := "개시일 당시의 원인과 순위를 확인하며 행사일은 개시일 이상이고 종료일 미만으로 제한함"
     rationale := "대행으로 직위가 이전되거나 모든 행위가 자동으로 허용되는 것으로 처리하지 않음"},
    {phrase := "그 권한을 대행한다"
     choice := "대행자 자신에 대한 비대통령 소추의 정지가 이 대행 권한에도 미치는지는 각 소추의 범위에 관한 독립된 법률 평가로 둠"
     rationale := "소추 대상자의 동일성만으로 별도 직위의 권한 정지 범위를 확정하지 않음"}]

private def vote := "impeachmentVoteDate"
private def service := "impeachmentServiceDate"
private def decision := "impeachmentDecisionDate"
private def impeachmentKeys := [vote,service,decision,"impeachingPresident","otherImpeachableOfficer",
  "impeachmentStillPending","impeachmentGranted","impeachmentNotServed"]

/-- Unaffected office-level records need no identification of a stranger.
    A supplied actor still needs that actor's own authority, even before service. -/
private def unaffected (event : String) : ConditionExpr :=
  .temporal (.dayLE (.event event) (.event vote) 1) 또는
  (.temporal (.dayLE (.fixed KR_ART_65_2.startDate) (.event vote) 0) 그리고
    .neg (판단 Concepts.impeachmentResolution.template)) 또는
  .guarded [service]
    (.temporal (.dayLE (.event event) (.event service) 1))
    (사실 "impeachmentNotServed" "기준일까지 이 소추의결서가 송달되지 않음")

private def restricted (event : String) : ConditionExpr :=
  let suspended := 판단 Concepts.officialAuthoritySuspended.template
  let granted := 사실 "impeachmentGranted" "해당 공직자에 대하여 탄핵 인용결정이 선고됨"
  let released := .temporal (.dayLE (.event decision) (.event event) 1) 그리고
    .neg granted
  let barred := .neg (unaffected event) 그리고 .supportedBy "RULE-NA-134-2" Concepts.resolutionServed.template 그리고
    (suspended 또는 .neg released)
  barred 또는 .guarded [decision]
    (판단 Concepts.impeachmentResolution.template 그리고 .temporal (.onOrBefore vote decision) 그리고
      .temporal (.onOrBefore decision event) 그리고 granted)
    (.neg yes)

private def actingKeys := [actingStart,actingEnd,"presidencyVacant",presidentialInabilityFacts.id,
  "substituteIsPrimeMinister","primeMinisterAvailable","substituteIsCouncilMember",
  "substituteNextInOrder","actingPresidencyContinues"]

/-- One acting term per record. Each act has its own identity and scope evidence. -/
def presidentialExerciseAt (event actLabel sameActor otherAuthority act : String) (power : Office.Power) : ConditionExpr :=
  let same := 사실 sameActor (actLabel ++ " 행위자가 이 탄핵소추 대상자와 동일함")
  let other := 사실 otherAuthority ("소추 대상자와 다른 행위자에게 당시 " ++ actLabel ++ " 권한이 확인됨")
  let president := 사실 "impeachingPresident" "대통령에 대한 탄핵소추"
  let actorKey := act ++ ".bySubstitute"
  let scopeKey := act ++ ".inActingScope"
  let acting := 사실 actorKey (actLabel ++ " 행위자가 해당 대행 후보자임")
  let scope := 사실 scopeKey (actLabel ++ " 행위가 해당 대행 권한의 범위에 속함")
  let detail := actingKeys ++ [actorKey,scopeKey]
  let e : Office.Exercise := {
    power := power
    person := ⟨event ++ "Actor"⟩, event }
  let holder := ConditionExpr.guarded [sameActor,otherAuthority] (same 그리고 president)
    (.guarded impeachmentKeys (.neg president 또는 unaffected event) yes)
  let beforeEnd := ConditionExpr.temporal (.dayLE (.event event) (.event actingEnd) 1)
  let continues := ConditionExpr.guarded [actingEnd] beforeEnd
    ((사실 "actingPresidencyContinues" "개시된 대통령 권한대행이 기준일까지 계속됨") 또는 beforeEnd)
  let unaffectedSubstitute := .neg same 또는
    (.neg president 그리고 .neg (restricted event 그리고 .slot suspensionReachesSubstitute))
  let substitute := acting 그리고 scope 그리고
    .guarded (sameActor :: impeachmentKeys) unaffectedSubstitute yes 그리고
    판단 Concepts.actingPresidency.template 그리고 continues
  let availableHolder := termOrdered 그리고
    .neg (vacancy 그리고 .temporal (.onOrBefore actingStart event) 그리고 continues) 그리고
    .guarded [actorKey,scopeKey,otherAuthority] (.neg acting) yes
  let summary := ConditionExpr.guarded detail (.neg yes) (.neg same 그리고 other)
  let bar := ConditionExpr.guarded impeachmentKeys (same 그리고 president 그리고 restricted event) (.neg yes)
  e.authorized {
    holders := [e.specific (.guarded detail (availableHolder 그리고 holder) holder)]
    substitutes := [e.specific summary,
      {e.specific (.guarded detail substitute (.neg yes)) with starts := some actingStart}]
    suspensions := [{seat := e.power.seat, person := e.person, basis := bar}] }

end LexKernel.Laws.Constitution.RepublicOfKorea
