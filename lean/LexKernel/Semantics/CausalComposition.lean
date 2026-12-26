import LexKernel.Semantics.LocalEffects
import LexKernel.Semantics.CyclicComposition

/-! Additional institutional prerequisites over dated, independently evaluated
    exercises. The order of requests is never a source of legal priority. -/
namespace LexKernel.CausalComposition
open Semantics LocalEffects CyclicComposition

/-- A transition names the entire scoped state. An immediate exercise
    names just its own support path. Both are read at the consumer's date. -/
structure Need where
  consumer : String
  source : String
  positive : Bool := true
  deriving DecidableEq

/-- Optional intraday evidence keyed by the event, not the rule. Only an
    explicit joint reading permits an equal phase to supply a premise. -/
structure Clock where
  phase : String → Option Nat := fun _ => none
  joint : Bool := false

def Clock.available (clock : Clock) (source consumer : String) (d now : Date) : Truth3 :=
  if now.lt d then .tFalse else if d.lt now then .tTrue else
  match clock.phase source,clock.phase consumer with
  | some a,some b => optBoolToTruth3 (some (a < b || (clock.joint && a == b)))
  | _,_ => .tUnknown

theorem Clock.future (c : Clock) (a b : String) (d now : Date) (later : now.lt d) :
    c.available a b d now = .tFalse := by simp [available,later]

theorem Clock.strict (c : Clock) (a b : String) (d : Date) (ordered : c.joint = false)
    (ready : c.available a b d d = .tTrue) :
    ∃ i j, c.phase a = some i ∧ c.phase b = some j ∧ i < j := by
  cases ha : c.phase a <;> cases hb : c.phase b <;>
    simp [available,Date.lt,ha,hb,ordered] at ready ⊢
  rename_i i j
  by_cases h : i < j
  · exact h
  · simp [h,optBoolToTruth3] at ready

/-- Any finite path of definite strict same-day prerequisites has
    increasing phases, so no such path can return to its source. -/
inductive Clock.Path (c : Clock) (d : Date) : String → String → Prop where
  | edge {a b} : c.available a b d d = .tTrue → Path c d a b
  | trans {a b z} : Path c d a b → Path c d b z → Path c d a z

theorem Clock.Path.increasing {c : Clock} {d : Date} {a b : String} (p : c.Path d a b)
    (strict : c.joint = false) :
    ∃ i j, c.phase a = some i ∧ c.phase b = some j ∧ i < j := by
  induction p with
  | edge h => exact c.strict _ _ _ strict h
  | trans _ _ left right =>
    obtain ⟨i,m,ha,hm,lt⟩ := left
    obtain ⟨n,j,hn,hb,gt⟩ := right
    cases Option.some.inj (hm.symm.trans hn)
    exact ⟨i,j,ha,hb,Nat.lt_trans lt gt⟩

theorem Clock.acyclic (c : Clock) (strict : c.joint = false) (d : Date) (a : String) :
    ¬ c.Path d a a := by
  intro p
  obtain ⟨i,j,h,k,lt⟩ := p.increasing strict
  exact (Nat.ne_of_lt lt) (Option.some.inj (h.symm.trans k))

abbrev Snapshot := DatedEffects

variable {laws : List StatutePackage} {raw : Case} {layer : EvalLayer}

/-- A small well-formed fragment of the actual kernel language. -/
structure Test where
  code : CoreCond
  valid : code.wf

namespace Test
def fixed (t : Truth3) : Test := ⟨.atom (.fixedJudgment t),trivial⟩
def ref (i : Nat) : Test := ⟨.atom (.judgment i),trivial⟩
def neg (a : Test) : Test := ⟨a.code.cNot,a.valid,.inl rfl⟩
def both (a b : Test) : Test := ⟨a.code.cAnd b.code,⟨a.valid,b.valid⟩,.inl rfl⟩
def either (a b : Test) : Test := ⟨a.code.cOr b.code,(neg a).valid,(neg b).valid⟩
def all (xs : List Test) := xs.foldr both (fixed .tTrue)
def any (xs : List Test) := xs.foldr either (fixed .tFalse)
end Test

