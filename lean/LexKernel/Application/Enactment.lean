import LexKernel.Ports.Enactment
import LexKernel.Semantics.Enactment
import LexKernel.Ports.Judgment
import LexKernel.Semantics.SharedSupport

/-! Render the replay's own checked programs. No second evaluation against
    the full registry or against a merged record is permitted. -/
namespace LexKernel.Application.EnactmentReport
open Lean LexKernel.Enactment Ports Semantics

private def support {laws plan} (a : Enactment.Assessment laws plan) (id : String)
    (key : Option Judgment := none) : Json :=
  match a.program.rules.find? (·.id == id) with
  | none => .mkObj [("rule",.str id),("available",.bool false)]
  | some r =>
    let k := key.getD r.primary
    let value := fun d => truth (a.program.supportTruth d r k)
    .mkObj [("rule",.str id),("available",.bool true),("judgment",judgment k),
      ("source",.str r.source.id),("sha256",.str r.source.sha256),
      ("epistemic",value a.decision.epistemic),("adjudicative",value a.decision.adjudicative),
      ("closure",value a.decision.closure),
      ("sharedSupport",truth (a.program.sharedSupport a.decision r k))]

private def edition (t : StatutePackage) : Json :=
  .mkObj [("statute",.str t.statuteId),("sources",toJson ((t.rules.map fun r =>
    Json.mkObj [("id",.str r.source.id),("sha256",.str r.source.sha256),
      ("from",.str r.source.startDate.iso),("until",toJson (r.source.endDate.map Date.iso))]).eraseDups))]

private def step {p records} (s : Step p records) : Except String Json := do
  let m := s.measure
  let op := match m.change with
    | .enact _ => "enact"
    | .replace .. => "replace"
    | .repeal _ => "repeal"
  let basis := s.basis.map fun (prior,t) =>
    Json.mkObj [("instrument",.str prior.id.id),("edition",edition t)]
  return .mkObj [("instrument",.str m.id.id),("key",judgment (← m.key)),
    ("date",.str m.date.iso),("change",.str op),("proposal",toJson (m.change.text.map edition)),
    ("basis",toJson basis),("predecessor",toJson (m.change.prior.map (·.id))),
    ("predecessorEffective",toJson (m.change.prior.map fun _ => truth s.prior)),
    ("power",position m.power),
    ("grantAtCutoff",support s.record m.producer (some (.position m.power))),
    ("exerciseDate",toJson ((s.record.input.timeline.event m.event).map Date.iso)),
    ("exercise",support s.record m.exercise),("commencement",support s.record m.commencement),
    ("previousDay",support s.previous m.commencement),("effective",truth s.effective)]

def execute (request : EnactmentInput.Request) : Except String Json := do
  let profile := request.profile
  let result ← Enactment.run profile.plan request.records request.dispute
  let unresolved := result.steps.any (·.effective == .tUnknown)
  let downstream := result.downstream.map fun a =>
    Json.mkObj [("procedure",.str (if a.input.procedure == .civilPleading then "civilPleading" else "openRecord")),
      ("rules",.mkObj (profile.dispute.map fun r => (r.id,support a r.id)))]
  let missing ← if unresolved then pure [] else unavailable result.steps
  let status := if unresolved then "unresolved" else
    if downstream.isSome then "assessed" else "unavailable"
  return .mkObj [("plan",.str profile.name),("asOf",.str request.dispute.timeline.asOf.iso),
    ("roots",toJson (profile.plan.authorities.map (·.statuteId))),
    ("standing",toJson (profile.plan.standing.map (·.statuteId))),
    ("steps",toJson (← result.steps.mapM step)),("status",.str status),
    ("unavailableProducers",toJson missing),
    ("downstream",toJson downstream)]

end LexKernel.Application.EnactmentReport
