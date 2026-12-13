import LexKernel.Semantics.Analysis
import LexKernel.Laws.Registry

namespace LexKernel
open Semantics Laws.Statutes.HousingLease

theorem art7_ordinance_bounds (c : Case) (rent bps : Int)
    (a : c.fact "currentRentWon" = some (.number rent))
    (b : c.fact "localOrdinanceCapBps" = some (.number bps)) :
    ∃ n, effectiveIncrease.eval c [] = amount n ∧
      n ≤ intFloorDiv rent 20 ∧ n ≤ intFloorDiv (rent * bps) 10000 := by
  refine ⟨intMin (intFloorDiv rent 20) (intFloorDiv (rent * bps) 10000), ?_,
          intMin_le_left _ _, intMin_le_right _ _⟩
  simp only [effectiveIncrease, statutoryIncrease, ValueExpr.eval, Case.absent, a, b, amount,
    aiMul_exact, aiFdiv_exact_pos _ (↑(20 : Nat)) (by decide), aiFdiv_exact_pos _ 10000 (by decide)]
  rfl

theorem art6_3_damages_ge_all_floors (c : Case) (rent diff loss : Int)
    (a : c.fact "monthlyConvertedRentWon" = some (.number rent))
    (b : c.fact "thirdPartyMonthlyRentDiffWon" = some (.number diff))
    (d : c.fact "actualDamagesWon" = some (.number loss)) :
    ∃ n, statutoryDamages.eval c [] = amount n ∧
          rent * 3 ≤ n ∧ intMax 0 diff * 24 ≤ n ∧ intMax 0 loss ≤ n := by
  refine ⟨intMax (rent * 3) (intMax (intMax 0 diff * 24) (intMax 0 loss)), ?_,
    intMax_le_left _ _, Int.le_trans (intMax_le_left _ _) (intMax_le_right _ _),
    Int.le_trans (intMax_le_right _ _) (intMax_le_right _ _)⟩
  simp only [statutoryDamages, ValueExpr.eval, a, b, d, amount, aiMul_exact]
  change aiMax _ (aiMax (aiMul (.ok (.exact (intMax 0 diff))) _) _) = _
  rw [aiMul_exact]
  rfl

theorem no_implicit_civil_code_override :
    RULE_HL_3_1.overrides = [] ∧ RULE_HL_4_1.overrides = [] ∧ RULE_HL_10.overrides = [] :=
  ⟨rfl,rfl,rfl⟩

theorem application_and_order_are_distinct :
    RULE_HL_3_3_1_APPLY.effect ≠ RULE_HL_3_3_1_ORDER.effect := by decide

theorem registration_paths_share_judgment :
    Judgment.institution "opposing_power" ["tenant","house"] ∈ RULE_HL_3_3_5_ACQUIRE.claims ∧
    Judgment.institution "opposing_power" ["tenant","house"] ∈ RULE_HL_3_3_5_PRESERVE.claims := by
  decide

theorem no_delimiter_collision :
    Judgment.institution "r" ["a,b","c"] ≠ .institution "r" ["a","b,c"] := by decide

theorem explicit_absence (c : Case) (key : String) (h : c.fact key = some .absent) :
    c.absent key = .tTrue := by simp [Case.absent,h]

theorem omission (c : Case) (key : String) (h : c.fact key = none) :
    c.absent key = .tUnknown := by simp [Case.absent,h]

theorem open_record_has_no_pleading_default (p : Program) (c : Case)
    (h : c.procedure = .openRecord) :
    (p.decideCase c).closure = (p.decideCase c).adjudicative := by
  simp [Program.decideCase,Program.decideSnapshot,Case.atRecord,h]


private def sampleCase : Case :=
  {timeline := ⟨⟨2026,6,1⟩,fun _ => none⟩, fact := fun _ => none, slot := fun _ => none}

private def manySlots : Program :=
  let slots := (List.range 31).map fun i =>
    ConditionExpr.slot (.proof {id := toString i, label := "open", bearer := "A"})
  let cond := slots.foldr ConditionExpr.both (.absent "test")
  {rules := [{RULE_HL_4_1 with pre := cond}], keys := [], tables := []}

theorem sensitivity_does_not_wrap :
    (manySlots.analyze sampleCase 0).toOption = none := by
  decide

theorem leap_year_elapsed :
    (Date.mk 2024 1 29).elapsed 1 = ⟨2024,3,1⟩ ∧
    (Date.mk 2024 1 28).elapsed 1 = ⟨2024,2,29⟩ := by decide

theorem notice_effect_separate :
    RULE_HL_6_2_NOTICE.effect ≠ RULE_HL_6_2_1.effect := by decide

theorem art8_half_house (c : Case) (price : Int) (a : c.fact "houseValueWon" = some (.number price)) :
    Laws.Decrees.HousingLeaseDecree.halfHouse.eval c [] = amount (intFloorDiv price 2) := by
  simp only [Laws.Decrees.HousingLeaseDecree.halfHouse, ValueExpr.eval, a, amount,
             aiFdiv_exact_pos _ (↑(2 : Nat)) (by decide)]
  rfl

theorem holidays_are_opt_in :
    (Date.mk 2026 1 28).periodEnd 1 true false = ⟨2026,2,28⟩ ∧
    (Date.mk 2026 1 28).periodEnd 1 true true [⟨2026,3,2⟩] = ⟨2026,3,3⟩ := by decide

end LexKernel
