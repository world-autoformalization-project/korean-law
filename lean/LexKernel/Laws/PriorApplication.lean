import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws

/-- A transitional provision extending parts of an amendment to an
    earlier cohort. Its own precondition supplies the additional tests.
    The source clock remains the ordinary evaluation date. -/
structure PriorApplication where
  event : String
  earliest : Date
  authority : StatutoryRule
  named : isBlankString event = false ∧ event ≠ "asOf" := by decide
  ordered : earliest.lt authority.source.startDate = true := by decide
  current : authority.anchor = "asOf" := by decide

namespace PriorApplication

def before (s : Source) (event : String) : ConditionExpr :=
  .neg (.temporal (.dayLE (.fixed s.startDate) (.event event)))

/-- Each path has one predecessor, starting at the provision itself. -/
structure Path (p : PriorApplication) where
  private mk ::
  rule : StatutoryRule

def select (p : PriorApplication) : Path p :=
  let since := ConditionExpr.temporal (.dayLE (.fixed p.earliest) (.event p.event))
  ⟨{p.authority with pre := since 그리고 before p.authority.source p.event 그리고 p.authority.pre}⟩

/-- The author explicitly specifies which substantive conditions survive.
    None means the predecessor suffices. A different event, rank or period
    requires a separate application provision. -/
def Path.extend {p : PriorApplication} (prev : Path p) (branch : StatutoryRule)
    (required : Option ConditionExpr) (references : List String := [])
    (_compatible : branch.anchor = p.event ∧ branch.rank = p.authority.rank ∧
      branch.source.startDate = p.authority.source.startDate ∧
      branch.source.endDate = p.authority.source.endDate := by decide) : Path p :=
  let support := ConditionExpr.supportedBy prev.rule.id prev.rule.primary
  ⟨{branch with
    anchor := p.authority.anchor
    pre := (required.map (.both support ·)).getD support
    references := prev.rule.id :: references}⟩

end PriorApplication
end LexKernel.Laws
