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

end LexKernel.Grounding
