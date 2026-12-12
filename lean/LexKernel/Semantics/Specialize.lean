import LexKernel.Semantics.Compile

namespace LexKernel.Grounding

private def transform (subst : Judgment → Judgment) : ConditionExpr → ConditionExpr
  | .judgment k => .judgment (subst k)
  | .supportedBy id k => .supportedBy id (subst k)
  | .neg a => .neg (transform subst a)
  | .both a b => .both (transform subst a) (transform subst b)
  | .either a b => .either (transform subst a) (transform subst b)
  | .guarded ks a b => .guarded ks (transform subst a) (transform subst b)
  | .clause id a => .clause id (transform subst a)
  | x => x

/-- Perform one simultaneous substitution before rule expansion, producer
    checking and WFS compilation. Rule IDs and statutory source text stay fixed. -/
def specialize (pairs : List (Judgment × Judgment)) (laws : List StatutePackage)
    (c : Case) : Except String (List StatutePackage × Case) := do
  if pairs.isEmpty then return (laws,c)
  let used := laws.flatMap fun l => l.stipulable ++ l.rules.flatMap fun r =>
    r.conclusions ++ r.rebuts ++ r.leaves.filterMap fun
      | .judgment k | .supportedBy _ k => some k
      | _ => none
  for (source,target) in pairs do
    unless used.contains source do throw "unregistered grounding template"
    if used.contains target || c.stipulations.any (·.1 == target) then
      throw "ground instance aliases existing judgment"
  if (pairs.map Prod.snd).eraseDups.length != pairs.length ||
     (pairs.map Prod.fst).eraseDups.length != pairs.length then throw "ambiguous grounding"
  let key := fun k => (pairs.lookup k).getD k
  let event := fun (e : DutyEvent) => {e with result := key e.result}
  let obligation := fun (s : ObligationSpec) =>
    {s with
      performances := s.performances.map event, releases := s.releases.map event
      violation := s.violation.map fun (id,k) => (id,key k)}
  let rule := fun (r : StatutoryRule) =>
    {r with
      pre := transform key r.pre, exc := r.exc.map (transform key),
      obligation := r.obligation.map obligation
      primary := key r.primary, additional := r.additional.map key, rebuts := r.rebuts.map key}
  return (laws.map fun m => {m with rules := m.rules.map rule, stipulable := m.stipulable.map key},
    {c with stipulations := c.stipulations.map fun (k,v) => (key k,v)})

end LexKernel.Grounding
