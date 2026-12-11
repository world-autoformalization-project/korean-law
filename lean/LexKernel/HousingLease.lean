import LexKernel.Core

/-!
# LexKernel.HousingLease — 대한민국 「주택임대차보호법」 Plane 1 형식화 (Lean 4)

Plane 1 원칙 준수:
- 오직 공포된 「주택임대차보호법」 및 동법 시행령 제10·11조의 1차 성문법 의미만 인코딩합니다.
- "실제 거주 목적", "임차인으로서의 의무를 현저히 위반", "중대한 사유" 등은
  판례 판단 요소를 섞지 않고 빈 `StatutorySlot`으로만 선언합니다.
-/

namespace LexKernel.HousingLease

open LexKernel

inductive HLActor where
  | tenant
  | landlord
  | transferee    -- 양수인 / 경락인
  | mortgagee     -- 근저당권자 등 담보물권자
  | court         -- 관할 법원 / 경매법원
  deriving Repr, DecidableEq

inductive HLAction where
  | occupyAndRegister
  | assertOpposingPower
  | requestLeaseRegistrationOrder
  | demandContractRenewal
  | refuseContractRenewal
  | notifyTermination
  | demandRentIncrease
  | claimPriorityRepayment
  | claimSuperPriorityRepayment
  | claimDamages
  | enforceContractClause
  deriving Repr, DecidableEq

inductive Region where
  | seoul              -- 서울특별시
  | metroOvercrowded   -- 수도권 과밀억제권역(서울 제외)·세종·용인·화성·김포
  | metroCityEtc       -- 광역시(과밀억제권역 군 제외)·안산·광주·파주·이천·평택
  | other              -- 그 밖의 지역
  deriving Repr, DecidableEq

/-- 시행령 제10·11조 Bi-Temporal 소액임차인 기준 구간 (단위: 만원) -/
structure SuperPriorityBracket where
  effectiveFrom : Date
  effectiveTo   : Option Date
  region        : Region
  maxDeposit    : Nat  -- 소액임차인 보증금 상한 (제11조)
  maxProtected  : Nat  -- 최우선변제금 상한 (제10조 제1항)
  deriving Repr, DecidableEq

/-- 2023-02-21 시행 기준 (현행) 및 2021-05-11 기준 시행령 별표 -/
def superPriorityTable : List SuperPriorityBracket := [
  -- 2023-02-21 시행 (현행)
  { effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none,
    region := .seoul, maxDeposit := 16500, maxProtected := 5500 },
  { effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none,
    region := .metroOvercrowded, maxDeposit := 14500, maxProtected := 4800 },
  { effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none,
    region := .metroCityEtc, maxDeposit := 8500, maxProtected := 2800 },
  { effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none,
    region := .other, maxDeposit := 7500, maxProtected := 2500 },
  -- 2021-05-11 ~ 2023-02-20 시행 (직전 기준 — 선순위 담보물권 설정 시점 적용용, 4개 권역 완비)
  { effectiveFrom := { year := 2021, month := 5, day := 11 },
    effectiveTo := some { year := 2023, month := 2, day := 21 },
    region := .seoul, maxDeposit := 15000, maxProtected := 5000 },
  { effectiveFrom := { year := 2021, month := 5, day := 11 },
    effectiveTo := some { year := 2023, month := 2, day := 21 },
    region := .metroOvercrowded, maxDeposit := 13000, maxProtected := 4300 },
  { effectiveFrom := { year := 2021, month := 5, day := 11 },
    effectiveTo := some { year := 2023, month := 2, day := 21 },
    region := .metroCityEtc, maxDeposit := 7000, maxProtected := 2300 },
  { effectiveFrom := { year := 2021, month := 5, day := 11 },
    effectiveTo := some { year := 2023, month := 2, day := 21 },
    region := .other, maxDeposit := 6000, maxProtected := 2000 }
]

def lookupBracket (asOf : Date) (r : Region) : Option SuperPriorityBracket :=
  superPriorityTable.find? fun b =>
    b.region == r &&
    Date.le b.effectiveFrom asOf &&
    match b.effectiveTo with
    | none => true
    | some endD => Date.lt asOf endD

/-- 제3조 제1항: 대항력은 인도+주민등록(전입신고 간주)을 마친 '그 다음 날(d + 1)'부터 효력 발생 -/
def opposingPowerEffectiveDay (registrationDay : Nat) : Nat :=
  registrationDay + 1

/-- 민법 물권변동: 근저당권 설정등기는 설정 당일(d) 효력 발생 -/
def mortgageEffectiveDay (mortgageDay : Nat) : Nat :=
  mortgageDay

