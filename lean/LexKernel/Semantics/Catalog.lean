import LexKernel.Semantics.Compile
import LexKernel.Semantics.CheckedResult

/-! Static linking and record-dependent selection have different lifetimes.
    Operation results are indexed by the actual inputs, never a package name,
    a count of rules, or the date alone. No global cache. -/
namespace LexKernel

structure Catalog (packages : List StatutePackage) extends DeclarationSet where
  private mk ::
  linked : linkDeclarations packages = .ok toDeclarationSet

def prepareCatalog (packages : List StatutePackage) : Except String (Catalog packages) := do
  let ⟨rules, linked⟩ ← certifyResult (linkDeclarations packages)
  return ⟨rules,linked⟩

structure Selection (packages : List StatutePackage) (raw : Case) (slice : List String)
    extends SelectedInput raw where
  private mk ::
  chosen : selectInput packages raw slice = .ok toSelectedInput

variable {laws : List StatutePackage} {raw : Case} {slice : List String}

theorem Catalog.checked (catalog : Catalog laws) :
    checkedRules laws = .ok catalog.rules := by
  rw [checkedRules,catalog.linked]
  rfl

theorem Catalog.unique (a b : Catalog laws) : a = b := by
  have e := Except.ok.inj (a.linked.symm.trans b.linked)
  cases a; cases b; cases e; rfl

theorem Selection.built (s : Selection laws raw slice) :
    buildProgram laws raw slice = .ok s.program := by
  rw [buildProgram,s.chosen]
  rfl

theorem Selection.unique (a b : Selection laws raw slice) : a = b := by
  have e := Except.ok.inj (a.chosen.symm.trans b.chosen)
  cases a; cases b; cases e; rfl

/-- Only the static work is shared. A fresh selection always rechecks
    observation channels, dated values, active editions and the slice. -/
def Catalog.select (catalog : Catalog laws) (c : Case)
    (requested : List String := []) : Except String (Selection laws c requested) :=
  (certifyResult (Internal.selectUnlinked laws catalog.toDeclarationSet c requested)).map fun s =>
    ⟨s.val,by rw [selectInput, catalog.linked]; exact s.property⟩

private theorem forget {α β : Type} (x : Except String α)
    (lift : { a // x = .ok a } → β) (get : β → α)
    (inverse : ∀ a, get (lift a) = a.val) :
    ((certifyResult x).map lift).map get = x := by
  cases x with
  | error => rfl
  | ok a => exact congrArg Except.ok (inverse ⟨a,rfl⟩)

/-- The full outcome agrees, including failures and their messages. -/
theorem Catalog.select_eq (catalog : Catalog laws) (c : Case) (requested : List String) :
    (catalog.select c requested).map Selection.toSelectedInput = selectInput laws c requested := by
  unfold Catalog.select
  rw [forget]
  · rw [selectInput, catalog.linked]
    rfl
  · intro a; rfl

theorem Catalog.program_eq (catalog : Catalog laws) (c : Case) (requested : List String) :
    (catalog.select c requested).map (·.program) = buildProgram laws c requested := by
  rw [buildProgram,← catalog.select_eq]
  cases catalog.select c requested <;> rfl

/-- A one-off selection certifies exactly the same reference computation. -/
def selectProgram (packages : List StatutePackage) (c : Case)
    (requested : List String := []) : Except String (Selection packages c requested) :=
  (certifyResult (selectInput packages c requested)).map fun s => ⟨s.val,s.property⟩

theorem selectProgram_eq (packages : List StatutePackage) (c : Case) (requested : List String) :
    (selectProgram packages c requested).map Selection.toSelectedInput =
      selectInput packages c requested := by
  unfold selectProgram
  rw [forget]
  intro a; rfl

theorem Catalog.one_off (catalog : Catalog laws) (c : Case) (requested : List String) :
    catalog.select c requested = selectProgram laws c requested := by
  have e := (catalog.select_eq c requested).trans (selectProgram_eq laws c requested).symm
  cases h : catalog.select c requested <;> cases k : selectProgram laws c requested <;>
    rw [h,k] at e <;> simp [Except.map] at e ⊢
  · assumption
  · apply Selection.unique

end LexKernel
