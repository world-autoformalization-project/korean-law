import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.HousingLease

def statutoryIncrease : Money := .divFloor (.input "currentRentWon") 20

def effectiveIncrease : Money :=
  .ifAbsent "localOrdinanceCapBps" statutoryIncrease
    (.least statutoryIncrease (.applyRate (.input "currentRentWon") (.input "localOrdinanceCapBps")))

def maximumRent : Money := .add (.input "currentRentWon") effectiveIncrease

def rentLimit : ConditionExpr :=
  .guarded ["currentRentWon", "requestedRentWon"]
    (.cmp (u := .won) .ge (.input "requestedRentWon") (.input "currentRentWon") 그리고
     .cmp .le (.input "requestedRentWon") maximumRent)
    (.cmp (u := .scalar) .ge (.input "requestedIncreaseRatioPct") (.const 0) 그리고
     .cmp .le (.percentToBps (.input "requestedIncreaseRatioPct"))
       (.ifAbsent "localOrdinanceCapBps" (.const 500) (.least (.const 500) (.input "localOrdinanceCapBps"))))

def statutoryDamages : Money :=
  .greatest (.scale (.input "monthlyConvertedRentWon") 3)
    (.greatest (.scale (.greatest (.const 0) (.input "thirdPartyMonthlyRentDiffWon")) 24)
      (.greatest (.const 0) (.input "actualDamagesWon")))

end LexKernel.Laws.Statutes.HousingLease
