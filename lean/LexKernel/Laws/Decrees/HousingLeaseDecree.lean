import LexKernel.Laws.Statutes.HousingLease.Scope
import LexKernel.Laws.Statutes.HousingLease.Observations
import LexKernel.Laws.Statutes.HousingLease.Concepts

namespace LexKernel.Laws.Decrees.HousingLeaseDecree

def HL_DEC_10_11_2023 : Source :=
  ⟨"HL-DEC-10-11-2023", "제10조·제11조 (2023.2.21. 시행)", ⟨2023, 2, 21⟩, none,
    "6189b6b24858a76d8942d052f8fdd9329cec06235a0ff6f222bf7fedd98d10b9"⟩

def HL_DEC_10_11_2021 : Source :=
  ⟨"HL-DEC-10-11-2021", "제10조·제11조 (2021.5.11. 시행)", ⟨2021, 5, 11⟩, some ⟨2023, 2, 21⟩,
    "07d6d79656730ff5b1f7b017349ea0d255983ae7c7325ba7a50698983f486a32"⟩

def brackets : BiTemporalTable := ⟨"HL-DEC-SUPER-PRIORITY", [
  ⟨"HL-DEC-10-11-2023", ⟨2023, 2, 21⟩, none, [("region", "seoul")],
    [("maxDepositWon", 165000000), ("maxProtectedWon", 55000000)]⟩,
  ⟨"HL-DEC-10-11-2023", ⟨2023, 2, 21⟩, none, [("region", "metroOvercrowded")],
    [("maxDepositWon", 145000000), ("maxProtectedWon", 48000000)]⟩,
  ⟨"HL-DEC-10-11-2023", ⟨2023, 2, 21⟩, none, [("region", "metroCityEtc")],
    [("maxDepositWon", 85000000), ("maxProtectedWon", 28000000)]⟩,
  ⟨"HL-DEC-10-11-2023", ⟨2023, 2, 21⟩, none, [("region", "other")],
    [("maxDepositWon", 75000000), ("maxProtectedWon", 25000000)]⟩,
  ⟨"HL-DEC-10-11-2021", ⟨2021, 5, 11⟩, some ⟨2023, 2, 21⟩, [("region", "seoul")],
    [("maxDepositWon", 150000000), ("maxProtectedWon", 50000000)]⟩,
  ⟨"HL-DEC-10-11-2021", ⟨2021, 5, 11⟩, some ⟨2023, 2, 21⟩, [("region", "metroOvercrowded")],
    [("maxDepositWon", 130000000), ("maxProtectedWon", 43000000)]⟩,
  ⟨"HL-DEC-10-11-2021", ⟨2021, 5, 11⟩, some ⟨2023, 2, 21⟩, [("region", "metroCityEtc")],
    [("maxDepositWon", 70000000), ("maxProtectedWon", 23000000)]⟩,
  ⟨"HL-DEC-10-11-2021", ⟨2021, 5, 11⟩, some ⟨2023, 2, 21⟩, [("region", "other")],
    [("maxDepositWon", 60000000), ("maxProtectedWon", 20000000)]⟩]⟩

def threshold : Money := .lookup brackets.id "maxDepositWon" "region" "earliestMortgageDate"
def protectedCap : Money := .lookup brackets.id "maxProtectedWon" "region" "earliestMortgageDate"
def halfHouse : Money := .divFloor (.input "houseValueWon") 2
def protectedAmount : Money := .least (.input "depositWon") (.least protectedCap halfHouse)

private def thresholdRule (id : String) (source : Source) : 규범 where
  id := id
  title := "시행령 제11조 지역별 보증금 기준 충족"
  source := source
  rank := .presidentialDecree
  regime := .protectiveTeleological
  category := .constitutive
  mandatory := true
  proponent := "tenant"
  pre := .cmp .le (.input "depositWon") threshold
  primary := Statutes.HousingLease.Concepts.decreeThresholdMet.template
  references := ["RULE-HL-8-1"]
  coupledArticleJustification := some "제10조와 제11조가 함께 수록된 버전별 원문에서 제11조의 보증금 기준만 판단함"
  anchor := "earliestMortgageDate"
  delegatedFrom := some ⟨"RULE-HL-8-1", "smallTenantDeposit", "임차인 및 보증금 중 일정액의 범위와 기준"⟩
  interpretiveCommitments := [
    { phrase := "시행", choice := "최선순위 담보물권 설정일 기준", rationale := "하나의 담보 기준일에 대한 배분 모형" }]

