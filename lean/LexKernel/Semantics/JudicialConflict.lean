import LexKernel.Semantics.CheckedResult
import LexKernel.Semantics.Composition

/-! One directed use of a scoped answer. A judgment and its producer's
    support are checked at issuance against the record available at query time. -/
namespace LexKernel.JudicialConflict
open Semantics

structure Issue where
  claimant : String
  opponent : String
  objectId : String
  jurisdiction : String
  reference : Date
  act : String
  question : ActQuestion
  deriving DecidableEq

def Issue.finding (i : Issue) (positive : Bool) := Judgment.finding i.act i.question positive

private def reserved (k : String) := k.startsWith "@judicial/"

def Issue.address (i : Issue) :=
  "@judicial/" ++ (Lean.toJson [i.claimant,i.opponent,i.objectId,i.jurisdiction,i.reference.iso,
    i.act,i.question.parts.1,i.question.parts.2]).compress

def Issue.premise (i : Issue) : ConditionExpr := .fact i.address "scoped judicial answer"

/-- External certification of scope, finality, recording and priority.
    Equal rank gives neither side priority. Dates never break a tie. -/
structure Ruling where
  producer : String
  issue : Issue
  affirmed : Bool
  issuedOn : Date
  finalOn : Date
  recorded : Date
  basis : String
  rank : Nat := 0

/-- A signed decision proposed for this issue, before reviewing its reach. -/
structure Candidate where
  producer : String
  issue : Issue
  affirmed : Bool
  issuedOn : Date
  recorded : Date
  basis : String

def Ruling.candidate (r : Ruling) : Candidate :=
  ⟨r.producer,r.issue,r.affirmed,r.issuedOn,r.recorded,r.basis⟩

structure Path where
  ruling : Ruling
  support : Truth3

structure Record where
  knownAt : Date
  history : Date → Option DutyDay

def Record.atIssue (day : Record) (r : Candidate) : Truth3 :=
  match day.history r.issuedOn with
  | some d => if d.input.timeline.asOf == r.issuedOn then
      d.support r.producer (r.issue.finding r.affirmed) else .tUnknown
  | none => .tUnknown

def Record.support (day : Record) (r : Ruling) := day.atIssue r.candidate

theorem supported_candidate (day : Record) (r : Candidate) (h : day.atIssue r = .tTrue) :
    ∃ d, day.history r.issuedOn = some d ∧ d.input.timeline.asOf = r.issuedOn ∧
      d.support r.producer (r.issue.finding r.affirmed) = .tTrue := by
  unfold Record.atIssue at h
  split at h
  · rename_i d found
    split at h
    · rename_i same
      exact ⟨d,found,eq_of_beq same,h⟩
    · contradiction
  · contradiction

theorem supported_at_issue (day : Record) (r : Ruling) (h : day.support r = .tTrue) :
    ∃ d, day.history r.issuedOn = some d ∧ d.input.timeline.asOf = r.issuedOn ∧
      d.support r.producer (r.issue.finding r.affirmed) = .tTrue :=
  supported_candidate day r.candidate h

def select (i : Issue) (day : Record) (entries : List Ruling) : List Path :=
  entries.filterMap fun r =>
    let now := day.knownAt
    if r.issue == i && r.issuedOn.le r.finalOn && r.finalOn.le now && r.recorded.le now then
      some ⟨r,day.support r⟩
    else none

theorem outside (i : Issue) (day : Record) (r : Ruling) (rs : List Ruling)
    (h : r.issue ≠ i) : select i day (r :: rs) = select i day rs := by
  simp [select,h]

theorem later_record (i : Issue) (day : Record) (r : Ruling) (rs : List Ruling)
    (h : day.knownAt.lt r.recorded = true) :
    select i day (r :: rs) = select i day rs := by
  have late : r.recorded.le day.knownAt = false := by
    simpa [Date.le,Date.lt] using h
  simp [select,late]

/-- Conflict among supported rulings is visible even after resolution. -/
def conflict (xs : List Path) :=
  (xs.any fun x => x.ruling.affirmed && x.support == .tTrue) &&
  (xs.any fun x => !x.ruling.affirmed && x.support == .tTrue)

private def wins (xs : List Path) (positive : Bool) :=
  xs.any fun x => x.ruling.affirmed == positive && x.support == .tTrue &&
    xs.all fun y => y.ruling.affirmed == positive || y.support == .tFalse ||
      y.ruling.rank < x.ruling.rank

