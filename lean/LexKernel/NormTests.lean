import LexKernel.Application.Evaluate
import LexKernel.Semantics.Decomposition
import LexKernel.Semantics.Specialize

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

namespace Specialization
open Grounding

private def sig : Signature := ⟨"performed",[⟨"task",.action⟩],by decide⟩
private def req : ProfileInput := ⟨"example","S",[⟨"task",.action,"X"⟩]⟩
private def claim : Position := .claim "P" "Q" {
  id := "pay", qualifiers := [("source","task")], scopes := [⟨"office","task",true,none⟩] }
private def bound := claim.mapAction (bindAction req.scope req.bindings)
private def payment (p : Position) : NormRef := ⟨⟨"payment"⟩,.position p⟩

private def applyBinding (law : StatutePackage) (c := record mar) := do
  let binding ← req.certify [⟨req.profile,[sig]⟩]
  specialize (some binding) [law] c

-- The producer states the claim only. The norm and its reader may use
-- either perspective, also when the adapter assigns the norm.
private def reading (byDuty readDuty : Bool) (adapted := false) : Except String Bool := do
  let view := fun (p : Position) b => payment (if b then p.correlative else p)
  let maker := {base with primary := .position claim, additional := [sig.template]
                          norms := if adapted then [] else [view claim byDuty]}
  let call := {adapt with adaptedNorms := [view claim byDuty]}
  let reader := {consumer with normPremises := [view claim readDuty]}
  let rules := [maker,reader] ++ if adapted then [call] else []
  let law := pack rules
  let _ ← checkedRules [law]
  let (laws,c) ← applyBinding law
  let p ← buildProgram laws c
  let some src := p.rules.find? (·.id == (if adapted then "adapted" else maker.id)) | throw "source"
  let some dst := p.rules.find? (·.id == reader.id) | throw "reader"
  return src.primary == .position bound && src.norms == [view bound byDuty] &&
    dst.normPremises == [view bound readDuty] && p.primarySupport (p.decideCase c).closure dst == .tTrue

#guard (reading false false).toOption == some true
#guard (reading true false).toOption == some true
#guard (reading false true).toOption == some true
#guard (reading true true).toOption == some true
#guard (reading true false true).toOption == some true

-- A registered premise admits a correlative stipulation. A literal
-- context with the same spelling and a role label remain fixed.
private def stipulated : Except String Bool := do
  let literal : Position := .power "task" "Q" {id := "issue",scopes := [⟨"office","task",false,none⟩]}
  let rule := {consumer with
    normPremises := [], additional := [sig.template,.position literal]
    pre := .judgment (.position claim)}
  let law := {pack [rule] with stipulable := [.position claim]}
  let (laws,c) ← applyBinding law {record mar with stipulations := [(.position claim.correlative,.tTrue)]}
  let p ← buildProgram laws c
  let [r] := p.rules | throw "missing reader"
  return c.stipulations == [(.position bound.correlative,.tTrue)] &&
    r.additional.contains (.position literal) && (positionParts bound).2.2.2.qualifiers == [("source","task")] &&
    p.primarySupport (p.decideCase c).closure r == .tTrue
#guard stipulated.toOption == some true

-- An obligation may name the other side of the performance result, even
-- if only one orientation is visible among the exercise's conclusions.
private def eventViews : Except String Bool := do
  let action := ActionTerm.mk "accept" false [] [⟨"office","task",true,none⟩]
  let grant := {base with norms := [], additional := [sig.template]
                          primary := .position (.power "P" "Q" action)}
  let result : Position := .immunity "P" "Q" action
  let breached : Position := .claim "P" "Q" action
  let exercise := {unmarked with
    exerciseAt := some "act", pre := .supportedBy grant.id grant.primary
    primary := .position result, additional := []}
  let spec : ObligationSpec := {
    duty := claim.correlative, objectId := "fixed", jurisdiction := "J"
    performances := [⟨exercise.id,.position result.correlative⟩]
    violation := some (other.id,.position breached.correlative)}
  let debt := {consumer with primary := .position claim, normPremises := [], obligation := some spec}
  let attack := {other with primary := .position breached, norms := [], rebuts := [.position claim.correlative], pre := no.pre}
  let law := pack [grant,exercise,debt,attack]
  let _ ← checkedRules [law]
  let (laws,_) ← applyBinding law
  let [g,e,d,a] ← checkedRules laws | throw "missing path"
  let some ob := d.obligation | throw "missing obligation"
  let [event] := ob.performances | throw "missing event"
  let boundResult := result.mapAction (bindAction req.scope req.bindings)
  return g.primary == .position (.power "P" "Q" (bindAction req.scope req.bindings action)) &&
    e.primary == .position boundResult && d.primary == .position bound &&
    a.rebuts == [.position bound.correlative] && ob.duty == bound.correlative &&
    event.result == .position boundResult.correlative && ob.objectId == "fixed" &&
    ob.violation == some (other.id,.position (breached.mapAction (bindAction req.scope req.bindings)).correlative)
#guard eventViews.toOption == some true

end Specialization

end LexKernel.NormTests
