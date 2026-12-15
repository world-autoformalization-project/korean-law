import LexKernel.Application.SlotAnalysis
import LexKernel.Ports.Export
import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Analysis
import LexKernel.Semantics.Transitions
import LexKernel.Application.Effects
import LexKernel.Semantics.NormSupport
import LexKernel.Semantics.ConflictDiscovery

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

def analysis (p : Program) (c : Case) (id : String)
    (d : Decision := p.historyDecision c) : Except String Json := do
  let ids := p.rules.map (·.id)
  unless ids.contains id do throw "unknown sensitivity target"
  let result ← p.analyze c (ids.indexOf id)
  let impact := match result with
    | .leaf .tTrue => "DETERMINED_ACTIVE"
    | .leaf .tFalse => "DETERMINED_INACTIVE"
    | .leaf .tUnknown => "UNRESOLVED"
    | .branch .. => "CONTINGENT_ON_SLOTS"
  let keys := p.openSlots c
  let assessments := keys.filter p.legalSlotIds.contains
  let policy : List (String × Json) := if assessments.isEmpty then
      [("assumedStandard",.str "beyondReasonableDoubt")]
    else [("legalSlotIds",toJson assessments)] ++
      (if keys.all assessments.contains then [] else [("assumedProofStandard",.str "beyondReasonableDoubt")])
  return .mkObj (policy ++ [("status",.str impact),("critical",toJson result.critical),
    ("rule",.str id), ("current",truth (d.closure.ruleTruth (ids.indexOf id))),
    ("scope",.str "independentOpenSlots"), ("slots",toJson keys),
    ("observation",.str "rule.pleadingClosure"), ("caseChecksRepeated",.bool false)])

