import LexKernel.Ports.Judgment
import LexKernel.Semantics.Occupancy

namespace LexKernel.Application
open Ports (truth)
open Lean Grounding.Joint Grounding.Joint.Occupancy

private def pathJson (x : Path) : Json :=
  .mkObj [("producer",.str x.producer),("occurred",toJson x.change.effectiveFrom),
    ("effective",truth x.change.effective)]

private def inventoryJson (v : Inventory) : Json :=
  let claims := v.assessed.map fun (x,status) => Json.mkObj [
    ("person",.str x.person),("seat",.str x.seat),("route",toJson x.route),
    ("entry",pathJson x.entry),("removal",toJson (x.removal.map pathJson)),
    ("ends",toJson x.ends),("current",truth x.current),("membership",truth status)]
  .mkObj [("group",.str v.group),("observer",toJson v.observer),
    ("linkedLower",toJson v.linkedLower),("linkedUpper",toJson v.linkedUpper),
    ("claims",toJson claims),("openWorld",toJson v.observer.isNone)]

/-- Produce the case with its own occupancy report, never a second
    interpretation of a separately supplied inventory. -/
def deriveOccupancy (s : Occupancy) (laws : List StatutePackage) (rows : List Instance)
    (record : Case) : Except String (Case × List Json) := do
  let (active,cohorts) ← Occupancy.derive s laws rows record
  return (active,cohorts.map inventoryJson)

end LexKernel.Application
