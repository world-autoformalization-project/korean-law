import LexKernel.Semantics.Composition

/-! Optional directed use of one accrued monetary obligation. The producer's
    history remains intact. Only the adjusted record supplies the later WFS. -/
namespace LexKernel.DutySuccessors
open Semantics

structure Parties where
  debtor : String
  creditor : String
  deriving DecidableEq

/-- All grounds of the same payment concern the same payer and payee.
    Optional named rulings concern crediting the full declared payment. -/
structure Receipt where
  event : String
  parties : Parties
  allow : Option String := none
  deny : Option String := none

def Receipt.issue (r : Receipt) (origin : String) (positive : Bool) : Judgment :=
  .institution (if positive then "creditPayment" else "rejectPayment")
    [origin,r.event,r.parties.debtor,r.parties.creditor]

structure Plan where
  origin : String
  objectId : String
  jurisdiction : String
  through : Date
  knownAt : Date
  receipts : List Receipt
  target : Parties

private def reserved (k : String) := k.startsWith "@duty/"

private def Plan.key (p : Plan) (kind : String) :=
  let routes := p.receipts.map fun r =>
    (r.event,r.parties.debtor,r.parties.creditor,r.allow,r.deny)
  "@duty/" ++ (Lean.toJson ([kind,p.origin,p.objectId,p.jurisdiction,p.through.iso,p.knownAt.iso,
    p.target.debtor,p.target.creditor],routes)).compress

def Plan.owed (p : Plan) : ConditionExpr := .fact (p.key "owed") "outstanding duty between named parties"
def Plan.balance (p : Plan) : Money := .input (p.key "balance")

/-- The first cutoff limits disclosure. Strip recording dates only after
    filtering. The second cutoff limits legal onset, not retrospective proof. -/
def Plan.record (p : Plan) (raw : Case) : Case :=
  let visible := (raw.withCutoff p.knownAt).atRecord
  {visible.withCutoff p.through with
    disclosed := fun _ => none, recorded := fun _ => none}.atRecord

theorem hidden_fact (p : Plan) (raw : Case) (k : String) (d : Date)
    (recorded : raw.disclosed k = some d) (late : p.knownAt.lt d = true) :
    (p.record raw).fact k = none ∧ (p.record raw).slot k = none ∧
      (p.record raw).assessment k = none := by
  simp [Plan.record,Case.withCutoff,Case.atRecord,Case.visibleAtRecord,recorded,late]

theorem hidden_event (p : Plan) (raw : Case) (k : String) (d : Date)
    (recorded : raw.recorded k = some d) (late : p.knownAt.lt d = true) :
    (p.record raw).timeline.event k = none := by
  simp [Plan.record,Case.withCutoff,Case.atRecord,recorded,late]

/-- At payment, a co-dated assignment might have been later that day.
    At the close of the snapshot day all confirmed assignments count. -/
private def beforeReceipt (day : Date) (x : History.Change) : Truth3 :=
  match x.effectiveFrom with
  | none => k3And2 x.effective .tUnknown
  | some d =>
    if day.lt d then .tFalse else if d.lt day then x.effective else k3And2 x.effective .tUnknown

private def contribution (pair : Parties) (day : Option Date) (x : DutyTransfer × DutyContribution) :
    History.Change :=
  let e := x.2.change
  {e with establishes := pair == ⟨x.1.debtor,x.1.creditor⟩
          effective := (day.map (beforeReceipt · e)).getD e.effective}

def partyState (initial target : Parties) (day : Option Date)
    (xs : List (DutyTransfer × DutyContribution)) :=
  History.holdsAt (if initial == target then .tTrue else .tFalse)
    (xs.map (contribution target day))

theorem future_transfer (initial target : Parties) (day d : Date)
    (x : DutyTransfer × DutyContribution) (xs : List (DutyTransfer × DutyContribution))
    (date : x.2.change.effectiveFrom = some d) (later : day.lt d = true) :
    partyState initial target (some day) (x :: xs) = partyState initial target (some day) xs := by
  simp only [partyState,List.map_cons,contribution,beforeReceipt,date,later,Option.map,Option.getD,
    if_true, History.inert]

theorem simultaneous_transfer (initial : Parties) (day : Date)
    (x : DutyTransfer × DutyContribution)
    (date : x.2.change.effectiveFrom = some day) (effective : x.2.change.effective = .tTrue)
    (changed : (initial == Parties.mk x.1.debtor x.1.creditor) = false) :
    partyState initial initial (some day) [x] = .tUnknown := by
  simp [partyState,contribution,beforeReceipt,date,effective,changed,Date.lt]
  rfl