def resolve (xs : List Path) : Truth3 :=
  match wins xs true, wins xs false with
  | true,false => .tTrue
  | false,true => .tFalse
  | _,_ => .tUnknown

theorem order_irrelevant {xs ys : List Path} (h : xs.Perm ys) :
    resolve xs = resolve ys := by
  have same (sign : Bool) : wins xs sign = wins ys sign := by
    apply Bool.eq_iff_iff.mpr
    simp only [wins,List.any_eq_true,Bool.and_eq_true,List.all_eq_true,h.mem_iff]
  simp only [resolve,same]

theorem selection (i : Issue) (day : Record) (rs : List Ruling) (x : Path)
    (h : x ∈ select i day rs) :
    x.ruling ∈ rs ∧ x.ruling.issue = i ∧ x.ruling.issuedOn.le x.ruling.finalOn ∧
    x.ruling.finalOn.le day.knownAt ∧
    x.ruling.recorded.le day.knownAt ∧
    x.support = day.support x.ruling := by
  obtain ⟨r,mem,hit⟩ := List.mem_filterMap.mp h
  dsimp only at hit
  split at hit
  · rename_i ok
    simp only [Bool.and_eq_true, beq_iff_eq] at ok
    cases hit
    exact ⟨mem,ok.1.1.1,ok.1.1.2,ok.1.2,ok.2,rfl⟩
  · contradiction

theorem declaration_order (i : Issue) (day : Record) {xs ys : List Ruling} (h : xs.Perm ys) :
    resolve (select i day xs) = resolve (select i day ys) :=
  order_irrelevant (h.filterMap _)

theorem tie (a b : Ruling) (yes : a.affirmed = true) (no : b.affirmed = false)
    (equal : a.rank = b.rank) :
    resolve [⟨a,.tTrue⟩,⟨b,.tTrue⟩] = .tUnknown := by
  simp [resolve,wins,yes,no,equal]

private def flag : Truth3 → Option Fact
  | .tTrue => some (.flag true)
  | .tFalse => some (.flag false)
  | .tUnknown => none

structure Reviewed (α : Type) (answer : α → Truth3) where
  issue : Issue
  paths : α
  input : Case
  consumer : Program
  layer : EvalLayer
  result : RefEvalResult
  derived : input.derivedKeys.contains issue.address = true
  value : input.fact issue.address = flag (answer paths)
  decided : result = (consumer.effectsAt input layer).result

variable {α : Type} {answer : α → Truth3}

theorem Reviewed.premise_read (r : Reviewed α answer) (layer : EvalLayer) (who : String) (negative : Bool) :
    r.consumer.lower r.input layer who negative r.issue.premise =
      .atom (.fixedJudgment (answer r.paths)) := by
  simp only [Issue.premise,Program.lower,evidence,r.value,r.derived]
  cases answer r.paths <;> cases layer <;> rfl

def Reviewed.support (r : Reviewed α answer) (id : String) (key : Judgment) :=
  DutyDay.support ⟨r.consumer,r.input,r.result⟩ id key

private def wellFormed (i : Issue) :=
  ![i.claimant,i.opponent,i.objectId,i.jurisdiction,i.act,i.question.parts.2].any isBlankString &&
  i.reference.isValid

/-- Require a binding for every occurrence of either signed key. Rulings
    are terminal in the source graph so an invisible ruling cannot affect
    the support of a visible one through a second source rule. -/
private def validateSources (i : Issue) (entries : List Candidate) (first : List StatutoryRule) :
    Except String Unit := do
  let names := entries.map Candidate.producer
  if names.eraseDups != names then throw "duplicate judicial producer"
  for e in entries do
    if !wellFormed e.issue || isBlankString e.basis || isBlankString e.producer ||
        !e.issuedOn.le e.recorded ||
        ![e.issuedOn,e.recorded].all Date.isValid ||
        !first.any (fun r => r.id == e.producer && r.claims == [e.issue.finding e.affirmed]) then
      throw "invalid judicial binding"
  let (judicial,other) := first.partition (fun r => names.contains r.id)
  Composition.independentOf other judicial
  for r in first do
    if r.leaves.any (fun | .normValid id => names.contains id | _ => false) then
      throw "judicial producer used as a validity premise"
    for sign in [true,false] do
      if r.claims.contains (i.finding sign) &&
          !entries.any (fun e => e.producer == r.id && e.issue.finding e.affirmed == i.finding sign) then
        throw "unbound judicial finding"
  for r in judicial do
    if !entries.any (fun e => e.producer == r.id && r.claims == [e.issue.finding e.affirmed]) ||
        !r.overrides.isEmpty || !r.rebuts.isEmpty || r.obligation.isSome || r.transition.isSome ||
        r.scopedEffect.isSome || r.premiseDate.isSome || !r.supersedes.isEmpty ||
        r.anchor != "asOf" || !r.normPremises.isEmpty ||
        r.leaves.any (fun x => match x with
          | .judgment .. | .supportedBy .. | .normValid .. => true
          | _ => false) then throw "expected a terminal signed ruling"

