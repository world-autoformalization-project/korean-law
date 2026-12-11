import LexKernel.Core
import LexKernel.HousingLease

/-!
# LexKernel.Theorems — 「주택임대차보호법」 Plane 1 기계 검증 정리 (Lean 4)

모든 정리는 Lean 4 커널이 기계적으로 검증합니다 (`lake build`).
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

end LexKernel.Theorems
