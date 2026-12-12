import LexKernel.NormativeIR.Grounding
import LexKernel.Semantics.Compile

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
    let person := fun role => (args.find? fun a => a.role == role && a.kind == .party).map (·.id)
    match objectArgument args s.objectId,s.persons.mapM person with
    | some o,some people => {s with persons := people.eraseDups, objectId := o.id}
    | _,_ => s

/-- Perform one simultaneous substitution before rule expansion, producer
    checking and WFS compilation. Rule IDs and statutory source text stay fixed. -/
def specialize (pairs : List (Judgment × Judgment)) (laws : List StatutePackage)
    (c : Case) (binding : Option (String × List Argument) := none) : Except String (List StatutePackage × Case) := do
  if pairs.isEmpty && binding.isNone then return (laws,c)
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
  let rule := fun (r : StatutoryRule) =>
    {r with
      pre := transform key r.pre, exc := r.exc.map (transform key),
      obligation := r.obligation.map obligation
      scopedEffect := effect r
      primary := key r.primary, additional := r.additional.map key, rebuts := r.rebuts.map key}
  return (laws.map fun m => {m with rules := m.rules.map rule, stipulable := m.stipulable.map key},
    {c with stipulations := c.stipulations.map fun (k,v) => (key k,v)})

end LexKernel.Grounding
