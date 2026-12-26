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

private def activeFacts := (registry.flatMap (·.rules)).flatMap StatutoryRule.leaves

-- An identity link names an existing profile and an actual affirmative
-- condition. A failure to prove it may not supply positive support.
private def linked (link : PartyConstraint) : Bool :=
  link.valid && profiles.any (fun p => p.name == link.profile.name &&
    p.signatures.map Signature.template == link.profile.signatures.map Signature.template) &&
  link.assertions.all fun key =>
    (activeFacts.any fun | .fact k .. => k == key | _ => false) &&
    (activeFacts.all fun
      | .fact k _ _ bearer role fallback => k != key || role == some .constitutive ||
          (role.isNone && bearer.isNone && fallback == .leaveOpen)
      | _ => true)

#guard partyConstraints.all linked

private def sender : Signature :=
  ⟨"notice",[⟨"sender",.party⟩,⟨"principal",.party⟩],by decide⟩
private def noticeProfile : Profile := ⟨"notice",[sender]⟩
private def sameSender : PartyConstraint := ⟨noticeProfile,["inPerson"],"sender","principal",.same⟩
private def notice (signature : Signature) (links : List PartyConstraint) : Except String Unit := do
  let c : Case := {
    timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩
    fact := fun _ => some (.flag true), slot := fun _ => none }
  let p : Profile := ⟨"other",[signature]⟩
  let args := row p
  let laws : List StatutePackage := [{
    lawPath := "example",title := "example",statuteId := "example",rules := []
    stipulable := [signature.template]}]
  let resolved ← (ProfileInput.mk p.name "q" args).certify [p]
  let _ ← specialize (some resolved) laws c links
  return ()

#guard (notice sender []).isOk
#guard (notice sender [sameSender]).toOption.isNone
#guard (notice {sender with name := "unrelated"} [sameSender]).isOk
#guard !{sameSender with right := "missing"}.valid
#guard !{sameSender with assertions := []}.valid
#guard !{sameSender with assertions := ["a","a"]}.valid

private def opposed := {sameSender with assertions := ["party","nonparty"], required := .distinct}
#guard !opposed.coherent (fun _ => true) "P" "P"
#guard opposed.coherent (fun _ => true) "P" "Q"
#guard opposed.coherent (· == "party") "P" "P"
#guard opposed.coherent (· == "nonparty") "P" "P"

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
