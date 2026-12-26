import LexKernel.Semantics.DefeatReport
import LexKernel.Application.SlotAnalysis
import LexKernel.Ports.Export
import LexKernel.Application.CycleDiagnostics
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

private def layerValues (d : Decision) (i : Nat) : List (String × Json) :=
  [("epistemic",truth (d.epistemic.ruleTruth i)),
   ("adjudicative",truth (d.adjudicative.ruleTruth i)),
   ("pleadingClosure",truth (d.closure.ruleTruth i))]

def analysis {laws raw slice} (base : Assessment laws raw slice)
    (id : String) : Except String Json := do
  let p := base.program
  let c := base.input
  let d := base.decision
  let ids := p.rules.map (·.id)
  unless ids.contains id do throw "unknown sensitivity target"
  let result ← p.analyze c (ids.indexOf id)
  let impact := match result with
    | .leaf .tTrue => "DETERMINED_ACTIVE"
    | .leaf .tFalse => "DETERMINED_INACTIVE"
    | .leaf .tUnknown => "UNRESOLVED"
    | .branch .. => "CONTINGENT_ON_SLOTS"
  let keys := p.analysisSlots c
  let assessments := keys.filter p.legalSlotIds.contains
  let policy : List (String × Json) := if assessments.isEmpty then
      [("assumedStandard",.str "beyondReasonableDoubt")]
    else [("legalSlotIds",toJson assessments)] ++
      (if keys.all assessments.contains then [] else [("assumedProofStandard",.str "beyondReasonableDoubt")])
  return .mkObj (policy ++ [("status",.str impact),("critical",toJson result.critical),
    ("rule",.str id), ("current",truth (d.closure.ruleTruth (ids.indexOf id))),
    ("scope",.str "independentOpenSlots"), ("slots",toJson keys),
    ("observation",.str "rule.pleadingClosure"), ("caseChecksRepeated",.bool false)])