/-- 개정안 시뮬레이션: 전입신고 당일 즉시 대항력 부여 -/
def amendedOpposingPowerEffectiveDay (registrationDay : Nat) : Nat :=
  registrationDay

/-- 제7조 제2항: 차임·보증금 증액청구 상한 = 약정 금액의 20분의 1 (5%) -/
def maxRentIncrease (currentAmount : Nat) : Nat :=
  currentAmount / 20

def maxRentAfterIncrease (currentAmount : Nat) : Nat :=
  currentAmount + maxRentIncrease currentAmount

/-- 제8조 + 시행령 제10조·제11조: 최우선변제금 계산 (주택가액 1/2 상한 반영) -/
def calcSuperPriorityAmount
    (hasOpposingPowerBeforeAuction : Bool)
    (subsequentToLeaseRegOrder : Bool)  -- 제3조의3 제6항 배제 요건
    (earliestMortgageDate : Date)
    (region : Region)
    (deposit : Nat)
    (houseValue : Nat) : Nat :=
  if !hasOpposingPowerBeforeAuction || subsequentToLeaseRegOrder then
    0
  else
    match lookupBracket earliestMortgageDate region with
    | none => 0
    | some b =>
      if deposit <= b.maxDeposit then
        Nat.min (Nat.min deposit b.maxProtected) (houseValue / 2)
      else
        0

/-- 제10조(편면적 강행규정): 이 법에 위반된 약정으로서 임차인에게 불리한 것은 효력이 없다.
    임차인에게 불리하지 않은 약정은 제10조에 의하여 무효가 되지 아니한다(`.notInvalidated`, 타 법령상 무효 사유 유보). -/
def evalArt10Validity (violatesStatute : Bool) (unfavorableToTenant : Bool) :
    LegalValidity HLActor :=
  if violatesStatute && unfavorableToTenant then .void else .notInvalidated "RULE-HL-10"

/-- 제6조의3 계약갱신요구권 평가 입력 (Plane 1 순수 구조) -/
structure RenewalRequestInput where
  monthsBeforeExpiry     : Nat   -- 만료 전 잔여 개월 수 (2 <= m <= 6)
  alreadyUsedCount       : Nat   -- 기존 행사 횟수 (0이어야 행사 가능)
  overdueRentMonths      : Nat   -- 1호: 2기 차임 연체 여부
  actualResidenceStatus  : EpistemicStatus HLActor -- 8호: 임대인 실거주 (입증책임: 임대인)
  otherRefusalEstablished : Bool -- 기타 2~7호, 9호 거절 사유 성립 여부
  deriving Repr

inductive RenewalOutcome where
  | renewedTwoYears
  | rejectedByPeriod
  | rejectedByLimitOnce
  | refusedByStatutoryGround
  deriving Repr, DecidableEq

/-- 제6조의3 제1·2항 순수 성문법 평가 함수 -/
def evalRenewalRequest (inp : RenewalRequestInput) : RenewalOutcome :=
  if inp.alreadyUsedCount >= 1 then
    .rejectedByLimitOnce
  else if !(2 <= inp.monthsBeforeExpiry && inp.monthsBeforeExpiry <= 6) then
    .rejectedByPeriod
  else if inp.overdueRentMonths >= 2 || inp.actualResidenceStatus.resolvesTo || inp.otherRefusalEstablished then
    .refusedByStatutoryGround
  else
    .renewedTwoYears

/-- 제6조의3 제6항: 실거주 허위 거절 손해배상 법정 산정액 (1·2·3호 중 최댓값) -/
def calcArt6_3Damages
    (monthlyConvertedRent : Nat)
    (thirdPartyMonthlyRentDiff : Nat)
    (actualDamages : Nat) : Nat :=
  let c1 := monthlyConvertedRent * 3
  let c2 := thirdPartyMonthlyRentDiff * 24
  Nat.max c1 (Nat.max c2 actualDamages)

/-- Plane 1 빈 슬롯 선언 예시 (제6조의3 제1항 제8호 실거주 목적) -/
def slotActualResidence : StatutorySlot := {
  slotId := "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE"
  label  := "임대인(직계존속·직계비속 포함)이 목적 주택에 실제 거주하려는 경우"
  kind   := .normativeSlot "landlord"
  source := {
    statuteId     := "KR-LAW-HOUSING-LEASE"
    articlePath   := "제6조의3 제1항 제8호"
    effectiveFrom := { year := 2020, month := 7, day := 31 }
    effectiveTo   := none
    verbatimHash  := "de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0"
  }
}

end LexKernel.HousingLease
