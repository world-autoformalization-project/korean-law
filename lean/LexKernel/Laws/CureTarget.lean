import LexKernel.NormativeIR.Rule

/-! One procedural act per case. A positive identification for a different
    route excludes this one. Missing optional identifications do not prove
    the selected route, and contested alternatives remain visible. -/
namespace LexKernel.Laws.CureTarget

private structure Marker where
  key : String
  label : String

private def Marker.fact (m : Marker) := ConditionExpr.fact m.key m.label

private def Marker.absentOrDenied (m : Marker) : ConditionExpr :=
  .guarded [m.key] (.neg m.fact) (.cmp (u := .scalar) .eq (.const 0) (.const 0))

private def only (chosen other third : Marker) : ConditionExpr :=
  chosen.fact 그리고 other.absentOrDenied 그리고 third.absentOrDenied

private def direct : Marker :=
  ⟨"civilPeremptoryMissed","이 당사자가 해당 민사소송행위의 불변기간을 놓침"⟩
private def original : Marker :=
  ⟨"adminCureForAnnulment","추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함"⟩
private def retrial : Marker :=
  ⟨"adminCureForRetrial","추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함"⟩

def civilMissed := only direct original retrial
def forOriginal := only original retrial direct
def forRetrial := only retrial direct original

end LexKernel.Laws.CureTarget
