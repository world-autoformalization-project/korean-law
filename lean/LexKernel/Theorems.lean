import LexKernel.Core
import LexKernel.Semantics.Approx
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
open LexKernel.Semantics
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

/-!
## v0.5 / v0.6: End-to-End Epistemic (L1) & Adjudicative (L2/L3) Rule Activation Invariants
-/

/-- 정리 16 (End-to-End 생성 IR 증명 — 제7조 제2항 활성화 불변식, Layer 1 Epistemic):
    자동 투영된 Layer 1 규칙 평가기 `evalEpistemic_RULE_HL_7_1`이 참(`.tTrue`)으로 활성화되면,
    요청 차임(`req`)은 반드시 현재 차임(`curr`) 이상이며 법정 5%(1/20) 및 관할 시·도 조례 상한 이하이다. -/
theorem generated_art7_active_implies_within_legal_and_ordinance_cap
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1)
    (curr req ordBps : Int)
    (hCurr : inp.currentRentWon = .num curr)
    (hReq  : inp.requestedRentWon = .num req)
    (hOrd  : inp.localOrdinanceCapBps = .num ordBps)
    (hAct  : LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 inp = .tTrue) :
    curr <= req ∧
    req <= curr + intFloorDiv curr 20 ∧
    req <= curr + intFloorDiv (curr * ordBps) 10000 := by
  unfold LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 at hAct
  have hPre := k3And2_eq_true_left hAct
  unfold LexKernel.Generated.HousingLease.evalPreconditionsEpistemic_RULE_HL_7_1 at hPre
  have hTail1 := k3And2_eq_true_right hPre
  have hTail2 := k3And2_eq_true_right hTail1
  have hCapBranch := k3And2_eq_true_left hTail2
  rw [hCurr, hReq, hOrd] at hCapBranch
  dsimp [NullableInt.isPresent, NullableInt.toApproxInt, NullableInt.evalNullCmpEpistemicApprox, evalMismatchCmpApprox] at hCapBranch
  simp only [Bool.true_or, evalGuardedFallback, aiIf, aiMul_exact,
    aiFdiv_exact_pos curr 20 (by omega), aiFdiv_exact_pos (curr * ordBps) 10000 (by omega),
    aiMin_exact, aiAdd_exact] at hCapBranch
  have hGe := k3And2_eq_true_left hCapBranch
  have hLe := k3And2_eq_true_left (k3And2_eq_true_right hCapBranch)
  have hGeInt : req >= curr := approxBoolToTruth3_aiGe_exact hGe
  have hLeInt : req <= curr + intMin (intFloorDiv curr 20) (intFloorDiv (curr * ordBps) 10000) :=
    approxBoolToTruth3_aiLe_exact hLe
  have hMinL := intMin_le_left (intFloorDiv curr 20) (intFloorDiv (curr * ordBps) 10000)
  have hMinR := intMin_le_right (intFloorDiv curr 20) (intFloorDiv (curr * ordBps) 10000)
  refine ⟨by omega, by omega, by omega⟩

/-- 정리 17 (End-to-End 생성 IR 증명 — P0-2 조례 상한 비율 우회 원천 불가):
    정규 원화 금액이 시·도 조례 상한을 초과하는 경우, 보조 비율(`requestedIncreaseRatioPct`)에
    어떠한 값을 입력하더라도 `RULE-HL-7-1`은 결코 활성화(`.tTrue`)될 수 없다. -/
theorem generated_art7_ordinance_cap_cannot_be_bypassed_by_ratio
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1)
    (curr req ordBps : Int)
    (hCurr : inp.currentRentWon = .num curr)
    (hReq  : inp.requestedRentWon = .num req)
    (hOrd  : inp.localOrdinanceCapBps = .num ordBps)
    (hExceed : req > curr + intFloorDiv (curr * ordBps) 10000) :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 inp ≠ .tTrue := by
  intro hAct
  have hInv := generated_art7_active_implies_within_legal_and_ordinance_cap inp curr req ordBps hCurr hReq hOrd hAct
  omega

/-- 정리 18 (End-to-End 생성 IR 증명 — S1 AFT 조례 미입력 불확실성 보존):
    현재 차임이 0원이 아닐 때(`inp.currentRentWon ≠ .num 0`) 관할 시·도 조례 존재 여부가 미입력(`.missing`)이면,
    정규 금액 경로든 보조 비율 경로든 조례가 없는 것처럼 가정하여 `RULE-HL-7-1`을 활성화(`.tTrue`)할 수 없다. -/
