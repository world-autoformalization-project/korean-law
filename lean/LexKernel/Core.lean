/-!
# LexKernel.Core — Plane 1 Pure Statutory Normative IR (Lean 4)

해석이 필요한 개념의 판단은 외부 입력으로만 받는다.
-/

namespace LexKernel

/-- 원문 효력 시점 비교를 위한 단순 날짜 구조체 (YYYY-MM-DD) -/
structure Date where
  year  : Nat
  month : Nat
  day   : Nat
  deriving Repr, DecidableEq

def Date.toOrd (d : Date) : Nat :=
  d.year * 10000 + d.month * 100 + d.day

def Date.le (a b : Date) : Bool :=
  a.toOrd <= b.toOrd

def Date.lt (a b : Date) : Bool :=
  a.toOrd < b.toOrd

/-- Half-open application periods share one boundary convention. The
    declaration determines which date to use as the anchor. -/
def Date.inPeriod (day start : Date) (stop : Option Date) : Bool :=
  start.le day && stop.all (day.lt ·)

@[simp] theorem Date.outside_stop (day start : Date) :
    day.inPeriod start (some day) = false := by
  simp [inPeriod,Date.lt]

theorem Date.empty_period (day same : Date) : day.inPeriod same (some same) = false := by
  simp [inPeriod, Date.le, Date.lt]

/-- C1 & C8: 성문법 원문 1:1 앵커 및 Bi-temporal 효력 구간 -/
structure SourceSpan where
  statuteId     : String
  articlePath   : String
  effectiveFrom : Date
  effectiveTo   : Option Date
  verbatimHash  : String
  deriving Repr, DecidableEq

/-- 특정 기준일(`asOf`)에 해당 조문이 유효하게 시행 중인지 판별 -/
def SourceSpan.isEffectiveOn (s : SourceSpan) (asOf : Date) : Bool :=
  asOf.inPeriod s.effectiveFrom s.effectiveTo

/-- 행위 자체의 유효성. 특정 사유에 대한 판단은 별도 명제이다. -/
inductive LegalValidity where
  | valid
  | void
  | pendingVoid (cureCondition : String)
  deriving Repr, DecidableEq

/-- An issue identifies what two explicit, contrary findings disagree about.
    Only opposability names an actor. A ground is a substantive identifier,
    independent of the rule(s) producing a finding about it. -/
inductive ActQuestion where
  | opposability (thirdParty : String)
  | enforceability (performance : String)
  | operativeness (effect : String)
  | invalidatingGround (ground : String)
  | lawfulness (standard : String)
  | reviewability (remedy : String)
  deriving Repr, DecidableEq

def ActQuestion.bindParty (f : String → String) : ActQuestion → ActQuestion
  | .opposability who => .opposability (f who)
  | other => other

/-- C3 (축 2): 증명도 (Standard of Proof) -/
inductive ProofStandard where
  | beyondReasonableDoubt  -- 형사: 합리적 의심 없는 증명
  | highProbability        -- 민사 본안: 고도의 개연성 (본증)
  | primaFacie             -- 보전처분·임차권등기명령 등: 소명
  deriving Repr, DecidableEq

/-- v0.5: 증명도 계층 수치 및 충족 판별 -/
def ProofStandard.level : ProofStandard -> Nat
  | .primaFacie            => 1
  | .highProbability       => 2
  | .beyondReasonableDoubt => 3

def meetsProofStandard (actual required : ProofStandard) : Bool :=
  actual.level >= required.level

/-- v0.5: Kleene K3 삼치논리 진리값 -/
inductive Truth3 where
  | tTrue
  | tFalse
  | tUnknown
  deriving Repr, DecidableEq

def k3Not : Truth3 -> Truth3
  | .tTrue    => .tFalse
  | .tFalse   => .tTrue
  | .tUnknown => .tUnknown

def k3And2 : Truth3 -> Truth3 -> Truth3
  | .tFalse, _     => .tFalse
  | _, .tFalse     => .tFalse
  | .tTrue, .tTrue => .tTrue
  | _, _           => .tUnknown

def k3Or2 : Truth3 -> Truth3 -> Truth3
  | .tTrue, _        => .tTrue
  | _, .tTrue        => .tTrue
  | .tFalse, .tFalse => .tFalse
  | _, _             => .tUnknown

def k3And : List Truth3 -> Truth3
  | []      => .tTrue
  | x :: xs => k3And2 x (k3And xs)

def k3Or : List Truth3 -> Truth3
  | []      => .tFalse
  | x :: xs => k3Or2 x (k3Or xs)

def evalGuardedFallback (canonicalPresent : Bool) (primary fallback : Truth3) : Truth3 :=
  if canonicalPresent then primary else fallback

def optBoolToTruth3 : Option Bool -> Truth3
  | some true  => .tTrue
  | some false => .tFalse
  | none       => .tUnknown

/-- C3 (축 2): 법문 명시 사실·입증·추정·간주 상태 -/
inductive EpistemicStatus (Actor : Type) where
  | proved       (std : ProofStandard)
  | disproved    (std : ProofStandard)
  | legalFiction (source : SourceSpan)                       -- "~로 본다" (반증 원천 불가)
  | presumed     (rebuttalBearer : Actor) (source : SourceSpan) -- "~로 추정한다" (반증 가능, 입증책임 전환)
  | unproven     (burdenBearer : Actor) (std : ProofStandard)   -- 진위불명 (Non Liquet)
  deriving Repr, DecidableEq

/-- 해당 사실 상태가 반증 가능한지 여부 -/
def EpistemicStatus.isRebuttable {Actor : Type} : EpistemicStatus Actor -> Bool
  | .legalFiction _ => false
  | .presumed _ _   => true
  | .proved _       => true
  | .disproved _    => true
  | .unproven _ _   => true

