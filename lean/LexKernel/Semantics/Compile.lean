import LexKernel.Semantics.Inquiries
import LexKernel.Semantics.Norms
import LexKernel.Semantics.Quantity
import LexKernel.Semantics.QuantitySchema
import LexKernel.Semantics.RefEvaluator
import LexKernel.Semantics.Relations

namespace LexKernel
open Semantics

def ConditionExpr.replaceClause (key : String) (replacement : ConditionExpr) :
    ConditionExpr → ConditionExpr
  | .both l r => .both (replaceClause key replacement l) (replaceClause key replacement r)
  | .either l r => .either (replaceClause key replacement l) (replaceClause key replacement r)
  | .neg a => .neg (replaceClause key replacement a)
  | .guarded ks a b => .guarded ks (replaceClause key replacement a) (replaceClause key replacement b)
  | .clause k b => if k == key then replacement else .clause k (replaceClause key replacement b)
  | a => a

/-- A mandatory positive premise cannot be bypassed by choosing another
    branch. Negation never establishes the presence of such a premise. -/
private def requiresPositive (matchesPremise : ConditionExpr → Bool) : ConditionExpr → Bool
  | .both a b => requiresPositive matchesPremise a || requiresPositive matchesPremise b
  | .either a b | .guarded _ a b => requiresPositive matchesPremise a && requiresPositive matchesPremise b
  | clause@(.clause _ body) => matchesPremise clause || requiresPositive matchesPremise body
  | leaf => matchesPremise leaf

def expandMutatis (rules : List StatutoryRule) : Except String (List StatutoryRule) := do
  let mut expanded := rules
  for r in rules do
    if !r.adaptedNorms.isEmpty && r.mutatis.isNone then
      throw s!"{r.id}: norm without an adaptation"
    if r.adaptedGrantEvent.isSome && r.mutatis.isNone then
      throw s!"{r.id}: missing adaptation for dated grant"
    if let some spec := r.mutatis then
      let some target := rules.find? (·.id == spec.targetRuleId)
        | throw s!"{r.id}: unresolved reference"
      if target.mutatis.isSome || expanded.any (·.id == spec.derivedRuleId) then
        throw s!"{r.id}: cyclic, nested or duplicate reference"
      unless (target.pre.leaves.filter (fun | .clause k _ => k == spec.replaceClause | _ => false)).length == 1 do
        throw s!"{r.id}: missing or ambiguous clause"
      unless requiresPositive (fun | .clause k _ => k == spec.replaceClause | _ => false) target.pre do
        throw s!"{r.id}: adaptation requires a mandatory positive clause"
      let overrideTarget ← match target.overrides,spec.newOverrideTarget with
        | [],none => pure id
        | _::_,some k => do
          unless rules.any (·.id == k) do throw s!"{r.id}: unknown adapted override target"
          pure (fun (_ : String) => k)
        | _,_ => throw s!"{r.id}: override target must correspond to an inherited edge"
      let transition := target.transition.map fun s => {s with power := r.id}
      let replacement ← match transition, r.adaptedGrantEvent with
        | some s, some k => do
          if isBlankString k then throw s!"{r.id}: empty grant event"
          pure <| ConditionExpr.guarded [k]
            (.both s.authorization (.temporal (.onOrBefore k s.event))) s.authorization
        | none, some _ => throw s!"{r.id}: dated grant requires a transition"
        | some s, none => pure s.authorization
        -- The adapting rule supplies its own activation, with its burden,
        -- exception, supporting norms and defeats. Another producer of
        -- the same public judgment cannot activate this provision.
        | none, none => pure (.supportedBy r.id r.primary)
      expanded := expanded ++ [{ target with
        id := spec.derivedRuleId, title := r.title ++ " (준용 전개)"
        -- Only the adapting provision certifies the coverage of its edition.
        source := r.source, closedHistory := r.closedHistory
        -- Borrowing a rule does not confer its rank or its power to delegate.
        rank := r.rank, delegatedFrom := r.delegatedFrom, authorizes := []
        derivedFrom := some target.id, transition
        transitionExpiry := none
        norms := r.adaptedNorms, adaptedNorms := []
        pre := ConditionExpr.replaceClause spec.replaceClause replacement target.pre
        references := [target.id, r.id], coupledArticleJustification := none
        overrides := target.overrides.map fun edge => {edge with target := overrideTarget edge.target} }]
  return expanded

structure Program where
  rules : List StatutoryRule
  keys : List Judgment
  tables : List BiTemporalTable
  /-- A missing version of a registered producer is a gap in this corpus. -/
  uncovered : List (Judgment × List String) := []
  /-- All source editions permitted by this request, prior to temporal selection. -/
  editions : List StatutoryRule := []
  closedSlice : Bool := false
  /-- Declared inputs without a producer in any registered edition. These
      are open questions, not missing historical versions. -/
  externalPremises : List Judgment := []
  /-- Set only in dated compilation. Legal inputs cannot stipulate a private path. -/
  accrued : List ((String × Judgment) × Truth3) := []
  /-- Questions share the procedural context declared by their package. -/
  inquiries : List Inquiry := []

/-- Questions remain addressable across editions, even when an earlier rule
    is no longer selected. Only selected proof slots supply a threshold. -/
