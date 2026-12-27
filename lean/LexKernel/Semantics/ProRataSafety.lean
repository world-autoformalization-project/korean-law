import LexKernel.Semantics.ProRata

/-! Monotonicity, member bounds and aggregate caps for pro-rata division. -/
namespace LexKernel.Semantics
open LexKernel

private theorem nat_div_le_div_right {a b c : Nat} (h : a ≤ b) : a / c ≤ b / c := by
  by_cases hc : c = 0
  · subst hc; simp
  · have hPos : 0 < c := Nat.pos_of_ne_zero hc
    rw [Nat.le_div_iff_mul_le hPos]
    exact Nat.le_trans (Nat.div_mul_le_self a c) h

private theorem nat_div_le_div_left {a b c : Nat} (h : b ≤ c) (hb : 0 < b) : a / c ≤ a / b := by
  rw [Nat.le_div_iff_mul_le hb]
  exact Nat.le_trans (Nat.mul_le_mul_left (a / c) h) (Nat.div_mul_le_self a c)

private theorem nat_le_of_mul_le_mul_right {a b k : Nat} (h : a * k ≤ b * k) (hk : 0 < k) :
    a ≤ b := by
  by_cases hab : a ≤ b
  · exact hab
  · have hlt : b + 1 ≤ a := by omega
    have hmul : (b + 1) * k ≤ a * k := Nat.mul_le_mul_right k hlt
    rw [Nat.add_mul, Nat.one_mul] at hmul
    omega

private theorem nat_le_min {x a b : Nat} (h1 : x ≤ a) (h2 : x ≤ b) : x ≤ min a b := by
  omega

theorem proRataNat_le_claim (a s c : Nat) : proRataNat a s c ≤ a :=
  Nat.min_le_left _ _

theorem proRataNat_le_cap (a s c : Nat) : proRataNat a s c ≤ c := by
  unfold proRataNat
  by_cases h0 : a + s = 0
  · have ha : a = 0 := by omega
    subst ha; simp
  · have hPos : 0 < a + s := Nat.pos_of_ne_zero h0
    have hMul : a * c ≤ (a + s) * c := Nat.mul_le_mul_right c (Nat.le_add_right a s)
    have hDiv : (a * c) / (a + s) ≤ ((a + s) * c) / (a + s) := nat_div_le_div_right hMul
    rw [Nat.mul_div_cancel_left c hPos] at hDiv
    exact Nat.le_trans (Nat.min_le_right _ _) hDiv

theorem proRataNat_mono_cap {a s c1 c2 : Nat} (hc : c1 ≤ c2) :
    proRataNat a s c1 ≤ proRataNat a s c2 := by
  unfold proRataNat
  have hDiv : (a * c1) / (a + s) ≤ (a * c2) / (a + s) :=
    nat_div_le_div_right (Nat.mul_le_mul_left a hc)
  exact nat_le_min (Nat.min_le_left _ _) (Nat.le_trans (Nat.min_le_right _ _) hDiv)

theorem proRataNat_anti_other {a s1 s2 c : Nat} (hs : s1 ≤ s2) :
    proRataNat a s2 c ≤ proRataNat a s1 c := by
  unfold proRataNat
  by_cases ha : a = 0
  · subst ha; simp
  · have hPos : 0 < a + s1 := by omega
    have hLe : a + s1 ≤ a + s2 := Nat.add_le_add_left hs a
    have hDiv : (a * c) / (a + s2) ≤ (a * c) / (a + s1) := nat_div_le_div_left hLe hPos
    exact nat_le_min (Nat.min_le_left _ _) (Nat.le_trans (Nat.min_le_right _ _) hDiv)

