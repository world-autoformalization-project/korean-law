import LexKernel.Semantics.Case
import LexKernel.Semantics.Relations
import LexKernel.NormativeIR.Profile
import LexKernel.Semantics.JudgmentLinks

namespace LexKernel.Grounding

/-- A concrete context is never a variable. Reapplying a substitution cannot
    move a bound action to another matter. -/
def bindAction (scope : String) (args : List Argument) (t : ActionTerm) : ActionTerm :=
  {t with scopes := t.scopes.map fun s =>
    if s.parameter && s.instanceKey.isNone then
      match args.find? (fun a => a.kind == .action && a.role == s.context) with
      | some a => {s with instanceKey := some (scope,a.id)}
      | none => s
    else s}

private def objectArgument (args : List Argument) (role : String) : Option Argument :=
  args.find? fun a => a.role == role && [.action,.asset,.contract,.right,.scope].contains a.kind

private def party (args : List Argument) (role : String) : Option String :=
  (args.find? fun a => a.role == role && a.kind == .party).map (·.id)

/-- Profile templates are disjoint. A shared role spelling on another
    transaction does not activate a link. Check only affirmative claims
    visible in the record. Never add facts, even for equal parties. -/
private def checkPartyFacts (links : List PartyConstraint) (pairs : List (Judgment × Judgment))
    (args : List Argument) (c : Case) : Except String Unit := do
  let visible := c.atRecord
  let positive := fun k => (evidence visible k).any (·.resolvesTo3Opt none == .tTrue)
  for link in links do
    unless link.profile.signatures.any (fun s => (pairs.lookup s.template).isSome) do continue
    unless link.valid do throw ("invalid party identity link: " ++ link.profile.name)
    let some left := party args link.left | throw ("missing party: " ++ link.left)
    let some right := party args link.right | throw ("missing party: " ++ link.right)
    unless link.coherent positive left right do
      throw ("conflicting party identities: " ++ String.intercalate ", " link.assertions)

/-- Bind a state only through its own result template. The exercise and
    its statutory power continue to use the original role-based premise. -/
private def bindTransition (pairs : List (Judgment × Judgment)) (args : List Argument)
    (r : StatutoryRule) : Except String (Option TransitionIdentity) := do
  let some s := r.transition | return r.boundTransition
  let .institution _ roles := r.primary | return r.boundTransition
  if (pairs.lookup r.primary).isNone then return r.boundTransition
  unless [s.actor,s.recipient,s.objectId].all roles.contains && r.boundTransition.isNone do
    throw ("ambiguous transition binding: " ++ r.id)
  let some actor := party args s.actor | throw "missing transition actor"
  let some recipient := party args s.recipient | throw "missing transition recipient"
  let some obj := objectArgument args s.objectId | throw "missing transition object"
  return some ⟨actor,recipient,obj.id⟩

/-- The matter of a duty is the object shared by its declared performance
    paths. It need not coincide with the action exercising the power. Static
    object names and roles of an unrelated profile retain their meaning. -/
def dutyObject (pairs : List (Judgment × Judgment)) (args : List Argument)
    (s : ObligationSpec) : String :=
  let namesObject := fun (e : DutyEvent) =>
    match e.result with
    | .institution _ roles => roles.contains s.objectId && (pairs.lookup e.result).isSome
    | _ => false
  if !s.performances.isEmpty && s.performances.all namesObject then
    ((objectArgument args s.objectId).map (·.id)).getD s.objectId
  else s.objectId

theorem bind_correlative (scope : String) (args : List Argument) (p : Position) :
    p.correlative.mapAction (bindAction scope args) =
      (p.mapAction (bindAction scope args)).correlative := by cases p <;> rfl

theorem bind_opposite (scope : String) (args : List Argument) (p : Position) :
    p.opposite.mapAction (bindAction scope args) =
      (p.mapAction (bindAction scope args)).opposite := by cases p <;> rfl

