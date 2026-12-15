import LexKernel.Ports.Grounding
import LexKernel.NormativeIR.Cessation

namespace LexKernel.Ports
open Lean Grounding

def reviewTarget (request : Json) (policy : Cessation.Policy) (bindings : Option (String × List Argument)) :
    Except String Cessation.Edition := do
  for (k,_) in ← fields request do
    unless ["normReview","grounding","timeline","rosters","effectQuery","units","facts",
        "procedure","slotInputs","stipulatedJudgments","inquiries"].contains k do
      throw ("unsupported normReview field: " ++ k)
  let j ← request.getObjVal? "normReview"
  for (k,_) in ← fields j do
    unless ["statuteId","sourceId","editionFrom"].contains k do throw "unexpected normReview field"
  let some (_,args) := bindings | throw "expected grounded decision"
  unless (← string (← request.getObjVal? "grounding") "profile") == policy.profile do
    throw "expected registered review profile"
  let statute ← string j "statuteId"
  let source ← match j.getObjVal? "sourceId" with
    | .ok v => some <$> v.getStr?
    | .error _ => pure none
  let fromDate ← match j.getObjVal? "editionFrom" with
    | .ok v => some <$> parseDate (← v.getStr?)
    | .error _ => pure none
  let acts := (args.filter (·.kind == .action)).map (·.id)
  unless acts.eraseDups.length == acts.length do throw "aliased review actions"
  let [a] := args.filter (fun a => a.kind == .scope && a.role == policy.targetRole)
    | throw "review requires one norm"
  let identity := match fromDate with
    | none => source.getD statute
    | some d => (Json.arr #[.str statute,toJson source,.str d.iso]).compress
  unless a.id == identity do throw "decision and reviewed target disagree"
  return ⟨⟨statute,source⟩,fromDate,none⟩

end LexKernel.Ports
