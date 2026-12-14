---- MODULE AdministrativeLitigationActNorms ----
EXTENDS FiniteSets, Integers
Rules == {"RULE-AL-18-1", "RULE-AL-18-2", "RULE-AL-18-2-FILED", "RULE-AL-18-3", "RULE-AL-18-3-FILED", "RULE-AL-18-4", "RULE-AL-20-1", "RULE-AL-20-1-APPEAL", "RULE-AL-20-1-ELAPSED", "RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE", "RULE-AL-20-1-FILED-LATE", "RULE-AL-20-1-PENDING", "RULE-AL-20-1-UNAWARE", "RULE-AL-20-2", "RULE-AL-20-2-ELAPSED", "RULE-AL-20-2-FILED", "RULE-AL-20-2-PENDING", "RULE-AL-20-3", "RULE-AL-23-2", "RULE-AL-23-6", "RULE-AL-23-6-APPLIED", "RULE-AL-24-1", "RULE-AL-29-1", "RULE-AL-29-1-2017", "RULE-AL-29-1-CANCEL", "RULE-AL-29-1-CANCEL-2017", "RULE-AL-29-1-DIRECT", "RULE-AL-29-1-DIRECT-2017", "RULE-AL-29-2-LIFT", "RULE-AL-29-2-LIFT-2017", "RULE-AL-29-2-LIFT-2017-APPLIED", "RULE-AL-29-2-LIFT-APPLIED", "RULE-AL-29-2-STAY", "RULE-AL-29-2-STAY-2017", "RULE-AL-29-2-STAY-2017-APPLIED", "RULE-AL-29-2-STAY-APPLIED", "RULE-AL-30-1", "RULE-AL-30-1-AT-ACT", "RULE-AL-30-1-CONFLICT", "RULE-AL-30-2", "RULE-AL-30-2-AUTHORITY", "RULE-AL-30-2-DUTY", "RULE-AL-30-2-PERFORM", "RULE-AL-30-3", "RULE-AL-30-3-APPLIED", "RULE-AL-31-1", "RULE-AL-31-1-POWER", "RULE-AL-31-2", "RULE-AL-31-2-FILED", "RULE-AL-31-2-FILED-LATE", "RULE-AL-31-3", "RULE-AL-41", "RULE-AL-5-CURE", "RULE-AL-5-PERIOD", "RULE-AL-5-RETRIAL", "RULE-AL-8-2-BASIS", "RULE-AL-8-2-CURE", "RULE-AL-8-2-CURE-APPLIED", "RULE-AL-8-2-EXCLUSION", "RULE-AL-8-2-EXCLUSION-APPLIED"}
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
