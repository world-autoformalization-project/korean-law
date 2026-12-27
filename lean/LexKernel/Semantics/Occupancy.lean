import LexKernel.Semantics.SharedSupport
import LexKernel.Semantics.Joint
import LexKernel.Semantics.Composition

/-! Occupancy observes accepted paths. In particular a successful power
    or an unperformed duty is never an entry. The consumer observes
    membership only and cannot support an entry or an exit. -/
namespace LexKernel.Grounding.Joint.Occupancy
open History

structure Path where
  producer : String
  change : Change

structure Claim where
  person : String
  seat : String
  route : Option String
  entry : Path
  removal : List Path
  ends : Option Date
  current : Truth3

private def path (p : Program) (d : Decision) (c : Case) (r : Instance)
    (id event : String) (enters : Bool) : Path :=
  let producer := address r.scope id
  let day := c.timeline.event (r.observation event)
  let status := match p.rules.find? (·.id == producer) with
    | none => Truth3.tUnknown
    | some rule => p.sharedSupport d rule rule.primary
  let effective := match day with
    | some t => if t.le c.timeline.asOf then status else .tFalse
    | none => if status == .tFalse then .tFalse else .tUnknown
  ⟨producer,⟨day,enters,effective⟩⟩

private def claim (s : Occupancy) (p : Program) (d : Decision) (c : Case)
    (rows : List Instance) (r : Instance) : Except String Claim := do
  let person ← r.get s.person
  let seat ← r.get s.seat
  let group ← r.get s.groupRole
  let entry := path p d c r s.entryRule s.entryDate true
  let ends := c.timeline.event (r.observation s.termEnd)
  if ends.any (fun t => entry.change.effectiveFrom.any fun start => t.le start) then
    throw ("invalid term end: " ++ r.scope)
  let expiry : List Change := (ends.filter (·.le c.timeline.asOf)).toList.map fun t =>
    ⟨some t,false,.tTrue⟩
  let exits ← (rows.filter (·.profile == s.exitProfile)).filterM fun x =>
    return (← x.get s.groupRole) == group && (← x.get s.officer) == person &&
      (← x.get s.office) == seat
  let removals := exits.map fun x => path p d c x s.exitRule s.exitDate false
  let changes := entry.change :: (removals.map Path.change ++ expiry)
  let roles := ((c.rosters.lookup (r.observation s.routeRoster)).map (·.rows) |>.getD []).filter
    fun a => a.included == .tTrue && s.routes.contains a.kind
  let route := match roles with | [x] => some x.kind | _ => none
  return ⟨person,seat,route,entry,removals,ends,holdsAt .tFalse changes⟩

private def competes (x y : Claim) :=
  y.entry.producer != x.entry.producer && y.current != .tFalse &&
    (x.person == y.person || x.seat == y.seat)

/-- A rival's later departure cannot retrospectively make an earlier
    vacancy certain. Term ends are exclusive, whereas same-day removal
    provides no evidence of relative order. -/
private def liveAtEntry (x y : Claim) : Bool :=
  match x.entry.change.effectiveFrom with
  | none => y.current != .tFalse
  | some t =>
    y.entry.change.effective != .tFalse && !y.entry.change.effectiveFrom.any (t.lt ·) &&
    !y.ends.any (·.le t) &&
    !y.removal.any fun r => r.change.effective == .tTrue &&
      r.change.effectiveFrom.any fun removed =>
        removed.lt t && y.entry.change.effectiveFrom.any (·.lt removed)

private def disputedAtEntry (s : Occupancy) (claims : List Claim) (x : Claim) :=
  let live := claims.filter (liveAtEntry x)
  let potential := live.filter fun y => y.route == x.route || y.route.isNone
  potential.length > s.routeCapacity || live.any fun y =>
    y.entry.producer != x.entry.producer && (x.person == y.person || x.seat == y.seat)

def membership (s : Occupancy) (claims : List Claim) (x : Claim) : Truth3 :=
  let potential := claims.filter fun y => y.current != .tFalse && (y.route == x.route || y.route.isNone)
  if x.current == .tFalse then .tFalse
  else if x.route.isNone || claims.any (competes x) || potential.length > s.routeCapacity ||
      disputedAtEntry s claims x then .tUnknown
  else x.current

