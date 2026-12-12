---- MODULE CivilCodeNorms ----
EXTENDS FiniteSets, Integers
Rules == {"RULE-CIVIL-17-1", "RULE-CIVIL-17-2", "RULE-CIVIL-5-2"}
OverrideEdges == {<<"RULE-CIVIL-17-1", "RULE-CIVIL-5-2">>, <<"RULE-CIVIL-17-2", "RULE-CIVIL-5-2">>}
ConflictPairs == {}
VARIABLES activeRules

TypeOK == activeRules \subseteq Rules

Init == activeRules = {}

ActivateRule(r) ==
    /\ r \in Rules
    /\ r \notin activeRules
    /\ activeRules' = activeRules \cup {r}

Next ==
    \/ \E r \in Rules : ActivateRule(r)
    \/ (activeRules = Rules /\ UNCHANGED activeRules)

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

\* Safety Invariant: No two conflicting rules are simultaneously FinalEffective
NoUnresolvedNormConflict ==
    \A pair \in ConflictPairs :
        ~(FinalEffective(pair[1]) /\ FinalEffective(pair[2]))

=============================================================================
