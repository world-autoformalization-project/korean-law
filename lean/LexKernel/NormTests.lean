import LexKernel.Application.Evaluate
import LexKernel.Semantics.Decomposition

namespace LexKernel.NormTests
open Lean CyclicComposition

private def jan : Date := ⟨2026,1,1⟩
private def feb : Date := ⟨2026,2,1⟩
private def mar : Date := ⟨2026,3,1⟩
private def record (day : Date) : Case where
  timeline := ⟨day,fun k => if k == "act" then some jan else none⟩
  fact := fun k => if ["yes","no"].contains k then some (.flag (k == "yes")) else none
  slot := fun _ => none

private def n : NormRef := ⟨⟨"entry"⟩,.validity "act" .valid⟩
private def extra : NormRef := ⟨⟨"notice"⟩,.institution "notice" ["A"]⟩
private def opposite : NormRef := ⟨⟨"bar"⟩,.validity "act" .void⟩
private def base : StatutoryRule where
  id := "first"
  title := "fixture"
  source := ⟨"text","1",jan,none,"hash"⟩
  proponent := "A"
  pre := .clause "basis" (.fact "yes" "fixture")
  primary := n.key
  additional := [extra.key]
  norms := [n,extra]

private def other := {base with id := "second", source := {base.source with id := "secondText"}}
private def unmarked := {base with id := "third", norms := []}
private def no := {base with pre := .fact "no" "fixture"}
private def prior := {base with source := {base.source with endDate := some feb}}
private def current := {no with id := "later",source := {base.source with startDate := feb}}
private def attack := {unmarked with
  id := "attack", primary := opposite.key, additional := []
  norms := [opposite], overrides := [⟨base.id,.exclude,.lexSpecialis⟩]}
private def consumer := {unmarked with
  id := "consumer", primary := .institution "result" []
  normPremises := [n], additional := []}

private def pack (rs : List StatutoryRule) : StatutePackage :=
  {lawPath := "test", statuteId := "statute", title := "test", rules := rs}

private def assess (rs : List StatutoryRule) (c := record mar) (target := consumer)
    (slice : List String := []) : Except String (Truth3 × Truth3) := do
  let p ← buildProgram [pack (rs ++ [target])] c slice
  let d := p.historyDecision c
  let some i := p.rules.findIdx? (·.id == target.id) | throw "no target"
  return (p.normSupport d.closure n,d.closure.ruleTruth i)

-- An independent public producer, even one sharing the text, cannot
-- satisfy an unassigned norm. A second explicit assignment can.
#guard (assess [no,unmarked]).toOption == some (.tFalse,.tFalse)
#guard (assess [no,other]).toOption == some (.tTrue,.tTrue)
#guard (assess [other,no]).toOption == some (.tTrue,.tTrue)
private def alias : NormRef := ⟨⟨base.id⟩,n.key⟩
#guard (assess [no,{other with norms := [alias]}] (record mar)
  {consumer with normPremises := [alias]}).toOption == some (.tFalse,.tTrue)
#guard (assess [no,{other with norms := [alias]}] (record mar)
  {consumer with normPremises := [alias,n]}).toOption == some (.tFalse,.tFalse)
#guard (assess [base,attack]).toOption == some (.tFalse,.tFalse)
#guard (assess [base,attack,other]).toOption == some (.tTrue,.tTrue)
#guard (assess [base,{attack with overrides := [⟨base.id,.invalidate,.lexSpecialis⟩]},other]
  (record mar) {consumer with pre := .normValid base.id}).toOption == some (.tTrue,.tFalse)
#guard (assess [base,{attack with overrides := [], rebuts := [n.key]}] (record mar)
  {consumer with normPremises := [extra]}).toOption == some (.tFalse,.tTrue)
#guard (assess [base,{attack with overrides := [],rebuts := [n.key]}]).toOption == some (.tFalse,.tFalse)
#guard (assess [{base with pre := .fact "unknown" "fixture"}]).toOption == some (.tUnknown,.tUnknown)
#guard (assess [base,unmarked] (record mar) consumer [unmarked.id,consumer.id]).toOption ==
  some (.tFalse,.tFalse)