theorem generated_art7_unknown_ordinance_stays_not_active
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1)
    (hOrdMissing : inp.localOrdinanceCapBps = .missing)
    (hCurrNonZero : inp.currentRentWon ≠ .num 0) :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 inp ≠ .tTrue := by
  intro hAct
  unfold LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 at hAct
  have hPre := k3And2_eq_true_left hAct
  unfold LexKernel.Generated.HousingLease.evalPreconditionsEpistemic_RULE_HL_7_1 at hPre
  have hCap := k3And2_eq_true_left (k3And2_eq_true_right (k3And2_eq_true_right hPre))
  rw [hOrdMissing] at hCap
  cases hGuard : ((inp.currentRentWon.isPresent || inp.hasEvent_currentRentWon) || (inp.requestedRentWon.isPresent || inp.hasEvent_requestedRentWon))
  · rw [hGuard] at hCap
    dsimp [evalGuardedFallback, NullableInt.evalNullCmpEpistemicApprox, NullableInt.toApproxInt] at hCap
    have hRatio := k3And2_eq_true_left (k3And2_eq_true_right hCap)
    have hMinLo := aiMin_unbounded_lo_right
      (ApproxResult.ok (ApproxInt.exact (500 : Int)))
      (ApproxResult.ok ApproxInt.top)
      (fun v hv => by injection hv with h; subst h; rfl)
    have hIfLo := aiIf_unknown_unbounded_lo_left _ (ApproxResult.ok (ApproxInt.exact (500 : Int))) hMinLo rfl
    exact approxBoolToTruth3_aiLe_unbounded_lo _ _ hIfLo hRatio
  · rw [hGuard] at hCap
    dsimp [evalGuardedFallback, NullableInt.evalNullCmpEpistemicApprox] at hCap
    have hMiss : NullableInt.missing.toApproxInt = ApproxResult.ok ApproxInt.top := rfl
    rw [hMiss] at hCap
    have hLe := k3And2_eq_true_left (k3And2_eq_true_right hCap)
    have hCase : ∀ (a : ApproxResult ApproxInt),
        (a.canErr = true ∨ (a.val.isSome = true ∧ a.val ≠ some (ApproxInt.exact 0))) →
        approxBoolToTruth3 (aiLe inp.requestedRentWon.toApproxInt
          (aiAdd a (aiIf (ApproxResult.ok .tUnknown)
            (aiMin (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20)))
              (aiFdiv (aiMul a (ApproxResult.ok ApproxInt.top)) (ApproxResult.ok (ApproxInt.exact 10000))))
            (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20)))))) ≠ .tTrue := by
      intro a ha
      rcases ha with hErr | ⟨hSome, hNe0⟩
      · have hAddErr : (aiAdd a (aiIf (ApproxResult.ok .tUnknown)
            (aiMin (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20)))
              (aiFdiv (aiMul a (ApproxResult.ok ApproxInt.top)) (ApproxResult.ok (ApproxInt.exact 10000))))
            (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20))))).canErr = true := by
          simp [aiAdd, hErr]
        rw [approxBoolToTruth3_aiLe_err_right _ _ hAddErr]
        intro hc; cases hc
      · have hMulLo := aiMul_top_right_unbounded_lo a hNe0
        have hDivLo := aiFdiv_unbounded_lo_left _ 10000 (by omega) hMulLo
        have hMinLo := aiMin_unbounded_lo_right (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20))) _ hDivLo
        have hMinSome : (aiMin (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20)))
            (aiFdiv (aiMul a (ApproxResult.ok ApproxInt.top)) (ApproxResult.ok (ApproxInt.exact 10000)))).val.isSome = true := by
          cases haVal : a.val with
          | none => rw [haVal] at hSome; cases hSome
          | some va =>
            have hDiv20Some : (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20))).val.isSome = true := by
              unfold aiFdiv ApproxResult.ok
              rw [haVal]
              cases va.lo <;> cases va.hi <;> rfl
            have hDiv10kSome : (aiFdiv (aiMul a (ApproxResult.ok ApproxInt.top)) (ApproxResult.ok (ApproxInt.exact 10000))).val.isSome = true := by
              unfold aiFdiv aiMul ApproxResult.ok
              rw [haVal]
              dsimp only
              cases (aiMulInterval va ApproxInt.top).lo <;> cases (aiMulInterval va ApproxInt.top).hi <;> rfl
            unfold aiMin
            cases h1 : (aiFdiv a (ApproxResult.ok (ApproxInt.exact 20))).val with
            | none => rw [h1] at hDiv20Some; cases hDiv20Some
            | some _ =>
              cases h2 : (aiFdiv (aiMul a (ApproxResult.ok ApproxInt.top)) (ApproxResult.ok (ApproxInt.exact 10000))).val with
              | none => rw [h2] at hDiv10kSome; cases hDiv10kSome
              | some _ => rfl
        have hIfLo := aiIf_unknown_unbounded_lo_left _ _ hMinLo hMinSome
        have hAddLo := aiAdd_unbounded_lo_right a _ hIfLo
        exact approxBoolToTruth3_aiLe_unbounded_lo _ _ hAddLo
    apply hCase inp.currentRentWon.toApproxInt
    cases hC : inp.currentRentWon with
    | missing => right; exact ⟨rfl, fun h => by cases h⟩
    | nullVal => left; rfl
    | num curr =>
      right
      refine ⟨rfl, fun h => ?_⟩
      injection h with h1
      injection h1 with h2 _
      injection h2 with h3
      exact hCurrNonZero (by rw [hC, h3])
    | epistemic s =>
      dsimp [NullableInt.toApproxInt]
      cases s.resolvesTo3Opt none with
      | tUnknown => right; exact ⟨rfl, fun h => by cases h⟩
      | tTrue => left; rfl
      | tFalse => left; rfl
    exact hLe

