import LexKernel.Semantics.JoinedConflicts

/-! Authoring fixtures. A contrary conclusion alone has no defeat power. -/
namespace LexKernel.JoinedConflictTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def ctx : Context := ⟨"act","hearing"⟩
private def later : Context := ⟨"act","review"⟩
private def day : Date := ⟨2026,3,1⟩
private def record : Case where
  timeline := ⟨day.next,fun k => if k == "before" then some day else none⟩
  fact k := if k == "claim" then some (.evidence (.proved .primaFacie)) else none
  slot _ := none

private def finding (yes : Bool) := Judgment.finding "act" (.lawfulness "test") yes
private def statute : StatutoryRule where
  id := "statute"
  title := "statute"
  proponent := "A"
  primary := finding true
  source := ⟨"source","1",⟨2020,1,1⟩,none,"fixture"⟩
  pre := .temporal (.dayLE .asOf .asOf)
private def basis := {statute with id := "basis", primary := .institution "basis" []}
private def claim : Argument := {id := "claimant",inference := "opinion",conclusion := finding false}
private def alone : Dispute := {arguments := [claim],attacks := []}

private def inspect (rules : List StatutoryRule) (d := alone) (ws : List Warrant := [])
    (l := EvalLayer.epistemic) (context := ctx) (c := record) : Except String (List Conflict) := do
  let pkg : StatutePackage := {lawPath := "test",statuteId := "test",title := "test",rules}
  let r ← resolveCase [pkg] c context d ws
  r.conflicts l

private def states (result : Except String (List Conflict)) :=
  result.toOption.map (·.map Conflict.coSupported)

-- Both paths are accepted without an attack, even though the statutory
-- baseline contains no contrary question. Keep the source orientation.
private def correctlyAttributed (p : Conflict) : Bool :=
  match p.left.origin,p.right.origin with
  | .statute s,.argument a => s.key == finding true && a.conclusion == finding false
  | _,_ => false
#guard (inspect [statute]).toOption.any fun rows =>
  rows.length == 1 && rows.all fun p =>
    p.context == ctx && p.coSupported == .tTrue &&
    p.left.blockedBy.isEmpty && p.right.blockedBy.isEmpty &&
    correctlyAttributed p

private def attack := {alone with attacks := [⟨claim.id,.inference statute.id⟩]}
private def warrant (r : StatutoryRule) : Warrant :=
  ⟨claim.id,r.id,r.primary,.challenge statute.id .literal .advantageous⟩
private def challenge (d := attack) (src := basis) (l := EvalLayer.epistemic) (context := ctx) :=
  inspect [statute,basis] d [warrant src] l context

#guard (inspect [statute] attack).toOption.isNone
#guard (challenge).toOption.any fun rows => rows.any fun p =>
  p.left.active == .tFalse && p.left.blockedBy == [claim.id] &&
  p.right.active == .tTrue && p.coSupported == .tFalse
#guard (challenge attack statute).toOption.any fun rows => rows.any fun p =>
  p.left.possiblyBlockedBy == [claim.id] && p.left.active == .tUnknown &&
  p.right.active == .tUnknown && p.coSupported == .tUnknown

private def preferred := {attack with preferences := [⟨ctx,statute.id,claim.id,"ground"⟩]}
#guard states (challenge preferred) == some [.tTrue]
#guard states (challenge preferred basis .epistemic later) == some [.tFalse]

-- The allegation remains unresolved on the evidence layer. Procedural
-- failure defeats the allegation and removes its possible attack.
private def disputed := {attack with
  arguments := [{claim with evidenceReferences := [.fact "claim"]}]
  burdens := [⟨ctx,.fact "claim","A",some .highProbability⟩]}
#guard states (challenge disputed) == some [.tUnknown]
#guard states (challenge disputed basis .adjudicative) == some [.tFalse]
#guard (challenge disputed basis .pleadingClosure).toOption.any fun rows => rows.any fun p =>
  p.right.active == .tFalse && p.right.blockedBy.isEmpty &&
  p.left.possiblyBlockedBy.isEmpty && p.left.active == .tTrue
#guard states (inspect [statute,basis] disputed [warrant basis] .pleadingClosure ctx
    {record with disclosed := fun k => if k == "claim" then some day.next.next else none}) ==
  some [.tUnknown]