/-- First restrict disclosure to the query record. A later disclosure can
    document an earlier fact, but a later legal onset cannot. Even scheduled
    future events cannot be premises of a completed judicial act. -/
def atIssuance (raw : Case) (issued : Date) : Case :=
  let visible := raw.atRecord
  {visible.atExercise issued with
    timeline := ⟨issued, fun k => (visible.timeline.event k).filter (·.le issued)⟩
    disclosed := fun _ => none
    recorded := fun _ => none}

theorem future_fact (c : Case) (issued d : Date) (k : String)
    (onset : c.evidenceFrom k = some d) (later : issued.lt d = true) :
    (atIssuance c issued).fact k = none ∧ (atIssuance c issued).slot k = none ∧
    (atIssuance c issued).assessment k = none := by
  simp [atIssuance, Case.atExercise, Case.atRecord, onset, later]
  split <;> simp_all

theorem undisclosed (c : Case) (issued d : Date) (k : String)
    (date : c.disclosed k = some d) (later : c.timeline.asOf.lt d = true) :
    (atIssuance c issued).fact k = none ∧ (atIssuance c issued).slot k = none ∧
    (atIssuance c issued).assessment k = none := by
  simp [atIssuance, Case.atExercise, Case.atRecord, Case.visibleAtRecord, date, later]

/-- A caller-defined review can deliver an experimental answer. Only
    the dedicated entry points certify a particular review policy. -/
def runWith (i : Issue) (entries : List Candidate) (before after : List StatutePackage)
    (raw : Case) (layer : EvalLayer) (eligible : Candidate → Bool)
    (review : Record → DutyDay → EvalLayer → Except String α) (answer : α → Truth3) :
    Except String (Reviewed α answer) := do
  let first ← checkedRules before
  let last ← checkedRules after
  let now := raw.timeline.asOf
  let k := i.address
  if !wellFormed i || now.lt i.reference then
    throw "invalid judicial query"
  raw.checkSubmission []
  if raw.present k ||
      (raw.disclosed k).isSome || (raw.recorded k).isSome || (raw.evidenceFrom k).isSome ||
      (raw.rosters.lookup k).isSome then throw "judicial input collision"
  checkSharedObservations (first ++ last)
  let observations := ObservationKeys.ofRules (first ++ last)
  observations.checkRecord raw
  Composition.isolated first last
  validateSources i entries first
  let keys := ObservationKeys.ofRules first
  if (keys.facts ++ keys.events ++ keys.slots ++ keys.rosters ++ keys.guards).any reserved then
    throw "source reads a judicial port"
  for r in last do
    if r.anchor != "asOf" || r.premiseDate.isSome || r.obligation.isSome ||
        r.transition.isSome || r.scopedEffect.isSome || r.indirectRead reserved ||
        r.inputs.any (fun p => reserved p.1) || r.leaves.any (·.invalidPort reserved [k]) then
      throw "invalid judicial successor"
  let visible := raw.atRecord
  let c := {visible with rosters := visible.rostersFor first}
  let p ← buildProgram before c
  let h := p.effectsAt c layer
  let _ ← h.transitions
  let dates := (entries.filter (fun r => r.issue == i && eligible r &&
    r.recorded.le now)).map Candidate.issuedOn
  let days ← dates.eraseDups.mapM fun issued => do
    let past := atIssuance raw issued
    let input := {past with rosters := past.rostersFor first}
    -- Only the selection consumes a materialized record. Lowering below also
    -- needs the deferred keys from the already checked issuance projection.
    let q ← buildProgram before input.atRecord
    -- Terminal rulings neither rely on historical producers nor receive
    -- attacks. Compile the dated input directly to preserve deferred guards.
    let fixed := refEvalProgram (q.compile input h.layer) (q.environment input) h.layer
    return (issued,DutyDay.mk q input fixed)
  let paths ← review ⟨now,fun d => days.lookup d⟩ ⟨p,c,h.result⟩ h.layer
  let input := {visible with
    rosters := visible.rostersFor last
    derivedKeys := k :: visible.derivedKeys
    fact := fun x => if x == k then flag (answer paths) else visible.fact x
    evidenceFrom := fun x => if x == k then some now else visible.evidenceFrom x}
  let consumer ← buildProgram after input
  let historical := days.flatMap fun row => row.2.program.rules
  checkRosters (p.rules ++ historical ++ consumer.rules) visible.rosters
  let fixed := (consumer.effectsAt input h.layer).result
  return ⟨i,paths,input,consumer,h.layer,fixed,by simp [input,k],by simp [input,k],rfl⟩

