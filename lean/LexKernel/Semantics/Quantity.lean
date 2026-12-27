import LexKernel.Semantics.Case
import LexKernel.Semantics.IntervalArithmetic

namespace LexKernel
open Semantics

abbrev Amount := ApproxResult ApproxInt
def amount (v : Int) : Amount := .ok (.exact v)

/-- A singleton interval is not an exact amount if evaluation can also fail.
    Preserve that alternative and both endpoints for the report. -/
inductive AmountReading where
  | noValue (canErr : Bool)
  | known (value : Int)
  | uncertain (bounds : ApproxInt) (canErr : Bool)
  deriving DecidableEq, Repr

namespace AmountReading

def read (a : Amount) : AmountReading :=
  match a.val with
  | none => .noValue a.canErr
  | some b =>
    match b.lo with
    | some n => if !a.canErr && b.hi == some n then .known n else .uncertain b a.canErr
    | none => .uncertain b a.canErr

def determined : AmountReading → Bool
  | .known _ => true
  | _ => false

theorem known_iff (a : Amount) (n : Int) : read a = .known n ↔ a = amount n := by
  rcases a with ⟨_|⟨_|l,h⟩,e⟩ <;> cases e <;>
    simp [read,amount,ApproxResult.ok,ApproxInt.exact]
  split <;> simp_all
  rintro rfl
  assumption

end AmountReading

/-- Follow the same absence branches as evaluation. A known branch that
    ignores an award must not change the treatment of ordinary evidence. -/
def ValueExpr.readsDerived (c : Case) : {u : Dimension} → ValueExpr u → Bool
  | _, .input k => c.derivedKeys.contains k
  | _, .add a b | _, .least a b | _, .greatest a b | _, .applyRate a b =>
    a.readsDerived c || b.readsDerived c
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => a.readsDerived c
  | _, .ifAbsent k a b =>
    match c.absent k with
    | .tTrue => a.readsDerived c
    | .tFalse => b.readsDerived c
    | .tUnknown => a.readsDerived c || b.readsDerived c
  | _, .const _ | _, .lookup .. | _, .count .. => false

def Case.derivedComparison {u : Dimension} (c : Case) (a b : ValueExpr u) : Bool :=
  !c.derivedKeys.isEmpty && (a.readsDerived c || b.readsDerived c)

/-- Read a statutory cell. An unavailable selector or anchor is an open
    observation. Malformed inputs and a missing cell on known coordinates
    are errors and cannot be supplied by a numeric completion. -/
def Case.tableCell (c : Case) (tables : List BiTemporalTable)
    (id col region anchor : String) : Except Unit (Option Int) := do
  let some table := tables.find? (·.id == id) | throw ()
  match c.fact region with
  | none => return none
  | some (.text v) =>
    if anchor != "asOf" && (c.timeline.event anchor).isNone then return none
    let row := BiTemporalRow.select? table.rows (c.anchor anchor) [(region,v)]
    let some value := row.bind (·.cell? col) | throw ()
    return some value
  | _ => throw ()

def ValueExpr.eval (c : Case) (tables : List BiTemporalTable) :
    {u : Dimension} → ValueExpr u → Amount
  | _, .const v => amount v
  | _, .count id ks => .ok (countRange (c.rosters.lookup id) ks).val
  | u, .input k =>
    match c.fact k with
    | some (.number n) => amount n
    | some (.wonInterval i) => if u == .won then .ok i.val else .definitelyErr
    | none | some .absent => .ok .top
    | _ => .definitelyErr
  | _, .add a b => aiAdd (eval c tables a) (eval c tables b)
  | _, .least a b => aiMin (eval c tables a) (eval c tables b)
  | _, .greatest a b => aiMax (eval c tables a) (eval c tables b)
  | _, .scale a n => aiMul (eval c tables a) (amount n)
  | _, .divFloor a d _ => aiFdiv (eval c tables a) (amount d)
  | _, .applyRate a b => aiFdiv (aiMul (eval c tables a) (eval c tables b)) (amount 10000)
  | _, .percentToBps a => aiMul (eval c tables a) (amount 100)
  | _, .ifAbsent k a b => aiIf (.ok (c.absent k)) (eval c tables a) (eval c tables b)
  | _, .lookup id col region anchor =>
    match c.tableCell tables id col region anchor with
    | .ok (some value) => amount value
    | .ok none => .ok .top
    | .error _ => .definitelyErr

def compareAmounts : CmpOp → Amount → Amount → ApproxResult ApproxBool
  | .lt => aiLt
  | .le => aiLe
  | .gt => aiGt
  | .ge => aiGe
  | .eq => aiEq
  | .ne => aiNe

end LexKernel
