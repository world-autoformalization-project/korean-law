---- MODULE InstitutionalAuthority ----
\* Finite protocol experiment. Inputs stand for independently checked
\* conclusions. No vote arithmetic, deadlines or interpretations are computed.
CONSTANT Fault
VARIABLES quorum, passed, stage, acting, publication, elapsed, active
vars == <<quorum, passed, stage, acting, publication, elapsed, active>>

Stages == {"beforeVote", "voted", "served"}
Actors == {"incumbent", "substitute"}
Texts == {"reviewed", "other"}
NoPublication == [actor |-> "none", atStage |-> "beforeVote", authorized |-> FALSE]

TypeOK ==
    /\ quorum \in BOOLEAN
    /\ passed \in BOOLEAN
    /\ stage \in Stages
    /\ acting \in BOOLEAN
    /\ publication \in [actor : Actors \cup {"none"}, atStage : Stages, authorized : BOOLEAN]
    /\ elapsed \in BOOLEAN
    /\ active \in Texts \cup {"none"}

Init ==
    /\ quorum \in BOOLEAN
    /\ passed = FALSE
    /\ stage = "beforeVote"
    /\ acting = FALSE
    /\ publication = NoPublication
    /\ elapsed = FALSE
    /\ active = "none"

PassBill ==
    /\ ~passed
    /\ quorum \/ Fault = "PassageRequiresQuorum"
    /\ passed' = TRUE
    /\ UNCHANGED <<quorum, stage, acting, publication, elapsed, active>>

Impeach ==
    /\ stage = "beforeVote"
    /\ stage' = "voted"
    /\ UNCHANGED <<quorum, passed, acting, publication, elapsed, active>>

Serve ==
    /\ stage = "voted"
    /\ stage' = "served"
    /\ UNCHANGED <<quorum, passed, acting, publication, elapsed, active>>

\* A separate authorization for this person and this act. Service alone
\* never supplies it. The grant may arrive after a publication attempt.
AuthorizeSubstitute ==
    /\ ~acting
    /\ acting' = TRUE
    /\ UNCHANGED <<quorum, passed, stage, publication, elapsed, active>>

Publish(actor) ==
    /\ passed
    /\ publication = NoPublication
    /\ IF actor = "incumbent" THEN
         (stage # "served" \/ Fault = "SuspensionRespected") /\
         (stage # "voted" \/ Fault # "BeforeService")
       ELSE (acting \/ Fault = "SubstituteNeedsGrant") /\
            (stage # "served" \/ Fault # "SeparateSubstitute")
    /\ publication' = [actor |-> actor, atStage |-> stage, authorized |-> acting]
    /\ UNCHANGED <<quorum, passed, stage, acting, elapsed, active>>

CommencementReached ==
    /\ publication # NoPublication
    /\ ~elapsed
    /\ elapsed' = TRUE
    /\ UNCHANGED <<quorum, passed, stage, acting, publication, active>>

Activate(text) ==
    /\ active = "none"
    /\ publication # NoPublication
    /\ elapsed \/ Fault = "CommencementRequired"
    /\ text = "reviewed" \/ Fault = "OnlyReviewedText"
    /\ stage # "served" \/ publication.actor # "incumbent" \/ Fault # "PriorPublication"
    /\ active' = text
    /\ UNCHANGED <<quorum, passed, stage, acting, publication, elapsed>>

Next ==
    \/ PassBill \/ Impeach \/ Serve \/ AuthorizeSubstitute
    \/ \E actor \in Actors : Publish(actor)
    \/ CommencementReached
    \/ \E text \in Texts : Activate(text)
    \/ UNCHANGED vars

Spec == Init /\ [][Next]_vars

PassageRequiresQuorum == passed => quorum
SuspensionRespected == publication.actor = "incumbent" => publication.atStage # "served"
SubstituteNeedsGrant == publication.actor = "substitute" => publication.authorized
CommencementRequired == active # "none" => (passed /\ publication # NoPublication /\ elapsed)
OnlyReviewedText == active # "other"

\* Restricting the incumbent upon the vote alone would block this enabled step.
\* Enabledness is tested on the actual guarded action, not on an observed trace.
BeforeService ==
    (passed /\ stage = "voted" /\ publication = NoPublication) =>
      ENABLED Publish("incumbent")

SeparateSubstitute ==
    (passed /\ stage = "served" /\ acting /\ publication = NoPublication) =>
      ENABLED Publish("substitute")

PriorPublication ==
    (stage = "served" /\ publication.actor = "incumbent" /\ elapsed /\ active = "none") =>
      ENABLED Activate("reviewed")
====
