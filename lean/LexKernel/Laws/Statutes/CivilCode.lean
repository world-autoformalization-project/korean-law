import LexKernel.Laws.Statutes.CivilCode.SuccessionApplication
import LexKernel.Laws.Statutes.CivilCode.Concepts
import LexKernel.Laws.Statutes.CivilCode.GuardianshipTransition
import LexKernel.Laws.Statutes.CivilCode.Kinship
import LexKernel.Laws.Statutes.CivilCode.Capacity
import LexKernel.Laws.Statutes.CivilCode.Cancellation
import LexKernel.Laws.Statutes.CivilCode.Succession

namespace LexKernel.Laws.Statutes.CivilCode

def CIVIL_ART_618 : Source :=
  ⟨"CIVIL-ART-618", "제3편 제2장 제7절 제618조 (임대차의 의의)", ⟨1960, 1, 1⟩, none,
    "d36c1904fe6683d2a9ce487617cb64da31c674b9a1c4f64c8244d036b38604f8"⟩

def RULE_CIVIL_618 : 규범 where
  id := "RULE-CIVIL-618"
  title := "민법 일반 임대차의 의의 및 성립 효력"
  source := CIVIL_ART_618
  rank := .statute
  regime := .civilFlexible
  category := .conduct
  mandatory := false
  proponent := "tenant"
  pre := (.fact "agreedUseAndProfit" "목적물 사용·수익 약정" none (some "tenant") (some .constitutive)
    그리고 .fact "agreedRentPayment" "차임 지급 약정" none (some "tenant") (some .constitutive))
  interpretiveCommitments := [{ phrase := "약정", choice := "성립을 주장하는 임차인을 두 약정의 증명책임자로 둠", rationale := "임차인 청구 모형에서 요건별 증명책임을 고정" },
    { phrase := "상대방에게 목적물을 사용, 수익하게 할 것"
      choice := "임차인이 임대인에게 목적물의 사용과 수익을 가능하게 하도록 청구하는 지위로 표현함"
      rationale := "임차인 본인의 사용 행위와 구별하고 제623조의 구체적인 인도·유지의무나 그 이행 여부는 여기서 판단하지 않음" }]
  primary := .position (.claim "tenant" "landlord"
    { id := "enable_tenant_use_and_profit_from_leased_property" })
  additional := [Concepts.leaseFormed.template]

def statute : StatutePackage where
  inputs := [.retired "dispositionWithinPermission" ["dispositionPermissionAtAct","CIVIL-SLOT-DISPOSITION-SCOPE"]]
  lawPath := "statutes/civil_code"
  title := "민법 (미성년자의 능력, 후견 경과조치, 법률행위의 취소, 임대차, 혈족, 상속)"
  statuteId := "KR-LAW-CIVIL-CODE"
  rules := cancellationRules ++ [RULE_CIVIL_618] ++ successionRules ++ SuccessionApplication.rules ++ capacityRules ++ GuardianshipTransition.rules ++ Kinship.rules

end LexKernel.Laws.Statutes.CivilCode
