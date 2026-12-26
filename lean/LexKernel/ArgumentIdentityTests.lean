import LexKernel.Semantics.StatutoryArguments

namespace LexKernel.ArgumentIdentityTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def ctx : Context := ⟨"issue","review"⟩
private def key := EvidenceRef.fact "record"
private def sample (value : Bool) : Case where
  timeline := ⟨⟨2026,4,1⟩,fun _ => none⟩
  fact k := if k == "record" then some (.flag value) else none
  slot _ := none

private def source : Argument := {id := "source", inference := "basis", conclusion := .institution "recorded" []}
private def holder : Argument := {
  id := "holder", inference := "filed", conclusion := .validity "act" .valid, premises := [source.conclusion]}
private def rival : Argument := {
  id := "rival", inference := "objection", conclusion := .validity "act" .void
  sourceReferences := ["notice"], evidenceReferences := [key]}
private def dispute (target : Target) : Dispute := {
  arguments := [source,holder,rival], attacks := [⟨rival.id,target⟩]
  burdens := [⟨ctx,key,"A",some .highProbability⟩]}

private def compare (target : Target) (value : Bool) : Except String (Truth3 × Truth3) := do
  let d := dispute target
  let e : EpistemicStatus String := if value then EpistemicStatus.proved .highProbability else .disproved .highProbability
  let standalone ← {d with evidence := [(key,e)]}.resolve ctx holder.conclusion
  let joined ← resolveCase [] (sample value) ctx d
  return (standalone,← joined.lookup .adjudicative holder.conclusion)

#guard [Target.premise source.conclusion,.conclusion holder.conclusion,
    .inference holder.inference,.undercut holder.inference].all fun t =>
  (compare t true).toOption == some (.tFalse,.tFalse) &&
  (compare t false).toOption == some (.tTrue,.tTrue)

private def basis : StatutoryRule where
  id := "authority"
  title := "fixture"
  source := ⟨"test","1",⟨2025,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .cmp (u := .scalar) .eq (.const 0) (.const 0)
  primary := source.conclusion

private def rule := {basis with id := "law", primary := holder.conclusion}
private def package (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "fixture",statuteId := "fixture",title := "fixture",rules}]

private def challenge (k : Judgment) (value : Bool) (t : Target) : Except String Truth3 := do
  let d := {dispute t with arguments := [{rival with conclusion := k}]}
  let w : Warrant := ⟨rival.id,basis.id,basis.primary,.challenge rule.id .literal .advantageous⟩
  let r ← resolveCase (package [basis,rule]) (sample value) ctx d [w]
  r.status .epistemic rule.id

private def path (value : Bool) : Except String Truth3 := do
  let d := {dispute (.path basis.id basis.primary) with arguments := [holder,rival]}
  let w : Warrant := ⟨holder.id,basis.id,basis.primary,.read⟩
  let r ← resolveCase (package [basis]) (sample value) ctx d [w]
  r.status .epistemic holder.id

#guard (path true).toOption == some .tFalse
#guard (path false).toOption == some .tTrue
#guard [Target.inference rule.id,.undercut rule.id].all fun t =>
  (challenge rival.conclusion true t).toOption == some .tFalse &&
  (challenge rival.conclusion false t).toOption == some .tTrue

private def rejected (d : Dispute) (context := ctx) :=
  (d.compile context).toOption.isNone && (resolveCase [] (sample true) context d).toOption.isNone

private def valid := dispute (.inference holder.inference)
private def missingAttacker := {valid with attacks := [⟨"absent",.inference holder.inference⟩]}
private def diagnosticsPreserved :=
  match missingAttacker.compile ctx, resolveCase [] (sample true) ctx missingAttacker with
  | .error "unbound attack", .error "unknown argument attacker" => true
  | _, _ => false
#guard diagnosticsPreserved

private def malformed : List Judgment :=
  [.institution "" [],.institution "test" ["\u200B"],.validity "" .valid,
   .validity "act" (.pendingVoid " "),.position (.claim "A" "" {id := "pay"}),
   .finding "act" (.opposability "") true]

-- Even a supported warrant must not let a malformed claim defeat a rule.
#guard malformed.all fun k =>
  rejected {valid with arguments := [source,holder,{rival with conclusion := k}]} &&
  (challenge k true (.inference rule.id)).toOption.isNone &&
  (challenge k true (.undercut rule.id)).toOption.isNone

#guard [Target.premise (.institution "" []),.conclusion (.validity "" .valid),
    .path "" basis.primary,.path basis.id (.validity "" .void),.inference "",.undercut ""].all fun t =>
  ((dispute t).checkedIds ctx).toOption.isNone && rejected (dispute t)
#guard rejected {valid with arguments := [source,holder,{rival with sourceReferences := [" "]}]}
#guard rejected {valid with evidence := [(.slot "",.proved .highProbability)]}
#guard rejected {valid with burdens := valid.burdens ++ [⟨ctx,.fact " ","A",none⟩]}
#guard rejected {valid with preferences := [⟨ctx,holder.id,rival.id,"\u200B"⟩]}
#guard rejected valid ⟨"issue"," "⟩

end LexKernel.ArgumentIdentityTests
