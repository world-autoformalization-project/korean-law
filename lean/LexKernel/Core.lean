/-!
# LexKernel.Core — Plane 1 Pure Statutory Normative IR (Lean 4)

Plane 1 원칙 (Zero Interpretive Leakage):
이 모듈에는 판례의 구체적 판단 요소나 학설이 전혀 포함되지 않으며,
오직 공포된 성문법 원문 자체의 1차 규범 의미와
Plane 2(해석·판례 플러그인 레이어)를 위한 빈 타입 슬롯(`StatutorySlot`)만 정의합니다.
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
  Date.le s.effectiveFrom asOf &&
  match s.effectiveTo with
  | none => true
  | some endDate => Date.lt asOf endDate

/-- C3 (축 1): 법문 명시 법률행위 효력 격자 (Legal Validity Lattice) -/
inductive LegalValidity (Actor : Type) where
  | valid                                                  -- 확정 유효 (전 법체계 종합 판단 결과)
  | notInvalidated (byRuleId : String)                     -- 특정 규범에 의하여 무효가 아님 (타 법령상 무효 가능성 유보)
  | void                                                   -- 당연 무효 ("효력이 없다")
  | voidable      (holder : Actor) (deadline : Option Date)-- 취소 가능 ("취소할 수 있다")
  | pendingVoid   (cureCondition : String)                 -- 유동적 무효
  | relativeValid (opposableToThirdParty : Bool)           -- 상대적 효력 (당사자간 유효, 제3자 대항 분리)
  | unenforceable                                          -- 강제이행 불가
  deriving Repr, DecidableEq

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

/-- Non Liquet(진위불명) 해결: 법문상 입증책임 규칙에 따른 결정론적 귀결 -/
def EpistemicStatus.resolvesTo {Actor : Type} : EpistemicStatus Actor -> Bool
  | .proved _       => true
  | .disproved _    => false
  | .legalFiction _ => true
  | .presumed _ _   => true    -- 반증이 없는 한 참으로 취급
  | .unproven _ _   => false   -- 입증책임자 불이익(요건 미충족) 귀결

/-- v0.5: Kleene K3 순수 인식론적 진리값 매핑 (증명도 미달 및 unproven -> tUnknown 보존) -/
def EpistemicStatus.resolvesTo3 {Actor : Type} (s : EpistemicStatus Actor) (req : ProofStandard) : Truth3 :=
  match s with
  | .proved std     => if meetsProofStandard std req then .tTrue else .tUnknown
  | .disproved std  => if meetsProofStandard std req then .tFalse else .tUnknown
  | .legalFiction _ => .tTrue
  | .presumed _ _   => .tTrue
  | .unproven _ _   => .tUnknown

/-- C4 (축 3): 불확정개념의 '빈 슬롯' 유형 선언 (구체 판단 기준은 Plane 2에서 주입) -/
inductive SlotKind where
  | empiricalSlot     (unit : String)          -- 예: "상당한 기간"
  | normativeSlot     (burdenBearer : String)  -- 예: "실제 거주 목적", "현저한 위반"
  | discretionSlot    (agency : String)        -- 예: "~할 수 있다" (행정재량)
  | generalClauseSlot (clauseRef : String)     -- 예: 민법 제2조 신의칙 훅
  deriving Repr, DecidableEq

structure StatutorySlot where
  slotId : String
  label  : String
  kind   : SlotKind
  source : SourceSpan
  deriving Repr, DecidableEq

/-- C2: 호펠드(Hohfeld) 8대 기본 법적 지위 -/
inductive HohfeldPosition (Actor Action : Type) where
  | claim      (holder : Actor) (counterparty : Actor) (act : Action)
  | duty       (bearer : Actor) (beneficiary : Actor)  (act : Action)
  | privilege  (holder : Actor) (counterparty : Actor) (act : Action)
  | noRight    (bearer : Actor) (counterparty : Actor) (act : Action)
  | power      (holder : Actor) (subject : Actor)      (effect : String)
  | liability  (bearer : Actor) (actor : Actor)        (effect : String)
  | immunity   (holder : Actor) (counterparty : Actor) (effect : String)
  | disability (bearer : Actor) (counterparty : Actor) (effect : String)
  deriving Repr, DecidableEq

