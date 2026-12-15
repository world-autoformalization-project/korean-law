import LexKernel.Semantics.FiniteRelation
import LexKernel.Semantics.Quantity

namespace LexKernel

structure RelationRow where
  id : String
  scope : String
  bindings : List (String × String)
  input : Case
  unresolved : List String := []

/-- Check the names against all declared effects and all schemes before
    partitioning. A shared asset already has one identifier in the row. -/
def checkRelationRoles (actors : List String) (plans : List Grouping) (scopeRole : String)
    (rows : List RelationRow) : Except String Unit := do
  let groups := plans.map (·.groupRole)
  let identities := plans.map (·.identityRole)
  let known := (actors ++ groups ++ identities ++ [scopeRole]).eraseDups
  for row in rows do
    let keys := row.bindings.map Prod.fst ++ row.unresolved
    unless keys.eraseDups == keys do throw ("duplicate role in relation: " ++ row.id)
    for (role,id) in row.bindings do
      unless known.contains role do throw ("unknown relation role: " ++ role)
      if role == scopeRole && id != row.scope then throw ("inconsistent scope role: " ++ role)
    for role in row.unresolved do
      unless groups.contains role && !identities.contains role && role != scopeRole do
        throw "unknown entity ID outside grouping role"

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
  if rows.isEmpty then throw "empty group"
  for row in rows do
    let c := row.input
    match c.fact plan.sumKey with
    | some (.number n) => if n < 0 then throw "negative group amount"
    | none | some .absent => pure ()
    | _ => throw "invalid group amount"
  let r : Relation RelationRow := {rows}
  return r.aggregate (weight plan)

/-- One allocation concerns one record and one set of common inputs per scope.
    Check this before grouping, even when a group has only one member. -/
private def checkScope (plan : Option Grouping) (rows : List RelationRow) : Except String Unit := do
  let some first := rows.head? | return
  let base := first.input
  for row in rows do
    let c := row.input
    if c.timeline.asOf != base.timeline.asOf || c.procedure != base.procedure ||
        plan.any (fun g => g.uniformFacts.any (fun k => c.fact k != base.fact k) ||
          g.uniformEvents.any (fun k => c.timeline.event k != base.timeline.event k)) then
      throw "inconsistent group context within allocation scope"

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
  let rows := rows.map fun row => {row with input := row.input.atRecord}
  let observed : Relation RelationRow := {rows}
  for (_,population) in observed.groupBy (·.scope) do
    checkScope plan population.rows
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