/-- Subjects for independent review of a statutory question. A topic
    carries no burden assignment, answer, or rule of decision. -/
inductive SlotKind where
  | empiricalSlot (unit : String)
  | normativeSlot
  | discretionSlot (agency : String)
  | generalClauseSlot (clauseRef : String)
  deriving Repr, DecidableEq

/-- A scope is part of the legal identity. A declared parameter may be
    bound once to a case and object. Concrete contexts are not variables. -/
structure ActionScope where
  office : String
  context : String
  parameter : Bool := false
  instanceKey : Option (String × String) := none
  deriving Repr, DecidableEq

/-- Signed conduct and institutional change share a single action identity. -/
structure ActionTerm where
  id : String
  refrain : Bool := false
  qualifiers : List (String × String) := []
  scopes : List ActionScope := []
  deriving Repr, DecidableEq

def ActionTerm.flip (a : ActionTerm) : ActionTerm := { a with refrain := !a.refrain }

@[simp] theorem ActionTerm.flip_flip (a : ActionTerm) : a.flip.flip = a := by
  cases a
  simp [flip]

/-- C2: 호펠드(Hohfeld) 8대 기본 법적 지위 -/
inductive HohfeldPosition (Actor : Type) where
  | claim      (holder : Actor) (counterparty : Actor) (act : ActionTerm)
  | duty       (bearer : Actor) (beneficiary : Actor)  (act : ActionTerm)
  | privilege  (holder : Actor) (counterparty : Actor) (act : ActionTerm)
  | noRight    (bearer : Actor) (counterparty : Actor) (act : ActionTerm)
  | power      (holder : Actor) (subject : Actor)      (effect : ActionTerm)
  | liability  (bearer : Actor) (actor : Actor)        (effect : ActionTerm)
  | immunity   (holder : Actor) (counterparty : Actor) (effect : ActionTerm)
  | disability (bearer : Actor) (counterparty : Actor) (effect : ActionTerm)
  deriving Repr, DecidableEq

def HohfeldPosition.mapAction {Actor : Type} (f : ActionTerm → ActionTerm) :
    HohfeldPosition Actor → HohfeldPosition Actor
  | .claim a b t => .claim a b (f t)
  | .duty a b t => .duty a b (f t)
  | .privilege a b t => .privilege a b (f t)
  | .noRight a b t => .noRight a b (f t)
  | .power a b t => .power a b (f t)
  | .liability a b t => .liability a b (f t)
  | .immunity a b t => .immunity a b (f t)
  | .disability a b t => .disability a b (f t)

/-- 호펠드 상관관계 (Correlative): Claim ↔ Duty, Privilege ↔ NoRight, Power ↔ Liability, Immunity ↔ Disability -/
def HohfeldPosition.correlative {Actor : Type} :
    HohfeldPosition Actor -> HohfeldPosition Actor
  | .claim h c a      => .duty c h a
  | .duty b h a       => .claim h b a
  | .privilege h c a  => .noRight c h a.flip
  | .noRight b c a    => .privilege c b a.flip
  | .power h s e      => .liability s h e
  | .liability b a e  => .power a b e
  | .immunity h c e   => .disability c h e
  | .disability b c e => .immunity c b e

/-- 호펠드 대립관계 (Opposite): Claim ↔ NoRight, Duty ↔ Privilege, Power ↔ Disability, Liability ↔ Immunity -/
def HohfeldPosition.opposite {Actor : Type} :
    HohfeldPosition Actor -> HohfeldPosition Actor
  | .claim h c a      => .noRight h c a
  | .noRight h c a    => .claim h c a
  | .duty b c a       => .privilege b c a.flip
  | .privilege b c a  => .duty b c a.flip
  | .power h s e      => .disability h s e
  | .disability h s e => .power h s e
  | .liability b a e  => .immunity b a e
  | .immunity b a e   => .liability b a e

/-- C5: 켈젠 규범 단계구조 (NormRank) -/
inductive NormRank where
  | constitution
  | statute
  | presidentialDecree
  | ministerialRule
  | localOrdinance
  | contract
  deriving Repr, DecidableEq

def NormRank.level : NormRank -> Nat
  | .constitution       => 6
  | .statute            => 5
  | .presidentialDecree => 4
  | .ministerialRule    => 3
  | .localOrdinance     => 2
  | .contract           => 1

/-- The reference evaluator also accepts abstract finite programs. Only
    the compiler translates a statutory rank to this numerical scale. -/
abbrev NormRank.coversLevel (source target : Nat) : Prop := target ≤ source

abbrev NormRank.atLeast (source target : NormRank) : Prop :=
  coversLevel source.level target.level

abbrev NormRank.above (source target : NormRank) : Prop :=
  target.level < source.level

theorem NormRank.same_iff (a b : NormRank) :
    a.atLeast b ∧ b.atLeast a ↔ a = b := by
  cases a <;> cases b <;> decide

theorem NormRank.above_iff (a b : NormRank) :
    a.above b ↔ a.atLeast b ∧ ¬ b.atLeast a := by
  simp only [above,atLeast,coversLevel]
  omega

/-- C5: 비단조 우선순위 근거 -/
inductive OverrideReason where
  | lexSuperior
  | lexSpecialis
  | lexPosterior
  | mandatoryProvision
  | notwithstandingClause
  deriving Repr, DecidableEq

