import LexKernel.Semantics.DatedEffects
import LexKernel.Semantics.CessationSet

/-! Local composition of supported transitions. The shared algebra describes
    where an effect may apply. Only a transition can update a relation. -/
namespace LexKernel.LocalEffects

structure Scope (α : Type) where
  hit : α → Bool

namespace Scope
variable {α : Type}

def includes (outer inner : Scope α) : Prop := ∀ x, inner.hit x = true → outer.hit x = true
def inter (a b : Scope α) : Scope α := ⟨fun x => a.hit x && b.hit x⟩
def minus (a b : Scope α) : Scope α := ⟨fun x => a.hit x && !b.hit x⟩
def overlaps (a b : Scope α) : Prop := ∃ x, (a.inter b).hit x = true
def splitBy (a b : Scope α) := (a.inter b, a.minus b)

/-- A finite audit is conclusive about its listed points only. -/
def witnesses (a b : Scope α) (xs : List α) := xs.filter (a.inter b).hit

theorem witness_iff (a b : Scope α) (xs : List α) (x : α) :
    x ∈ a.witnesses b xs ↔ x ∈ xs ∧ a.hit x = true ∧ b.hit x = true := by
  simp [witnesses,inter]

theorem includes_inter (a b : Scope α) : a.includes (a.inter b) := by
  intro x h
  exact (Bool.and_eq_true_iff.mp h).1

theorem includes_iff (outer inner : Scope α) :
    outer.includes inner ↔ ∀ x, (inner.minus outer).hit x = false := by
  simp [includes,minus]

theorem covers (a b : Scope α) (x : α) :
    ((a.splitBy b).1.hit x || (a.splitBy b).2.hit x) = a.hit x := by
  simp only [splitBy,inter,minus]
  cases a.hit x <;> cases b.hit x <;> rfl

theorem separate (a b : Scope α) : ¬(a.splitBy b).1.overlaps (a.splitBy b).2 := by
  rintro ⟨x,h⟩
  simp [splitBy,inter,minus] at h
  exact Bool.false_ne_true (h.2.2.symm.trans h.1.2)

end Scope

/-- Ordered parties and the canonical conclusion are part of the address.
    The producer ID is deliberately absent: multiple grounds can share it. -/
structure Relation where
  result : Judgment
  observation : String
  identity : TransitionIdentity
  jurisdiction : String
  deriving DecidableEq

def relation (r : TransitionRecord) : Relation :=
  ⟨r.result.canonical,r.spec.observed,r.identity,r.spec.jurisdiction⟩

theorem relation_iff (a b : TransitionRecord) :
    relation a = relation b ↔ a.sameState b = true := by
  simp [relation,TransitionRecord.sameState,and_assoc]

abbrev Point := Relation × Date
abbrev State := Point → Truth3

/-- The legal scope uses the exclusive end in EffectScope.matches.
    A missing start is possible, not a proof that an effect is absent. -/
def region (s : EffectScope) : Scope StateQuery :=
  ⟨fun q => s.matches q && s.begins.all (·.le q.asOf)⟩

theorem outside_region (e : InstitutionalAct) (old : InstitutionalState) (q : StateQuery)
    (outside : (region e.scope).hit q = false) : e.applyTo old q = old q := by
  cases h : e.scope.matches q with
  | false => exact outside_scope_unchanged e old q h
  | true =>
    cases d : e.scope.begins with
    | none => simp [region,h,d] at outside
    | some date =>
      exact before_start_unchanged e old q date d (by simpa [region,h,d] using outside)

/-- Existing history remains the authority for unordered simultaneous
    changes, independent grounds and supersession. -/
theorem history_outside (r other : TransitionRecord) (c : Case) (rs : List TransitionRecord)
    (different : relation r ≠ relation other) : r.state c (other :: rs) = r.state c rs := by
  have miss : r.sameState other = false := by
    cases h : r.sameState other
    · rfl
    · exact (different ((relation_iff _ _).mpr h)).elim
  simp [TransitionRecord.state,miss]