def bodyStatus (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (r : CoreRule) (result : RefEvalResult) : Truth3 :=
  if ruleBodyActive prog env layer false r result.lower result.upper then .tTrue
  else if ruleBodyActive prog env layer true r result.upper result.lower then .tUnknown
  else .tFalse

private def normResults (p : Program) [p.OriginTable] (d : Decision) : Json :=
  let refs := (p.editions.flatMap (·.norms)).map fun n => {n with key := n.key.canonical}
  let norms := refs.eraseDups
  toJson (norms.map fun n =>
    let levels := fun (f : RefEvalResult → Truth3) =>
      [("epistemic",truth (f d.epistemic)),("adjudicative",truth (f d.adjudicative)),
       ("pleadingClosure",truth (f d.closure))]
    let paths := (n.grounds p.editions p.rules).map fun r =>
      Json.mkObj ([("rule",.str r.id),("source",.str r.source.id),("article",.str r.source.article),
        ("from",.str r.source.startDate.iso),("to",toJson (r.source.endDate.map Date.iso)),
        ("sha256",.str r.source.sha256),("rank",label r.rank),("derivedFrom",toJson r.derivedFrom),
        ("selected",toJson (p.rules.any (·.id == r.id)))] ++
        levels (fun result => p.supportTruth result r n.key))
    let conflicts := norms.filterMap fun m => if n.key.conflicts m.key then some m.id.name else none
    Json.mkObj ([("id",.str n.id.name),("key",judgment n.key),("grounds",toJson paths),
      ("conflicts",toJson conflicts)] ++ levels (fun result => p.normSupport result n)))

/-- Priority and rebuttals explain possible resolutions. Neither is a
    prerequisite for discovery or inferred from contrary conclusions. -/
private def normativeConflicts (p : Program) [p.OriginTable] (c : Case) (d : Decision) : Json :=
  let side := fun (a b : ConflictDiscovery.Path) =>
    let attacks := (a.rule.overrides.filter (·.target == b.rule.id)).map (toJson ·.kind)
    let rebut := a.rule.rank.level >= b.rule.rank.level &&
      a.rule.rebuts.any (·.canonical == b.key.canonical)
    Json.mkObj [("rule",.str a.rule.id),("key",judgment a.key),
      ("supportTruth",truth (p.supportTruth d.closure a.rule a.key)),
      ("attacksOther",toJson (if rebut then Json.str "rebut" :: attacks else attacks))]
  toJson ((ConflictDiscovery.candidates (ConflictDiscovery.paths p.rules)).map fun (a,b) =>
    let both := fun layer => truth (ConflictDiscovery.coSupported p c.timeline layer a b)
    Json.mkObj [("left",side a b),("right",side b a),
      ("sameScope",truth (ConflictDiscovery.sameScope c.timeline a b)),
      ("epistemic",both d.epistemic),("adjudicative",both d.adjudicative),
      ("pleadingClosure",both d.closure)])

@[nospecialize] private def render (laws : List StatutePackage) (p : Program) [p.OriginTable] (c : Case)
    (sensitivity : Option String) (query : Option EffectQuery)
    (slots : Option Ports.SlotAnalysis.Query) : Except String Json := do
  let indexed : List (StatutoryRule × Nat) := p.rules.zip (List.range p.rules.length)
  let layers := p.effectLayers c
  let d := layers.decision
  checkStipulationSupport p c d
  let transitions ← layers.closure.transitions
  let env := p.environment c
  let procedural := layers.closure.layer
  let (authoritative,prior) := p.historyTrace c procedural
  let compiled := authoritative
  let epistemic := layers.epistemic.compiled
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
    let view := query.bind fun q => r.scopedEffect.map fun s => scopedEffectJson p c layers r s q
    let outcome := Json.mkObj (layerValues d i ++
      (if r.normPremises.isEmpty then [] else [("normPremises",toJson (r.normPremises.map normRef))]) ++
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
      ("stipulated",toJson ((c.stipulation k).map truth)), ("paths",toJson paths)])
  let extra ← match sensitivity with
    | some id => analysis p c id d
    | none => pure Json.null
  let gaps := p.uncovered.map fun (key,sources) =>
    Json.mkObj [("key",judgment key),("excludedSourceVersions",toJson sources)]
  let missingPaths := (p.supportGaps c).map fun (id,k) =>
    Json.mkObj [("producer",.str id),("key",judgment k)]
  let result := Json.mkObj [("normativeConflicts",normativeConflicts p c d),
    ("supportGaps",toJson missingPaths),("coverageGaps",toJson gaps),("convergence",.str (classify graph d.closure)),
    ("transitions",toJson (transitions.map (transitionJson c layers transitions))),
    ("obligations",toJson (layers.closure.obligations.map (obligationJson layers))),
    ("inputContradictions",toJson (← inputDiagnostics laws c)), ("procedure",.str (if c.procedure == .civilPleading then "civilPleading" else "openRecord")), ("rules",.mkObj results), ("judgments",toJson judgments), ("sensitivity",extra)]
  let legal := p.legalSlotIds
  let result := if legal.isEmpty then result else result.setObjVal! "legalSlotIds" (toJson legal)
  let groups := Inquiry.groups laws
  let result := if groups.isEmpty then result else result.setObjVal! "inquiryGroups"
    (toJson (groups.map fun g => Json.mkObj [
      ("questions",toJson g.questions),("requested",toJson (g.selected c)),
      ("unanswered",toJson (if g.selected c then
        g.questions.filter (fun k => (c.assessment k).isNone) else []))]))
  let result := if p.editions.any (!·.norms.isEmpty) then
      result.setObjVal! "norms" (normResults p d)
    else result
  let some q := slots | return result
  return result.setObjVal! "slotAnalysis" (← SlotAnalysis.analyze laws p c d q)

def evaluate (laws : List StatutePackage) (c : Case) (slice : List String := [])
    (sensitivity : Option String := none) (query : Option EffectQuery := none)
    (slots : Option Ports.SlotAnalysis.Query := none) : Except String Json := do
  if query.any (fun q => c.timeline.asOf.lt q.legalDate) then throw "legalDate after record cutoff"
  if let some q := slots then SlotAnalysis.checkVisibility c q.slots
  let p ← buildProgram laws c slice
  render laws p c.atRecord sensitivity query slots

end LexKernel.Application