/-- One equation per exercise and a distinguished query at row zero.
    The extra gates can defeat, but cannot supply, an exercise. -/
structure Equation where
  name : String
  base : Truth3
  needs : List Test

def Equation.rule (i : Nat) (e : Equation) : CoreRule :=
  ⟨toString i,0,"",.cAnd (.atom (.fixedJudgment e.base)) (Test.all e.needs).code,
    none,[i],[],[],[]⟩

def frame (eqs : List Equation) : Frame :=
  let core : CoreProgram := ⟨eqs.enum.map (fun (i,e) => e.rule i),
    eqs.enum.map (fun (i,e) => .supportPath e.name i)⟩
  ⟨core,{factVal := fun _ => .ok .tUnknown},.epistemic,by
    intro r hr
    obtain ⟨⟨i,e⟩,_,rfl⟩ := List.mem_map.mp hr
    exact ⟨⟨⟨trivial,(Test.all e.needs).valid⟩,.inl rfl⟩,trivial⟩,
    ⟨fun _ => .inl rfl,fun _ => .inl rfl,by simp⟩⟩

def holds (f : Frame) (t : Test) : Bool :=
  isDefTrue (evalCondPolarity f.core f.env f.layer "" false f.eval.lower f.eval.upper t.code)

private theorem holds_all (f : Frame) (ts : List Test) :
    holds f (Test.all ts) = ts.all (holds f) := by
  induction ts with
  | nil => rfl
  | cons a rest ih =>
    change holds f (a.both (Test.all rest)) = _
    simp only [holds,Test.both,eval_cAnd,isDefTrue_abAnd,List.all_cons] at ih ⊢
    rw [ih]

/-- Even inside a cycle, a settled acceptance requires the dated grant
    and every conjunct at the correct lower/upper polarity. -/
theorem necessary (f : Frame) (e : Equation) (i : Nat)
    (row : f.core.rules[i]? = some (e.rule i))
    (accepted : f.eval.ruleTruth i = .tTrue) :
    e.base = .tTrue ∧ ∀ t ∈ e.needs, holds f t = true := by
  have low : getBool f.eval.lower i = true := by
    cases a : getBool f.eval.lower i <;> cases b : getBool f.eval.upper i <;>
      simp_all [RefEvalResult.ruleTruth]
  have hi : i < f.core.rules.length := by
    apply Classical.byContradiction
    intro out
    simp [List.getElem?_eq_none (Nat.le_of_not_lt out)] at row
  have fix := (aft_wfs_converges_and_consistent _ f.programWf _ f.envWf f.layer).2.2.2.2.2.1
  change f.step false f.eval.lower f.eval.upper = f.eval.lower at fix
  rw [← fix] at low
  unfold Frame.step stepProgram at low
  rw [getBool_mkBoolList _ _ i (by omega),if_pos hi,row] at low
  have pre := (Bool.and_eq_true_iff.mp low).1
  simp only [ruleBodyActive,Equation.rule,eval_cAnd,isDefTrue_abAnd,Bool.and_true,
    Bool.and_eq_true,Bool.false_eq_true,↓reduceIte] at pre
  refine ⟨?_,?_⟩
  · have h := pre.1
    cases v : e.base <;> rw [v] at h <;> first | rfl | contradiction
  · rw [← List.all_eq_true,← holds_all]
    exact pre.2

/-- One entry for each supported kind of dated producer in the expanded law. -/
structure Node where
  rule : StatutoryRule
  event : String
  state : Option LocalEffects.Relation

def node (r : StatutoryRule) : Option Node := do
  if let some t := r.transition then
    return ⟨r,t.event,some ⟨r.primary.canonical,t.observed,
      r.boundTransition.getD t.identity,t.jurisdiction⟩⟩
  return ⟨r,← r.exerciseAt,none⟩

private def reference (nodes : List Node) (id : String) : Test :=
  match nodes.findIdx? (·.rule.id == id) with
  | some i => .ref (i+1)
  | none => .fixed .tUnknown

/-- Effective yesterday is different from accepted today. Missing event
    data at this cutoff cannot be recovered by reading a later equation. -/
