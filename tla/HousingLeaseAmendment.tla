------------------------ MODULE HousingLeaseAmendment -----------------------
(*
 * 「주택임대차보호법」 제3조 제1항 개정안 시뮬레이션 (TLA+)
 *
 * 개정안: 임차인이 주택의 인도와 전입신고를 마친 '접수 시점 즉시'
 *         제3자에 대한 대항력이 발생하도록 변경.
 *
 * 검증 목표: 전체 상태 공간에서 NoJeonseFraudRace 불변식이 0 violations로 성립함을 증명.
 *)

EXTENDS Integers

VARIABLES
    day,
    tenantRegisteredDay,
    mortgageDay,
    opposingActive,
    mortgageAfterTenant,
    mortgageSenior,
    done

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

\* 개정안 행위 1: 임차인 인도 + 전입신고 접수 시점 즉시 대항력 활성화
TenantMoveInAndRegisterImmediate ==
    /\ ~done
    /\ tenantRegisteredDay = -1
    /\ tenantRegisteredDay' = day
    /\ opposingActive' = TRUE
    /\ UNCHANGED <<day, mortgageDay, mortgageAfterTenant, mortgageSenior, done>>

\* 행위 2: 임대인 근저당권 설정 (전입 이후라면 이미 opposingActive = TRUE이므로 선순위 불가)
LandlordRegisterMortgage ==
    /\ ~done
    /\ mortgageDay = -1
    /\ mortgageDay' = day
    /\ mortgageAfterTenant' = (tenantRegisteredDay # -1)
    /\ mortgageSenior' = (~opposingActive)
    /\ UNCHANGED <<day, tenantRegisteredDay, opposingActive, done>>

AdvanceDay ==
    /\ ~done
    /\ day < 3
    /\ day' = day + 1
    /\ UNCHANGED <<tenantRegisteredDay, mortgageDay, opposingActive, mortgageAfterTenant, mortgageSenior, done>>

Finish ==
    /\ ~done
    /\ day = 3
    /\ done' = TRUE
    /\ UNCHANGED <<day, tenantRegisteredDay, mortgageDay, opposingActive, mortgageAfterTenant, mortgageSenior>>

Next ==
    \/ TenantMoveInAndRegisterImmediate
    \/ LandlordRegisterMortgage
    \/ AdvanceDay
    \/ Finish
    \/ (done /\ UNCHANGED vars)

Spec == Init /\ [][Next]_vars

\* 개정안 검증: 임차인 전입신고 완료 이후 설정된 근저당은 절대 선순위가 될 수 없다 (0 violations).
NoJeonseFraudRace ==
    ~(mortgageAfterTenant /\ mortgageSenior)

=============================================================================