/-- C6: 법영역별 해석 가드레일 (Plane 2 해석 레이어에 적용되는 제약 태그) -/
inductive InterpretationRegime where
  | literalOnly            -- 문언 외의 확장 해석은 이 모형에서 허용하지 않음
  | criminalStrict         -- 형법: 피고인 불리 유추 절대 금지, 유리 유추 비대칭 허용
  | taxStrict              -- 조세법: 엄격해석 원칙
  | civilFlexible          -- 민사법: 흠결 보충 허용
  | protectiveTeleological -- 사회법·약자보호 특별법
  deriving Repr, DecidableEq

inductive InterpretiveOp where
  | literal
  | analogy
  | teleologicalReduction
  | eContrario
  deriving Repr, DecidableEq

inductive EffectDirection where
  | advantageous   -- 수범자(피고인/납세자/임차인)에게 유리
  | disadvantageous -- 수범자에게 불리
  deriving Repr, DecidableEq

/-- K1: 법영역별 해석 연산 허용 여부 판별 함수 -/
def allowInterpretiveOp (r : InterpretationRegime) (op : InterpretiveOp) (dir : EffectDirection) : Bool :=
  match r, op, dir with
  | _, .literal, _                            => true
  | .literalOnly, _, _                        => false
  | .criminalStrict, .analogy, .disadvantageous => false
  | .criminalStrict, .teleologicalReduction, .disadvantageous => false
  | .criminalStrict, _, _                     => true
  | .taxStrict, .analogy, _                   => false
  | .taxStrict, .teleologicalReduction, .disadvantageous => false
  | .taxStrict, _, _                          => true
  | .civilFlexible, _, _                      => true
  | .protectiveTeleological, _, _             => true

/-- C6: 열거 규정 성격 (한정열거 vs 예시열거) -/
inductive ListNature where
  | exhaustive    -- 한정열거: 반대해석(e contrario) 허용
  | illustrative  -- 예시열거: 반대해석 금지
  deriving Repr, DecidableEq

def allowEContrario : ListNature -> Bool
  | .exhaustive   => true
  | .illustrative => false

/-! ## Core Meta-Theorems (법철학·법학방법론 기반 코어 정리) -/

/-- 정리 1: 호펠드 상관관계는 대합(Involution)이다. -/
theorem hohfeld_correlative_involution {Actor : Type} (p : HohfeldPosition Actor) :
    p.correlative.correlative = p := by
  cases p <;> simp [HohfeldPosition.opposite, HohfeldPosition.correlative]

/-- 정리 2: 호펠드 대립관계는 대합(Involution)이다. -/
theorem hohfeld_opposite_involution {Actor : Type} (p : HohfeldPosition Actor) :
    p.opposite.opposite = p := by
  cases p <;> simp [HohfeldPosition.opposite, HohfeldPosition.correlative]

/-- 정리 3: 법률상 간주("~로 본다")는 어떠한 경우에도 반증 불가능하다. -/
theorem legalFiction_irrebuttable {Actor : Type} (s : SourceSpan) :
    (EpistemicStatus.legalFiction (Actor := Actor) s).isRebuttable = false := rfl

/-- 정리 4: 죄형법정주의 가드 — 형사 영역에서 피고인에게 불리한 유추해석은 원천 차단된다. -/
theorem criminal_disadvantageous_analogy_forbidden :
    allowInterpretiveOp .criminalStrict .analogy .disadvantageous = false := rfl

/-- 정리 5: 형사 영역에서 피고인에게 유리한 유추해석은 비대칭적으로 허용된다. -/
theorem criminal_advantageous_analogy_allowed :
    allowInterpretiveOp .criminalStrict .analogy .advantageous = true := rfl

/-- 정리 6: 예시적 열거 규정에서는 반대해석(e contrario)이 금지된다. -/
theorem illustrative_forbids_eContrario :
    allowEContrario .illustrative = false := rfl

/-- 이 모형에서 채택한 여섯 등급의 순서. 개별 규율의 관할이나 적용 가능성은 별도 요건이다. -/
theorem kelsen_rank_strict_hierarchy :
    NormRank.contract.level < NormRank.localOrdinance.level ∧
    NormRank.localOrdinance.level < NormRank.ministerialRule.level ∧
    NormRank.ministerialRule.level < NormRank.presidentialDecree.level ∧
    NormRank.presidentialDecree.level < NormRank.statute.level ∧
    NormRank.statute.level < NormRank.constitution.level := by
  decide

/-- 정리 8: 물론해석(a fortiori — a minori ad maius) 단조성 정리.
    금지 술어가 심각도 순서에 대해 상향 폐포(upward-closed)이면,
    경한 행위 a가 금지될 때 더 중한 행위 b도 반드시 금지된다. -/
theorem a_fortiori_monotone (prohibited : Nat -> Prop)
    (hMono : ∀ a b, a <= b -> prohibited a -> prohibited b)
    (a b : Nat) (hLe : a <= b) (hA : prohibited a) :
    prohibited b :=
  hMono a b hLe hA

/-- v0.4/v0.6: Shared integer arithmetic helpers using mathematical floor division (`Int.fdiv`, exact for all `b ≠ 0`) -/
def intMin (a b : Int) : Int := if a <= b then a else b
def intMax (a b : Int) : Int := if a >= b then a else b
def intFloorDiv (a b : Int) : Int := if b == 0 then 0 else Int.fdiv a b

theorem intMin_le_left (a b : Int) : intMin a b <= a := by
  unfold intMin
  split
  · exact Int.le_refl _
  · omega

theorem intMin_le_right (a b : Int) : intMin a b <= b := by
  unfold intMin
  split
  · assumption
  · exact Int.le_refl _

