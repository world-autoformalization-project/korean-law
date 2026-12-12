---- MODULE HousingLeaseProtocol ----
EXTENDS Integers
VARIABLES day, tenantRegisteredDay, mortgageDay, opposingActive, mortgageAfterTenant, mortgageSenior, done
vars == <<day, tenantRegisteredDay, mortgageDay, opposingActive, mortgageAfterTenant, mortgageSenior, done>>
TypeOK ==
    /\ day \in 1..3
    /\ tenantRegisteredDay \in -1..3
    /\ mortgageDay \in -1..3
    /\ opposingActive \in BOOLEAN
    /\ mortgageAfterTenant \in BOOLEAN
    /\ mortgageSenior \in BOOLEAN
    /\ done \in BOOLEAN
Init ==
    /\ day = 1
    /\ tenantRegisteredDay = -1
    /\ mortgageDay = -1
    /\ opposingActive = FALSE
    /\ mortgageAfterTenant = FALSE
    /\ mortgageSenior = FALSE
    /\ done = FALSE

TenantMoveInAndRegister ==
    /\ ((~done) /\ (tenantRegisteredDay = -1))
    /\ UNCHANGED day
    /\ tenantRegisteredDay' = day
    /\ UNCHANGED mortgageDay
    /\ UNCHANGED opposingActive
    /\ UNCHANGED mortgageAfterTenant
    /\ UNCHANGED mortgageSenior
    /\ UNCHANGED done

LandlordRegisterMortgage ==
    /\ ((~done) /\ (mortgageDay = -1))
    /\ UNCHANGED day
    /\ UNCHANGED tenantRegisteredDay
    /\ mortgageDay' = day
    /\ UNCHANGED opposingActive
    /\ mortgageAfterTenant' = (tenantRegisteredDay # -1)
    /\ mortgageSenior' = (~opposingActive)
    /\ UNCHANGED done

AdvanceDay ==
    /\ ((~done) /\ (day < 3))
    /\ day' = (day + 1)
    /\ UNCHANGED tenantRegisteredDay
    /\ UNCHANGED mortgageDay
    /\ opposingActive' = (opposingActive \/ ((tenantRegisteredDay # -1) /\ ((day + 1) >= (tenantRegisteredDay + 1))))
    /\ UNCHANGED mortgageAfterTenant
    /\ UNCHANGED mortgageSenior
    /\ UNCHANGED done

Finish ==
    /\ ((~done) /\ (day = 3))
    /\ UNCHANGED day
    /\ UNCHANGED tenantRegisteredDay
    /\ UNCHANGED mortgageDay
    /\ UNCHANGED opposingActive
    /\ UNCHANGED mortgageAfterTenant
    /\ UNCHANGED mortgageSenior
    /\ done' = TRUE

Next ==
    \/ TenantMoveInAndRegister
    \/ LandlordRegisterMortgage
    \/ AdvanceDay
    \/ Finish
    \/ (done /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoJeonseFraudRace == (~(mortgageAfterTenant /\ mortgageSenior))
====
