import LexKernel.NormativeIR.Judgment
import Lean.Data.Json

/-! The public law authoring language. No I/O and no executable callbacks in a law. -/
namespace LexKernel
open Lean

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
  deriving DecidableEq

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
  deriving Repr, ToJson, DecidableEq

inductive TemporalEffect where
  | dayLE (earlier later : DatePoint) (days : Nat := 0)
  | nextDay (keys : List String) (byEvent : Option String := none)
  | onOrBefore (earlier later : String)
  | elapsed (event : String) (months : Nat)
  | window (expiry event : String) (startMonths endMonths : Nat)
  | duration (months : Nat)
  deriving Repr, ToJson, DecidableEq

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
  deriving DecidableEq

inductive NormCategory where
  | conduct | constitutive | competence | evidentiary
  deriving Repr, DecidableEq, ToJson

inductive CommitmentStatus where
  | settledStatutory | modelingAssumption | openForPlane2
  deriving Repr, DecidableEq, ToJson

structure Commitment where
  phrase : String
  choice : String
  rationale : String
  status : CommitmentStatus := .modelingAssumption
  deriving Repr, DecidableEq, ToJson

structure Source where
  id : String
  article : String
  startDate : Date
  endDate : Option Date
  sha256 : String
  deriving Repr, DecidableEq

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
  deriving Repr, DecidableEq, ToJson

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

/-- The mode of the primary conclusion, never an additional premise.
    A presumption designates the rule's exception as its rebuttal.
    A fiction leaves its conditions, scope, and applicability contestable. -/
inductive Attribution where
  | ordinary
  | legalFiction (description : String)
  | presumption
  deriving DecidableEq, Repr

/-- A complete disposition. Its amounts, mode of attribution, timelines,
    and effects on other rules belong to these conclusions together. -/
structure RuleOutcome where
  primary : Judgment
  additional : List Judgment := []
  /-- A supplemental path for this conclusion must also satisfy the
      named mandatory clause of this rule's positive precondition. -/
  requiredClauses : List (Judgment × String) := []
  attribution : Attribution := .ordinary
  outputs : List (String × Money) := []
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
  rebuts : List Judgment := []
  overrides : List Edge := []

/-- Changes to a named condition are evaluated inside the same fixed point. -/
structure AdmissionChange where
  required : Option ConditionExpr := none
  exception : Option ConditionExpr := none

/-- A local amount amendment retains the very same judgments. A different
    disposition supplies the whole outcome plus the new path's exception. -/
inductive ConsequenceChange where
  | amend (outputs : List (String × Money))
  | replace (outcome : RuleOutcome) (exception : Option ConditionExpr)

structure Revision where
  id : String
  authority : String
  /-- Local order among this rule's alternatives. Larger values come first. -/
  priority : Nat
  admission : AdmissionChange := {}
  consequence : ConsequenceChange := .amend []

/-- Evidence, applicability and institutional authority remain on the
    producer. Replacing its disposition is a single record operation. -/
structure StatutoryRule extends RuleOutcome where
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
  /-- Explicit certification that this path does not exist outside the declared interval. -/
  closedHistory : Bool := false
  anchor : String := "asOf"
  references : List String := []
  delegatedFrom : Option Delegation := none
  authorizes : List String := []
  mutatis : Option MutatisMutandis := none
  /-- Optional evidence of when the substituted grant arose. -/
  adaptedGrantEvent : Option String := none
  interpretiveCommitments : List Commitment := []
  coupledArticleJustification : Option String := none
  protectedParty : Option String := none
  enumeration : Option ListNature := none
  /-- Only the linker generates provenance. -/
  derivedFrom : Option String := none
  revisions : List Revision := []
  /-- Independent grounds for the named norms, local to this producer. -/
  norms : List NormRef := []
  /-- Each named norm must have support in addition to the ordinary body. -/
  normPremises : List NormRef := []
  /-- Explicit assignments to the generated path, never copied from its model. -/
  adaptedNorms : List NormRef := []

/-- A change of disposition supplies every conclusion-dependent effect
    together. State the new path's exception explicitly, including its
    counterproof when it makes a presumption. No independent permission
    to authorize, adapt or support another norm is granted by this operation. -/
def StatutoryRule.replaceOutcome (r : StatutoryRule) (fresh : RuleOutcome)
    (exception : Option ConditionExpr) : StatutoryRule :=
  { r with
    toRuleOutcome := fresh, exc := exception, authorizes := [], norms := []
    mutatis := none, adaptedGrantEvent := none, adaptedNorms := [], revisions := [] }

/-- Quantifies over the complete outcome, including any future fields. -/
theorem StatutoryRule.replaceOutcome_exact (r : StatutoryRule) (fresh : RuleOutcome)
    (exception : Option ConditionExpr) :
    let path := r.replaceOutcome fresh exception
    path.toRuleOutcome = fresh ∧ path.exc = exception ∧
    path.authorizes = [] ∧ path.norms = [] ∧ path.mutatis = none ∧ path.revisions = [] ∧
    path.pre = r.pre ∧ path.normPremises = r.normPremises ∧
    path.source = r.source ∧ path.rank = r.rank ∧ path.anchor = r.anchor :=
  ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem StatutoryRule.replaceOutcome_last (r : StatutoryRule) (x y : RuleOutcome)
    (a b : Option ConditionExpr) :
    (r.replaceOutcome x a).replaceOutcome y b = r.replaceOutcome y b := rfl

