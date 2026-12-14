---- MODULE CivilCodeNorms ----
EXTENDS FiniteSets, Integers
Rules == {"RULE-CIVIL-1001", "RULE-CIVIL-1001-LOSS-PRIOR", "RULE-CIVIL-1003-2", "RULE-CIVIL-1009-1", "RULE-CIVIL-1009-2", "RULE-CIVIL-1010-1", "RULE-CIVIL-1010-1-LOSS-PRIOR", "RULE-CIVIL-1010-1-SOLE", "RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR", "RULE-CIVIL-1010-2", "RULE-CIVIL-1010-2-LOSS-PRIOR", "RULE-CIVIL-109-1", "RULE-CIVIL-109-2", "RULE-CIVIL-110-1", "RULE-CIVIL-110-2", "RULE-CIVIL-110-3", "RULE-CIVIL-111-1", "RULE-CIVIL-114-1", "RULE-CIVIL-140", "RULE-CIVIL-141", "RULE-CIVIL-141-RESTITUTION", "RULE-CIVIL-142", "RULE-CIVIL-142-INDUCEMENT", "RULE-CIVIL-142-MINOR", "RULE-CIVIL-142-MISTAKE", "RULE-CIVIL-17-1", "RULE-CIVIL-17-2", "RULE-CIVIL-4-1960", "RULE-CIVIL-4-2013", "RULE-CIVIL-5-1", "RULE-CIVIL-5-2", "RULE-CIVIL-6", "RULE-CIVIL-618", "RULE-CIVIL-768", "RULE-CIVIL-770-1", "RULE-CIVIL-770-2", "RULE-CIVIL-826_2", "RULE-CIVIL-ADD-10429-1", "RULE-CIVIL-ADD-10429-2-1", "RULE-CIVIL-ADD-10429-2-2", "RULE-CIVIL-ADD-10429-2-2-5Y", "RULE-CIVIL-ADD-10429-2-2-EVENT", "RULE-CIVIL-ADD-21454-2"}
InteractingRules == {"RULE-CIVIL-17-1", "RULE-CIVIL-17-2", "RULE-CIVIL-5-2"}
OverrideEdges == {<<"RULE-CIVIL-17-1", "RULE-CIVIL-5-2">>, <<"RULE-CIVIL-17-2", "RULE-CIVIL-5-2">>}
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
