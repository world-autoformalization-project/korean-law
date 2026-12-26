import LexKernel.Laws.Constitution.RepublicOfKorea.Legislation
import LexKernel.Laws.Constitution.RepublicOfKorea.Impeachment
import LexKernel.Laws.Constitution.RepublicOfKorea.Concepts

namespace LexKernel.Laws.Constitution.RepublicOfKorea

private def article49 : Source :=
  ⟨"KR-ART-49", "제3장 국회 제49조", ⟨1988, 2, 25⟩, none,
    "9bb71d086533dae5d462b21d977813d0f65adb5f67c872b45998769d7ea93d14"⟩

private def members : RosterSpec where
  id := "assemblyMembers"
  classes := ["yes","no","abstain","absent"]

private def count (classes : List String) : ValueExpr .scalar := .count members.id classes
private def commonSource := some "한 조문의 출석정족수, 가결 요건, 동수 부결 의제를 별도 판단으로 추적"

def RULE_KR_49_QUORUM : 규범 where
  id := "RULE-KR-49-QUORUM"
  title := "일반 의결의 재적의원 과반수 출석"
  source := article49
  coupledArticleJustification := commonSource
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  roster := some members
  pre := .fact "assemblyOrdinaryVote" "헌법 또는 법률에 특별한 규정이 없는 표결" none (some "assembly") 그리고
    .cmp .gt (count ["yes","no","abstain"]) (count ["absent"])
  primary := Concepts.ordinaryQuorum.template
  interpretiveCommitments := [
    { phrase := "특별한 규정이 없는 한", choice := "특별규정 부재를 확인한 한 건의 표결을 입력"
      rationale := "특별규정 검토 누락을 일반 정족수의 적용 근거로 삼지 않음" },
    { phrase := "재적의원 과반수의 출석", choice := "출석자가 결석자보다 많은지 비교"
      rationale := "표결 당시 재적의원 명단에서 각 의원은 한 분류에만 속함" }]

def RULE_KR_49_PASS : 규범 where
  id := "RULE-KR-49-PASS"
  title := "일반 의결의 출석의원 과반수 찬성"
  source := article49
  coupledArticleJustification := commonSource
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  roster := some members
  pre := 판단 Concepts.ordinaryQuorum.template 그리고 .cmp .gt (count ["yes"]) (count ["no","abstain"])
  references := [RULE_KR_49_QUORUM.id]
  primary := Concepts.motionPassed.template
  interpretiveCommitments := [
    { phrase := "출석의원 과반수의 찬성", choice := "찬성 수가 반대와 기권의 합보다 커야 함"
      rationale := "기권한 출석의원도 출석의원 수에 포함함" }]

def RULE_KR_49_TIE : 규범 where
  id := "RULE-KR-49-TIE"
  title := "일반 의결의 가부동수 부결 의제"
  source := article49
  coupledArticleJustification := commonSource
  rank := .constitution
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  roster := some members
  pre := 판단 Concepts.ordinaryQuorum.template 그리고 .cmp .eq (count ["yes"]) (count ["no"])
  references := [RULE_KR_49_QUORUM.id]
  primary := Concepts.motionRejectedOnTie.template
  attribution := .legalFiction "가부동수인 때에는 부결된 것으로 본다."
  interpretiveCommitments := [
    { phrase := "가부동수", choice := "출석정족수가 충족된 표결에서 찬성과 반대 수가 같은 경우로 한정"
      rationale := "기권은 가부 양쪽에서 제외하고 전원 기권도 수적 동수로 처리" }]

def RULE_KR_75 : 규범 where
  id := "RULE-KR-75"
  title := "구체적으로 위임받은 사항에 대한 대통령령 발령 권능"
  source := ⟨"KR-ART-75","제4장 정부 제75조",⟨1988,2,25⟩,none,
    "66b27c97f3c97538b08e7a3b6b2191598ef4681b154d7168a83b86153c360873"⟩
  rank := .constitution
  regime := .literalOnly
  category := .competence
  proponent := "president"
  pre := .slot decreeSpecificity
  primary := Office.Power.template
    ⟨⟨⟨"president"⟩,⟨"presidency"⟩⟩,{id := "issue_delegated_decree"},⟨"decree"⟩⟩ "assembly"
  interpretiveCommitments := [
    {phrase := "구체적으로 범위를 정하여 위임받은 사항"
     choice := "위임 범위의 구체성과 해당 안건의 범위 내 해당성을 모두 확인한 법률 평가를 요구함"
     rationale := "위임명령 경로만 다루며 집행명령은 별도로 판단해야 함. 개별 법률의 수권 규칙은 해당 법률에서 확인함"}]

def statute : StatutePackage where
  lawPath := "constitution/republic_of_korea"
  title := "대한민국헌법"
  statuteId := "KR-CONSTITUTION"
  inputs := [.retired "justiceSelectionSatisfied" ["justiceSeats","justiceElectedByAssembly",
    "justiceNominatedByChief","justiceChosenByPresident"]]
  rules := [RULE_KR_49_QUORUM, RULE_KR_49_PASS, RULE_KR_49_TIE] ++ legislationRules ++ impeachmentRules ++
    [RULE_KR_71,RULE_KR_75] ++ appointmentRules

end LexKernel.Laws.Constitution.RepublicOfKorea