/-- The original source, judgment and proof policies remain on the
    producing rule. There is no default reassignment of a burden. -/
def StatutoryRule.counterproof (r : StatutoryRule) : Option ConditionExpr :=
  match r.attribution with
  | .presumption => r.exc
  | _ => none

def StatutoryRule.checkAttribution (r : StatutoryRule) : Except String Unit := do
  match r.attribution with
  | .ordinary => pure ()
  | .legalFiction s =>
    unless hasVisibleText s do throw ("missing fiction scope: " ++ r.id)
  | .presumption =>
    if r.exc.isNone then throw ("missing presumption rebuttal: " ++ r.id)

theorem StatutoryRule.presumption_has_counterproof (r : StatutoryRule)
    (ok : r.checkAttribution = .ok ()) (kind : r.attribution = .presumption) :
    ∃ e, r.counterproof = some e ∧ r.exc = some e := by
  cases h : r.exc with
  | some e => exact ⟨e, by simp [counterproof,kind,h], rfl⟩
  | none => simp [checkAttribution,kind,h,throw,Except.error] at ok

theorem StatutoryRule.fiction_preserves_exceptions (r : StatutoryRule) (s : String) :
    let stated := {r with attribution := .legalFiction s}
    stated.pre = r.pre ∧ stated.exc = r.exc ∧ stated.counterproof = none :=
  ⟨rfl,rfl,rfl⟩

/-- A rule must establish something. Positions and act statuses are projections. -/
def StatutoryRule.premiseDate (r : StatutoryRule) := r.exerciseAt.orElse fun _ => r.establishedAt

/-- A declared rebuttal addresses one public judgment at the rank of
    each producer. Discovery and explanation use the same directed test. -/
def StatutoryRule.addressesRebuttal (attacker : StatutoryRule) (rebutted : Judgment)
    (producer : StatutoryRule) (key : Judgment) : Bool :=
  rebutted.canonical == key.canonical && decide (attacker.rank.atLeast producer.rank)

def StatutoryRule.conclusions (r : StatutoryRule) := r.primary :: r.additional

/-- A negative finding requires a valid standard, failure of the supplied
    criterion and no support for the selected conclusion from any producer.
    The caller chooses the test, not necessarily the whole antecedent.
    It is evaluated negatively with the consuming rule's proponent.
    This is neither a general rule of contraposition nor a test for an
    absent record. It does not assert an explicit denial. -/
def StatutoryRule.unmetRequirementFor (r : StatutoryRule) (criterion : ConditionExpr)
    (key : Judgment) (_owned : key ∈ r.conclusions) : ConditionExpr :=
  .both (.normValid r.id) (.both (.neg criterion) (.neg (.judgment key)))

def StatutoryRule.unmetRequirement (r : StatutoryRule) (criterion : ConditionExpr) :
    ConditionExpr :=
  r.unmetRequirementFor criterion r.primary (.head _)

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
  /-- Also bind and require this rule's primary support in the same group. -/
  entitlementId : Option String := none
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

/-- Declared vocabulary for hypothetical inputs, including conclusions that
    occur only in a replacement. This does not establish any of them. -/
def StatutoryRule.declaredConclusions (r : StatutoryRule) : List Judgment :=
  r.conclusions ++ r.revisions.flatMap fun edit =>
    match edit.consequence with
    | .amend _ => []
    | .replace outcome _ => outcome.primary :: outcome.additional

/-- The statute owns the names of all paths generated from its clauses. -/
def StatutoryRule.declaredIds (r : StatutoryRule) : List String :=
  r.id :: ((r.mutatis.map (·.derivedRuleId)).toList ++ r.revisions.map (·.id))

def StatutePackage.declaredRuleIds (p : StatutePackage) : List String :=
  p.rules.flatMap StatutoryRule.declaredIds

def Authorizes (p c : StatutoryRule) (d : Delegation) : Prop :=
  d.parentId = p.id ∧ p.rank.above c.rank ∧
  d.subject ∈ p.authorizes ∧ [d.parentId,d.subject,d.scope].any isBlankString = false ∧
  c.delegatedFrom = some d

instance (p c : StatutoryRule) (d : Delegation) : Decidable (Authorizes p c d) := by
  unfold Authorizes
  infer_instance

/-- Lean's elaborator checks the unit of both operands of a comparison. -/
scoped infixr:35 " 그리고 " => ConditionExpr.both
scoped infixr:30 " 또는 " => ConditionExpr.either
scoped notation "사실 " key:arg label:arg => ConditionExpr.fact key label
scoped notation "판단 " key:arg => ConditionExpr.judgment key
scoped notation "규범" => StatutoryRule

end LexKernel
