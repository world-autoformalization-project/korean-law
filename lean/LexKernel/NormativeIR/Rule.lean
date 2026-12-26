import LexKernel.Core
import Lean.Data.Json

/-! The public law authoring language. No I/O and no executable callbacks in a law. -/
namespace LexKernel
open Lean

abbrev Position := HohfeldPosition String

def positionParts : Position → String × String × String × ActionTerm
  | .claim a b t => ("claim",a,b,t)
  | .duty a b t => ("duty",a,b,t)
  | .privilege a b t => ("privilege",a,b,t)
  | .noRight a b t => ("noRight",a,b,t)
  | .power a b t => ("power",a,b,t)
  | .liability a b t => ("liability",a,b,t)
  | .immunity a b t => ("immunity",a,b,t)
  | .disability a b t => ("disability",a,b,t)

/-- Reduce both descriptions of one legal relation to the same typed identity. -/
def canonicalPosition : Position → Position
  | p@(.duty ..) | p@(.noRight ..) | p@(.liability ..) | p@(.disability ..) => p.correlative
  | p => p

theorem correlative_identity (p : Position) :
    canonicalPosition p.correlative = canonicalPosition p := by
  cases p <;> simp [canonicalPosition, HohfeldPosition.correlative]

private theorem canonical_side (p : Position) :
    canonicalPosition p = p ∨ canonicalPosition p = p.correlative := by
  cases p <;> first | exact Or.inl rfl | exact Or.inr rfl

/-- Normalization merges exactly the two perspectives of a relation. -/
theorem canonicalPosition_eq_iff (p q : Position) :
    canonicalPosition p = canonicalPosition q ↔ p = q ∨ p = q.correlative := by
  constructor
  · intro h
    rcases canonical_side p with hp | hp <;> rcases canonical_side q with hq | hq <;>
      rw [hp,hq] at h
    · exact .inl h
    · exact .inr h
    · exact .inr (by rw [← h, hohfeld_correlative_involution])
    · exact .inl (by simpa only [hohfeld_correlative_involution] using congrArg HohfeldPosition.correlative h)
  · rintro (rfl | rfl)
    · rfl
    · exact correlative_identity q

theorem jural_square (p : Position) :
    p.opposite.correlative = p.correlative.opposite := by
  cases p <;> simp [HohfeldPosition.correlative, HohfeldPosition.opposite]

inductive Dimension where
  | won | scalar | bps | months
  deriving Repr, DecidableEq, ToJson

/-- Construction is unit checked. No implicit Float conversion or partial division. -/
inductive ValueExpr : Dimension → Type where
  | const {u} (v : Int) : ValueExpr u
  | count (roster : String) (classes : List String) : ValueExpr .scalar
  | input {u} (key : String) : ValueExpr u
  | add {u} (a b : ValueExpr u) : ValueExpr u
  | least {u} (a b : ValueExpr u) : ValueExpr u
  | greatest {u} (a b : ValueExpr u) : ValueExpr u
  | scale {u} (a : ValueExpr u) (factor : Nat) : ValueExpr u
  | divFloor {u} (a : ValueExpr u) (d : Nat) (positive : 0 < d := by decide) : ValueExpr u
  | applyRate (a : ValueExpr .won) (rate : ValueExpr .bps) : ValueExpr .won
  | percentToBps (percent : ValueExpr .scalar) : ValueExpr .bps
  | ifAbsent {u} (key : String) (absent present : ValueExpr u) : ValueExpr u
  | lookup (table column regionKey anchor : String) : ValueExpr .won

abbrev Money := ValueExpr .won

def Date.iso (d : Date) : String :=
  let pad := fun (n : Nat) => if n < 10 then "0" ++ toString n else toString n
  String.mk (List.replicate (4 - (toString d.year).length) '0') ++
    s!"{d.year}-{pad d.month}-{pad d.day}"

instance : ToJson Date := ⟨fun d => .str d.iso⟩

/-- The same day comparison accepts immutable statutory dates and observed events. -/
inductive DatePoint where
  | fixed (date : Date)
  | event (key : String)
  | asOf
  deriving Repr, ToJson

