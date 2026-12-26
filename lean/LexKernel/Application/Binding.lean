import LexKernel.NormativeIR.Profile
import LexKernel.Ports.Grounding
import LexKernel.NormativeIR.Cessation

/-! Scope-sensitive requests use one certified binding throughout. -/
namespace LexKernel.Application
open Lean Grounding Ports

def requestBinding (profiles : List Profile) (j : Json) :
    Except String (Option (Binding profiles)) := do
  let some row ← groundingInput j | return none
  return some (← row.certify profiles)

/-- Keep a legacy shorthand only when it unambiguously names this type
    of target within the registry. A tuple can also name an undated text. -/
private def denotes (laws : List StatutePackage) (id : String) (e : Cessation.Edition) : Bool :=
  if e.norm.isSome then false else
  let statute := e.target.statute
  let source := e.target.source
  let address := (Json.arr #[.str statute,toJson source,toJson (e.fromDate.map Date.iso)]).compress
  if id == address then true else
  if e.fromDate.isSome || id.startsWith "[" || id != source.getD statute then false else
  laws.all fun m =>
    (m.statuteId != id || (source.isNone && m.statuteId == statute)) &&
    (m.rules.all fun r => r.source.id != id || (source == some id && m.statuteId == statute))

def reviewBinding {profiles} (laws : List StatutePackage) (focus : Cessation.Edition)
    (policy : Cessation.Policy) (binding : Option (Binding profiles)) :
    Except String (Binding profiles) := do
  let some row := binding | throw "expected grounded decision"
  unless row.profile == policy.profile do throw "expected registered review profile"
  let acts := (row.bindings.filter (·.kind == .action)).map (·.id)
  unless acts.eraseDups.length == acts.length do throw "aliased review actions"
  let [a] := row.bindings.filter (fun a => a.kind == .scope && a.role == policy.targetRole)
    | throw "review requires one norm"
  unless denotes laws a.id focus do throw "decision and reviewed target disagree"
  return row

end LexKernel.Application
