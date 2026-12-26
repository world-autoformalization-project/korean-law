import LexKernel.Semantics.Quantity

/-! Reference input encodings for comparison and refinement proofs.
These are not submission formats. Live observations enter through Case
and its schema. Missing evidence, fixed quantities and legal assessments
have their own channels there. -/
namespace LexKernel

def evalGuardedFallback (canonicalPresent : Bool) (primary fallback : Truth3) : Truth3 :=
  if canonicalPresent then primary else fallback

theorem evalGuardedFallback_canonical_eq (p f : Truth3) :
    evalGuardedFallback true p f = p := rfl

/-- 4-state nullable Int input encoding distinguishing `undefined` vs `null` vs integer `number` vs `EpistemicStatus`. -/
inductive NullableInt where
  | missing                                 -- `undefined` (unknown / omitted)
  | nullVal                                 -- `null` (confirmed absent, e.g. no municipal ordinance)
  | num (v : Int)                           -- concrete integer `number` (incl. 0 bps rent freeze)
  | epistemic (s : EpistemicStatus String)  -- `EpistemicStatus` on a numeric `cmp` key
  deriving Repr, DecidableEq

def NullableInt.isPresent : NullableInt -> Bool
  | .missing => false
  | _        => true

def lookupTableInt (rows : List BiTemporalRow) (asOf : Date) (keys : List (String × String)) (col : String) (fallback : Int) : Int :=
  ((BiTemporalRow.select? rows asOf keys).bind (·.cell? col)).getD fallback

/-- 3-state lookup key distinguishing missing/unproven (`unknown`) from resolved non-string (`no row match`). -/
inductive LookupKeyVal where
  | missing
  | strVal (v : String)
  | nonString
  deriving Repr, DecidableEq

/-- Historical truth-only example of closure (`preAdj = tTrue ∧ excAdj ≠ tTrue`). -/
def isBurdenActive (preAdj excAdj : Truth3) : Bool :=
  (preAdj == .tTrue) && (excAdj != .tTrue)

def evalIntCmp (op : CmpOp) (x y : Int) : Truth3 :=
  match op with
  | .lt => if x < y then .tTrue else .tFalse
  | .le => if x <= y then .tTrue else .tFalse
  | .gt => if x > y then .tTrue else .tFalse
  | .ge => if x >= y then .tTrue else .tFalse
  | .eq => if x == y then .tTrue else .tFalse
  | .ne => if x != y then .tTrue else .tFalse

def evalStrCmp (op : CmpOp) (x y : String) : Truth3 :=
  match op with
  | .lt => if x < y then .tTrue else .tFalse
  | .le => if x <= y then .tTrue else .tFalse
  | .gt => if y < x then .tTrue else .tFalse
  | .ge => if y <= x then .tTrue else .tFalse
  | .eq => if x == y then .tTrue else .tFalse
  | .ne => if x != y then .tTrue else .tFalse

def boolToNat : Bool -> Nat
  | false => 0
  | true  => 1

def evalBoolCmp (op : CmpOp) (x y : Bool) : Truth3 :=
  match op with
  | .lt => if boolToNat x < boolToNat y then .tTrue else .tFalse
  | .le => if boolToNat x <= boolToNat y then .tTrue else .tFalse
  | .gt => if boolToNat x > boolToNat y then .tTrue else .tFalse
  | .ge => if boolToNat x >= boolToNat y then .tTrue else .tFalse
  | .eq => if x == y then .tTrue else .tFalse
  | .ne => if x != y then .tTrue else .tFalse

def evalMismatchCmp : CmpOp -> Truth3
  | .eq => .tFalse
  | .ne => .tTrue
  | _   => .tUnknown

/-- Encodes `boolean | EpistemicStatus | undefined` on a boolean fact leaf. -/
inductive EpistemicInput where
  | omitted
  | boolVal (b : Bool)
  | epistemic (s : EpistemicStatus String)
  deriving Repr, DecidableEq

def EpistemicInput.isPresent : EpistemicInput -> Bool
  | .omitted => false
  | _        => true

def EpistemicInput.evalEpistemic (inp : EpistemicInput) (req : Option ProofStandard) : Truth3 :=
  match inp with
  | .omitted     => .tUnknown
  | .boolVal b   => if b then .tTrue else .tFalse
  | .epistemic s => s.resolvesTo3Opt req