inductive TemporalEffect where
  | dayLE (earlier later : DatePoint) (days : Nat := 0)
  | nextDay (keys : List String) (byEvent : Option String := none)
  | onOrBefore (earlier later : String)
  | elapsed (event : String) (months : Nat)
  | window (expiry event : String) (startMonths endMonths : Nat)
  | duration (months : Nat)
  deriving Repr, ToJson

inductive Judgment where
  | institution (predicate : String) (args : List String)
  | position (p : Position)
  | validity (act : String) (status : LegalValidity)
  /-- Explicit denial is itself a conclusion. Failure to prove the positive
      proposition never manufactures its negative. -/
  | finding (act : String) (question : ActQuestion) (affirmed : Bool)
  deriving Repr, DecidableEq

/-- Independent grants of the same power share one key. Put a deadline
    in the grant's temporal premise so that it is tested at exercise. -/
def Judgment.revocationPower (act holder counterparty : String) : Judgment :=
  .position (.power holder counterparty {id := "revoke", qualifiers := [("act",act)]})

def ActQuestion.parts : ActQuestion → String × String
  | .opposability who => ("opposability",who)
  | .enforceability item => ("enforceability",item)
  | .operativeness effect => ("operativeness",effect)
  | .invalidatingGround ground => ("invalidatingGround",ground)
  | .lawfulness standard => ("lawfulness",standard)
  | .reviewability remedy => ("reviewability",remedy)

def Judgment.canonical : Judgment → Judgment
  | .position p => .position (canonicalPosition p)
  | k => k

/-- The two endpoints describe one position. Other judgment kinds have
    a single public description. -/
def Judgment.views : Judgment → List Judgment
  | .position p => [.position p, .position p.correlative]
  | k => [k]

theorem Judgment.mem_views_iff (query declared : Judgment) :
    query ∈ declared.views ↔ query.canonical = declared.canonical := by
  cases query <;> cases declared <;> simp [views, canonical, canonicalPosition_eq_iff]

structure Slot where
  id : String
  label : String
  bearer : String
  standard : ProofStandard := .highProbability
  deriving Repr, DecidableEq

/-- A legal assessment has neither a party nor an evidentiary threshold.
    Existing proof declarations embed without changing their policy. -/
inductive OpenSlot where
  | proof (declaration : Slot)
  | legal (id label : String)
  deriving Repr, DecidableEq

instance : Coe Slot OpenSlot := ⟨OpenSlot.proof⟩

abbrev Slot.legal := OpenSlot.legal

def OpenSlot.id : OpenSlot → String
  | .proof s => s.id
  | .legal k _ => k

def OpenSlot.label : OpenSlot → String
  | .proof s => s.label
  | .legal _ label => label

def OpenSlot.proofPolicy : OpenSlot → Option Slot
  | .proof s => some s
  | .legal .. => none

def OpenSlot.rename (id : String) : OpenSlot → OpenSlot
  | .proof s => .proof {s with id}
  | .legal _ label => .legal id label

/-- Which assignment, if any, is authorized when the legislature or
    model author has supplied neither a party nor a procedural role? -/
inductive FactFallback where
  | leaveOpen
  | fromRecord
  deriving DecidableEq, Repr

inductive ConditionExpr where
  | fact (key label : String) (standard : Option ProofStandard := none)
      (bearer : Option String := none) (role : Option PropositionRole := none)
      (fallback : FactFallback := .leaveOpen)
  | slot (s : OpenSlot)
  | judgment (key : Judgment)
  | normValid (ruleId : String)
  | supportedBy (producer : String) (key : Judgment)
  | absent (key : String)
  | cmp {u : Dimension} (op : CmpOp) (a b : ValueExpr u)
  | temporal (check : TemporalEffect)
  | neg (a : ConditionExpr)
  | both (a b : ConditionExpr)
  | either (a b : ConditionExpr)
  | guarded (canonicalKeys : List String) (primary fallback : ConditionExpr)
  | clause (id : String) (body : ConditionExpr)

inductive NormCategory where
  | conduct | constitutive | competence | evidentiary
  deriving Repr, DecidableEq, ToJson

inductive CommitmentStatus where
  | settledStatutory | modelingAssumption | openForPlane2
  deriving Repr, ToJson

