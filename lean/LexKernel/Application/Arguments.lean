import LexKernel.Semantics.Justification
import LexKernel.Application.CycleDiagnostics
import LexKernel.Ports.Judgment
import LexKernel.Ports.Arguments

/-! A contextual argument network is self-contained. Its interpretation and
    source metadata are caller-supplied and have no authority in registry evaluation. -/
namespace LexKernel.Application
open Lean Semantics Semantics.Justification Ports.Arguments
open Ports (truth)

private def contextJson (ctx : Context) : Json :=
  .mkObj [("issue",.str ctx.issue), ("stage",.str ctx.stage)]

private def network (q : Request) : Except String Dispute := do
  let args := q.arguments.map fun a =>
    { id := a.id, inference := a.inference, conclusion := Judgment.institution a.conclusion [],
      sourceReferences := a.sourceReferences : Argument }
  let edges ← q.attacks.mapM fun ⟨attacker,target,undercut⟩ => do
    let some a := args.find? (·.id == target) | throw ("unbound attack target: " ++ target)
    return Attack.mk attacker (if undercut then .undercut a.inference else .inference a.inference)
  return { arguments := args, attacks := edges, preferences := q.preferences }

/-- Argument status follows the individual inference, conclusion status follows
    all surviving inferences. A blocked attack is distinct from a failed attacker. -/
def compareArguments (q : Request) : Except String Json := do
  let dispute ← network q
  let layer := EvalLayer.adjudicative
  let result ← dispute.resolveAll q.context layer
  let ids := q.arguments.map (·.id)
  let status := fun id => truth (result.result.ruleTruth (ids.indexOf id))
  let args := q.arguments.map fun a =>
    (toJson a).setObjVal! "status" (status a.id)
  let conclusions ← (q.arguments.map (·.conclusion)).eraseDups.mapM fun key => do
    return (key, truth (← result.lookup (.institution key [])))
  let traces := (q.attacks.zip dispute.attacks).map fun (⟨a,b,u⟩,edge) =>
    Json.mkObj ((if u then [("kind",Json.str "undercut")] else []) ++ [("attacker",Json.str a), ("target",Json.str b), ("attackerStatus",status a),
      ("blockedByPreference",toJson (edge.blocked q.context q.preferences b))])
  let prefs := q.preferences.map fun p =>
    Json.mkObj [("context",contextJson p.context), ("stronger",.str p.stronger),
      ("weaker",.str p.weaker), ("ground",.str p.ground),
      ("active",toJson (p.context == q.context && prefer q.context q.preferences p.stronger p.weaker))]
  return .mkObj ([("context",contextJson q.context), ("question",.str q.question),
    ("facts",toJson q.facts), ("sources",toJson q.sources),
    ("arguments",toJson args), ("conclusions",.mkObj conclusions),
    ("attacks",toJson traces), ("preferences",toJson prefs)] ++
    resolutionFields "status" result.program argumentEnvironment layer result.result result.computed)

end LexKernel.Application
