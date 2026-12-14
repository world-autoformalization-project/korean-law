---- MODULE HousingLeaseNorms ----
EXTENDS FiniteSets, Integers
Rules == {"RULE-HL-10", "RULE-HL-11", "RULE-HL-2", "RULE-HL-3-1", "RULE-HL-3-4", "RULE-HL-3_2-2", "RULE-HL-3_3-1-APPLY", "RULE-HL-3_3-1-ORDER", "RULE-HL-3_3-5-ACQUIRE", "RULE-HL-3_3-5-PRESERVE", "RULE-HL-3_3-6", "RULE-HL-4-1", "RULE-HL-4-2", "RULE-HL-6-1", "RULE-HL-6-1-PRIOR", "RULE-HL-6-1-PRIOR-EXPIRY", "RULE-HL-6-2", "RULE-HL-6_2-1", "RULE-HL-6_2-NOTICE", "RULE-HL-6_3-1", "RULE-HL-6_3-1-POWER", "RULE-HL-6_3-2", "RULE-HL-6_3-4", "RULE-HL-6_3-4-DERIVED", "RULE-HL-6_3-5", "RULE-HL-6_3-6", "RULE-HL-7-1", "RULE-HL-7-1-REDUCE", "RULE-HL-8-1", "RULE-HL-ADD-17363-2", "RULE-HL-ADD-17470-2-1", "RULE-HL-ADD-17470-2-2"}
InteractingRules == {"RULE-HL-3_3-6", "RULE-HL-6-1", "RULE-HL-6-1-PRIOR", "RULE-HL-6-1-PRIOR-EXPIRY", "RULE-HL-6-2", "RULE-HL-6_2-1", "RULE-HL-6_3-1", "RULE-HL-6_3-2", "RULE-HL-6_3-4-DERIVED", "RULE-HL-8-1"}
OverrideEdges == {<<"RULE-HL-3_3-6", "RULE-HL-8-1">>, <<"RULE-HL-6_2-1", "RULE-HL-6-2">>, <<"RULE-HL-6_3-1", "RULE-HL-6-1-PRIOR">>, <<"RULE-HL-6_3-1", "RULE-HL-6-1-PRIOR-EXPIRY">>, <<"RULE-HL-6_3-1", "RULE-HL-6-1">>, <<"RULE-HL-6_3-4-DERIVED", "RULE-HL-6_3-2">>}
ConflictPairs == {<<"RULE-HL-3_3-6", "RULE-HL-8-1">>, <<"RULE-HL-8-1", "RULE-HL-3_3-6">>}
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
