import LexKernel.Semantics.Selection
import LexKernel.Semantics.Compile
import LexKernel.Laws.Statutes.CivilProcedureAct
import LexKernel.Semantics.AmountRange
import LexKernel.Semantics.JudicialConflict
import LexKernel.Semantics.Priority
import LexKernel.Semantics.Specialize

/-! A civil instantiation of the judicial boundary. The registered statute
    controls reach. A separate program must justify any priority. -/
namespace LexKernel.CivilReview
open Semantics Priority JudicialConflict Laws.Statutes.CivilProcedureAct

/-- The amount requested in the later action belongs to its issue. The
    opposing amount and disposition belong to the individual judgment. -/
def queryAmount (i : Issue) : String :=
  "@judicial/civil/" ++ (Lean.toJson [i.address,"civilSetOffQueryWon"]).compress

/-- Only person-specific evidence varies between evaluations of one decision. -/
def observation (r : Candidate) (person key : String) : String :=
  if key == "civilSetOffQueryWon" then queryAmount r.issue else
  let personal := [successor.id,possession.id,custodian.id,litigant.id,beneficiary.id,"civilNamedParty",
    "civilSuccessionDate","civilLaterSameDay","civilSuccessionStatementDate",
    "civilStatementLaterSameDay","civilSuccessionOccurred","civilSuccessionNotStated",
    "civilEarlierSuccessionEstablished"]
  "@judicial/civil/" ++ (Lean.toJson [r.issue.address,r.producer,
    if personal.contains key then person else "",key]).compress

theorem shared_amount (r : Candidate) (person : String) :
    observation r person "civilSetOffQueryWon" = queryAmount r.issue := by rfl

structure Scope where
  person : String
  binding : Judgment
  day : DutyDay

def Scope.support (s : Scope) := s.day.support RULE_CIVPROC_216_BIND.id s.binding

/-- Validate both personal records before narrowing the claim. The amount
    changes a numeric comparison, never the applicable editions or binding. -/
private def prepareScope (r : Candidate) (person : String) (raw : Case) (layer : EvalLayer) :
    Except String (Option WonRange → Scope) := do
  let key := observation r person
  if raw.present (key announced) || (raw.recorded (key announced)).isSome ||
      (raw.timeline.event (key "asOf")).isSome then throw "duplicate civil decision date"
  let c : Case := {
    timeline := ⟨raw.timeline.asOf,fun k =>
      if k == announced then some r.issuedOn else raw.timeline.event (key k)⟩
    fact := raw.fact ∘ key
    slot := raw.slot ∘ key
    assessment := raw.assessment ∘ key
    disclosed := raw.disclosed ∘ key
    evidenceFrom := raw.evidenceFrom ∘ key
    recorded := raw.recorded ∘ key
    procedure := raw.procedure }
  let args : List Grounding.Argument := [⟨"decision",.action,r.producer⟩,
    ⟨"claim",.right,r.issue.objectId⟩,⟨"affected",.party,person⟩]
  let row := r.issue.address
  let request : Grounding.ProfileInput := ⟨Concepts.profile.name,row,args⟩
  let binding ← request.certify [Concepts.profile]
  let some bound := binding.keys.lookup Concepts.binding.template | throw "missing civil binding"
  let (laws,c) ← Grounding.specialize (some binding) [statute] c
  let p ← buildProgram laws c
  return fun portion =>
    -- 216-2-FULL asks whether the prefix through this endpoint is covered.
    let input := match portion with
      | none => c
      | some part => {c with fact := fun k =>
          if k == "civilSetOffQueryWon" then some (.number part.upper) else c.fact k}
    ⟨person,bound,⟨p,input.atRecord,(p.effectsAt input layer).result⟩⟩

structure Finding where
  entry : Candidate
  history : Record
  claimant : Scope
  opponent : Scope

def Finding.issued (f : Finding) := f.history.atIssue f.entry

def Finding.support (f : Finding) :=
  k3And [f.issued,f.claimant.support,f.opponent.support]

theorem Finding.supported (f : Finding) (h : f.support = .tTrue) :
    f.issued = .tTrue ∧ f.claimant.support = .tTrue ∧ f.opponent.support = .tTrue := by
  unfold support at h
  revert h
  generalize f.issued = i, f.claimant.support = a, f.opponent.support = b
  cases i <;> cases a <;> cases b <;> decide

/-- A priority claim has ordered endpoints and cannot migrate to a second issue. -/
def priority (i : Issue) (higher lower : String) : Judgment :=
  .institution "judicial_priority" [i.address,higher,lower]

structure Ground where
  producer : String
  pair : String × String
  support : Truth3

/-- Closing each list is a separate input commitment. -/
structure Coverage where
  openRulings : Bool := true
  openPriorities : Bool := true

structure Audit where
  coverage : Coverage
  current : DutyDay
  findings : List Finding
  grounds : List Ground
  portion : Option WonRange := none