/-- 제10조 제4항. 배분 단위는 금액 요건을 판단하기 전에 구성한다. -/
private def householdUnit : Grouping where
  identityRole := "tenant"
  groupRole := "household"
  sumKey := "depositWon"
  uniformFacts := ["region","houseValueWon"]
  uniformEvents := ["earliestMortgageDate"]

private def protection (id title version : String) (source : Source) : 규범 where
  id := id
  title := title
  source := source
  rank := .presidentialDecree
  regime := .protectiveTeleological
  category := .conduct
  mandatory := true
  proponent := "tenant"
  pre := Statutes.HousingLease.Scope.applicable 그리고 사실 "hasOpposingPowerBeforeAuctionReg" "경매신청 등기 전 대항요건 구비" 그리고
    판단 (Statutes.HousingLease.Concepts.decreeThresholdMet.template)
  exc := some Statutes.HousingLease.Observations.subsequentTenant
  primary := .position (.claim "tenant" "auctionCourt"
    { id := "super_priority_decree_protected_amount", qualifiers := [("decreeVersion", version)] })
  references := ["RULE-HL-8-1"]
  enumeration := some .exhaustive
  additional := [Statutes.HousingLease.Concepts.superPriorityEligible.template]
  coupledArticleJustification := some "제10조 제4항의 배분 단위를 먼저 정하고 제1항·제2항의 금액과 제3항의 공동 상한을 같은 단위에 적용하므로 합산 계획과 금액 산식을 연결함. 제11조 금액 기준은 독립 판단으로 참조함"
  anchor := "earliestMortgageDate"
  delegatedFrom := some ⟨"RULE-HL-8-1", "smallTenantDeposit", "임차인 및 보증금 중 일정액의 범위와 기준"⟩
  grouping := some householdUnit
  outputs := [("maxDepositThresholdWon", threshold), ("maxProtectedCapWon", protectedCap),
    ("halfHouseValueCapWon", halfHouse), ("protectedAmountWon", protectedAmount)]
  interpretiveCommitments := [
    { phrase := "가정공동생활을 하는 경우"
      choice := "같은 주택의 동일 임차인 또는 동일 공동생활 식별자별로 보증금을 합산한 뒤 제11조 기준을 적용"
      rationale := "공동생활 여부는 입력으로 받으며 명시적 미정은 가능한 합산 범위로 보존함. 역할 생략은 관계별 독립 식별자로 처리" },
    { phrase := "주택가액의 2분의 1", choice := "원 미만 버림", rationale := "정수 원 단위 상한을 넘지 않도록 함" },
    { phrase := "시행", choice := "최선순위 담보물권 설정일 기준", rationale := "하나의 담보 기준일에 대한 배분 모형" }]

def RULE_HL_DEC_10_11_2023 : 규범 :=
  { protection "RULE-HL-DEC-10-11-2023"
    "시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행)"
    "2023-02-21" HL_DEC_10_11_2023 with
      overrides := [⟨"RULE-HL-DEC-10-11-2021", .exclude, .lexPosterior⟩] }

def RULE_HL_DEC_10_11_2021 : 규범 :=
  protection "RULE-HL-DEC-10-11-2021"
    "시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준)"
    "2021-05-11" HL_DEC_10_11_2021

def RULE_HL_DEC_11_2023 : 규범 :=
  thresholdRule "RULE-HL-DEC-11-2023" HL_DEC_10_11_2023

def RULE_HL_DEC_11_2021 : 규범 :=
  thresholdRule "RULE-HL-DEC-11-2021" HL_DEC_10_11_2021

def statute : StatutePackage where
  lawPath := "decrees/housing_lease_decree"
  title := "주택임대차보호법 시행령 (제10조·제11조)"
  statuteId := "KR-DECREE-HOUSING-LEASE"
  rules := [
    RULE_HL_DEC_11_2023,
    RULE_HL_DEC_11_2021,
    RULE_HL_DEC_10_11_2023,
    RULE_HL_DEC_10_11_2021]
  tables := [brackets]
  inputs := [.tableKey brackets.id "region", .nonnegative "HL-DEC-IC-AMOUNTS" ["depositWon","houseValueWon"]]
  aggregateCaps := [⟨"house", "protectedAmountWon", "halfHouseValueCapWon", some "RULE-HL-8-1"⟩]

end LexKernel.Laws.Decrees.HousingLeaseDecree