theorem history_permuted (r : TransitionRecord) (c : Case) {xs ys : List TransitionRecord}
    (h : xs.Perm ys) : r.state c xs = r.state c ys :=
  History.state_order_irrelevant _ ((h.filter r.sameState).map _)

/-- A single observation of an exercise, valid only on its evaluation
    date. For statutory input use run, which evaluates every needed day. -/
structure Step where
  asOf : Date
  record : TransitionRecord
  prerequisite : Option Relation := none
  exercise : record.act.basis = .exercise
  plain : record.supersedes = []
  temporary : record.permanentSupersession = false

namespace Step

def writes (s : Step) : Scope Point := ⟨fun x =>
  (x.1 == relation s.record && x.2 == s.asOf) &&
    (region s.record.act.scope).hit (s.record.query x.2) &&
    s.record.act.occurred.all (·.le x.2)⟩

def reads (s : Step) : Option Point := do
  return (← s.prerequisite,← s.record.act.occurred)

def premise (s : Step) (st : State) : Truth3 :=
  if s.prerequisite.isNone then .tTrue else (s.reads.map st).getD .tUnknown

def act (s : Step) (st : State) : InstitutionalAct :=
  {s.record.act with formalities := k3And2 s.record.act.formalities (s.premise st)}

def apply (s : Step) (st : State) : State := fun x =>
  if x.1 == relation s.record && x.2 == s.asOf then
    (s.act st).applyTo (fun _ => st x) (s.record.query x.2)
  else st x

theorem other_day (s : Step) (st : State) (x : Point) (different : x.2 ≠ s.asOf) :
    s.apply st x = st x := by
  simp [apply,different]

theorem frame (s : Step) (st : State) (x : Point) (out : s.writes.hit x = false) :
    s.apply st x = st x := by
  unfold apply
  split
  · rename_i target
    cases inRange : (region s.record.act.scope).hit (s.record.query x.2) with
    | false => exact outside_region (s.act st) (fun _ => st x) _ inRange
    | true =>
      cases whenAct : s.record.act.occurred with
      | none => simp [writes,target,inRange,whenAct] at out
      | some d =>
        exact before_event_unchanged (s.act st) (fun _ => st x) (s.record.query x.2) d whenAct
          (by simpa [writes,target,inRange,whenAct] using out)
  · rfl

theorem late_record (s : Step) (st : State) (x : Point) (d : Date)
    (disclosed : s.record.act.knownFrom = some d) (after : x.2.lt d = true) :
    s.apply st x = st x := by
  have stopped (v : Truth3) : k3And2 .tFalse v = .tFalse := by cases v <;> rfl
  have right (v : Truth3) : k3And2 v .tFalse = .tFalse := by cases v <;> rfl
  have ineffective : (s.act st).effective (s.record.query x.2) = .tFalse := by
    simp [InstitutionalAct.effective,InstitutionalAct.operative,InstitutionalAct.authorizedExercise,
      InstitutionalAct.existsAt,act,s.exercise,TransitionRecord.query,disclosed,after,k3And,stopped,right]
  unfold apply
  split
  · simp only [InstitutionalAct.applyTo,ineffective]
    cases (s.act st).establishes <;> cases st x <;> rfl
  · rfl

/-- Replaying a later occurrence first cannot help an earlier prerequisite,
    even when the declared effective interval would include the earlier day. -/
theorem future_prerequisite (a b : Step) (st : State) (now later : Date)
    (source : a.record.act.occurred = some now) (event : b.record.act.occurred = some later)
    (future : later.le now = false) : a.premise (b.apply st) = a.premise st := by
  cases h : a.prerequisite with
  | none => simp [premise,h]
  | some r =>
    have miss : b.writes.hit (r,now) = false := by simp [writes,event,future]
    simp [premise,reads,h,source,frame b st _ miss]

theorem unguarded (s : Step) (st : State) (h : s.prerequisite = none) :
    s.act st = s.record.act := by
  have idem (v : Truth3) : k3And2 v .tTrue = v := by cases v <;> rfl
  simp [act,premise,h,idem]