theorem proRataNat_mono_claim {a1 a2 s c : Nat} (ha : a1 ≤ a2) :
    proRataNat a1 s c ≤ proRataNat a2 s c := by
  unfold proRataNat
  by_cases h1 : a1 = 0
  · subst h1; simp
  · have hPos1 : 0 < a1 := Nat.pos_of_ne_zero h1
    have hPosDen2 : 0 < a2 + s := by omega
    have hDivLe : (a1 * c) / (a1 + s) ≤ (a2 * c) / (a2 + s) := by
      rw [Nat.le_div_iff_mul_le hPosDen2]
      let q := (a1 * c) / (a1 + s)
      have hq : q * (a1 + s) ≤ a1 * c := Nat.div_mul_le_self (a1 * c) (a1 + s)
      have hStep1 : q * (a1 + s) * a2 ≤ a1 * c * a2 := Nat.mul_le_mul_right a2 hq
      have hStep2 : q * (a2 + s) * a1 ≤ q * (a1 + s) * a2 := by
        have hS : s * a1 ≤ s * a2 := Nat.mul_le_mul_left s ha
        have hExpand1 : q * (a2 + s) * a1 = q * (a2 * a1) + q * (s * a1) := by
          rw [Nat.mul_add, Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc]
        have hExpand2 : q * (a1 + s) * a2 = q * (a1 * a2) + q * (s * a2) := by
          rw [Nat.mul_add, Nat.add_mul, Nat.mul_assoc, Nat.mul_assoc]
        rw [hExpand1, hExpand2, Nat.mul_comm a2 a1]
        exact Nat.add_le_add_left (Nat.mul_le_mul_left q hS) _
      have hComb : q * (a2 + s) * a1 ≤ (a2 * c) * a1 := by
        have hComm : a1 * c * a2 = (a2 * c) * a1 := by
          rw [Nat.mul_assoc, Nat.mul_comm c a2, ← Nat.mul_assoc, Nat.mul_comm a1 a2, Nat.mul_assoc, Nat.mul_comm a1 c, ← Nat.mul_assoc]
        omega
      exact nat_le_of_mul_le_mul_right hComb hPos1
    exact nat_le_min
      (Nat.le_trans (Nat.min_le_left _ _) ha)
      (Nat.le_trans (Nat.min_le_right _ _) hDivLe)

/-- Combined 3-argument monotonicity of `proRataNat`:
    increasing in `a` and `c`, decreasing in `sOther`. -/
theorem proRataNat_mono {a1 a2 s1 s2 c1 c2 : Nat}
    (ha : a1 ≤ a2) (hs : s2 ≤ s1) (hc : c1 ≤ c2) :
    proRataNat a1 s1 c1 ≤ proRataNat a2 s2 c2 :=
  Nat.le_trans (proRataNat_mono_claim ha)
    (Nat.le_trans (proRataNat_anti_other hs) (proRataNat_mono_cap hc))

/-- Helper: integer division sub-additivity `∑ (x_i / d) ≤ (∑ x_i) / d`. -/
private theorem sum_div_le_div_sum (xs : List Nat) (d : Nat) :
    (xs.map (fun x => x / d)).sum ≤ xs.sum / d := by
  induction xs with
  | nil => simp
  | cons h t ih =>
    by_cases hd : d = 0
    · subst hd
      simp only [List.map_cons, List.sum_cons, Nat.div_zero, Nat.zero_add] at ih ⊢
      exact ih
    · have hPos : 0 < d := Nat.pos_of_ne_zero hd
      simp only [List.map_cons, List.sum_cons]
      have h1 : h / d * d ≤ h := Nat.div_mul_le_self h d
      have h2 : t.sum / d * d ≤ t.sum := Nat.div_mul_le_self t.sum d
      have hSum : (h / d + t.sum / d) * d ≤ h + t.sum := by
        rw [Nat.add_mul]; omega
      have hLe : h / d + t.sum / d ≤ (h + t.sum) / d :=
        (Nat.le_div_iff_mul_le hPos).2 hSum
      omega

private theorem sum_mul_right (xs : List Nat) (c : Nat) :
    (xs.map (fun x => x * c)).sum = xs.sum * c := by
  induction xs with
  | nil => simp
  | cons h t ih =>
    simp only [List.map_cons, List.sum_cons, ih, Nat.add_mul]

/-- Universal Realized Cap Soundness: for ANY finite list of non-negative claims `xs` with total `S = xs.sum`,
    applying `proRataNat x (S - x) c` to each claim ALWAYS keeps the total realized allocation `≤ c`! -/
