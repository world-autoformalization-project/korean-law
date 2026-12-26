import LexKernel.Application.Justification
import LexKernel.Application.Assessment
import LexKernel.Semantics.RuleEffects

namespace LexKernel.Application
open Lean Semantics Ports

/-- Reuse the same program-indexed table as the judgment paths. -/
def CheckedEffects.ruleEffects {p : Program} [table : p.OriginTable] (a : CheckedEffects p) :
    List RuleEffect :=
  have same : a.layers.closure.current.program = p := by
    rw [a.replayed,p.closure_effects]
    rfl
  @HistoryEffects.ruleEffects a.layers.closure (same.symm ▸ table)

/-- Keep the original operative fields. Render the other two readings
    against their own history, with the same rule and subject identity. -/
private def layered (layers : EffectLayers) (fields : List (String × Json))
    (project : HistoryEffects → Json) : List (String × Json) :=
  let operative := Json.mkObj fields
  let adj := if layers.closure.layer == .adjudicative then operative else project layers.adjudicative
  ("layers",Json.mkObj [("epistemic",project layers.epistemic),
    ("adjudicative",adj),("pleadingClosure",operative)]) :: fields

private def transitionFields (c : Case) (records : List TransitionRecord) (r : TransitionRecord) :=
  let a := r.act
  let q := r.query c.timeline.asOf
  [("exists",truth (a.existsAt q.knownAt)),("authorizedExercise",truth (a.authorizedExercise q.knownAt)),
    ("power",truth a.power),("exercise",truth a.exercise),("lawful",truth a.lawful),
    ("valid",truth (a.valid q.knownAt)),("support",truth a.support),("effective",truth (a.effective q)),
    ("state",truth (r.state c records))] ++
    (r.past.toList.map fun h => ("priorEdition", Json.mkObj [
      ("source",.str h.source.id),("from",toJson h.source.startDate),("untilExclusive",toJson h.stop),
      ("sha256",.str h.source.sha256),("onset",toJson h.onset),("atOnset",truth h.atOnset),
      ("beforeEnd",truth h.beforeEnd),("onExpiry",toJson h.policy)])) ++
    (if r.supersedes.isEmpty then [] else [("displacement",truth (r.effect q).displacement)])

private def transitionJson (c : Case) (layers : EffectLayers) (records : List TransitionRecord)
    (r : TransitionRecord) : Json :=
  let a := r.act
  let view := fun (e : HistoryEffects) => match e.transitions with
    | .error reason => Json.mkObj [("error",.str reason)]
    | .ok rows => match rows.find? (·.rule == r.rule) with
      | some row => Json.mkObj (transitionFields c rows row)
      | none => Json.mkObj [("error",.str "missing transition")]
  Json.mkObj ([("rule",.str r.rule), ("spec",toJson r.spec), ("result",judgment r.result),
    ("stateIdentity",toJson r.identity),("establishes",toJson a.establishes),
    ("knownFrom",toJson ((a.knownFrom.orElse (fun _ => a.occurred)).map Date.iso)),
    ("occurred",toJson (a.occurred.map Date.iso)), ("scheduledFrom",toJson (a.scope.begins.map Date.iso))] ++
    layered layers (transitionFields c records r) view ++
    (if r.permanentSupersession then [("permanentSupersession",toJson true)] else []) ++
    (if r.supersedes.isEmpty then [] else [("supersedes",toJson r.supersedes)]) ++
    (if r.effectiveUntil.isSome then [("effectiveUntil",toJson (a.scope.ends.map Date.iso))] else []))

private def obligationFields (r : ObligationRecord) :=
  let contribution := fun (e : DutyContribution) => Json.mkObj [
    ("path",dutyEvent e.path),("event",toJson e.event),("occurred",toJson e.change.effectiveFrom),
    ("effective",truth e.change.effective),
    ("won",if e.change.effective == .tTrue then toJson e.won else .null)]
  let transfer := fun x : DutyTransfer × DutyContribution => Json.mkObj [
    ("debtor",.str x.1.debtor),("creditor",.str x.1.creditor),("act",contribution x.2)]
  let payment := fun (e : PaymentEvent) => Json.mkObj [
    ("event",toJson e.event),("occurred",toJson e.occurred),("effective",truth e.effective),
    ("lowerWon",toJson e.lower),("upperWon",toJson e.greatest)]
  [("created",truth r.created),("currentDuty",toJson (r.currentDuty.map position)),
    ("principalWon",if r.created == .tTrue then toJson r.principal else .null),
    ("terminated",truth r.terminated),("transfers",toJson (r.transfers.map transfer)),
    ("balanceWon",toJson r.balance),("outstanding",truth r.outstanding),
    ("discharged",truth r.discharged),("released",truth r.released),("violated",toJson (r.violated.map truth)),
    ("performances",toJson (r.performances.map contribution)),("releases",toJson (r.releases.map contribution))] ++
    (if r.spec.amountKey.isNone then [] else
      [("paymentEvents",toJson ((PaymentEvent.collect r.performances).map payment))])

private def obligationJson (layers : EffectLayers) (r : ObligationRecord) : Json :=
  let view := fun (e : HistoryEffects) => match e.obligations.find? (·.rule == r.rule) with
    | some row => Json.mkObj (obligationFields row)
    | none => Json.mkObj [("error",.str "missing obligation")]
  .mkObj ([("rule",.str r.rule),("source",.str r.source),("duty",position r.spec.duty),
    ("objectId",.str r.spec.objectId),("jurisdiction",.str r.spec.jurisdiction),
    ("accrual",toJson r.spec.accrual),("triggerDate",toJson r.trigger),
    ("violationCheckpoint",toJson r.checkpoint),("expiredAt",toJson r.expiredAt),
    ("violation",toJson (r.spec.violation.map fun (id,k) =>
      Json.mkObj [("rule",.str id),("key",judgment k)]))] ++ layered layers (obligationFields r) view)

variable {laws : List StatutePackage} {raw : Case} {slice : List String}

/-- Render only the layers admitted with this record and selection. -/
def Assessment.obligationRows (a : Assessment laws raw slice) : List Json :=
  let layers := a.execution.layers
  layers.closure.obligations.map (obligationJson layers)

def Assessment.transitionRows (a : Assessment laws raw slice) : Except String (List Json) := do
  let layers := a.execution.layers
  let rows ← layers.closure.transitions
  return rows.map (transitionJson a.input layers rows)

/-- Resolve the subject within the selected rules. No caller can supply
    another subject, scope or record alongside this result. -/
def Assessment.scopedEffectAt (a : Assessment laws raw slice) [a.program.OriginTable]
    (i : Nat) (query : EffectQuery) : Option Json := do
  let p := a.program
  let layers := a.execution.layers
  let r ← p.rules[i]?
  let spec ← r.scopedEffect
  let t := a.input.timeline
  let fields := fun (e : HistoryEffects) =>
    let support := p.primarySupport e.result r
    [("support",truth support),("applies",truth (spec.applies t support query))]
  let date := fun k => toJson ((t.event k).map Date.iso)
  return .mkObj ([("spec",toJson spec), ("conclusion",judgment r.primary),
    ("begins",date spec.beginsEvent), ("occurred",date spec.occursEvent),
    ("knownAt",.str t.asOf.iso), ("legalDate",.str query.legalDate.iso),
    ("person",.str query.person), ("objectId",.str query.objectId),
    ("jurisdiction",.str query.jurisdiction)] ++ layered layers (fields layers.closure) (Json.mkObj ∘ fields))

end LexKernel.Application