theorem no_competing_member (s : Occupancy) (xs : List Claim) (x y : Claim)
    (supported : membership s xs x = .tTrue) (hy : y ∈ xs)
    (distinct : y.entry.producer ≠ x.entry.producer) (possible : y.current ≠ .tFalse) :
    x.person ≠ y.person ∧ x.seat ≠ y.seat := by
  have h : ¬ xs.any (competes x) := by
    intro collision
    simp [membership,collision] at supported
    split at supported <;> contradiction
  have no := fun z => h (List.any_eq_true.mpr ⟨y,hy,z⟩)
  simp [competes,distinct,possible] at no
  exact no

/-- Decide each membership once under the same quota used to bound
    this cohort. The observer and the report read that same decision. -/
structure Inventory where
  private mk ::
  group : String
  observer : Option String
  assessed : List (Claim × Truth3)
  linkedUpper : Nat

def Inventory.claims (v : Inventory) := v.assessed.map Prod.fst

def Inventory.confirmed (v : Inventory) :=
  v.assessed.filterMap fun (x,status) => if status == .tTrue then some x else none

def Inventory.linkedLower (v : Inventory) := v.confirmed.length

private def summarize (s : Occupancy) (group : String) (observer : Option String)
    (claims : List Claim) : Inventory :=
  let possible := claims.filter (·.current != .tFalse)
  let seats := (possible.map Claim.seat).eraseDups.length
  let people := (possible.map Claim.person).eraseDups.length
  let known := s.routes.map fun k =>
    min s.routeCapacity (possible.filter (·.route == some k)).length
  let unclassified := (possible.filter (·.route.isNone)).length
  let upper := min (min seats people) (known.sum + unclassified)
  ⟨group,observer,claims.map (fun x => (x,membership s claims x)),upper⟩

/-- Encode the uncertain part as anonymous count witnesses. Assigning
    names to them would pick a winner among competing claims. Only the
    full roster size may be read by the registered observer. -/
private def observe (s : Occupancy) (consumer : StatutoryRule) (c : Case) (v : Inventory) :
    Except String Case := do
  let some spec := consumer.roster | throw "missing inventory roster"
  unless consumer.pre.rosterReads == [(spec.id,spec.classes)] && consumer.outputs.isEmpty &&
      consumer.exc.isNone && spec.classes.contains s.memberClass do throw "observer must read total size only"
  let known := v.confirmed.map fun x => Member.mk (address "known" x.person) s.memberClass .tTrue
  unless known.length ≤ v.linkedUpper do throw "inconsistent inventory bounds"
  let uncertain := (List.range (v.linkedUpper - known.length)).map fun i =>
    Member.mk (address "possible" (toString i)) s.memberClass .tUnknown
  let members := rosterOf (known ++ uncertain) false
  let [credential] := consumer.leaves.filterMap (fun | .fact k .. => some k | _ => none)
    | throw "ambiguous inventory credentials"
  let allProved := uncertain.isEmpty
  return {c with
    rosters := (spec.id,members) :: c.rosters
    fact := fun k => if k == credential then (if allProved then some (.flag true) else none) else c.fact k}

def derive (s : Occupancy) (laws : List StatutePackage) (rows : List Instance)
    (c : Case) : Except String (Case × List Inventory) := do
  let entries := rows.filter (·.profile == s.entryProfile)
  let inventories := rows.filter (·.profile == s.inventory)
  if entries.isEmpty && inventories.isEmpty then return (c,[])
  let ids := inventories.map fun r => address r.scope s.observer
  let initial := laws.map fun m => {m with rules := m.rules.filter fun r => !ids.contains r.id}
  let consumers := (laws.flatMap (·.rules)).filter fun r => ids.contains r.id
  let p ← buildProgram initial c
  Composition.isolated p.editions consumers
  let d := p.historyDecision c
  let groups := ((← entries.mapM (·.get s.groupRole)) ++ inventories.map (·.object)).eraseDups
  let mut out := c
  let mut summaries := []
  for group in groups do
    let linked ← entries.filterM fun r => return (← r.get s.groupRole) == group
    let claims ← linked.mapM (claim s p d c rows)
    let inventory := inventories.find? (·.object == group)
    let v := summarize s group (inventory.map fun r => address r.scope s.observer) claims
    if let some row := inventory then
      let [consumer] := consumers.filter (·.id == address row.scope s.observer)
        | throw "missing inventory observer"
      unless consumer.leaves.any (fun | .fact k .. => k == row.observation s.credential | _ => false)
        do throw "missing inventory credentials"
      if consumer.activeAt c.atRecord then
        out ← observe s consumer out v
    summaries := v :: summaries
  return (out,summaries.reverse)

end LexKernel.Grounding.Joint.Occupancy
