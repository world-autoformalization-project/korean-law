import LexKernel.Application.Evaluate
import LexKernel.Semantics.StatutoryArguments

namespace LexKernel.LegalAssessmentTests
open Lean Ports Semantics

private def priority := Slot.legal "priority" "특별규정 적용"
private def question := ConditionExpr.slot priority
private def factual : Slot := ⟨"proof","통지","A",.highProbability⟩
private def original (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  title := id
  source := ⟨"fixture","1",⟨2026,1,1⟩,none,"hash"⟩
  proponent := "A"
  pre := pre
  primary := .institution id []

private def twoUses := {original "two" question with exc := some (.neg question)}
#guard twoUses.slotSites.map (·.branch) == [.preconditions,.exceptions]
#guard twoUses.slotSites.map (·.slotId) == [priority.id,priority.id]
#guard twoUses.slotSites.all (fun s => s.rule.id == "two" && s.question.proofPolicy.isNone)

private def general := {original "general" (.neg question) with outputs := [("amount",.const 3)]}
private def special := original "special" question
private def inherited := original "path" (.supportedBy special.id special.primary)
private def guardRule := original "guard" (.guarded [priority.id] question (.fact "summary" "요약"))
private def past := {special with establishedAt := some "filing"}
private def law (rules : List StatutoryRule) : StatutePackage where
  lawPath := "test"
  title := "test"
  statuteId := "test"
  rules := rules

private def record : Case where
  timeline := ⟨⟨2026,1,3⟩,fun k => if k == "filing" then some ⟨2026,1,1⟩ else none⟩
  fact k := if k == "summary" then some (.flag true) else none
  slot _ := none

private def answered (b : Bool) : Case :=
  {record with assessment := fun k => if k == priority.id then some ⟨b,"범위","적용 대상 검토"⟩ else none}

private def date (day : Nat) (k : String) : Option Date :=
  if k == priority.id then some ⟨2026,1,day⟩ else none

private def read (c : Case) (rs : List StatutoryRule) (inputs : List InputConstraint := []) :
    Option (List (List Truth3)) := do
  let p ← (buildProgram [{law rs with inputs}] c).toOption
  let d := p.historyDecision c
  return (List.range rs.length).map fun i =>
    [d.epistemic.ruleTruth i,d.adjudicative.ruleTruth i,d.closure.ruleTruth i]

private def yes := [Truth3.tTrue,.tTrue,.tTrue]
private def no := [Truth3.tFalse,.tFalse,.tFalse]
private def waiting := [Truth3.tUnknown,.tUnknown,.tUnknown]

#guard read record [general,special,inherited] == some [waiting,waiting,waiting]
#guard read (answered true) [general,special,inherited] == some [no,yes,yes]
#guard read (answered false) [general,special,inherited] == some [yes,no,no]
#guard read {answered true with disclosed := date 4} [general,special] == some [waiting,waiting]
#guard read {answered true with evidenceFrom := date 4} [general,special] == some [waiting,waiting]
#guard read {answered false with evidenceFrom := date 2} [general,past] == some [yes,waiting]
#guard read {answered false with evidenceFrom := date 1,disclosed := date 3} [past] == some [no]

-- The same answer is visible today but cannot decide either polarity
-- of yesterday's exercise if the hearing did not yet apply. A late
-- disclosure of an earlier hearing leaves that exercise reviewable.
private def request := original "request" (.fact "summary" "request")
private def inputs : List InputConstraint := [.assessmentContext priority.id "summary"]
private def hearingCase (positive : Bool) (onset : Nat) : Case :=
  let flag := fun (k : String) n => if k == "summary" then some (Date.mk 2026 1 n) else none
  {answered positive with evidenceFrom := (flag · onset),disclosed := (flag · 3)}
private def hearing (positive : Bool) (onset : Nat) :=
  let opposite := {general with establishedAt := some "filing"}
  read (hearingCase positive onset) [past,opposite,{special with id := "today"},request] inputs

#guard hearing true 2 == some [waiting,waiting,yes,yes]
#guard hearing false 2 == some [waiting,waiting,no,yes]
#guard hearing true 1 == some [yes,no,yes,yes]
#guard hearing false 1 == some [no,yes,no,yes]

private def flagReader (q : ConditionExpr) :=
  (checkedRules [{law [special,{request with pre := q}] with inputs}]).toOption.isSome
#guard flagReader request.pre
#guard !flagReader (.fact "summary" "request" (some .highProbability))
#guard !flagReader (.fact "summary" "request" none (some "A"))
#guard !flagReader (.fact "summary" "request" none none (some .constitutive))
#guard !flagReader (.fact "summary" "request" none none none .fromRecord)

#guard (buildProgram [law [special,guardRule]] record).toOption.isNone
private def hidden : Except String Bool := do
  let raw := {answered true with disclosed := date 4}
  let p ← buildProgram [law [special]] raw
  return (p.decideCase raw).closure.ruleTruth 0 == .tUnknown &&
    p.openSlots raw == [priority.id] && (← p.analyze raw 0) == (← p.analyze record 0)

#guard hidden.toOption == some true

-- A missing legal answer remains open through either path.
private def exception (id : String) (e : ConditionExpr) :=
  {original id (.fact "summary" "요약") with exc := some e}
private def exceptions := [special,exception "direct" question,exception "via" (.judgment special.primary)]
#guard read {record with procedure := .openRecord} exceptions == some [waiting,waiting,waiting]
#guard read record exceptions == some [waiting,waiting,waiting]
#guard read (answered false) exceptions == some [no,yes,yes]
#guard read (answered true) exceptions == some [yes,no,no]

private def unpleaded := ConditionExpr.slot factual
private def mixedExceptions := [
  exception "neg" (.neg question),
  exception "any" (.either unpleaded question),
  exception "both" (.both unpleaded question),
  exception "dead" (.either unpleaded (.both (.neg (.fact "summary" "요약")) question)),
  exception "law" (.both (.fact "summary" "요약") question)]
private def defaulted := [Truth3.tUnknown,.tUnknown,.tTrue]
#guard read record mixedExceptions == some [waiting,waiting,defaulted,defaulted,waiting]
#guard read {record with procedure := .openRecord} mixedExceptions ==
  some [waiting,waiting,waiting,waiting,waiting]
#guard read {answered false with disclosed := date 4} exceptions == some [waiting,waiting,waiting]

-- Moving a factual issue to a producer's premise changes which party must
-- introduce it. Matching norm identifiers cannot erase that change.
private def closurePaths :=
  let e := ConditionExpr.both unpleaded question
  let r := original "aux" e
  [r,exception "inline" e,exception "linked" (.supportedBy r.id r.primary)]
#guard read record closurePaths == some [waiting,defaulted,waiting]
#guard read (answered true) closurePaths == some [waiting,defaulted,waiting]
#guard read {record with procedure := .openRecord} closurePaths == some [waiting,waiting,waiting]

#guard condition question == node "legalAssessment" [.str "priority",.str "특별규정 적용"]
#guard (checkSlotSchema [priority,.legal "priority" "다른 문구"]).toOption.isNone
#guard (checkSlotSchema [priority,.legal "empty" "\u200b"]).toOption.isNone
#guard (checkSharedObservations [general,{special with pre := .slot (.proof {factual with id := priority.id})}]).toOption.isNone
#guard (read {record with slot := fun _ => some (.unproven "A" .highProbability), disclosed := date 4} [general]).isNone
#guard (read {record with assessment := fun _ => some ⟨true," ","x"⟩} [general]).isNone

-- Check structural errors in the raw record even when the answer is not yet disclosed.
#guard (Application.evaluate [law [general]]
  {record with slot := fun _ => some (.unproven "A" .highProbability), disclosed := date 4}).toOption.isNone
