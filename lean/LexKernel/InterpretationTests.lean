import LexKernel.Laws.Statutes.CriminalAct
import LexKernel.Semantics.ArgumentAudit

/-! Synthetic rival authorizations, not registered law. The text of the
    argument cannot override a declared method. No method is inferred. -/
namespace LexKernel.InterpretationTests
open Semantics Semantics.Justification Semantics.StatutoryArguments
open Laws.Statutes.CriminalAct

private def record : Case where
  timeline := ⟨⟨2026,6,1⟩,fun k => if k == "criminalActDate" then some ⟨2026,4,1⟩ else none⟩
  fact k := if k == "completedAgeAtActYears" then some (.number 13)
    else if k == "criminalElementUnawarenessFound" then some (.flag false) else none
  slot _ := none

private def ctx : Context := ⟨"method","test"⟩
private def argument : Argument := {id := "a", inference := "literal", conclusion := RULE_CA_14.primary}
private def audit (p : StatutePackage) (op : InterpretiveOp) (dir : EffectDirection)
    (name := "literal") : Except String (List (Option (Truth3 × Truth3))) := do
  let d : Dispute := {arguments := [{argument with inference := name}], attacks := []}
  let w : Warrant := ⟨"a",RULE_CA_9.id,RULE_CA_9.primary,.supply RULE_CA_14.primary op dir⟩
  let r ← ArgumentAudit.auditCase [p] record ctx d [w]
  let pair := fun (o : ArgumentAudit.Observation) => (o.baseline.epistemic, o.joined.epistemic)
  return [(r.lookup RULE_CA_14.primary).map pair,
    (r.support RULE_CA_14.id RULE_CA_14.primary).map pair]

-- The synthetic permission is not evidence of a defensible interpretation.
private def changed := some [some (Truth3.tFalse,Truth3.tTrue),some (.tFalse,.tFalse)]
#guard (audit statute .literal .disadvantageous).toOption == changed
#guard (audit statute .analogy .advantageous).toOption == changed
#guard (audit statute .analogy .disadvantageous).toOption.isNone
#guard (audit statute .analogy .disadvantageous "renamed").toOption.isNone
#guard (audit statute .teleologicalReduction .disadvantageous).toOption.isNone

-- Removing an interpretation restores the unextended assessment on
-- the very same record. Replacing the view never edits the base rules.
private def withoutReading : Except String (Truth3 × Truth3) := do
  let r ← ArgumentAudit.auditCase [statute] record ctx {arguments := [], attacks := []} []
  let some o := r.lookup RULE_CA_14.primary | throw "missing observation"
  return (o.baseline.epistemic, o.joined.epistemic)

#guard withoutReading.toOption == some (.tFalse,.tFalse)

private def challenge (op : InterpretiveOp) (dir : EffectDirection) : Except String Unit := do
  let objection := {argument with conclusion := .institution "objection" []}
  let d : Dispute := {arguments := [objection], attacks := [⟨argument.id,.undercut RULE_CA_14.id⟩]}
  let w : Warrant := ⟨argument.id,RULE_CA_9.id,RULE_CA_9.primary,.challenge RULE_CA_14.id op dir⟩
  let _ ← resolveCase [statute] record ctx d [w]
  pure ()

#guard (challenge .analogy .disadvantageous).toOption.isNone
#guard (challenge .analogy .advantageous).toOption.isSome

private def flexible := {RULE_CA_14 with id := "extra", regime := .civilFlexible}
#guard (audit {statute with rules := flexible :: statute.rules}
  .analogy .disadvantageous).toOption.isNone
#guard (audit {statute with rules := statute.rules ++ [flexible]}
  .analogy .disadvantageous).toOption.isNone

end LexKernel.InterpretationTests
