import LexKernel.Core
import LexKernel.HousingLease
import LexKernel.Generated.HousingLease
import LexKernel.Generated.HousingLeaseDecree

/-!
# LexKernel.Theorems — 「주택임대차보호법」 Plane 1 기계 검증 정리 (Lean 4)

모든 정리는 Lean 4 커널이 기계적으로 검증합니다 (`lake build`).
v0.4: 수기 모델(`LexKernel.HousingLease`)뿐 아니라 TS IR에서 자동 투영된
`LexKernel.Generated.HousingLease` 및 `LexKernel.Generated.HousingLeaseDecree`에 대해
직접 핵심 성문법 불변식을 증명하여 TS IR ↔ Lean 증명 간 단절을 제거합니다.
-/

namespace LexKernel.Theorems

open LexKernel
open LexKernel.HousingLease

/-- 정리 1 (제10조 편면적 강행규정): 법에 위반되고 임차인에게 불리한 약정은 항상 당연 무효(`.void`)이다. -/
theorem art10_unfavorable_clause_void :
    evalArt10Validity true true = .void := rfl

/-- 정리 2 (제10조 비대칭성): 법과 다른 약정이라도 임차인에게 불리하지 않으면
    제10조에 의하여 무효가 되지는 않는다(`.notInvalidated "RULE-HL-10"` — 타 법령상 무효 가능성은 유보). -/
theorem art10_favorable_clause_not_invalidated (violates : Bool) :
    evalArt10Validity violates false = .notInvalidated "RULE-HL-10" := by
  cases violates <;> rfl

/-- 정리 3 (제3조 제1항 vs 민법 물권변동 — 전세사기 Race Condition 존재성):
    임차인이 day d에 인도·전입신고를 마치고 임대인이 같은 날 d에 근저당을 설정하면,
    근저당의 효력 발생일(d)이 대항력 발생일(d + 1)보다 항상 앞선다. -/
theorem art3_same_day_mortgage_race_exists (d : Nat) :
    mortgageEffectiveDay d < opposingPowerEffectiveDay d := by
  unfold mortgageEffectiveDay opposingPowerEffectiveDay
  omega

/-- 정리 4 (개정안 검증): 대항력 효력을 전입신고 당일(d)로 개정하면
    같은 날 설정된 근저당이 임차인보다 엄격히 선순위가 되는 경합이 사라진다. -/
theorem art3_amendment_eliminates_same_day_race (d : Nat) :
    ¬ (mortgageEffectiveDay d < amendedOpposingPowerEffectiveDay d) := by
  unfold mortgageEffectiveDay amendedOpposingPowerEffectiveDay
  omega

/-- 정리 5 (제8조 + 시행령 제10조 제2항): 최우선변제금은 어떤 조건에서도 주택가액의 1/2을 초과하지 않는다. -/
theorem art8_super_priority_never_exceeds_half_house_value
    (hasOpposing : Bool) (subsequentReg : Bool) (mDate : Date)
    (r : Region) (deposit houseValue : Nat) :
    calcSuperPriorityAmount hasOpposing subsequentReg mDate r deposit houseValue <= houseValue / 2 := by
  unfold calcSuperPriorityAmount
  split
  · exact Nat.zero_le _
  · split
    · exact Nat.zero_le _
    · split
      · exact Nat.min_le_right _ _
      · exact Nat.zero_le _

/-- 정리 6 (제3조의3 제6항 배제): 임차권등기가 끝난 주택의 후속 임차인은 제8조 최우선변제권이 0원이다. -/
theorem art3_3_subsequent_tenant_no_super_priority
    (hasOpposing : Bool) (mDate : Date) (r : Region) (deposit houseValue : Nat) :
    calcSuperPriorityAmount hasOpposing true mDate r deposit houseValue = 0 := by
  unfold calcSuperPriorityAmount
  cases hasOpposing <;> rfl

/-- 정리 7 (제7조 제2항 5% 증액 상한): 증액 후 차임 상한은 항상 기준 차임 이상이며, 증액분은 기준 차임의 1/20 이하이다. -/
theorem art7_rent_increase_cap_sound (base : Nat) :
    base <= maxRentAfterIncrease base ∧ maxRentIncrease base * 20 <= base := by
  unfold maxRentAfterIncrease maxRentIncrease
  omega

/-- 정리 8 (제6조의3 제2항 1회 행사 제한): 이미 1회 이상 계약갱신요구권을 행사한 경우 재행사는 거부된다. -/
theorem art6_3_renewal_max_once (inp : RenewalRequestInput) (hUsed : inp.alreadyUsedCount >= 1) :
    evalRenewalRequest inp = .rejectedByLimitOnce := by
  unfold evalRenewalRequest
  simp [hUsed]

/-- 정리 9 (제6조의3 제1항 제8호 입증책임 귀결):
    임차인이 기한 내(2~6개월 전) 최초 행사하고 연체 등 타 거절 사유가 없을 때,
    임대인의 실거주 목적이 입증 부족(`.unproven`)이면 갱신거절이 성립하지 않고 2년 갱신된다. -/
theorem art6_3_unproven_actual_residence_renews
    (m : Nat) (hLow : 2 <= m) (hHigh : m <= 6) :
    evalRenewalRequest {
      monthsBeforeExpiry      := m
      alreadyUsedCount        := 0
      overdueRentMonths       := 0
      actualResidenceStatus   := .unproven .landlord .highProbability
      otherRefusalEstablished := false
    } = .renewedTwoYears := by
  unfold evalRenewalRequest EpistemicStatus.resolvesTo
  simp [hLow, hHigh]