-- The two editions even share the same text ID and digest. A missing
-- path is open only when there is no active member of the family.
#guard (assess [prior,current] (record jan)).toOption == some (.tTrue,.tTrue)
#guard (assess [prior,current] (record feb)).toOption == some (.tFalse,.tFalse)
#guard (assess [prior,unmarked]).toOption == some (.tUnknown,.tUnknown)
#guard (assess [{prior with closedHistory := true}]).toOption == some (.tFalse,.tFalse)
private def thenOnly := {consumer with establishedAt := some "act"}
#guard (assess [prior,current] (record mar) thenOnly).toOption == some (.tFalse,.tTrue)
#guard (assess [{prior with pre := no.pre},{current with pre := base.pre}] (record mar) thenOnly).toOption ==
  some (.tTrue,.tFalse)
#guard (assess [{current with pre := base.pre}] (record mar) thenOnly).toOption == some (.tTrue,.tUnknown)

-- A historical norm inquiry can lose an edition that was available at
-- record time. No proof default should turn this gap into invalidity.
private def validityThen (target : StatutoryRule) (pre : ConditionExpr)
    (exc : Option ConditionExpr := none) : Option Truth3 :=
  ((assess [target] (record mar) {thenOnly with normPremises := [], pre, exc}).toOption).map Prod.snd
private def inForce := ConditionExpr.normValid current.id
#guard validityThen current inForce == some .tUnknown
#guard validityThen current (.neg inForce) == some .tUnknown
-- Exceptions still read record-date validity even when the premise is historical.
#guard validityThen current base.pre (some inForce) == some .tFalse
#guard validityThen {current with closedHistory := true} (.neg inForce) == some .tTrue
#guard validityThen {current with source := base.source} inForce == some .tTrue
-- An expired rule is still available at the earlier occurrence.
#guard validityThen {current with source := prior.source} inForce == some .tTrue

private def inquiry (target : StatutoryRule) (day : Date) (pre : ConditionExpr)
    (slice : List String := []) : Option Truth3 :=
  ((assess [target] (record day) {consumer with normPremises := [], pre} slice).toOption).map Prod.snd
#guard inquiry current jan inForce == some .tUnknown
#guard inquiry current jan (.neg inForce) == some .tUnknown
#guard inquiry {current with closedHistory := true} jan (.neg inForce) == some .tTrue
#guard inquiry current feb inForce == some .tTrue
#guard inquiry current mar inForce [consumer.id] == some .tFalse
#guard inquiry prior mar (.normValid prior.id) == some .tUnknown
#guard inquiry {prior with closedHistory := true} mar (.normValid prior.id) == some .tFalse
#guard validityThen base inForce == none

private def historicalLayers (others : List StatutoryRule) : Option (List Truth3) := do
  let read := {thenOnly with normPremises := [], pre := .neg inForce}
  let c := record mar
  let p ← (buildProgram [pack (others ++ [read,current])] c).toOption
  let i ← p.rules.findIdx? (·.id == read.id)
  let d := p.historyDecision c
  return [d.epistemic,d.adjudicative,d.closure].map (·.ruleTruth i)
#guard historicalLayers [] == some [.tUnknown,.tUnknown,.tUnknown]
-- An earlier witness to the same conclusion cannot supply a named rule.
#guard historicalLayers [prior] == historicalLayers []

-- Borrowing an article copies neither its norm nor its identity. The
-- adapter must explicitly assign the generated path.
private def adapt := {unmarked with
  id := "adapter",primary := extra.key, additional := []
  mutatis := some ⟨base.id,"adapted","basis",none⟩}
