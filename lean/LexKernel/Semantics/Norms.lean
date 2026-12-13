import LexKernel.Semantics.ObservationKeys

/-! A norm is an explicitly declared family of alternative grounds for
    one conclusion. Only selected producers become its executable premises. -/
namespace LexKernel

def NormRef.matches (n : NormRef) (r : StatutoryRule) : Bool :=
  r.norms.any fun m => m.id == n.id && m.key.canonical == n.key.canonical

private def sameScope (a b : StatutoryRule) : Bool :=
  let scope := fun (r : StatutoryRule) =>
    r.transition.map fun t => (t.identity,t.jurisdiction,t.act,t.event,t.afterMonths)
  let duty := fun (r : StatutoryRule) => r.obligation.map fun d => (d.objectId,d.jurisdiction)
  a.rank == b.rank && a.category == b.category && a.anchor == b.anchor &&
    a.exerciseAt == b.exerciseAt && a.establishedAt == b.establishedAt &&
    a.scopedEffect == b.scopedEffect && a.terminatesState == b.terminatesState &&
    a.effectiveUntil == b.effectiveUntil && scope a == scope b &&
    a.boundTransition == b.boundTransition && duty a == duty b

/-- Check the expanded catalog before any selection. A shared proposition,
    a copied text or a common source date never establishes membership. -/
def checkNorms (rules : List StatutoryRule) : Except String Unit := do
  if rules.all (fun r => r.norms.isEmpty && r.normPremises.isEmpty) then return
  let assignments := rules.flatMap fun r => r.norms.map (r,·)
  for r in rules do
    for group in [r.norms,r.normPremises] do
      let ids := group.map (·.id)
      unless ids.eraseDups == ids && !ids.any (fun n => isBlankString n.name) do
        throw ("empty or repeated norm identity: " ++ r.id)
    for n in r.normPremises do
      unless rules.any n.matches do throw ("missing norm ground: " ++ n.id.name)
  for (r,n) in assignments do
    let s := r.source
    if [r.id,s.id,s.article,s.sha256,r.anchor].any isBlankString ||
        Date.parse s.startDate.iso != some s.startDate ||
        s.endDate.any (fun d => Date.parse d.iso != some d || d.lt s.startDate) then
      throw ("invalid norm source: " ++ r.id)
    unless r.conclusions.any (·.canonical == n.key.canonical) do
      throw ("unsupported norm conclusion: " ++ r.id)
    -- A surviving historical debt is read from the creation path, which
    -- need not be a currently selected edition of the obligation.
    if r.obligation.any (fun o => o.accrual.isSome &&
        (Judgment.position o.duty).canonical == n.key.canonical) then
      throw ("use the dated accrual path: " ++ r.id)
    for (q,m) in assignments do
      if n.id == m.id && (n.key.canonical != m.key.canonical || !sameScope r q) then
        throw ("inconsistent norm grounds: " ++ n.id.name)

/-- Fall back to missing paths only if the entire family is absent. This
    delegates open versus closed history to the ordinary support machinery. -/
def NormRef.grounds (n : NormRef) (editions selected : List StatutoryRule) :=
  let active := selected.filter n.matches
  if active.isEmpty then editions.filter n.matches else active

theorem NormRef.active_grounds (n : NormRef) (editions selected : List StatutoryRule)
    (h : (selected.filter n.matches).isEmpty = false) (r : StatutoryRule) :
    r ∈ n.grounds editions selected ↔ r ∈ selected ∧
      ∃ m ∈ r.norms, m.id = n.id ∧ m.key.canonical = n.key.canonical := by
  simp [grounds,h,List.mem_filter,NormRef.matches,List.any_eq_true]

/-- An explicit test slice can omit every declared producer. -/
def NormRef.anyPath (n : NormRef) : List StatutoryRule → ConditionExpr
  | [] => .cmp (u := .scalar) .eq (.const 0) (.const 1)
  | [r] => .supportedBy r.id n.key
  | r :: s :: rest => .either (.supportedBy r.id n.key) (n.anyPath (s :: rest))

def NormRef.premise (n : NormRef) (editions selected : List StatutoryRule) :=
  n.anyPath (n.grounds editions selected)

/-- An exercise needs the additional grounds at the exercise date. Keep
    its original named power and the shape of the delayed transition. -/
def bindNorms (editions selected : List StatutoryRule) : List StatutoryRule :=
  if selected.all (·.normPremises.isEmpty) then selected else
  selected.map fun r =>
    if r.normPremises.isEmpty then r else
    let requireAll := fun (pre : ConditionExpr) =>
      r.normPremises.foldl (fun body n => .both body (n.premise editions selected)) pre
    let pre := match r.transition,r.pre with
      | some _,.both authority rest => .both (requireAll authority) rest
      | _,body => requireAll body
    {r with pre}

end LexKernel