def Program.declarationRules (p : Program) : List StatutoryRule :=
  if p.editions.isEmpty then p.rules else p.editions

/-- Expanded rules and the exact schema derived from those rules.
    This record alone does not certify that the public links are closed. -/
structure DeclarationSet where
  private mk ::
  rules : List StatutoryRule
  observations : ObservationKeys
  schema : observations = ObservationKeys.ofRules rules

/-- Check the complete, expanded vocabulary of stages reading one case.
    The identity of an observation survives module and edition boundaries. -/
private def checkedObservations (rules : List StatutoryRule) : Except String DeclarationSet := do
  checkRosterSchema rules
  let observations := ObservationKeys.ofRules rules
  observations.check
  checkObservationSchema (rules.flatMap StatutoryRule.leaves) (rules.flatMap StatutoryRule.inputs)
  return ⟨rules,observations,rfl⟩

def checkSharedObservations (rules : List StatutoryRule) : Except String Unit :=
  discard (checkedObservations rules)

def StatutoryRule.claims (r : StatutoryRule) :=
  r.conclusions.map Judgment.canonical

/-- Public references may be supplied by a producer or an external premise.
    A private named support path is never a stipulable judgment. -/
def ConditionExpr.stipulationKeys (a : ConditionExpr) : List Judgment :=
  a.leaves.filterMap fun | .judgment k => some k.canonical | _ => none

def StatutoryRule.publicPremises (r : StatutoryRule) :=
  r.pre.stipulationKeys ++ (r.exc.map ConditionExpr.stipulationKeys).getD []

/-- Private witnesses are ordinary judgment rows. Public stipulations cannot write them. -/
def Program.origins (p : Program) : List (String × Judgment) :=
  let queried := (p.rules.flatMap StatutoryRule.leaves).filterMap (fun
    | .supportedBy id k => some (id,k.canonical)
    | _ => none)
  let attacked := (p.rules.flatMap (·.rebuts)).map Judgment.canonical
  let contested := p.rules.flatMap fun r =>
    (r.claims.filter (attacked.contains ·)).map (r.id,·)
  (queried ++ contested).eraseDups

/-- Share the ordered witness list within a compilation or projection.
    Indexing by the program prevents reusing today's witnesses at an earlier
    exercise or in a different slice. Every instance has exactly one value. -/
class Program.OriginTable (p : Program) where
  paths : List (String × Judgment)
  exactPaths : paths = p.origins

instance Program.originTable (p : Program) : p.OriginTable := ⟨p.origins, rfl⟩

theorem Program.originTable_unique (p : Program) (t : p.OriginTable) :
    t = p.originTable := by
  cases t with
  | mk paths h => subst paths; rfl

/-- A gap concerns a declared edition absent from this selection. -/
def Program.missingEdition (p : Program) (id : String) (matchesRule : StatutoryRule → Bool) : Bool :=
  !p.closedSlice && !p.rules.any (·.id == id) &&
    p.editions.any (fun r => !r.closedHistory && r.id == id && matchesRule r)

/-- An alternative producer of the public conclusion cannot supply the named witness. -/
def Program.missingOrigin (p : Program) (id : String) (k : Judgment) : Bool :=
  p.missingEdition id (fun r => r.claims.contains k.canonical)

/-- A missing edition must not turn into an out-of-bounds index that
    would make negation succeed or become valid after appending a rule. -/
def Program.validityAtom (p : Program) (id : String) : CoreAtom :=
  match p.rules.findIdx? (·.id == id) with
  | some i => .normValid i
  | none => .fixedJudgment (if p.missingEdition id (fun _ => true) then .tUnknown else .tFalse)

theorem Program.validityAtom_index (p : Program) (id : String) (i : Nat)
    (row : p.validityAtom id = .normValid i) : ∃ h : i < p.rules.length, p.rules[i].id = id := by
  unfold validityAtom at row
  split at row
  · rename_i j found
    cases row
    obtain ⟨h,ok,_⟩ := List.findIdx?_eq_some_iff_getElem.mp found
    exact ⟨h, by simpa using ok⟩
  · contradiction

theorem Program.validityAtom_gap (p : Program) (id : String)
    (absent : p.rules.any (·.id == id) = false) :
    p.validityAtom id = .fixedJudgment
      (if !p.closedSlice && p.editions.any (fun r => !r.closedHistory && r.id == id)
       then .tUnknown else .tFalse) := by
  have missing : p.rules.findIdx? (·.id == id) = none := by
    simpa [List.findIdx?_eq_none_iff] using absent
  simp [validityAtom,missing,missingEdition,absent]

/-- A query can name an unavailable version or even a nonexistent producer.
    Validate the canonical claim against the active row before looking in
    either block. A failed lookup must never address the first judgment. -/
@[nospecialize] def Program.supportTruth (p : Program) [table : p.OriginTable] (result : RefEvalResult) (r : StatutoryRule)
    (k : Judgment) : Truth3 :=
  let key := k.canonical
  if !r.claims.contains key then .tFalse else
  match p.rules.findIdx? (fun a => a.id == r.id && a.claims.contains key) with
  | none => if p.missingOrigin r.id k then .tUnknown else .tFalse
  | some i =>
    match table.paths.findIdx? (· == (r.id,key)) with
    | none => result.ruleTruth i
    | some j => result.ruleTruth (p.rules.length + p.keys.length + j)