/-- 정리 19 (End-to-End 생성 IR 증명 — 제6조의3 제1·2항 활성화 불변식):
    자동 투영된 `evalEpistemic_RULE_HL_6_3_1`이 참(`.tTrue`)으로 활성화되면,
    임차인의 갱신요구 의사표시가 성립하고(`evalEpistemic = .tTrue`), 1회 미만 사용(`∃ u, u < 1`),
    그리고 2기 미만 연체(`∃ m, m < 2`)가 반드시 성립한다. -/
theorem generated_art6_3_active_implies_once_and_no_overdue
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1)
    (hAct : LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 inp = .tTrue) :
    inp.tenantDemandedRenewal.evalEpistemic none = .tTrue ∧
    (∃ u, inp.renewalUsedCount = .num u ∧ u < 1) ∧
    (∃ m, inp.overdueRentMonths = .num m ∧ m < 2) := by
  unfold LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 at hAct
  have hPre := k3And2_eq_true_left hAct
  have hExcFalse := k3Not_eq_true_iff (k3And2_eq_true_right hAct)
  unfold LexKernel.Generated.HousingLease.evalPreconditionsEpistemic_RULE_HL_6_3_1 at hPre
  have hUsed := k3And2_eq_true_left (k3And2_eq_true_right hPre)
  have hDem := k3And2_eq_true_left (k3And2_eq_true_right (k3And2_eq_true_right hPre))
  unfold LexKernel.Generated.HousingLease.evalExceptionsEpistemic_RULE_HL_6_3_1 at hExcFalse
  have hOverdueFalse := k3Or2_eq_false_left hExcFalse
  exact ⟨
    hDem,
    nullableInt_evalIntCmpEpistemic_lt_eq_true_elim hUsed,
    nullableInt_evalIntCmpEpistemic_ge_eq_false_elim_ex hOverdueFalse
  ⟩

/-- 정리 20 (End-to-End 생성 IR 증명 — 제6조의3 역법 기간 도과 우회 불가, L1·L2·L3 동시 증명):
    만료일이 제공되어 정규 역법 기간(만료 6~2개월 전) 검사가 거짓(`some false`)이면,
    근사 `monthsBeforeExpiry`에 어떤 값을 넣어도 L1/L2 모두 `.tFalse`이고 L3는 `false`이다. -/