#guard (Application.evaluate [law [general]]
  {record with assessment := fun _ => some ⟨true," ","later"⟩, disclosed := date 4}).toOption.isNone

private def submit (v : Json) (key := "priority") (day := "2026-01-03") : Except String Case := do
  let j := Json.mkObj [("timeline",.mkObj [("asOf",.str "2026-01-03"),
      ("disclosed",.mkObj [(key,.str day)])]),("facts",.mkObj []),("slotInputs",.mkObj [(key,v)])]
  checkEvidenceKeys (ObservationKeys.ofRules [general,original "other" (.slot factual)]) j
  parseCase j

private def answer := Json.mkObj [("kind",.str "assessment"),("value",.bool false),
  ("basis",.str "범위"),("reason",.str "적용 대상 검토")]
#guard ((submit answer).toOption.map (·.legalTruth priority.id)) == some .tFalse
#guard ((submit answer "priority" "2026-01-04").toOption.bind (·.assessment priority.id)).isNone
#guard (submit answer factual.id).toOption.isNone
#guard (submit answer "missing").toOption.isNone
#guard [Json.null,.bool true,.mkObj [("kind",.str "assessment")],
    .mkObj [("kind",.str "proved"),("std",.str "primaFacie")],
    .mkObj [("kind",.str "disproved"),("std",.str "highProbability")],
    .mkObj [("kind",.str "unproven"),("std",.str "primaFacie"),("burdenBearer",.str "A")],
    answer.setObjVal! "std" (.str "primaFacie"),answer.setObjVal! "basis" (.str "　"),
    answer.setObjVal! "reason" (.str "\u200b"),answer.setObjVal! "value" (.str "true"),
    answer.setObjVal! "sourceTier" (.str "statutoryText")].all fun v =>
      (submit v "priority" "2026-01-04").toOption.isNone