/-- 호펠드 상관관계 (Correlative): Claim ↔ Duty, Privilege ↔ NoRight, Power ↔ Liability, Immunity ↔ Disability -/
def HohfeldPosition.correlative {Actor Action : Type} :
    HohfeldPosition Actor Action -> HohfeldPosition Actor Action
  | .claim h c a      => .duty c h a
  | .duty b h a       => .claim h b a
  | .privilege h c a  => .noRight c h a
  | .noRight b c a    => .privilege c b a
  | .power h s e      => .liability s h e
  | .liability b a e  => .power a b e
  | .immunity h c e   => .disability c h e
  | .disability b c e => .immunity c b e

/-- 호펠드 대립관계 (Opposite): Claim ↔ NoRight, Duty ↔ Privilege, Power ↔ Disability, Liability ↔ Immunity -/
def HohfeldPosition.opposite {Actor Action : Type} :
    HohfeldPosition Actor Action -> HohfeldPosition Actor Action
  | .claim h c a      => .noRight h c a
  | .noRight h c a    => .claim h c a
  | .duty b c a       => .privilege b c a
  | .privilege b c a  => .duty b c a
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

/-- C5: 한국 법령 '준용(Mutatis Mutandis)' 구조 -/
structure MutatisMutandis where
  targetRuleId      : String
  termSubstitutions : List (String × String)
  excludedClauses   : List String
  deriving Repr, DecidableEq

/-- Plane 1 순수 성문법 규범 단위 -/
structure StatutoryRule (Actor Action : Type) where
  id              : String
  title           : String
  rank            : NormRank
  regime          : InterpretationRegime
  source          : SourceSpan
  delegatedFrom   : Option String
  mandatory       : Bool
  listNature      : Option ListNature
  mutatisMutandis : Option MutatisMutandis
  overrides       : List (String × OverrideReason)
  slots           : List StatutorySlot
  effect          : HohfeldPosition Actor Action
  validityEffect  : Option (LegalValidity Actor)
  deriving Repr

/-! ## Core Meta-Theorems (법철학·법학방법론 기반 코어 정리) -/

/-- 정리 1: 호펠드 상관관계는 대합(Involution)이다. -/
theorem hohfeld_correlative_involution {Actor Action : Type} (p : HohfeldPosition Actor Action) :
    p.correlative.correlative = p := by
  cases p <;> rfl

/-- 정리 2: 호펠드 대립관계는 대합(Involution)이다. -/
theorem hohfeld_opposite_involution {Actor Action : Type} (p : HohfeldPosition Actor Action) :
    p.opposite.opposite = p := by
  cases p <;> rfl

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

/-- 정리 7: 켈젠 위계 — 헌법 > 법률 > 대통령령 > 부령 > 조례 > 계약 특약. -/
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

/-- v0.4: Shared integer arithmetic helpers & soundness lemmas for generated ValueExpr codegen -/
def intMin (a b : Int) : Int := if a <= b then a else b
def intMax (a b : Int) : Int := if a >= b then a else b
def intFloorDiv (a b : Int) : Int := if b == 0 then 0 else Int.ediv a b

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

/-- 3-state nullable Int input encoding matching TS `undefined` vs `null` vs `number`. -/
inductive NullableInt where
  | missing        -- TypeScript `undefined` (unknown / omitted)
  | nullVal        -- TypeScript `null` (confirmed absent, e.g. no municipal ordinance)
  | num (v : Int)  -- TypeScript concrete `number` (incl. 0 bps rent freeze)
  deriving Repr, DecidableEq

def NullableInt.toOptionInt : NullableInt -> Option Int
  | .num v => some v
  | _      => none

def NullableInt.isPresent : NullableInt -> Bool
  | .missing => false
  | _        => true

def evalNullableIntNeNull : NullableInt -> Truth3
  | .missing => .tUnknown
  | .nullVal => .tFalse
  | .num _   => .tTrue

def evalNullableIntEqNull : NullableInt -> Truth3
  | .missing => .tUnknown
  | .nullVal => .tTrue
  | .num _   => .tFalse

def optAdd (a b : Option Int) : Option Int :=
  match a, b with
  | some x, some y => some (x + y)
  | _, _           => none

def optSub (a b : Option Int) : Option Int :=
  match a, b with
  | some x, some y => some (x - y)
  | _, _           => none

def optMul (a b : Option Int) : Option Int :=
  match a, b with
  | some x, some y => some (x * y)
  | _, _           => none