structure Commitment where
  phrase : String
  choice : String
  rationale : String
  status : CommitmentStatus := .modelingAssumption
  deriving Repr, ToJson

structure Source where
  id : String
  article : String
  startDate : Date
  endDate : Option Date
  sha256 : String
  deriving Repr

/-- A record names one text. A span also carries the statute to which it
    belongs. The owning statute and the repository record have distinct IDs. -/
def Source.span (s : Source) (statuteId : String) : SourceSpan :=
  ⟨statuteId,s.article,s.startDate,s.endDate,s.sha256⟩

def Source.isEffectiveOn (s : Source) (day : Date) : Bool :=
  day.inPeriod s.startDate s.endDate

theorem Source.span_period (s : Source) (law : String) (day : Date) :
    (s.span law).isEffectiveOn day = s.isEffectiveOn day := rfl

structure Delegation where
  parentId : String
  subject : String
  scope : String
  deriving Repr, DecidableEq, ToJson

structure MutatisMutandis where
  targetRuleId : String
  derivedRuleId : String
  replaceClause : String
  newOverrideTarget : Option String := none
  deriving Repr, ToJson

inductive Defeat where
  | exclude | invalidate
  deriving Repr, DecidableEq, ToJson

structure Edge where
  target : String
  kind : Defeat
  reason : OverrideReason

/-- A bilateral act whose legal consequence is the rule's primary judgment.
    The named producer distinguishes independent grants of the same power. -/
structure TransitionSpec where
  power : String
  actor : String
  recipient : String
  objectId : String
  jurisdiction : String
  act : String
  exercise : String
  event : String
  afterMonths : Nat
  observed : String
  lawful : Option String := none
  deriving ToJson

/-- Subjects of the institutional effect, independent of the role names
    that identify a statutory grant. Participant order is significant. -/
structure TransitionIdentity where
  actor : String
  recipient : String
  objectId : String
  deriving DecidableEq, ToJson

def TransitionSpec.identity (s : TransitionSpec) : TransitionIdentity :=
  ⟨s.actor,s.recipient,s.objectId⟩

def TransitionSpec.authorization (s : TransitionSpec) : ConditionExpr :=
  .supportedBy s.power (.position (.power s.actor s.recipient { id := s.act }))

/-- Keep the authorization clause replaceable by mutatis mutandis. -/
def TransitionSpec.condition (s : TransitionSpec) (authority : ConditionExpr)
    (exerciseLabel : String) : ConditionExpr :=
  .both authority (.both (.fact s.exercise exerciseLabel) (.temporal (.elapsed s.event s.afterMonths)))

/-- Read-only applicability of the primary conclusion. Its legal starting
    point may precede the event establishing support in the current record. -/
structure ScopedEffectSpec where
  persons : List String
  objectId : String
  jurisdiction : String
  beginsEvent : String
  occursEvent : String
  deriving ToJson, DecidableEq

/-- Combine contracts before the statutory conditions and amount are evaluated. -/
structure Grouping where
  identityRole : String
  groupRole : String
  sumKey : String
  uniformFacts : List String := []
  uniformEvents : List String := []
  deriving DecidableEq, ToJson

/-- Observed members have one class. Weight schedules describe exact shares,
    not rounded monetary awards. Empty weights request counts only. -/
structure RosterSpec where
  id : String
  classes : List String
  unique : List String := []
  weights : List (String × Nat) := []
  deriving DecidableEq, ToJson

/-- The specified conclusion of a dated exercise. -/
structure DutyEvent where
  producer : String
  result : Judgment

/-- Attach to the exercise as an exception. A recorded date takes priority
    over an omission summary. Without a date, positive evidence of absence
    can defeat the exercise but cannot establish one. -/
def undatedAbsence (event : String) (absent : ConditionExpr) : Option ConditionExpr :=
  some (.guarded [event] (.cmp (u := .scalar) .eq (.const 0) (.const 1)) absent)

/-- A trigger is an occurrence or a statutory number of days after it. -/
structure DutyTrigger where
  event : String
  days : Nat := 0
  deriving DecidableEq, ToJson

inductive DutyExpiry where
  | survives | terminates | unresolved
  deriving DecidableEq, ToJson