/-- Even a result with all bits set cannot create a producer or give an
    existing producer a conclusion absent from its declaration. -/
theorem Program.support_has_producer (p : Program) [p.OriginTable] (result : RefEvalResult)
    (r : StatutoryRule) (k : Judgment) (supported : p.supportTruth result r k = .tTrue) :
    ∃ i, ∃ h : i < p.rules.length, p.rules[i].id = r.id ∧
      k.canonical ∈ p.rules[i].claims := by
  unfold supportTruth at supported
  dsimp only at supported
  split at supported
  · contradiction
  split at supported
  · split at supported <;> contradiction
  · rename_i i found
    obtain ⟨h,ok,_⟩ := List.findIdx?_eq_some_iff_getElem.mp found
    exact ⟨i,h,by simpa using ok⟩

@[nospecialize] def Program.established (p : Program) [p.OriginTable] (result : RefEvalResult) (r : StatutoryRule) :=
  r.conclusions.filter (fun k => p.supportTruth result r k == .tTrue)

/-- Every successful branch must depend positively on the named grant.
    Reject even a mentioning branch if it can succeed without that grant. -/
def TransitionSpec.requiresGrant (s : TransitionSpec) : ConditionExpr → Bool :=
  requiresPositive fun
    | .supportedBy id key => id == s.power && key == .position (.power s.actor s.recipient {id := s.act})
    | _ => false

/-- Repeatedly remove sinks. Every remaining edge must be accounted for
    before accepting even a currently inactive supersession declaration. -/
private def acyclicEffects : Nat → List StatutoryRule → Bool
  | 0, rs => rs.isEmpty
  | n+1, rs =>
    let ids := rs.map (·.id)
    let next := rs.filter fun r => r.supersedes.any ids.contains
    next.isEmpty || (next.length < rs.length && acyclicEffects n next)

private def checkEffects (rules : List StatutoryRule) : Except String Unit := do
  let replacements := rules.filter (!·.supersedes.isEmpty)
  for r in rules do
    if r.transitionExpiry.isSome && (r.transition.isNone || r.anchor != "asOf") then
      throw ("transition expiry requires a record-date transition: " ++ r.id)
    if r.effectiveUntil.any (fun k => isBlankString k || k == "asOf") then
      throw ("invalid end event: " ++ r.id)
    if r.transition.isNone && (r.boundTransition.isSome || r.terminatesState || r.effectiveUntil.isSome ||
        !r.supersedes.isEmpty) then throw ("missing transition: " ++ r.id)
    if let some x := r.boundTransition then
      if [x.actor,x.recipient,x.objectId].any isBlankString then
        throw ("empty transition identity: " ++ r.id)
    if r.permanentSupersession && r.supersedes.isEmpty then
      throw ("permanent supersession requires a target: " ++ r.id)
    unless r.supersedes.eraseDups == r.supersedes do throw ("duplicate replacement: " ++ r.id)
    for id in r.supersedes do
      let some target := rules.find? (·.id == id) | throw ("unknown replaced effect: " ++ id)
      let some s := r.transition | throw ("missing transition: " ++ r.id)
      let some t := target.transition | throw ("not a state effect: " ++ id)
      unless id != r.id && target.rank.level ≤ r.rank.level &&
          r.primary.canonical == target.primary.canonical && s.observed == t.observed &&
          s.actor == t.actor && s.recipient == t.recipient && s.objectId == t.objectId &&
          r.boundTransition == target.boundTransition &&
          s.jurisdiction == t.jurisdiction do throw ("incompatible supersession: " ++ r.id)
  unless acyclicEffects replacements.length replacements do throw "cyclic supersession"

/-- Every successful branch of an immediate exercise needs a positive
    producer-specific power. Other prerequisites can vary by branch. -/
private def requiresPower : ConditionExpr → Bool :=
  requiresPositive fun | .supportedBy _ (.position (.power ..)) => true | _ => false

/-- Check all public reads against the declared vocabulary, before
    selecting a date or a test slice. This adds no support to a program. -/
def checkJudgmentLinks (rules : List StatutoryRule) (declared : List Judgment) : Except String Unit :=
  let keys := rules.flatMap StatutoryRule.claims ++ declared.map Judgment.canonical
  match rules.find? (fun r => !r.publicPremises.all keys.contains) with
  | some r => .error ("missing judgment producer: " ++ r.id)
  | none => .ok ()

