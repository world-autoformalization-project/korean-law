import LexKernel.Semantics.Joint
import LexKernel.Application.PathQuery
import LexKernel.Application.Evaluate
import LexKernel.Application.ReviewBatch
import LexKernel.Application.Occupancy
import LexKernel.Application.Allocation
import LexKernel.Application.RosterAnalysis
import LexKernel.Ports.Joint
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

private def groundedCase (cfg : Configuration) (registry : List StatutePackage)
    (j : Json) (c : Case) : Except String ReviewBatch.Prepared := do
  let (pairs,binding) ← groundingInput cfg.profiles j
  let (laws,c) ← Grounding.specialize pairs registry c binding cfg.partyConstraints
  return (laws,c,binding)

private def batch (cfg : Configuration) (j : Json) : Except String Json := do
  let prepare := fun record => do
    cfg.groundedCase cfg.registry record (← checkedCase cfg.registry false record)
  let request ← Ports.ReviewBatch.parse j
  let rows ← ReviewBatch.prepare cfg.registry cfg.reviewPolicy prepare request
  let dispute := request.dispute
  let asOf := request.asOf
  let raw ← checkedCase cfg.registry false dispute
  let (revised,records) ← ReviewBatch.execute cfg.registry cfg.reviewPolicy asOf rows
  let (laws,c,_) ← cfg.groundedCase revised dispute raw
  let result ← evaluate laws c [] none (← parseEffectQuery dispute)
  return .mkObj [("asOf",.str asOf.iso),("normReviews",toJson records),
    ("dispute",← withRecordVisibility dispute c result)]

private def joint (cfg : Configuration) (j : Json) : Except String Json := do
  let request ← Ports.Joint.parse j
  let (laws,bindings) ← Grounding.Joint.instantiate cfg.registry cfg.profiles
    cfg.jointFamilies cfg.jointContexts (request.entries.map Prod.fst)
  let (c,rows,slots) ← Ports.Joint.decode request cfg.jointFamilies laws bindings
  Grounding.Joint.checkTerms cfg.jointFamilies bindings c
  let (active,cohorts) ← Grounding.Joint.Occupancy.derive cfg.courtInventory laws bindings c
  let assessment ← evaluate laws active
  let result := assessment.setObjVal! "courtOccupancy" (toJson (cohorts.map (occupancy cfg.courtInventory)))
  return (result.setObjVal! "instances" rows).setObjVal! "jointSlots" slots

private def single (cfg : Configuration) (j : Json) (input : SingleInput) : Except String Json := do
  let (pairs,binding) ← groundingInput cfg.profiles j
  let (c,paths) ← withPathQuery j input.record cfg.pathBindings binding
  let (laws,c) ← Grounding.specialize pairs cfg.registry c binding cfg.partyConstraints
  let (laws,review) ← if (j.getObjVal? "normReview").isOk then do
      let focus ← reviewTarget j cfg.reviewPolicy binding
      let (revised,record) ← normReview laws c cfg.reviewPolicy.paths focus.target focus.fromDate
      pure (revised,some record)
    else pure (laws,none)
  let slots ← Ports.SlotAnalysis.parse j c
  let result ← evaluate laws c input.slice input.sensitivity input.view slots
  let result := (review.map (result.setObjVal! "normReview")).getD result
  let result ← withRecordVisibility j c result
  let result := paths.map (result.setObjVal! "pathQuery") |>.getD result
  let some (roster,rule) := input.roster | return result
  let report ← RosterAnalysis.analyze laws c input.slice roster rule
  return result.setObjVal! "rosterAnalysis" report

def request (cfg : Configuration) (fixture : Bool) (j : Json) : Except String Json := do
  match ← parseEvaluation cfg.registry fixture j with
  | .single input => cfg.single j input
  | .relations rows openWorld =>
    withRelationVisibility j rows (← distribution cfg.registry rows openWorld)
  | .joint => cfg.joint j
  | .reviews => cfg.batch j

end Configuration
end LexKernel.Application