theorem cannot_grant (s : Step) (st : State) (q : StateQuery) (denied : s.record.act.power = .tFalse) :
    (s.act st).effective q = .tFalse := by
  simp [InstitutionalAct.effective,InstitutionalAct.operative,InstitutionalAct.authorizedExercise,
    act,s.exercise,denied,k3And,k3And2]

/-- Sufficiency, not a completeness claim. An act may consult one earlier
    point outside its write set. Opposite dependencies are checked separately. -/
def independent (a b : Step) : Prop :=
  ¬a.writes.overlaps b.writes ∧
    a.reads.all (fun x => !b.writes.hit x) ∧ b.reads.all (fun x => !a.writes.hit x)

def checkIndependent (a b : Step) : Bool :=
  relation a.record != relation b.record &&
    a.reads.all (fun x => !b.writes.hit x) && b.reads.all (fun x => !a.writes.hit x)

theorem different_targets (a b : Step) (diff : relation a.record ≠ relation b.record) :
    ¬a.writes.overlaps b.writes := by
  rintro ⟨x,h⟩
  simp only [Scope.inter,writes,Bool.and_eq_true,beq_iff_eq] at h
  exact diff (h.1.1.1.1.symm.trans h.2.1.1.1)

theorem checked (a b : Step) (h : a.checkIndependent b = true) : a.independent b := by
  simp [checkIndependent] at h
  exact ⟨different_targets _ _ h.1.1,h.1.2,h.2⟩

theorem stable (a b : Step) (st : State) (x : Point)
    (outside : b.writes.hit x = false) (free : a.reads.all (fun t => !b.writes.hit t)) :
    a.apply (b.apply st) x = a.apply st x := by
  have same : a.premise (b.apply st) = a.premise st := by
    cases h : a.reads with
    | none => simp [premise,h]
    | some t =>
      have untouched : b.writes.hit t = false := by simpa [h] using free
      simp [premise,h,frame b st t untouched]
  rw [apply,frame b st x outside]
  simp only [apply,act,same]

theorem commute (a b : Step) (st : State) (h : a.independent b) :
    a.apply (b.apply st) = b.apply (a.apply st) := by
  funext x
  cases ha : a.writes.hit x with
  | false => rw [frame a _ x ha,stable b a st x ha h.2.2]
  | true =>
    have hb : b.writes.hit x = false := by
      cases hb : b.writes.hit x
      · rfl
      · exact (h.1 ⟨x,by simp [Scope.inter,ha,hb]⟩).elim
    rw [frame b _ x hb,stable a b st x hb h.2.1]

def replay (steps : List Step) (initial : State) : State :=
  steps.foldl (fun st s => s.apply st) initial

theorem swap_inside (a b : Step) (prior later : List Step) (initial : State)
    (h : a.independent b) :
    replay (prior ++ a :: b :: later) initial = replay (prior ++ b :: a :: later) initial := by
  simp only [replay,List.foldl_append,List.foldl_cons,commute a b _ h]

/-- For one plain, dated transition the update agrees with the existing
    single-effect history at the same point, including unknown support. -/
theorem single_history (s : Step) (st : State) (start : Date)
    (simple : s.prerequisite = none) (onset : s.record.act.scope.begins = some start) :
    s.apply st (relation s.record,s.asOf) =
      History.state (st (relation s.record,s.asOf)) [s.record.effect (s.record.query s.asOf)] := by
  simp only [apply,unguarded _ _ simple,beq_self_eq_true,Bool.and_self,if_true,InstitutionalAct.applyTo,
    History.state,History.Effect.remaining,TransitionRecord.effect,List.map_cons,List.map_nil,s.plain,onset]
  cases s.record.act.establishes <;> cases s.record.act.effective (s.record.query s.asOf) <;>
    cases st (relation s.record,s.asOf) <;> rfl

theorem replay_frame (steps : List Step) (initial : State) (x : Point)
    (out : ∀ s ∈ steps, s.writes.hit x = false) : replay steps initial x = initial x := by
  induction steps generalizing initial with
  | nil => rfl
  | cons s rest ih =>
    change replay rest (s.apply initial) x = _
    rw [ih _ (fun t ht => out t (by simp [ht])), frame s _ _ (out s (by simp))]