theorem proRataNat_realized_sum_le_cap (xs : List Nat) (c : Nat) :
    let S := xs.sum
    (xs.map (fun x => proRataNat x (S - x) c)).sum ≤ c := by
  intro S
  by_cases hS : S ≤ c
  · have hEach : (xs.map (fun x => proRataNat x (S - x) c)).sum ≤ xs.sum := by
      have hGen : ∀ (ys : List Nat), (ys.map (fun x => proRataNat x (S - x) c)).sum ≤ ys.sum := by
        intro ys
        induction ys with
        | nil => simp
        | cons h t ih =>
          simp only [List.map_cons, List.sum_cons]
          have := proRataNat_le_claim h (S - h) c
          omega
      exact hGen xs
    exact Nat.le_trans hEach hS
  · have hPosS : 0 < S := by omega
    have hStep : ∀ (ys : List Nat),
        (∀ y, y ∈ ys → y ≤ S) →
        (ys.map (fun x => proRataNat x (S - x) c)).sum ≤ (ys.map (fun x => (x * c) / S)).sum := by
      intro ys hMem
      induction ys with
      | nil => simp
      | cons h t ih =>
        simp only [List.map_cons, List.sum_cons]
        have hh : h ≤ S := hMem h (List.mem_cons_self _ _)
        have hEq : h + (S - h) = S := Nat.add_sub_of_le hh
        have hMin : proRataNat h (S - h) c ≤ (h * c) / S := by
          unfold proRataNat; rw [hEq]; exact Nat.min_le_right _ _
        have hTail := ih (fun y hy => hMem y (List.mem_cons_of_mem _ hy))
        omega
    have hMemAll : ∀ y, y ∈ xs → y ≤ S := by
      intro y hy
      have hGen : ∀ (ys : List Nat), y ∈ ys → y ≤ ys.sum := by
        intro ys hIn
        induction ys with
        | nil => cases hIn
        | cons h t ih =>
          simp only [List.sum_cons]
          cases hIn with
          | head => omega
          | tail _ ht => have := ih ht; omega
      exact hGen xs hy
    have h1 := hStep xs hMemAll
    have hMapEq : xs.map (fun x => (x * c) / S) = (xs.map (fun x => x * c)).map (fun z => z / S) := by
      simp [List.map_map]
    have h2 : (xs.map (fun x => (x * c) / S)).sum ≤ (xs.sum * c) / S := by
      rw [hMapEq]
      have hSub := sum_div_le_div_sum (xs.map (fun x => x * c)) S
      rw [sum_mul_right] at hSub
      exact hSub
    have h3 : (xs.sum * c) / S = c := Nat.mul_div_cancel_left c hPosS
    omega

/-- Universal Kernel Theorem (`allocation_cap_soundness` — Member γ-Soundness):
    For ANY realization `(a, sOther, c)` within the participant's intervals (`a ∈ [claimLo, claimHi]`,
    `sOther ∈ [sOtherMin, sOtherMax]`, `c ∈ [capLo, capHi]`), the realized pro-rata allocation lies
    within `[allocLo, allocHi]`! -/
