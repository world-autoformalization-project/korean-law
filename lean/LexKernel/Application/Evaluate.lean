import LexKernel.Ports.Export
import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Analysis
import LexKernel.Semantics.Transitions
import LexKernel.Application.Justification

namespace LexKernel.Application
open Lean Semantics Ports

def resultAmount (v : Amount) : Json :=
  match v.val with
  | none => .mkObj [("status",.str "error")]
  | some i =>
    let known := !v.canErr && i.lo.isSome && i.lo == i.hi
    .mkObj [("status",.str (if known then "known" else "unknown")),
      ("value",if known then toJson i.lo else .null), ("lo",toJson i.lo), ("hi",toJson i.hi),
      ("canErr",toJson v.canErr)]

def layerValues (d : Decision) (i : Nat) : List (String × Json) :=
  [("epistemic",truth (d.epistemic.ruleTruth i)),
   ("adjudicative",truth (d.adjudicative.ruleTruth i)),
   ("pleadingClosure",truth (d.closure.ruleTruth i))]

def analysis (p : Program) (c : Case) (id : String) : Except String Json := do
  let ids := p.rules.map (·.id)
  unless ids.contains id do throw "unknown sensitivity target"
  let result ← p.analyze c (ids.indexOf id)
  let impact := match result with
    | .leaf .tTrue => "DETERMINED_ACTIVE"
    | .leaf .tFalse => "DETERMINED_INACTIVE"
    | .leaf .tUnknown => "UNRESOLVED"
    | .branch .. => "CONTINGENT_ON_SLOTS"
  return .mkObj [("status",.str impact),("critical",toJson result.critical)]

