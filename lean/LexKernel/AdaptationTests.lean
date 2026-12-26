import LexKernel.Semantics.Cessation
import LexKernel.Semantics.StatutoryArguments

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
#guard (expandMutatis [{base with derivedFrom := some other.id},adapt none,other]).toOption.isNone
#guard (expandMutatis [{base with exc := some base.pre},adapt none]).toOption.isNone
#guard (expandMutatis [{base with pre := .clause " " base.pre},
  {adapt none with mutatis := some ⟨base.id,"borrowed"," ",none⟩}]).toOption.isNone

private def checked (rules : List StatutoryRule) :=
  checkedRules [{lawPath := "test", statuteId := "test", title := "test", rules}]

-- The generated attack has the rank of the adapting provision.
private def invalidator := {base with
  authorizes := ["topic"], overrides := [⟨other.id,.invalidate,.lexSpecialis⟩]}
private def borrower := adapt (some other.id)
private def inferior := {borrower with rank := .contract}
#guard (checked [invalidator,borrower,other]).isOk
#guard (checked [invalidator,inferior,other]).toOption.isNone
-- The original statute and the contract do not have the same rank.
#guard (checked [invalidator,inferior,{other with rank := .contract}]).toOption.isNone
private def explicit := {invalidator with overrides := [⟨other.id,.invalidate,.notwithstandingClause⟩]}
#guard ((checked [explicit,inferior,{other with rank := .contract}]).toOption.bind (·.getLast?)).any
  fun r => r.id == "borrowed" && r.rank == .contract && r.authorizes.isEmpty

-- A candidate can resolve an unreleased target only in its absence.
#guard (checkOverrides [invalidator] [other]).isOk
#guard (checkOverrides [invalidator,{other with rank := .constitution}] [other]).toOption.isNone

private def later (sourceClosed : Bool) := {adapt none with
    source := {base.source with startDate := ⟨2021,1,1⟩}
    closedHistory := sourceClosed}

theorem adapted_history (original sourceClosed : Bool) (modelDate invokingDate : String) :
    (((expandMutatis [{base with closedHistory := original,anchor := modelDate},
      {later sourceClosed with anchor := invokingDate}]).toOption.bind
      (·.getLast?)).map fun r => (r.id,r.source.startDate,r.closedHistory,r.anchor)) =
      some ("borrowed",⟨2021,1,1⟩,sourceClosed,invokingDate) := by rfl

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

-- The adapting provision decides whether the borrowed route is available.
-- Its independent public alternatives do not replace the named witness.
private def entry := {adapt none with primary := .institution "apply" []}

-- Even when the same event selected the model's edition, it can have
-- an independent role in the retained requirements and counterproof.
private def datedModel := {base with
  anchor := "occurrence"
  pre := .both base.pre (.temporal (.dayLE (.event "occurrence") .asOf))
  exc := some (.temporal (.onOrBefore "disproof" "occurrence"))}
private def datedCase (filing : Date) (event counter : Option Date) :
    Except String (Option Truth3) := do
  let invoke := {later false with anchor := "application",primary := entry.primary}
  let c : Case := {
    timeline := ⟨⟨2022,1,1⟩,fun
      | "application" => some filing
      | "occurrence" => event
      | "disproof" => counter
      | _ => none⟩
    fact := fun k => if k == "specialFiling" then some (.flag true) else none
    slot := fun _ => none}
  let rules := [datedModel,invoke]
  let p ← buildProgram [{lawPath := "test", statuteId := "test", title := "test", rules}] c
  let result := Semantics.refEvalProgram (p.compile c .epistemic) (p.environment c) .epistemic
  return (p.rules.find? (·.id == "borrowed")).map fun r => p.supportTruth result r r.primary

private def early : Date := ⟨2020,1,1⟩
#guard (datedCase early (some cutoff) (some early)).toOption == some none
#guard (datedCase cutoff (some ⟨2019,1,1⟩) (some early)).toOption == some (some .tTrue)
#guard (datedCase cutoff (some early) (some cutoff)).toOption == some (some .tTrue)
#guard (datedCase cutoff (some early) (some early)).toOption == some (some .tFalse)
#guard (datedCase cutoff none (some early)).toOption == some (some .tUnknown)
#guard (datedCase cutoff (some early) none).toOption == some (some .tUnknown)

private def yes := ConditionExpr.fact "yes" "yes"
private def openFact := ConditionExpr.fact "open" "open"
private def rival := {base with id := "rival", pre := yes, primary := entry.primary}
private def objection := {base with
  id := "objection", pre := yes, primary := .institution "object" []}
private def bar (id : String) (kind : Defeat) :=
  {objection with overrides := [⟨id,kind,.lexSpecialis⟩]}
