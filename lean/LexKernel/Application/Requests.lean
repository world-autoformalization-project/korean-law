import LexKernel.Ports.NormReview
import LexKernel.Application.Binding
import LexKernel.Application.PathQuery
import LexKernel.Application.Evaluate
import LexKernel.Application.ReviewBatch
import LexKernel.Application.Occupancy
import LexKernel.Application.Allocation
import LexKernel.Application.RosterAnalysis
import LexKernel.Application.JointInput
import LexKernel.Ports.Evaluation
import LexKernel.Ports.RelationVisibility
import LexKernel.Semantics.Specialize

/-! Pure dispatch over a supplied registry and its policies. Only the
    composition root knows which statutes or profiles are installed. -/
namespace LexKernel.Application
open Lean Ports

structure Configuration where
  registry : List StatutePackage
  profiles : List Grounding.Profile
  partyConstraints : List Grounding.PartyConstraint
  pathBindings : List Reachability.PathBinding
  reviewPolicy : Cessation.Policy
  jointFamilies : List Grounding.Joint.Family
  jointContexts : Grounding.Joint.Join
  courtInventory : Grounding.Joint.Occupancy

namespace Configuration

private def joint (cfg : Configuration) (j : Json) : Except String Json := do
  let request ← Ports.Joint.parse j
  let checked ← Grounding.Joint.expand cfg.registry cfg.profiles
    cfg.jointFamilies cfg.jointContexts request.rows
  let catalog ← prepareCatalog checked.laws
  let (c,rows,slots) ← JointInput.decode request checked catalog
  let bindings := checked.rows
  let laws := checked.laws
  Grounding.Joint.checkTerms cfg.jointFamilies bindings c
  let (active,cohorts) ← Grounding.Joint.Occupancy.derive cfg.courtInventory laws bindings c
  let assessment ← evaluateSelected (← catalog.select active)
  let result := assessment.setObjVal! "courtOccupancy" (toJson (cohorts.map (occupancy cfg.courtInventory)))
  return (result.setObjVal! "instances" rows).setObjVal! "jointSlots" slots

private def answer {laws} (catalog : Catalog laws) (input : SingleInput) (c : Case) (j : Json) :
    Except String Json := do
  let slots ← Ports.SlotAnalysis.parse j
  let selected ← catalog.select c input.slice
  let result ← evaluateSelected selected input.sensitivity input.view slots
  let some (roster,rule) := input.roster | return result
  let report ← RosterAnalysis.analyze catalog selected roster rule
  return result.setObjVal! "rosterAnalysis" report

private def single (cfg : Configuration) (catalog : Catalog cfg.registry) (fixture : Bool) (j : Json) (input : SingleInput) :
    Except String Json := do
  let binding ← requestBinding cfg.profiles j
  let (c,paths) ← withPathQuery (← parsePath j) input.record cfg.pathBindings binding
  let review := (j.getObjVal? "normReview").isOk
  let (result,record) ← if binding.isNone && !review && (!fixture || c.stipulations.isEmpty) then do
      pure (← answer catalog input c j, c)
    else do
      -- Specialization and a change of applicable law each create a
      -- different corpus. Neither may reuse the ordinary catalog.
      let (laws,c) ← Grounding.specialize binding cfg.registry c cfg.partyConstraints
      let laws := if fixture then fixtureLaws laws c else laws
      if !review then pure (← answer (← prepareCatalog laws) input c j, c)
      else
        let focus ← requestedEdition j
        discard (reviewBinding laws focus cfg.reviewPolicy binding)
        let (revised,reviewRecord) ← normReview laws c.atRecord cfg.reviewPolicy.paths focus.target focus.fromDate
        let result ← answer (← prepareCatalog revised) input c j
        pure (result.setObjVal! "normReview" reviewRecord, c)
  let result ← withRecordVisibility j record result
  return paths.map (result.setObjVal! "pathQuery") |>.getD result

/-- Compile the registry once per stream. The closure retains no case,
    selection, assigned identity, review finding or decision. -/
def prepare (cfg : Configuration) (fixture : Bool) : Except String (Json → Except String Json) := do
  let catalog ← prepareCatalog cfg.registry
  let schema := catalog.recordSchema
  return fun j => do
    match ← parseEvaluation schema fixture j with
    | .single input => cfg.single catalog fixture j input
    | .relations rows openWorld =>
      withRelationVisibility j rows (← distributionWith catalog rows openWorld)
    | .joint => cfg.joint j
    | .reviews => ReviewBatch.execute catalog cfg.profiles cfg.partyConstraints cfg.reviewPolicy j

def request (cfg : Configuration) (fixture : Bool) (j : Json) : Except String Json := do
  (← cfg.prepare fixture) j

end Configuration
end LexKernel.Application
