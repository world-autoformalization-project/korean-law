import LexKernel.Semantics.Case
import LexKernel.Semantics.Reachability

/-! Replay and project an observed graph. No rule selection or evaluation takes place here. -/
namespace LexKernel.Reachability
open Grounding

/-- Resolve identities before projecting a result, which no longer carries
    the query endpoints. A scope labels a question and cannot supply evidence. -/
def PathBinding.endpoints (b : PathBinding) (args : List Argument) (c : Case) :
    Except String (Entity .party × Entity .party) := do
  let read := fun role kind => do
    let [a] := args.filter (·.role == role) | throw "missing or ambiguous path role"
    unless a.kind == kind && !isBlankString a.id do throw "invalid path binding"
    pure a.id
  let x ← read b.sourceRole .party
  let y ← read b.targetRole .party
  if x == y then throw "identical bound path endpoints"
  if let some (role,key) := b.numericScope then
    let label ← read role .scope
    match c.atRecord.fact key with
    | some (.number n) =>
      unless label == toString n do throw "path scope disagrees with numeric observation"
    | some .absent | none => pure ()
    | _ => throw "invalid path quantity"
  return (⟨x⟩,⟨y⟩)

def Projection.observations (p : Projection) (r : Result) : List (String × Option Fact) :=
  let flag : Truth3 → Option Fact
    | .tTrue => some (.flag true)
    | .tFalse => some (.flag false)
    | .tUnknown => none
  let number := fun (v : Option Nat) => v.map fun n => Fact.number n
  [(p.flagKey .forward,flag r.forward), (p.flagKey .reverse,flag r.reverse),
    (p.flagKey .common,flag r.common), (p.lengthKey .forwardDistance,number r.forwardDistance),
    (p.lengthKey .reverseDistance,number r.reverseDistance),
    (p.lengthKey .firstLeg,number (r.commonLegs.map Prod.fst)),
    (p.lengthKey .secondLeg,number (r.commonLegs.map Prod.snd))]

/-- Only the graph can supply these observations. Check before writing
    even a missing answer, so no user entry is silently overwritten. -/
def Projection.attach (p : Projection) (c : Case) (q : Query .party) :
    Except String (Case × Result) := do
  if !p.valid || c.pathQuery.isSome then throw "invalid or repeated pathQuery"
  let answer ← q.evaluate
  let values := p.observations answer
  for (k,_) in values do
    if c.present k || (c.recorded k).isSome || (c.disclosed k).isSome ||
        (c.evidenceFrom k).isSome || c.derivedKeys.contains k || (c.rosters.lookup k).isSome then
      throw ("reserved pathQuery input: " ++ k)
  -- The graph is a snapshot. Today's links cannot authorize an earlier act.
  let record := {c with
    pathQuery := some ⟨c.timeline.asOf,p,q⟩
    fact := fun key => (values.lookup key).getD (c.fact key)
    evidenceFrom := fun key =>
      -- A missing witness has no onset. Never inherit an unrelated input's date.
      match values.lookup key with
      | some value => value.map fun _ => c.timeline.asOf
      | none => c.evidenceFrom key}
  return (record,answer)

end LexKernel.Reachability

namespace LexKernel
open Reachability

/-- Derive exactly the observable columns, including unknowns. Replay uses
    the original relation and endpoints rather than a submitted result. -/
def Case.graphValues (c : Case) : Except String (List (String × Option Fact)) :=
  match c.pathQuery with
  | none => .ok []
  | some ⟨d,p,q⟩ =>
    if p.valid && d.isValid && (d == c.timeline.asOf || c.timeline.asOf.lt d) then
      match q.evaluate with
      | .ok answer => .ok (p.observations answer)
      | .error e => .error e
    else .error "invalid pathQuery name or snapshot date"

