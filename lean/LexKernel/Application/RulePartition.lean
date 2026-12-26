import LexKernel.Semantics.RulePartition
import LexKernel.Semantics.ProgramFrame
import LexKernel.Application.Assessment

/-! Audit a split of active statutory paths on one record. The proof covers
    adoption and support bits, not the separate effects of executing actions. -/
namespace LexKernel.RulePartition
open Semantics

/-- Capture the declaration before compilation can replace evidence by a
    constant. Keep the procedural side even when two negations cancel. -/
inductive Question where
  | fact (key label : String) (std : Option ProofStandard) (bearer : Option String)
      (role : Option PropositionRole) (fallback : FactFallback)
  | slot (s : OpenSlot)
  deriving DecidableEq

structure Site where
  question : Question
  exception : Bool
  negative : Bool
  guards : List (List String × Bool)
  deriving DecidableEq

/-- Keep the exact Boolean context of a proof site or legal question.
    Pure support subtrees have no proof sites and are compared semantically. -/
inductive Formula where
  | atom (q : Question)
  | both (a b : Formula)
  | either (a b : Formula)
  | neg (a : Formula)
  | choice (ks : List String) (stipulations : List Judgment) (a b : Formula)
  | other
  deriving DecidableEq

private def join (op : Formula → Formula → Formula) : Formula → Formula → Formula
  | .other,.other => .other
  | a,b => op a b

private def formula : ConditionExpr → Formula
  | .fact k l s b r f => .atom (.fact k l s b r f)
  | .slot s => .atom (.slot s)
  | .both a b => join .both (formula a) (formula b)
  | .either a b => join .either (formula a) (formula b)
  | .neg a => match formula a with
    | .other => .other
    | body => .neg body
  | .guarded ks a b => .choice ks a.stipulationKeys (formula a) (formula b)
  | .clause _ a => formula a
  | _ => .other

private def sites (exc neg : Bool) (guards : List (List String × Bool)) :
    Formula → List Site
  | .atom q => [⟨q,exc,neg,guards⟩]
  | .both a b | .either a b => sites exc neg guards a ++ sites exc neg guards b
  | .neg a => sites exc (!neg) guards a
  | .choice ks _ a b =>
    sites exc neg ((ks,true)::guards) a ++ sites exc neg ((ks,false)::guards) b
  | .other => []

def occurrences (r : StatutoryRule) :=
  sites false false [] (formula r.pre) ++ r.exc.toList.flatMap (fun e => sites true true [] (formula e))

private def same {α : Type} [DecidableEq α] (xs ys : List α) : Bool :=
  xs.all (fun x => decide (x ∈ ys)) && ys.all (fun x => decide (x ∈ xs))

def sameBurdens (r : StatutoryRule) (parts : List StatutoryRule) : Bool :=
  parts.all (·.proponent == r.proponent) &&
    same (occurrences r) (parts.flatMap occurrences)

theorem sameBurdens_iff (r : StatutoryRule) (parts : List StatutoryRule) :
    sameBurdens r parts = true ↔
      (∀ s ∈ parts, s.proponent = r.proponent) ∧
      ∀ x, x ∈ occurrences r ↔ ∃ s ∈ parts, x ∈ occurrences s := by
  simp only [sameBurdens,same,Bool.and_eq_true,List.all_eq_true,beq_iff_eq,
    decide_eq_true_eq,List.mem_flatMap]
  exact and_congr_right fun _ =>
    ⟨fun h x => ⟨h.1 x,h.2 x⟩,fun h => ⟨fun x => (h x).mp,fun x => (h x).mpr⟩⟩

private def alternatives : ConditionExpr → List Formula
  | .either a b => alternatives a ++ alternatives b
  | .clause _ a => alternatives a
  | t => [formula t]

def sameRoutes (r : StatutoryRule) (parts : List StatutoryRule) : Bool :=
  parts.all (fun s => s.exc.map formula == r.exc.map formula) &&
    same (alternatives r.pre) (parts.flatMap fun s => alternatives s.pre)

theorem exception_on_every_path (r : StatutoryRule) (parts : List StatutoryRule)
    (h : sameRoutes r parts = true) (s : StatutoryRule) (hs : s ∈ parts) :
    s.exc.map formula = r.exc.map formula :=
  eq_of_beq (List.all_eq_true.mp (Bool.and_eq_true _ _ |>.mp h).1 s hs)

abbrev Split := List (String × List String)
def members (cuts : Split) (id : String) := (cuts.lookup id).getD [id]

private def locate {α : Type} [DecidableEq α] (xs : List α) (x : α) : Except String Nat :=
  match xs.findIdx? (· == x) with
  | some i => .ok i
  | none => .error "unmatched partition coordinate"

