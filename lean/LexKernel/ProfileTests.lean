import LexKernel.Laws.Registry
import LexKernel.Laws.Profiles
import LexKernel.Semantics.Specialize

namespace LexKernel.Grounding
open Laws

private def templateKey : Judgment → Bool
  | .institution n _ => n != "typed/v1"
  | _ => false

private def declarations := (profiles.flatMap Profile.signatures).map Signature.template
private def actual := (registry.flatMap fun m => m.stipulable ++ m.rules.flatMap fun r =>
  r.conclusions ++ r.rebuts ++ r.leaves.filterMap fun
    | .judgment k | .supportedBy _ k => some k
    | _ => none).filter templateKey

#guard (profiles.map Profile.name).eraseDups.length == profiles.length
#guard declarations.eraseDups.length == declarations.length
#guard actual.all declarations.contains && declarations.all actual.contains

private def row (p : Profile) :=
  (p.signatures.flatMap Signature.fields).eraseDups.map fun f => Argument.mk f.role f.kind f.role

#guard profiles.all fun p => (p.bind "case" (row p)).isOk

private def result := Judgment.institution "performed" ["task"]
private def duty : ObligationSpec := {
  duty := .duty "debtor" "creditor" {id := "perform"}
  objectId := "task", jurisdiction := "J", performances := [⟨"r", result⟩] }
private def bound := [(result, Judgment.institution "performed" ["T"])]
private def action : Argument := ⟨"task",.action,"T"⟩

#guard dutyObject bound [action] duty == "T"
#guard dutyObject [] [action] duty == "task"
#guard dutyObject bound [{action with kind := .party}] duty == "task"
#guard dutyObject bound [action] {duty with objectId := "fixed"} == "fixed"
#guard dutyObject bound [action] {duty with performances :=
    ⟨"other",.institution "other" ["task"]⟩ :: duty.performances} == "task"

private def suppliesObject (s : ObligationSpec) (p : Profile) : Bool :=
  let args := (row p).map fun a => {a with id := "bound/" ++ a.role}
  match p.bind "case" args with
  | .error _ => false
  | .ok keys => dutyObject keys args s == "bound/" ++ s.objectId

-- Every currently registered duty has one profile that supplies its matter.
#guard (registry.flatMap (·.rules)).all fun r => r.obligation.all fun s =>
  (profiles.filter (suppliesObject s)).length == 1

end LexKernel.Grounding
