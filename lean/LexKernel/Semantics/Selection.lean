import LexKernel.Semantics.RecordAdmission
import LexKernel.Semantics.Editions
import LexKernel.Semantics.Declarations

/-! Select an edition and check the record without lowering or evaluating any conditions. -/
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

private def checkInquiryFlags (inputs : List InputConstraint) (c : Case) : Except String Unit := do
  for check in inputs do
    if let .assessmentContext _ flag := check then
      -- This switch selects a hearing. It never has a proof grade or burden.
      match c.fact flag with
      | none | some (.flag _) => pure ()
      | _ => throw ("expected boolean inquiry context: " ++ flag)

private def diagnose (inputs : List InputConstraint) (tables : List BiTemporalTable)
    (c : Case) : Except String (List InputDiagnostic) := do
  let mut warnings : List InputDiagnostic := []
  for check in inputs do
    match check with
    | .assessmentContext key flag =>
      if (c.assessment key).isSome && !Inquiry.enabled c flag then
        throw ("assessment " ++ key ++ " requires explicit context: " ++ flag)
    | .retired key replacements =>
      if (c.fact key).isSome then
        throw ("retired fact: " ++ key ++ " -> " ++ String.intercalate ", " replacements)
    | .tableKey id k =>
      let some t := tables.find? (·.id == id)
        | throw ("unknown table " ++ id)
      c.checkSelector k (fun token => t.rows.any (·.matchKeys.contains (k,token)))
    | .nonnegative id keys =>
      for k in keys do
        match c.fact k with
        | some (.number n) => if n < 0 then throw (id ++ ": negative " ++ k)
        | some (.wonInterval i) =>
          unless i.val.lo.any (· ≥ 0) do
            throw (id ++ ": invalid interval " ++ k)
        | none | some .absent => pure ()
        | _ => throw (id ++ ": invalid number " ++ k)
    | .redundant id primary fallback =>
      if primary.any c.present && fallback.any c.present then warnings := .redundant id :: warnings
    | .ratio id a b pct tolerance =>
      match c.fact a, c.fact b, c.fact pct with
      | some (.number x), some (.number y), some (.number z) =>
        if x == 0 then warnings := .undefinedRatio id :: warnings
        else if ((y-x)*10000 - x*z*100).natAbs > x.natAbs*tolerance then
          warnings := .ratioMismatch id :: warnings
      | _,_,_ => pure ()
  return warnings

def inputDiagnostics (packages : List StatutePackage) (c : Case) : Except String (List InputDiagnostic) := do
  let inputs := packages.flatMap (·.inputs)
  checkInquiryFlags inputs c
  diagnose inputs (packages.flatMap (·.tables)) c

/-- A lookup declares the selector vocabulary even without a separate
    package constraint. Each token belongs to at least one possible reader.
    An explicit tableKey can further narrow it to one particular table.
    Row availability at a given date remains a quantity question. -/
private def checkSelectors (v : ObservationKeys) (tables : List BiTemporalTable)
    (c : Case) : Except String Unit := do
  for k in v.selectors do
    let readers := v.tableReads.filter (·.selector == k) |>.map (·.table)
    c.checkSelector k (fun token => tables.any fun t =>
      readers.contains t.id && t.rows.any (·.matchKeys.contains (k,token)))

/-- A checked stage already has all of its paths. Expanding those paths
    again would mistake generated rows for declarations. -/
def Case.rostersFor (c : Case) (editions : List StatutoryRule) : List (String × Roster) :=
  let active := (editions.filter (·.activeAt c)).filterMap (·.roster)
  c.rosters.filter (fun (k,_) => active.any (·.id == k))

/-- Raw declarations are expanded only for callers without a checked set.
    Failure to expand cannot authorize a stage. Validation checks the entire
    program separately, including any unused roster in the submission. -/
def Case.stageRosters (c : Case) (declarations : List StatutoryRule) :
    List (String × Roster) :=
  if c.rosters.isEmpty then [] else
  match expandDeclarations declarations with
  | .error _ => c.rosters
  | .ok rules => c.rostersFor rules

theorem Case.stageRosters_mem (c : Case) (declarations rules : List StatutoryRule)
    (expanded : expandDeclarations declarations = .ok rules) (row : String × Roster) :
    row ∈ c.stageRosters declarations ↔ row ∈ c.rosters ∧
      ((rules.filter (·.activeAt c)).filterMap (·.roster)).any (·.id == row.1) = true := by
  cases h : c.rosters <;> simp [stageRosters,rostersFor,h,expanded,List.mem_filter]

/-- A temporal selection and its own diagnostics. The visibility proof
    ties this particular observation to the caller's raw record. -/
structure SelectedInput (raw : Case) (candidates : List StatutoryRule := []) where
  private mk ::
  program : Program
  input : Case
  diagnostics : List InputDiagnostic
  visible : input = raw.atRecord

/-- Selection reads only the linked declaration set and the new record.
    Prospective links cannot be supplied in place of ordinary selection. -/
def DeclarationSet.select {candidates : List StatutoryRule}
    (declarations : DeclarationSet candidates) (raw : Case) (slice : List String) :
    Except String (SelectedInput raw candidates) := do
  let allRules := declarations.rules
  checkInquiryFlags declarations.inputs raw
  declarations.observations.checkRecord raw
  let c := raw.atRecord
  let editions := allRules.filter fun r => slice.isEmpty || slice.contains r.id
  let program := programAtRecord editions declarations.tables declarations.externalPremises
    declarations.inquiries (!slice.isEmpty) c
  let rules := program.rules
  checkRosters rules c.rosters
  checkSelectors declarations.observations declarations.tables c
  let diagnostics ← diagnose declarations.inputs declarations.tables c
  for r in rules do
    for leaf in r.leaves do
      if let .fact key _ _ bearer role policy := leaf then
        if let some (.unproven who _) := evidence c key then
          if bearer.isNone && role.isNone && !r.acceptsBearer who &&
              !(policy == .leaveOpen && r.readsProofReport rules key who) then
            throw ("unknown burden bearer: " ++ key)
  let ids := rules.map (·.id)
  unless ids.eraseDups.length == ids.length && slice.all (ids.contains ·) do
    throw "duplicate or unavailable rule"
  return ⟨program,c,diagnostics,rfl⟩

def Case.checkSubmission (c : Case) (laws : List StatutePackage) : Except String Unit :=
  c.checkOriginal (laws.flatMap StatutePackage.stipulable)

theorem Case.checkSubmission_iff (c : Case) (laws : List StatutePackage) :
    c.checkSubmission laws = .ok () ↔
      c.derivedKeys = [] ∧ (c.stipulations.map (·.1.canonical)).Nodup ∧
      ∀ s ∈ c.stipulations, ∃ m ∈ laws, ∃ k ∈ m.stipulable, k.canonical = s.1.canonical := by
  have test (b : Bool) (ok : Except String Unit) (msg : String) :
      (if b then ok else .error msg) = .ok () ↔ b = true ∧ ok = .ok () := by
    cases b <;> simp
  simp only [checkSubmission,checkOriginal,test]
  simp [List.mem_flatMap, List.any_eq_true, List.all_eq_true]

/-- The reference computation, including diagnostics and the particular
    visible record. Its projection is the public mathematical builder. -/
def selectInput (packages : List StatutePackage) (raw : Case)
    (slice : List String := []) : Except String (SelectedInput raw) := do
  (← linkDeclarations packages).select raw slice

def buildProgram (packages : List StatutePackage) (c : Case)
    (slice : List String := []) : Except String Program :=
  (selectInput packages c slice).map (·.program)

end LexKernel
