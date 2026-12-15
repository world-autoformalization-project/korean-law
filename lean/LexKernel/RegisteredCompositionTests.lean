import LexKernel.Application.RulePartition
import LexKernel.Application.SlotAnalysis
import LexKernel.Semantics.CausalComposition
import LexKernel.ConstrainedWorlds
import LexKernel.Laws.Registry

/-! Check the boundaries of three certificates against declarations from
    the registry. The projections here are deliberately local, not a
    replacement for evaluating the complete statute packages. -/
namespace LexKernel.RegisteredCompositionTests
open Semantics Truth3

private def select (ids : List String) : Except String (List StatutoryRule) := do
  let rules ← checkedRules Laws.registry
  ids.mapM fun id => do
    let some r := rules.find? (·.id == id) | throw id
    return r

private def pack (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "probe",statuteId := "probe",title := "probe",rules}]

private def raw : Case where
  timeline := ⟨⟨2026,10,12⟩,fun
    | "cancellationReceiptDate" => some ⟨2026,6,15⟩
    | "civilActDate" => some ⟨2026,5,10⟩
    | "unconstitutionalityDate" => some ⟨2026,6,2⟩
    | _ => none⟩
  fact := fun k =>
    if ["cancellerIsDeclarant","civilCounterpartyDetermined","cancellationDirectedToCounterparty","cancellationPowerPreserved","normDeclaredUnconstitutional"].contains k
    then some (.flag true) else if ["cancellerIsAgent","cancellerIsSuccessor"].contains k then some (.flag false)
    else if k == "completedCivilAgeAtAct" then some (.number 30) else none
  assessment := fun
    | "CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT" => some ⟨true,"민법 제109조","목적물의 동일성에 관한 착오라고 가정함"⟩
    | _ => none
  slot := fun
    | "CIVIL-SLOT-MATERIAL-MISTAKE-FACTS" => some (.proved .highProbability)
    | "CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS" => some (.disproved .highProbability)
    | _ => none

private def split (drop : Bool) : Except String Bool := do
  let [r] ← select ["RULE-CIVIL-768"] | throw "missing kinship rule"
  let .either a b := r.pre | throw "expected alternatives"
  let left := {r with id := r.id ++ "-left", pre := a}
  let right := {r with id := r.id ++ "-right", pre := if drop then a else b}
  let cuts := [(r.id,[left.id,right.id])]
  let report ← RulePartition.audit (pack [r]) (pack [left,right]) raw cuts 4
  have _ := report.certificate.preserved
  return true

private def scenarios : Except String (List Truth3) := do
  let [r] ← select ["RULE-CCA-47-2"] | throw "missing cessation rule"
  let run ← Application.SlotAnalysis.prepareTrials (pack [r]) raw r.id ["CCA-SLOT-47-PENAL"]
  let keys := [false,true]
  let observe := fun (_ : Bool) (_ : Fin 1) => tUnknown
  let trial := fun b => (run fun _ => b).map (·.epistemic.rule)
  have cover : ∀ k, k ∈ keys ↔ ∃ w : Bool, True ∧ id w = k := by
    intro k; cases k <;> simp [keys]
  have _ := Completion.Worlds.of_keys (fun _ : Bool => True) id keys cover observe trial
  let log := keys.map fun b => (observe b,trial b)
  return Completion.readings (Completion.Worlds.accepted log) (fun _ => tUnknown)

private def cancellation (cycle : Option Bool) : Except String Truth3 := do
  let id := "RULE-CIVIL-142-MISTAKE"
  let rules ← select [id,"RULE-CIVIL-140","RULE-CIVIL-109-1","RULE-CIVIL-111-1",
    "RULE-CIVIL-114-1","RULE-CIVIL-110-1","RULE-CIVIL-5-2","RULE-CIVIL-110-2",
    "RULE-CIVIL-5-1","RULE-CIVIL-4-1960","RULE-CIVIL-4-2013","RULE-CIVIL-826_2","RULE-CIVIL-6"]
  let needs := cycle.toList.map (CausalComposition.Need.mk id id)
  let result ← CausalComposition.run (pack rules) raw needs id (fun _ => tFalse) {joint := true}
  return result.answer

-- A projection is valid only while every statutory alternative is present.
#guard (split false).toOption == some true
#guard (split true).toOption.isNone
-- Both classifications are possible at one incomplete observation.
#guard (scenarios.toOption.map fun xs => xs.length == 2 && xs.contains tTrue && xs.contains tFalse) == some true
-- Neither an unsupported positive loop nor a negative loop can create a grant.
#guard (cancellation none).toOption == some tTrue
#guard (cancellation (some true)).toOption == some tFalse
#guard (cancellation (some false)).toOption == some tUnknown
end LexKernel.RegisteredCompositionTests
