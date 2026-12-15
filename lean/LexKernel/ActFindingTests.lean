import LexKernel.Application.Evaluate
import LexKernel.Semantics.Observation
import LexKernel.NormativeIR.Grounding

/-! Synthetic acts. None of the fixtures assert a rule of enacted law. -/
namespace LexKernel.ActFindingTests
open Application Lean Ports

private def cureCondition := "보완 \"A\"\n기한"
private def pending : Judgment := .validity "first" (.pendingVoid cureCondition)
private def multiple : List Judgment := [.institution "context" [], pending, .validity "second" .valid]
private def shown : Json := .mkObj (conclusionFields multiple)
#guard validityTag .valid == "valid" && validityTag .void == "void"
#guard validityTag (.pendingVoid cureCondition) == "pendingVoid " ++ (Json.str cureCondition).compress
#guard optional shown "validity" == .str ("LexKernel.LegalValidity." ++ validityTag (.pendingVoid cureCondition))
#guard optional shown "effect" == .null && optional shown "conclusions" == toJson (multiple.map judgment)

/-- The exercise model retains its original K₃ result at every record
    cutoff, including unknown dates and later disclosures. -/
theorem exercise_preserved (e : InstitutionalAct) (atDate : Date) (h : e.basis = .exercise) :
    e.valid atDate = e.operative atDate ∧
    e.valid atDate = (if e.knownFrom.any (atDate.lt ·) then .tFalse else
      k3And [e.power,e.exercise,e.formalities,optBoolToTruth3 (e.occurred.map (·.le atDate))]) := by
  simp only [InstitutionalAct.valid,InstitutionalAct.operative,h,InstitutionalAct.authorizedExercise,
    InstitutionalAct.existsAt]
  refine ⟨trivial,?_⟩
  generalize optBoolToTruth3 _ = occurs
  split
  · cases e.power <;> cases e.formalities <;> rfl
  · cases e.power <;> cases e.exercise <;> cases e.formalities <;> cases occurs <;> rfl

private def day : Date := ⟨2026,3,1⟩
private def query : StateQuery := ⟨day,day,"A","contract","J"⟩
private def observed : InstitutionalAct where
  scope := ⟨["A","B"],"contract","J",some day,none⟩
  occurred := some day
  power := .tFalse
  exercise := .tTrue
  lawful := .tFalse

private def continuing := {observed with basis := .assessed day .tTrue .tTrue}
private def suspended := {continuing with basis := .assessed day .tTrue .tFalse}

/-- Same defect and same validity. Forgetting operation loses the answer
    even without any update of the record. -/
theorem unlawful_but_recognized :
    continuing.lawful = .tFalse ∧ continuing.existsAt day = .tTrue ∧
    continuing.authorizedExercise day = .tFalse ∧ continuing.valid day = .tTrue ∧
    suspended.valid day = continuing.valid day ∧
    continuing.effective query = .tTrue ∧ suspended.effective query = .tFalse ∧
    observed.effective query = .tFalse := by decide

theorem validity_cannot_predict_operation :
    ¬ Observation.Equivalent (fun a : InstitutionalAct => a.effective query)
      (fun a (_ : Unit) => some a) continuing suspended := by
  intro h
  exact (by decide : continuing.effective query ≠ suspended.effective query)
    (Observation.present _ _ h)

private def valid := Judgment.validity "contract" .valid
private def revoke := Judgment.revocationPower "contract" "A" "B"
private def denied := Judgment.finding "contract" (.opposability "buyer") false
private def live := Judgment.finding "contract" (.operativeness "delivery") true

theorem validity_and_revocation_coexist :
    valid.conflicts revoke = false ∧ valid.conflicts denied = false ∧
    Judgment.firstValidity [revoke,denied,live] = none ∧
    Judgment.firstValidity [revoke,denied,live,valid] = some .valid := by decide

/-- Ordinary predicates do not have built-in polarity. The signed key
    keeps the subject and issue intact under lowering and party binding. -/
theorem contrary_only_on_the_same_issue (a b : String) (q r : ActQuestion) :
    (Judgment.finding a q true).conflicts (.finding b r false) = true ↔
      a = b ∧ q = r := by
  simp [Judgment.conflicts]

theorem distinct_lowered_keys (a b : String) (q r : ActQuestion) (u v : Bool) :
    (Judgment.finding a q u).ir = (Judgment.finding b r v).ir ↔
      a = b ∧ q = r ∧ u = v := by
  rw [Judgment.ir_eq_iff]
  simp [Judgment.canonical]

