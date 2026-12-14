---- MODULE CivilProcedureActNorms ----
EXTENDS FiniteSets, Integers
Rules == {"RULE-CIVPROC-173-1", "RULE-CIVPROC-173-1-START", "RULE-CIVPROC-173-2", "RULE-CIVPROC-216-1", "RULE-CIVPROC-216-2", "RULE-CIVPROC-216-2-FULL", "RULE-CIVPROC-216-BIND", "RULE-CIVPROC-218-1", "RULE-CIVPROC-218-2", "RULE-CIVPROC-218-3", "RULE-CIVPROC-218-4", "RULE-CIVPROC-218-4-1", "RULE-CIVPROC-218-4-1-APPLIED", "RULE-CIVPROC-218-4-2", "RULE-CIVPROC-218-4-2-APPLIED", "RULE-CIVPROC-218-4-3", "RULE-CIVPROC-218-4-3-APPLIED", "RULE-CIVPROC-498", "RULE-CIVPROC-498-BAR"}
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