private def model := {base with pre := .clause "basis" no.pre}
#guard (assess [model,adapt]).toOption == some (.tFalse,.tFalse)
#guard (assess [model,{adapt with adaptedNorms := [n]}]).toOption == some (.tTrue,.tTrue)
#guard (assess [{base with adaptedNorms := [n]}]).toOption.isNone
#guard (assess [unmarked]).toOption.isNone
#guard (assess [{base with norms := [⟨⟨" "⟩,n.key⟩,n]}]).toOption.isNone
#guard (assess [{base with norms := [n,n]}]).toOption.isNone
#guard (assess [{base with source := {base.source with sha256 := ""}}]).toOption.isNone
#guard (assess [base,{other with rank := .contract}]).toOption.isNone
#guard (assess [base,{other with anchor := "act"}]).toOption.isNone
private def scopeFor (who : String) : ScopedEffectSpec := ⟨[who],"thing","region","start","act"⟩
#guard (assess [{base with scopedEffect := some (scopeFor "A")},
  {other with scopedEffect := some (scopeFor "B")}]).toOption.isNone
#guard (assess [base,{other with norms := [⟨n.id,extra.key⟩]}]).toOption.isNone
#guard (assess [base,{other with norms := [opposite]}]).toOption.isNone
#guard (assess [base] (record mar) {consumer with normPremises := [⟨n.id,extra.key⟩]}).toOption.isNone

-- Repartition preserves all declarations. Splitting a producer while
-- forgetting a membership instead changes the result.
private def firstPart := {base with additional := [], norms := [n]}
private def secondPart := {unmarked with primary := extra.key, additional := [], norms := [extra]}
#guard (assess [firstPart,secondPart] (record mar)
  {consumer with normPremises := [n,extra]}).toOption == some (.tTrue,.tTrue)
#guard (assess [firstPart,{secondPart with norms := []}] (record mar)
  {consumer with normPremises := [n,extra]}).toOption.isNone

private def audit : Except String Bool := do
  let laws := [pack [base,other,attack,consumer]]
  let out ← Application.evaluate laws (record mar)
  let norms ← (← out.getObjVal? "norms").getArr?
  let some first := norms[0]? | throw "missing norm"
  let paths ← (← first.getObjVal? "grounds").getArr?
  let some path := paths[0]? | throw "missing source"
  let catalog ← Ports.exportRegistry laws
  return (← first.getObjVal? "id") == .str n.id.name && paths.size == 2 &&
    (← first.getObjVal? "conflicts") == toJson [opposite.id.name] &&
    (← first.getObjVal? "pleadingClosure") == .str "true" &&
    (← path.getObjVal? "pleadingClosure") == .str "false" &&
    (← path.getObjVal? "sha256") == .str base.source.sha256 &&
    (catalog.compress.splitOn "normPremises").length == 2

#guard audit.toOption == some true

-- Validate declarations even where the attacker or target is inactive.
private def accepts (target : String) (kind : Defeat) (reason : OverrideReason) (rank : NormRank) :=
  (checkedRules [pack [base,{attack with rank, overrides := [⟨target,kind,reason⟩]}]]).isOk
#guard (checkedRules [pack [{base with id := "\u3000"}]]).toOption.isNone
#guard !(accepts "absent" .exclude .lexSpecialis .statute)
#guard !(accepts attack.id .exclude .lexSpecialis .statute)
#guard !(accepts base.id .exclude .lexSuperior .statute)
#guard accepts base.id .exclude .lexSuperior .constitution
#guard !(accepts base.id .invalidate .lexSuperior .statute)
#guard !(accepts base.id .invalidate .lexSpecialis .contract)
#guard !(accepts base.id .exclude .lexSpecialis .contract)
#guard accepts base.id .exclude .lexSpecialis .statute
#guard !(accepts base.id .exclude .notwithstandingClause .contract)
#guard (assess [base,{attack with
  source := prior.source
  overrides := [⟨"absent",.exclude,.lexSpecialis⟩]}]).toOption.isNone
#guard (assess [prior,attack]).toOption == some (.tUnknown,.tUnknown)
#guard (assess [base,attack] (record mar) consumer [attack.id,consumer.id]).toOption ==
  some (.tFalse,.tFalse)