def optFloorDiv (a b : Option Int) : Option Int :=
  match a, b with
  | some x, some y => if y == 0 then none else some (Int.ediv x y)
  | _, _           => none

def optMin (a b : Option Int) : Option Int :=
  match a, b with
  | some x, some y => some (intMin x y)
  | _, _           => none

def optMax (a b : Option Int) : Option Int :=
  match a, b with
  | some x, some y => some (intMax x y)
  | _, _           => none

/-- K3 Supervaluation for `ValueExpr.if`: returns shared value if both branches agree under unknown condition. -/
def optIf (cond : Truth3) (t e : Option Int) : Option Int :=
  match cond with
  | .tTrue  => t
  | .tFalse => e
  | .tUnknown =>
    match t, e with
    | some x, some y => if x == y then some x else none
    | _, _           => none

def optLe (a b : Option Int) : Truth3 :=
  match a, b with
  | some x, some y => if x <= y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optLt (a b : Option Int) : Truth3 :=
  match a, b with
  | some x, some y => if x < y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optGe (a b : Option Int) : Truth3 :=
  match a, b with
  | some x, some y => if x >= y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optGt (a b : Option Int) : Truth3 :=
  match a, b with
  | some x, some y => if x > y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optEqInt (a b : Option Int) : Truth3 :=
  match a, b with
  | some x, some y => if x == y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optNeInt (a b : Option Int) : Truth3 :=
  match a, b with
  | some x, some y => if x != y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optEqStr (a b : Option String) : Truth3 :=
  match a, b with
  | some x, some y => if x == y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optNeStr (a b : Option String) : Truth3 :=
  match a, b with
  | some x, some y => if x != y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optEqBool (a b : Option Bool) : Truth3 :=
  match a, b with
  | some x, some y => if x == y then .tTrue else .tFalse
  | _, _           => .tUnknown

def optNeBool (a b : Option Bool) : Truth3 :=
  match a, b with
  | some x, some y => if x != y then .tTrue else .tFalse
  | _, _           => .tUnknown

theorem optLe_eq_true_iff {x y : Int} (h : optLe (some x) (some y) = .tTrue) : x <= y := by
  dsimp [optLe] at h
  split at h
  · assumption
  · cases h

theorem optLt_eq_true_iff {x y : Int} (h : optLt (some x) (some y) = .tTrue) : x < y := by
  dsimp [optLt] at h
  split at h
  · assumption
  · cases h

theorem optGe_eq_true_iff {x y : Int} (h : optGe (some x) (some y) = .tTrue) : x >= y := by
  dsimp [optGe] at h
  split at h
  · assumption
  · cases h

theorem optGe_eq_false_iff {x y : Int} (h : optGe (some x) (some y) = .tFalse) : x < y := by
  dsimp [optGe] at h
  split at h
  · cases h
  · omega

theorem optLt_eq_true_elim {a : Option Int} {y : Int} (h : optLt a (some y) = .tTrue) :
    ∃ x, a = some x ∧ x < y := by
  cases a with
  | none => cases h
  | some x => exact ⟨x, rfl, optLt_eq_true_iff h⟩

theorem optFloorDiv_some_nonzero (a b : Int) (hb : (b == 0) = false) :
    optFloorDiv (some a) (some b) = some (intFloorDiv a b) := by
  dsimp [optFloorDiv, intFloorDiv]
  rw [hb]
  rfl

theorem optMul_none_right (a : Option Int) : optMul a none = none := by
  cases a <;> rfl

theorem optFloorDiv_none_left (b : Option Int) : optFloorDiv none b = none := by
  cases b <;> rfl

theorem optMin_none_right (a : Option Int) : optMin a none = none := by
  cases a <;> rfl

theorem optAdd_none_right (a : Option Int) : optAdd a none = none := by
  cases a <;> rfl

theorem optIf_unknown_none_left (e : Option Int) : optIf .tUnknown none e = none := rfl

theorem optLe_none_right (a : Option Int) : optLe a none = .tUnknown := by
  cases a <;> rfl

theorem optBoolToTruth3_eq_true_iff {b : Option Bool} (h : optBoolToTruth3 b = .tTrue) :
    b = some true := by
  cases b with
  | none => cases h
  | some v => cases v <;> first | rfl | cases h

end LexKernel