theorem intMax_le_left (a b : Int) : a <= intMax a b := by
  unfold intMax
  split
  · exact Int.le_refl _
  · omega

theorem intMax_le_right (a b : Int) : b <= intMax a b := by
  unfold intMax
  split
  · omega
  · exact Int.le_refl _

/-! ## v0.5: K3, ProofStandard & 3-State Option Int Evaluator Helpers and Core Lemmas -/

theorem proof_standard_reflexive (s : ProofStandard) : meetsProofStandard s s = true := by
  cases s <;> decide

theorem proof_standard_transitive (a b c : ProofStandard)
    (h1 : meetsProofStandard a b = true) (h2 : meetsProofStandard b c = true) :
    meetsProofStandard a c = true := by
  cases a <;> cases b <;> cases c <;> simp_all [meetsProofStandard, ProofStandard.level]

theorem k3_not_unknown_is_unknown : k3Not .tUnknown = .tUnknown := rfl

theorem k3_not_involutive (a : Truth3) : k3Not (k3Not a) = a := by
  cases a <;> rfl

theorem k3_de_morgan_and (a b : Truth3) :
    k3Not (k3And2 a b) = k3Or2 (k3Not a) (k3Not b) := by
  cases a <;> cases b <;> rfl

theorem k3_de_morgan_or (a b : Truth3) :
    k3Not (k3Or2 a b) = k3And2 (k3Not a) (k3Not b) := by
  cases a <;> cases b <;> rfl

theorem k3And2_eq_true_left {a b : Truth3} (h : k3And2 a b = .tTrue) : a = .tTrue := by
  cases a <;> cases b <;> first | rfl | cases h

theorem k3And2_eq_true_right {a b : Truth3} (h : k3And2 a b = .tTrue) : b = .tTrue := by
  cases a <;> cases b <;> first | rfl | cases h

theorem k3Not_eq_true_iff {a : Truth3} (h : k3Not a = .tTrue) : a = .tFalse := by
  cases a <;> first | rfl | cases h

theorem k3Or2_eq_false_left {a b : Truth3} (h : k3Or2 a b = .tFalse) : a = .tFalse := by
  cases a <;> cases b <;> first | rfl | cases h

theorem k3Or2_eq_false_right {a b : Truth3} (h : k3Or2 a b = .tFalse) : b = .tFalse := by
  cases a <;> cases b <;> first | rfl | cases h

theorem evalGuardedFallback_canonical_eq (p f : Truth3) :
    evalGuardedFallback true p f = p := rfl

/-- 4-state nullable Int input encoding distinguishing `undefined` vs `null` vs integer `number` vs `EpistemicStatus`. -/
inductive NullableInt where
  | missing                                 -- `undefined` (unknown / omitted)
  | nullVal                                 -- `null` (confirmed absent, e.g. no municipal ordinance)
  | num (v : Int)                           -- concrete integer `number` (incl. 0 bps rent freeze)
  | epistemic (s : EpistemicStatus String)  -- `EpistemicStatus` on a numeric `cmp` key
  deriving Repr, DecidableEq

def NullableInt.isPresent : NullableInt -> Bool
  | .missing => false
  | _        => true

/-- Shared Bi-Temporal statutory table representation (Single Source of Truth across all Generated modules). -/
structure BiTemporalRow where
  sourceRecordId : String
  effectiveFrom  : Date
  effectiveTo    : Option Date
  matchKeys      : List (String × String)
  values         : List (String × Int)
  deriving Repr, DecidableEq

def rowMatchesKeys (row : BiTemporalRow) (keys : List (String × String)) : Bool :=
  keys.all fun (k, v) =>
    match row.matchKeys.find? (fun p => p.1 == k) with
    | some (_, rv) => rv == v
    | none => false

def lookupTableInt (rows : List BiTemporalRow) (asOf : Date) (keys : List (String × String)) (col : String) (fallback : Int) : Int :=
  let matched := rows.find? fun r =>
    asOf.inPeriod r.effectiveFrom r.effectiveTo &&
    rowMatchesKeys r keys
  match matched with
  | none => fallback
  | some r =>
    match r.values.find? (fun p => p.1 == col) with
    | some (_, v) => v
    | none => fallback

/-- 3-state lookup key distinguishing missing/unproven (`unknown`) from resolved non-string (`no row match`). -/
inductive LookupKeyVal where
  | missing
  | strVal (v : String)
  | nonString
  deriving Repr, DecidableEq

/-! ## v0.6: 4-Layer Epistemic / Adjudicative / Procedural Burden Algebra -/

inductive BranchKind where
  | preconditions
  | exceptions
  deriving Repr, DecidableEq

inductive BurdenRole where
  | proponent
  | opponent
  deriving Repr, DecidableEq

/-- The role of a proposition and the party that bears the risk are
    distinct. Four legal descriptions map to two procedural directions. -/
inductive PropositionRole where
  | constitutive
  | impeditive
  | extinctive
  | obstructive
  deriving Repr, DecidableEq

def PropositionRole.toBurdenRole : PropositionRole -> BurdenRole
  | .constitutive => .proponent
  | .impeditive   => .opponent
  | .extinctive   => .opponent
  | .obstructive   => .opponent

/-- Unified 6-operator comparator matching `Comparator` (`< | <= | > | >= | == | !=`). -/
inductive CmpOp where
  | lt
  | le
  | gt
  | ge
  | eq
  | ne
  deriving Repr, DecidableEq

/-- Kleene K3 information ordering (`tUnknown` ⊑ `tTrue`, `tUnknown` ⊑ `tFalse`). -/
def Truth3.infoLe : Truth3 -> Truth3 -> Bool
  | .tUnknown, _     => true
  | .tTrue, .tTrue   => true
  | .tFalse, .tFalse => true
  | _, _             => false

