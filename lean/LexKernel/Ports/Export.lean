import LexKernel.Semantics.Relations

namespace LexKernel.Ports
open Lean

def node (op : String) (args : List Json) : Json :=
  Json.mkObj [("op", .str op), ("args",toJson args)]

def quantity : {u : Dimension} → ValueExpr u → Json
  | u, .const v => node "const" [toJson v,toJson u]
  | _, .count id ks => node "count" [.str id,toJson ks]
  | u, .input k => node "input" [.str k,toJson u]
  | _, .add a b => node "add" [quantity a,quantity b]
  | _, .least a b => node "min" [quantity a,quantity b]
  | _, .greatest a b => node "max" [quantity a,quantity b]
  | _, .divFloor a n _ => node "divFloor" [quantity a,toJson n]
  | _, .scale a n => node "scale" [quantity a,toJson n]
  | _, .applyRate a b => node "applyRate" [quantity a,quantity b]
  | _, .percentToBps a => node "percentToBps" [quantity a]
  | _, .ifAbsent k a b => node "ifAbsent" [.str k,quantity a,quantity b]
  | _, .lookup t col reg anchor => node "lookup" [.str t,.str col,.str reg,.str anchor]

private def actionScope (s : ActionScope) : Json :=
  .mkObj [("office",.str s.office),("context",.str s.context),
    ("parameter",toJson s.parameter),("instance",toJson s.instanceKey)]

def position (p : Position) : Json :=
  let (k,a,b,t) := positionParts p
  .mkObj $ [("kind",.str k), ("actor",.str a), ("counterparty",.str b),
          ("action",.str t.id), ("polarity",.str (if t.refrain then "refrain" else "do")),
          ("qualifiers",toJson t.qualifiers)] ++
    (if t.scopes.isEmpty then [] else [("scopes",toJson (t.scopes.map actionScope))])

def judgment : Judgment → Json
  | .position p => node "position" [position p]
  | .institution k args => node "institution" [.str k,toJson args]
  | .finding a q yes => node "finding" [.str a,.str q.parts.1,.str q.parts.2,toJson yes]
  | .validity a k => node "validity" [.str a,.str ((reprStr k).drop "LexKernel.LegalValidity.".length)]

def dutyEvent (e : DutyEvent) : Json :=
  .mkObj [("rule",.str e.producer),("key",judgment e.result)]

def obligation (s : ObligationSpec) (rules : List StatutoryRule := []) : Json :=
  let performance := fun (e : DutyEvent) =>
    if s.amountKey.isNone then dutyEvent e else
    let event := (rules.find? (·.id == e.producer)).bind (·.exerciseAt)
    (dutyEvent e).setObjVal! "event" (toJson event)
  .mkObj ([("duty",position s.duty),("objectId",.str s.objectId),("jurisdiction",.str s.jurisdiction),
    ("performances",toJson (s.performances.map performance)),("releases",toJson (s.releases.map dutyEvent)),
    ("violation",toJson (s.violation.map fun (id,k) =>
      Json.mkObj [("rule",.str id),("key",judgment k)]))] ++
    (s.accrual.toList.map fun a => ("accrual",toJson a)) ++
    (s.amountKey.toList.map fun k => ("amountKey",.str k)) ++
    (if s.transfers.isEmpty then [] else [("transfers",toJson (s.transfers.map fun t =>
      Json.mkObj [("path",dutyEvent t.path),("debtor",.str t.debtor),("creditor",.str t.creditor)]))]))

def label {α : Type} [Repr α] (v : α) : Json :=
  .str (((reprStr v).splitOn ".").getLast?.getD "")

