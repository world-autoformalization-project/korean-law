import LexKernel.Core

/-! Common information in the three-valued order. Shared by completions and comparisons of decision layers. -/
namespace LexKernel

/-- Greatest information below both readings in the information order. -/
def Truth3.common (x y : Truth3) : Truth3 :=
  if x == y then x else .tUnknown

theorem Truth3.common_spec (x y z : Truth3) :
    z.infoLe (x.common y) = true ↔ z.infoLe x = true ∧ z.infoLe y = true := by
  cases x <;> cases y <;> cases z <;> decide

theorem Truth3.common_true (x y : Truth3) :
    x.common y = .tTrue ↔ x = .tTrue ∧ y = .tTrue := by
  cases x <;> cases y <;> decide

theorem Truth3.common_false (x y : Truth3) :
    x.common y = .tFalse ↔ x = .tFalse ∧ y = .tFalse := by
  cases x <;> cases y <;> decide

theorem Truth3.common_negation (x y : Truth3) :
    k3Not (x.common y) = (k3Not x).common (k3Not y) := by
  cases x <;> cases y <;> decide

end LexKernel
