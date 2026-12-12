import LexKernel.Semantics.FiniteRelation
import LexKernel.Semantics.Quantity

namespace LexKernel

structure RelationRow where
  id : String
  scope : String
  bindings : List (String × String)
  input : Case
  unresolved : List String := []

/-- The three identifier domains are disjoint even if the strings coincide. -/
inductive Subject where
  | localRow (id : String)
  | actor (id : String)
  | collective (id : String)
  deriving DecidableEq

structure ClaimGroup where
  members : List RelationRow
  subject : Subject
  uncertain : Bool
  total : Option Nat
  possible : Relation.Bounds

private def identityOf (plan : Grouping) (row : RelationRow) : Subject :=
  match row.bindings.lookup plan.identityRole with
  | some id => .actor id
  | none => .localRow row.id

/-- A known group applies to every contract of that actor within this scope. -/
private def subjects (plan : Grouping) (rows : List RelationRow) :
    Except String (List (Subject × RelationRow)) := do
  rows.mapM fun row => do
    let actor := identityOf plan row
    let same := rows.filter fun x => x.scope == row.scope && identityOf plan x == actor
    let names := (same.filterMap fun x => x.bindings.lookup plan.groupRole).eraseDups
    match names with
    | [] => return (actor,row)
    | [name] => return (.collective name,row)
    | _ => throw "inconsistent group assignments for one actor"

private def weight (plan : Grouping) (row : RelationRow) : Relation.Bounds :=
  match row.input.fact plan.sumKey with
  | some (.number n) => .exact n.toNat
  | _ => ⟨0,none⟩

private def groupInput (plan : Grouping) (rows : List RelationRow) :
    Except String Relation.Bounds := do
  let some first := rows.head? | throw "empty group"
  for row in rows do
    let c := row.input
    if c.timeline.asOf != first.input.timeline.asOf || c.procedure != first.input.procedure ||
        plan.uniformFacts.any (fun k => c.fact k != first.input.fact k) ||
        plan.uniformEvents.any (fun k => c.timeline.event k != first.input.timeline.event k) then
      throw "inconsistent group context"
    match c.fact plan.sumKey with
    | some (.number n) => if n < 0 then throw "negative group amount"
    | none | some .absent => pure ()
    | _ => throw "invalid group amount"
  let r : Relation RelationRow := {rows}
  return r.aggregate (weight plan)

/-- Partition before qualification. Unknown shared membership can change
    every share within the same scope, including those of competing groups. -/
def claimGroups (plan : Option Grouping) (rows : List RelationRow) (openWorld : Bool) :
    Except String (List ClaimGroup) := do
  if rows.isEmpty then throw "empty relations"
  if (rows.map (·.id)).eraseDups.length != rows.length then throw "duplicate participant"
  for row in rows do
    if row.id.trim.isEmpty || row.scope.trim.isEmpty then throw "missing participant or scope"
    if row.unresolved.any (fun k => plan.map (·.groupRole) != some k) then
      throw "unknown entity ID outside grouping role"
  let some g := plan | return rows.map fun r => ⟨[r],.localRow r.id,false,none,.exact 0⟩
  let keyed : Relation (Subject × RelationRow) := {rows := ← subjects g rows}
  let groups := keyed.groupBy fun (subject,row) => (row.scope,subject)
  groups.mapM fun ((scope,subject),group) => do
    let members := (group.orderBy (fun a b => a.2.id ≤ b.2.id)).rows.map Prod.snd
    let population := keyed.rows.filter (fun p => p.2.scope == scope)
    let unresolved := population.any fun (s,r) => match s with
      | .collective _ => false
      | _ => r.unresolved.contains g.groupRole
    let uncertain := unresolved && (openWorld || members.length != population.length)
    let total ← groupInput g members
    let possible : Relation (Subject × RelationRow) := {
      rows := population, openWorld := openWorld && uncertain
      membership := fun (s,_) => if s == subject then .tTrue
        else if uncertain then .tUnknown else .tFalse }
    return ⟨members,subject,uncertain,total.hi,possible.aggregate (fun p => weight g p.2)⟩

end LexKernel