def EpistemicInput.evalAdjudicative
    (inp : EpistemicInput)
    (req : Option ProofStandard)
    (staticBearer : Option String)
    (proponentActor : String)
    (branch : BranchKind)
    (negatedInBranch : Bool)
    (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .omitted     => .tUnknown
  | .boolVal b   => if b then .tTrue else .tFalse
  | .epistemic s => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole

def EpistemicInput.evalCmpBoolEpistemic
    (inp : EpistemicInput) (req : Option ProofStandard) (op : CmpOp) (rhs : Bool) : Truth3 :=
  match inp.evalEpistemic req with
  | .tTrue    => evalBoolCmp op true rhs
  | .tFalse   => evalBoolCmp op false rhs
  | .tUnknown => .tUnknown

def EpistemicInput.evalCmpBoolAdjudicative
    (inp : EpistemicInput) (req : Option ProofStandard) (op : CmpOp) (rhs : Bool)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .omitted   => .tUnknown
  | .boolVal b => evalBoolCmp op b rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tTrue    => evalBoolCmp op true rhs
    | .tFalse   => evalBoolCmp op false rhs
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole

/-- Encodes an undecided or observed proof input. Legal questions take a separate assessment. -/
inductive SlotInput where
  | undecided
  | epistemic (s : EpistemicStatus String)
  deriving Repr, DecidableEq

def SlotInput.evalEpistemic (inp : SlotInput) (req : Option ProofStandard) : Truth3 :=
  match inp with
  | .undecided   => .tUnknown
  | .epistemic s => s.resolvesTo3Opt req

def SlotInput.evalAdjudicative
    (inp : SlotInput)
    (req : Option ProofStandard)
    (staticBearer : Option String)
    (proponentActor : String)
    (branch : BranchKind)
    (negatedInBranch : Bool)
    (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .undecided   => .tUnknown
  | .epistemic s => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole

/-- Encodes `string | EpistemicStatus | undefined` on a string `cmp` / `tableLookup` key. -/
inductive StringFactInput where
  | omitted
  | strVal (v : String)
  | epistemic (s : EpistemicStatus String)
  deriving Repr, DecidableEq

def StringFactInput.toLookupKey : StringFactInput -> LookupKeyVal
  | .omitted     => .missing
  | .strVal v    => .strVal v
  | .epistemic s =>
    match s.resolvesTo3Opt none with
    | .tUnknown => .missing
    | _         => .nonString

def StringFactInput.isPresent : StringFactInput -> Bool
  | .omitted => false
  | _        => true

def StringFactInput.evalCmpStrEpistemic
    (inp : StringFactInput) (req : Option ProofStandard) (op : CmpOp) (rhs : String) : Truth3 :=
  match inp with
  | .omitted  => .tUnknown
  | .strVal v => evalStrCmp op v rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => .tUnknown
    | _         => evalMismatchCmp op

def StringFactInput.evalCmpStrAdjudicative
    (inp : StringFactInput) (req : Option ProofStandard) (op : CmpOp) (rhs : String)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .omitted  => .tUnknown
  | .strVal v => evalStrCmp op v rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole
    | _         => evalMismatchCmp op

def NullableInt.evalNullCmpEpistemic
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal =>
    match op with
    | .eq => .tTrue
    | .ne => .tFalse
    | _   => .tUnknown
  | .num _   => evalMismatchCmp op
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => .tUnknown
    | _         => evalMismatchCmp op

def NullableInt.evalNullCmpAdjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal =>
    match op with
    | .eq => .tTrue
    | .ne => .tFalse
    | _   => .tUnknown
  | .num _   => evalMismatchCmp op
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole
    | _         => evalMismatchCmp op

def NullableInt.evalIntCmpEpistemic
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) (rhs : Int) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal => evalMismatchCmp op
  | .num x   => evalIntCmp op x rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => .tUnknown
    | _         => evalMismatchCmp op

def NullableInt.evalIntCmpAdjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) (rhs : Int)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal => evalMismatchCmp op
  | .num x   => evalIntCmp op x rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole
    | _         => evalMismatchCmp op

/-! ## v0.6 Core Conformance Meta-Theorems (Kernel-Verified) -/

