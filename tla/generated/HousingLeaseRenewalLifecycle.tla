---- MODULE HousingLeaseRenewalLifecycle ----
EXTENDS Integers
VARIABLES phase, renewalUsedCount, monthsSinceTerminationNotice
vars == <<phase, renewalUsedCount, monthsSinceTerminationNotice>>
TypeOK ==
    /\ phase \in {"initial_term", "notice_window_6_to_2m", "renewed_implied", "renewed_demanded", "termination_pending", "terminated"}
    /\ renewalUsedCount \in 0..1
    /\ monthsSinceTerminationNotice \in 0..3
Init ==
    /\ phase = "initial_term"
    /\ renewalUsedCount = 0
    /\ monthsSinceTerminationNotice = 0

EnterNoticeWindow ==
    /\ (phase = "initial_term")
    /\ phase' = "notice_window_6_to_2m"
    /\ UNCHANGED renewalUsedCount
    /\ UNCHANGED monthsSinceTerminationNotice

ImpliedRenewal ==
    /\ (phase = "notice_window_6_to_2m")
    /\ phase' = "renewed_implied"
    /\ UNCHANGED renewalUsedCount
    /\ UNCHANGED monthsSinceTerminationNotice

LandlordRefusesWithoutDemand ==
    /\ (phase = "notice_window_6_to_2m")
    /\ phase' = "terminated"
    /\ UNCHANGED renewalUsedCount
    /\ UNCHANGED monthsSinceTerminationNotice

TenantExercisesRenewalRight ==
    /\ ((phase = "notice_window_6_to_2m") /\ (renewalUsedCount < 1))
    /\ phase' = "renewed_demanded"
    /\ renewalUsedCount' = (renewalUsedCount + 1)
    /\ UNCHANGED monthsSinceTerminationNotice

TenantSendsTerminationNotice ==
    /\ ((phase = "renewed_implied") \/ (phase = "renewed_demanded"))
    /\ phase' = "termination_pending"
    /\ UNCHANGED renewalUsedCount
    /\ monthsSinceTerminationNotice' = 0

RenewedTermExpiresNormally ==
    /\ ((phase = "renewed_implied") \/ (phase = "renewed_demanded"))
    /\ phase' = "terminated"
    /\ UNCHANGED renewalUsedCount
    /\ UNCHANGED monthsSinceTerminationNotice

WaitOneMonth ==
    /\ ((phase = "termination_pending") /\ (monthsSinceTerminationNotice < 3))
    /\ UNCHANGED phase
    /\ UNCHANGED renewalUsedCount
    /\ monthsSinceTerminationNotice' = (monthsSinceTerminationNotice + 1)

TerminationTakesEffectAfter3Months ==
    /\ ((phase = "termination_pending") /\ (monthsSinceTerminationNotice = 3))
    /\ phase' = "terminated"
    /\ UNCHANGED renewalUsedCount
    /\ UNCHANGED monthsSinceTerminationNotice

Next ==
    \/ EnterNoticeWindow
    \/ ImpliedRenewal
    \/ LandlordRefusesWithoutDemand
    \/ TenantExercisesRenewalRight
    \/ TenantSendsTerminationNotice
    \/ RenewedTermExpiresNormally
    \/ WaitOneMonth
    \/ TerminationTakesEffectAfter3Months
    \/ ((phase = "terminated") /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
RenewalUsedAtMostOnce == (renewalUsedCount <= 1)
TerminationWaitBounded == (monthsSinceTerminationNotice <= 3)
====