theorem evalParticipantProRataBound_gamma_sound
    (isMust : Bool)
    (claimLo : Nat) (claimHi : Option Nat)
    (sOtherMin : Nat) (sOtherMax : Option Nat)
    (capLo : Nat) (capHi : Option Nat)
    (a sOther c : Nat)
    (hPresent : isMust = true → claimLo ≤ a)
    (hHi : match claimHi with | none => True | some hi => a ≤ hi)
    (hSMin : sOtherMin ≤ sOther)
    (hSMax : match sOtherMax with | none => True | some sm => sOther ≤ sm)
    (hCLo : capLo ≤ c)
    (hCHi : match capHi with | none => True | some ch => c ≤ ch) :
    let (allocLo, allocHi) :=
      evalParticipantProRataBound isMust claimLo claimHi sOtherMin sOtherMax capLo capHi
    allocLo ≤ proRataNat a sOther c ∧
    (match allocHi with | none => True | some hi => proRataNat a sOther c ≤ hi) := by
  dsimp [evalParticipantProRataBound]
  constructor
  · cases isMust with
    | false => exact Nat.zero_le _
    | true =>
      dsimp
      cases sOtherMax with
      | none => exact Nat.zero_le _
      | some sm => exact proRataNat_mono (hPresent rfl) hSMax hCLo
  · cases claimHi with
    | none =>
      cases capHi with
      | none => trivial
      | some ch =>
        dsimp [proRataExt]
        cases ch with
        | zero => exact Nat.le_trans (proRataNat_le_cap a sOther c) hCHi
        | succ _ => exact Nat.le_trans (proRataNat_le_cap a sOther c) hCHi
    | some hi =>
      cases capHi with
      | none =>
        cases hi with
        | zero =>
          have ha0 : a = 0 := by omega
          subst ha0; simp [proRataExt, proRataNat]
        | succ n =>
          dsimp [proRataExt]
          exact Nat.le_trans (proRataNat_le_claim a sOther c) hHi
      | some ch =>
        cases hi with
        | zero =>
          have ha0 : a = 0 := by omega
          subst ha0; simp [proRataExt, proRataNat]
        | succ _ =>
          cases ch with
          | zero =>
            have hc0 : c = 0 := by omega
            subst hc0; simp [proRataExt, proRataNat]
          | succ _ =>
            dsimp [proRataExt]
            exact proRataNat_mono hHi hSMin hCHi

theorem evalParticipantProRataBound_info_monotone
    (isMust1 isMust2 : Bool)
    (claimLo1 claimLo2 : Nat) (claimHi1 claimHi2 : Option Nat)
    (sOtherMin1 sOtherMin2 : Nat) (sOtherMax1 sOtherMax2 : Option Nat)
    (capLo1 capLo2 : Nat) (capHi1 capHi2 : Option Nat)
    (hMust : isMust1 = true → isMust2 = true)
    (hCLo : claimLo1 ≤ claimLo2)
    (hCHi : match claimHi1, claimHi2 with | none, _ => True | some _, none => False | some h1, some h2 => h2 ≤ h1)
    (hSMin : sOtherMin1 ≤ sOtherMin2)
    (hSMax : match sOtherMax1, sOtherMax2 with | none, _ => True | some _, none => False | some s1, some s2 => s2 ≤ s1)
    (hCapLo : capLo1 ≤ capLo2)
    (hCapHi : match capHi1, capHi2 with | none, _ => True | some _, none => False | some c1, some c2 => c2 ≤ c1) :
    let (lo1, hi1) := evalParticipantProRataBound isMust1 claimLo1 claimHi1 sOtherMin1 sOtherMax1 capLo1 capHi1
    let (lo2, hi2) := evalParticipantProRataBound isMust2 claimLo2 claimHi2 sOtherMin2 sOtherMax2 capLo2 capHi2
    lo1 ≤ lo2 ∧
    (match hi1, hi2 with | none, _ => True | some _, none => False | some x1, some x2 => x2 ≤ x1) := by
  dsimp [evalParticipantProRataBound]
  constructor
  · cases isMust1 with
    | false => exact Nat.zero_le _
    | true =>
      rw [hMust rfl]
      dsimp
      cases sOtherMax1 with
      | none => exact Nat.zero_le _
      | some sm1 =>
        cases sOtherMax2 with
        | none => exact False.elim hSMax
        | some sm2 => exact proRataNat_mono hCLo hSMax hCapLo
  · cases claimHi1 with
    | none =>
      cases capHi1 with
      | none => trivial
      | some c1 =>
        cases capHi2 with
        | none => exact False.elim hCapHi
        | some c2 =>
          cases claimHi2 with
          | none =>
            cases c1 <;> cases c2 <;> simp only [proRataExt] <;> omega
          | some h2 =>
            cases c1 <;> cases h2 <;> cases c2 <;> simp only [proRataExt]
            all_goals try exact Nat.zero_le _
            all_goals try omega
            exact Nat.le_trans (proRataNat_le_cap _ _ _) hCapHi
    | some h1 =>
      cases claimHi2 with
      | none => exact False.elim hCHi
      | some h2 =>
        cases capHi1 with
        | none =>
          cases h1 with
          | zero =>
            have hh2 : h2 = 0 := by omega
            subst hh2
            cases capHi2 <;> simp [proRataExt]
          | succ n1 =>
            cases capHi2 with
            | none =>
              cases h2 with
              | zero => simp [proRataExt]
              | succ n2 => simp only [proRataExt]; exact hCHi
            | some c2 =>
              cases h2 with
              | zero => simp [proRataExt]
              | succ n2 =>
                cases c2 with
                | zero => simp [proRataExt]
                | succ m2 =>
                  simp only [proRataExt]
                  exact Nat.le_trans (proRataNat_le_claim _ _ _) hCHi
        | some c1 =>
          cases capHi2 with
          | none => exact False.elim hCapHi
          | some c2 =>
            cases h1 with
            | zero =>
              have hh2 : h2 = 0 := by omega
              subst hh2; simp [proRataExt]
            | succ n1 =>
              cases c1 with
              | zero =>
                have hc2 : c2 = 0 := by omega
                subst hc2
                cases h2 <;> simp [proRataExt]
              | succ m1 =>
                cases h2 with
                | zero => simp [proRataExt]
                | succ n2 =>
                  cases c2 with
                  | zero => simp [proRataExt]
                  | succ m2 =>
                    simp only [proRataExt]
                    exact proRataNat_mono hCHi hSMin hCapHi