theorem generated_art6_3_expired_window_cannot_be_bypassed
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1)
    (hHasExpiry : inp.hasEvent_leaseExpiryDate = true)
    (hExpired : inp.temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 = some false) :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 inp = .tFalse ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1 inp = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1 inp = false := by
  refine ⟨?_, ?_, ?_⟩
  · unfold LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1
    unfold LexKernel.Generated.HousingLease.evalPreconditionsEpistemic_RULE_HL_6_3_1
    rw [hHasExpiry, hExpired]
    simp [Bool.true_or, evalGuardedFallback, optBoolToTruth3, k3And, k3And2]
  · unfold LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1
    unfold LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_6_3_1
    rw [hHasExpiry, hExpired]
    simp [Bool.true_or, evalGuardedFallback, optBoolToTruth3, k3And, k3And2]
  · unfold LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1
    unfold LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_6_3_1
    rw [hHasExpiry, hExpired]
    simp [Bool.true_or, evalGuardedFallback, optBoolToTruth3, k3And, k3And2, isBurdenActive]

/-- 정리 21 (End-to-End 생성 IR 증명 — 시행령 제10·11조 후속 임차인 최우선변제 배제, L1·L2·L3 동시 증명):
    임차권등기 완료 주택의 후속 임차인(`subsequentToLeaseholdRegOrder = .boolVal true`)에 대하여
    자동 투영된 2023 시행령 소액임차인 최우선변제 규칙은 L1/L2 `.tFalse` 및 L3 `false`이다. -/
theorem generated_decree_2023_subsequent_tenant_excluded
    (inp : LexKernel.Generated.HousingLeaseDecree.Input_RULE_HL_DEC_10_11_2023)
    (hSubseq : inp.subsequentToLeaseholdRegOrder = .boolVal true) :
    LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2023 inp = .tFalse ∧
    LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2023 inp = .tFalse ∧
    LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2023 inp = false := by
  refine ⟨?_, ?_, ?_⟩
  · unfold LexKernel.Generated.HousingLeaseDecree.evalEpistemic_RULE_HL_DEC_10_11_2023
    unfold LexKernel.Generated.HousingLeaseDecree.evalExceptionsEpistemic_RULE_HL_DEC_10_11_2023
    rw [hSubseq]
    cases LexKernel.Generated.HousingLeaseDecree.evalPreconditionsEpistemic_RULE_HL_DEC_10_11_2023 inp <;> rfl
  · unfold LexKernel.Generated.HousingLeaseDecree.evalAdjudicative_RULE_HL_DEC_10_11_2023
    unfold LexKernel.Generated.HousingLeaseDecree.evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2023
    rw [hSubseq]
    cases LexKernel.Generated.HousingLeaseDecree.evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2023 inp <;> rfl
  · unfold LexKernel.Generated.HousingLeaseDecree.evalBurdenActive_RULE_HL_DEC_10_11_2023
    unfold LexKernel.Generated.HousingLeaseDecree.evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2023
    rw [hSubseq]
    cases LexKernel.Generated.HousingLeaseDecree.evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2023 inp <;> rfl

/-- 정리 22 (v0.6 End-to-End Adjudicative 증명 — 제3조의3 제1·2항 법원 발령 권한 `proponentParty = "tenant"`):
    임차인의 소명(`causePrimaFacieShown`)이 진위불명(`.unproven "tenant" .primaFacie`)이면,
    법원 발령 권한 규범(`RULE-HL-3_3-1-ORDER`)은 L2 Adjudicative `.tFalse` 및 L3 `false`이다. -/
theorem generated_art3_3_1_order_tenant_unproven_not_active
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_3_3_1_ORDER)
    (hUnproven : inp.causePrimaFacieShown = .epistemic (.unproven "tenant" .primaFacie)) :
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_3_1_ORDER inp = .tFalse ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_3_1_ORDER inp = false := by
  unfold LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_3_3_1_ORDER
  unfold LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_3_3_1_ORDER
  unfold LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_3_3_1_ORDER
  unfold LexKernel.Generated.HousingLease.evalExceptionsAdjudicative_RULE_HL_3_3_1_ORDER
  rw [hUnproven]
  cases hApp : (inp.leaseholdRegApplicationFiled.evalAdjudicative none none "tenant" .preconditions false none) <;> decide