private def withheld := Json.mkObj [("timeline",.mkObj [("asOf",.str "2026-01-03")]),
  ("facts",.mkObj []),("slotInputs",.mkObj [(priority.id,.str "undecided")])]
#guard (checkEvidenceKeys (ObservationKeys.ofRules [general]) withheld).toOption.isSome
#guard (parseCase withheld).toOption.any fun c => read c [general] == some [waiting]

private def dispute : Justification.Dispute := {
  arguments := [{
    id := "extra",inference := "scope",conclusion := .institution "extra" [],
    evidenceReferences := [.slot priority.id]}]
  attacks := []
  burdens := [⟨⟨"basis","stage"⟩,.slot priority.id,"A",some .primaFacie⟩] }
#guard (StatutoryArguments.resolveCase [law [special]] record ⟨"basis","stage"⟩ dispute).toOption.isNone

private def audit (c : Case) := Application.evaluate [law [general,special,inherited]] c
private def direct := (audit (answered false)).toOption
#guard ((audit {answered true with disclosed := date 4}).toOption == (audit record).toOption)
#guard direct.any fun j => optional (optional (optional (optional (optional j "rules")
  "general") "computedValues") "amount") "value" == toJson 3
#guard (audit record).toOption.any fun j =>
  optional (optional (optional j "rules") "general") "computedValues" == .mkObj []
#guard direct.any fun j => optional (optional (optional j "rules") "path") "slotDependencies" ==
  toJson ["priority"]

