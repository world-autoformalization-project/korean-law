import LexKernel.Semantics.Compile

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

end LexKernel.AdaptationTests