theorem transfer_order (initial target : Parties) (day : Option Date)
    {xs ys : List (DutyTransfer × DutyContribution)} (h : xs.Perm ys) :
    partyState initial target day xs = partyState initial target day ys :=
  History.declaration_order_irrelevant _ (h.map _)

/-- Mismatch alone is never an adverse ruling. An explicit, uncontested
    denial is needed to rule out credit on a different ground. -/
def credit (same allow deny : Truth3) : Truth3 :=
  match k3Or2 same allow, deny with
  | .tTrue, .tFalse => .tTrue
  | .tFalse, .tTrue => .tFalse
  | _, _ => .tUnknown

theorem mismatch_open : credit .tFalse .tFalse .tFalse = .tUnknown := rfl

structure Assessment where
  receipt : Receipt
  original : DutyContribution
  same : Truth3
  allowed : Truth3
  denied : Truth3

def Assessment.adjusted (a : Assessment) : DutyContribution :=
  let e := a.original.change
  {a.original with change := {e with effective := k3And2 e.effective (credit a.same a.allowed a.denied)}}

theorem payment_required (a : Assessment) (h : a.adjusted.change.effective = .tTrue) :
    a.original.change.effective = .tTrue := by
  unfold Assessment.adjusted at h
  cases he : a.original.change.effective <;> simp only [he,k3And2] at h <;>
    first | rfl | contradiction | split at h <;> contradiction

def Receipt.support (entry : Receipt) (origin : String) (day : Option DutyDay)
    (positive : Bool) : Truth3 :=
  match (if positive then entry.allow else entry.deny) with
  | none => .tFalse
  | some name => (day.map (·.support name (entry.issue origin positive))).getD .tUnknown

/-- A public conclusion or another producer cannot stand in for the
    specified separate ground on the historical day. -/
theorem Receipt.support_origin (entry : Receipt) (origin : String) (day : DutyDay)
    (positive : Bool) (id : String) (named : (if positive then entry.allow else entry.deny) = some id)
    (supported : entry.support origin (some day) positive = .tTrue) :
    ∃ i, ∃ h : i < day.program.rules.length, day.program.rules[i].id = id ∧
      (entry.issue origin positive).canonical ∈ day.program.rules[i].claims := by
  simp only [Receipt.support,named,Option.map,Option.getD,DutyDay.support] at supported
  split at supported
  · rename_i r found
    have evidence := List.find?_some found
    have eq : r.id = id := eq_of_beq evidence
    rw [← eq]
    exact day.program.support_has_producer day.result r _ supported
  · split at supported <;> contradiction

private def assess (p : Plan) (r : ObligationRecord) (initial : Parties)
    (snapshot : Date → Option DutyDay) (e : DutyContribution) : Except String Assessment := do
  let some entry := p.receipts.find? (fun x => some x.event == e.event)
    | throw "no recipient for payment"
  let date := e.change.effectiveFrom
  let same := (date.map fun d => partyState initial entry.parties (some d) r.transfers).getD .tUnknown
  let support := entry.support p.origin (date.bind snapshot)
  return ⟨entry,e,same,support true,support false⟩

/-- Include zero if noncreation, discharge, release or expiry is possible. -/
def balanceRange (r : ObligationRecord) : ApproxInt :=
  if let some n := r.balance then .exact (Int.ofNat n) else
  let events := PaymentEvent.collect r.performances
  let hi := r.principal.map fun n => n - (PaymentEvent.total events none false).getD 0
  let lo := if r.outstanding != .tTrue then 0 else
    (r.principal.bind fun n => (PaymentEvent.total events none true).map (n - ·)).getD 0
  ⟨some (Int.ofNat lo),hi.map Int.ofNat⟩

theorem known_balance (r : ObligationRecord) (n : Nat) (exactValue : r.balance = some n) :
    balanceRange r = .exact (Int.ofNat n) := by simp [balanceRange,exactValue]

structure Snapshot where
  plan : Plan
  original : ObligationRecord
  initial : Parties
  assessments : List Assessment

def Snapshot.record (s : Snapshot) : ObligationRecord :=
  {s.original with performances := s.assessments.map Assessment.adjusted}

def Snapshot.owed (s : Snapshot) : Truth3 :=
  k3And2 s.record.outstanding (partyState s.initial s.plan.target none s.record.transfers)