/-- Universal Kernel Theorem (`allocation_cap_soundness` — Must Lower-Bound Sum ≤ `capLo` with `may` / Open World):
    For any list of `must` participants with lower claims `los` and per-participant `sOtherMax ≥ S - lo`,
    `∑ allocLo_i ≤ capLo` holds unconditionally (adding `may` participants or open-world `none` only reduces `allocLo_i`). -/
theorem must_allocLo_sum_le_capLo (los : List Nat) (capLo : Nat) :
    let S := los.sum
    (los.map (fun lo => proRataNat lo (S - lo) capLo)).sum ≤ capLo :=
  proRataNat_realized_sum_le_cap los capLo

theorem must_allocLo_sum_le_capLo_with_may
    (entries : List (Nat × Option Nat)) (capLo : Nat)
    (hGe : ∀ p, p ∈ entries → match p.2 with | none => True | some sm => (entries.map Prod.fst).sum - p.1 ≤ sm) :
    (entries.map (fun p => match p.2 with | none => 0 | some sm => proRataNat p.1 sm capLo)).sum ≤ capLo := by
  let S := (entries.map Prod.fst).sum
  have hPointwise : ∀ (ys : List (Nat × Option Nat)),
      (∀ p, p ∈ ys → match p.2 with | none => True | some sm => S - p.1 ≤ sm) →
      (ys.map (fun p => match p.2 with | none => 0 | some sm => proRataNat p.1 sm capLo)).sum ≤
      (ys.map (fun p => proRataNat p.1 (S - p.1) capLo)).sum := by
    intro ys hY
    induction ys with
    | nil => simp
    | cons h t ih =>
      simp only [List.map_cons, List.sum_cons]
      have hh := hY h (List.mem_cons_self _ _)
      have hHead : (match h.2 with | none => 0 | some sm => proRataNat h.1 sm capLo) ≤ proRataNat h.1 (S - h.1) capLo := by
        cases h2 : h.2 with
        | none => exact Nat.zero_le _
        | some sm => rw [h2] at hh; exact proRataNat_anti_other hh
      have hTail := ih (fun p hp => hY p (List.mem_cons_of_mem _ hp))
      omega
  have h1 := hPointwise entries hGe
  have hMapEq : entries.map (fun p => proRataNat p.1 (S - p.1) capLo) =
      (entries.map Prod.fst).map (fun lo => proRataNat lo (S - lo) capLo) := by
    simp [List.map_map]
  rw [hMapEq] at h1
  exact Nat.le_trans h1 (must_allocLo_sum_le_capLo (entries.map Prod.fst) capLo)

end LexKernel.Semantics