private def transform (subst : Judgment → Judgment) : ConditionExpr → ConditionExpr
  | .judgment k => .judgment (subst k)
  | .supportedBy id k => .supportedBy id (subst k)
  | .neg a => .neg (transform subst a)
  | .both a b => .both (transform subst a) (transform subst b)
  | .either a b => .either (transform subst a) (transform subst b)
  | .guarded ks a b => .guarded ks (transform subst a) (transform subst b)
  | .clause id a => .clause id (transform subst a)
  | x => x

/-- A scoped effect may refer to the roles in one of this rule's own
    institutional conclusions. Never infer this link from a matching name
    elsewhere in the case, nor rewrite an event, jurisdiction or validity ID. -/
private def bindEffect (pairs : List (Judgment × Judgment)) (args : List Argument)
    (r : StatutoryRule) (s : ScopedEffectSpec) : ScopedEffectSpec :=
  let selected := r.conclusions.any fun k =>
    match k with
    | .institution _ roles =>
      (pairs.lookup k).isSome && (s.objectId :: s.persons).all roles.contains
    | _ => false
  if !selected then s else
    match objectArgument args s.objectId,s.persons.mapM (party args) with
    | some o,some people => {s with persons := people.eraseDups, objectId := o.id}
    | _,_ => s

/-- Perform one simultaneous substitution before rule expansion, producer
    checking and WFS compilation. Rule IDs and statutory source text stay fixed. -/
def specialize (pairs : List (Judgment × Judgment)) (laws : List StatutePackage)
    (c : Case) (binding : Option (String × List Argument) := none)
    (links : List PartyConstraint := []) : Except String (List StatutePackage × Case) := do
  if pairs.isEmpty && binding.isNone then return (laws,c)
  checkBoundKeys pairs binding
  if let some (_,args) := binding then checkPartyFacts links pairs args c
  let used := laws.flatMap fun l => l.stipulable ++ l.rules.flatMap fun r =>
    r.conclusions ++ r.rebuts ++ r.leaves.filterMap fun
      | .judgment k | .supportedBy _ k => some k
      | _ => none
  let bind := match binding with
    | none => id
    | some (scope,args) => bindAction scope args
  let positions := used.eraseDups.filterMap fun
    | .position p =>
      let q := p.mapAction bind
      if p == q then none else some (Judgment.position p, Judgment.position q)
    | _ => none
  let pairs := pairs ++ positions
  for (source,target) in pairs do
    unless used.contains source do throw "unregistered grounding template"
    if used.contains target || c.stipulations.any (·.1 == target) then
      throw "ground instance aliases existing judgment"
  if (pairs.map Prod.snd).eraseDups.length != pairs.length ||
     (pairs.map Prod.fst).eraseDups.length != pairs.length then throw "ambiguous grounding"
  let key := fun k => (pairs.lookup k).getD k
  let obligation := fun (s : ObligationSpec) =>
    let obj := binding.map fun (_,args) => dutyObject pairs args s
    {s.mapKeys id id key with duty := s.duty.mapAction bind, objectId := obj.getD s.objectId}
  let effect := fun (r : StatutoryRule) =>
    match binding with
    | some (_,args) => r.scopedEffect.map (bindEffect pairs args r)
    | none => r.scopedEffect
  let norm := fun (n : NormRef) => {n with key := key n.key}
  let rule := fun (r : StatutoryRule) => do
    let boundTransition ← match binding with
      | some (_,args) => bindTransition pairs args r
      | none => pure r.boundTransition
    return {r with
      pre := transform key r.pre, exc := r.exc.map (transform key),
      obligation := r.obligation.map obligation
      boundTransition
      norms := r.norms.map norm, normPremises := r.normPremises.map norm
      adaptedNorms := r.adaptedNorms.map norm
      scopedEffect := effect r
      primary := key r.primary, additional := r.additional.map key, rebuts := r.rebuts.map key}
  let laws ← laws.mapM fun m => do
    return {m with rules := ← m.rules.mapM rule, stipulable := m.stipulable.map key}
  return (laws,{c with stipulations := c.stipulations.map fun (k,v) => (key k,v)})

end LexKernel.Grounding