/-- 정리 23 (v0.6 보편 양화 End-to-End Layer 1 vs Layer 2/3 분리 증명 — 제6조의3 제1항 제8·9호 증명책임 귀결):
    임차인이 임의의 1회 미만 갱신횟수(`u < 1`), 2기 미만 연체(`m < 2`) 및 1~7호 거절사유 부존재 하에
    갱신요구를 행사할 때, 임대인의 실거주·중대사유 슬롯이 임의의 증명도·호출자 부담자로 `.unproven`이면
    (법정 제2계층 부담자 `"landlord"` 우선), L1은 `.tUnknown`을 보존하되 L2는 `.tTrue`, L3는 `true`이다. -/
theorem generated_art6_3_unproven_residence_adjudicative_active
    (u m : Int) (hU : u < 1) (hM : m < 2)
    (hasDemandEvent : Bool) (mbExp : NullableInt)
    (b1 b2 : String) (std1 std2 : ProofStandard) :
    let inp : LexKernel.Generated.HousingLease.Input_RULE_HL_6_3_1 := {
      hasEvent_leaseExpiryDate := true
      hasEvent_renewalDemandDate := hasDemandEvent
      temporal_window_leaseExpiryDate_renewalDemandDate_n_6_n_2 := some true
      monthsBeforeExpiry := mbExp
      renewalUsedCount := .num u
      tenantDemandedRenewal := .boolVal true
      overdueRentMonths := .num m
      fraudulentLease := .boolVal false
      agreedCompensation := .boolVal false
      unauthorizedSublease := .boolVal false
      grossNegligenceDamage := .boolVal false
      housingDestroyed := .boolVal false
      demolitionOrReconstruction := .boolVal false
      slot_HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE := .epistemic (.unproven b1 std1)
      slot_HL_SLOT_6_3_1_9_SERIOUS_REASON := .epistemic (.unproven b2 std2)
    }
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1 inp = .tUnknown ∧
    LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1 inp = .tTrue ∧
    LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1 inp = true := by
  have hLt : (if u < (1 : Int) then Truth3.tTrue else .tFalse) = .tTrue := if_pos hU
  have hGe : (if m >= (2 : Int) then Truth3.tTrue else .tFalse) = .tFalse := if_neg (by omega)
  have hLandlord : normalizeBearer (some "landlord") = some "landlord" := by decide
  refine ⟨?_, ?_, ?_⟩
  · simp [
      LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_6_3_1,
      LexKernel.Generated.HousingLease.evalPreconditionsEpistemic_RULE_HL_6_3_1,
      LexKernel.Generated.HousingLease.evalExceptionsEpistemic_RULE_HL_6_3_1,
      Bool.true_or, evalGuardedFallback, optBoolToTruth3,
      NullableInt.evalIntCmpEpistemic, evalIntCmp,
      EpistemicInput.evalEpistemic, SlotInput.evalEpistemic, EpistemicStatus.resolvesTo3Opt,
      hLt, hGe, k3And, k3And2, k3Or, k3Or2, k3Not
    ]
  · simp [
      LexKernel.Generated.HousingLease.evalAdjudicative_RULE_HL_6_3_1,
      LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_6_3_1,
      LexKernel.Generated.HousingLease.evalExceptionsAdjudicative_RULE_HL_6_3_1,
      Bool.true_or, evalGuardedFallback, optBoolToTruth3,
      NullableInt.evalIntCmpAdjudicative, evalIntCmp,
      EpistemicInput.evalAdjudicative, SlotInput.evalAdjudicative,
      EpistemicStatus.evalAdjudicative, EpistemicStatus.resolvesTo3Opt,
      resolveEffectiveBearer, hLandlord, resolveUnprovenUnderBurden,
      hLt, hGe, k3And, k3And2, k3Or, k3Or2, k3Not
    ]
  · simp [
      LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_6_3_1,
      LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_6_3_1,
      LexKernel.Generated.HousingLease.evalExceptionsAdjudicative_RULE_HL_6_3_1,
      isBurdenActive, Bool.true_or, evalGuardedFallback, optBoolToTruth3,
      NullableInt.evalIntCmpAdjudicative, evalIntCmp,
      EpistemicInput.evalAdjudicative, SlotInput.evalAdjudicative,
      EpistemicStatus.evalAdjudicative, EpistemicStatus.resolvesTo3Opt,
      resolveEffectiveBearer, hLandlord, resolveUnprovenUnderBurden,
      hLt, hGe, k3And, k3And2, k3Or, k3Or2, k3Not
    ]