/-- A completed state contribution can face the same three-way boundary
    as an accrued duty. The declaration concerns only its own edition. -/
abbrev TransitionExpiry := DutyExpiry

/-- A timely response selects a different trigger. Its legal effect still
    needs the ordinary named WFS judgment at that trigger. -/
structure TimelyAlternative where
  event : String
  withinDays : Nat
  trigger : DutyTrigger
  deriving ToJson

/-- Exclusive end of the creating edition and an independently reviewed
    breach date. A delayed trigger uses the existing calendar. -/
structure Accrual where
  trigger : DutyTrigger
  onExpiry : DutyExpiry
  violationAfter : Option Nat := none
  alternative : Option TimelyAlternative := none
  deriving ToJson

/-- An authorized replacement of an ordered pair, leaving the debt intact. -/
structure DutyTransfer where
  path : DutyEvent
  debtor : String
  creditor : String

/-- Track one of this rule's duties. An alternative release (e.g. a valid
    election) ends the duty without representing performance by the debtor. -/
structure ObligationSpec where
  duty : Position
  objectId : String
  jurisdiction : String
  performances : List DutyEvent
  releases : List DutyEvent := []
  violation : Option (String × Judgment) := none
  accrual : Option Accrual := none
  /-- The origin and each payment declare a won output with this name. -/
  amountKey : Option String := none
  transfers : List DutyTransfer := []

def ObligationSpec.mapKeys (s : ObligationSpec) (event producer : String → String)
    (key : Judgment → Judgment) : ObligationSpec :=
  let path := fun (p : DutyEvent) => DutyEvent.mk (producer p.producer) (key p.result)
  {s with
    performances := s.performances.map path, releases := s.releases.map path
    transfers := s.transfers.map fun t => {t with path := path t.path}
    violation := s.violation.map fun (id,k) => (producer id,key k)
    accrual := s.accrual.map fun a =>
      {a with
        trigger := {a.trigger with event := event a.trigger.event}
        alternative := a.alternative.map fun b =>
          {b with event := event b.event, trigger := {b.trigger with event := event b.trigger.event}}}}

def ObligationSpec.created (s : ObligationSpec) (producer : String) : ConditionExpr :=
  .supportedBy producer (.position s.duty)

/-- Deadline and omission are separate premises. A later performance may
    discharge today's duty without changing either historical premise. -/
def ObligationSpec.missed (s : ObligationSpec) (producer : String)
    (elapsed omission : ConditionExpr) : ConditionExpr :=
  .both (s.created producer) (.both elapsed omission)

/-- Exclude the triggering day and include the last permissible day. -/
def pastDue (start : String) (days : Nat) (target : DatePoint := .asOf) : ConditionExpr :=
  .temporal (.dayLE (.event start) target (days + 1))

/-- Stable identity of a statutory norm. A producer ID names one executable
    path and a source ID names a text. Neither determines this identity. -/
structure NormId where
  name : String
  deriving Repr, DecidableEq

/-- The conclusion is explicit even for a rule with several conclusions. -/
structure NormRef where
  id : NormId
  key : Judgment
  deriving Repr, DecidableEq

