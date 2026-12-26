import LexKernel.Semantics.ConflictDiscovery
import LexKernel.Semantics.DefeatReport
import LexKernel.Semantics.StatutoryArguments

/-! Observe one authored dispute in the selected case. Discovery neither
    adds attacks to that dispute nor confers legal authority on a claim. -/
namespace LexKernel.Semantics.StatutoryArguments
open Justification

inductive Origin where
  | statute (path : ConflictDiscovery.Path)
  | argument (claim : Argument)

def Origin.key : Origin → Judgment
  | .statute p => p.key
  | .argument a => a.conclusion

def Origin.id : Origin → String
  | .statute p => p.rule.id
  | .argument a => a.id

private def commonScope (t : EventTimeline) : Origin → Origin → Truth3
  | .statute p, .statute q => ConflictDiscovery.sameScope t p q
  | .statute p, .argument _ | .argument _, .statute p => ConflictDiscovery.sameObservation t p
  | .argument _, .argument _ => .tTrue

/-- A producer can be active even when its conclusion is rebutted.
    Blockers are effective rule-level attacks, distinguished from a lack
    of support. Argument rows have no statutory validity to report. -/
structure Participation where
  origin : Origin
  active : Truth3
  support : Truth3
  blockedBy : List String
  possiblyBlockedBy : List String

structure Conflict where
  private mk ::
  context : Context
  layer : EvalLayer
  left : Participation
  right : Participation
  sameScope : Truth3

def Conflict.coSupported (pair : Conflict) : Truth3 :=
  ConflictDiscovery.jointSupport pair.sameScope pair.left.support pair.right.support

theorem Conflict.coSupported_iff (pair : Conflict) :
    pair.coSupported = .tTrue ↔ pair.sameScope = .tTrue ∧
      pair.left.support = .tTrue ∧ pair.right.support = .tTrue :=
  ConflictDiscovery.jointSupport_iff ..

variable {laws : List StatutePackage} {c : Case} {slice : List String} {ctx : Context}
  {d : Dispute} {ws : List Warrant}

/-- Retain every authored direction and producer, including opposing
    conclusions of a single rule. No argument from another case or
    context can be supplied separately from the checked resolution. -/
def Resolution.origins (r : Resolution laws c slice ctx d ws) : List Origin :=
  (ConflictDiscovery.paths r.selection.rules).map Origin.statute ++ d.arguments.map Origin.argument

def Resolution.conflictCandidates (r : Resolution laws c slice ctx d ws) :=
  ConflictDiscovery.candidatesBy Origin.key r.origins

theorem Resolution.conflictCandidates_iff (r : Resolution laws c slice ctx d ws) (a b : Origin) :
    ((a,b) ∈ r.conflictCandidates ∨ (b,a) ∈ r.conflictCandidates) ↔
      a ∈ r.origins ∧ b ∈ r.origins ∧ a.key.conflicts b.key = true :=
  ConflictDiscovery.candidatesBy_iff Origin.key r.origins a b

/-- Without argument rows even the order of the statutory pairs is unchanged. -/
theorem Resolution.conflictCandidates_empty (r : Resolution laws c slice ctx d ws)
    (none : d.arguments = []) :
    r.conflictCandidates =
      (ConflictDiscovery.candidates (ConflictDiscovery.paths r.selection.rules)).map
        (fun (a,b) => (Origin.statute a,Origin.statute b)) := by
  simp only [conflictCandidates,origins,none,List.map_nil,List.append_nil]
  exact ConflictDiscovery.candidatesBy_map Origin.key Origin.statute _

/-- Read only joined indices. The attack targets have the same identities
    across layers, but each attacker's status belongs to the requested layer. -/
def Resolution.conflicts (r : Resolution laws c slice ctx d ws) (l : EvalLayer) :
    Except String (List Conflict) := do
  let ids := r.program.rules.map (·.id)
  let t := c.atRecord.timeline
  let attacks := r.program.defeatIndex (r.result l)
  let observe := fun (p : Origin) => do
    let active ← r.status l p.id
    let support ← r.support l p.id p.key
    let some blockers := attacks.lookup (ids.indexOf p.id) | throw "unknown conflict producer"
    return Participation.mk p active support blockers.definite blockers.possible
  r.conflictCandidates.mapM fun (a,b) => do
    return ⟨ctx,l,← observe a,← observe b,commonScope t a b⟩

end LexKernel.Semantics.StatutoryArguments
