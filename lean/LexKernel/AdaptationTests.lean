import LexKernel.Semantics.Cessation

namespace LexKernel.AdaptationTests

private def base : StatutoryRule where
  id := "ordinary"
  title := "ordinary"
  proponent := "claimant"
  source := ⟨"source","1",⟨2020,1,1⟩,none,"hash"⟩
  pre := .clause "basis" (.fact "ordinaryFiling" "ordinary filing")
  primary := .institution "forum" ["court"]

private def adapt (target : Option String) := {base with
  id := "special", pre := .fact "specialFiling" "special filing"
  mutatis := some ⟨base.id,"borrowed","basis",target⟩}

private def inherited := {base with overrides := [⟨"other",.exclude,.lexSpecialis⟩]}
private def other := {base with id := "other"}

#guard ((expandMutatis [base,adapt none]).toOption.bind (·.getLast?)).any fun r =>
  r.derivedFrom == some base.id && r.overrides.isEmpty && r.id == "borrowed"
#guard (expandMutatis [base,adapt (some "other"),other]).toOption.isNone
#guard (expandMutatis [inherited,adapt none,other]).toOption.isNone
#guard (expandMutatis [inherited,adapt (some "ghost"),other]).toOption.isNone
#guard (expandMutatis [inherited,adapt (some "other"),other]).isOk

private def checked (rules : List StatutoryRule) :=
  checkedRules [{lawPath := "test", statuteId := "test", title := "test", rules}]

-- The generated attack has the rank of the adapting provision.
private def invalidator := {base with
  authorizes := ["topic"], overrides := [⟨other.id,.invalidate,.lexSpecialis⟩]}
private def borrower := adapt (some other.id)
private def inferior := {borrower with rank := .contract}
#guard (checked [invalidator,borrower,other]).isOk
#guard (checked [invalidator,inferior,other]).toOption.isNone
#guard ((checked [invalidator,inferior,{other with rank := .contract}]).toOption.bind (·.getLast?)).any
  fun r => r.id == "borrowed" && r.rank == .contract && r.authorizes.isEmpty

-- A candidate can resolve an unreleased target only in its absence.
#guard (checkOverrides [invalidator] [other]).isOk
#guard (checkOverrides [invalidator,{other with rank := .constitution}] [other]).toOption.isNone

private def later (sourceClosed : Bool) := {adapt none with
    source := {base.source with startDate := ⟨2021,1,1⟩}
    closedHistory := sourceClosed}

theorem adapted_history (original sourceClosed : Bool) :
    (((expandMutatis [{base with closedHistory := original},later sourceClosed]).toOption.bind
      (·.getLast?)).map fun r => (r.id,r.source.startDate,r.closedHistory)) =
      some ("borrowed",⟨2021,1,1⟩,sourceClosed) := by rfl

-- Changing only the borrowed text's history cannot decide the negation
-- of a missing adapted path, even with an active public producer.
private def borrowedGap (original sourceClosed : Bool) : Option Truth3 := do
  let consumer := {base with
    id := "reliance", primary := .institution "read" []
    pre := .neg (.supportedBy "borrowed" base.primary)}
  let c : Case := {
    timeline := ⟨⟨2020,1,1⟩,fun _ => none⟩
    fact := fun _ => some (.flag true)
    slot := fun _ => none}
  let rules := [{base with closedHistory := original},later sourceClosed,consumer]
  let p ← (buildProgram [{lawPath := "test", statuteId := "test", title := "test", rules}] c).toOption
  let result := Semantics.refEvalProgram (p.compile c .epistemic) (p.environment c) .epistemic
  return p.supportTruth result consumer consumer.primary

#guard [false,true].all fun original =>
  borrowedGap original false == some .tUnknown && borrowedGap original true == some .tTrue

-- A later shortening of this source reopens the removed interval.
private def cutoff : Date := ⟨2021,1,1⟩
private def shortened := Cessation.shorten {adapt none with closedHistory := true} cutoff
#guard ((expandMutatis [{base with closedHistory := true},shortened]).toOption.bind (·.getLast?)).any
  fun r => r.id == "borrowed" && r.source.endDate == some cutoff && !r.closedHistory

end LexKernel.AdaptationTests