/-- 정리 24 (v0.6 End-to-End Adjudicative 증명 — 제7조 제2항 조례 상한은 절차적 증명책임 해소 하에서도 불변):
    Layer 2 `evalAdjudicative_RULE_HL_7_1` 또는 Layer 3 `evalBurdenActive_RULE_HL_7_1`이 활성화되면,
    요청 차임은 여전히 법정 5% 및 관할 시·도 조례 상한 이하임이 보장된다. -/
theorem generated_art7_ordinance_cap_holds_adjudicative
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1)
    (curr req ordBps : Int)
    (hCurr : inp.currentRentWon = .num curr)
    (hReq  : inp.requestedRentWon = .num req)
    (hOrd  : inp.localOrdinanceCapBps = .num ordBps)
    (hAct  : LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 inp = true) :
    curr <= req ∧
    req <= curr + intFloorDiv curr 20 ∧
    req <= curr + intFloorDiv (curr * ordBps) 10000 := by
  unfold LexKernel.Generated.HousingLease.evalBurdenActive_RULE_HL_7_1 at hAct
  unfold isBurdenActive at hAct
  unfold LexKernel.Generated.HousingLease.evalExceptionsAdjudicative_RULE_HL_7_1 at hAct
  have hPre : LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_7_1 inp = .tTrue := by
    cases h : LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_7_1 inp <;> simp [h] at hAct ⊢
  unfold LexKernel.Generated.HousingLease.evalPreconditionsAdjudicative_RULE_HL_7_1 at hPre
  have hTail1 := k3And2_eq_true_right hPre
  have hTail2 := k3And2_eq_true_right hTail1
  have hCapBranch := k3And2_eq_true_left hTail2
  rw [hCurr, hReq, hOrd] at hCapBranch
  dsimp [NullableInt.isPresent, NullableInt.toApproxInt, NullableInt.evalNullCmpEpistemicApprox, evalMismatchCmpApprox] at hCapBranch
  simp only [Bool.true_or, evalGuardedFallback, aiIf, aiMul_exact,
    aiFdiv_exact_pos curr 20 (by omega), aiFdiv_exact_pos (curr * ordBps) 10000 (by omega),
    aiMin_exact, aiAdd_exact] at hCapBranch
  have hGe := k3And2_eq_true_left hCapBranch
  have hLe := k3And2_eq_true_left (k3And2_eq_true_right hCapBranch)
  have hGeInt : req >= curr := approxBoolToTruth3_aiGe_exact hGe
  have hLeInt : req <= curr + intMin (intFloorDiv curr 20) (intFloorDiv (curr * ordBps) 10000) :=
    approxBoolToTruth3_aiLe_exact hLe
  have hMinL := intMin_le_left (intFloorDiv curr 20) (intFloorDiv (curr * ordBps) 10000)
  have hMinR := intMin_le_right (intFloorDiv curr 20) (intFloorDiv (curr * ordBps) 10000)
  refine ⟨by omega, by omega, by omega⟩

/-- 정리 25 (v0.7 S1 AFT 구간 정밀도 우위 — 조례 미입력 시에도 법정 5% 초과 요청은 확정 거짓 `.tFalse`):
    관할 시·도 조례 상한이 미입력(`.missing`)이더라도, 요청 차임이 법률 본문의 5% 상한(`curr + floor(curr/20)`)을
    엄격히 초과하면 AFT 구간 상한 `[−∞, curr + floor(curr/20)]`에 의해 `evalEpistemic_RULE_HL_7_1`은
    미확정(`.tUnknown`)이 아니라 확정 거짓(`.tFalse`)으로 판정된다. -/
