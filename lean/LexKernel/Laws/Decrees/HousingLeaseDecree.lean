import LexKernel.NormativeIR.Rule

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

private def protection (id title version : String) (source : Source) : 규범 where
  id := id
  title := title
  source := source
  rank := .presidentialDecree
  regime := .protectiveTeleological
  category := .conduct
  mandatory := true
  proponent := "tenant"
  pre := 사실 "hasOpposingPowerBeforeAuctionReg" "경매신청 등기 전 대항요건 구비" 그리고
    .cmp .le (.input "depositWon") threshold
  exc := some (사실 "subsequentToLeaseholdRegOrder" "제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제")
  primary := .position (.claim "tenant" "auctionCourt"
    { id := "super_priority_decree_protected_amount", qualifiers := [("decreeVersion", version)] })
  references := ["RULE-HL-8-1"]
  enumeration := some .exhaustive
  additional := [.institution "super_priority_eligible" ["tenant","house"], .institution "decree_threshold_met" ["tenant","house"]]
  coupledArticleJustification := some "시행령 제10조(보증금 중 일정액·주택가액 1/2 상한)와 제11조(소액임차인 보증금 범위)는 단일 최우선변제 정량 기준표의 불가분 결합 규범"
  anchor := "earliestMortgageDate"
  delegatedFrom := some ⟨"RULE-HL-8-1", "smallTenantDeposit", "임차인 및 보증금 중 일정액의 범위와 기준"⟩
  outputs := [("maxDepositThresholdWon", threshold), ("maxProtectedCapWon", protectedCap),
    ("halfHouseValueCapWon", halfHouse), ("protectedAmountWon", protectedAmount)]
  interpretiveCommitments := [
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

def statute : StatutePackage where
  lawPath := "decrees/housing_lease_decree"
  title := "주택임대차보호법 시행령 (제10조·제11조)"
  statuteId := "KR-DECREE-HOUSING-LEASE"
  rules := [
    RULE_HL_DEC_10_11_2023,
    RULE_HL_DEC_10_11_2021]
  tables := [brackets]
  inputs := [.tableKey brackets.id "region", .nonnegative "HL-DEC-IC-AMOUNTS" ["depositWon","houseValueWon"]]
  aggregateCaps := [⟨"house", "protectedAmountWon", "halfHouseValueCapWon"⟩]

end LexKernel.Laws.Decrees.HousingLeaseDecree