/-- Layer 3: Civil pleading closure (`preAdj = tTrue ∧ excAdj ≠ tTrue`). -/
def isBurdenActive (preAdj excAdj : Truth3) : Bool :=
  (preAdj == .tTrue) && (excAdj != .tTrue)

/-- Exact ECMA-262 WhiteSpace ∪ LineTerminator predicate (matches JS `String.prototype.trim()`). -/
def isWhitespaceChar (c : Char) : Bool :=
  let n : Nat := c.toNat
  n == 0x0009 || n == 0x000A || n == 0x000B || n == 0x000C || n == 0x000D ||
  n == 0x0020 || n == 0x00A0 || n == 0x1680 ||
  (Nat.ble 0x2000 n && Nat.ble n 0x200A) ||
  n == 0x2028 || n == 0x2029 || n == 0x202F || n == 0x205F ||
  n == 0x3000 || n == 0xFEFF

/-- Unicode 17 Default_Ignorable_Code_Point. These scalars can be
    meaningful inside text. They cannot serve as a name on their own. -/
private def defaultIgnorable (n : Nat) : Bool :=
  n == 0xAD || n == 0x34F || n == 0x61C || (0x115F ≤ n && n ≤ 0x1160) ||
  (0x17B4 ≤ n && n ≤ 0x17B5) || (0x180B ≤ n && n ≤ 0x180F) ||
  (0x200B ≤ n && n ≤ 0x200F) || (0x202A ≤ n && n ≤ 0x202E) ||
  (0x2060 ≤ n && n ≤ 0x206F) || n == 0x3164 || (0xFE00 ≤ n && n ≤ 0xFE0F) ||
  n == 0xFEFF || n == 0xFFA0 || (0xFFF0 ≤ n && n ≤ 0xFFF8) ||
  (0x1BCA0 ≤ n && n ≤ 0x1BCA3) || (0x1D173 ≤ n && n ≤ 0x1D17A) ||
  (0xE0000 ≤ n && n ≤ 0xE0FFF)

/-- Exclude blank-only submissions without folding, trimming or normalizing
    distinct identifiers. The Braille blank also counts as a filler. -/
def hasVisibleText (s : String) : Bool :=
  s.data.any fun c =>
    let n := c.toNat
    if 0x21 ≤ n && n ≤ 0x7E then true else
      n ≥ 0xA0 && !isWhitespaceChar c && n != 0x2800 && !defaultIgnorable n

def isBlankString (s : String) : Bool := !hasVisibleText s

def normalizeBearer : Option String -> Option String
  | some s => if isBlankString s then none else some s
  | none   => none

theorem normalizeBearer_extended_whitespace :
    normalizeBearer (some "\u00A0\u3000\uFEFF") = none := by
  decide

/-- Canonical non-overlapping burden bearer precedence: static Tier 1/2 > caller Tier 3. -/
def resolveEffectiveBearer (staticBearer inputBearer : Option String) : Option String :=
  match normalizeBearer staticBearer with
  | some b => some b
  | none   => normalizeBearer inputBearer

/-- Resolve the burden at this occurrence with its polarity. -/
def resolveUnprovenUnderBurden
    (burdenBearer : Option String)
    (proponentActor : String)
    (branch : BranchKind)
    (negatedInBranch : Bool)
    (explicitRole : Option BurdenRole) : Bool :=
  if burdenBearer.isNone && explicitRole.isNone then
    false
  else
    let wantsRuleActive : Bool :=
      match explicitRole with
      | some r => r == .proponent
      | none =>
        match burdenBearer with
        | some "$proponent" => true
        | some "$opponent"  => false
        | some b            => b == proponentActor
        | none              => false
    let effectiveNegated : Bool := (branch == .exceptions) != negatedInBranch
    if wantsRuleActive then effectiveNegated else !effectiveNegated

/-- Epistemic support before allocating any procedural risk. -/
def EpistemicStatus.resolvesTo3Opt {Actor : Type}
    (s : EpistemicStatus Actor) (req : Option ProofStandard) : Truth3 :=
  match s with
  | .proved std =>
    match req with
    | some r => if meetsProofStandard std r then .tTrue else .tUnknown
    | none   => .tTrue
  | .disproved std =>
    match req with
    | some r => if meetsProofStandard std r then .tFalse else .tUnknown
    | none   => .tFalse
  | .legalFiction _ => .tTrue
  | .presumed _ _   => .tTrue
  | .unproven _ _   => .tUnknown

theorem EpistemicStatus.unproven_is_unknown {Actor : Type} (a : Actor)
    (s : ProofStandard) (required : Option ProofStandard) :
    (EpistemicStatus.unproven a s).resolvesTo3Opt required = .tUnknown := rfl

/-- Only an assigned risk can settle an evidentiary unknown. The caller
    resolves any explicit permission to read a reported bearer first. -/
def EpistemicStatus.evalAdjudicative
    (s : EpistemicStatus String)
    (req : Option ProofStandard)
    (staticBearer : Option String)
    (proponentActor : String)
    (branch : BranchKind)
    (negatedInBranch : Bool)
    (explicitRole : Option BurdenRole) : Truth3 :=
  let assigned := normalizeBearer staticBearer
  if assigned.isNone && explicitRole.isNone then s.resolvesTo3Opt req else
    match s.resolvesTo3Opt req with
    | .tTrue  => .tTrue
    | .tFalse => .tFalse
    | .tUnknown =>
      if resolveUnprovenUnderBurden assigned proponentActor branch negatedInBranch explicitRole
      then .tTrue else .tFalse

