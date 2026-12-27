import LexKernel.Semantics.SupportTrace
import LexKernel.Ports.Export
import LexKernel.Application.Assessment
import LexKernel.Semantics.Justification

namespace LexKernel.Application
open Lean Semantics Semantics.Justification Ports

/-- Dependencies always belong to one selected program, record and decision.
    A grouped claim and its members' individual effects may read different
    guards. Never reconstruct either graph from a second request. -/
structure DependencyTrace (p : Program) where
  private mk ::
  execution : CheckedEffects p
  graph : List (List SignedNode)
  stipulated : Nat → List Judgment

def DependencyTrace.compiled {p} (trace : DependencyTrace p) := trace.execution.layers.closure.compiled
def DependencyTrace.prior {p} (trace : DependencyTrace p) := trace.execution.layers.closure.prior
def DependencyTrace.decision {p} (trace : DependencyTrace p) := trace.execution.layers.decision

@[nospecialize] def dependencyTrace {p : Program} [p.OriginTable] (execution : CheckedEffects p) :
    DependencyTrace p :=
  let run := execution.layers.closure
  let graph := run.compiled.graph
  ⟨execution,graph,stipulationDependencies p execution.input execution.layers.decision
    run.compiled graph run.prior⟩

private def DependencyTrace.slots {p : Program} (t : DependencyTrace p) (nodes : List Nat) : List String :=
  nodes.flatMap fun i => slotDependencies t.compiled t.graph i ++ (t.prior i).slots

def DependencyTrace.inputs {p : Program} (t : DependencyTrace p) (nodes : List Nat) : HistoricalInputs :=
  ⟨t.slots nodes,nodes.flatMap t.stipulated⟩

def dependencyFields (inputs : HistoricalInputs) : List (String × Json) :=
  [("slotDependencies",toJson inputs.slots.eraseDups),
   ("stipulationDependencies",toJson (inputs.stipulations.eraseDups.map judgment))]

def DependencyTrace.fields {p : Program} (t : DependencyTrace p) (nodes : List Nat) :=
  dependencyFields (t.inputs nodes)

/-- Use the selected rules and their dependency closures. When all rules
    participate, every direct read already belongs to the union. -/
def DependencyTrace.proofSlotIds {p : Program} (t : DependencyTrace p)
    (roots : Option (String → Bool)) : List String :=
  let slots := match roots with
    | some includeId =>
      t.slots ((p.rules.zip (List.range p.rules.length)).filterMap fun pair : StatutoryRule × Nat =>
        if includeId pair.1.id then some pair.2 else none)
    | none =>
      let direct := t.compiled.rules.flatMap fun r => r.pre.slots ++ (r.exc.map CoreCond.slots).getD []
      let past := (List.range p.rules.length).flatMap fun i => (t.prior i).slots
      direct ++ past
  let reads := slots.eraseDups
  (p.slotDeclarations.filterMap fun
    | .proof s => if reads.contains s.id then some s.id else none
    | .legal .. => none).eraseDups

/-- Keep the input-selected branch and both operands of each Boolean connective.
    These are dependency references, not a minimal proof of an OR. -/
private def occurrences (c : Case) (negative : Bool) : ConditionExpr → List (ConditionExpr × Bool)
  | .both a b | .either a b => occurrences c negative a ++ occurrences c negative b
  | .guarded keys a b =>
    if Program.guardSelected c keys a then occurrences c negative a else occurrences c negative b
  | .neg a => occurrences c (!negative) a
  | .clause _ a => occurrences c negative a
  | atom => [(atom,negative)]

/-- Report only reachable switches. The selected branch is part of the
    comparison context when checking information growth across cases. -/
private def switches (c : Case) : ConditionExpr → List Json
  | .both a b | .either a b => switches c a ++ switches c b
  | .neg a | .clause _ a => switches c a
  | .guarded keys a b =>
    let selected := Program.guardSelected c keys a
    let stipulated := a.leaves.filterMap fun
      | .judgment k => if (c.stipulation k).isSome then some (judgment k.canonical) else none
      | _ => none
    Json.mkObj [("branch",.str (if selected then "detailed" else "fallback")),
      ("keys",toJson keys), ("present",toJson (keys.filter c.present)),
      ("deferred",toJson (keys.filter c.deferred)),
      ("stipulations",toJson stipulated)] :: (if selected then switches c a else switches c b)
  | _ => []

