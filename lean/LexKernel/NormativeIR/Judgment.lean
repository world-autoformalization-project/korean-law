import LexKernel.Core

/-! Shared legal judgments and the two perspectives of a jural relation. -/
namespace LexKernel

abbrev Position := HohfeldPosition String

/-- Reduce both descriptions of one legal relation to the same typed identity. -/
def canonicalPosition : Position → Position
  | p@(.duty ..) | p@(.noRight ..) | p@(.liability ..) | p@(.disability ..) => p.correlative
  | p => p

theorem canonicalPosition_mapTerms (f : String → String) (t : ActionTerm → ActionTerm)
    (polarity : ∀ a, t a.flip = (t a).flip) (p : Position) :
    canonicalPosition (p.mapTerms f t) = (canonicalPosition p).mapTerms f t := by
  cases p <;> simp [canonicalPosition, HohfeldPosition.correlative, HohfeldPosition.mapTerms, polarity]

theorem correlative_identity (p : Position) :
    canonicalPosition p.correlative = canonicalPosition p := by
  cases p <;> simp [canonicalPosition, HohfeldPosition.correlative]

private theorem canonical_side (p : Position) :
    canonicalPosition p = p ∨ canonicalPosition p = p.correlative := by
  cases p <;> first | exact Or.inl rfl | exact Or.inr rfl

/-- Normalization merges exactly the two perspectives of a relation. -/
theorem canonicalPosition_eq_iff (p q : Position) :
    canonicalPosition p = canonicalPosition q ↔ p = q ∨ p = q.correlative := by
  constructor
  · intro h
    rcases canonical_side p with hp | hp <;> rcases canonical_side q with hq | hq <;>
      rw [hp,hq] at h
    · exact .inl h
    · exact .inr h
    · exact .inr (by rw [← h, hohfeld_correlative_involution])
    · exact .inl (by simpa only [hohfeld_correlative_involution] using congrArg HohfeldPosition.correlative h)
  · rintro (rfl | rfl)
    · rfl
    · exact correlative_identity q

theorem jural_square (p : Position) :
    p.opposite.correlative = p.correlative.opposite := by
  cases p <;> simp [HohfeldPosition.correlative, HohfeldPosition.opposite]

inductive Judgment where
  | institution (predicate : String) (args : List String)
  | position (p : Position)
  | validity (act : String) (status : LegalValidity)
  /-- Explicit denial is itself a conclusion. Failure to prove the positive
      proposition never manufactures its negative. -/
  | finding (act : String) (question : ActQuestion) (affirmed : Bool)
  deriving Repr, DecidableEq

/-- Independent grants of the same power share one key. Put a deadline
    in the grant's temporal premise so that it is tested at exercise. -/
def Judgment.revocationPower (act holder counterparty : String) : Judgment :=
  .position (.power holder counterparty {id := "revoke", qualifiers := [("act",act)]})

def ActQuestion.parts : ActQuestion → String × String
  | .opposability who => ("opposability",who)
  | .enforceability item => ("enforceability",item)
  | .operativeness effect => ("operativeness",effect)
  | .invalidatingGround ground => ("invalidatingGround",ground)
  | .lawfulness standard => ("lawfulness",standard)
  | .reviewability remedy => ("reviewability",remedy)

def Judgment.canonical : Judgment → Judgment
  | .position p => .position (canonicalPosition p)
  | k => k

/-- The two endpoints describe one position. Other judgment kinds have
    a single public description. -/
def Judgment.views : Judgment → List Judgment
  | .position p => [.position p, .position p.correlative]
  | k => [k]

theorem Judgment.mem_views_iff (query declared : Judgment) :
    query ∈ declared.views ↔ query.canonical = declared.canonical := by
  cases query <;> cases declared <;> simp [views, canonical, canonicalPosition_eq_iff]

theorem correlative_satisfaction (w : Judgment → Truth3) (p : Position) :
    w (Judgment.position p.correlative).canonical = w (Judgment.position p).canonical := by
  simp [Judgment.canonical, correlative_identity]

def positionParts : Position → String × String × String × ActionTerm
  | .claim a b t => ("claim",a,b,t)
  | .duty a b t => ("duty",a,b,t)
  | .privilege a b t => ("privilege",a,b,t)
  | .noRight a b t => ("noRight",a,b,t)
  | .power a b t => ("power",a,b,t)
  | .liability a b t => ("liability",a,b,t)
  | .immunity a b t => ("immunity",a,b,t)
  | .disability a b t => ("disability",a,b,t)

theorem Judgment.canonical_idem (k : Judgment) : k.canonical.canonical = k.canonical := by
  cases k with
  | position p => cases p <;> rfl
  | _ => rfl

end LexKernel