def condition : ConditionExpr → Json
  | .fact k l s b r fallback =>
    let args := [.str k,.str l,toJson (s.map label),toJson b,toJson (r.map label)]
    node "fact" (if fallback == .fromRecord then args ++ [label fallback] else args)
  | .slot (.legal id question) => node "legalAssessment" [.str id,.str question]
  | .slot (.proof s) => node "slot" [.str s.id,.str s.label,.str s.bearer,label s.standard]
  | .normValid k => node "normValid" [.str k]
  | .supportedBy id k => node "supportedBy" [.str id,judgment k]
  | .judgment k => node "judgment" [judgment k]
  | .absent k => node "absent" [.str k]
  | .cmp op a b => node "cmp" [label op,quantity a,quantity b]
  | .temporal t => node "temporal" [toJson t]
  | .neg a => node "not" [condition a]
  | .both a b => node "and" [condition a,condition b]
  | .either a b => node "or" [condition a,condition b]
  | .guarded ks a b =>
    (node "guarded" [toJson ks,condition a,condition b]).setObjVal! "stipulationKeys"
      (toJson (a.stipulationKeys.eraseDups.map judgment))
  | .clause k a => node "clause" [.str k,condition a]

def normRef (n : NormRef) : Json :=
  .mkObj [("id",.str n.id.name),("key",judgment n.key.canonical)]

private def optionalFields (allRules : List StatutoryRule) (r : StatutoryRule) : List (String × Json) :=
  let fields : List (Option (String × Json)) := [
    if r.norms.isEmpty then none else some ("norms",toJson (r.norms.map normRef)),
    if r.normPremises.isEmpty then none else some ("normPremises",toJson (r.normPremises.map normRef)),
    if r.adaptedNorms.isEmpty then none else some ("adaptedNorms",toJson (r.adaptedNorms.map normRef)),
    if r.closedHistory then some ("closedHistory",.bool true) else none,
    r.roster.map fun spec => ("roster",toJson spec),
    r.grouping.map fun g => ("grouping",toJson g),
    r.scopedEffect.map fun spec => ("scopedEffect",toJson spec),
    if r.terminatesState then some ("terminatesState",.bool true) else none,
    r.establishedAt.map fun k => ("establishedAt",.str k),
    r.exerciseAt.map fun k => ("exerciseAt",.str k),
    r.obligation.map fun s => ("obligation",obligation s allRules),
    r.effectiveUntil.map fun k => ("effectiveUntil",.str k),
    if r.permanentSupersession then some ("permanentSupersession",.bool true) else none,
    if r.supersedes.isEmpty then none else some ("supersedes",toJson r.supersedes),
    r.transition.map fun s => ("transition",toJson s),
    r.transitionExpiry.map fun e => ("transitionExpiry",toJson e),
    r.adaptedGrantEvent.map fun k => ("adaptedGrantEvent",.str k)]
  fields.filterMap id

private def ruleIdentity (allRules : List StatutoryRule) (r : StatutoryRule) : List (String × Json) :=
  let conflicts := allRules.filter (r.conflicts ·)
  [
    ("conflicts",toJson (conflicts.map (·.id))), ("id",.str r.id), ("title",.str r.title), ("source",.str r.source.id),
    ("article",.str r.source.article), ("sha256",.str r.source.sha256),
    ("from",.str r.source.startDate.iso), ("to",toJson (r.source.endDate.map Date.iso)),
    ("anchor",.str r.anchor), ("rank",label r.rank), ("level",toJson r.rank.level),
    ("proponent",.str r.proponent), ("category",toJson r.category), ("regime",label r.regime),
    ("mandatory",toJson r.mandatory), ("protectedParty",toJson r.protectedParty),
    ("enumeration",toJson (r.enumeration.map label)), ("fiction",toJson r.fiction),
    ("coupled",toJson r.coupledArticleJustification)]

/-- Static use sites include both guard arms. At runtime justification paths
    expose only the selected arm. A public read can have several producers
    across editions, whereas a private witness names exactly one rule. -/