/-- A policy supplies the candidates and any extra scope assumptions.
    Keep the original inputs distinct even when projections coincide. -/
structure ReviewRequest (Policy : Type) where
  issue : Issue
  policy : Policy
  before : List StatutePackage
  after : List StatutePackage
  raw : Case
  layer : EvalLayer

variable {Policy : Type}

/-- A custom callback yields a Reviewed value. A certificate additionally
    ties it to the designated procedure and the entire request. -/
structure Certified (compute : ReviewRequest Policy → Except String (Reviewed α answer))
    (request : ReviewRequest Policy) extends Reviewed α answer where
  private mk ::
  computed : compute request = .ok toReviewed

def certifyReview (compute : ReviewRequest Policy → Except String (Reviewed α answer))
    (request : ReviewRequest Policy) : Except String (Certified compute request) :=
  (certifyResult (compute request)).map fun v => ⟨v.val,v.property⟩

/-- Erasing the certificate recovers the full computation, including errors. -/
theorem certifyReview_forget (compute : ReviewRequest Policy → Except String (Reviewed α answer))
    (request : ReviewRequest Policy) :
    (certifyReview compute request).map Certified.toReviewed = compute request := by
  unfold certifyReview
  apply certifyResult_forget
  intro r
  rfl

theorem Certified.rerun {compute : ReviewRequest Policy → Except String (Reviewed α answer)}
    {request : ReviewRequest Policy} (r : Certified compute request) :
    certifyReview compute request = .ok r := by
  unfold certifyReview
  rw [certifyResult_ok r.computed]
  rfl

instance {compute : ReviewRequest Policy → Except String (Reviewed α answer)}
    {request : ReviewRequest Policy} : Subsingleton (Certified compute request) where
  allEq a b := Except.ok.inj (a.rerun.symm.trans b.rerun)

private def fromRulings (q : ReviewRequest (List Ruling)) : Except String (Reviewed (List Path) resolve) := do
  let ⟨i,entries,before,after,raw,layer⟩ := q
  if entries.any (fun r => !r.issuedOn.le r.finalOn || !r.finalOn.isValid) then
    throw "invalid judicial binding"
  let eligible := fun (c : Candidate) => entries.any fun r =>
    r.producer == c.producer && r.finalOn.le raw.timeline.asOf
  runWith i (entries.map Ruling.candidate) before after raw layer eligible
    (fun record _ _ => pure (select i record entries)) resolve

abbrev Result (i : Issue) (entries : List Ruling) (before after : List StatutePackage)
    (raw : Case) (layer : EvalLayer) :=
  Certified fromRulings ⟨i,entries,before,after,raw,layer⟩

/-- Compatibility entry point for independently certified dates and ranks. -/
def run (i : Issue) (entries : List Ruling) (before after : List StatutePackage) (raw : Case)
    (layer := EvalLayer.pleadingClosure) : Except String (Result i entries before after raw layer) :=
  certifyReview fromRulings ⟨i,entries,before,after,raw,layer⟩

variable {i : Issue} {entries : List Ruling} {before after : List StatutePackage} {raw : Case} {layer : EvalLayer}

theorem Result.replay (r : Result i entries before after raw layer) :
    run i entries before after raw layer = .ok r := r.rerun

abbrev Result.support (r : Result i entries before after raw layer) := Reviewed.support r.toReviewed

theorem Result.premise_read (r : Result i entries before after raw layer)
    (l : EvalLayer) (who : String) (negative : Bool) :
    r.consumer.lower r.input l who negative r.issue.premise =
      .atom (.fixedJudgment (resolve r.paths)) :=
  r.toReviewed.premise_read l who negative

end LexKernel.JudicialConflict