structure StatutoryRule where
  id : String
  title : String
  source : Source
  rank : NormRank := .statute
  regime : InterpretationRegime := .protectiveTeleological
  category : NormCategory := .conduct
  mandatory : Bool := true
  proponent : String
  pre : ConditionExpr
  exc : Option ConditionExpr := none
  primary : Judgment
  obligation : Option ObligationSpec := none
  transition : Option TransitionSpec := none
  /-- For asOf editions only. No presumption of survival or extinction. -/
  transitionExpiry : Option TransitionExpiry := none
  /-- Filled by specialization and inherited by an adapted exercise. -/
  boundTransition : Option TransitionIdentity := none
  /-- Freeze all prerequisites of an immediate exercise on this event date. -/
  exerciseAt : Option String := none
  /-- Evaluate the premises of an institutional status at the triggering event. -/
  establishedAt : Option String := none
  terminatesState : Bool := false
  /-- Exclusive end event for this state effect. Omission means no declared end. -/
  effectiveUntil : Option String := none
  /-- Named state effects displaced while this replacement applies. -/
  supersedes : List String := []
  /-- Preserve a displacement that took effect at onset after the new state expires. -/
  permanentSupersession : Bool := false
  scopedEffect : Option ScopedEffectSpec := none
  grouping : Option Grouping := none
  roster : Option RosterSpec := none
  temporal : Option TemporalEffect := none
  /-- Explicit certification that this path does not exist outside the declared interval. -/
  closedHistory : Bool := false
  anchor : String := "asOf"
  additional : List Judgment := []
  rebuts : List Judgment := []
  overrides : List Edge := []
  references : List String := []
  delegatedFrom : Option Delegation := none
  authorizes : List String := []
  outputs : List (String × Money) := []
  mutatis : Option MutatisMutandis := none
  /-- Optional evidence of when the substituted grant arose. -/
  adaptedGrantEvent : Option String := none
  interpretiveCommitments : List Commitment := []
  coupledArticleJustification : Option String := none
  fiction : Option String := none
  protectedParty : Option String := none
  enumeration : Option ListNature := none
  derivedFrom : Option String := none
  /-- Independent grounds for the named norms, local to this producer. -/
  norms : List NormRef := []
  /-- Each named norm must have support in addition to the ordinary body. -/
  normPremises : List NormRef := []
  /-- Explicit assignments to the generated path, never copied from its model. -/
  adaptedNorms : List NormRef := []

/-- A rule must establish something. Positions and act statuses are projections. -/
def StatutoryRule.premiseDate (r : StatutoryRule) := r.exerciseAt.orElse fun _ => r.establishedAt

def StatutoryRule.conclusions (r : StatutoryRule) := r.primary :: r.additional

def Judgment.firstPosition (xs : List Judgment) : Option Position :=
  xs.findSome? (fun | .position p => some p | _ => none)

def Judgment.firstValidity (xs : List Judgment) : Option (LegalValidity) :=
  xs.findSome? (fun | .validity _ v => some v | _ => none)

def StatutoryRule.effect (r : StatutoryRule) := Judgment.firstPosition r.conclusions
def StatutoryRule.validity (r : StatutoryRule) := Judgment.firstValidity r.conclusions

structure BiTemporalTable where
  id : String
  rows : List BiTemporalRow

structure AggregateCap where
  scopeRole : String
  amountKey : String
  capKey : String
  deriving ToJson

inductive InputConstraint where
  /-- Only accept a legal answer in a record explicitly raising the issue. -/
  | assessmentContext (assessment issue : String)
  | retired (key : String) (replacements : List String)
  | tableKey (table key : String)
  | nonnegative (id : String) (keys : List String)
  | redundant (id : String) (canonical coarse : List String)
  | ratio (id base target pct : String) (toleranceBps : Nat)
  deriving ToJson

structure Mutex where
  ruleIds : List String
  limit : Nat
  deriving ToJson

structure StatutePackage where
  mutexes : List Mutex := []
  inputs : List InputConstraint := []
  lawPath : String
  title : String
  statuteId : String
  rules : List StatutoryRule
  tables : List BiTemporalTable := []
  stipulable : List Judgment := []
  aggregateCaps : List AggregateCap := []

/-- A reference by adaptation belongs to the adapting statute. The
    original text is identified separately by the derived rule. -/
def StatutePackage.declaredRuleIds (p : StatutePackage) : List String :=
  p.rules.flatMap fun r => r.id :: (r.mutatis.map (·.derivedRuleId)).toList

def Authorizes (p c : StatutoryRule) (d : Delegation) : Prop :=
  d.parentId = p.id ∧ p.rank.level > c.rank.level ∧
  d.subject ∈ p.authorizes ∧ d.scope ≠ "" ∧ c.delegatedFrom = some d


/-- Lean's elaborator checks the unit of both operands of a comparison. -/
scoped infixr:35 " 그리고 " => ConditionExpr.both
scoped infixr:30 " 또는 " => ConditionExpr.either
scoped notation "사실 " key:arg label:arg => ConditionExpr.fact key label
scoped notation "판단 " key:arg => ConditionExpr.judgment key
scoped notation "규범" => StatutoryRule

end LexKernel