def contribution (nodes : List Node) (day : Date) (r : TransitionRecord) : Test :=
  let own := Test.fixed (r.act.effective (r.query day))
  if r.act.occurred.isNone || r.act.scope.begins.isNone then own.both (.fixed .tUnknown)
  else own.both (reference nodes r.rule)

/-- Candidate that has not been displaced by a strictly later opposite
    contribution. Equal dates never break a tie in either direction. -/
def surviving (use : TransitionRecord → Test) (rows : List TransitionRecord)
    (prior : Truth3) (sign : Bool) : Test :=
  let opposite := rows.filter (·.act.establishes != sign)
  let persisting := (Test.fixed (if sign then prior else k3Not prior)).both
    (Test.any (opposite.map use)).neg
  let paths := (rows.filter (·.act.establishes == sign)).map fun r =>
    let later := opposite.filter fun s =>
      r.act.scope.begins.any fun a => s.act.scope.begins.any (a.lt ·)
    (use r).both (Test.any (later.map use)).neg
  persisting.either (Test.any paths)

/-- The two tests used when checking whether a candidate last change
    survives. In a negative context a definite lower bit blocks it. -/
def may (f : Frame) (t : Test) :=
  canBeTrue (evalCondPolarity f.core f.env f.layer "" false f.eval.upper f.eval.lower t.code)

private def blocks (f : Frame) (t : Test) :=
  !canBeFalse (evalCondPolarity f.core f.env f.layer "" true f.eval.upper f.eval.lower t.code)

private theorem can_or (a b : ApproxResult ApproxBool) :
    canBeTrue (abOr a b) = (canBeTrue a || canBeTrue b) := by
  rcases a with ⟨_|⟨_|_|_⟩,_⟩ <;> rcases b with ⟨_|⟨_|_|_⟩,_⟩ <;> rfl

private theorem false_or (a b : ApproxResult ApproxBool) :
    canBeFalse (abOr a b) = (canBeFalse a && canBeFalse b) := by
  rcases a with ⟨_|⟨_|_|_⟩,_⟩ <;> rcases b with ⟨_|⟨_|_|_⟩,_⟩ <;> rfl

private theorem can_neg (a : ApproxResult ApproxBool) :
    canBeTrue (abNot a) = canBeFalse a := by
  rcases a with ⟨_|⟨_|_|_⟩,_⟩ <;> rfl

private theorem may_both (f : Frame) (a b : Test) :
    may f (a.both b) = (may f a && may f b) := by
  simp only [may,Test.both,eval_cAnd,canBeTrue_abAnd]

private theorem may_either (f : Frame) (a b : Test) :
    may f (a.either b) = (may f a || may f b) := by
  simp only [may,Test.either,eval_cOr,can_or]

private theorem may_any (f : Frame) (ts : List Test) :
    may f (Test.any ts) = ts.any (may f) := by
  induction ts with
  | nil => rfl
  | cons a rest ih => exact (may_either f a (Test.any rest)).trans (by rw [ih]; rfl)

private theorem may_none (f : Frame) (ts : List Test) :
    may f (Test.any ts).neg = !ts.any (blocks f) := by
  induction ts with
  | nil => rfl
  | cons a rest ih =>
    change may f (a.either (Test.any rest)).neg = _
    simp only [may,blocks,Test.neg,Test.either,eval_cNot,eval_cOr,can_neg,false_or,
      List.any_cons,Bool.not_or,Bool.not_not,Bool.not_false] at ih ⊢
    rw [ih]

/-- Read a solved path as an ordinary three-valued history change. -/
def change (f : Frame) (nodes : List Node) (d : Date) (r : TransitionRecord) : History.Change :=
  let path := match nodes.findIdx? (·.rule.id == r.rule) with
    | some i => f.eval.judgmentTruth f.core (i+1)
    | none => Truth3.tUnknown
  let available := if r.act.occurred.isNone || r.act.scope.begins.isNone then Truth3.tUnknown else path
  let value := k3And2 (r.act.effective (r.query d)) available
  ⟨r.act.scope.begins,r.act.establishes,value⟩