-- Separate producers can share both conclusion and inference. Self-attack
-- changes support, never the conflict relation. Reusing a producer ID fails.
private def other := {claim with id := "other"}
private def positive := {claim with id := "positive",conclusion := finding true}
#guard states (inspect [basis] {alone with arguments := [claim,other,positive]}) ==
  some [.tTrue,.tTrue]
#guard states (inspect [basis] {alone with arguments := [claim,other]}) == some []
#guard states (inspect [basis] {alone with arguments := [claim,claim]}) == none
#guard states (inspect [statute] {alone with arguments := [{claim with id := statute.id}]}) == none
#guard states (inspect [statute] {alone with attacks := [⟨claim.id,.inference claim.inference⟩]}) ==
  some [.tUnknown]
#guard states (inspect [{statute with additional := [finding false]}] {arguments := [],attacks := []}) ==
  some [.tTrue]

-- The authorized argument and the law conclude the very same thing.
-- Attacking only the argument's private premise leaves the law's pair intact.
private def extra : Warrant := ⟨positive.id,basis.id,basis.primary,
  .supply statute.primary .literal .advantageous⟩
private def pathAttack : Dispute where
  arguments := [claim,positive]
  attacks := [⟨claim.id,.path basis.id basis.primary⟩]
private def separate := inspect [statute,basis] pathAttack [extra]
#guard states separate == some [.tTrue,.tFalse]
#guard separate.toOption.any fun rows => rows.any fun p =>
  p.right.origin.id == positive.id && p.right.blockedBy == [claim.id] &&
  p.right.active == .tFalse && p.left.active == .tTrue

private def duty : Position := .duty "A" "B" {id := "pay"}
private def bill := {statute with primary := .position duty}
private def opposing := {claim with conclusion := .position duty.opposite.correlative}
private def opposition := {alone with arguments := [opposing]}
#guard states (inspect [bill] opposition) == some [.tTrue]
#guard states (inspect [bill] {alone with arguments := [{claim with
    conclusion := .position (.noRight "C" "A" {id := "pay"})}]}) == some []
private def rebut := {basis with rebuts := [.position duty.correlative]}
#guard (inspect [bill,rebut] opposition).toOption.any fun rows => rows.any fun p =>
  p.left.active == .tTrue && p.left.support == .tFalse && p.left.blockedBy.isEmpty &&
  p.coSupported == .tFalse

-- A rebuttal follows an explicitly supplied correlative onto its new
-- witness. A stronger path can still keep the public judgment true.
private def supplied := {claim with id := "additional",conclusion := .position duty.correlative}
private def superior := {bill with id := "higher",rank := .constitution}
private def strongerBasis := {basis with id := "strongerBasis",rank := .constitution}
private def permission : Warrant := ⟨supplied.id,strongerBasis.id,strongerBasis.primary,
  .supply bill.primary .literal .advantageous⟩
private def mixed := inspect [bill,rebut,superior,strongerBasis]
  {alone with arguments := [opposing,supplied]} [permission]
#guard states mixed == some [.tFalse,.tTrue,.tFalse]
#guard mixed.toOption.any fun rows => rows.any fun p =>
  p.right.origin.id == supplied.id && p.right.active == .tTrue &&
  p.right.support == .tFalse && p.right.blockedBy.isEmpty

-- A concurrent argument cannot move an earlier exercise, establish an
-- unknown event date or resolve an effect's independent scope.
#guard states (inspect [{statute with anchor := "before"}]) == some [.tFalse]
#guard states (inspect [{statute with anchor := "before"}] (c := {record with
  recorded := fun k => if k == "before" then some day.next.next else none})) == some [.tUnknown]
#guard states (inspect [{statute with anchor := "missing"}]) == some [.tUnknown]
private def power := {basis with primary := .position (.power "A" "B" {id := "order"})}
private def exercised := {statute with
  pre := .supportedBy power.id power.primary
  exerciseAt := some "before"
  references := [power.id]}
#guard states (inspect [power,exercised]) == some [.tFalse]
#guard states (inspect [power,exercised] (c := {record with
  timeline := ⟨day,record.timeline.event⟩})) == some [.tTrue]
private def bounded := {statute with
  primary := .validity "contract" .valid
  scopedEffect := some ⟨["A"],"contract","J","before","before"⟩}
#guard states (inspect [bounded] {alone with arguments := [{claim with
    conclusion := .validity "contract" .void}]}) == some [.tUnknown]

end LexKernel.JoinedConflictTests