/-- 정리 10 (제6조의3 제6항 손해배상 3중 하한):
    법정 손해배상액은 1호(3개월분), 2호(차액 2년분), 3호(실제손해액) 모두 이상이다. -/
theorem art6_3_damages_ge_all_floors (monthly diff actual : Nat) :
    monthly * 3 <= calcArt6_3Damages monthly diff actual ∧
    diff * 24 <= calcArt6_3Damages monthly diff actual ∧
    actual <= calcArt6_3Damages monthly diff actual := by
  unfold calcArt6_3Damages
  dsimp
  exact ⟨
    Nat.le_max_left _ _,
    Nat.le_trans (Nat.le_max_left _ _) (Nat.le_max_right _ _),
    Nat.le_trans (Nat.le_max_right _ _) (Nat.le_max_right _ _)
  ⟩

/-!
## v0.4: TS IR → Lean 4 자동 투영 모듈(`LexKernel.Generated.*`) 직접 증명 정리
-/

/-- 정리 11 (생성 IR 직접 증명 — 제7조 제2항 조례 하향 상한):
    자동 생성된 `calc_RULE_HL_7_1_maxRentIncreaseWon`은 관할 시·도 조례가 어떤 상한(`localOrdinanceCapBps`)을
    정하더라도 법률 본문의 5%(20분의 1, 원단위 절사) 상한을 결코 초과하지 않는다("본문의 범위에서"). -/
theorem generated_art7_ordinance_never_exceeds_5pct
    (currentRentWon localOrdinanceCapBps : Int) :
    LexKernel.Generated.HousingLease.calc_RULE_HL_7_1_maxRentIncreaseWon currentRentWon localOrdinanceCapBps <=
      intFloorDiv currentRentWon 20 := by
  unfold LexKernel.Generated.HousingLease.calc_RULE_HL_7_1_maxRentIncreaseWon
  split
  · exact intMin_le_left _ _
  · exact Int.le_refl _

/-- 정리 12 (생성 IR 직접 증명 — 제6조의3 제6항 3중 하한):
    자동 생성된 `calc_RULE_HL_6_3_5_statutoryDamagesWon`은 1호(3개월분), 2호(차액 2년분), 3호(실제손해액)
    세 하한 이상임을 Lean 커널이 TS IR 투영 함수 자체에 대해 직접 검증한다. -/
theorem generated_art6_3_6_damages_ge_all_three_floors
    (actual monthly diff : Int) :
    monthly * 3 <= LexKernel.Generated.HousingLease.calc_RULE_HL_6_3_5_statutoryDamagesWon actual monthly diff ∧
    intMax 0 diff * 24 <= LexKernel.Generated.HousingLease.calc_RULE_HL_6_3_5_statutoryDamagesWon actual monthly diff ∧
    intMax 0 actual <= LexKernel.Generated.HousingLease.calc_RULE_HL_6_3_5_statutoryDamagesWon actual monthly diff := by
  unfold LexKernel.Generated.HousingLease.calc_RULE_HL_6_3_5_statutoryDamagesWon
  exact ⟨
    Int.le_trans (intMax_le_left _ _) (intMax_le_left _ _),
    Int.le_trans (intMax_le_right _ _) (intMax_le_left _ _),
    intMax_le_right _ _
  ⟩

/-- 정리 13 (생성 IR 직접 증명 — 문제 1 회귀 방지):
    자동 생성된 `RULE-HL-3-1`, `RULE-HL-4-1`, `RULE-HL-10`은 민법 제618조(`RULE-CIVIL-618`)를
    억제(override)하지 않고 누적 적용된다. -/
theorem generated_housing_lease_does_not_suppress_civil_618 :
    LexKernel.Generated.HousingLease.rule_RULE_HL_3_1.overrides = [] ∧
    LexKernel.Generated.HousingLease.rule_RULE_HL_4_1.overrides = [] ∧
    LexKernel.Generated.HousingLease.rule_RULE_HL_10.overrides = [] :=
  ⟨rfl, rfl, rfl⟩

/-- 정리 14 (생성 IR 직접 증명 — 문제 7 회귀 방지):
    자동 생성된 제3조의3 제1·2항은 임차인의 절차적 신청권(`tenant → court`)과
    법원의 명령 발령 권한(`court → landlord`)을 별도 규범으로 분리한다. -/
theorem generated_art3_3_1_separates_applicant_and_court_powers :
    LexKernel.Generated.HousingLease.rule_RULE_HL_3_3_1_APPLY.effect =
      .power "tenant" "court" "do:initiate_leasehold_registration_proceeding" ∧
    LexKernel.Generated.HousingLease.rule_RULE_HL_3_3_1_ORDER.effect =
      .power "court" "landlord" "do:issue_leasehold_registration_order" :=
  ⟨rfl, rfl⟩

/-- 정리 15 (생성 IR 직접 증명 — 문제 2 회귀 방지):
    제3조의3 제5항 본문(신규 취득)과 단서(기존 유지)가 모두 자동 투영 규칙에 포함된다. -/
theorem generated_art3_3_5_contains_acquire_and_preserve :
    LexKernel.Generated.HousingLease.allRules.any (fun r => r.id == "RULE-HL-3_3-5-ACQUIRE") = true ∧
    LexKernel.Generated.HousingLease.allRules.any (fun r => r.id == "RULE-HL-3_3-5-PRESERVE") = true := by
  decide

end LexKernel.Theorems
