import LexKernel.Semantics.Compile
import LexKernel.Semantics.Selection

/-! Exercise the Lean entry point without relying on the JSON parser. -/
namespace LexKernel.RecordBoundaryTests

private def leap : Date := ⟨2024,2,29⟩
private def impossible : Date := ⟨2025,2,29⟩

#guard leap.isValid && !impossible.isValid
#guard !Date.isValid ⟨0,1,1⟩ && !Date.isValid ⟨10000,1,1⟩
#guard !Date.isValid ⟨1900,2,29⟩ && Date.isValid ⟨2000,2,29⟩
#guard (DatePoint.fixed impossible).resolve ⟨leap,fun _ => none⟩ == none

private def declaration : StatutoryRule where
  id := "claim"
  title := "test"
  source := ⟨"law","1",⟨2024,1,1⟩,none,"hash"⟩
  proponent := "claimant"
  pre := .both (.fact "paid" "payment") (.both (.slot (.legal "proper" "proper performance"))
    (.temporal (.dayLE (.event "delivery") .asOf 0)))
  primary := .institution "performed" ["claimant"]

private def packages : List StatutePackage :=
  [{lawPath := "test",title := "test",statuteId := "test",rules := [declaration]}]

private def atKey {α : Type} (key : String) (x : α) := fun k => if k == key then some x else none

private def raw : Case where
  timeline := ⟨leap,atKey "delivery" leap⟩
  fact := atKey "paid" (.flag true)
  slot _ := none

private def accepts (c : Case) := (buildProgram packages c).toOption.isSome

#guard accepts raw
#guard !accepts {raw with timeline := ⟨impossible,raw.timeline.event⟩}
#guard !accepts {raw with timeline := ⟨leap,atKey "asOf" ⟨1900,1,1⟩⟩}
#guard !accepts {raw with slot := atKey "paid" (.disproved .highProbability)}
#guard !accepts {raw with timeline := ⟨leap,atKey "paid" leap⟩}
#guard !accepts {raw with fact := atKey "delivery" (.flag true)}
#guard !accepts {raw with fact := atKey "proper" (.flag true)}
#guard !accepts {raw with recorded := atKey "delivery" leap.previous}
#guard !accepts {raw with timeline := ⟨leap,fun _ => none⟩,recorded := atKey "delivery" leap}
#guard !accepts {raw with disclosed := atKey "delivery" leap}
#guard !accepts {raw with evidenceFrom := atKey "paid" impossible}
#guard !accepts {raw with disclosed := atKey "proper" leap}
#guard !accepts {raw with fact := fun _ => none,disclosed := atKey "paid" leap.next}
-- The event is hidden at this cutoff. Its calendar still has to be valid.
#guard !accepts {raw with
  timeline := ⟨leap,atKey "delivery" impossible⟩
  recorded := atKey "delivery" ⟨2026,1,1⟩}

private def later := {raw with
  recorded := atKey "delivery" leap.next
  disclosed := atKey "paid" leap.next}
#guard accepts later
#guard !later.atRecord.present "delivery" && !later.atRecord.present "paid"
-- An observation can already be in the record while taking effect later.
#guard accepts {raw with disclosed := atKey "paid" leap,evidenceFrom := atKey "paid" leap.next}

-- A second projection to the same exercise cannot enable a fallback.
private def due := {raw with evidenceFrom := atKey "paid" leap}
private def first := due.atRecord.atExercise leap.previous
private def second := first.atExercise leap.previous
#guard first.deferred "paid" && !first.present "paid"
#guard second.deferred "paid" && !second.present "paid"
#guard Program.guardSelected second ["paid"] (.fact "paid" "paid")
-- An earlier legal date and an earlier record answer different questions.
private def shown := {raw with disclosed := atKey "paid" leap}
#guard !(shown.withCutoff leap.previous).atRecord.present "paid"
#guard (shown.atRecord.atExercise leap.previous).present "paid"
#guard !(later.atRecord.atExercise leap.previous).present "delivery"

end LexKernel.RecordBoundaryTests
