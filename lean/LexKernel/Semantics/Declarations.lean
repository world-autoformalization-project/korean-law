import LexKernel.Semantics.Inquiries
import LexKernel.Semantics.JudgmentLinks
import LexKernel.Semantics.Norms
import LexKernel.Semantics.QuantitySchema
import LexKernel.Semantics.Expansion
import LexKernel.Semantics.Relations

/-! Structural checks, private witnesses and public links for a corpus of declarations. -/
namespace LexKernel

/-- The inputs, tables and premise vocabulary are obtained in the same
    pass as the expanded rules. Prospective declarations carry the exact
    candidate list used for linking, even if no candidate is in force. -/
structure DeclarationSet (candidates : List StatutoryRule := []) where
  private mk ::
  rules : List StatutoryRule
  observations : ObservationKeys
  schema : observations = ObservationKeys.ofRules rules
  inputs : List InputConstraint
  tables : List BiTemporalTable
  externalPremises : List Judgment
  inquiries : List Inquiry

/-- Check the complete, expanded vocabulary of stages reading one case.
    The identity of an observation survives module and edition boundaries. -/
private def checkedObservations (rules : List StatutoryRule) :
    Except String {o // o = ObservationKeys.ofRules rules} := do
  checkRosterSchema rules
  let observations := ObservationKeys.ofRules rules
  observations.check
  checkObservationSchema (rules.flatMap StatutoryRule.leaves) observations.units
  return ⟨observations,rfl⟩

def checkSharedObservations (rules : List StatutoryRule) : Except String Unit :=
  discard (checkedObservations rules)

/-- Read a producer-specific power in the holder's direction. The subject's
    correlative liability carries the same action, scope and source. -/
def ConditionExpr.powerPath : ConditionExpr → Option (String × Position)
  | .supportedBy id (.position p) =>
    match canonicalPosition p with
    | k@(.power ..) => some (id,k)
    | _ => none
  | _ => none

theorem ConditionExpr.powerPath_correlative (id : String) (p : Position) :
    (ConditionExpr.supportedBy id (.position p.correlative)).powerPath =
      (ConditionExpr.supportedBy id (.position p)).powerPath := by
  simp [ConditionExpr.powerPath,correlative_identity]

/-- Every successful branch must depend positively on the named grant. -/
def ConditionExpr.requiresPowerFrom (id : String) (p : Position) : ConditionExpr → Bool :=
  ConditionExpr.requiresPositive fun leaf => leaf.powerPath == some (id,canonicalPosition p)

def TransitionSpec.requiresGrant (s : TransitionSpec) : ConditionExpr → Bool :=
  ConditionExpr.requiresPowerFrom s.power (.power s.actor s.recipient {id := s.act})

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
      unless id != r.id && r.rank.atLeast target.rank &&
          r.primary.canonical == target.primary.canonical && s.observed == t.observed &&
          s.actor == t.actor && s.recipient == t.recipient && s.objectId == t.objectId &&
          r.boundTransition == target.boundTransition &&
          s.jurisdiction == t.jurisdiction do throw ("incompatible supersession: " ++ r.id)
  unless acyclicEffects replacements.length replacements do throw "cyclic supersession"

/-- Every successful branch of an immediate exercise needs a positive
    producer-specific power. Other prerequisites can vary by branch. -/
private def requiresPower : ConditionExpr → Bool :=
  ConditionExpr.requiresPositive (·.powerPath.isSome)

/-- These are structural limits on an explicit claim of priority.
    This fragment only represents later-law claims that follow the
    stated commencement order. Neither dates nor rank create an edge. -/
def OverrideReason.compatible (reason : OverrideReason) (source target : StatutoryRule) : Prop :=
  match reason with
  | .lexSuperior => source.rank.above target.rank
  | .lexPosterior => source.rank = target.rank ∧
      target.source.startDate.lt source.source.startDate = true
  | .lexSpecialis => source.rank = target.rank
  | .mandatoryProvision => source.mandatory = true ∧ target.mandatory = false
  | .notwithstandingClause => True

instance (reason : OverrideReason) (source target : StatutoryRule) :
    Decidable (reason.compatible source target) := by
  cases reason <;> unfold OverrideReason.compatible <;> infer_instance

/-- Both direct attacks require authority at least equal to the target.
    A superior text may instead condition its own exception on a lower
    rule's finding. A grant alone never authorizes a direct attack. -/
def Edge.permitted (e : Edge) (source target : StatutoryRule) : Prop :=
  e.target = target.id ∧ source.id ≠ target.id ∧
  source.rank.atLeast target.rank ∧ e.reason.compatible source target

theorem Edge.later_same_rank {e : Edge} {source target : StatutoryRule}
    (ok : e.permitted source target) (why : e.reason = .lexPosterior) :
    source.rank = target.rank ∧ target.source.startDate.lt source.source.startDate = true := by
  have h := ok.2.2.2
  rw [why] at h
  exact h

theorem Edge.mandatory_contrast {e : Edge} {source target : StatutoryRule}
    (ok : e.permitted source target) (why : e.reason = .mandatoryProvision) :
    source.mandatory = true ∧ target.mandatory = false := by
  have h := ok.2.2.2
  rw [why] at h
  exact h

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

/-- Different event keys may simultaneously select disjoint periods.
    For the same anchor, a later edition can change the shared condition. -/
def StatutoryRule.canCoincide (r q : StatutoryRule) : Bool :=
  r.anchor != q.anchor || r.source.isEffectiveOn q.source.startDate ||
    q.source.isEffectiveOn r.source.startDate

theorem StatutoryRule.canCoincide_of_active {r q : StatutoryRule} (atDate : String → Date)
    (left : r.source.isEffectiveOn (atDate r.anchor))
    (right : q.source.isEffectiveOn (atDate q.anchor)) : r.canCoincide q := by
  by_cases h : r.anchor = q.anchor
  · rw [h] at left
    cases hr : r.source.endDate <;> cases hq : q.source.endDate <;>
      simp [canCoincide,h,Source.isEffectiveOn,Date.inPeriod,Date.le,Date.lt,hr,hq] at left right ⊢ <;>
      omega
  · simp [canCoincide, h]

private def checkRequiredClauses (rules : List StatutoryRule) (allowed : List Judgment) :
    Except String Unit := do
  for r in rules do
    let keys := r.requiredClauses.map (·.1.canonical)
    unless keys.eraseDups == keys do throw ("duplicate required clause: " ++ r.id)
    for (key,label) in r.requiredClauses do
      let invalid := "invalid required clause: " ++ r.id
      unless r.claims.contains key.canonical && r.uniqueClause label do throw invalid
      let some (path,body) := r.pre.conjunct label | throw invalid
      -- An occurrence can freeze the entire body as one truth value.
      -- It is then impossible to recover a proper part of that body.
      if r.transition.isSome ||
          (r.premiseDate.isSome && (!path.isEmpty || !r.normPremises.isEmpty)) then throw invalid
      if allowed.any (·.canonical == key.canonical) then
        throw ("required clause cannot be stipulated: " ++ r.id)
      for q in rules do
        if q.id != r.id && q.claims.contains key.canonical && r.canCoincide q then
          -- Frozen values can differ by producer even for identical texts.
          unless r.premiseDate.isNone && q.premiseDate.isNone &&
              r.proponent == q.proponent && q.requiredCondition key == some body do
            throw ("inconsistent required clause: " ++ r.id ++ " / " ++ q.id)

/-- A prospective edition may supply a reference target. Only the
    packages supply operative rules, observations, tables or stipulations.
    Ordinary selection and export use the empty candidate list. -/
def linkDeclarations (packages : List StatutePackage) (candidates : List StatutoryRule := []) :
    Except String (DeclarationSet candidates) := do
  let declared := packages.flatMap (·.rules)
  let rules ← expandDeclarations declared
  let ids := rules.map (·.id)
  if ids.any isBlankString then throw "blank rule identifier"
  unless ids.eraseDups == ids do throw "duplicate rule"
  for r in rules do
    if [r.id,r.title,r.anchor,r.proponent].any isBlankString then
      throw ("invalid rule identity: " ++ r.id)
    r.checkAttribution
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
  let observations ← checkedObservations rules
  let tables := packages.flatMap (·.tables)
  let inputs := packages.flatMap (·.inputs)
  let inquiries := Inquiry.fromInputs inputs
  let caps := packages.flatMap (·.aggregateCaps)
  ObservationKeys.checkReservedUses leaves inputs tables observations.val.facts
  Inquiry.checkUses inquiries rules
  QuantitySchema.check rules observations.val.tableReads tables inputs caps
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
      unless r.declaresPosition s.duty && !s.performances.isEmpty &&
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
  let stipulable := packages.flatMap (·.stipulable)
  checkRequiredClauses rules stipulable
  checkJudgmentLinks rules (stipulable ++ candidates.flatMap (·.claims))
  checkOverrides rules candidates
  let externalPremises := (stipulable.map Judgment.canonical).eraseDups.filter
    fun k => !rules.any (fun r => r.claims.contains k)
  return ⟨rules,observations.val,observations.property,inputs,tables,externalPremises,inquiries⟩

def checkedRules (packages : List StatutePackage) : Except String (List StatutoryRule) :=
  (linkDeclarations packages).map (·.rules)

end LexKernel