/-- Do not require the target's own support to defeat a potential opponent.
    Every intermediate decision, however, is a source of the next edge. -/
def Audit.order (a : Audit) : Relation (String × String) where
  openWorld := a.coverage.openPriorities
  rows := (a.grounds.map (·.pair)).eraseDups
  membership := fun pair =>
    let source := a.findings.find? (·.entry.producer == pair.1)
    let reasons := a.grounds.filter (·.pair == pair)
    k3And2 ((source.map Finding.support).getD .tFalse) (k3Or (reasons.map (·.support)))

def Audit.conflict (a : Audit) :=
  [true,false].all fun b => a.findings.any fun f => f.entry.affirmed == b && f.support == .tTrue

/-- Different established grounds on one side can answer different opponents. -/
def Audit.wins (a : Audit) (sign : Bool) :=
  let yes := a.findings.filter fun f => f.entry.affirmed == sign && f.support == .tTrue
  let r := a.order
  !a.coverage.openRulings && !yes.isEmpty && a.findings.all fun f => f.entry.affirmed == sign || f.support == .tFalse ||
    yes.any fun g => stronger r g.entry.producer f.entry.producer

def Audit.answer (a : Audit) : Truth3 :=
  match a.wins true,a.wins false with
  | true,false => .tTrue
  | false,true => .tFalse
  | _,_ => .tUnknown

/-- Even an unresolved opponent requires an established, strictly stronger reply. -/
theorem Audit.reply (a : Audit) (b : Bool) (won : a.wins b = true)
    (f : Finding) (mem : f ∈ a.findings) (other : f.entry.affirmed ≠ b)
    (possible : f.support ≠ .tFalse) :
    ∃ g ∈ a.findings, g.entry.affirmed = b ∧ g.support = .tTrue ∧
      stronger a.order g.entry.producer f.entry.producer = true := by
  unfold wins at won
  have h := List.all_eq_true.mp (Bool.and_eq_true_iff.mp won).2 f mem
  simp only [Bool.or_eq_true,beq_iff_eq,other,possible,false_or,List.any_eq_true,
    List.mem_filter,Bool.and_eq_true] at h
  obtain ⟨g,⟨hg,sign,yes⟩,strong⟩ := h
  exact ⟨g,hg,sign,yes,strong⟩

/-- Mutual victory is impossible even when the comparison graph contains
    cycles. Take a maximal supported finding and ask the other side to defeat it. -/
theorem Audit.no_double_win (a : Audit) (pos : a.wins true = true) :
    a.wins false = false := by
  cases neg : a.wins false with
  | false => rfl
  | true =>
    let live := a.findings.filter (fun f => f.support == .tTrue)
    have nonempty : live ≠ [] := by
      have someYes := (Bool.and_eq_true_iff.mp (Bool.and_eq_true_iff.mp pos).1).2
      simp at someYes
      obtain ⟨x,hx,_,sx⟩ := someYes
      intro hempty
      have mem : x ∈ live := List.mem_filter.mpr ⟨hx,beq_iff_eq.mpr sx⟩
      simp [hempty] at mem
    obtain ⟨f,hf,top⟩ := maximal a.order (fun f => f.entry.producer) live nonempty
    have mem := List.mem_filter.mp hf
    have supported : f.support = .tTrue := eq_of_beq mem.2
    have win : a.wins (!f.entry.affirmed) = true := by
      cases f.entry.affirmed <;> assumption
    obtain ⟨g,hg,_,sg,above⟩ := a.reply _ win f mem.1
      (by cases f.entry.affirmed <;> decide) (by simp [supported])
    have lower := top g (List.mem_filter.mpr ⟨hg,beq_iff_eq.mpr sg⟩)
    exact absurd above (by simp [lower])

theorem Audit.open_rulings (a : Audit) (h : a.coverage.openRulings = true) :
    a.answer = .tUnknown := by simp [answer,wins,h]

/-- A non-monetary question has one audit with no numeric bounds. -/
structure Review where
  first : Audit
  rest : List Audit

def Review.parts (r : Review) := r.first :: r.rest
def Review.findings (r : Review) := r.parts.flatMap (·.findings)
def Review.current (r : Review) := r.first.current
def Review.grounds (r : Review) := r.first.grounds
def Review.conflict (r : Review) := r.parts.any Audit.conflict

/-- Disagreement, a gap, or an unresolved part blocks a whole-claim answer. -/
def Review.answer (r : Review) : Truth3 :=
  if r.parts.all (fun a => a.answer == r.first.answer) then r.first.answer else .tUnknown

theorem Review.unanimous (r : Review) (settled : r.answer ≠ .tUnknown)
    (a : Audit) (mem : a ∈ r.parts) : a.answer = r.answer := by
  unfold answer at *
  split
  · rename_i h
    exact eq_of_beq (List.all_eq_true.mp h a mem)
  · rename_i h
    simp [h] at settled

private def isPriority : Judgment → Bool
  | .institution "judicial_priority" _ => true
  | _ => false

