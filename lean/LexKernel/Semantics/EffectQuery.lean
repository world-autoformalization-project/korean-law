import LexKernel.Semantics.Calendar

/-! The legal date and the record cutoff have different roles. Query data do not select an effect or run a replay. -/
namespace LexKernel

/-- `asOf` dates the legal relation. `knownAt` dates the record used to assess
    it. A later act can affect an earlier relation only in the later record. -/
structure StateQuery where
  asOf : Date
  knownAt : Date
  person : String
  objectId : String
  jurisdiction : String

structure EffectScope where
  persons : List String
  objectId : String
  jurisdiction : String
  begins : Option Date
  ends : Option Date := none

def EffectScope.matches (s : EffectScope) (q : StateQuery) : Bool :=
  s.persons.contains q.person && s.objectId == q.objectId &&
    s.jurisdiction == q.jurisdiction && (s.ends.map (q.asOf.lt ·)).getD true

/-- A query selects the legal date, never the record cutoff. -/
structure EffectQuery where
  legalDate : Date
  person : String
  objectId : String
  jurisdiction : String

def EffectQuery.atRecord (q : EffectQuery) (t : EventTimeline) : StateQuery :=
  ⟨q.legalDate,t.asOf,q.person,q.objectId,q.jurisdiction⟩

end LexKernel
