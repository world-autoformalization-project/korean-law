import LexKernel.Semantics.Program
import LexKernel.Semantics.Quantity
import LexKernel.Semantics.RefEvaluator

/-! Lower a statutory program and its observation into executable conditions. -/
namespace LexKernel
open Semantics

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

/-- Rule-level effects belong to this producer's primary conclusion.
    Adoption of the rule and support for the same key elsewhere do not suffice. -/
def Program.primarySupport (p : Program) [p.OriginTable] (result : RefEvalResult)
    (r : StatutoryRule) : Truth3 :=
  p.supportTruth result r r.primary

/-- Assess each conclusion once. The producer's primary conclusion governs
    attribution, while an additional conclusion can survive independently. -/
structure RuleSupport where
  private mk ::
  primary : Judgment
  primarySupport : Truth3
  additional : List (Judgment × Truth3)

@[nospecialize] def Program.ruleSupport (p : Program) [p.OriginTable] (result : RefEvalResult)
    (r : StatutoryRule) : RuleSupport :=
  ⟨r.primary,p.primarySupport result r,r.additional.map fun k => (k,p.supportTruth result r k)⟩

def RuleSupport.established (s : RuleSupport) : List Judgment :=
  ((s.primary,s.primarySupport) :: s.additional).filterMap fun (k,v) =>
    if v == .tTrue then some k else none

def Program.established (p : Program) [p.OriginTable] (result : RefEvalResult) (r : StatutoryRule) :=
  (p.ruleSupport result r).established

/-- Keep the original declaration order and per-key support criterion. -/
theorem Program.established_eq (p : Program) [p.OriginTable] (v : RefEvalResult)
    (r : StatutoryRule) :
    p.established v r = r.conclusions.filter (fun k => p.supportTruth v r k == .tTrue) := by
  let f := fun k => p.supportTruth v r k
  have filter (xs : List Judgment) :
      ((xs.map fun k => (k,f k)).filterMap fun (k,t) => if t == .tTrue then some k else none) =
        xs.filter (fun k => f k == .tTrue) := by
    induction xs with
    | nil => rfl
    | cons x xs ih =>
      simp [List.filter_cons,ih]
      split <;> simp_all
  exact filter r.conclusions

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
    let edges := fun kind =>
      CoreProgram.targetIndices ids ((r.overrides.filter (·.kind == kind)).map (·.target))
    let lower := p.lower c layer r.proponent
    { id := r.id, rankLevel := r.rank.level, proponent := r.proponent
      pre := lower false r.pre, exc := r.exc.map (lower true)
      conclusions := r.claims.map (p.keys.indexOf ·) ++ paths.filterMap (fun ((id,k),n) =>
        if r.id == id && r.claims.contains k then some (p.keys.length+n) else none)
      excludes := edges .exclude, invalidates := edges .invalidate
      rebuts := r.rebuts.map (fun k => p.keys.indexOf k.canonical) ++ paths.filterMap (fun ((_,k),n) =>
        if r.rebuts.any (·.canonical == k) then some (p.keys.length+n) else none) : CoreRule }
  ⟨rows,p.keys.map Judgment.ir ++ table.paths.map (fun (id,k) => .supportPath id (p.keys.indexOf k))⟩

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
    | none => (Inquiry.answer p.inquiries c k).map (fun a => optBoolToTruth3 (some a.value))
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

/-- Every layer reads only an answer authorized in this frame. A hearing
    opened later cannot decide an earlier exercise in either direction. -/
theorem Program.legal_read (p : Program) [p.OriginTable] (c : Case) (k question : String)
    (legal : p.proofSlot k = none) (l : EvalLayer) (who : String)
    (negative : Bool) (pos neg : List Bool) :
    evalCondPolarity (p.compile c l) (p.environment c) l who negative pos neg
      (p.lower c l who negative (.slot (.legal k question))) =
        .ok (if Inquiry.permits p.inquiries c k then c.legalTruth k else .tUnknown) ∧
    (p.environment c).slotExplicitUnproven k = false := by
  unfold proofSlot at legal
  simp only [lower,OpenSlot.atom,evalCondPolarity,evalAtomPolarity,environment,legal,Case.legalTruth,
    Inquiry.answer]
  split
  case isFalse => exact ⟨rfl,rfl⟩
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