private def proof (ctx : Justification.Context) (key : EvidenceRef) (v : Option (EpistemicStatus String))
    (required : Option ProofStandard) (party : Option String) : Json :=
  let finding := party.map fun who => (Burden.mk ctx key who required).assess v
  let status := (v.map (·.resolvesTo3Opt required)).getD .tUnknown
  let (kind,name) := match key with
    | .slot k => ("slot",k)
    | .fact k => ("fact",k)
  .mkObj [("kind",.str kind), ("key",.str name), ("present",toJson v.isSome),
    ("epistemic",truth status), ("requiredStandard",toJson (required.map label)),
    ("party",toJson party), ("riskFallsOn",toJson (finding.bind (·.riskFallsOn))),
    ("issue",.str ctx.issue), ("stage",.str ctx.stage)]

private structure ProofSite where
  key : EvidenceRef
  value : Option (EpistemicStatus String)
  standard : Option ProofStandard
  party : Option String

private def proofSite (c : Case) (r : StatutoryRule) : ConditionExpr → Option ProofSite
  | .fact k _ req bearer role fallback =>
    let v := evidence c k
    let party := match role with
      | some assignment =>
        if assignment.toBurdenRole == .proponent then some r.proponent
        else some (bearer.getD "$opponent")
      | none => fallback.party bearer v
    some ⟨.fact k,v,req,party⟩
  | .slot (.proof s) => some ⟨.slot s.id,c.slot s.id,some s.standard,some s.bearer⟩
  | _ => none

/-- Compare only selected occurrences where a procedural default actually
    applies. Historical requirements and today's exception may read different
    observations of the same evidence. -/
private def exposed (r : StatutoryRule) (c : Case) (xs : List (ConditionExpr × Bool)) :=
  xs.filterMap fun (atom,neg) => do
    let s ← proofSite c r atom
    let v ← s.value
    guard (s.party.isSome && v.resolvesTo3Opt s.standard == .tUnknown)
    return ((s.key,c.timeline.asOf),neg)

private def oppositePolarities (xs : List ((EvidenceRef × Date) × Bool)) : List Json :=
  let both := xs.filterMap fun (key,neg) =>
    if !neg && xs.contains (key,true) then some key else none
  both.eraseDups.map fun (ref,day) =>
    let (kind,k) := match ref with
      | .fact k => ("fact",k)
      | .slot k => ("slot",k)
    Json.mkObj [("kind",.str kind),("key",.str k),("asOf",.str day.iso)]

private def evidenceRef (c : Case) (ctx : Justification.Context) (r : StatutoryRule) :
    ConditionExpr → Option Json
  | .slot (.legal k question) =>
    let answer := c.assessment k
    let detail := answer.toList.flatMap fun a => [
      ("value",toJson a.value),("basis",Json.str a.basis),("reason",Json.str a.reason),
      ("evidenceFrom",toJson ((c.evidenceFrom k).map Date.iso)),
      ("disclosed",toJson ((c.disclosed k).map Date.iso))]
    some (.mkObj ([("kind",.str "assessment"),("key",.str k),("label",.str question),
      ("present",toJson answer.isSome),("epistemic",truth (c.legalTruth k))] ++ detail))
  | e@(.temporal _) | e@(.cmp ..) | e@(.absent ..) => some (condition e)
  | atom => (proofSite c r atom).map fun s => proof ctx s.key s.value s.standard s.party

private def objections (p : Program) (d : Decision) (a : Argument) (r : StatutoryRule) : List (Json × Option String) :=
  (p.rules.zip (List.range p.rules.length)).flatMap fun (attacker,i) =>
    let objection := fun (kind : String) (reason : Json) =>
      let t := d.closure.ruleTruth i
      (Json.mkObj [("attacker",.str attacker.id), ("target",.str kind),
        ("reason",reason), ("ruleTruth",truth t)],
        if kind == "conclusion" && t == .tTrue then some attacker.id else none)
    let defeats := attacker.overrides.filterMap fun e =>
      if e.target == a.inference then
        some (objection "inference" (.mkObj [("kind",toJson e.kind), ("ground",label e.reason)]))
      else none
    defeats ++ attacker.rebuts.flatMap fun k =>
      let againstConclusion := attacker.addressesRebuttal k r a.conclusion
      (if againstConclusion then [objection "conclusion" (judgment k.canonical)] else []) ++
      (if (Target.premise k).hits a then [objection "premise" (judgment k.canonical)] else [])

/-- Attach the producer to its public proposition, never to every conclusion
    of the rule at once. Support status is read from the finished WFS result. -/
