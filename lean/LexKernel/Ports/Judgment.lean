import LexKernel.NormativeIR.Rule

/-! One presentation for declared judgments and accepted conclusions. -/
namespace LexKernel.Ports
open Lean

def truth : Truth3 → Json
  | .tTrue => .str "true"
  | .tFalse => .str "false"
  | .tUnknown => .str "unknown"

def node (op : String) (args : List Json) : Json :=
  Json.mkObj [("op", .str op), ("args",toJson args)]

/-- Stable transport tags. The cure condition is one JSON string. -/
def validityTag : LegalValidity → String
  | .valid => "valid"
  | .void => "void"
  | .pendingVoid cure => "pendingVoid " ++ (Json.str cure).compress

private def actionScope (s : ActionScope) : Json :=
  .mkObj [("office",.str s.office),("context",.str s.context),
    ("parameter",toJson s.parameter),("instance",toJson s.instanceKey)]

def position (p : Position) : Json :=
  let (k,a,b,t) := positionParts p
  .mkObj $ [("kind",.str k), ("actor",.str a), ("counterparty",.str b),
          ("action",.str t.id), ("polarity",.str (if t.refrain then "refrain" else "do")),
          ("qualifiers",toJson t.qualifiers)] ++
    (if t.scopes.isEmpty then [] else [("scopes",toJson (t.scopes.map actionScope))])

def judgment : Judgment → Json
  | .position p => node "position" [position p]
  | .institution k args => node "institution" [.str k,toJson args]
  | .finding a q yes => node "finding" [.str a,.str q.parts.1,.str q.parts.2,toJson yes]
  | .validity a k => node "validity" [.str a,.str (validityTag k)]

/-- The list is authoritative. The two scalar fields retain the legacy
    projections of the first position and the first validity, respectively. -/
def conclusionFields (xs : List Judgment) : List (String × Json) :=
  [("effect",toJson ((Judgment.firstPosition xs).map position)),
   ("conclusions",toJson (xs.map judgment)),
   ("validity",toJson ((Judgment.firstValidity xs).map fun v =>
     "LexKernel.LegalValidity." ++ validityTag v))]

end LexKernel.Ports