private theorem bits (f : Frame) (i : Nat) :
    getBool f.eval.lower i = true → getBool f.eval.upper i = true := by
  by_cases h : i < f.size
  · exact f.stable.consistent i h
  · have absent : ∀ (xs : List Bool) (n : Nat), xs.length ≤ n → getBool xs n = false := by
      intro xs
      induction xs with
      | nil => intros; rfl
      | cons x xs ih =>
        intro n hn
        cases n with
        | zero => simp at hn
        | succ n => exact ih n (by simpa using hn)
    rw [absent _ i (by rw [f.stable.lo]; omega)]
    simp

private theorem contribution_bits (f : Frame) (nodes : List Node) (d : Date) (r : TransitionRecord) :
    may f (contribution nodes d r) = ((change f nodes d r).effective != .tFalse) ∧
    blocks f (contribution nodes d r) =
      ((change f nodes d r).effective == .tTrue && r.act.scope.begins.isSome) := by
  unfold change contribution
  by_cases missing : (r.act.occurred.isNone || r.act.scope.begins.isNone) = true
  · simp only [missing,if_true]
    cases r.act.effective (r.query d) <;> exact ⟨rfl,rfl⟩
  have dated : r.act.scope.begins.isSome = true := by
    cases h : r.act.scope.begins <;> simp_all
  simp only [missing,if_false,dated,Bool.and_true,reference]
  cases k : nodes.findIdx? (·.rule.id == r.rule) with
  | none => cases r.act.effective (r.query d) <;> exact ⟨rfl,rfl⟩
  | some i =>
    have le := bits f (f.core.rules.length + (i+1))
    simp only [may,blocks,Test.both,Test.ref,Test.fixed,eval_cAnd,evalCondPolarity,
      evalAtomPolarity,RefEvalResult.judgmentTruth,RefEvalResult.ruleTruth,↓reduceIte,Bool.false_eq_true]
    cases r.act.effective (r.query d) <;>
      cases a : getBool f.eval.lower (f.core.rules.length + (i+1)) <;>
      cases b : getBool f.eval.upper (f.core.rules.length + (i+1)) <;>
      first | exact ⟨rfl,rfl⟩ | exact (Bool.noConfusion ((le a).symm.trans b))

/-- For any finite history the upper test of each sign coincides with
    the existing possible-last-change test on the solved contributions. -/
theorem possible_history (f : Frame) (nodes : List Node) (d : Date) (rows : List TransitionRecord)
    (prior : Truth3) (sign : Bool) :
    may f (surviving (contribution nodes d) rows prior sign) =
      History.possible prior (rows.map (change f nodes d)) sign := by
  let values := change f nodes d
  have any_map {α β : Type} (g : α → β) (p : β → Bool) (xs : List α) :
      (xs.map g).any p = xs.any (fun x => p (g x)) := by
    induction xs <;> simp_all
  have old : may f (.fixed (if sign then prior else k3Not prior)) =
      (prior != (if sign then Truth3.tFalse else .tTrue)) := by
    cases sign <;> cases prior <;> rfl
  have left (r : TransitionRecord) := (contribution_bits f nodes d r).1
  have right (r : TransitionRecord) := (contribution_bits f nodes d r).2
  simp only [History.possible,surviving,may_either,may_both,old,may_none,may_any,any_map,
    Function.comp_def,List.any_filter,left,right]
  change _ = (((prior != (if sign then Truth3.tFalse else .tTrue)) &&
    !rows.any (fun r => (values r).establishes == !sign &&
      (values r).effective == .tTrue && (values r).effectiveFrom.isSome)) ||
    rows.any fun r => (values r).establishes == sign && (values r).effective != .tFalse &&
      !rows.any fun s => ((values s).establishes == !sign && (values s).effective == .tTrue &&
        (values s).effectiveFrom.isSome) &&
        (values r).effectiveFrom.any fun a => (values s).effectiveFrom.any (a.lt ·))
  have opp (a : Bool) : (a == !sign) = (a != sign) := by cases a <;> cases sign <;> rfl
  have direction (r : TransitionRecord) : (values r).establishes = r.act.establishes := rfl
  have onset (r : TransitionRecord) : (values r).effectiveFrom = r.act.scope.begins := rfl
  simp only [direction,onset,opp,Bool.and_assoc,Bool.and_left_comm,Bool.and_comm]