theorem EpistemicStatus.unassigned (s : EpistemicStatus String) (req : Option ProofStandard)
    (actor : String) (br : BranchKind) (neg : Bool) :
    s.evalAdjudicative req none actor br neg none = s.resolvesTo3Opt req := rfl

def evalIntCmp (op : CmpOp) (x y : Int) : Truth3 :=
  match op with
  | .lt => if x < y then .tTrue else .tFalse
  | .le => if x <= y then .tTrue else .tFalse
  | .gt => if x > y then .tTrue else .tFalse
  | .ge => if x >= y then .tTrue else .tFalse
  | .eq => if x == y then .tTrue else .tFalse
  | .ne => if x != y then .tTrue else .tFalse

def evalStrCmp (op : CmpOp) (x y : String) : Truth3 :=
  match op with
  | .lt => if x < y then .tTrue else .tFalse
  | .le => if x <= y then .tTrue else .tFalse
  | .gt => if y < x then .tTrue else .tFalse
  | .ge => if y <= x then .tTrue else .tFalse
  | .eq => if x == y then .tTrue else .tFalse
  | .ne => if x != y then .tTrue else .tFalse

def boolToNat : Bool -> Nat
  | false => 0
  | true  => 1

def evalBoolCmp (op : CmpOp) (x y : Bool) : Truth3 :=
  match op with
  | .lt => if boolToNat x < boolToNat y then .tTrue else .tFalse
  | .le => if boolToNat x <= boolToNat y then .tTrue else .tFalse
  | .gt => if boolToNat x > boolToNat y then .tTrue else .tFalse
  | .ge => if boolToNat x >= boolToNat y then .tTrue else .tFalse
  | .eq => if x == y then .tTrue else .tFalse
  | .ne => if x != y then .tTrue else .tFalse

def evalMismatchCmp : CmpOp -> Truth3
  | .eq => .tFalse
  | .ne => .tTrue
  | _   => .tUnknown

/-- Encodes `boolean | EpistemicStatus | undefined` on a boolean fact leaf. -/
inductive EpistemicInput where
  | omitted
  | boolVal (b : Bool)
  | epistemic (s : EpistemicStatus String)
  deriving Repr, DecidableEq

def EpistemicInput.isPresent : EpistemicInput -> Bool
  | .omitted => false
  | _        => true

def EpistemicInput.evalEpistemic (inp : EpistemicInput) (req : Option ProofStandard) : Truth3 :=
  match inp with
  | .omitted     => .tUnknown
  | .boolVal b   => if b then .tTrue else .tFalse
  | .epistemic s => s.resolvesTo3Opt req

def EpistemicInput.evalAdjudicative
    (inp : EpistemicInput)
    (req : Option ProofStandard)
    (staticBearer : Option String)
    (proponentActor : String)
    (branch : BranchKind)
    (negatedInBranch : Bool)
    (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .omitted     => .tUnknown
  | .boolVal b   => if b then .tTrue else .tFalse
  | .epistemic s => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole

def EpistemicInput.evalCmpBoolEpistemic
    (inp : EpistemicInput) (req : Option ProofStandard) (op : CmpOp) (rhs : Bool) : Truth3 :=
  match inp.evalEpistemic req with
  | .tTrue    => evalBoolCmp op true rhs
  | .tFalse   => evalBoolCmp op false rhs
  | .tUnknown => .tUnknown

def EpistemicInput.evalCmpBoolAdjudicative
    (inp : EpistemicInput) (req : Option ProofStandard) (op : CmpOp) (rhs : Bool)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .omitted   => .tUnknown
  | .boolVal b => evalBoolCmp op b rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tTrue    => evalBoolCmp op true rhs
    | .tFalse   => evalBoolCmp op false rhs
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole

/-- Encodes an undecided or observed proof input. Legal questions take a separate assessment. -/
inductive SlotInput where
  | undecided
  | epistemic (s : EpistemicStatus String)
  deriving Repr, DecidableEq

def SlotInput.evalEpistemic (inp : SlotInput) (req : Option ProofStandard) : Truth3 :=
  match inp with
  | .undecided   => .tUnknown
  | .epistemic s => s.resolvesTo3Opt req

def SlotInput.evalAdjudicative
    (inp : SlotInput)
    (req : Option ProofStandard)
    (staticBearer : Option String)
    (proponentActor : String)
    (branch : BranchKind)
    (negatedInBranch : Bool)
    (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .undecided   => .tUnknown
  | .epistemic s => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole

/-- Encodes `string | EpistemicStatus | undefined` on a string `cmp` / `tableLookup` key. -/
inductive StringFactInput where
  | omitted
  | strVal (v : String)
  | epistemic (s : EpistemicStatus String)
  deriving Repr, DecidableEq

def StringFactInput.toLookupKey : StringFactInput -> LookupKeyVal
  | .omitted     => .missing
  | .strVal v    => .strVal v
  | .epistemic s =>
    match s.resolvesTo3Opt none with
    | .tUnknown => .missing
    | _         => .nonString

def StringFactInput.isPresent : StringFactInput -> Bool
  | .omitted => false
  | _        => true

def StringFactInput.evalCmpStrEpistemic
    (inp : StringFactInput) (req : Option ProofStandard) (op : CmpOp) (rhs : String) : Truth3 :=
  match inp with
  | .omitted  => .tUnknown
  | .strVal v => evalStrCmp op v rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => .tUnknown
    | _         => evalMismatchCmp op

def StringFactInput.evalCmpStrAdjudicative
    (inp : StringFactInput) (req : Option ProofStandard) (op : CmpOp) (rhs : String)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .omitted  => .tUnknown
  | .strVal v => evalStrCmp op v rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole
    | _         => evalMismatchCmp op

def NullableInt.evalNullCmpEpistemic
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal =>
    match op with
    | .eq => .tTrue
    | .ne => .tFalse
    | _   => .tUnknown
  | .num _   => evalMismatchCmp op
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => .tUnknown
    | _         => evalMismatchCmp op

def NullableInt.evalNullCmpAdjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal =>
    match op with
    | .eq => .tTrue
    | .ne => .tFalse
    | _   => .tUnknown
  | .num _   => evalMismatchCmp op
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole
    | _         => evalMismatchCmp op

def NullableInt.evalIntCmpEpistemic
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) (rhs : Int) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal => evalMismatchCmp op
  | .num x   => evalIntCmp op x rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => .tUnknown
    | _         => evalMismatchCmp op

def NullableInt.evalIntCmpAdjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) (rhs : Int)
    (staticBearer : Option String) (proponentActor : String)
    (branch : BranchKind) (negatedInBranch : Bool) (explicitRole : Option BurdenRole) : Truth3 :=
  match inp with
  | .missing => .tUnknown
  | .nullVal => evalMismatchCmp op
  | .num x   => evalIntCmp op x rhs
  | .epistemic s =>
    match s.resolvesTo3Opt req with
    | .tUnknown => s.evalAdjudicative req staticBearer proponentActor branch negatedInBranch explicitRole
    | _         => evalMismatchCmp op