/-- A split cannot amend its source, the scope of an authorization or the
    interpretive policy. These choices can be invisible on one record. -/
def sameAuthority (r s : StatutoryRule) : Bool :=
  r.source == s.source && r.rank == s.rank && r.category == s.category &&
  r.mandatory == s.mandatory && r.regime == s.regime &&
  r.interpretiveCommitments == s.interpretiveCommitments &&
  r.protectedParty == s.protectedParty && r.enumeration == s.enumeration &&
  same r.requiredClauses s.requiredClauses &&
  r.requiredClauses.all (fun (k,_) => r.requiredCondition k == s.requiredCondition k) &&
  r.attribution == s.attribution && r.coupledArticleJustification == s.coupledArticleJustification &&
  r.delegatedFrom == s.delegatedFrom && r.authorizes == s.authorizes &&
  r.derivedFrom == s.derivedFrom && r.mutatis == s.mutatis &&
  same r.references s.references && same r.normPremises s.normPremises &&
  same r.adaptedNorms s.adaptedNorms &&
  r.adaptedGrantEvent == s.adaptedGrantEvent && r.closedHistory == s.closedHistory

theorem sameAuthority.preserves {r s : StatutoryRule} (h : sameAuthority r s = true) :
    r.source = s.source ∧ r.regime = s.regime ∧
      r.interpretiveCommitments = s.interpretiveCommitments := by
  simp only [sameAuthority,Bool.and_eq_true,beq_iff_eq,and_assoc] at h
  obtain ⟨source,_,_,_,policy,commitments,_⟩ := h
  exact ⟨source,policy,commitments⟩

/-- Resolve the full canonical key, including parameters not displayed
    in the printed IR. A specific producer cannot borrow public support. -/
private def alignPaths (old new : Program) (cuts : Split) : Except String Projection := do
  let ids := old.rules.map (·.id)
  let splitIds := cuts.map Prod.fst
  unless splitIds.eraseDups == splitIds && splitIds.all (ids.contains ·) do
    throw "unknown or repeated split"
  let names := new.rules.map (·.id)
  let groups := ids.map (members cuts)
  let paths := groups.flatten
  unless paths.eraseDups == paths && same paths names && groups.all (!·.isEmpty) do
    throw "not a partition of the selected paths"
  for r in old.rules do
    let parts := new.rules.filter fun s => (members cuts r.id).contains s.id
    unless sameBurdens r parts && sameRoutes r parts do throw ("burden site changed: " ++ r.id)
    let attacks := r.overrides.flatMap fun e =>
      (members cuts e.target).map fun id => (id,e.kind,e.reason)
    for s in parts do
      unless same attacks (s.overrides.map fun e => (e.target,e.kind,e.reason)) do
        throw ("changed defeat or its grounds: " ++ r.id)
      unless s.anchor == r.anchor && s.exerciseAt == r.exerciseAt &&
          s.establishedAt == r.establishedAt && s.primary.canonical == r.primary.canonical &&
          same s.claims r.claims && same s.norms r.norms && same s.rebuts r.rebuts do
        throw ("changed judgment or scope: " ++ r.id)
  unless same old.keys new.keys do throw "changed public vocabulary"
  let split ← groups.mapM (List.mapM (locate names))
  let publicKeys ← old.keys.mapM fun k => do return [names.length + (← locate new.keys k)]
  let expected := old.origins.flatMap fun (id,k) => (members cuts id).map (·,k)
  unless same expected new.origins do throw "changed private support vocabulary"
  let privateKeys ← old.origins.mapM fun (id,k) =>
    (members cuts id).mapM fun part => do
      return names.length + new.keys.length + (← locate new.origins (part,k))
  return ⟨split ++ publicKeys ++ privateKeys⟩

/-- A case-specific simulation cannot itself rule out a change in
    interpretation. Check the authority of every selected path first. -/
def align (old new : Program) (cuts : Split) : Except String Projection :=
  if old.rules.all (fun r => new.rules.all fun s =>
      !(members cuts r.id).contains s.id || sameAuthority r s)
  then alignPaths old new cuts
  else .error "changed source or interpretation"

abbrev system := Program.frame

def sameDecision (v : Projection) (d e : Decision) : Prop :=
  v.matchesResult d.epistemic e.epistemic ∧ v.matchesResult d.adjudicative e.adjudicative ∧
    v.matchesResult d.closure e.closure

theorem decision_preserved (p q : Program) (c : Case) (v : Projection)
    (proofs : ∀ l, Simulation (system p c l) (system q c l)
      (v.relates (system p c l) (system q c l))) :
    sameDecision v (p.historyDecision c) (q.historyDecision c) := by
  have good (l : EvalLayer) :
      v.matchesResult (system p c l).eval (system q c l).eval :=
    ⟨(proofs l).transport.1.1,(proofs l).transport.2.1⟩
  refine ⟨good .epistemic,good .adjudicative,?_⟩
  rw [p.closure_eq,q.closure_eq]
  exact good c.procedure.closureLayer