/-- A priority may depend on ordinary grounds and receive attacks. Its
    unfiltered support cannot feed another rule or attack another path.
    Only Audit.order composes comparisons, after reviewing the endpoints. -/
private def checkComparisons (rules : List StatutoryRule) : Except String Unit := do
  let comparisons := rules.filter (fun r => r.claims.any isPriority)
  let ids := comparisons.map (·.id)
  for r in comparisons do
    if !r.additional.isEmpty || !r.overrides.isEmpty || !r.rebuts.isEmpty ||
        r.transition.isSome || r.scopedEffect.isSome || r.obligation.isSome then
      throw "expected a terminal priority"
  for r in rules do
    if r.normPremises.any (fun n => isPriority n.key) || r.leaves.any (fun
        | .judgment k | .supportedBy _ k => isPriority k
        | .normValid id => ids.contains id
        | _ => false) then
      throw "unreviewed priority used as a premise"

private def amountAt (c : Case) (key : String) : Except String (Option Nat) := do
  match c.fact key with
  | none | some .absent => return none
  | some (.number n) =>
    if n < 0 then throw "negative civil amount"
    return some n.toNat
  | _ => throw "expected an exact civil amount"

/-- Optional limits narrow, but cannot enlarge, the part reached by a
    decision. An absent limit leaves the statutory test unchanged. -/
abbrev Limits := List (String × WonRange)

private def review (coverage : Coverage) (i : Issue) (entries : List Candidate) (raw : Case)
    (limits : Limits) (history : Record) (current : DutyDay) (layer : EvalLayer) :
    Except String Review := do
  checkComparisons current.program.editions
  let selected := entries.filter fun r => r.issue == i && r.recorded.le history.knownAt
  let names := selected.map Candidate.producer
  let ids := limits.map Prod.fst
  unless ids.eraseDups == ids && ids.all names.contains do throw "invalid civil portion"
  let mut grounds := []
  for r in current.program.editions do
    for k in r.claims do
      if let .institution "judicial_priority" args := k then
        let [issue,x,y] := args | throw "invalid priority arguments"
        if issue == i.address then
          if x == y || [x,y].any (fun id =>
              !entries.any (fun e => e.issue == i && e.producer == id)) then
            throw "invalid priority endpoints"
          if names.contains x && names.contains y then
            grounds := Ground.mk r.id (x,y) (current.support r.id k) :: grounds
  let prepared ← selected.mapM fun r => do
    let claimant ← prepareScope r i.claimant raw layer
    let opponent ← prepareScope r i.opponent raw layer
    return (r,claimant,opponent)
  let examine := fun (portion : Option WonRange) =>
    let findings := prepared.filterMap fun (r,claimant,opponent) => do
      if let some bound := limits.lookup r.producer then
        guard (portion.any fun p => bound.contains p.upper)
      return Finding.mk r history (claimant portion) (opponent portion)
    Audit.mk coverage current findings grounds portion
  let visible := raw.atRecord
  let some total ← amountAt visible (queryAmount i) | do
    unless limits.isEmpty do throw "missing civil query amount for limited portions"
    return ⟨examine none,[]⟩
  if h : 0 < total then
    let amounts ← selected.filterMapM fun r =>
      amountAt visible (observation r "" "civilSetOffOpposedWon")
    let cuts := amounts ++ limits.flatMap (fun (_,p) => [p.lower,p.upper])
    let claim : WonRange := ⟨0,total,h⟩
    let first :: rest := claim.split cuts | throw "empty civil partition"
    return ⟨examine (some first),rest.map (fun p => examine (some p))⟩
  else throw "empty civil query amount"

private def fromCandidates (q : ReviewRequest (Coverage × List Candidate × Limits)) :
    Except String (Reviewed Review Review.answer) := do
  let ⟨i,(coverage,entries,limits),before,after,raw,layer⟩ := q
  if !raw.derivedKeys.isEmpty || i.claimant == i.opponent then throw "invalid civil review record"
  runWith i entries before after raw layer (fun _ => true) (review coverage i entries raw limits) Review.answer

abbrev Result (coverage : Coverage) (i : Issue) (entries : List Candidate)
    (before after : List StatutePackage) (raw : Case) (layer : EvalLayer) (limits : Limits) :=
  Certified fromCandidates ⟨i,(coverage,entries,limits),before,after,raw,layer⟩

def run (coverage : Coverage) (i : Issue) (entries : List Candidate) (before after : List StatutePackage) (raw : Case)
    (layer := EvalLayer.pleadingClosure) (limits : Limits := []) :
    Except String (Result coverage i entries before after raw layer limits) :=
  certifyReview fromCandidates ⟨i,(coverage,entries,limits),before,after,raw,layer⟩

theorem Result.replay {coverage i entries before after raw layer limits}
    (r : Result coverage i entries before after raw layer limits) :
    run coverage i entries before after raw layer limits = .ok r := r.rerun

end LexKernel.CivilReview
