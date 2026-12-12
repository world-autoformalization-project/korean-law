import LexKernel.Semantics.Calendar
import LexKernel.Semantics.Roster

namespace LexKernel
open Semantics

inductive Fact where
  | absent
  | number (n : Int)
  /-- Internal result of aggregation over a partially known relation. -/
  | wonInterval (bounds : { i : ApproxInt // i.wf })
  | text (s : String)
  | flag (b : Bool)
  | evidence (e : EpistemicStatus String)
  deriving DecidableEq

inductive Procedure where
  | civilPleading
  | openRecord
  deriving DecidableEq

structure Case where
  timeline : EventTimeline
  fact : String → Option Fact
  slot : String → Option (EpistemicStatus String)
  stipulations : List (Judgment × Truth3) := []
  procedure : Procedure := .civilPleading
  rosters : List (String × Roster) := []

def Case.present (c : Case) (key : String) : Bool :=
  (c.fact key).isSome || (c.timeline.event key).isSome || (c.slot key).isSome

def Case.anchor (c : Case) (key : String) : Date :=
  (c.timeline.event key).getD c.timeline.asOf

def Case.absent (c : Case) (key : String) : Truth3 :=
  match c.fact key with
  | none => .tUnknown
  | some .absent => .tTrue
  | _ => .tFalse

abbrev Amount := ApproxResult ApproxInt
def amount (v : Int) : Amount := .ok (.exact v)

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
    match tables.find? (·.id == id), c.fact region with
    | some t, some (.text v) =>
      if anchor != "asOf" && (c.timeline.event anchor).isNone then .ok .top
      else lookupTableApproxInt t.rows (c.anchor anchor) [(region, .strVal v)] col none
    | some _, none => .ok .top
    | _, _ => .definitelyErr

def compareAmounts : CmpOp → Amount → Amount → ApproxResult ApproxBool
  | .lt => aiLt
  | .le => aiLe
  | .gt => aiGt
  | .ge => aiGe
  | .eq => aiEq
  | .ne => aiNe

end LexKernel
