import LexKernel.Semantics.Editions
import LexKernel.Semantics.ReplaySchedule
import LexKernel.Semantics.ObservationKeys

/-! Recognize a reported bearer within the same edition as its reader. -/
namespace LexKernel

/-- With no static assignment, input may name a party in the rule or a procedural role. -/
def StatutoryRule.acceptsBearer (r : StatutoryRule) (who : String) : Bool :=
  ["$proponent","$opponent",r.proponent].contains who ||
  r.conclusions.any (fun
    | .position p =>
      let (_,a,b,_) := positionParts p
      a == who || b == who
    | _ => false) ||
  r.leaves.any (fun | .slot (.proof s) => s.bearer == who | _ => false)

/-- A second inquiry can read a proof report made by the proponent of
    its active source. Require the exact judgment path and shared fact.
    This never assigns risk or imports a party into a fromRecord policy. -/
def StatutoryRule.readsProofReport (r : StatutoryRule) (active : List StatutoryRule)
    (key who : String) : Bool :=
  r.leaves.any fun
    | .supportedBy id conclusion => active.any fun source =>
      source.id == id && source.proponent == who &&
      source.claims.contains conclusion.canonical &&
      source.leaves.any (fun | .fact k _ _ _ _ _ => k == key | _ => false)
    | _ => false

def StatutoryRule.recognizesReport (r : StatutoryRule) (rules : List StatutoryRule)
    (k who : String) (policy : FactFallback) : Bool :=
  r.acceptsBearer who || (policy == .leaveOpen && r.readsProofReport rules k who)

/-- Every active reader must recognize a submitted failed proof. A fixed
    statutory assignment has its own policy, independent of the report. -/
def Program.unknownBearer (p : Program) (c : Case) : Option String :=
  p.rules.findSome? fun r => r.leaves.findSome? fun
    | .fact key _ _ none none policy =>
      match evidence c key with
      | some (.unproven who _) =>
        if r.recognizesReport p.rules key who policy then none else some key
      | _ => none
    | _ => none

def Program.unknownBearerAt (p : Program) (c : Case) (date : Date) : Option String :=
  let (edition,input) := p.atOccurrence c date
  edition.unknownBearer input

/-- Only a visible failed proof requires a bearer check. The occurrence
    projection can hide a report at its onset but cannot introduce one. -/
def ObservationKeys.hasBurdenReport (v : ObservationKeys) (c : Case) : Bool :=
  v.flags.any fun k => match evidence c k with
    | some (.unproven ..) => true
    | _ => false

def Program.checkReports (p : Program) (v : ObservationKeys) (c : Case) : Except String Unit :=
  if v.hasBurdenReport c then
    match (p.unknownBearer c).orElse fun _ =>
        (p.replaySchedule c).days.findSome? (p.unknownBearerAt c) with
    | none => .ok ()
    | some k => .error ("unknown burden bearer: " ++ k)
  else .ok ()

/-- Check the same days as evaluation, with the record adjusted to each
    occurrence. An expired source cannot vouch for a report today. -/
theorem Program.reports_checked_iff (p : Program) (v : ObservationKeys) (c : Case)
    (has : v.hasBurdenReport c = true) :
    p.checkReports v c = .ok () ↔
      p.unknownBearer c = none ∧
      ∀ date ∈ (p.replaySchedule c).days, p.unknownBearerAt c date = none := by
  rw [← List.findSome?_eq_none_iff]
  unfold checkReports
  rw [if_pos has]
  cases p.unknownBearer c <;>
    cases (p.replaySchedule c).days.findSome? (p.unknownBearerAt c) <;> simp [Option.orElse]

private theorem Program.admittedReader (p : Program) (c : Case)
    (ok : p.unknownBearer c = none) (r : StatutoryRule) (active : r ∈ p.rules)
    {k label who : String} {std : Option ProofStandard} {level : ProofStandard} {policy : FactFallback}
    (uses : ConditionExpr.fact k label std none none policy ∈ r.leaves)
    (report : evidence c k = some (.unproven who level)) :
    r.recognizesReport p.rules k who policy = true := by
  have h := List.findSome?_eq_none_iff.mp (List.findSome?_eq_none_iff.mp ok r active) _ uses
  cases e : r.recognizesReport p.rules k who policy <;> simp [report,e] at h ⊢

/-- For a declared key, even the optimization that skips records with
    no reports cannot let an unrecognized bearer affect a past result. -/
theorem Program.accepted_report_at_occurrence {p : Program} {c : Case} {v : ObservationKeys}
    (ok : p.checkReports v c = .ok ()) (date : Date) (day : date ∈ (p.replaySchedule c).days)
    (r : StatutoryRule) (active : r ∈ (p.atOccurrence c date).1.rules)
    {k label who : String} {std : Option ProofStandard} {level : ProofStandard} {policy : FactFallback}
    (flag : k ∈ v.flags)
    (uses : ConditionExpr.fact k label std none none policy ∈ r.leaves)
    (report : evidence (c.atExercise date) k = some (.unproven who level)) :
    r.recognizesReport (p.atOccurrence c date).1.rules k who policy = true := by
  have raw : evidence c k = some (.unproven who level) := by
    cases later : (c.evidenceFrom k).any (date.lt ·) <;>
      simp [Case.atExercise,evidence,later] at report ⊢
    exact report
  have has : v.hasBurdenReport c = true := by
    exact List.any_eq_true.mpr ⟨k,flag,by simp [raw]⟩
  have accepted := ((p.reports_checked_iff v c has).mp ok).2 date day
  exact (p.atOccurrence c date).1.admittedReader (c.atExercise date) accepted r active uses report

end LexKernel
