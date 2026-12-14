---- MODULE RepublicOfKoreaNorms ----
EXTENDS FiniteSets, Integers
Rules == {"RULE-KR-111-1-2", "RULE-KR-111-2", "RULE-KR-111-2-APPOINT", "RULE-KR-111-2-EXERCISE", "RULE-KR-111-3", "RULE-KR-111-3-DUTY", "RULE-KR-111-4", "RULE-KR-113-1", "RULE-KR-49-PASS", "RULE-KR-49-QUORUM", "RULE-KR-49-TIE", "RULE-KR-53-1", "RULE-KR-53-1-PUBLISH", "RULE-KR-53-2", "RULE-KR-53-2-POWER", "RULE-KR-53-3", "RULE-KR-53-4", "RULE-KR-53-4-DUTY", "RULE-KR-53-4-RECONSIDER", "RULE-KR-53-5", "RULE-KR-53-6", "RULE-KR-53-6-PUBLISH", "RULE-KR-53-6-SPEAKER", "RULE-KR-53-6-SPEAKER-PUBLISH", "RULE-KR-53-7", "RULE-KR-65-1", "RULE-KR-65-2", "RULE-KR-65-2-EXERCISE", "RULE-KR-65-3", "RULE-KR-65-4", "RULE-KR-71", "RULE-KR-75"}
InteractingRules == {}
OverrideEdges == {}
ConflictPairs == {}
VARIABLES activeRules

Isolated == Rules \ InteractingRules

TypeOK ==
    /\ InteractingRules \subseteq Rules
    /\ (OverrideEdges \cup ConflictPairs) \subseteq (InteractingRules \X InteractingRules)
    /\ activeRules \subseteq Rules
    /\ (activeRules \subseteq InteractingRules \/ Cardinality(activeRules) = 1)

Init == activeRules = {}

ActivateRule(r) ==
    /\ r \in Rules
    /\ (activeRules = {} \/ (activeRules \subseteq InteractingRules /\ r \in InteractingRules))
    /\ r \notin activeRules
    /\ activeRules' = activeRules \cup {r}

Next ==
    \/ \E r \in Rules : ActivateRule(r)
    \/ (/\ (activeRules = InteractingRules \/ activeRules \cap Isolated # {})
        /\ UNCHANGED activeRules)

Spec == Init /\ [][Next]_activeRules

\* Dung Grounded Extension Fixed-Point (supports chained override reinstatement & cycles)
RECURSIVE GroundedIter(_, _, _)
GroundedIter(k, inS, outS) ==
    IF k = 0 THEN inS
    ELSE LET newIn == inS \cup { r \in activeRules \ (inS \cup outS) :
                                   \A w \in activeRules : <<w, r>> \in OverrideEdges => w \in outS }
             newOut == outS \cup { r \in activeRules \ (newIn \cup outS) :
                                     \E w \in newIn : <<w, r>> \in OverrideEdges }
         IN IF newIn = inS /\ newOut = outS THEN newIn
            ELSE GroundedIter(k - 1, newIn, newOut)

FinalEffectiveSet ==
    GroundedIter(Cardinality(activeRules) + 1, {}, {})

FinalEffective(r) ==
    r \in FinalEffectiveSet

\* Each isolated declaration must survive its own singleton trial.
IsolatedEffective == (activeRules \cap Isolated) \subseteq FinalEffectiveSet

\* Safety Invariant: No two conflicting rules are simultaneously FinalEffective
NoUnresolvedNormConflict ==
    \A pair \in ConflictPairs :
        ~(FinalEffective(pair[1]) /\ FinalEffective(pair[2]))

=============================================================================
