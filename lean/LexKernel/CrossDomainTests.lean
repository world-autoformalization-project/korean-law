import LexKernel.Semantics.FiniteRelation
import LexKernel.Semantics.Transitions
import LexKernel.Semantics.Justification

/-! Synthetic motion. No statutory module or registry entry is involved.
    A disputed mandate, a vote and its effect are three separate questions. -/
namespace LexKernel.CrossDomainTests
open Semantics.Justification

private structure Seat where
  filled : Truth3
  present : Truth3
  yes : Truth3

private def roster (last : Truth3) : Relation Seat where
  rows := [⟨.tTrue,.tTrue,.tTrue⟩, ⟨last,.tTrue,.tTrue⟩, ⟨.tFalse,.tTrue,.tTrue⟩]
  membership := (·.filled)

private def meeting : Context := ⟨"mandate","session"⟩
private def review : Context := ⟨"mandate","review"⟩
private def credential := EvidenceRef.fact "commission"
private def authority := Judgment.institution "authorized" ["board"]
private def objection := Judgment.institution "suspended" ["board"]

private def record (proof : Option (EpistemicStatus String)) (contested := false) : Dispute :=
  let grant : Argument := { id := "grant", inference := "appointment", conclusion := authority
                            evidenceReferences := [credential] }
  let challenge : Argument := { id := "challenge", inference := "suspension", conclusion := objection }
  { arguments := if contested then [grant,challenge] else [grant]
    attacks := if contested then [⟨"grant",.conclusion objection⟩,⟨"challenge",.conclusion authority⟩] else []
    evidence := proof.toList.map (credential,·)
    burdens := [⟨meeting,credential,"board",some .primaFacie⟩,
                ⟨review,credential,"board",some .highProbability⟩] }

private def day : Date := ⟨2026,3,1⟩
private def query : StateQuery := ⟨day,day,"recipient","motion","J"⟩

/-- Physical attendance and affirmative votes both require an occupied seat.
    Missing mandate evidence cannot be supplied by unanimous votes. -/
private def motion (voters : Relation Seat) (attendance votes : Nat) (mandate : Truth3) :
    InstitutionalAct where
  scope := ⟨["recipient"],"motion","J",some day,none⟩
  occurred := some day
  power := mandate
  exercise := voters.quorum (fun s => k3And2 s.present s.yes) (fun _ => 1) votes
  formalities := voters.quorum (·.present) (fun _ => 1) attendance
  lawful := .tUnknown

private def adopted (d : Dispute) (ctx : Context) (last : Truth3) (q := query) : Option Truth3 := do
  let power ← (d.resolve ctx authority).toOption
  return (motion (roster last) 2 2 power).applyTo (fun _ => .tFalse) q

private def credentialed := record (some (.proved .highProbability))

set_option maxRecDepth 4096
set_option maxHeartbeats 1000000

theorem vacancy_cannot_supply_the_decisive_vote :
    adopted credentialed review .tTrue = some .tTrue ∧
    adopted credentialed review .tUnknown = some .tUnknown ∧
    adopted credentialed review .tFalse = some .tFalse := by decide

theorem authority_requires_support_even_with_quorum :
    adopted (record none) review .tTrue = some .tUnknown ∧
    adopted (record (some (.proved .highProbability)) true) review .tTrue = some .tUnknown ∧
    adopted (record (some (.unproven "outsider" .highProbability))) review .tTrue = some .tFalse := by decide

theorem same_evidence_different_procedural_context :
    let weak := record (some (.proved .primaFacie))
    adopted weak meeting .tTrue = some .tTrue ∧
    adopted weak review .tTrue = some .tFalse ∧
    (assess weak.burdens review credential (weak.evidence.lookup credential)).toOption =
      some ⟨.tUnknown,some "board"⟩ := by decide

theorem adoption_respects_scope :
    adopted credentialed review .tTrue {query with objectId := "other"} = some .tFalse ∧
    adopted credentialed review .tTrue {query with person := "other"} = some .tFalse ∧
    adopted credentialed review .tTrue {query with jurisdiction := "other"} = some .tFalse := by decide

private theorem failed_mandate_never_adopts (voters : Relation Seat) (attendance votes : Nat)
    (q : StateQuery) :
    (motion voters attendance votes .tFalse).applyTo (fun _ => .tFalse) q = .tFalse := by
  have stop (x : Truth3) : k3And2 .tFalse x = .tFalse := by cases x <;> rfl
  simp only [InstitutionalAct.applyTo, InstitutionalAct.effective, InstitutionalAct.operative,
    InstitutionalAct.authorizedExercise, motion,
    k3And, stop, Option.any, ↓reduceIte, Bool.false_eq_true]
  split <;> rfl

/-- Failure on a positive allegation preserves epistemic uncertainty but
    cannot confer power, at any threshold or queried scope. -/
theorem failed_proof_cannot_confer_power (b : Burden) (e : EpistemicStatus String)
    (failed : e.resolvesTo3Opt b.standard = .tUnknown)
    (last : Truth3) (attendance votes : Nat) (q : StateQuery) :
    (b.assess (some e)).epistemic = .tUnknown ∧
    (motion (roster last) attendance votes (b.assess (some e)).established).applyTo
      (fun _ => .tFalse) q = .tFalse := by
  rw [failed_proof_preserves_uncertainty b e failed]
  exact ⟨rfl, failed_mandate_never_adopts _ _ _ _⟩

end LexKernel.CrossDomainTests
