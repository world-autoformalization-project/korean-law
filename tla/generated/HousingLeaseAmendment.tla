---- MODULE HousingLeaseAmendment ----
EXTENDS Integers
VARIABLES day, seq, deliverySeq, regSeq, opposingEffDay, opposingEffSeq, mortgageEffDay, mortgageEffSeq, mortgageFiledAfterCompletion, done
vars == <<day, seq, deliverySeq, regSeq, opposingEffDay, opposingEffSeq, mortgageEffDay, mortgageEffSeq, mortgageFiledAfterCompletion, done>>
TypeOK ==
    /\ day \in 1..2
    /\ seq \in 0..3
    /\ deliverySeq \in -1..3
    /\ regSeq \in -1..3
    /\ opposingEffDay \in -1..2
    /\ opposingEffSeq \in -1..3
    /\ mortgageEffDay \in -1..2
    /\ mortgageEffSeq \in -1..3
    /\ mortgageFiledAfterCompletion \in BOOLEAN
    /\ done \in BOOLEAN
Init ==
    /\ day = 1
    /\ seq = 0
    /\ deliverySeq = -1
    /\ regSeq = -1
    /\ opposingEffDay = -1
    /\ opposingEffSeq = -1
    /\ mortgageEffDay = -1
    /\ mortgageEffSeq = -1
    /\ mortgageFiledAfterCompletion = FALSE
    /\ done = FALSE

TenantTakeDelivery ==
    /\ ((~done) /\ (deliverySeq = -1) /\ (seq < 3))
    /\ UNCHANGED day
    /\ seq' = (seq + 1)
    /\ deliverySeq' = (seq + 1)
    /\ UNCHANGED regSeq
    /\ opposingEffDay' = (IF (regSeq # -1) THEN day ELSE opposingEffDay)
    /\ opposingEffSeq' = (IF (regSeq # -1) THEN (seq + 1) ELSE opposingEffSeq)
    /\ UNCHANGED mortgageEffDay
    /\ UNCHANGED mortgageEffSeq
    /\ UNCHANGED mortgageFiledAfterCompletion
    /\ UNCHANGED done

TenantFileRegistration ==
    /\ ((~done) /\ (regSeq = -1) /\ (seq < 3))
    /\ UNCHANGED day
    /\ seq' = (seq + 1)
    /\ UNCHANGED deliverySeq
    /\ regSeq' = (seq + 1)
    /\ opposingEffDay' = (IF (deliverySeq # -1) THEN day ELSE opposingEffDay)
    /\ opposingEffSeq' = (IF (deliverySeq # -1) THEN (seq + 1) ELSE opposingEffSeq)
    /\ UNCHANGED mortgageEffDay
    /\ UNCHANGED mortgageEffSeq
    /\ UNCHANGED mortgageFiledAfterCompletion
    /\ UNCHANGED done

LandlordRegisterMortgage ==
    /\ ((~done) /\ (mortgageEffSeq = -1) /\ (seq < 3))
    /\ UNCHANGED day
    /\ seq' = (seq + 1)
    /\ UNCHANGED deliverySeq
    /\ UNCHANGED regSeq
    /\ UNCHANGED opposingEffDay
    /\ UNCHANGED opposingEffSeq
    /\ mortgageEffDay' = day
    /\ mortgageEffSeq' = (seq + 1)
    /\ mortgageFiledAfterCompletion' = (opposingEffSeq # -1)
    /\ UNCHANGED done

AdvanceDay ==
    /\ ((~done) /\ (day < 2))
    /\ day' = (day + 1)
    /\ UNCHANGED seq
    /\ UNCHANGED deliverySeq
    /\ UNCHANGED regSeq
    /\ UNCHANGED opposingEffDay
    /\ UNCHANGED opposingEffSeq
    /\ UNCHANGED mortgageEffDay
    /\ UNCHANGED mortgageEffSeq
    /\ UNCHANGED mortgageFiledAfterCompletion
    /\ UNCHANGED done

Finish ==
    /\ ((~done) /\ (day = 2))
    /\ UNCHANGED day
    /\ UNCHANGED seq
    /\ UNCHANGED deliverySeq
    /\ UNCHANGED regSeq
    /\ UNCHANGED opposingEffDay
    /\ UNCHANGED opposingEffSeq
    /\ UNCHANGED mortgageEffDay
    /\ UNCHANGED mortgageEffSeq
    /\ UNCHANGED mortgageFiledAfterCompletion
    /\ done' = TRUE

Next ==
    \/ TenantTakeDelivery
    \/ TenantFileRegistration
    \/ LandlordRegisterMortgage
    \/ AdvanceDay
    \/ Finish
    \/ (done /\ UNCHANGED vars)
Spec == Init /\ [][Next]_vars
NoJeonseFraudRace == (~(mortgageFiledAfterCompletion /\ ((mortgageEffDay < opposingEffDay) \/ ((mortgageEffDay = opposingEffDay) /\ (mortgageEffSeq <= opposingEffSeq)))))
====