/-- 'checked' concerns the supplied record. For a symbolic family the
    hypothesis is needed for every member, not only its first witness. -/
structure Certificate (p q : Program) (c : Case) (cuts : Split) where
  projection : Projection
  paths : align p q cuts = .ok projection
  steps : ∀ l, Simulation (system p c l) (system q c l)
    (projection.relates (system p c l) (system q c l))

theorem Certificate.preserved {p q : Program} {c : Case} {cuts : Split}
    (h : Certificate p q c cuts) :
    sameDecision h.projection (p.historyDecision c) (q.historyDecision c) :=
  decision_preserved p q c _ h.steps

theorem Certificate.authority {p q c cuts} (h : Certificate p q c cuts)
    {r s : StatutoryRule} (hr : r ∈ p.rules) (hs : s ∈ q.rules)
    (part : s.id ∈ members cuts r.id) :
    sameAuthority r s = true := by
  have paths := h.paths
  unfold align at paths
  split at paths
  · rename_i checked
    have yes := List.all_eq_true.mp (List.all_eq_true.mp checked r hr) s hs
    simpa [part] using yes
  · contradiction

/-- The same source record can appear in different statutes. Generated
    paths belong to the invoking statute, as in the public export. -/
def owners (laws : List StatutePackage) :=
  laws.flatMap fun m => m.declaredRuleIds.map (·,m.statuteId)

def sameOwners (before after : List StatutePackage) (p : Program) (cuts : Split) : Bool :=
  let old := owners before
  let revised := owners after
  p.rules.all fun r =>
    (old.lookup r.id).isSome &&
      (members cuts r.id).all fun id => revised.lookup id == old.lookup r.id

structure Report (before after : List StatutePackage) (c : Case) (cuts : Split) where
  old : Application.Assessment before c
  revised : Application.Assessment after c
  ownership : sameOwners before after old.program cuts = true
  certificate : Certificate old.program revised.program c cuts

theorem Report.owner {before after c cuts} (a : Report before after c cuts)
    {r : StatutoryRule} (hr : r ∈ a.old.program.rules) {id : String}
    (part : id ∈ members cuts r.id) :
    (owners after).lookup id = (owners before).lookup r.id := by
  have ownersMatch := a.ownership
  unfold sameOwners at ownersMatch
  have matched := List.all_eq_true.mp ownersMatch r hr
  exact eq_of_beq (List.all_eq_true.mp (Bool.and_eq_true_iff.mp matched).2 id part)

private theorem accepted {laws c} (a : Application.Assessment laws c) :
    a.decision = a.program.historyDecision c := by
  rw [Application.Assessment.decision,a.replay,a.visible,Program.effectLayers_decision]
  simp only [Program.historyDecision,Case.atRecord_idem]

/-- Preservation concerns the actual accepted decisions, including open
    records that reuse the adjudicative result for procedural closure. -/
theorem Report.preserved {before after c cuts} (r : Report before after c cuts) :
    sameDecision r.certificate.projection r.old.decision r.revised.decision := by
  rw [accepted,accepted]
  exact r.certificate.preserved

private def certify (p q : Program) (c : Case) (v : Projection) (l : EvalLayer)
    (maxBits : Nat) : Except String (PLift (Simulation (system p c l) (system q c l)
      (v.relates (system p c l) (system q c l)))) :=
  let a := system p c l
  let b := system q c l
  if b.size > maxBits then .error "partition check exceeds requested width"
  else if h : v.check a b = true then .ok ⟨v.simulation a b h⟩
  else .error ("not a one-step simulation at " ++ reprStr l)

/-- Exhaustive local proof search for small partitions, after checking
    the declarations, record, stipulations, transition inputs and all layers. -/
def audit (before after : List StatutePackage) (c : Case) (cuts : Split)
    (maxBits : Nat) : Except String (Report before after c cuts) := do
  let old ← Application.assess before c
  let revised ← Application.assess after c
  let p := old.program
  let q := revised.program
  if own : sameOwners before after p cuts then
    match h : align p q cuts with
    | .error msg => throw msg
    | .ok v =>
      let e ← certify p q c v .epistemic maxBits
      let a ← certify p q c v .adjudicative maxBits
      let z ← certify p q c v .pleadingClosure maxBits
      return ⟨old,revised,own,v,h,fun
        | .epistemic => e.down
        | .adjudicative => a.down
        | .pleadingClosure => z.down⟩
  else throw "changed owning statute"

end LexKernel.RulePartition
