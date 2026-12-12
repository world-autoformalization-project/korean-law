import LexKernel.NormativeIR.Rule
import LexKernel.Semantics.FiniteRelation

namespace LexKernel
open Semantics

instance (i : ApproxInt) : Decidable i.wf := by
  unfold ApproxInt.wf
  split <;> infer_instance

structure Member where
  id : String
  kind : String
  included : Truth3

abbrev Roster := Relation Member

def rosterOf (rows : List Member) (openWorld : Bool) : Roster :=
  { rows, openWorld, membership := (·.included) }

def countRange (roster : Option Roster) (ks : List String) : { i : ApproxInt // i.wf } :=
  let r := roster.getD (rosterOf [] true)
  let b := (r.filter fun a => if ks.contains a.kind then .tTrue else .tFalse).aggregate
    (fun _ => .exact 1)
  let interval : ApproxInt := ⟨some b.lo,b.hi.map Int.ofNat⟩
  if h : interval.wf then ⟨interval,h⟩ else ⟨.top,True.intro⟩

def ValueExpr.rosterReads : {u : Dimension} → ValueExpr u → List (String × List String)
  | _, .count id ks => [(id,ks)]
  | _, .add a b | _, .least a b | _, .greatest a b | _, .ifAbsent _ a b =>
    a.rosterReads ++ b.rosterReads
  | _, .applyRate a b => a.rosterReads ++ b.rosterReads
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => a.rosterReads
  | _, _ => []

def ConditionExpr.rosterReads : ConditionExpr → List (String × List String)
  | .cmp _ a b => a.rosterReads ++ b.rosterReads
  | .both a b | .either a b | .guarded _ a b => a.rosterReads ++ b.rosterReads
  | .clause _ a | .neg a => a.rosterReads
  | _ => []

def checkRosterDecl (r : StatutoryRule) : Except String Unit := do
  let reads := r.pre.rosterReads ++ (r.exc.map ConditionExpr.rosterReads).getD [] ++
    r.outputs.flatMap (fun p => p.2.rosterReads)
  let some spec := r.roster | do
    unless reads.isEmpty do throw ("undeclared roster in " ++ r.id)
    return
  let keys := spec.classes
  unless !keys.isEmpty && !(spec.id :: keys).any isBlankString &&
      keys.eraseDups == keys && spec.unique.eraseDups == spec.unique && spec.unique.all keys.contains &&
      reads.all (fun (id,ks) => id == spec.id && !ks.isEmpty && ks.all keys.contains) &&
      (spec.weights.isEmpty || (spec.weights.map Prod.fst == keys && spec.weights.all (·.2 > 0))) do
    throw ("invalid roster specification in " ++ r.id)

private def sameClasses (xs ys : List String) :=
  xs.all ys.contains && ys.all xs.contains

/-- Classes describe observations. Weights belong to an individual rule.
    The order of an enumeration is immaterial to class membership. -/
def checkRosterSchema (rules : List StatutoryRule) : Except String Unit := do
  let specs := rules.filterMap (·.roster)
  for s in specs do
    unless specs.all (fun t => t.id != s.id ||
        (sameClasses s.classes t.classes && sameClasses s.unique t.unique)) do
      throw ("inconsistent roster declarations for " ++ s.id)

def checkRosters (rules : List StatutoryRule) (rs : List (String × Roster)) : Except String Unit := do
  checkRosterSchema rules
  unless (rs.map Prod.fst).eraseDups.length == rs.length do throw "duplicate roster"
  for (id,r) in rs do
    let some spec := (rules.filterMap (·.roster)).find? (·.id == id)
      | throw ("unknown or inactive roster " ++ id)
    let ids := r.rows.map (·.id)
    unless ids.eraseDups == ids && !ids.any isBlankString do throw "duplicate or empty member"
    unless r.rows.all (fun m => spec.classes.contains m.kind) do throw "invalid member class"
    for k in spec.unique do
      if (r.rows.filter (fun m => m.kind == k && r.membership m != .tFalse)).length > 1 then
        throw ("multiple candidates for unique class " ++ k)

structure Fraction where
  numerator : Nat
  denominator : Nat
  deriving Lean.ToJson, DecidableEq, Repr

structure ShareRange where
  id : String
  lower : Fraction
  upper : Fraction
  deriving Lean.ToJson, DecidableEq, Repr

/-- An exact ratio, without floor division. Bounds do not assume that
    independently possible allocations can be attained simultaneously. -/
def RosterSpec.shares (spec : RosterSpec) (r : Roster) : List ShareRange :=
  let weight := fun m : Member => (spec.weights.lookup m.kind).getD 0
  let total := r.aggregate (fun m => .exact (weight m))
  let zero : Fraction := ⟨0,1⟩
  r.rows.map fun m =>
    let w := weight m
    let status := r.membership m
    let lo := if status == .tTrue then
        (total.hi.map (fun n => Fraction.mk w (max 1 n))).getD zero
      else zero
    let hi := match status with
      | .tFalse => zero
      | .tTrue => ⟨w,max 1 total.lo⟩
      | .tUnknown => ⟨w,max 1 (total.lo + w)⟩
    ⟨m.id,lo,hi⟩

end LexKernel
