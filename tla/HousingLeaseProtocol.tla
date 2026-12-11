------------------------ MODULE HousingLeaseProtocol ------------------------
(*
 * 대한민국 「주택임대차보호법」 제3조 제1항 (현행법) 시간·동시성 모델 (TLA+)
 *
 * 제3조 제1항: 임차인이 주택의 인도와 주민등록(전입신고 간주)을 마친 때에는
 *             '그 다음 날(day + 1)'부터 제3자에 대하여 효력이 생긴다.
 * 민법 물권변동: 근저당권 설정등기는 설정 '당일(day)' 효력이 발생한다.
 *
 * 검증 목표: 임차인이 잔금·인도·전입신고를 마친 '이후'에 임대인이 설정한 근저당이
 *           (같은 날 오후 설정 등) 임차인보다 선순위가 되는 전세사기 Race Condition 검출.
 *)

EXTENDS Integers

VARIABLES
    day,                  \* 현재 일자 (1..3)
    tenantRegisteredDay,  \* 임차인 인도+전입신고 완료일 (-1 = 미완료)
    mortgageDay,          \* 임대인 근저당 설정일 (-1 = 미설정)
    opposingActive,       \* 대항력 현재 활성화 여부
    mortgageAfterTenant,  \* 임차인 전입신고 완료 '이후'에 근저당이 설정되었는지 여부
    mortgageSenior,       \* 근저당이 임차인 대항력보다 선순위인지 여부
    done                  \* 시뮬레이션 종료 여부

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

\* 행위 1: 임차인 인도 + 전입신고 완료 (현행법상 대항력은 day + 1 익일 0시에 활성화)
TenantMoveInAndRegister ==
    /\ ~done
    /\ tenantRegisteredDay = -1
    /\ tenantRegisteredDay' = day
    /\ UNCHANGED <<day, mortgageDay, opposingActive, mortgageAfterTenant, mortgageSenior, done>>

\* 행위 2: 임대인 근저당권 설정등기 완료 (당일 즉시 효력 발생)
LandlordRegisterMortgage ==
    /\ ~done
    /\ mortgageDay = -1
    /\ mortgageDay' = day
    /\ mortgageAfterTenant' = (tenantRegisteredDay # -1)
    /\ mortgageSenior' = (~opposingActive)
    /\ UNCHANGED <<day, tenantRegisteredDay, opposingActive, done>>

\* 행위 3: 익일 0시 도래 (시간 경과)
AdvanceDay ==
    /\ ~done
    /\ day < 3
    /\ day' = day + 1
    /\ opposingActive' = (tenantRegisteredDay # -1 /\ day' >= tenantRegisteredDay + 1)
    /\ UNCHANGED <<tenantRegisteredDay, mortgageDay, mortgageAfterTenant, mortgageSenior, done>>

Finish ==
    /\ ~done
    /\ day = 3
    /\ done' = TRUE
    /\ UNCHANGED <<day, tenantRegisteredDay, mortgageDay, opposingActive, mortgageAfterTenant, mortgageSenior>>

Next ==
    \/ TenantMoveInAndRegister
    \/ LandlordRegisterMortgage
    \/ AdvanceDay
    \/ Finish
    \/ (done /\ UNCHANGED vars)

Spec == Init /\ [][Next]_vars

(*
 * 핵심 Safety 불변식:
 * 임차인이 잔금·인도·전입신고를 완료한 '이후'에 설정된 근저당은
 * 임차인의 대항력보다 선순위가 되어서는 안 된다.
 *
 * -> 현행법(익일 0시)에서는 TLC가 2단계 반례(당일 전입 → 당일 근저당)를 즉시 검출한다!
 *)
NoJeonseFraudRace ==
    ~(mortgageAfterTenant /\ mortgageSenior)

=============================================================================