/-! ## v0.6 Core Conformance Meta-Theorems (Kernel-Verified) -/

theorem truth3_infoLe_refl (a : Truth3) : a.infoLe a = true := by
  cases a <;> rfl

theorem epistemicInput_omitted_preserves_unknown
    (req : Option ProofStandard) (sb : Option String) (prop : String)
    (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    EpistemicInput.omitted.evalEpistemic req = .tUnknown ∧
    EpistemicInput.omitted.evalAdjudicative req sb prop br neg role = .tUnknown :=
  ⟨rfl, rfl⟩

theorem slotInput_undecided_preserves_unknown
    (req : Option ProofStandard) (sb : Option String) (prop : String)
    (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    SlotInput.undecided.evalEpistemic req = .tUnknown ∧
    SlotInput.undecided.evalAdjudicative req sb prop br neg role = .tUnknown :=
  ⟨rfl, rfl⟩

theorem epistemicStatus_epistemic_refines_adjudicative
    (s : EpistemicStatus String) (req : Option ProofStandard)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (s.resolvesTo3Opt req).infoLe (s.evalAdjudicative req sb prop br neg role) = true := by
  unfold EpistemicStatus.evalAdjudicative
  dsimp only
  split
  · exact truth3_infoLe_refl _
  · cases s.resolvesTo3Opt req <;> rfl

theorem epistemicInput_epistemic_refines_adjudicative
    (inp : EpistemicInput) (req : Option ProofStandard)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalEpistemic req).infoLe (inp.evalAdjudicative req sb prop br neg role) = true := by
  cases inp with
  | omitted => rfl
  | boolVal b => cases b <;> rfl
  | epistemic s => exact epistemicStatus_epistemic_refines_adjudicative s req sb prop br neg role

theorem epistemicInput_cmpBool_refines_adjudicative
    (inp : EpistemicInput) (req : Option ProofStandard) (op : CmpOp) (rhs : Bool)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalCmpBoolEpistemic req op rhs).infoLe
      (inp.evalCmpBoolAdjudicative req op rhs sb prop br neg role) = true := by
  cases inp with
  | omitted => rfl
  | boolVal b =>
    dsimp [EpistemicInput.evalCmpBoolEpistemic, EpistemicInput.evalCmpBoolAdjudicative, EpistemicInput.evalEpistemic]
    cases b <;> exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [EpistemicInput.evalCmpBoolEpistemic, EpistemicInput.evalCmpBoolAdjudicative, EpistemicInput.evalEpistemic]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem slotInput_epistemic_refines_adjudicative
    (inp : SlotInput) (req : Option ProofStandard)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalEpistemic req).infoLe (inp.evalAdjudicative req sb prop br neg role) = true := by
  cases inp with
  | undecided => rfl
  | epistemic s => exact epistemicStatus_epistemic_refines_adjudicative s req sb prop br neg role

theorem stringFactInput_cmpStr_refines_adjudicative
    (inp : StringFactInput) (req : Option ProofStandard) (op : CmpOp) (rhs : String)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalCmpStrEpistemic req op rhs).infoLe
      (inp.evalCmpStrAdjudicative req op rhs sb prop br neg role) = true := by
  cases inp with
  | omitted => rfl
  | strVal v => exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [StringFactInput.evalCmpStrEpistemic, StringFactInput.evalCmpStrAdjudicative]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem nullableInt_nullCmp_refines_adjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalNullCmpEpistemic req op).infoLe
      (inp.evalNullCmpAdjudicative req op sb prop br neg role) = true := by
  cases inp with
  | missing => rfl
  | nullVal => exact truth3_infoLe_refl _
  | num _ => exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [NullableInt.evalNullCmpEpistemic, NullableInt.evalNullCmpAdjudicative]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem nullableInt_intCmp_refines_adjudicative
    (inp : NullableInt) (req : Option ProofStandard) (op : CmpOp) (rhs : Int)
    (sb : Option String) (prop : String) (br : BranchKind) (neg : Bool) (role : Option BurdenRole) :
    (inp.evalIntCmpEpistemic req op rhs).infoLe
      (inp.evalIntCmpAdjudicative req op rhs sb prop br neg role) = true := by
  cases inp with
  | missing => rfl
  | nullVal => exact truth3_infoLe_refl _
  | num _ => exact truth3_infoLe_refl _
  | epistemic s =>
    dsimp [NullableInt.evalIntCmpEpistemic, NullableInt.evalIntCmpAdjudicative]
    cases s.resolvesTo3Opt req <;> first | rfl | exact truth3_infoLe_refl _