private def Case.matchesGraph (c : Case) (rows : List (String × Option Fact)) (k : String) : Bool :=
  let value := (rows.lookup k).join
  decide (c.fact k = value ∧ c.evidenceFrom k = value.bind (fun _ => c.pathQuery.map (·.observed)) ∧
    c.disclosed k = none ∧ c.recorded k = none ∧ c.timeline.event k = none ∧
    c.slot k = none ∧ c.assessment k = none ∧ (c.rosters.lookup k).isNone = true ∧
    k ∉ c.derivedKeys)

/-- Check the complete projection and every reserved name visible to
    the current consumer. A Case has a total lookup function, so only
    the finite set of names actually read by a consumer can be checked. -/
def Case.checkGraph (c : Case) (keys : List String) : Except String Unit :=
  match c.graphValues with
  | .error e => .error e
  | .ok rows =>
    if ((keys.filter Projection.reserved) ++ rows.map Prod.fst).all (c.matchesGraph rows)
    then .ok () else .error "reserved pathQuery input disagrees with observation"

/-- Even before applying visibility, a projected fact has a successful
    query at the cutoff or later. Earlier replay hides a future snapshot. -/
theorem Case.checkGraph_witness (c : Case) (keys : List String) (key : String) (v : Fact)
    (checked : c.checkGraph keys = .ok ()) (read : key ∈ keys) (reserved : Projection.reserved key)
    (given : c.fact key = some v) :
    ∃ d p q result, c.pathQuery = some ⟨d,p,q⟩ ∧ q.evaluate = .ok result ∧
      (p.observations result).lookup key = some (some v) ∧
      c.evidenceFrom key = some d ∧ c.disclosed key = none ∧
      (d = c.timeline.asOf ∨ c.timeline.asOf.lt d = true) := by
  cases h : c.graphValues with
  | error => simp [checkGraph,h] at checked
  | ok rows =>
    simp only [checkGraph,h] at checked
    split at checked
    next ok =>
      have agrees := List.all_eq_true.mp ok key
        (List.mem_append_left _ (List.mem_filter.mpr ⟨read,reserved⟩))
      simp only [matchesGraph,decide_eq_true_eq] at agrees
      obtain ⟨same,onset,disclosure,_⟩ := agrees
      rw [given] at same
      rw [← same] at onset
      cases path : c.pathQuery with
      | none =>
        simp [graphValues,path] at h
        simp [h] at same
      | some sample =>
        obtain ⟨d,p,q⟩ := sample
        simp only [graphValues,path] at h
        split at h
        next validDate =>
          cases run : q.evaluate with
          | error => rw [run] at h; cases h
          | ok result =>
            rw [run] at h
            cases h
            refine ⟨d,p,q,result,rfl,run,?_,?_,disclosure,?_⟩
            · cases f : (p.observations result).lookup key <;> simp [f] at same ⊢
              exact same.symm
            · simpa [path] using onset
            · simpa using (Bool.and_eq_true_iff.mp validDate).2
        next => cases h
    next => cases checked

/-- Every visible graph fact is established on this record date. -/
theorem Case.checkGraph_visible (c : Case) (keys : List String) (key : String) (v : Fact)
    (checked : c.checkGraph keys = .ok ()) (read : key ∈ keys) (reserved : Projection.reserved key)
    (given : c.atRecord.fact key = some v) :
    ∃ p q result, c.pathQuery = some ⟨c.timeline.asOf,p,q⟩ ∧ q.evaluate = .ok result ∧
      (p.observations result).lookup key = some (some v) ∧
      c.evidenceFrom key = some c.timeline.asOf ∧ c.disclosed key = none := by
  simp only [atRecord] at given
  split at given
  next visible =>
    obtain ⟨d,p,q,r,graph,run,found,onset,reported,now | later⟩ :=
      c.checkGraph_witness keys key v checked read reserved given
    · subst d
      exact ⟨p,q,r,graph,run,found,onset,reported⟩
    · simp [visibleAtRecord,onset,later] at visible
  next => cases given

end LexKernel