/-- Inconsistent definite grounds and unresolved opposition cannot
    certify a positive state. Nor does a conflict establish its negation. -/
def consensus (pos neg : Test) := pos.both (neg.neg.either (.fixed .tUnknown))

theorem conflict (f : Frame) (negative : Bool) :
    let t := consensus (.fixed .tTrue) (.fixed .tTrue)
    evalCondPolarity f.core f.env f.layer "" negative f.eval.lower f.eval.upper t.code =
      .ok .tUnknown := by cases negative <;> rfl

def Snapshot.state (s : Snapshot laws raw layer) (nodes : List Node) (initial : State)
    (address : LocalEffects.Relation) : Test :=
  let rows := s.rows.filter (fun r => relation r == address)
  if rows.isEmpty then .fixed .tUnknown else
  let side := surviving (contribution nodes s.day) rows (initial (address,s.day))
  consensus (side true) (side false)

/-- Immediate exercises are tested on their own day. A transition's
    authorization is necessary here and its active state is separately
    checked at every read. Neither is inferred from this network. -/
def Snapshot.base (s : Snapshot laws raw layer) (n : Node) : Truth3 :=
  if (raw.withCutoff s.day).atRecord.timeline.event n.event != some s.day then .tUnknown else
  match n.state with
  | none => s.program.supportTruth s.history.result n.rule n.rule.primary
  | some address =>
    match s.rows.find? (fun r => r.rule == n.rule.id && relation r == address) with
    | some r => r.act.authorizedExercise s.day
    | none => .tUnknown

/-- The exercise must have been accepted on its own date. The same named
    conclusion still needs support at the read date, including exceptions,
    exclusions and rebuttals introduced since the exercise. -/
def Snapshot.read (s : Snapshot laws raw layer) (nodes : List Node) (initial : State)
    (clock : Clock) (consumer : Option String) (n : Node) : Test :=
  match n.state with
  | some address => s.state nodes initial address
  | none =>
    match (raw.withCutoff s.day).atRecord.timeline.event n.event with
    | none => .fixed .tUnknown
    | some d =>
      let order := match consumer with
        | none => optBoolToTruth3 (some (d.le s.day))
        | some key => clock.available n.event key d s.day
      let support := s.program.supportTruth s.history.result n.rule n.rule.primary
      (Test.fixed (k3And2 order support)).both (reference nodes n.rule.id)

private theorem read_gate (f : Frame) (a b : Truth3) (path : Test)
    (yes : holds f ((Test.fixed (k3And2 a b)).both path) = true) :
    b = .tTrue ∧ holds f path = true := by
  simp only [holds,Test.both,eval_cAnd,isDefTrue_abAnd,Bool.and_eq_true] at yes
  refine ⟨?_,yes.2⟩
  have gate := yes.1
  cases a <;> cases b <;> first | rfl | contradiction

/-- A definite immediate read has both the named support in this snapshot
    and an accepted path in the causal network. -/
theorem Snapshot.read_supported (s : Snapshot laws raw layer) (nodes : List Node)
    (initial : State) (clock : Clock) (consumer : Option String) (n : Node) (f : Frame)
    (immediate : n.state = none)
    (yes : holds f (s.read nodes initial clock consumer n) = true) :
    s.program.supportTruth s.history.result n.rule n.rule.primary = .tTrue ∧
      holds f (reference nodes n.rule.id) = true := by
  simp only [read,immediate] at yes
  split at yes
  · contradiction
  · exact read_gate _ _ _ _ yes

private def equation (nodes : List Node) (initial : State) (clock : Clock)
    (has : Need → Bool) (days : List (Snapshot laws raw layer)) (n : Node) : Equation :=
  let id := n.rule.id
  match raw.atRecord.timeline.event n.event with
  | none => ⟨id,.tUnknown,[]⟩
  | some d =>
    if raw.timeline.asOf.lt d then ⟨id,.tFalse,[]⟩ else
    match days.find? (·.day == d) with
    | none => ⟨id,.tUnknown,[]⟩
    | some s =>
      let needs := nodes.flatMap fun source =>
        [true,false].filterMap fun sign =>
          if has ⟨id,source.rule.id,sign⟩ then
            let t := s.read nodes initial clock (some n.event) source
            some (if sign then t else t.neg)
          else none
      ⟨id,s.base n,needs⟩

