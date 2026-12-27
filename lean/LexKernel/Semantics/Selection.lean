import LexKernel.Semantics.RecordAdmission
import LexKernel.Semantics.Program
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

private def diagnose (inputs : List InputConstraint) (tables : List BiTemporalTable)
    (c : Case) : Except String (List InputDiagnostic) := do
  let mut warnings : List InputDiagnostic := []
  for check in inputs do
    match check with
    | .assessmentContext key flag =>
      -- This switch selects a hearing. It never has a proof grade or burden.
      match c.fact flag with
      | none | some (.flag _) => pure ()
      | _ => throw ("expected boolean inquiry context: " ++ flag)
      if (c.assessment key).isSome && !Inquiry.enabled c flag then
        throw ("assessment " ++ key ++ " requires explicit context: " ++ flag)
    | .retired key replacements =>
      if (c.fact key).isSome then
        throw ("retired fact: " ++ key ++ " -> " ++ String.intercalate ", " replacements)
    | .tableKey id k =>
      let some t := tables.find? (·.id == id)
        | throw ("unknown table " ++ id)
      if let some value := c.fact k then
        let .text token := value | throw ("invalid table key " ++ k)
        unless t.rows.any (fun row => row.matchKeys.contains (k,token)) do
          throw ("unknown table key " ++ k)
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

def inputDiagnostics (packages : List StatutePackage) (c : Case) : Except String (List InputDiagnostic) :=
  diagnose (packages.flatMap (·.inputs)) (packages.flatMap (·.tables)) c

/-- A partial historical series is an evidence gap. Explicit test slices
    intentionally close their boundary. Both selections use the same policy. -/
def coverageAt (allRules rules : List StatutoryRule)
    (keys : List Judgment) (closedSlice : Bool) : List (Judgment × List String) :=
  if closedSlice then [] else keys.filterMap fun k => do
    guard (!rules.any (fun r => r.claims.contains k))
    let missing := allRules.filter fun r => !r.closedHistory && r.claims.contains k
    guard (!missing.isEmpty)
    return (k, (missing.map (·.source.id)).eraseDups)

def StatutoryRule.activeAt (r : StatutoryRule) (c : Case) : Bool :=
  r.source.isEffectiveOn (c.anchor r.anchor)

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

def Judgment.assessesAct : Judgment → Bool
  | .finding .. | .validity _ .valid | .validity _ .void => true
  | _ => false

/-- Complete the public vocabulary for the implicit two-sided reads made
    by act assessments. Undeclared alternatives remain unsupported. -/
def opposingActKeys (keys : List Judgment) (editions : List StatutoryRule) : List Judgment :=
  let questions := keys.filter Judgment.assessesAct
  (editions.flatMap StatutoryRule.claims).filter fun k =>
    k.assessesAct && questions.any (k.conflicts ·)

theorem opposingActKeys_iff (keys : List Judgment) (editions : List StatutoryRule) (k : Judgment) :
    k ∈ opposingActKeys keys editions ↔
      (∃ r ∈ editions, k ∈ r.claims) ∧ k.assessesAct = true ∧
      ∃ q, (q ∈ keys ∧ q.assessesAct = true) ∧ k.conflicts q = true := by
  simp only [opposingActKeys, List.mem_filter, List.mem_flatMap, Bool.and_eq_true, List.any_eq_true]

/-- Keep the earlier indices when selecting rules at an occurrence. -/
def selectionKeys (editions rules : List StatutoryRule)
    (external retained : List Judgment) : List Judgment :=
  let reads := rules.flatMap fun r => r.claims ++ r.rebuts.map Judgment.canonical ++
    r.leaves.filterMap (fun | .judgment k | .supportedBy _ k => some k.canonical | _ => none)
  let current := reads ++ external.filter Judgment.assessesAct
  let opponents := opposingActKeys (retained ++ current) editions
  retained ++ ((current ++ opponents).filter (!retained.contains ·)).eraseDups

theorem selectionKeys_retains (editions rules : List StatutoryRule)
    (external retained : List Judgment) (i : Nat) (h : i < retained.length) :
    (selectionKeys editions rules external retained)[i]? = retained[i]? := by
  simp only [selectionKeys, List.getElem?_append_left h]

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
  declarations.observations.checkRecord raw
  let c := raw.atRecord
  let editions := allRules.filter fun r => slice.isEmpty || slice.contains r.id
  let rules := bindNorms editions (editions.filter (·.activeAt c))
  checkRosters rules c.rosters
  checkNumericFacts rules c
  let diagnostics ← diagnose declarations.inputs declarations.tables c
  for r in rules do
    for leaf in r.leaves do
      if let .fact key _ _ bearer role policy := leaf then
        if (c.fact key).isSome && (evidence c key).isNone then throw ("expected boolean evidence: " ++ key)
        if let some (.unproven who _) := evidence c key then
          if bearer.isNone && role.isNone && !r.acceptsBearer who &&
              !(policy == .leaveOpen && r.readsProofReport rules key who) then
            throw ("unknown burden bearer: " ++ key)
  let ids := rules.map (·.id)
  unless ids.eraseDups.length == ids.length && slice.all (ids.contains ·) do
    throw "duplicate or unavailable rule"
  let externalPremises := declarations.externalPremises
  let keys := selectionKeys editions rules externalPremises []
  let uncovered := coverageAt allRules rules keys (!slice.isEmpty)
  let program : Program := ⟨rules,keys,declarations.tables,uncovered,editions,
    !slice.isEmpty,externalPremises,[],declarations.inquiries⟩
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
