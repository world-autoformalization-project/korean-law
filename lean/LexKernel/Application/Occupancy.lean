import LexKernel.Ports.Judgment
import LexKernel.Semantics.Occupancy

namespace LexKernel.Application
open Ports (truth)
open Lean Grounding.Joint Grounding.Joint.Occupancy

private def pathJson (x : Path) : Json :=
  .mkObj [("producer",.str x.producer),("occurred",toJson x.change.effectiveFrom),
    ("effective",truth x.change.effective)]

def occupancy (s : Occupancy) (v : Inventory) : Json :=
  let claims := v.claims.map fun x => Json.mkObj [
    ("person",.str x.person),("seat",.str x.seat),("route",toJson x.route),
    ("entry",pathJson x.entry),("removal",toJson (x.removal.map pathJson)),
    ("ends",toJson x.ends),("current",truth x.current),("membership",truth (membership s v.claims x))]
  .mkObj [("group",.str v.group),("observer",toJson v.observer),
    ("linkedLower",toJson v.linkedLower),("linkedUpper",toJson v.linkedUpper),
    ("claims",toJson claims),("openWorld",toJson v.observer.isNone)]

end LexKernel.Application