theorem checkJudgmentLinks_iff (rules : List StatutoryRule) (declared : List Judgment) :
    checkJudgmentLinks rules declared = .ok () ↔
      ∀ r ∈ rules, ∀ k ∈ r.publicPremises,
        (∃ p ∈ rules, k ∈ p.claims) ∨ ∃ e ∈ declared, e.canonical = k := by
  let keys := rules.flatMap StatutoryRule.claims ++ declared.map Judgment.canonical
  refine Iff.trans (b := rules.find? (fun r => !r.publicPremises.all keys.contains) = none) ?_ ?_
  · simp only [checkJudgmentLinks, keys]
    split <;> rename_i h <;> rw [h] <;> simp
  · have mem (k : Judgment) : keys.contains k = true ↔ k ∈ keys := by simp
    simp only [List.find?_eq_none, Bool.not_eq_true', Bool.not_eq_false, List.all_eq_true, mem]
    simp only [keys, List.mem_append, List.mem_flatMap, List.mem_map]

/-- Structural checks shared by ordinary compilation and enactment replay.
    Public links still need the vocabulary of the respective declaration set. -/
def checkRuleStructure (packages : List StatutePackage) : Except String DeclarationSet := do
  let rules ← expandMutatis (packages.flatMap (·.rules))
  let ids := rules.map (·.id)
  if ids.any isBlankString then throw "blank rule identifier"
  unless ids.eraseDups == ids do throw "duplicate rule"
  for r in rules do
    if [r.id,r.title,r.anchor,r.proponent].any isBlankString then
      throw ("invalid rule identity: " ++ r.id)
    unless r.source.specified do throw ("invalid statutory source: " ++ r.id)
  checkNorms rules
  checkEffects rules
  let leaves := rules.flatMap StatutoryRule.leaves
  let targets := leaves.filterMap fun
    | .judgment k | .supportedBy _ k => some k
    | _ => none
  for k in targets ++ rules.flatMap (fun r => r.conclusions ++ r.rebuts) ++
      packages.flatMap (·.stipulable) do
    k.checkIdentity
  let declarations ← checkedObservations rules
  let tables := packages.flatMap (·.tables)
  let inputs := packages.flatMap (·.inputs)
  let caps := packages.flatMap (·.aggregateCaps)
  ObservationKeys.checkReservedUses leaves inputs tables
  QuantitySchema.check rules declarations.observations.tableReads tables inputs caps
  let mut paymentEvents : List String := []
  for r in rules do
    unless r.claims.eraseDups == r.claims do throw (r.id ++ ": duplicate conclusion")
    match r.delegatedFrom with
    | none =>
      if r.rank == .presidentialDecree || r.rank == .ministerialRule then
        throw (r.id ++ ": missing delegation declaration")
    | some d =>
      let some grant := rules.find? (·.id == d.parentId)
        | throw (r.id ++ ": undeclared grant " ++ d.parentId)
      unless Authorizes grant r d do throw (r.id ++ ": inconsistent delegation declaration")
    checkRosterDecl r
    if let some s := r.obligation then
      let .duty .. := s.duty | throw ("expected duty: " ++ r.id)
      unless r.conclusions.contains (.position s.duty) && !s.performances.isEmpty &&
          ![s.objectId,s.jurisdiction].any isBlankString do
        throw ("unbound obligation: " ++ r.id)
      if let some a := s.accrual then
        let dates := a.trigger.event :: a.alternative.toList.flatMap fun b => [b.event,b.trigger.event]
        if dates.any (fun k => isBlankString k || k == "asOf") ||
            s.violation.isSome != a.violationAfter.isSome then
          throw ("invalid accrual: " ++ r.id)
      else if s.amountKey.isSome || !s.transfers.isEmpty then
        throw ("dated obligation required: " ++ r.id)
      for t in s.transfers do
        if [t.debtor,t.creditor].any isBlankString then throw ("empty transferee: " ++ r.id)
      if let some key := s.amountKey then
        let hasAmount := fun (x : StatutoryRule) => (x.outputs.filter (·.1 == key)).length == 1
        if isBlankString key || !hasAmount r then throw ("missing duty amount: " ++ r.id)
        -- Several paths may justify one payment to this obligation. Reserve
        -- each event for this origin across the whole set of editions.
        let mut localEvents := []
        for e in s.performances do
          let some act := rules.find? (·.id == e.producer) | throw ("missing payment: " ++ e.producer)
          let some k := act.exerciseAt | throw ("undated payment: " ++ e.producer)
          if !hasAmount act || paymentEvents.contains k then
            throw ("missing or reused payment amount: " ++ e.producer)
          localEvents := k :: localEvents
        paymentEvents := localEvents.eraseDups ++ paymentEvents
      let acts := s.performances ++ s.releases ++ s.transfers.map (·.path)
      let paths := acts.map fun e => (e.producer,e.result.canonical)
      unless paths.eraseDups == paths do throw ("duplicate duty event: " ++ r.id)
      for (id,k) in paths do
        unless rules.any (fun a => a.id == id && a.exerciseAt.isSome && a.claims.contains k) do
          throw ("expected dated exercise: " ++ id)
      if let some (id,k) := s.violation then
        unless rules.any (fun a => a.id == id && a.claims.contains k.canonical) do
          throw ("unknown violation path: " ++ id)
    if let some event := r.establishedAt then
      if isBlankString event || event == "asOf" || r.transition.isSome || r.exerciseAt.isSome ||
          !r.conclusions.all (fun | .institution .. => true | _ => false) then
        throw ("invalid status event: " ++ r.id)
    if let some event := r.exerciseAt then
      if isBlankString event || event == "asOf" || r.transition.isSome || !requiresPower r.pre then
        throw ("invalid immediate exercise: " ++ r.id)
    if let some s := r.scopedEffect then
      let events := [s.beginsEvent,s.occursEvent]
      if s.persons.isEmpty || s.persons.eraseDups != s.persons || events.contains "asOf" ||
          (s.persons ++ [s.objectId,s.jurisdiction] ++ events).any isBlankString then
        throw ("invalid scoped effect: " ++ r.id)
    if let some plan := r.grouping then
      unless caps.any (fun cap => (r.outputs.lookup cap.amountKey).isSome) &&
          ![plan.sumKey,plan.identityRole,plan.groupRole].any isBlankString &&
          plan.groupRole != plan.identityRole && !plan.uniformFacts.contains plan.sumKey do
        throw (r.id ++ ": invalid grouping declaration")
    if let some s := r.transition then
      let .both authority (.both (.fact k ..) (.temporal (.elapsed event delay))) := r.pre
        | throw ("invalid transition body: " ++ r.id)
      unless s.requiresGrant authority && k == s.exercise && event == s.event && delay == s.afterMonths &&
          ![s.actor,s.recipient,s.objectId,s.jurisdiction,s.act,s.observed,event,k].any isBlankString do
        throw ("inconsistent transition declaration: " ++ r.id)
    for leaf in r.leaves do
      match leaf with
      | .fact key _ _ bearer role .fromRecord =>
        if bearer.isSome || role.isSome then throw ("ambiguous burden source: " ++ key)
      | .fact key _ _ (some who) role .leaveOpen =>
        if isBlankString who then throw ("empty static burden bearer: " ++ key)
        if let some assignment := role then
          let proponent := who == "$proponent" || who == r.proponent
          unless proponent == (assignment.toBurdenRole == .proponent) do
            throw ("inconsistent burden assignment: " ++ key)
      | .supportedBy id k =>
        unless rules.any (fun a => a.id == id && a.claims.contains k.canonical) do
          throw ("unknown support path: " ++ id)
      | .normValid id => unless ids.contains id do throw ("unknown norm: " ++ id)
      | _ => pure ()
  return declarations

/-- Both direct attacks require authority at least equal to the target.
    A superior text may instead condition its own exception on a lower
    rule's finding. A grant alone never authorizes a direct attack. -/
def Edge.permitted (e : Edge) (source target : StatutoryRule) : Prop :=
  e.target = target.id ∧ source.id ≠ target.id ∧
  source.rank.level ≥ target.rank.level ∧
  (e.reason = .lexSuperior → source.rank.level > target.rank.level)

instance (e : Edge) (source target : StatutoryRule) : Decidable (e.permitted source target) := by
  unfold Edge.permitted
  infer_instance

/-- A plan can mention an unreleased candidate. An existing edition
    always takes precedence over any candidate with the same name. -/
def checkOverrides (rules candidates : List StatutoryRule) : Except String Unit :=
  let catalog := rules ++ candidates
  let edges := rules.flatMap fun r => r.overrides.map (r,·)
  match edges.find? (fun (r,e) =>
      !(catalog.find? (·.id == e.target)).any (fun t => decide (e.permitted r t))) with
  | some (r,e) => .error s!"{r.id}: invalid override of {e.target}"
  | none => .ok ()

theorem checkOverrides_iff (rules candidates : List StatutoryRule) :
    checkOverrides rules candidates = .ok () ↔
      ∀ r ∈ rules, ∀ e ∈ r.overrides, ∃ t,
        (rules ++ candidates).find? (·.id == e.target) = some t ∧ e.permitted r t := by
  let edges := rules.flatMap fun r => r.overrides.map (r,·)
  let allowed := fun (r : StatutoryRule) (e : Edge) =>
    ((rules ++ candidates).find? (·.id == e.target)).any (fun t => decide (e.permitted r t))
  refine Iff.trans (b := edges.find? (fun (r,e) => !allowed r e) = none) ?_ ?_
  · simp only [checkOverrides, edges, allowed]
    split <;> rename_i h <;> rw [h] <;> simp
  · have mem (r : StatutoryRule) (e : Edge) :
        (r,e) ∈ edges ↔ r ∈ rules ∧ e ∈ r.overrides := by simp [edges]
    have ok (r : StatutoryRule) (e : Edge) : allowed r e = true ↔ ∃ t,
        (rules ++ candidates).find? (·.id == e.target) = some t ∧ e.permitted r t := by
      unfold allowed
      cases (rules ++ candidates).find? (·.id == e.target) <;> simp
    simp only [List.find?_eq_none, Bool.not_eq_true', Bool.not_eq_false]
    constructor
    · intro h r hr e he
      exact (ok r e).mp (h (r,e) ((mem r e).mpr ⟨hr,he⟩))
    · rintro h ⟨r,e⟩ he
      obtain ⟨hr,he⟩ := (mem r e).mp he
      exact (ok r e).mpr (h r hr e he)

/-- Ordinary evaluation and export resolve public links exclusively
    from the supplied packages, including explicitly stipulable judgments. -/
def linkDeclarations (packages : List StatutePackage) : Except String DeclarationSet := do
  let declarations ← checkRuleStructure packages
  checkJudgmentLinks declarations.rules (packages.flatMap (·.stipulable))
  checkOverrides declarations.rules []
  return declarations

def checkedRules (packages : List StatutePackage) : Except String (List StatutoryRule) :=
  (linkDeclarations packages).map (·.rules)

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

def inputDiagnostics (packages : List StatutePackage) (c : Case) : Except String (List String) := do
  let mut warnings := []
  for check in packages.flatMap (·.inputs) do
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
      let some t := (packages.flatMap (·.tables)).find? (·.id == id)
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
      if primary.any c.present && fallback.any c.present then warnings := id :: warnings
    | .ratio id a b pct tolerance =>
      match c.fact a, c.fact b, c.fact pct with
      | some (.number x), some (.number y), some (.number z) =>
        if x == 0 || ((y-x)*10000 - x*z*100).natAbs > x.toNat*tolerance then
          warnings := id :: warnings
      | _,_,_ => pure ()
  return warnings

def evidence (c : Case) (k : String) : Option (EpistemicStatus String) :=
  match c.fact k with
  | some (.evidence e) => some e
  | some (.flag true) => some (.proved .beyondReasonableDoubt)
  | some (.flag false) => some (.disproved .beyondReasonableDoubt)
  | _ => none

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

/-- Restrict an already visible case to the rosters read by one stage.
    No unused roster is silently discarded: callers separately validate
    the whole record against the union of active declarations. An expansion
    error remains an error at buildProgram, which checks the complete stage. -/
def Case.stageRosters (c : Case) (declarations : List StatutoryRule) :
    List (String × Roster) :=
  if c.rosters.isEmpty then [] else
  match expandMutatis declarations with
  | .error _ => c.rosters
  | .ok rules =>
    let active := (rules.filter (·.activeAt c)).filterMap (·.roster)
    c.rosters.filter (fun (k,_) => active.any (·.id == k))

theorem Case.stageRosters_mem (c : Case) (declarations rules : List StatutoryRule)
    (expanded : expandMutatis declarations = .ok rules) (row : String × Roster) :
    row ∈ c.stageRosters declarations ↔ row ∈ c.rosters ∧
      ((rules.filter (·.activeAt c)).filterMap (·.roster)).any (·.id == row.1) = true := by
  cases h : c.rosters <;> simp [stageRosters, h, expanded, List.mem_filter]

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
structure SelectedInput (raw : Case) where
  private mk ::
  program : Program
  input : Case
  diagnostics : List String
  visible : input = raw.atRecord

/-- This operation does not validate public links. The ordinary catalog
    and validated enactment plans supply their own link checks. -/
def Internal.selectUnlinked (packages : List StatutePackage) (declarations : DeclarationSet)
    (raw : Case) (slice : List String) : Except String (SelectedInput raw) := do
  let allRules := declarations.rules
  declarations.observations.checkRecord raw
  let c := raw.atRecord
  let editions := allRules.filter fun r => slice.isEmpty || slice.contains r.id
  let rules := bindNorms editions (editions.filter (·.activeAt c))
  checkRosters rules c.rosters
  checkNumericFacts rules c
  let diagnostics ← inputDiagnostics packages c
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
  let tables := packages.flatMap (·.tables)
  let externalPremises := ((packages.flatMap (·.stipulable)).map Judgment.canonical).eraseDups.filter
    fun k => !allRules.any (fun r => r.claims.contains k)
  let keys := selectionKeys editions rules externalPremises []
  let uncovered := coverageAt allRules rules keys (!slice.isEmpty)
  let program : Program := ⟨rules,keys,tables,uncovered,editions,
    !slice.isEmpty,externalPremises,[],Inquiry.groups packages⟩
  return ⟨program,c,diagnostics,rfl⟩

/-- The reference computation, including diagnostics and the particular
    visible record. Its projection is the public mathematical builder. -/
def selectInput (packages : List StatutePackage) (raw : Case)
    (slice : List String := []) : Except String (SelectedInput raw) := do
  Internal.selectUnlinked packages (← linkDeclarations packages) raw slice

def buildProgram (packages : List StatutePackage) (c : Case)
    (slice : List String := []) : Except String Program :=
  (selectInput packages c slice).map (·.program)

theorem Case.stipulation_correlative (c : Case) (p : Position) :
    c.stipulation (.position p.correlative) = c.stipulation (.position p) := by
  simp [stipulation,Judgment.canonical,correlative_identity]

/-- A fallback is provisional. A dated but not yet applicable detail
    remains unknown instead of silently selecting a different actor. -/
def Program.guardSelected (c : Case) (ks : List String) (a : ConditionExpr) : Bool :=
  a.stipulationKeys.any (fun k => (c.stipulation k).isSome) ||
    (ks.any c.present || ks.any c.deferred)

theorem Program.guardSelected_iff (c : Case) (ks : List String) (a : ConditionExpr) :
    guardSelected c ks a = true ↔
      (∃ k ∈ a.stipulationKeys, (c.stipulation k).isSome = true) ∨
      (∃ k ∈ ks, c.present k = true) ∨ (∃ k ∈ ks, c.deferred k = true) := by
  simp only [guardSelected, Bool.or_eq_true, List.any_eq_true]

/-- A historical duty reference reads the creation path, even if its
    producer has since expired. Other conclusions still need current support. -/
def Program.resolvedOrigin (p : Program) (id : String) (k : Judgment) : Option Truth3 :=
  (p.accrued.lookup (id,k.canonical)).orElse fun _ =>
    if p.missingOrigin id k then some .tUnknown else none

/-- A caller can report whose proof failed without being authorized to
    decide who bears the procedural risk of that failure. -/
def FactFallback.party (policy : FactFallback) (bearer : Option String)
    (e : Option (EpistemicStatus String)) : Option String :=
  resolveEffectiveBearer bearer (match policy,e with
    | .fromRecord, some (.unproven who _) => some who
    | _, _ => none)

def FactFallback.assess (policy : FactFallback) (e : EpistemicStatus String)
    (standard : Option ProofStandard) (bearer : Option String) (role : Option PropositionRole)
    (proponent : String) (negative : Bool) : Truth3 :=
  let party := policy.party bearer (some e)
  e.evalAdjudicative standard party proponent .preconditions negative (role.map PropositionRole.toBurdenRole)

def OpenSlot.atom : OpenSlot → CoreAtom
  | .proof s => .slot s.id s.standard s.bearer none
  | .legal k _ => .assessment k

/-- A derived result has already passed through its source procedure.
    Keep an unresolved result open even inside a civil exception. Preserve
    arithmetic error possibilities separately from the disputed truth. -/
def Semantics.CoreCond.observation (derived : Bool) (v : ApproxResult ApproxBool) : CoreCond :=
  if derived then
    match v with
    | ⟨some b,false⟩ => .atom (.fixedJudgment b)
    | ⟨some .tUnknown,true⟩ =>
      .cAnd (.atom (.fixedJudgment .tUnknown)) (.cConst (.mayErr .tTrue))
    | _ => .cConst v
  else .cConst v

theorem Semantics.eval_observation (p : CoreProgram) (e : CaseEnv) (l : EvalLayer)
    (who : String) (n : Bool) (x y : List Bool) (derived : Bool) (v : ApproxResult ApproxBool) :
    evalCondPolarity p e l who n x y (.observation derived v) = v := by
  rcases v with ⟨_|⟨_ | _ | _⟩,err⟩ <;> cases derived <;> cases err <;> rfl

theorem Semantics.reserve_derived_unknown (e : CaseEnv) (n : Bool) :
    (CoreCond.observation true (.ok .tUnknown)).reserve e n =
      .cConst (.ok (if n then .tTrue else .tFalse)) := rfl

theorem Semantics.reserve_known (e : CaseEnv) (n derived : Bool) (b : Bool) :
    (CoreCond.observation derived (.ok (optBoolToTruth3 (some b)))).reserve e n =
      .observation derived (.ok (optBoolToTruth3 (some b))) := by
  cases b <;> cases derived <;> rfl

@[nospecialize] def Program.lower (p : Program) [table : p.OriginTable] (c : Case) (layer : EvalLayer) (proponent : String)
    (negative : Bool) : ConditionExpr → CoreCond
  | .fact k _ std bearer role fallback =>
    let v := match evidence c k with
      | none => Truth3.tUnknown
      | some e => if layer == .epistemic then e.resolvesTo3Opt std else
          fallback.assess e std bearer role proponent negative
    .observation (c.derivedKeys.contains k) (.ok v)
  | .slot s => .atom s.atom
  | .supportedBy id k =>
    if let some v := p.resolvedOrigin id k then .atom (.fixedJudgment v)
    else .atom (.judgment (p.keys.length + table.paths.indexOf (id,k.canonical)))
  | .normValid id => .atom (p.validityAtom id)
  | .judgment k => .atom (.judgment (p.keys.indexOf k.canonical))
  | .temporal t => .cConst (.ok (optBoolToTruth3 (t.holds c.timeline)))
  | .absent k => .cConst (.ok (c.absent k))
  | .cmp op a b => .observation (c.derivedComparison a b)
      (compareAmounts op (a.eval c p.tables) (b.eval c p.tables))
  | .neg a => .cNot (p.lower c layer proponent (!negative) a)
  | .both a b => .cAnd (p.lower c layer proponent negative a) (p.lower c layer proponent negative b)
  | .either a b => .cOr (p.lower c layer proponent negative a) (p.lower c layer proponent negative b)
  | .guarded ks a b =>
    if Program.guardSelected c ks a then p.lower c layer proponent negative a
    else p.lower c layer proponent negative b
  | .clause _ a => p.lower c layer proponent negative a

def Program.compile (p : Program) (c : Case) (layer : EvalLayer) : CoreProgram :=
  let ids := p.rules.map (·.id)
  letI table := p.originTable
  let paths := table.paths.zip (List.range table.paths.length)
  let rows := p.rules.map fun r =>
    let edges := fun kind => (r.overrides.filter (·.kind == kind)).filterMap fun e =>
      if ids.contains e.target then some (ids.indexOf e.target) else none
    let lower := p.lower c layer r.proponent
    { id := r.id, rankLevel := r.rank.level, proponent := r.proponent
      pre := lower false r.pre, exc := r.exc.map (lower true)
      conclusions := r.claims.map (p.keys.indexOf ·) ++ paths.filterMap (fun ((id,k),n) =>
        if r.id == id && r.claims.contains k then some (p.keys.length+n) else none)
      excludes := edges .exclude, invalidates := edges .invalidate
      rebuts := r.rebuts.map (fun k => p.keys.indexOf k.canonical) ++ paths.filterMap (fun ((_,k),n) =>
        if r.rebuts.any (·.canonical == k) then some (p.keys.length+n) else none) : CoreRule }
  ⟨rows,p.keys.map Judgment.ir ++ table.paths.map (fun (id,k) => .supportPath id (p.keys.indexOf k))⟩

def Program.openPremise (p : Program) (k : Judgment) : Bool :=
  p.externalPremises.contains k || p.uncovered.any (·.1 == k)

/-- Proof thresholds are scoped to the selected editions. Materialize the
    declarations before building the callbacks used by every iteration. -/
def Program.proofSlots (p : Program) : List Slot :=
  (slotOccurrences (p.rules.flatMap StatutoryRule.leaves)).filterMap OpenSlot.proofPolicy

private def proofReader (slots : List Slot) (k : String) := slots.find? (·.id == k)

def Program.proofSlot (p : Program) : String → Option Slot := proofReader p.proofSlots

/-- Selecting the proof declarations has exactly the original leaf order.
    In particular, a legal assessment never supplies a proof standard. -/
theorem Program.proofSlots_eq (p : Program) : p.proofSlots =
    (p.rules.flatMap StatutoryRule.leaves).filterMap
      (fun | .slot (.proof s) => some s | _ => none) := by
  unfold proofSlots slotOccurrences
  generalize p.rules.flatMap StatutoryRule.leaves = xs
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    cases x <;> try exact ih
    rename_i s
    cases s <;> simp only [List.filterMap_cons,OpenSlot.proofPolicy, ih]

theorem Program.has_proofSlot (p : Program) {s : Slot}
    (member : ConditionExpr.slot s ∈ p.rules.flatMap StatutoryRule.leaves) :
    (p.proofSlot s.id).isSome := by
  apply List.find?_isSome.mpr
  rw [proofSlots_eq]
  exact ⟨s, List.mem_filterMap.mpr ⟨.slot s,member,rfl⟩, by simp⟩

def Program.environment (p : Program) (c : Case) : CaseEnv :=
  let slots := p.proofSlots
  let value := fun k => match proofReader slots k with
    | some s => (c.slot k).map (·.resolvesTo3Opt (some s.standard))
    | none => (c.assessment k).map (fun a => optBoolToTruth3 (some a.value))
  { factVal := fun _ => .ok .tUnknown
    slotVal := fun k => .ok ((value k).getD .tUnknown)
    slotExplicitUnproven := fun k => value k == some .tUnknown
    stipulated := fun i => do
      let k ← p.keys[i]?
      -- The external-support channel may carry uncertainty. Only explicit
      -- user assertions are reported as stipulations by the application.
      match c.stipulation k with
      | some v => return .ok v
      | none =>
        guard (p.openPremise k)
        return .ok .tUnknown }

/-- The case reader uses the same declaration for the epistemic result
    and for the question whether a failure of proof is explicit. -/
theorem Program.proof_read (p : Program) (c : Case) {k : String} {s : Slot}
    (found : p.proofSlot k = some s) :
    let reading := (c.slot k).map (·.resolvesTo3Opt (some s.standard))
    (p.environment c).slotVal k = .ok (reading.getD .tUnknown) ∧
    (p.environment c).slotExplicitUnproven k = (reading == some .tUnknown) := by
  unfold proofSlot at found
  simp [environment,found]

/-- With no proof policy on this key, all polarities and procedural layers
    read exactly the legal answer. No proof input can change it. -/
theorem Program.legal_read (p : Program) [p.OriginTable] (c : Case) (k question : String)
    (legal : p.proofSlot k = none) (l : EvalLayer) (who : String)
    (negative : Bool) (pos neg : List Bool) :
    evalCondPolarity (p.compile c l) (p.environment c) l who negative pos neg
      (p.lower c l who negative (.slot (.legal k question))) = .ok (c.legalTruth k) ∧
    (p.environment c).slotExplicitUnproven k = false := by
  unfold proofSlot at legal
  simp only [lower,OpenSlot.atom,evalCondPolarity,evalAtomPolarity,environment,legal,Case.legalTruth]
  cases c.assessment k with
  | none => exact ⟨rfl,rfl⟩
  | some a => cases a with
    | mk b basis reason => cases b <;> exact ⟨rfl,rfl⟩

structure Decision where
  epistemic : RefEvalResult
  adjudicative : RefEvalResult
  closure : RefEvalResult

/-- Low-level point evaluation. Its input is already restricted to the chosen observation. -/
def Program.decideSnapshot (p : Program) (c : Case) : Decision :=
  let env := p.environment c
  let run := fun layer => refEvalProgram (p.compile c layer) env layer
  let adj := run .adjudicative
  ⟨run .epistemic, adj, if c.procedure == .civilPleading then run .pleadingClosure else adj⟩

/-- A raw record must first lose withheld observations, including the reasons given for legal answers. -/
def Program.decideCase (p : Program) (c : Case) : Decision := p.decideSnapshot c.atRecord

end LexKernel