private def children (j : Json) (field : String) : List Json :=
  ((optional j field).getArr?.toOption.getD #[]).toList

-- An expired source can still supply the text used by an adaptation.
-- Its own rule stays unselected and confers no independent support.
private def adaptedQuestion := Id.run do
  let base := original "base" (.both (.clause "ground" (.fact "f" "filing")) question)
  let base := {base with source := {base.source with id := "former", endDate := some ⟨2026,1,2⟩}}
  let adapter := {original "adapter" (.fact "g" "substitute") with
    mutatis := some ⟨"base","borrowed","ground",none⟩}
  let laws := [law [base],{law [adapter] with statuteId := "other",lawPath := "another"}]
  return Application.evaluate laws record [] none none
    (some {rule := "borrowed",slots := ["priority"],explicit := none,undecided := []})

private def citesBothEditions := adaptedQuestion.toOption.any fun j =>
  let paths := (children j "judgments").flatMap (children · "paths")
  let cites := paths.any fun path => optional path "inferenceRule" == .str "borrowed" &&
    optional path "sourceReferences" == toJson ["fixture","former"]
  match (children (optional j "slotAnalysis") "slots").flatMap (children · "declarations") with
  | [past,adaptation] =>
    cites && optional past "statuteId" == .str "test" && optional past "selected" == .bool false &&
      optional adaptation "statuteId" == .str "other" && optional adaptation "selected" == .bool true &&
      optional adaptation "derivedFrom" == .str "base"
  | _ => false

#guard citesBothEditions

private def references (j : Json) :=
  ((children j "judgments").flatMap (children · "paths")).flatMap (children · "evidenceReferences")

-- The path must not cite an answer that the exercise could not read.
#guard (Application.evaluate [{law [past,request] with inputs}] (hearingCase true 2)).toOption.any fun j =>
  (references j).any fun e =>
    let a := optional e "reference"
    optional a "kind" == .str "assessment" && optional a "present" == .bool false &&
      optional a "epistemic" == .str "unknown" && (a.getObjVal? "reason").toOption.isNone

#guard direct.any fun j => (references j).any fun e =>
  let a := optional e "reference"
  optional e "negative" == .bool true && optional a "kind" == .str "assessment" &&
    optional a "value" == .bool false && optional a "basis" == .str "범위" &&
    optional a "reason" == .str "적용 대상 검토" && (a.getObjVal? "party").toOption.isNone &&
    (a.getObjVal? "requiredStandard").toOption.isNone

#guard (Application.evaluate [law [past]] {answered false with evidenceFrom := date 2}).toOption.any fun j =>
  (references j).any fun e =>
    let a := optional e "reference"
    optional a "present" == .bool false && (a.getObjVal? "reason").toOption.isNone

private def analysis := Application.evaluate [law [special,inherited]] record [] (some "path") none
  (some {rule := "path",slots := ["priority"],explicit := none,undecided := []})
#guard analysis.toOption.any fun j =>
  let a := optional j "slotAnalysis"
  let s := optional j "sensitivity"
  optional s "critical" == toJson ["priority"] && (s.getObjVal? "assumedStandard").toOption.isNone &&
    (a.getObjVal? "assumedStandard").toOption.isNone && optional a "accepted" == toJson 2

private def mixed := Application.evaluate [law [original "both" (.both question (.slot factual))]]
  record [] none none (some {rule := "both",slots := ["proof","priority"],explicit := none,undecided := []})
private def checkedColumns := mixed.toOption.any fun j =>
  let a := optional j "slotAnalysis"
  match children a "slots" with
  | [p,l] =>
    optional p "assumedStandard" == .str "beyondReasonableDoubt" && optional l "kind" == .str "assessment" &&
    (l.getObjVal? "requiredStandard").toOption.isNone && optional a "accepted" == toJson 4
  | _ => false

#guard checkedColumns

namespace Burden

private def failure : EpistemicStatus String := EpistemicStatus.unproven "$opponent" .highProbability
#guard failure.evalAdjudicative none none "A" .preconditions false none == .tUnknown
#guard FactFallback.assess .leaveOpen failure none none none "A" false == .tUnknown
#guard FactFallback.assess .fromRecord failure none none none "A" false == .tTrue
#guard FactFallback.assess .leaveOpen failure none (some "A") none "A" false == .tFalse
#guard (EpistemicStatus.proved .primaFacie).evalAdjudicative
  (some .highProbability) none "A" .preconditions false none == .tUnknown

private def test (x : ConditionExpr) := original "test" (.both x (.neg x))
private def opposing := ConditionExpr.slot (.proof {factual with bearer := "B"})
private def submitted := {record with slot := fun _ => some failure}
private def risks (c : Case) (r : StatutoryRule) := do
  let result ← (Application.evaluate [law [r]] c).toOption
  let [path] := (children result "judgments").flatMap (children · "paths") | none
  return (children path "oppositeBurdenPolarities").map (fun v => optional v "key")

-- A procedural default can settle both occurrences of X in favor of A.
-- The evidence layer remains unknown on that same record.
#guard read submitted [test opposing] == some [[.tUnknown,.tTrue,.tTrue]]
#guard risks submitted (test opposing) == some [.str "proof"]
#guard risks submitted {original "test" opposing with exc := some opposing} == some [.str "proof"]
#guard risks submitted (original "test" (.guarded [] opposing (.neg opposing))) == some []
#guard risks record (test opposing) == some []
#guard risks {record with slot := fun _ => some (.proved .highProbability)} (test opposing) == some []
#guard risks record (test question) == some []

private def reported := {record with fact := fun _ => some (.evidence failure)}
#guard risks reported (test (.fact "f" "observation" none none none .fromRecord)) == some [.str "f"]
#guard risks reported (test (.fact "f" "observation")) == some []

-- Even an unchecked program cannot take a statutory effect as evidence.
example (_effect : Attribution) : Case := by
  fail_if_success exact {record with fact := fun _ => some (.evidence _effect)}
  fail_if_success exact {record with slot := fun _ => some _effect}
  exact record

private def submittedAs (e : EpistemicStatus String) (asSlot future : Bool) : Bool :=
  let k := if asSlot then factual.id else "f"
  let c := {record with
    fact := fun x => if !asSlot && x == k then some (.evidence e) else none
    slot := fun x => if asSlot && x == k then some e else none
    disclosed := fun x => if future && x == k then some ⟨2026,1,4⟩ else none}
  let r := original "evidence" (if asSlot then .slot factual else .fact k "report")
  (buildProgram [law [r]] c).toOption.isSome

#guard [true,false].all fun s => [true,false].all fun later =>
  submittedAs (.proved .highProbability) s later &&
  submittedAs (.disproved .highProbability) s later &&
  submittedAs (.unproven "A" .highProbability) s later &&
  !submittedAs (.unproven " " .highProbability) s later

-- All four legal roles have one direction at each polarity. A reported
-- opponent cannot change the risk that the declaration assigns.
example (role : PropositionRole) (negative : Bool) :
    FactFallback.assess .leaveOpen failure none none (some role) "A" negative =
      (if (role == .constitutive) == negative then Truth3.tTrue else .tFalse) := by
  cases role <;> cases negative <;> rfl

#guard risks reported (test (.fact "f" "observation" none none (some .obstructive))) ==
  some [.str "f"]
#guard (checkedRules [law [test (.fact "f" "observation" none
  (some "$proponent") (some .obstructive))]]).toOption.isNone