theorem epistemicInput_omitted_preserves_unknown
    (req : Option ProofStandard) (sb : Option String) (prop : String)
    (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    EpistemicInput.omitted.evalEpistemic req = .tUnknown ∧
    EpistemicInput.omitted.evalAdjudicative req sb prop br neg role = .tUnknown :=
  ⟨rfl, rfl⟩

theorem slotInput_undecided_preserves_unknown
    (req : Option ProofStandard) (sb : Option String) (prop : String)
    (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    SlotInput.undecided.evalEpistemic req = .tUnknown ∧
    SlotInput.undecided.evalAdjudicative req sb prop br neg role = .tUnknown :=
  ⟨rfl, rfl⟩

theorem epistemicInput_epistemic_refines_adjudicative
    (inp : EpistemicInput) (req : Option ProofStandard)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalEpistemic req).infoLe (inp.evalAdjudicative req sb prop br neg role) = true := by
  cases inp with
  | omitted => rfl
  | boolVal b => cases b <;> rfl
  | epistemic s => exact epistemicStatus_epistemic_refines_adjudicative s req sb prop br neg role

theorem epistemicInput_cmpBool_refines_adjudicative
    (inp : EpistemicInput) (req : Option ProofStandard) (op : CmpOp) (rhs : Bool)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalCmpBoolEpistemic req op rhs).infoLe
      (inp.evalCmpBoolAdjudicative req op rhs sb prop br neg role) = true := by
  cases inp with
  | omitted => rfl
  | boolVal b =>
    dsimp [EpistemicInput.evalCmpBoolEpistemic, EpistemicInput.evalCmpBoolAdjudicative, EpistemicInput.evalEpistemic]
    cases b <;> exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [EpistemicInput.evalCmpBoolEpistemic, EpistemicInput.evalCmpBoolAdjudicative, EpistemicInput.evalEpistemic]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem slotInput_epistemic_refines_adjudicative
    (inp : SlotInput) (req : Option ProofStandard)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalEpistemic req).infoLe (inp.evalAdjudicative req sb prop br neg role) = true := by
  cases inp with
  | undecided => rfl
  | epistemic s => exact epistemicStatus_epistemic_refines_adjudicative s req sb prop br neg role

theorem stringFactInput_cmpStr_refines_adjudicative
    (inp : StringFactInput) (req : Option ProofStandard) (op : CmpOp) (rhs : String)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalCmpStrEpistemic req op rhs).infoLe
      (inp.evalCmpStrAdjudicative req op rhs sb prop br neg role) = true := by
  cases inp with
  | omitted => rfl
  | strVal v => exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [StringFactInput.evalCmpStrEpistemic, StringFactInput.evalCmpStrAdjudicative]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem nullableInt_nullCmp_refines_adjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalNullCmpEpistemic req op).infoLe
      (inp.evalNullCmpAdjudicative req op sb prop br neg role) = true := by
  cases inp with
  | missing => rfl
  | nullVal => exact truth3_infoLe_refl _
  | num _ => exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [NullableInt.evalNullCmpEpistemic, NullableInt.evalNullCmpAdjudicative]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem nullableInt_intCmp_refines_adjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) (rhs : Int)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalIntCmpEpistemic req op rhs).infoLe
      (inp.evalIntCmpAdjudicative req op rhs sb prop br neg role) = true := by
  cases inp with
  | missing => rfl
  | nullVal => exact truth3_infoLe_refl _
  | num _ => exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [NullableInt.evalIntCmpEpistemic, NullableInt.evalIntCmpAdjudicative]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem evalGuardedFallback_info_monotone (g : Bool) {p p' f f' : Truth3}
    (hp : p.infoLe p' = true) (hf : f.infoLe f' = true) :
    (evalGuardedFallback g p f).infoLe (evalGuardedFallback g p' f') = true := by
  cases g <;> assumption

theorem nullableInt_evalIntCmpEpistemic_lt_eq_true_elim
    {inp : NullableInt} {req : Option ProofStandard} {y : Int}
    (h : inp.evalIntCmpEpistemic req .lt y = .tTrue) :
    ∃ x, inp = .num x ∧ x < y := by
  cases inp with
  | missing => cases h
  | nullVal => cases h
  | num x =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalIntCmp] at h
    split at h
    · exact ⟨x, rfl, by assumption⟩
    · cases h
  | epistemic s =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalMismatchCmp] at h
    cases hS : s.resolvesTo3Opt req <;> rw [hS] at h <;> cases h

theorem nullableInt_evalIntCmpEpistemic_ge_eq_false_elim_ex
    {inp : NullableInt} {req : Option ProofStandard} {y : Int}
    (h : inp.evalIntCmpEpistemic req .ge y = .tFalse) :
    ∃ x, inp = .num x ∧ x < y := by
  cases inp with
  | missing => cases h
  | nullVal => cases h
  | num x =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalIntCmp] at h
    split at h
    · cases h
    · exact ⟨x, rfl, by omega⟩
  | epistemic s =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalMismatchCmp] at h
    cases hS : s.resolvesTo3Opt req <;> rw [hS] at h <;> cases h

end LexKernel

namespace LexKernel.Semantics

/-- List conjunction/disjunction and guardedFallback over `ApproxResult ApproxBool`. -/
def abAndList : List (ApproxResult ApproxBool) → ApproxResult ApproxBool
  | []      => ApproxResult.ok .tTrue
  | x :: xs => abAnd x (abAndList xs)

def abOrList : List (ApproxResult ApproxBool) → ApproxResult ApproxBool
  | []      => ApproxResult.ok .tFalse
  | x :: xs => abOr x (abOrList xs)