theorem k3_not_info_monotone {a a' : Truth3} (h : a.infoLe a' = true) :
    (k3Not a).infoLe (k3Not a') = true := by
  cases a <;> cases a' <;> simp_all [Truth3.infoLe, k3Not]

theorem k3_and2_info_monotone {a a' b b' : Truth3}
    (ha : a.infoLe a' = true) (hb : b.infoLe b' = true) :
    (k3And2 a b).infoLe (k3And2 a' b') = true := by
  cases a <;> cases a' <;> cases b <;> cases b' <;> simp_all [Truth3.infoLe, k3And2]

theorem k3_or2_info_monotone {a a' b b' : Truth3}
    (ha : a.infoLe a' = true) (hb : b.infoLe b' = true) :
    (k3Or2 a b).infoLe (k3Or2 a' b') = true := by
  cases a <;> cases a' <;> cases b <;> cases b' <;> simp_all [Truth3.infoLe, k3Or2]

theorem k3_and_info_monotone :
    ∀ {xs ys : List Truth3},
      xs.length = ys.length ->
      (∀ i (hx : i < xs.length) (hy : i < ys.length), (xs[i]'hx).infoLe (ys[i]'hy) = true) ->
      (k3And xs).infoLe (k3And ys) = true
  | [], [], _, _ => rfl
  | x :: xs, y :: ys, hLen, hElem => by
    dsimp [k3And]
    apply k3_and2_info_monotone
    · exact hElem 0 (Nat.zero_lt_succ _) (Nat.zero_lt_succ _)
    · apply k3_and_info_monotone (Nat.succ.inj hLen)
      intro i hx hy
      exact hElem (i + 1) (Nat.succ_lt_succ hx) (Nat.succ_lt_succ hy)

theorem k3_or_info_monotone :
    ∀ {xs ys : List Truth3},
      xs.length = ys.length ->
      (∀ i (hx : i < xs.length) (hy : i < ys.length), (xs[i]'hx).infoLe (ys[i]'hy) = true) ->
      (k3Or xs).infoLe (k3Or ys) = true
  | [], [], _, _ => rfl
  | x :: xs, y :: ys, hLen, hElem => by
    dsimp [k3Or]
    apply k3_or2_info_monotone
    · exact hElem 0 (Nat.zero_lt_succ _) (Nat.zero_lt_succ _)
    · apply k3_or_info_monotone (Nat.succ.inj hLen)
      intro i hx hy
      exact hElem (i + 1) (Nat.succ_lt_succ hx) (Nat.succ_lt_succ hy)

theorem evalGuardedFallback_info_monotone (g : Bool) {p p' f f' : Truth3}
    (hp : p.infoLe p' = true) (hf : f.infoLe f' = true) :
    (evalGuardedFallback g p f).infoLe (evalGuardedFallback g p' f') = true := by
  cases g <;> assumption

theorem adjudicative_unproven_constitutive_fails
    (bearer prop : String) (sb : Option String) (std : ProofStandard) (req : Option ProofStandard) :
    (EpistemicStatus.unproven bearer std).evalAdjudicative
      req sb prop .preconditions false (some .proponent) = .tFalse := by
  dsimp [EpistemicStatus.evalAdjudicative, EpistemicStatus.resolvesTo3Opt, resolveUnprovenUnderBurden]
  cases normalizeBearer sb <;> rfl

theorem adjudicative_unproven_impeditive_in_exceptions_fails_exception
    (bearer prop : String) (sb : Option String) (std : ProofStandard) (req : Option ProofStandard) :
    (EpistemicStatus.unproven bearer std).evalAdjudicative
      req sb prop .exceptions false (some .opponent) = .tFalse := by
  dsimp [EpistemicStatus.evalAdjudicative, EpistemicStatus.resolvesTo3Opt, resolveUnprovenUnderBurden]
  cases normalizeBearer sb <;> rfl

theorem nullableInt_evalIntCmpEpistemic_lt_eq_true_elim
    {inp : NullableInt} {req : Option ProofStandard} {y : Int}
    (h : inp.evalIntCmpEpistemic req .lt y = .tTrue) :
    ∃ x, inp = .num x ∧ x < y := by
  cases inp with
  | missing => cases h
  | nullVal => cases h
  | num x =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalIntCmp] at h
    split at h
    · exact ⟨x, rfl, by assumption⟩
    · cases h
  | epistemic s =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalMismatchCmp] at h
    cases hS : s.resolvesTo3Opt req <;> rw [hS] at h <;> cases h

theorem nullableInt_evalIntCmpEpistemic_ge_eq_false_elim_ex
    {inp : NullableInt} {req : Option ProofStandard} {y : Int}
    (h : inp.evalIntCmpEpistemic req .ge y = .tFalse) :
    ∃ x, inp = .num x ∧ x < y := by
  cases inp with
  | missing => cases h
  | nullVal => cases h
  | num x =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalIntCmp] at h
    split at h
    · cases h
    · exact ⟨x, rfl, by omega⟩
  | epistemic s =>
    dsimp [NullableInt.evalIntCmpEpistemic, evalMismatchCmp] at h
    cases hS : s.resolvesTo3Opt req <;> rw [hS] at h <;> cases h

end LexKernel