/-- Use the same membership relation as norm lowering. The declaration
    need not use the same side of a correlative position as its reader. -/
def readsExerciseNorm (nodes : List Node) (r : StatutoryRule) : Bool :=
  r.normPremises.any fun n => nodes.any fun x => n.matches x.rule

/-- No active or fallback ground of a permitted family read can be a
    constrained exercise, for any selection at any replay date. -/
theorem no_exercise_ground {nodes : List Node} {r : StatutoryRule}
    (closed : readsExerciseNorm nodes r = false)
    {n : NormRef} (premise : n ∈ r.normPremises) {x : Node} (exercise : x ∈ nodes)
    (editions selected : List StatutoryRule) :
    x.rule ∉ n.grounds editions selected := by
  intro ground
  have matched : n.matches x.rule = true := by
    simp only [NormRef.grounds] at ground
    split at ground <;> exact (List.mem_filter.mp ground).2
  have used : readsExerciseNorm nodes r = true :=
    List.any_eq_true.mpr ⟨n,premise,List.any_eq_true.mpr ⟨x,exercise,matched⟩⟩
  rw [closed] at used
  contradiction

/-- Keep the causal test separate from source WFS. A constrained result
    must not leak back through the unconstrained statutory path. -/
private def checkBoundary (rules : List StatutoryRule) (nodes : List Node) (raw : Case) :
    Except String Unit := do
  let claims := nodes.flatMap (·.rule.claims)
  let paths := nodes.map (·.rule.id)
  for n in nodes do
    if n.rule.scopedEffect.isSome then
      throw ("scoped effect requires a separate effect query: " ++ n.rule.id)
    if !n.rule.supersedes.isEmpty || n.rule.permanentSupersession then
      throw ("displacement requires independent history: " ++ n.rule.id)
    if !n.rule.rebuts.isEmpty || !n.rule.overrides.isEmpty then
      throw ("outgoing exercise attack: " ++ n.rule.id)
    if n.state.any (fun a => (raw.fact a.observation).isSome) then
      throw ("supply dated initial state separately: " ++ n.rule.id)
  for r in rules do
    if readsExerciseNorm nodes r || (r.leaves.any fun
      | .judgment k => claims.contains k.canonical
      | .supportedBy id _ => paths.contains id
      | _ => false) then throw ("unconstrained exercise dependency: " ++ r.id)

structure Trace (laws : List StatutePackage) (raw : Case) (layer : EvalLayer) where
  days : List (Snapshot laws raw layer)
  goal : Equation
  actions : List Equation

private def evaluate (laws : List StatutePackage) (raw : Case) (layer : EvalLayer)
    (target : String) (initial : State) (clock : Clock) (valid : List String → Bool)
    (has : Need → Bool) : Except String (Trace laws raw layer) := do
  let catalog ← prepareCatalog laws
  let rules := catalog.rules
  let nodes := rules.filterMap node
  checkBoundary rules nodes raw
  unless valid (nodes.map (·.rule.id)) do throw "unknown causal endpoint"
  let some goal := nodes.find? (·.rule.id == target) | throw ("unknown causal target: " ++ target)
  let now ← DatedEffects.read catalog raw layer raw.timeline.asOf
  let dates := nodes.filterMap (fun n => raw.atRecord.timeline.event n.event)
  let earlier ← (dates.eraseDups.filter (·.lt now.day)).mapM (DatedEffects.read catalog raw layer)
  let days := now :: earlier
  let query := Snapshot.read now nodes initial clock none goal
  return ⟨days,⟨target,.tTrue,[query]⟩,nodes.map (equation nodes initial clock has days)⟩

private def compute (laws : List StatutePackage) (raw : Case) (needs : List Need) (target : String)
    (initial : State) (clock : Clock := {}) (layer := EvalLayer.adjudicative) :=
  evaluate laws raw layer target initial clock
    (fun ids => needs.all (fun e => ids.contains e.consumer && ids.contains e.source))
    needs.contains