def abGuardedFallback (usePrimary : Bool) (primary fallback : ApproxResult ApproxBool) :
    ApproxResult ApproxBool :=
  if usePrimary then primary else fallback

def evalMismatchCmpApprox : CmpOp → ApproxResult ApproxBool
  | .eq => ApproxResult.ok .tFalse
  | .ne => ApproxResult.ok .tTrue
  | _   => ApproxResult.definitelyErr

private def anyLookupKeyMissing : List (String × LookupKeyVal) → Bool
  | [] => false
  | (_, .missing) :: _ => true
  | _ :: rest => anyLookupKeyMissing rest

private def extractLookupStringKeys : List (String × LookupKeyVal) → Option (List (String × String))
  | [] => some []
  | (k, .strVal v) :: rest =>
    match extractLookupStringKeys rest with
    | some tail => some ((k, v) :: tail)
    | none => none
  | _ :: _ => none

/-- Unified AFT Bi-Temporal Table Lookup returning `ApproxResult ApproxInt`. -/
def lookupTableApproxInt
    (rows : List BiTemporalRow) (asOf : Date)
    (keys : List (String × LookupKeyVal)) (col : String) (fallback : Option Int) :
    ApproxResult ApproxInt :=
  if anyLookupKeyMissing keys then
    ApproxResult.ok ApproxInt.top
  else
    match extractLookupStringKeys keys with
    | none =>
      match fallback with
      | some v => ApproxResult.ok (ApproxInt.exact v)
      | none   => ApproxResult.definitelyErr
    | some resolvedKeys =>

      match BiTemporalRow.select? rows asOf resolvedKeys with
      | none =>
        match fallback with
        | some v => ApproxResult.ok (ApproxInt.exact v)
        | none   => ApproxResult.definitelyErr
      | some row =>
        match row.cell? col with
        | some v => ApproxResult.ok (ApproxInt.exact v)
        | none   => ApproxResult.definitelyErr

/-- On known keys, with no optional default, the reference encoding and
    operational table reader agree, including missing rows and columns. -/
theorem lookupTableApproxInt_known (rows : List BiTemporalRow) (asOf : Date)
    (region value col : String) :
    lookupTableApproxInt rows asOf [(region,.strVal value)] col none =
      match (BiTemporalRow.select? rows asOf [(region,value)]).bind (·.cell? col) with
      | some n => amount n
      | none => .definitelyErr := by
  unfold lookupTableApproxInt
  simp only [anyLookupKeyMissing,extractLookupStringKeys,Bool.false_eq_true,if_false]
  cases BiTemporalRow.select? rows asOf [(region,value)] with
  | none => rfl
  | some row => cases h : row.cell? col <;> simp [Option.bind,h,amount]

end LexKernel.Semantics

namespace LexKernel

open LexKernel.Semantics

/-- Bridges `NullableInt` into unified `ApproxResult ApproxInt` (retiring legacy `EvalInt`). -/
def NullableInt.toApproxInt : NullableInt → ApproxResult ApproxInt
  | .num v       => ApproxResult.ok (ApproxInt.exact v)
  | .missing     => ApproxResult.ok ApproxInt.top
  | .nullVal     => ApproxResult.definitelyErr
  | .epistemic s =>
    match s.resolvesTo3Opt none with
    | .tUnknown => ApproxResult.ok ApproxInt.top
    | _         => ApproxResult.definitelyErr

def StringFactInput.evalCmpStrEpistemicApprox
    (inp : StringFactInput) (req : Option ProofStandard) (op : CmpOp) (rhs : String) :
    ApproxResult ApproxBool :=
  match inp with
  | .omitted  => ApproxResult.ok .tUnknown
  | .strVal v => ApproxResult.ok (evalStrCmp op v rhs)
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => ApproxResult.ok .tUnknown
    | _         => evalMismatchCmpApprox op

def NullableInt.evalNullCmpEpistemicApprox
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) :
    ApproxResult ApproxBool :=
  match inp with
  | .missing => ApproxResult.ok .tUnknown
  | .nullVal =>
    match op with
    | .eq => ApproxResult.ok .tTrue
    | .ne => ApproxResult.ok .tFalse
    | _   => ApproxResult.definitelyErr
  | .num _   => evalMismatchCmpApprox op
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => ApproxResult.ok .tUnknown
    | _         => evalMismatchCmpApprox op

def NullableInt.evalIntCmpEpistemicApprox
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) (rhs : Int) :
    ApproxResult ApproxBool :=
  match inp with
  | .missing => ApproxResult.ok .tUnknown
  | .nullVal => evalMismatchCmpApprox op
  | .num x   => ApproxResult.ok (evalIntCmp op x rhs)
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => ApproxResult.ok .tUnknown
    | _         => evalMismatchCmpApprox op

end LexKernel