end Step

/-- A producer and, optionally, another rule identifying a state to
    consult at occurrence. Only the latter's address is used. -/
structure Request where
  producer : String
  prerequisite : Option String := none

private def address (rules : List StatutoryRule) (id : String) : Except String Relation := do
  let some r := rules.find? (·.id == id) | throw ("unknown producer: " ++ id)
  let some s := r.transition | throw ("expected transition: " ++ id)
  return ⟨r.primary.canonical,s.observed,r.boundTransition.getD s.identity,s.jurisdiction⟩

/-- A record obtained by the actual evaluator on the step's own day. -/
def Step.projected (s : Step) (laws : List StatutePackage) (raw : Case)
    (layer : Semantics.EvalLayer) : Prop :=
  let c := raw.withCutoff s.asOf
  ∃ p rows, buildProgram laws c = .ok p ∧ (p.effectsAt c layer).transitions = .ok rows ∧
    s.record ∈ rows

/-- Rebuild the active edition and WFS at this day. Changing only the
    StateQuery would retain support and disclosure from a different day. -/
private def project {laws raw layer} (s : DatedEffects laws raw layer)
    (id : String) (needs : Option Relation) (target : Point) :
    Except String {step : Step // step.projected laws raw layer} := do
  let [r] := s.rows.attach.filter (·.val.rule == id) | throw ("missing or ambiguous transition: " ++ id)
  unless relation r.val == target.1 do throw ("wrong transition address: " ++ id)
  match e : r.val.act.basis with
  | .exercise =>
    if h : r.val.supersedes = [] ∧ r.val.permanentSupersession = false then
      return ⟨⟨s.day,r.val,needs,e,h.1,h.2⟩,s.at_own_date r.val r.property⟩
    throw ("unsupported displacement: " ++ id)
  | .assessed .. => throw ("expected exercise: " ++ id)

structure Trace (laws : List StatutePackage) (raw : Case) (layer : Semantics.EvalLayer) where
  target : Point
  observations : List {s : Step // s.projected laws raw layer}
  initial : State

/-- Trace the required points backwards, then apply the resulting dated
    steps in the caller's order. A previous request may need several days.
    A later request cannot supply a missing premise of an earlier one. -/
private def compute (laws : List StatutePackage) (raw : Case) (requests : List Request)
    (target : String) (initial : State) (layer := Semantics.EvalLayer.adjudicative) :
    Except String (Trace laws raw layer) := do
  let catalog ← prepareCatalog laws
  let rules := catalog.rules
  let goal : Point := (← address rules target,raw.timeline.asOf)
  let now ← DatedEffects.read catalog raw layer raw.timeline.asOf
  let mut points := [goal]
  let mut steps := []
  for request in requests.reverse do
    let dest ← address rules request.producer
    let needs ← request.prerequisite.mapM (address rules)
    -- Prepending in ascending order keeps a single request from
    -- supplying its own earlier premise at another queried day.
    for x in (points.filter (·.1 == dest)).mergeSort (fun a b => a.2.le b.2) do
      let snapshot ← if x.2 == now.day then pure now else DatedEffects.read catalog raw layer x.2
      let s ← project snapshot request.producer needs x
      steps := s :: steps
      if s.val.writes.hit x then
        if let some y := s.val.reads then
          unless points.contains y do points := y :: points
  return ⟨goal,steps,initial⟩

structure Result (laws : List StatutePackage) (raw : Case) (layer : Semantics.EvalLayer)
    (requests : List Request) (targetId : String) (start : State)
    extends Trace laws raw layer where
  private mk ::
  computed : compute laws raw requests targetId start layer = .ok toTrace

def run (laws : List StatutePackage) (raw : Case) (requests : List Request)
    (target : String) (initial : State) (layer := Semantics.EvalLayer.adjudicative) :
    Except String (Result laws raw layer requests target initial) :=
  (certifyResult (compute laws raw requests target initial layer)).map fun r => ⟨r.val,r.property⟩

variable {laws : List StatutePackage} {raw : Case} {layer : Semantics.EvalLayer}
  {requests : List Request} {target : String} {initial : State}

theorem Result.replay (r : Result laws raw layer requests target initial) :
    run laws raw requests target initial layer = .ok r := by
  unfold run
  rw [certifyResult_ok r.computed]
  rfl

def Result.steps (r : Result laws raw layer requests target initial) := r.observations.map Subtype.val

theorem Result.at_own_date (r : Result laws raw layer requests target initial) (s : Step) (h : s ∈ r.steps) :
    s.projected laws raw layer := by
  obtain ⟨v,_,rfl⟩ := List.mem_map.mp h
  exact v.property

def Result.answer (r : Result laws raw layer requests target initial) := Step.replay r.steps r.initial r.target

namespace Editions
open Cessation

structure Point where
  module : StatutePackage
  rule : StatutoryRule
  day : Date

def valid : Scope Point := ⟨fun p => p.rule.source.isEffectiveOn p.day⟩

def removed (fs : List Finding) : Scope Point := ⟨fun p =>
  fs.any fun f => f.edition.matches p.module p.rule &&
    !p.day.lt (f.outcome.stop p.rule.source.startDate)⟩

/-- Filtering the record precedes computing the cut, even when the
    reviewed legal interval starts before the finding was recorded. -/
def visible (fs : List Finding) (knownAt : Date) :=
  fs.filter fun f => f.recorded.le knownAt

theorem undisclosed (fs : List Finding) (f : Finding) (knownAt : Date)
    (late : f.recorded.le knownAt = false) :
    visible (f :: fs) knownAt = visible fs knownAt := by simp [visible,late]

theorem surviving (fs : List Finding) (p : Point) :
    (valid.minus (removed fs)).hit p =
      valid.hit {p with rule := limits fs p.module p.rule} := by
  have start : (limits fs p.module p.rule).source.startDate = p.rule.source.startDate := by
    rcases limits_origin fs p.module p.rule with same | ⟨_,_,_,same⟩ <;> rw [same]
  apply Bool.eq_iff_iff.mpr
  simp [Scope.minus,valid,Source.isEffectiveOn,Date.inPeriod,removed,start,limits_before,and_assoc]

end Editions

namespace Amounts

/-- A bookkeeping index belongs to one particular obligation record.
    The mathematical cut never creates an assignment or a new entitlement. -/
structure Unit (r : ObligationRecord) where
  offset : Nat

def portion (r : ObligationRecord) (lo hi : Nat) : Scope (Unit r) :=
  ⟨fun i => lo ≤ i.offset && i.offset < hi⟩

/-- The caller selects the cut only for an exact balance. Its legal
    divisibility and the order of allocation are separate assumptions. -/
structure Division (r : ObligationRecord) where
  total : Nat
  known : r.balance = some total
  cut : Nat
  fits : cut ≤ total

def divide (r : ObligationRecord) (cut : Nat) : Option (Division r) := do
  match h : r.balance with
  | none => none
  | some n => if fits : cut ≤ n then some ⟨n,h,cut,fits⟩ else none

variable {r : ObligationRecord}

def Division.parts (d : Division r) := (portion r 0 d.total).splitBy (portion r 0 d.cut)

theorem Division.left (d : Division r) (i : Unit r) :
    d.parts.1.hit i = (portion r 0 d.cut).hit i := by
  have fit := d.fits
  apply Bool.eq_iff_iff.mpr
  simp [parts,Scope.splitBy,Scope.inter,portion]
  omega

theorem Division.right (d : Division r) (i : Unit r) :
    d.parts.2.hit i = (portion r d.cut d.total).hit i := by
  apply Bool.eq_iff_iff.mpr
  simp [parts,Scope.splitBy,Scope.minus,portion,and_comm]

theorem Division.conserved (d : Division r) :
    r.balance = some (d.cut + (d.total - d.cut)) := by rw [Nat.add_sub_of_le d.fits,d.known]

end Amounts
end LexKernel.LocalEffects
