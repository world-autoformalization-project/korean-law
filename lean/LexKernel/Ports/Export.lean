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

def position (p : Position) : Json :=
  let (k,a,b,t) := positionParts p
  .mkObj [("kind",.str k), ("actor",.str a), ("counterparty",.str b),
          ("action",.str t.id), ("polarity",.str (if t.refrain then "refrain" else "do")),
          ("qualifiers",toJson t.qualifiers)]

def judgment : Judgment → Json
  | .position p => node "position" [position p]
  | .institution k args => node "institution" [.str k,toJson args]
  | .validity a k => node "validity" [.str a,.str ((reprStr k).drop "LexKernel.LegalValidity.".length)]

def label {α : Type} [Repr α] (v : α) : Json :=
  .str (((reprStr v).splitOn ".").getLast?.getD "")

def condition : ConditionExpr → Json
  | .fact k l s b r => node "fact" [.str k,.str l,toJson (s.map label),toJson b,toJson (r.map label)]
  | .slot s => node "slot" [.str s.id,.str s.label,.str s.bearer,label s.standard]
  | .normValid k => node "normValid" [.str k]
  | .supportedBy id k => node "supportedBy" [.str id,judgment k]
  | .judgment k => node "judgment" [judgment k]
  | .absent k => node "absent" [.str k]
  | .cmp op a b => node "cmp" [label op,quantity a,quantity b]
  | .temporal t => node "temporal" [toJson t]
  | .neg a => node "not" [condition a]
  | .both a b => node "and" [condition a,condition b]
  | .either a b => node "or" [condition a,condition b]
  | .guarded ks a b => node "guarded" [toJson ks,condition a,condition b]
  | .clause k a => node "clause" [.str k,condition a]

def exportRule (allRules : List StatutoryRule) (r : StatutoryRule) : Json :=
  let conflicts := allRules.filter (r.conflicts ·)
  let temporal := r.temporal.orElse fun _ =>
    r.pre.leaves.reverse.findSome? (fun | .temporal t => some t | _ => none)
  .mkObj $ [
    ("conflicts",toJson (conflicts.map (·.id))), ("id",.str r.id), ("title",.str r.title), ("source",.str r.source.id),
    ("article",.str r.source.article), ("sha256",.str r.source.sha256),
    ("from",.str r.source.startDate.iso), ("to",toJson (r.source.endDate.map Date.iso)),
    ("anchor",.str r.anchor), ("rank",label r.rank), ("level",toJson r.rank.level),
    ("proponent",.str r.proponent), ("category",toJson r.category), ("regime",label r.regime),
    ("mandatory",toJson r.mandatory), ("protectedParty",toJson r.protectedParty),
    ("enumeration",toJson (r.enumeration.map label)), ("fiction",toJson r.fiction),
    ("coupled",toJson r.coupledArticleJustification),
    ("pre",condition r.pre), ("exc",toJson (r.exc.map condition)),
    ("effect",toJson (r.effect.map position)), ("opposite",toJson (r.effect.map fun e => position (canonicalPosition e.opposite))),
    ("canonical",toJson (r.effect.map fun e => position (canonicalPosition e))),
    ("validity",toJson (r.validity.map reprStr)), ("temporal",toJson temporal),
    ("references",toJson r.references), ("delegation",toJson r.delegatedFrom),
    ("authorizes",toJson r.authorizes), ("mutatis",toJson r.mutatis),
    ("derivedFrom",toJson r.derivedFrom),
    ("overrides",toJson (r.overrides.map fun e => Json.mkObj [
      ("target",.str e.target), ("kind",toJson e.kind), ("reason",label e.reason)])),
    ("conclusions",toJson (r.conclusions.map judgment)), ("rebuts",toJson (r.rebuts.map judgment)),
    ("outputs",.mkObj (r.outputs.map fun (k,v) => (k,quantity v))),
    ("commitments",toJson r.interpretiveCommitments)] ++
    (if r.closedHistory then [("closedHistory",toJson true)] else []) ++
    (r.roster.toList.map fun spec => ("roster",toJson spec)) ++
    (r.grouping.toList.map fun g => ("grouping",toJson g)) ++
    (r.scopedEffect.toList.map fun spec => ("scopedEffect",toJson spec)) ++
    (if r.terminatesState then [("terminatesState",.bool true)] else []) ++
    (r.exerciseAt.toList.map fun k => ("exerciseAt",.str k)) ++
    (r.effectiveUntil.toList.map fun k => ("effectiveUntil",.str k)) ++
    (if r.supersedes.isEmpty then [] else [("supersedes",toJson r.supersedes)]) ++
    (r.transition.toList.map fun s => ("transition",toJson s)) ++
    (r.adaptedGrantEvent.toList.map fun k => ("adaptedGrantEvent",.str k))

def exportTable (t : BiTemporalTable) : Json :=
  .mkObj [("id",.str t.id), ("rows", toJson (t.rows.map fun r => Json.mkObj [
    ("source",.str r.sourceRecordId), ("from",.str r.effectiveFrom.iso),
    ("to",toJson (r.effectiveTo.map Date.iso)), ("keys",toJson r.matchKeys),
    ("values", .mkObj (r.values.map fun (k,v) => (k,toJson v)))]))]

def exportRegistry (laws : List StatutePackage) : Except String Json := do
  let expanded ← checkedRules laws
  let modules := laws.map fun p =>
    let ids := p.rules.map (·.id) ++ p.rules.filterMap (fun r => r.mutatis.map (·.derivedRuleId))
    Json.mkObj [("path",.str p.lawPath), ("title",.str p.title), ("statuteId",.str p.statuteId),
      ("rules",toJson ((expanded.filter fun r => ids.contains r.id).map (exportRule expanded))), ("mutexes",toJson p.mutexes),
      ("tables",toJson (p.tables.map exportTable)), ("inputs",toJson p.inputs), ("stipulable",toJson (p.stipulable.map judgment)), ("aggregateCaps",toJson p.aggregateCaps)]
  return .mkObj [("schema",.str "lexkernel/1"),("modules",toJson modules)]

end LexKernel.Ports