end Burden

namespace Choice

-- There are exactly two procedures in this example. One asserted fact
-- records whether the office chose at all. A second distinguishes them.
private def action (k : String) : ActionTerm := {id := k}
private def grant (k : String) := {original ("grant." ++ k) (.fact "delegated" "권한 부여") with
  primary := .position (.power "board" "party" (action k))}
private def allowed (k : String) := {original ("allowed." ++ k) (.both (.slot factual) question) with
  primary := .position (.privilege "board" "party" (action k))}
private def choose (k : String) :=
  let a := ConditionExpr.fact "first" "두 절차 중 첫째를 선택"
  let method := if k == "a" then a else a.neg
  let occurrence := ConditionExpr.both (.fact "chose" "두 절차 중 하나를 선택") method
  let g := grant k
  {original ("decision." ++ k) (.both (.supportedBy g.id g.primary) occurrence) with
    exerciseAt := some "filing", references := [g.id]}

private def exercise (permitted empowered : Bool) (chose first : Option Bool) :=
  let c := {answered permitted with
    slot := fun k => if k == factual.id then some (.proved .highProbability) else none
    fact := fun k => (match k with
      | "delegated" => some empowered
      | "chose" => chose
      | "first" => first
      | _ => none).map Fact.flag}
  read c [grant "a", grant "b", allowed "a", allowed "b", choose "a", choose "b"]

#guard exercise true true none none == some [yes,yes,yes,yes,waiting,waiting]
#guard exercise true true (some false) none == some [yes,yes,yes,yes,no,no]
#guard exercise true true (some true) (some true) == some [yes,yes,yes,yes,yes,no]
#guard exercise true true (some true) (some false) == some [yes,yes,yes,yes,no,yes]
#guard exercise true false (some true) (some true) == some [no,no,yes,yes,no,no]
-- This synthetic system does not make a breach a ground of nullity.
#guard exercise false true (some true) (some true) == some [yes,yes,no,no,yes,no]
end Choice

end LexKernel.LegalAssessmentTests