def bodyStatus (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (r : CoreRule) (result : RefEvalResult) : Truth3 :=
  if ruleBodyActive prog env layer false r result.lower result.upper then .tTrue
  else if ruleBodyActive prog env layer true r result.upper result.lower then .tUnknown
  else .tFalse

private def decisionWithTransitions (p : Program) (c : Case) :
    Except String (Decision × List TransitionRecord) := do
  let d := p.historyDecision c
  for (key,v) in c.stipulations do
    unless p.keys.contains key.canonical do throw "no in-force judgment for stipulation"
    if v != .tTrue then
      let direct := p.historyDecision {c with stipulations := c.stipulations.filter (·.1 != key)}
      if direct.closure.ruleTruth (p.rules.length + p.keys.indexOf key.canonical) == .tTrue then
        throw "stipulation contradicts established support"
  return (d, ← p.transitions c d.closure)

def checkedDecision (p : Program) (c : Case) : Except String Decision := do
  return (← decisionWithTransitions p c).1

private def transitionJson (c : Case) (records : List TransitionRecord) (r : TransitionRecord) : Json :=
  let a := r.act
  let q := r.query c.timeline.asOf
  Json.mkObj ([("rule",.str r.rule), ("spec",toJson r.spec), ("result",judgment r.result),
    ("stateIdentity",toJson r.identity),
    ("establishes",toJson a.establishes),
    ("knownFrom",toJson ((a.knownFrom.orElse (fun _ => a.occurred)).map Date.iso)),
    ("occurred",toJson (a.occurred.map Date.iso)), ("scheduledFrom",toJson (a.scope.begins.map Date.iso)),
    ("power",truth a.power), ("exercise",truth a.exercise), ("lawful",truth a.lawful),
    ("valid",truth (a.valid q.knownAt)), ("effective",truth (a.effective q)),
    ("state",truth (r.state c records))] ++
    (if r.permanentSupersession then [("permanentSupersession",toJson true)] else []) ++
    (if r.supersedes.isEmpty then [] else [("supersedes",toJson r.supersedes),
      ("displacement",truth (r.effect q).displacement)]) ++
    (if r.effectiveUntil.isSome then [("effectiveUntil",toJson (a.scope.ends.map Date.iso))] else []))

private def obligationJson (r : ObligationRecord) : Json :=
  let contribution := fun (e : DutyContribution) => Json.mkObj [
    ("path",dutyEvent e.path),("event",toJson e.event),("occurred",toJson e.change.effectiveFrom),
    ("effective",truth e.change.effective),("won",toJson e.won)]
  let transfer := fun x : DutyTransfer × DutyContribution => Json.mkObj [
    ("debtor",.str x.1.debtor),("creditor",.str x.1.creditor),("act",contribution x.2)]
  .mkObj [("rule",.str r.rule),("source",.str r.source),("duty",position r.spec.duty),
    ("objectId",.str r.spec.objectId),("jurisdiction",.str r.spec.jurisdiction),
    ("accrual",toJson r.spec.accrual),("triggerDate",toJson r.trigger),("created",truth r.created),
    ("currentDuty",toJson (r.currentDuty.map position)),("violationCheckpoint",toJson r.checkpoint),
    ("expiredAt",toJson r.expiredAt),("terminated",truth r.terminated),
    ("transfers",toJson (r.transfers.map transfer)),
    ("principalWon",toJson r.principal),("balanceWon",toJson r.balance),
    ("outstanding",truth r.outstanding),("discharged",truth r.discharged),("released",truth r.released),
    ("violated",toJson (r.violated.map truth)),
    ("violation",toJson (r.spec.violation.map fun (id,k) =>
      Json.mkObj [("rule",.str id),("key",judgment k)])),
    ("performances",toJson (r.performances.map contribution)),
    ("releases",toJson (r.releases.map contribution))]

private def scopedEffectJson (p : Program) (c : Case) (d : Decision) (r : StatutoryRule)
    (spec : ScopedEffectSpec) (query : EffectQuery) : Json :=
  let t := c.timeline
  let support := p.supportTruth d.closure r r.primary
  let date := fun k => toJson ((t.event k).map Date.iso)
  .mkObj [("spec",toJson spec), ("conclusion",judgment r.primary),
    ("begins",date spec.beginsEvent), ("occurred",date spec.occursEvent),
    ("knownAt",.str t.asOf.iso), ("legalDate",.str query.legalDate.iso),
    ("person",.str query.person), ("objectId",.str query.objectId),
    ("jurisdiction",.str query.jurisdiction), ("support",truth support),
    ("applies",truth (spec.applies t support query))]

@[nospecialize] private def render (laws : List StatutePackage) (p : Program) [p.OriginTable] (c : Case)
    (sensitivity : Option String) (query : Option EffectQuery) : Except String Json := do
  let indexed : List (StatutoryRule × Nat) := p.rules.zip (List.range p.rules.length)
  let (d,transitions) ← decisionWithTransitions p c
  let env := p.environment c
  let procedural := if c.procedure == .civilPleading then EvalLayer.pleadingClosure else .adjudicative
  let (authoritative,prior) := p.historyTrace c procedural
  let compiled := authoritative
  let epistemic := p.historyLayer c .epistemic
  let graph := compiled.graph
  let stipulated := Justification.stipulationDependencies p c d compiled graph prior
  let mut results := []
  for (r,i) in indexed do
    let active := d.closure.ruleTruth i == Truth3.tTrue
    let accepted := if active then p.established d.closure r else []
    let values := if active then r.outputs.map (fun (k,v) => (k,resultAmount (v.eval c p.tables))) else []
    let defeated := indexed.filterMap fun (other,j) =>
      if d.closure.ruleTruth j == Truth3.tTrue && other.overrides.any (·.target == r.id) then some other.id else none
    let unresolved := indexed.filterMap fun (other,j) =>
      if d.closure.ruleTruth j == Truth3.tUnknown && other.overrides.any (·.target == r.id) then some other.id else none
    let normValid := if ruleInvalidated compiled i d.closure.lower then Truth3.tFalse
      else if ruleInvalidated compiled i d.closure.upper then Truth3.tUnknown else Truth3.tTrue
    let some er := epistemic.rules[i]? | throw "invalid epistemic index"
    let some pr := authoritative.rules[i]? | throw "invalid procedural index"
    let ratios := do
      let spec ← r.roster
      guard (!spec.weights.isEmpty && accepted.contains r.primary)
      let roster ← c.rosters.lookup spec.id
      return spec.shares roster
    let uncertainShare := ratios.any (fun xs => xs.any (fun x =>
      x.lower.numerator * x.upper.denominator != x.upper.numerator * x.lower.denominator))
    let unboundedRoster := r.roster.any fun spec =>
      !spec.weights.isEmpty && accepted.contains r.primary &&
        ((c.rosters.lookup spec.id).map (·.openWorld)).getD true
    let incomplete := unboundedRoster || uncertainShare || values.any (fun (_,v) => optional v "status" != .str "known") ||
      r.conclusions.any (fun k => p.supportTruth d.closure r k == .tUnknown)
    let effectStatus := if active && incomplete then Truth3.tUnknown
      else if active && accepted.isEmpty then .tFalse else d.closure.ruleTruth i
    let view := query.bind fun q => r.scopedEffect.map fun s => scopedEffectJson p c d r s q
    let outcome := Json.mkObj (layerValues d i ++
      (view.toList.map fun v => ("scopedEffect",v)) ++
      (ratios.toList.map fun xs => ("shares",toJson xs)) ++ [
      ("slotDependencies",toJson (((slotDependencies compiled graph i ++ (prior i).slots).eraseDups))),
      ("stipulationDependencies",toJson ((stipulated i).map judgment)),
      ("normValid",truth normValid),
      ("conditionsSatisfied",truth (bodyStatus epistemic env .epistemic er d.epistemic)),
      ("procedurallyEstablished",truth (bodyStatus authoritative env procedural pr d.closure)),
      ("effectFullyDetermined",truth effectStatus), ("possibleDefeaters",toJson unresolved),
      ("source",.str r.source.id), ("derivedFrom",toJson r.derivedFrom),
      ("fiction",if active then toJson r.fiction else .null), ("defeatedBy",toJson defeated),
      ("anchor",.str (c.anchor r.anchor).iso),
      ("anchorDefaulted",toJson (r.anchor != "asOf" && (c.timeline.event r.anchor).isNone)), ("computedValues",.mkObj values),
      ("effect",toJson ((Judgment.firstPosition accepted).map position)),
      ("conclusions",toJson (accepted.map judgment)),
      ("validity",toJson ((Judgment.firstValidity accepted).map reprStr))])
    results := (r.id,outcome) :: results
  let judgments := (p.keys.zip (List.range p.keys.length)).map fun (k,j) =>
    let paths : List Json := indexed.filterMap fun (pair : StatutoryRule × Nat) =>
      let (r,i) := pair
      if r.claims.contains k then
        some (justificationPath p c d compiled graph stipulated k r i prior)
      else none
    let node := p.rules.length + j
    Json.mkObj (layerValues d node ++ [("key",judgment k),
      ("slotDependencies",toJson (((slotDependencies compiled graph node ++ (prior node).slots).eraseDups))),
      ("stipulationDependencies",toJson ((stipulated node).map judgment)),
      ("stipulated",toJson ((c.stipulations.lookup k).map truth)), ("paths",toJson paths)])
  let extra ← match sensitivity with
    | some id => analysis p c id
    | none => pure Json.null
  let gaps := p.uncovered.map fun (key,sources) =>
    Json.mkObj [("key",judgment key),("excludedSourceVersions",toJson sources)]
  let missingPaths := (p.supportGaps c).map fun (id,k) =>
    Json.mkObj [("producer",.str id),("key",judgment k)]
  return .mkObj [("supportGaps",toJson missingPaths),("coverageGaps",toJson gaps),("convergence",.str (classify graph d.closure)),
    ("transitions",toJson (transitions.map (transitionJson c transitions))),
    ("obligations",toJson ((p.obligations c d.closure).map obligationJson)),
    ("inputContradictions",toJson (← inputDiagnostics laws c)), ("procedure",.str (if c.procedure == .civilPleading then "civilPleading" else "openRecord")), ("rules",.mkObj results), ("judgments",toJson judgments), ("sensitivity",extra)]

def evaluate (laws : List StatutePackage) (c : Case) (slice : List String := [])
    (sensitivity : Option String := none) (query : Option EffectQuery := none) : Except String Json := do
  let c := c.atRecord
  if query.any (fun q => c.timeline.asOf.lt q.legalDate) then throw "legalDate after record cutoff"
  let p ← buildProgram laws c slice
  render laws p c sensitivity query

end LexKernel.Application