theorem generated_art7_exceeding_5pct_false_even_if_ordinance_unknown
    (inp : LexKernel.Generated.HousingLease.Input_RULE_HL_7_1)
    (curr req : Int)
    (hCurr : inp.currentRentWon = .num curr)
    (hReq  : inp.requestedRentWon = .num req)
    (hOrdMissing : inp.localOrdinanceCapBps = .missing)
    (hExceed5 : req > curr + intFloorDiv curr 20) :
    LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1 inp = .tFalse := by
  unfold LexKernel.Generated.HousingLease.evalEpistemic_RULE_HL_7_1
  unfold LexKernel.Generated.HousingLease.evalPreconditionsEpistemic_RULE_HL_7_1
  unfold LexKernel.Generated.HousingLease.evalExceptionsEpistemic_RULE_HL_7_1
  rw [hCurr, hReq, hOrdMissing]
  dsimp [NullableInt.isPresent, NullableInt.toApproxInt, NullableInt.evalNullCmpEpistemicApprox]
  simp only [Bool.true_or, evalGuardedFallback, aiFdiv_exact_pos curr 20 (by omega)]
  have hLeFalse :
      approxBoolToTruth3 (aiLe (ApproxResult.ok (ApproxInt.exact req))
        (aiAdd (ApproxResult.ok (ApproxInt.exact curr))
          (aiIf (ApproxResult.ok .tUnknown)
            (aiMin (ApproxResult.ok (ApproxInt.exact (intFloorDiv curr 20)))
              (aiFdiv (aiMul (ApproxResult.ok (ApproxInt.exact curr)) (ApproxResult.ok ApproxInt.top))
                (ApproxResult.ok (ApproxInt.exact 10000))))
            (ApproxResult.ok (ApproxInt.exact (intFloorDiv curr 20)))))) = .tFalse := by
    by_cases hZero : curr = 0
    · subst hZero
      have hMul0 : aiMul (ApproxResult.ok (ApproxInt.exact 0)) (ApproxResult.ok ApproxInt.top) =
          ApproxResult.ok (ApproxInt.exact 0) := rfl
      rw [hMul0, aiFdiv_exact_pos 0 10000 (by omega)]
      have hF0 : intFloorDiv 0 20 = 0 := rfl
      have hF1 : intFloorDiv 0 10000 = 0 := rfl
      rw [hF0, hF1] at hExceed5 ⊢
      apply approxBoolToTruth3_aiLe_hi_exceeded req 0 _ _ rfl (by omega)
      refine ⟨ApproxInt.exact 0, rfl, rfl, Int.le_refl 0⟩
    · have hNe0 : (ApproxInt.exact curr == ApproxInt.exact 0) = false := by
        cases h : (ApproxInt.exact curr == ApproxInt.exact 0)
        · rfl
        · have hEq := eq_of_beq h; injection hEq with h1 _; injection h1 with h2; exact absurd h2 hZero
      have hMulTop : aiMul (ApproxResult.ok (ApproxInt.exact curr)) (ApproxResult.ok ApproxInt.top) =
          ApproxResult.ok ApproxInt.top := by
        have hNeB : (ApproxInt.top == ApproxInt.exact 0) = false := rfl
        dsimp only [aiMul, aiMulInterval, ApproxResult.ok]
        rw [hNe0, hNeB]
        simp [ApproxInt.top]
      have hDivTop : aiFdiv (ApproxResult.ok ApproxInt.top) (ApproxResult.ok (ApproxInt.exact 10000)) =
          ApproxResult.ok ApproxInt.top := rfl
      rw [hMulTop, hDivTop]
      apply approxBoolToTruth3_aiLe_hi_exceeded req (curr + intFloorDiv curr 20) _ _ rfl (by omega)
      refine ⟨{ lo := none, hi := some (curr + intFloorDiv curr 20) }, ?_, rfl, trivial⟩
      simp [aiMin, aiMinInterval, optMinLo, optMinHi, aiIf, joinApproxInt, optMaxHi, aiAdd, aiAddInterval,
        optAddLo, optAddHi, ApproxResult.ok, ApproxInt.exact, ApproxInt.top, intMax, Int.le_refl]
  rw [hLeFalse]
  cases inp.slot_HL_SLOT_7_1_INAPPROPRIATE_RENT.evalEpistemic (some .highProbability) <;>
  cases (if (inp.hasEvent_lastRentAgreementOrIncreaseDate = true) then
      optBoolToTruth3 inp.temporal_periodElapsed_lastRentAgreementOrIncreaseDate_n_1_years_excStart_noHol_excExp_asOf_asOf
    else inp.monthsSinceLastIncrease.evalIntCmpEpistemic none .ge 12) <;>
  cases approxBoolToTruth3 (aiGe (ApproxResult.ok (ApproxInt.exact req)) (ApproxResult.ok (ApproxInt.exact curr))) <;>
  rfl

end LexKernel.Theorems