/-- Distinct edge lists may compute the same trace. The certificate still
    records the precise question, initial state, clock and edges supplied. -/
structure Result (laws : List StatutePackage) (raw : Case) (layer : EvalLayer)
    (needs : List Need) (target : String) (initial : State) (clock : Clock)
    extends Trace laws raw layer where
  private mk ::
  computed : compute laws raw needs target initial clock layer = .ok toTrace

def run (laws : List StatutePackage) (raw : Case) (needs : List Need) (target : String)
    (initial : State) (clock : Clock := {}) (layer := EvalLayer.adjudicative) :
    Except String (Result laws raw layer needs target initial clock) :=
  (certifyResult (compute laws raw needs target initial clock layer)).map fun r => ⟨r.val,r.property⟩

variable {needs : List Need} {target : String} {initial : State} {clock : Clock}

theorem Result.replay (r : Result laws raw layer needs target initial clock) :
    run laws raw needs target initial clock layer = .ok r := by
  unfold run
  rw [certifyResult_ok r.computed]
  rfl

def Result.network (r : Result laws raw layer needs target initial clock) := frame (r.goal :: r.actions)
def Result.answer (r : Result laws raw layer needs target initial clock) := r.network.eval.ruleTruth 0

/-- Acceptance is indexed separately from state. A successful termination
    can leave a false state, and another producer can supply the same state. -/
def Result.action (r : Result laws raw layer needs target initial clock) (i : Fin r.actions.length) :=
  r.network.eval.ruleTruth (i.val + 1)

theorem Result.requires (r : Result laws raw layer needs target initial clock) (i : Fin r.actions.length)
    (accepted : r.action i = .tTrue) :
    (r.actions.get i).base = .tTrue ∧
      ∀ t ∈ (r.actions.get i).needs, holds r.network t = true := by
  refine necessary r.network _ (i.val + 1) ?_ accepted
  simp only [network,frame,List.getElem?_map,List.getElem?_enum,
    List.getElem?_cons_succ,List.getElem?_eq_getElem i.isLt]
  rfl

/-- All solutions of the alternating least-fixed-point equations agree
    on each determined answer, including for negative cycles. -/
theorem Result.definite (r : Result laws raw layer needs target initial clock) (other : RefEvalResult)
    (stable : r.network.Stable other) (settled : r.answer ≠ .tUnknown) :
    other.ruleTruth 0 = r.answer := by
  have hi : 0 < r.network.size := by simp [Frame.size,network,frame]; omega
  exact r.network.definite stable ⟨0,hi⟩ settled

private theorem forget (laws : List StatutePackage) (raw : Case) (needs : List Need)
    (target : String) (initial : State) (clock : Clock) (layer : EvalLayer) :
    (run laws raw needs target initial clock layer).map Result.toTrace =
      compute laws raw needs target initial clock layer := by
  unfold run
  apply certifyResult_forget
  intro a; rfl

/-- Extensional equality includes permutations, duplicates and arbitrary
    reordering of dependent edges. Diagnostics and the full WFS agree. -/
theorem same_edges (laws : List StatutePackage) (raw : Case) {a b : List Need}
    (same : ∀ e, e ∈ a ↔ e ∈ b) (target : String) (initial : State) (clock : Clock)
    (layer : EvalLayer) :
    (run laws raw a target initial clock layer).map Result.toTrace =
      (run laws raw b target initial clock layer).map Result.toTrace := by
  have mem : a.contains = b.contains := by
    funext e
    apply Bool.eq_iff_iff.mpr
    simp [same]
  have checks : ∀ p : Need → Bool, a.all p = b.all p := by
    intro p
    apply Bool.eq_iff_iff.mpr
    simp only [List.all_eq_true,same]
  simp only [forget,compute,mem,checks]

theorem order_independent (laws : List StatutePackage) (raw : Case) {a b : List Need}
    (h : a.Perm b) (target : String) (initial : State) (clock : Clock) (layer : EvalLayer) :
    (run laws raw a target initial clock layer).map Result.toTrace =
      (run laws raw b target initial clock layer).map Result.toTrace :=
  same_edges laws raw (fun _ => h.mem_iff) target initial clock layer

end LexKernel.CausalComposition