private def rebut := {objection with rebuts := [entry.primary]}
private def activated (r := entry) (others : List StatutoryRule := []) (model := base)
    (layer := Semantics.EvalLayer.epistemic) : Option Truth3 := do
  let rules := [model,r] ++ others
  let c : Case := {
    timeline := ⟨⟨2020,1,1⟩,fun _ => none⟩
    fact := fun
      | "open" => none
      | "failed" => some (.evidence (.unproven "applicant" .highProbability))
      | k => some (.flag (["yes","specialFiling"].contains k))
    slot := fun _ => none}
  let p ← (buildProgram [{lawPath := "test", statuteId := "test", title := "test", rules}] c).toOption
  let derived ← p.rules.find? (·.id == "borrowed")
  let result := Semantics.refEvalProgram (p.compile c layer) (p.environment c) layer
  return p.supportTruth result derived derived.primary

#guard activated entry == some .tTrue
#guard activated {entry with exc := some yes} == some .tFalse
#guard activated {entry with exc := some openFact} == some .tUnknown
#guard activated entry [bar entry.id .exclude,rival] == some .tFalse
#guard activated entry [bar entry.id .invalidate] == some .tFalse
#guard activated entry [rebut] == some .tFalse
#guard activated entry [{rebut with pre := openFact}] == some .tUnknown
-- The applicant's burden belongs to the invocation. The model's claimant
-- cannot turn this failure into a favorable finding for the applicant.
private def proofRisk := {entry with
  proponent := "applicant"
  pre := .fact "failed" "failed" (some .highProbability) (some "applicant")}
#guard activated proofRisk == some .tUnknown
#guard activated proofRisk (layer := .adjudicative) == some .tFalse
#guard activated {proofRisk with proponent := base.proponent} (layer := .adjudicative) == some .tTrue
-- The original application and any non-replaced requirements are distinct.
#guard activated entry [bar base.id .exclude] == some .tTrue
#guard activated {entry with pre := .normValid base.id} [bar base.id .invalidate] == some .tFalse
#guard activated entry [] {base with pre := .both base.pre openFact} == some .tUnknown
#guard activated entry [] {base with pre := .both base.pre (.fact "other" "other")} == some .tFalse
#guard activated entry [] {base with pre := .either base.pre yes} == none
#guard activated entry [] {base with pre := .guarded ["yes"] base.pre yes} == none
#guard activated entry [] {base with pre := .neg base.pre} == none
-- A cycle through the adapted result needs an independent positive witness.
private def cycle := {entry with pre := .judgment base.primary}
#guard activated cycle == some .tFalse
#guard activated cycle [{rival with primary := base.primary}] == some .tTrue
#guard activated {entry with pre := .neg cycle.pre} == some .tUnknown

-- Neither a transferred regime nor a transferred closed list may unlock
-- a permission denied or left unclassified by the invoking provision.
private def expanded (invoking model : StatutoryRule) : Option StatutoryRule :=
  (expandMutatis [model,invoking]).toOption.bind (·.getLast?)
private def closedList := {base with enumeration := some .exhaustive, regime := .civilFlexible}
private def strict := {entry with regime := .literalOnly, enumeration := none}
#guard (expanded strict closedList).any fun r => r.regime == .literalOnly && r.enumeration.isNone
#guard (expanded {entry with enumeration := some .exhaustive} closedList).any
  fun r => r.enumeration == some .exhaustive
#guard (expanded {entry with enumeration := some .illustrative} closedList).any
  fun r => r.enumeration == some .illustrative
#guard (expanded strict {closedList with enumeration := some .illustrative}).any
  fun r => r.enumeration == some .illustrative

-- The adapted rule can contribute additional conclusions. The policy is
-- checked at the interpreted target, independently of the warrant witness.
open Semantics Justification StatutoryArguments
private def extra := Judgment.institution "extra" []
private def permit (invoking model : InterpretationRegime) (attack : Bool)
    (op := InterpretiveOp.analogy) (dir := EffectDirection.disadvantageous) : Bool :=
  let c : Case := {
    timeline := ⟨⟨2020,1,1⟩,fun _ => none⟩
    fact := fun _ => some (.flag true)
    slot := fun _ => none }
  let witness := {objection with regime := .literalOnly}
  let rules := [{base with regime := model,additional := [extra]},
    {entry with regime := invoking},witness]
  let laws : List StatutePackage := [{
    lawPath := "test",statuteId := "test",title := "test",rules}]
  let a : Argument := {
    id := "argument", inference := "method"
    conclusion := if attack then .institution "objection" [] else extra }
  let dispute : Dispute := {
    arguments := [a],attacks := if attack then [⟨a.id,.inference "borrowed"⟩] else [] }
  let permission := if attack then Permission.challenge "borrowed" op dir
    else Permission.supply extra op dir
  let w : Warrant := ⟨a.id,witness.id,witness.primary,permission⟩
  (resolveCase laws c ⟨"test","decision"⟩ dispute [w]).isOk

#guard [false,true].all fun attack =>
  permit .civilFlexible .civilFlexible attack &&
  !permit .literalOnly .civilFlexible attack &&
  !permit .civilFlexible .literalOnly attack &&
  permit .literalOnly .civilFlexible attack .literal &&
  !permit .criminalStrict .civilFlexible attack &&
  permit .criminalStrict .civilFlexible attack .analogy .advantageous

end LexKernel.AdaptationTests
