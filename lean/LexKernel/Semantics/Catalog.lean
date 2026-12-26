import LexKernel.Semantics.Selection
import LexKernel.Semantics.CheckedResult

/-! Static linking and record-dependent selection have different lifetimes.
    Operation results are indexed by the actual inputs, never a package name,
    a count of rules, or the date alone. No global cache. -/
namespace LexKernel

structure Catalog (packages : List StatutePackage) extends DeclarationSet [] where
  private mk ::
  linked : linkDeclarations packages = .ok toDeclarationSet

def prepareCatalog (packages : List StatutePackage) : Except String (Catalog packages) := do
  let ⟨rules, linked⟩ ← certifyResult (linkDeclarations packages)
  return ⟨rules,linked⟩

structure Selection (packages : List StatutePackage) (raw : Case) (slice : List String)
    extends SelectedInput raw [] where
  private mk ::
  chosen : selectInput packages raw slice = .ok toSelectedInput
  original : raw.checkSubmission packages = .ok ()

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

theorem Selection.no_derived (s : Selection laws raw slice) : raw.derivedKeys = [] :=
  ((raw.checkSubmission_iff laws).mp s.original).1

theorem Selection.stipulated (s : Selection laws raw slice) (j : Judgment) (t : Truth3)
    (member : (j,t) ∈ raw.stipulations) :
    ∃ m ∈ laws, ∃ k ∈ m.stipulable, k.canonical = j.canonical :=
  ((raw.checkSubmission_iff laws).mp s.original).2.2 _ member

theorem Selection.unique (a b : Selection laws raw slice) : a = b := by
  have e := Except.ok.inj (a.chosen.symm.trans b.chosen)
  cases a; cases b; cases e; rfl

/-- Certify the original submission before selecting a version. The
    mathematical builder also serves internal composition and experiments.
    It does not, by itself, authorize a submission. -/
private def admitted (packages : List StatutePackage) (raw : Case) (ids : List String)
    (compute : Unit → Except String (SelectedInput raw))
    (same : compute () = selectInput packages raw ids) :
    Except String (Selection packages raw ids) :=
  match h : raw.checkSubmission packages with
  | .error e => .error e
  | .ok _ =>
    (certifyResult (compute ())).map fun s =>
      ⟨s.val,same.symm.trans s.property,h⟩

def selectProgram (packages : List StatutePackage) (c : Case)
    (requested : List String := []) : Except String (Selection packages c requested) :=
  admitted packages c requested (fun _ => selectInput packages c requested) rfl

/-- Every new record goes through the same authorization check, including
    when a catalog is shared between many hypothetical assignments. -/
def Catalog.select (catalog : Catalog laws) (c : Case)
    (requested : List String := []) : Except String (Selection laws c requested) :=
  admitted laws c requested (fun _ => catalog.toDeclarationSet.select c requested)
    (by rw [selectInput,catalog.linked]; rfl)

theorem Catalog.one_off (catalog : Catalog laws) (c : Case) (requested : List String) :
    catalog.select c requested = selectProgram laws c requested := by
  unfold Catalog.select selectProgram
  congr 1
  funext _
  rw [selectInput,catalog.linked]
  rfl

theorem selectProgram_eq (packages : List StatutePackage) (c : Case) (requested : List String) :
    (selectProgram packages c requested).map Selection.toSelectedInput =
      (c.checkSubmission packages *> selectInput packages c requested) := by
  unfold selectProgram admitted
  split <;> rename_i h <;> (conv => rhs; rw [h])
  · rfl
  · change _ = selectInput packages c requested
    rw [certifyResult_forget]
    intro a; rfl

theorem Catalog.select_eq (catalog : Catalog laws) (c : Case) (requested : List String) :
    (catalog.select c requested).map Selection.toSelectedInput =
      (c.checkSubmission laws *> selectInput laws c requested) := by
  rw [catalog.one_off,selectProgram_eq]

theorem Catalog.program_eq (catalog : Catalog laws) (c : Case) (requested : List String) :
    (catalog.select c requested).map (·.program) =
      (c.checkSubmission laws *> buildProgram laws c requested) := by
  have h := congrArg (fun x => x.map (·.program)) (catalog.select_eq c requested)
  cases h₁ : catalog.select c requested <;> cases h₂ : c.checkSubmission laws <;>
    rw [h₁,h₂] at h <;> exact h

end LexKernel