@[nospecialize] private def justificationPath (p : Program) [p.OriginTable]
    (trace : DependencyTrace p) (k : Judgment) (r : StatutoryRule) (i : Nat)
    (declarations : List StatutoryRule) : Json :=
  let c := trace.execution.input
  let d := trace.decision
  let path := supportNode p i r k
  let ctx : Justification.Context := ⟨r.id, if c.procedure == .civilPleading then "civilPleading" else "openRecord"⟩
  let date := (r.premiseDate.orElse fun _ => r.transition.map (·.event)).bind c.timeline.event
  let atAct := match date with
    | some d => if d.lt c.timeline.asOf then c.atExercise d else c
    | none => c
  let required := occurrences atAct false (p.premiseAt c r)
  let exceptions := (r.exc.map (occurrences c true)).getD []
  let leaves := required ++ exceptions
  let premises := leaves.filterMap fun (leaf,neg) =>
    match leaf with
    | .judgment key => some (key.canonical,neg,none)
    | .supportedBy id key => some (key.canonical,neg,some id)
    | _ => none
  let inherited := r.derivedFrom.toList.filterMap fun id =>
    (declarations.find? (·.id == id)).map (·.source.id)
  let a : Argument := {
    id := r.id, inference := r.id, conclusion := k,
    premises := premises.map Prod.fst, sourceReferences := (r.source.id :: inherited).eraseDups,
    assumptions := r.interpretiveCommitments }
  let attacks := objections p d a r
  let rebutted := attacks.filterMap Prod.snd
  let refs := fun (input : Case) (xs : List (ConditionExpr × Bool)) => xs.filterMap fun (leaf,neg) => do
    let ref ← evidenceRef input ctx r leaf
    return Json.mkObj [("negative",toJson neg),("reference",ref)]
  let evidenceRefs := refs atAct required ++ refs c exceptions
  let risks := oppositePolarities (exposed r atAct required ++ exposed r c exceptions)
  let support := fun result => truth (p.supportTruth result r k)
  .mkObj ((if risks.isEmpty then [] else [("oppositeBurdenPolarities",toJson risks)]) ++
    [("rule",.str a.id),("rebuttedBy",toJson rebutted),
    ("supportTruth",support d.closure), ("ruleTruth",truth (d.closure.ruleTruth i)),
    ("supportByLayer",.mkObj [("epistemic",support d.epistemic),("adjudicative",support d.adjudicative),
      ("pleadingClosure",support d.closure)]),
    ("sourceReferences",toJson a.sourceReferences), ("inferenceRule",.str a.inference),
    ("interpretiveAssumptions",toJson a.assumptions), ("attacks",toJson (attacks.map Prod.fst)),
    ("evidenceReferences",toJson evidenceRefs),
    ("guardSelections",toJson (switches atAct r.pre ++ (r.exc.map (switches c)).getD [])),
    ("applicableContext",.mkObj ([("issue",.str ctx.issue),("stage",.str ctx.stage),
      ("anchor",.str (c.anchor r.anchor).iso), ("regime",label r.regime)] ++
      (r.establishedAt.toList.map fun _ => ("establishedAt",toJson (date.map Date.iso))) ++
      (r.transition.toList.map fun _ => ("exerciseAt",toJson (date.map Date.iso))) ++
      (r.exerciseAt.toList.map fun _ => ("exerciseAt",toJson (date.map Date.iso))))),
    ("premises",toJson (premises.map fun (key,neg,producer) =>
      Json.mkObj [("key",judgment key),("negative",toJson neg),("producer",toJson producer)])),
    ("normReferences",toJson (leaves.filterMap fun (leaf,_) => match leaf with
      | .normValid id => some id | _ => none))] ++
    (adaptationContext declarations r).toList ++ trace.fields [path])

variable {laws : List StatutePackage} {raw : Case} {slice : List String}

/-- One checked execution can explain many judgments. Two records may
    select the same program while supplying different evidence. -/
structure Explanation (a : Assessment laws raw slice) where
  private mk ::
  trace : DependencyTrace a.program
  sameExecution : trace.execution = a.execution
  indexed : List (StatutoryRule × Nat)
  sameOrder : indexed = a.program.rules.zip (List.range a.program.rules.length)

def Assessment.explanation (a : Assessment laws raw slice) [a.program.OriginTable] :
    Explanation a :=
  ⟨dependencyTrace a.execution,rfl,a.program.rules.zip (List.range a.program.rules.length),rfl⟩

/-- Look up a canonical judgment in the selected rows. In a fixture an
    adapted path may be selected alone. Its model and invoking text still
    come from the same assessment's original declarations. -/
def Explanation.paths {a : Assessment laws raw slice} [a.program.OriginTable]
    (e : Explanation a) : Judgment → List Json :=
  let declarations := laws.flatMap (·.rules)
  fun key =>
    let k := key.canonical
    e.indexed.filterMap fun (r,i) => do
      guard (r.claims.contains k)
      return justificationPath a.program e.trace k r i declarations

end LexKernel.Application