theorem validity_condition_identity (a b x y : String) :
    (Judgment.validity a (.pendingVoid x)).ir = (Judgment.validity b (.pendingVoid y)).ir ↔
      a = b ∧ x = y := by
  rw [Judgment.ir_eq_iff]
  simp [Judgment.canonical]

example : bindEffects (fun _ => "C") [denied,.finding "contract" (.enforceability "buyer") true] =
    [.finding "contract" (.opposability "C") false,.finding "contract" (.enforceability "buyer") true] := rfl

private def base : StatutoryRule where
  id := "conclude"
  title := "fixture"
  source := ⟨"source","fixture",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .fact "recorded" "recorded"
  primary := valid
  additional := [denied,.finding "contract" (.opposability "other") true,
    .finding "contract" (.enforceability "delivery") false,
    .finding "contract" (.lawfulness "notice") false,
    .finding "contract" (.reviewability "appeal") true,
    .finding "contract" (.invalidatingGround "defect") false]

private def grant := {base with
  id := "grant", primary := revoke, additional := []
  pre := .temporal (.dayLE .asOf (.fixed day))}

private def operation := {base with
  id := "operate", primary := live, additional := []
  pre := .both (.judgment valid) (.supportedBy base.id denied)
  scopedEffect := some ⟨["A","B"],"contract","J","start","start"⟩}

private def input (date : Date) : Case where
  timeline := ⟨date,fun k => if k == "start" then some day else none⟩
  fact := fun k => if k == "recorded" then some (.flag true) else none
  slot := fun _ => none

private def suite (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "test", title := "test", statuteId := "test", rules}]

private def groundOnly : Except String (Truth3 × Truth3) := do
  let key := ActQuestion.invalidatingGround "defect"
  let rule := {base with primary := .finding "contract" key false, additional := []}
  let p ← buildProgram (suite [rule]) (input day)
  let h := p.effectsAt (input day) .epistemic
  return (h.finding "contract" key,(observed.assess h "contract" "notice" "delivery").valid day)

#guard groundOnly.toOption == some (.tFalse,.tUnknown)

-- Evidence observed in tomorrow's record cannot decide today's query.
private def laterRecord : Except String (List Truth3) := do
  let c := input day.next
  let p ← buildProgram (suite [base,grant,operation]) c
  let a := observed.assess (p.effectsAt c .epistemic) "contract" "notice" "delivery"
  return [a.existsAt day,a.valid day,a.operative day,a.effective query,a.valid day.next]

#guard laterRecord.toOption == some [.tTrue,.tUnknown,.tUnknown,.tUnknown,.tTrue]

private def assess (date : Date) (extra : List StatutoryRule := []) : Except String (List Truth3) := do
  let c := input date
  let p ← buildProgram (suite ([base,grant,operation] ++ extra)) c
  let h := p.effectsAt c .epistemic
  let a := observed.assess h "contract" "notice" "delivery"
  let read := h.finding "contract"
  return [a.valid date, p.supportTruth h.result grant revoke, a.effective {query with knownAt := date},
    a.lawful, a.authorizedExercise date, read (.opposability "buyer"), read (.opposability "other"),
    read (.enforceability "delivery"), read (.reviewability "appeal"), read (.invalidatingGround "defect"),
    read (.invalidatingGround "other")]

#guard (assess day).toOption == some [.tTrue,.tTrue,.tTrue,.tFalse,.tFalse,.tFalse,.tTrue,
  .tFalse,.tTrue,.tFalse,.tUnknown]
#guard (assess day.next).toOption.map (·.take 3) == some [.tTrue,.tFalse,.tTrue]

-- An earlier exercise can rely on the then-live power. The same action
-- on the following day cannot. Both inquiries use the same record cutoff.
private def exercise (date : Date) : Except String (Truth3 × Truth3) := do
  let receipt : Grounding.Signature :=
    ⟨"received",[⟨"A",.party⟩,⟨"B",.party⟩,⟨"contract",.contract⟩],by decide⟩
  let used := {grant with
    id := "used", exerciseAt := some "receipt", primary := receipt.template
    pre := .both (.supportedBy grant.id revoke) (.fact "recorded" "recorded")}
  let c := {input day.next with timeline :=
    ⟨day.next,fun k => if k == "receipt" then some date else none⟩}
  let p ← buildProgram (suite [grant,used]) c
  let result := (p.historyDecision c).epistemic
  return (p.supportTruth result grant revoke,p.supportTruth result used used.primary)