private def bodyStatus (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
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
    let rebut := a.rule.rebuts.any fun k => a.rule.addressesRebuttal k b.rule b.key
    Json.mkObj [("rule",.str a.rule.id),("key",judgment a.key),
      ("supportTruth",truth (p.supportTruth d.closure a.rule a.key)),
      ("attacksOther",toJson (if rebut then Json.str "rebut" :: attacks else attacks))]
  toJson ((ConflictDiscovery.candidates (ConflictDiscovery.paths p.rules)).map fun (a,b) =>
    let both := fun layer => truth (ConflictDiscovery.coSupported p c.timeline layer a b)
    Json.mkObj [("left",side a b),("right",side b a),
      ("sameScope",truth (ConflictDiscovery.sameScope c.timeline a b)),
      ("epistemic",both d.epistemic),("adjudicative",both d.adjudicative),
      ("pleadingClosure",both d.closure)])

inductive ReportAudience where
  | adapter
  | publicResult

@[nospecialize] private def render {laws raw slice} (base : Assessment laws raw slice)
    [base.program.OriginTable]
    (sensitivity : Option String) (query : Option EffectQuery)
    (slots : Option Ports.SlotAnalysis.Query) (audience : ReportAudience) : Except String Json := do
  let p := base.program
  let c := base.input
  let indexed : List (StatutoryRule × Nat) := p.rules.zip (List.range p.rules.length)
  let execution := base.execution
  let layers := execution.layers
  let d := base.decision
  let transitions ← base.transitionRows
  let env := p.environment c
  let procedural := layers.closure.layer
  let trace := dependencyTrace execution
  let compiled := trace.compiled
  let epistemic := layers.epistemic.compiled
  let attacks := compiled.defeatIndex d.closure
  let mut results := []
  for (r,i) in indexed do
    let primary := p.primarySupport d.closure r
    let attributed := primary == .tTrue
    let accepted := p.established d.closure r
    let values := if attributed then r.outputs.map (fun (k,v) => (k,resultAmount (v.eval c p.tables))) else []
    let some ⟨defeated,unresolved,normValid⟩ := attacks.lookup i | throw "invalid defeat target"
    let some er := epistemic.rules[i]? | throw "invalid epistemic index"
    let some pr := compiled.rules[i]? | throw "invalid procedural index"
    let ratios := do
      let spec ← r.roster
      guard (!spec.weights.isEmpty && attributed)
      let roster ← c.rosters.lookup spec.id
      return spec.shares roster
    let uncertainShare := ratios.any (fun xs => xs.any (fun x =>
      x.lower.numerator * x.upper.denominator != x.upper.numerator * x.lower.denominator))
    let unboundedRoster := r.roster.any fun spec =>
      !spec.weights.isEmpty && attributed &&
        ((c.rosters.lookup spec.id).map (·.openWorld)).getD true
    let incomplete := unboundedRoster || uncertainShare || values.any (fun (_,v) => optional v "status" != .str "known")
    -- A surviving additional conclusion stays visible even if the complete
    -- set of declared effects cannot be attributed to this producer.
    let effectStatus := k3And (primary :: (if incomplete then .tUnknown else .tTrue) ::
      r.additional.map (p.supportTruth d.closure r))
    let view := query.bind (base.scopedEffectAt i)
    let outcome := Json.mkObj (layerValues d i ++ trace.fields [i] ++
      (if r.normPremises.isEmpty then [] else [("normPremises",toJson (r.normPremises.map normRef))]) ++
      (view.toList.map fun v => ("scopedEffect",v)) ++
      (ratios.toList.map fun xs => ("shares",toJson xs)) ++ [
      ("normValid",truth normValid),
      ("conditionsSatisfied",truth (bodyStatus epistemic env .epistemic er d.epistemic)),
      ("procedurallyEstablished",truth (bodyStatus compiled env procedural pr d.closure)),
      ("primarySupport",truth primary), ("effectFullyDetermined",truth effectStatus),
      ("possibleDefeaters",toJson unresolved),
      ("source",.str r.source.id), ("derivedFrom",toJson r.derivedFrom),
      ("defeatedBy",toJson defeated),
      ("anchor",.str (c.anchor r.anchor).iso),
      ("anchorDefaulted",toJson (r.anchor != "asOf" && (c.timeline.event r.anchor).isNone)), ("computedValues",.mkObj values)] ++
      attributionFields (if attributed then r.attribution else .ordinary) ++
      conclusionFields accepted)
    results := (r.id,outcome) :: results
  -- A fixture can select an adapted path alone. Its sources still belong
  -- to the declaration set, even when they do not participate in inference.
  let declarations := laws.flatMap (·.rules)
  let judgments := (p.keys.zip (List.range p.keys.length)).map fun (k,j) =>
    let paths : List Json := indexed.filterMap fun (pair : StatutoryRule × Nat) =>
      let (r,i) := pair
      if r.claims.contains k then
        some (justificationPath p trace k r i declarations)
      else none
    let node := p.rules.length + j
    Json.mkObj (layerValues d node ++ trace.fields [node] ++ [("key",judgment k),
      ("stipulated",toJson ((c.stipulation k).map truth)), ("paths",toJson paths)])
  let extra ← match sensitivity with
    | some id => analysis base id
    | none => pure Json.null
  let gaps := p.uncovered.map fun (key,sources) =>
    Json.mkObj [("key",judgment key),("excludedSourceVersions",toJson sources)]
  let missingPaths := (p.supportGaps c).map fun (id,k) =>
    Json.mkObj [("producer",.str id),("key",judgment k)]
  let cycles := resolutionFields "convergence" compiled env procedural d.closure base.closureComputed trace.graph
  let result := Json.mkObj (inputDiagnosticFields base.diagnostics ++ cycles ++ [
    ("normativeConflicts",normativeConflicts p c d),
    ("supportGaps",toJson missingPaths),("coverageGaps",toJson gaps),
    ("transitions",toJson transitions),
    ("obligations",toJson (obligationRows layers)),
    ("procedure",.str (if c.procedure == .civilPleading then "civilPleading" else "openRecord")),
    ("rules",.mkObj results), ("judgments",toJson judgments), ("sensitivity",extra)])
  let result := match audience with
    | .adapter => result.setObjVal! "proofSlotIds" (toJson (trace.proofSlotIds none))
    | .publicResult => result
  let legal := p.legalSlotIds
  let result := if legal.isEmpty then result else result.setObjVal! "legalSlotIds" (toJson legal)
  let groups := p.inquiries
  let result := if groups.isEmpty then result else result.setObjVal! "inquiryGroups"
    (toJson (groups.map fun g => Json.mkObj [
      ("questions",toJson g.questions),("requested",toJson (g.selected c)),
      ("unanswered",toJson (if g.selected c then
        g.questions.filter (fun k => (c.assessment k).isNone) else []))]))
  let result := if p.editions.any (!·.norms.isEmpty) then
      result.setObjVal! "norms" (normResults p d)
    else result
  let some q := slots | return result
  return result.setObjVal! "slotAnalysis" (← SlotAnalysis.analyze base q)

def evaluateSelected {laws raw slice} (selection : Selection laws raw slice)
    (sensitivity : Option String := none) (query : Option EffectQuery := none)
    (slots : Option Ports.SlotAnalysis.Query := none)
    (audience : ReportAudience := .adapter) : Except String Json := do
  if query.any (fun q => raw.timeline.asOf.lt q.legalDate) then throw "legalDate after record cutoff"
  render (← assessSelection selection) sensitivity query slots audience

def evaluate (laws : List StatutePackage) (c : Case) (slice : List String := [])
    (sensitivity : Option String := none) (query : Option EffectQuery := none)
    (slots : Option Ports.SlotAnalysis.Query := none)
    (audience : ReportAudience := .adapter) : Except String Json := do
  evaluateSelected (← selectProgram laws c slice) sensitivity query slots audience

/-- Sharing a catalog preserves both the full report and every failure. -/
theorem evaluate_with_catalog {laws} (catalog : Catalog laws) (c : Case) (slice : List String)
    (sensitivity : Option String) (query : Option EffectQuery) (slots : Option Ports.SlotAnalysis.Query) (audience : ReportAudience := .adapter) :
    (do evaluateSelected (← catalog.select c slice) sensitivity query slots audience) =
      evaluate laws c slice sensitivity query slots audience := by
  rw [catalog.one_off]
  rfl

end LexKernel.Application