private def judgmentLinks (rules : List StatutoryRule) (allowed : List Judgment)
    (r : StatutoryRule) : List Json :=
  let link := fun (kind site : String) (negative : Bool) (k : Judgment) (path : Option String) =>
    let key := k.canonical
    let producers := (rules.filter fun a =>
      a.claims.contains key && path.all (· == a.id)).map (·.id)
    Json.mkObj [("kind",.str kind),("site",.str site),("key",judgment key),
      ("negative",toJson negative),("producers",toJson producers),
      ("stipulable",toJson (path.isNone && allowed.contains key))]
  let rec visit (site : String) (neg : Bool) : ConditionExpr → List Json
    | .both a b | .either a b =>
      visit (site ++ "/args/0") neg a ++ visit (site ++ "/args/1") neg b
    | .guarded _ a b =>
      visit (site ++ "/args/1") neg a ++ visit (site ++ "/args/2") neg b
    | .neg a => visit (site ++ "/args/0") (!neg) a
    | .clause _ a => visit (site ++ "/args/1") neg a
    | .judgment k => [link "readsJudgment" site neg k none]
    | .supportedBy id k => [link "supportedBy" site neg k (some id)]
    | _ => []
  visit "/pre" false r.pre ++ (r.exc.map (visit "/exc" true)).getD [] ++
    ((r.rebuts.zip (List.range r.rebuts.length)).map fun (k,i) => link "rebuts" ("/rebuts/" ++ toString i) true k none)

def exportRule (allRules : List StatutoryRule) (r : StatutoryRule)
    (allowed : List Judgment := []) : Json :=
  let links := judgmentLinks allRules allowed r
  let validity := (r.leaves.filterMap fun | .normValid id => some id | _ => none).eraseDups
  let fields : List (String × Json) := [
    ("pre",condition r.pre), ("exc",toJson (r.exc.map condition)),
    ("effect",toJson (r.effect.map position)), ("opposite",toJson (r.effect.map fun e => position (canonicalPosition e.opposite))),
    ("canonical",toJson (r.effect.map fun e => position (canonicalPosition e))),
    ("validity",toJson (r.validity.map reprStr)), ("temporal",toJson r.temporal),
    ("references",toJson r.references), ("delegation",toJson r.delegatedFrom),
    ("authorizes",toJson r.authorizes), ("mutatis",toJson r.mutatis),
    ("derivedFrom",toJson r.derivedFrom),
    ("overrides",toJson (r.overrides.map fun e => Json.mkObj [
      ("target",.str e.target), ("kind",toJson e.kind), ("reason",label e.reason)])),
    ("conclusions",toJson (r.conclusions.map judgment)), ("rebuts",toJson (r.rebuts.map judgment)),
    ("outputs",.mkObj (r.outputs.map fun (k,v) => (k,quantity v))),
    ("commitments",toJson r.interpretiveCommitments)]
  .mkObj (ruleIdentity allRules r ++ fields ++ optionalFields allRules r ++
    (if validity.isEmpty then [] else [("validityUses",toJson validity)]) ++
    (if links.isEmpty then [] else [("judgmentLinks",toJson links)]))

def exportTable (t : BiTemporalTable) : Json :=
  .mkObj [("id",.str t.id), ("rows", toJson (t.rows.map fun r => Json.mkObj [
    ("source",.str r.sourceRecordId), ("from",.str r.effectiveFrom.iso),
    ("to",toJson (r.effectiveTo.map Date.iso)), ("keys",toJson r.matchKeys),
    ("values", .mkObj (r.values.map fun (k,v) => (k,toJson v)))]))]

def exportRegistry (laws : List StatutePackage) : Except String Json := do
  let expanded ← checkedRules laws
  let allowed := (laws.flatMap (·.stipulable)).map Judgment.canonical
  let modules := laws.map fun p =>
    let ids := p.declaredRuleIds
    Json.mkObj [("path",.str p.lawPath), ("title",.str p.title), ("statuteId",.str p.statuteId),
      ("rules",toJson ((expanded.filter fun r => ids.contains r.id).map fun r => exportRule expanded r allowed)), ("mutexes",toJson p.mutexes),
      ("tables",toJson (p.tables.map exportTable)), ("inputs",toJson p.inputs), ("stipulable",toJson (p.stipulable.map judgment)), ("aggregateCaps",toJson p.aggregateCaps)]
  -- Adapters check membership and links against these exact descriptions.
  -- They have no pairing rules of their own.
  let positions := (expanded.flatMap StatutoryRule.claims).filter fun
    | .position _ => true
    | _ => false
  let views := positions.eraseDups.map fun k => toJson (k.views.map judgment)
  return .mkObj [("schema",.str "lexkernel/1"),("modules",toJson modules),
    ("positionViews",toJson views)]

end LexKernel.Ports