#guard (exercise day).toOption == some (.tFalse,.tTrue)
#guard (exercise day.next).toOption == some (.tFalse,.tFalse)

private def challenge := {base with
  id := "challenge", primary := .institution "challenged" [], additional := [], rebuts := [denied]}

-- Removing support for a negative does not support the positive. It also
-- defeats the operation's named premise without touching the grant.
#guard (assess day [challenge]).toOption.map (·.take 6) ==
  some [.tTrue,.tTrue,.tUnknown,.tFalse,.tFalse,.tUnknown]

private def conflict := {base with
  id := "contrary", primary := .finding "contract" (.opposability "buyer") true, additional := []}
#guard (assess day [conflict]).toOption.map (·[5]?) == some (some .tUnknown)

-- A missing edition can support the contrary. An unrelated reader of
-- that contrary must not change the answer to either act question.
private def later := {conflict with
  source := {conflict.source with startDate := day.next}
  additional := [.validity "contract" .void]}
private def reader := {base with
  id := "reader", primary := .institution "other" [], additional := []
  pre := .both (.judgment later.primary) (.judgment (.validity "contract" .void))}

private def answers (extra : List StatutoryRule) : Option (Truth3 × Truth3) := do
  let xs ← (assess day extra).toOption
  return (← xs[0]?, ← xs[5]?)

#guard answers [] == some (.tTrue,.tFalse)
#guard answers [later] == some (.tUnknown,.tUnknown)
#guard answers [later,reader] == answers [later]
#guard answers [{later with closedHistory := true}] == answers []
#guard answers [{later with
  primary := .finding "contract" (.opposability "stranger") true
  additional := [.validity "different" .void]}] == answers []

#guard answers [{later with
  primary := .validity "contract" (.pendingVoid "approval")
  additional := []}] == answers []

-- Only the earlier edition answers these questions. Historical selection
-- must discover the opposing edition even if neither appears today.
private def pastAnswers : Option (Bool × Truth3 × Truth3) := do
  let earlier := {base with source := {base.source with endDate := some day.next}}
  let future := {later with source := {later.source with startDate := day.next.next}}
  let witness := {grant with
    primary := .institution "witness" [], establishedAt := some "start"}
  let c := input day.next
  let p ← (buildProgram (suite [earlier,witness,future]) c).toOption
  let thenDay ← (p.effectsAt c .epistemic).snapshot day
  let h := thenDay.program.effectsAt thenDay.input .epistemic
  return (p.keys.contains future.primary, (observed.assess h "contract" "notice" "delivery").valid day,
    h.finding "contract" (.opposability "buyer"))
#guard pastAnswers == some (false,.tUnknown,.tUnknown)

private def external (value : Option Truth3) : Option Truth3 := do
  let laws := (suite [base]).map fun p => {p with stipulable := [conflict.primary]}
  let c := {input day with stipulations := value.toList.map fun v => (conflict.primary,v)}
  let p ← (buildProgram laws c).toOption
  return (p.effectsAt c .epistemic).finding "contract" (.opposability "buyer")

#guard external none == some .tUnknown
#guard external (some .tFalse) == some .tFalse
#guard external (some .tTrue) == some .tUnknown

-- Report the declared gaps without inventing an active statutory path.
private def reportedOpposites : Except String Bool := do
  let j ← evaluate (suite [base,later]) (input day)
  let gaps ← (← j.getObjVal? "coverageGaps").getArr?
  let results ← (← j.getObjVal? "judgments").getArr?
  return gaps.size == 2 && later.claims.all fun k =>
    gaps.any (fun g => optional g "key" == judgment k &&
      optional g "excludedSourceVersions" == toJson [later.source.id]) &&
    results.any (fun r => optional r "key" == judgment k && optional r "paths" == .arr #[] &&
      optional r "pleadingClosure" == .str "unknown")
#guard reportedOpposites.toOption == some true

#guard (checkedRules (suite [{base with primary := .finding "contract" (.opposability " ") true}])).toOption.isNone

private def projection (who : String) : Except String (Bool × String) := do
  let q : EffectQuery := ⟨day,who,"contract","J"⟩
  let j ← evaluate (suite [base,grant,operation]) (input day) [] none (some q)
  let r ← (← j.getObjVal? "rules").getObjVal? operation.id
  let effect ← r.getObjVal? "scopedEffect"
  return (optional r "validity" == .null && optional effect "conclusion" == judgment live,
    ← string effect "applies")

#guard (projection "A").toOption == some (true,"true")
#guard (projection "buyer").toOption == some (true,"false")

end LexKernel.ActFindingTests
