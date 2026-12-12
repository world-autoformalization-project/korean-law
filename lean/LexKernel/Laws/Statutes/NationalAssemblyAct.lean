import LexKernel.Laws.Constitution.RepublicOfKorea.Concepts

namespace LexKernel.Laws.Statutes.NationalAssemblyAct
open Constitution.RepublicOfKorea

private def order : Source :=
  ⟨"NA-ART-134-1", "제11장 탄핵소추 제134조 제1항", ⟨2018, 4, 17⟩, none,
    "b1b42d209d032e3be3b93212c61de6a15056a70884979b8e3711e5d04c87d422"⟩

private def consequences : Source :=
  ⟨"NA-ART-134-2", "제11장 탄핵소추 제134조 제2항", ⟨2018, 4, 17⟩, none,
    "9fab826e4a50ad3e4bf2f8bdae4cbdd93e0ebf534ffb7041445a2c227a3e0c07"⟩

private def resolutionScope := [("motion","impeachmentMotion"),("officer","officer"),("office","office")]

private def deliver (recipient document : String) : Judgment :=
  .position (.duty "speaker" recipient
    {id := "serve_impeachment_resolution",qualifiers := [("document",document),
      ("timing","withoutDelay")] ++ resolutionScope})

def RULE_NA_134_1 : 규범 where
  id := "RULE-NA-134-1"
  title := "탄핵소추 의결에 따른 국회의장의 소추의결서 정본·등본 송달 의무 발생"
  source := order
  regime := .literalOnly
  category := .conduct
  proponent := "assembly"
  anchor := "impeachmentVoteDate"
  pre := 판단 Concepts.impeachmentResolution.template
  primary := deliver "legislationAndJudiciaryChairAsProsecutor" "정본"
  additional := [deliver "constitutionalCourt" "등본",deliver "officer" "등본",
    deliver "agencyHead" "등본"]
  references := ["RULE-KR-65-2"]
  interpretiveCommitments := [
    {phrase := "지체 없이"
     choice := "국회의장의 송달 의무 발생을 문서 종류와 수신자별로 표시하고 이행 시한을 일수로 환산하지 않음"
     rationale := "정본 한 경로와 등본 세 경로의 송달 방식·도달·지체 여부를 의결만으로 확정하지 않음"}]

private def distinctEffects := some "같은 송달로 인한 정지 기산과 해당 임명권자에게 발생하는 두 금지의 적용 대상을 구별함"

def RULE_NA_134_2 : 규범 where
  id := "RULE-NA-134-2"
  title := "소추의결서 송달에 따른 권한행사 정지의 기산"
  source := consequences
  coupledArticleJustification := distinctEffects
  regime := .literalOnly
  category := .constitutive
  proponent := "assembly"
  anchor := "impeachmentServiceDate"
  pre := 판단 Concepts.impeachmentResolution.template 그리고
    .temporal (.onOrBefore "impeachmentVoteDate" "impeachmentServiceDate") 그리고
    .temporal (.dayLE (.event "impeachmentServiceDate") .asOf 0) 그리고
    .guarded ["impeachmentDecisionDate"]
      (.temporal (.onOrBefore "impeachmentServiceDate" "impeachmentDecisionDate"))
      (.cmp (u := .scalar) .eq (.const 0) (.const 0)) 그리고
    .guarded ["impeachmentServiceDate"]
      (.cmp (u := .scalar) .eq (.const 0) (.const 0))
      (.neg (사실 "impeachmentNotServed" "기준일까지 이 소추의결서가 송달되지 않음"))
  primary := Concepts.resolutionServed.template
  references := ["RULE-KR-65-2"]
  interpretiveCommitments := [
    {phrase := "소추의결서가 송달되었을 때"
     choice := "해당 의결 이후 정지 효력의 요건을 갖춘 송달일을 입력하고 그날을 포함함"
     rationale := "송달 대상별 도달의 효력과 당일 시각은 판정하지 않으며 의결일로 송달일을 대신하지 않음"},
    {phrase := "소추된 사람의 권한 행사는 정지되며"
     choice := "정지 개시 원인만 이식하고 종기는 헌법 제65조 제3항으로 확인함"
     rationale := "권한행사 정지의 종기를 임명권자의 행위 제한에 그대로 적용하지 않음"}]

private def prohibition (act : String) : Judgment :=
  .position (.duty "appointingAuthority" "state" {id := act,refrain := true,qualifiers := resolutionScope})

def RULE_NA_134_2_PROHIBITIONS : 규범 where
  id := "RULE-NA-134-2-PROHIBITIONS"
  title := "송달에 따른 임명권자의 사직원 접수 금지와 해임 금지 발생"
  source := consequences
  coupledArticleJustification := distinctEffects
  regime := .literalOnly
  category := .conduct
  proponent := "state"
  anchor := "impeachmentServiceDate"
  pre := .supportedBy RULE_NA_134_2.id Concepts.resolutionServed.template 그리고
    사실 "appointsImpeachedOfficer" "해당 소추 대상 직위에 관하여 이 주체가 임명권자임"
  primary := prohibition "receive_resignation"
  additional := [prohibition "dismiss_impeached_officer"]
  references := [RULE_NA_134_2.id]
  interpretiveCommitments := [
    {phrase := "임명권자는"
     choice := "소추된 사람의 해당 직위에 관한 임명권자를 별도로 확인하고 국가에 대한 부작위 의무로 표시함"
     rationale := "선출직 등 모든 직위에 임명권자가 존재한다고 가정하거나 개인적 청구권을 도출하지 않음"},
    {phrase := "사직원을 접수하거나 소추된 사람을 해임할 수 없다"
     choice := "송달에 따라 서로 다른 두 금지가 발생한 사실을 표시함"
     rationale := "금지의 종기, 실제 위반, 사직·해임의 효력 또는 당연무효를 이 문언만으로 확정하지 않음"}]

def statute : StatutePackage where
  lawPath := "statutes/national_assembly_act"
  title := "국회법"
  statuteId := "KR-LAW-NATIONAL-ASSEMBLY-ACT"
  rules := [RULE_NA_134_1,RULE_NA_134_2,RULE_NA_134_2_PROHIBITIONS]

end LexKernel.Laws.Statutes.NationalAssemblyAct