private def flag : Truth3 → Option Fact
  | .tTrue => some (.flag true)
  | .tFalse => some (.flag false)
  | .tUnknown => none

/-- No amount or judgment from an earlier stage is an external observation. -/
private def inject (s : Snapshot) (raw : Case) (amount : { i : ApproxInt // i.wf }) : Case :=
  let p := s.plan
  let c := raw.atRecord
  {c with
    derivedKeys := p.key "owed" :: p.key "balance" :: c.derivedKeys
    fact := fun k =>
      if k == p.key "owed" then flag s.owed
      else if k == p.key "balance" then some (.wonInterval amount)
      else c.fact k
    evidenceFrom := fun k => if reserved k then some p.knownAt else c.evidenceFrom k}

structure Trace where
  private mk ::
  stage : Snapshot
  producer : Program
  source : HistoryEffects
  consumer : Program
  input : Case
  result : RefEvalResult
  ordered : stage.plan.through.le stage.plan.knownAt && stage.plan.knownAt.lt input.timeline.asOf
  derived : input.derivedKeys.contains (stage.plan.key "owed") = true ∧
    input.derivedKeys.contains (stage.plan.key "balance") = true
  owedValue : input.fact (stage.plan.key "owed") = flag stage.owed
  amount : { i : ApproxInt // i.wf }
  balanceValue : input.fact (stage.plan.key "balance") = some (.wonInterval amount)
  supplied : amount.val = balanceRange stage.record
  dated : ∀ key, reserved key = true → input.evidenceFrom key = some stage.plan.knownAt
  decided : result = (consumer.effectsAt input source.layer).result

private def validate (p : Plan) (raw : Case) (before after : List StatutoryRule) :
    Except String Unit := do
  let dates := [p.through,p.knownAt,raw.timeline.asOf]
  if !dates.all Date.isValid ||
      !p.through.le p.knownAt || !p.knownAt.lt raw.timeline.asOf then throw "unordered duty snapshot"
  raw.checkSubmission []
  for k in [p.key "owed",p.key "balance"] do
    if raw.present k || (raw.disclosed k).isSome || (raw.recorded k).isSome ||
        (raw.evidenceFrom k).isSome || (raw.rosters.lookup k).isSome then
      throw "duty input collision"
  checkSharedObservations (before ++ after)
  (ObservationKeys.ofRules (before ++ after)).checkRecord raw
  Composition.isolated before after
  let keys := ObservationKeys.ofRules before
  if (keys.facts ++ keys.events ++ keys.slots ++ keys.rosters).any reserved then
    throw "a duty cannot read a successor input"
  for r in after do
    if r.anchor != "asOf" || r.premiseDate.isSome || r.obligation.isSome ||
        r.transition.isSome || r.scopedEffect.isSome || r.indirectRead reserved then
      throw "expected a present-tense successor rule"
    for (key,u) in r.inputs do
      if reserved key && (u != .won || key != p.key "balance") then throw "unbound duty amount"
    if r.leaves.any (·.invalidPort reserved [p.key "owed"]) then throw "invalid duty condition"
  let some origin := before.find? (·.id == p.origin) | throw "unknown duty origin"
  let some duty := origin.obligation | throw "expected an obligation"
  if duty.objectId != p.objectId || duty.jurisdiction != p.jurisdiction || duty.amountKey.isNone ||
      [p.target.debtor,p.target.creditor].any isBlankString then throw "wrong duty or parties"
  let events := (duty.performances.filterMap fun path =>
    (before.find? (·.id == path.producer)).bind (·.exerciseAt)).eraseDups
  let names := p.receipts.map Receipt.event
  if names.eraseDups != names || names.length != events.length || !events.all names.contains then
    throw "each payment event requires one recipient"
  for entry in p.receipts do
    if [entry.parties.debtor,entry.parties.creditor].any isBlankString then throw "empty payment party"
    for (positive,rule) in [(true,entry.allow),(false,entry.deny)] do
      let some id := rule | continue
      unless before.any (fun x => x.id == id && x.premiseDate == some entry.event &&
          x.claims.contains (entry.issue p.origin positive)) do
        throw "wrong receipt support path"

private def stageResult (p : Plan) (raw c : Case) (q : Program) (after : List StatutePackage)
    (layer : EvalLayer) : Except String Trace := do
  let source := q.effectsAt c layer
  let _ ← source.transitions
  let some original := source.obligations.find? (·.rule == p.origin) | throw "missing accrued obligation"
  let .duty a b _ := original.spec.duty | throw "missing ordered parties"
  let initial := Parties.mk a b
  let rows ← original.performances.mapM (assess p original initial source.snapshot)
  let stage := Snapshot.mk p original initial rows
  let bounds := balanceRange stage.record
  if h : bounds.wf then
    let amount := Subtype.mk bounds h
    let input := inject stage raw amount
    let consumer ← buildProgram after input
    if order : stage.plan.through.le stage.plan.knownAt && stage.plan.knownAt.lt input.timeline.asOf then
      if owed : input.fact (stage.plan.key "owed") = flag stage.owed then
        if paid : input.fact (stage.plan.key "balance") = some (.wonInterval amount) then
          let fixed := (consumer.effectsAt input source.layer).result
          return ⟨stage,q,source,consumer,input,fixed,order,by simp [input,inject],owed,amount,paid,rfl,
            by intro key hk; simp [input,inject,hk],rfl⟩
    throw "invalid successor input"
  else throw "inconsistent balance interval"

private def compute (p : Plan) (before after : List StatutePackage) (raw : Case)
    (layer := EvalLayer.pleadingClosure) : Except String Trace := do
  let first ← checkedRules before
  let last ← checkedRules after
  validate p raw first last
  let old := p.record raw
  let c := {old with rosters := old.rostersFor first}
  let q ← buildProgram before c
  let now := raw.atRecord
  let next := {raw with rosters := now.rostersFor last}
  let result ← stageResult p next c q after layer
  checkRosters (q.rules ++ result.consumer.rules) raw.rosters
  return result

/-- Both the historic duty and the successor decision belong to this
    plan, pair of programs, original record and requested layer. -/
structure Result (p : Plan) (before after : List StatutePackage) (raw : Case) (layer : EvalLayer)
    extends Trace where
  private mk ::
  computed : compute p before after raw layer = .ok toTrace

/-- One acyclic step at the requested layer. A missing or ambiguous receipt
    is not an admission. The successor uses the normal WFS closure policy. -/
def run (p : Plan) (before after : List StatutePackage) (raw : Case)
    (layer := EvalLayer.pleadingClosure) : Except String (Result p before after raw layer) :=
  (certifyResult (compute p before after raw layer)).map fun r => ⟨r.val,r.property⟩

variable {p : Plan} {before after : List StatutePackage} {raw : Case} {requestedLayer : EvalLayer}

theorem Result.replay (r : Result p before after raw requestedLayer) :
    run p before after raw requestedLayer = .ok r := by
  unfold run
  rw [certifyResult_ok r.computed]
  rfl

instance : Subsingleton (Result p before after raw requestedLayer) where
  allEq x y := Except.ok.inj (x.replay.symm.trans y.replay)

theorem Result.balance_read (r : Result p before after raw requestedLayer) :
    r.stage.plan.balance.eval r.input r.consumer.tables = .ok (balanceRange r.stage.record) := by
  simp only [Plan.balance,ValueExpr.eval,r.balanceValue]
  change ApproxResult.ok r.amount.val = _
  rw [r.supplied]

theorem Result.balance_derived (r : Result p before after raw requestedLayer) :
    r.stage.plan.balance.readsDerived r.input = true := r.derived.2

theorem Result.balance_comparison (r : Result p before after raw requestedLayer) (layer : EvalLayer) (who : String)
    (negative : Bool) (op : CmpOp) (other : Money) :
    r.consumer.lower r.input layer who negative (.cmp op r.stage.plan.balance other) =
      .observation true (compareAmounts op (.ok (balanceRange r.stage.record))
        (other.eval r.input r.consumer.tables)) := by
  have marked := r.derived.2
  have present : r.input.derivedKeys.isEmpty = false := by
    cases h : r.input.derivedKeys
    · simp [h] at marked
    · rfl
  simp [Program.lower,Case.derivedComparison,present,r.balance_derived,r.balance_read]

theorem Result.owed_read (r : Result p before after raw requestedLayer) (layer : EvalLayer) (who : String) (negative : Bool) :
    r.consumer.lower r.input layer who negative r.stage.plan.owed =
      .atom (.fixedJudgment r.stage.owed) := by
  simp only [Plan.owed,Program.lower,evidence,r.owedValue,r.derived.1]
  cases r.stage.owed <;> cases layer <;> rfl

def Result.support (r : Result p before after raw requestedLayer) (id : String) (key : Judgment) :=
  DutyDay.support ⟨r.consumer,r.input,r.result⟩ id key

end LexKernel.DutySuccessors