#guard (Ports.exportRegistry [pack [base,{attack with
  overrides := [⟨base.id,.exclude,.lexSuperior⟩]}]]).toOption.isNone

-- A reason is a claim made by the declarations. Its necessary conditions
-- must hold even for an inactive text. Its converse is never generated.
private def byReason (why : OverrideReason) (src dst : StatutoryRule) :=
  checkedRules [pack [dst,{src with overrides := [⟨dst.id,.exclude,why⟩]}]]
private def newer := {attack with source := {attack.source with id := "new",startDate := feb}}
private def weaker := {base with mandatory := false}
#guard !(byReason .lexPosterior attack base).isOk
#guard !(byReason .lexPosterior attack current).isOk
#guard !(byReason .lexPosterior {newer with rank := .constitution} base).isOk
#guard (byReason .lexPosterior newer base).isOk
#guard !(byReason .lexSpecialis {newer with rank := .constitution} base).isOk
#guard (byReason .lexSpecialis newer base).isOk
#guard !(byReason .mandatoryProvision {attack with mandatory := false} weaker).isOk
#guard !(byReason .mandatoryProvision attack base).isOk
#guard (byReason .mandatoryProvision attack weaker).isOk
#guard !(byReason .mandatoryProvision {attack with rank := .contract} weaker).isOk
#guard (Ports.exportRegistry [pack [base,{attack with
  overrides := [⟨base.id,.invalidate,.lexPosterior⟩]}]]).toOption.isNone
#guard ((checkedRules [pack [base,{newer with overrides := []}]]).toOption.map
  (fun rules => rules.all (·.overrides.isEmpty))) == some true

-- A delegated determination may satisfy one element of an exception
-- declared by the higher rule. It cannot bypass the other element or
-- affect the validity of the delegating rule.
private def criterion := {unmarked with
  id := "criterion", primary := .institution "class" [], additional := []
  rank := .presidentialDecree, delegatedFrom := some ⟨base.id,"classes","scope"⟩}
private def scope (key : String) := {base with
  authorizes := ["classes"]
  exc := some (.both (.supportedBy criterion.id criterion.primary) (.fact key "fixture"))}
private def validity := {consumer with pre := .normValid base.id, normPremises := []}
#guard (assess [scope "yes",criterion] (record mar) validity).toOption == some (.tFalse,.tTrue)
#guard (assess [scope "no",criterion] (record mar) validity).toOption == some (.tTrue,.tTrue)
#guard (assess [scope "yes",{criterion with pre := .fact "unknown" "fixture"}] (record mar)
  validity).toOption == some (.tUnknown,.tTrue)
#guard (checkedRules [pack [scope "no",{criterion with
  overrides := [⟨base.id,.exclude,.lexSpecialis⟩]}]]).toOption.isNone

-- Check every edition, including declarations not selected on this day.
private def delegated (grant child : StatutoryRule) : Bool :=
  (checkedRules [pack [grant,child]]).isOk
#guard delegated (scope "yes") criterion
#guard delegated (scope "yes") {criterion with rank := .ministerialRule}
#guard !(delegated (scope "yes") {criterion with delegatedFrom := none})
#guard !(delegated (scope "yes") {criterion with rank := .ministerialRule, delegatedFrom := none})
#guard !(delegated (scope "yes") {criterion with rank := .statute})
#guard !(delegated (scope "yes") {criterion with rank := .constitution})
#guard !(delegated base criterion)
#guard !(delegated (scope "yes") {criterion with delegatedFrom := some ⟨"missing","classes","test"⟩})
#guard !(delegated (scope "yes") {criterion with
  source := prior.source
  delegatedFrom := some ⟨base.id,"classes","\u3000"⟩})
#guard !(delegated {base with authorizes := [" "]} {criterion with
  delegatedFrom := some ⟨base.id," ","test"⟩})

example (p : StatutePackage) (c : Case) (k : Nat) :
    buildProgram [p] c = buildProgram (Repartition.splitAt p k) c := by
  simpa using (Repartition.split [] [] p k).build c

end LexKernel.NormTests
