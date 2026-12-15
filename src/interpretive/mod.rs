//! The interpreter can supply evidence only. Lean selects in-force rules,
//! computes dependency closures and owns every statutory decision.
mod housing_lease;

use crate::{array, text, V};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use std::collections::{BTreeMap, BTreeSet};

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Mode {
    Strict,
    Interpretive,
    Exploratory,
}

impl Mode {
    fn name(self) -> &'static str {
        match self {
            Self::Strict => "strict",
            Self::Interpretive => "interpretive",
            Self::Exploratory => "exploratory",
        }
    }

    fn admits(self, authority: Authority) -> bool {
        match self {
            Self::Strict => authority == Authority::StatutoryText,
            Self::Interpretive => authority >= Authority::JudicialHolding,
            Self::Exploratory => true,
        }
    }
}

// Weakest first. The aggregation sets an independent upper bound, even
// when every factor draws on a reference with a higher authority.
#[derive(Clone, Copy, PartialOrd, Ord, PartialEq, Eq)]
enum Authority {
    ExperimentalHeuristic,
    ModelingAssumption,
    JudicialHolding,
    StatutoryText,
}
impl Authority {
    fn name(self) -> &'static str {
        match self {
            Self::ExperimentalHeuristic => "experimentalHeuristic",
            Self::ModelingAssumption => "modelingAssumption",
            Self::JudicialHolding => "judicialHolding",
            Self::StatutoryText => "statutoryText",
        }
    }
}

enum SourceTier {
    PluginInternal,
    SupremeCourtPanel,
    CallerAssertion,
}
impl SourceTier {
    fn name(self) -> &'static str {
        match self {
            Self::PluginInternal => "pluginInternal",
            Self::SupremeCourtPanel => "supremeCourtPanel",
            Self::CallerAssertion => "callerAssertion",
        }
    }
}

struct Proposal {
    method: housing_lease::Method,
    factor_authority: Authority,
    factors: V,
    evaluated: Vec<V>,
    reference: &'static str,
    warning: &'static str,
    evidence: V,
}

const AGGREGATION: Authority = Authority::ExperimentalHeuristic;

// Do not forward asserted provenance, injected plugins, or a per-row mode.
// Evidence values are still independently validated by the Lean decoder.
pub fn prepare(case: &V, nested: bool) -> Result<()> {
    let fields = case.as_object().context("expected case")?;
    if let Some(rows) = fields.get("joint") {
        ensure!(!nested, "nested joint evaluation");
        for key in fields.keys() {
            ensure!(
                matches!(
                    key.as_str(),
                    "joint" | "openWorld" | "timeline" | "procedure"
                ),
                "unsupported joint field {key}"
            );
        }
        for row in array(rows)? {
            prepare(row, true)?;
        }
        return Ok(());
    }
    ensure!(
        !nested || !fields.contains_key("normReview"),
        "nested normReview"
    );
    ensure!(
        !nested || !fields.contains_key("slotAnalysis"),
        "nested slotAnalysis"
    );
    if let Some(rows) = fields.get("relations") {
        ensure!(!nested, "nested relations");
        for key in fields.keys() {
            ensure!(
                matches!(key.as_str(), "relations" | "openWorld"),
                "unsupported distribution field {key}"
            );
        }
        for row in array(rows)? {
            prepare(row, true)?;
        }
        return Ok(());
    }
    for key in fields.keys() {
        ensure!(
            matches!(
                key.as_str(),
                "id" | "scope"
                    | "roleBindings"
                    | "grounding"
                    | "normReview"
                    | "timeline"
                    | "rosters"
                    | "pathQuery"
                    | "effectQuery"
                    | "rosterAnalysis"
                    | "slotAnalysis"
                    | "units"
                    | "facts"
                    | "procedure"
                    | "sensitivity"
                    | "inquiries"
                    | "slotInputs"
                    | "stipulatedJudgments"
            ),
            "unsupported case field {key}"
        );
    }
    for name in ["facts", "slotInputs"] {
        if let Some(values) = case.get(name) {
            for value in values
                .as_object()
                .context("expected evidence map")?
                .values()
            {
                if let Some(e) = value.as_object() {
                    if name == "slotInputs" && value["kind"] == "assessment" {
                        ensure!(
                            e.len() == 4
                                && value["value"].is_boolean()
                                && value["basis"].is_string()
                                && value["reason"].is_string(),
                            "invalid legal assessment fields"
                        );
                        continue;
                    }
                    for (key, value) in e {
                        ensure!(
                            matches!(key.as_str(), "kind" | "std" | "burdenBearer")
                                && value.is_string(),
                            "unsupported evidence field {key}"
                        );
                    }
                }
            }
        }
    }
    if let Some(stips) = case.get("stipulatedJudgments") {
        for s in array(stips)? {
            ensure!(
                s.as_object()
                    .is_some_and(|o| o.keys().all(|k| matches!(k.as_str(), "key" | "value")))
                    && s["key"].as_object().is_some_and(|o| o
                        .keys()
                        .all(|k| matches!(k.as_str(), "kind" | "predicateId" | "args"))),
                "unsupported stipulation fields"
            );
        }
    }
    Ok(())
}

#[derive(Default)]
struct Evidence {
    applied: BTreeSet<&'static str>,
    caller: BTreeSet<String>,
}

// Use the kernel's record projection for both proposal factors and caller slots.
// Clear withheld timestamps too, so a newly proposed slot has its own provenance.
fn restrict_to_record(case: &mut V, baseline: &V) -> Result<()> {
    let dated = ["evidenceFrom", "disclosed"];
    let keys: BTreeSet<_> = dated
        .iter()
        .filter_map(|field| case["timeline"][field].as_object())
        .flat_map(|map| map.keys().cloned())
        .collect();
    if keys.is_empty() {
        return Ok(());
    }
    let visible = array(&baseline["admittedObservations"])?;
    for key in keys {
        if visible.iter().any(|value| value == &key) {
            continue;
        }
        for field in ["facts", "slotInputs", "units"] {
            if let Some(map) = case.get_mut(field).and_then(V::as_object_mut) {
                map.remove(&key);
            }
        }
        for field in dated {
            if let Some(map) = case["timeline"].get_mut(field).and_then(V::as_object_mut) {
                map.remove(&key);
            }
        }
    }
    Ok(())
}

impl Evidence {
    fn apply(&mut self, case: &mut V, baseline: &V, mode: Mode) -> Result<V> {
        restrict_to_record(case, baseline)?;
        let mut available = BTreeSet::new();
        for r in baseline["rules"]
            .as_object()
            .context("missing strict rules")?
            .values()
        {
            for dep in array(&r["slotDependencies"])? {
                available.insert(text(dep)?);
            }
        }
        // A method proposes evidence only. Even if its ID is later reused by
        // the law for a legal question, no mode may answer that question.
        if let Some(ids) = baseline.get("legalSlotIds") {
            for id in array(ids)? {
                available.remove(text(id)?);
            }
        }
        let proposals = housing_lease::proposals(&case["facts"], &available)?;
        if case.get("slotInputs").is_none() {
            case["slotInputs"] = json!({});
        }
        let mut origins = vec![];
        let onset = case["timeline"]["evidenceFrom"].clone();
        let slots = case["slotInputs"].as_object_mut().context("slotInputs")?;
        let mut supplied = vec![];
        for (id, v) in slots.iter() {
            if v != "undecided" {
                self.caller.insert(id.clone());
            }
            let mut entry = json!({"id":id,"sourceTier":SourceTier::CallerAssertion.name()});
            let channel = if v["kind"] == "assessment" {
                "assessment"
            } else {
                "evidence"
            };
            entry[channel] = v.clone();
            supplied.push(entry);
        }
        let mut decisions = vec![];
        let mut downgraded = vec![];
        for p in proposals {
            let id = p.method.slot();
            let authority = p.factor_authority.min(AGGREGATION);
            let status = if slots.contains_key(id) {
                "callerSpecified"
            } else if mode.admits(authority) {
                // Lean already sorted the admitted observations by descending onset.
                if let Some(key) = baseline["admittedObservations"]
                    .as_array()
                    .into_iter()
                    .flatten()
                    .filter_map(V::as_str)
                    .find(|key| {
                        onset.get(*key).is_some() && p.evaluated.iter().any(|f| f["name"] == *key)
                    })
                {
                    origins.push((id, onset[key].clone()));
                }
                self.applied.insert(id);
                slots.insert(id.into(), p.evidence.clone());
                "applied"
            } else {
                downgraded.push(id);
                "withheldByMode"
            };
            decisions.push(json!({"id":id,"status":status,"method":p.method.name(),"aggregationMethod":p.method.name(),
                "sourceTier":SourceTier::PluginInternal.name(),"factorAuthority":p.factor_authority.name(),
                "aggregationAuthority":AGGREGATION.name(),"effectiveAuthority":authority.name(),
                "reference":p.reference,"factors":p.factors,"evaluatedFactors":p.evaluated,
                "heuristicWarning":p.warning,"evidence":p.evidence}));
        }
        for (id, date) in origins {
            case["timeline"]["evidenceFrom"][id] = date;
        }
        Ok(
            json!({"mode":mode.name(),"callerAssertions":self.caller,"suppliedSlots":supplied,
            "proposalAuthority":AGGREGATION.name(),"sourceTier":SourceTier::PluginInternal.name(),
            "proposals":decisions,"applied":self.applied,"downgradedSlotIds":downgraded}),
        )
    }

    fn annotate(&self, output: &mut V) -> Result<()> {
        let mut affected = vec![];
        let mut asserted = vec![];
        for dep in array(&output["slotDependencies"])? {
            let key = text(dep)?;
            if self.applied.contains(key) {
                affected.push(key.to_owned());
            }
            if self.caller.contains(key) {
                asserted.push(key.to_owned());
            }
        }
        let stipulated = !array(&output["stipulationDependencies"])?.is_empty();
        output["callerStipulationDependent"] = json!(stipulated);
        output["heuristicDependent"] = json!(!affected.is_empty());
        output["callerSlotDependent"] = json!(!asserted.is_empty());
        output["authorityScope"] = json!("sourceOnly");
        output["effectiveAuthorityCeiling"] = if stipulated || !asserted.is_empty() {
            V::Null
        } else if !affected.is_empty() {
            json!(AGGREGATION.name())
        } else {
            json!(Authority::StatutoryText.name())
        };
        if !affected.is_empty() {
            output["heuristicSlots"] = json!(affected);
        }
        if !asserted.is_empty() {
            output["callerSlots"] = json!(asserted);
        }
        Ok(())
    }

    // The dependency union remains useful for auditing. Only successful
    // support witnesses from Lean can establish an independent alternative.
    fn annotate_judgment(&self, judgment: &mut V) -> Result<()> {
        self.annotate(judgment)?;
        judgment["conservativeAuthorityCeiling"] = judgment["effectiveAuthorityCeiling"].clone();
        let established = judgment["pleadingClosure"] == "true";
        let mut justified = vec![];
        let mut statutory = false;
        let mut caller = false;
        for path in judgment["paths"].as_array_mut().context("judgment paths")? {
            self.annotate(path)?;
            let statuses = array(&path["interpretiveAssumptions"])?
                .iter()
                .map(|a| text(&a["status"]))
                .collect::<Result<BTreeSet<_>>>()?;
            let review = json!({"directCommitments":statuses,"legalEquivalence":"pending"});
            path["interpretationReview"] = review;
            if established && path["supportTruth"] == "true" {
                justified.push(path["rule"].clone());
                statutory |= path["effectiveAuthorityCeiling"] == Authority::StatutoryText.name();
                caller |= path["effectiveAuthorityCeiling"].is_null();
            } else {
                path["effectiveAuthorityCeiling"] = V::Null;
            }
        }
        judgment["effectiveAuthorityCeiling"] = if statutory {
            json!(Authority::StatutoryText.name())
        } else if caller || justified.is_empty() || judgment["stipulated"] == "true" {
            V::Null
        } else {
            json!(AGGREGATION.name())
        };
        judgment["justifiedBy"] = V::Array(justified);
        Ok(())
    }
}

fn compare(out: &mut V, baseline: &V) {
    let changed = out != baseline;
    out["changedByExploration"] = json!(changed);
    if changed {
        out["strictBaseline"] = baseline.clone();
    }
}

type Kernel<'a> = dyn FnMut(&V) -> Result<V> + 'a;

pub fn evaluate(mut case: V, mode: Mode, query: &mut Kernel) -> Result<V> {
    // A dossier has separate records and a separate dispute. Never pool
    // evidence or propose a slot across their independently grounded scopes.
    if let Some(rows) = case.get("normReviews") {
        ensure!(mode == Mode::Strict, "normReviews requires strict mode");
        for row in array(rows)? {
            prepare(&row["record"], false)?;
        }
        prepare(&case["dispute"], true)?;
        return query(&case);
    }
    prepare(&case, false)?;
    ensure!(
        mode == Mode::Strict || case.get("slotAnalysis").is_none(),
        "slotAnalysis requires strict mode"
    );
    let strict = query(&case)?;
    if strict.get("error").is_some() {
        return Ok(strict);
    }
    if case.get("relations").is_some() {
        return distribution(case, strict, mode, query);
    }
    let mut evidence = Evidence::default();
    // Grounded slots use Lean's qualified names and record-time visibility.
    // No proposal may operate on unqualified evidence pooled across rows.
    if case.get("joint").is_some() {
        case = json!({"slotInputs":strict["jointSlots"],"facts":{}});
    }
    let provenance = evidence.apply(&mut case, &strict, mode)?;
    let mut out = if evidence.applied.is_empty() {
        strict.clone()
    } else {
        query(&case)?
    };
    if out.get("error").is_some() {
        return Ok(out);
    }
    for (id, r) in out["rules"].as_object_mut().context("rules")? {
        if mode == Mode::Exploratory {
            compare(r, &strict["rules"][id]);
        }
        evidence.annotate(r)?;
    }
    for (i, j) in out["judgments"]
        .as_array_mut()
        .context("judgments")?
        .iter_mut()
        .enumerate()
    {
        let baseline = &strict["judgments"][i];
        ensure!(j["key"] == baseline["key"], "judgment key drift");
        if mode == Mode::Exploratory {
            compare(j, baseline);
        }
        evidence.annotate_judgment(j)?;
    }
    if out["sensitivity"] != strict["sensitivity"] {
        out["strictSensitivity"] = strict["sensitivity"].clone();
    }
    out.as_object_mut()
        .context("kernel response")?
        .remove("admittedObservations");
    out.as_object_mut()
        .context("kernel response")?
        .remove("jointSlots");
    out["interpretation"] = provenance;
    Ok(out)
}

fn distribution(mut case: V, strict: V, mode: Mode, query: &mut Kernel) -> Result<V> {
    let mut relations = vec![];
    let mut by_id = BTreeMap::new();
    let mut changed = false;
    for row in case["relations"].as_array_mut().context("relations")? {
        let single = query(row)?;
        let mut evidence = Evidence::default();
        let provenance = evidence.apply(row, &single, mode)?;
        let single = if evidence.applied.is_empty() {
            single
        } else {
            changed = true;
            query(row)?
        };
        if single.get("error").is_some() {
            return Ok(single);
        }
        relations.push(json!({"id":row["id"],"interpretation":provenance}));
        by_id.insert(text(&row["id"])?.to_owned(), (evidence, single));
    }
    let mut out = if changed {
        query(&case)?
    } else {
        strict.clone()
    };
    if out.get("error").is_some() {
        return Ok(out);
    }
    for (field, baseline) in [
        ("allocations", "strictAllocations"),
        ("boundEffects", "strictBoundEffects"),
        ("boundValidities", "strictBoundValidities"),
        ("conflicts", "strictConflicts"),
        ("mutexViolations", "strictMutexViolations"),
    ] {
        if out[field] != strict[field] {
            out[baseline] = strict[field].clone();
        }
    }
    let groups = out["groups"].clone();
    let mark = |effect: &mut V| -> Result<()> {
        let id = text(&effect["relation"])?;
        let rule_id = text(&effect["rule"])?;
        if let Some(rows) = array(&groups)?
            .iter()
            .filter(|g| g["id"] == id)
            .find_map(|g| g["sharedSupport"][rule_id].as_array())
        {
            let mut combined = Evidence::default();
            let mut slots = BTreeSet::new();
            let mut stipulations = vec![];
            for row in rows {
                let (source, _) = by_id
                    .get(text(&row["relation"])?)
                    .context("unknown member")?;
                for dep in array(&row["slotDependencies"])? {
                    let key = text(dep)?;
                    slots.insert(key.to_owned());
                    if let Some(applied) = source.applied.get(key) {
                        combined.applied.insert(*applied);
                    }
                    if source.caller.contains(key) {
                        combined.caller.insert(key.to_owned());
                    }
                }
                for premise in array(&row["stipulationDependencies"])? {
                    if !stipulations.contains(premise) {
                        stipulations.push(premise.clone());
                    }
                }
            }
            let members: Vec<_> = rows.iter().map(|r| &r["relation"]).collect();
            effect["supportContext"] = json!({"kind":"group","relations":members});
            effect["slotDependencies"] = json!(slots);
            effect["stipulationDependencies"] = json!(stipulations);
            return combined.annotate(effect);
        }
        let (evidence, single) = by_id
            .get(text(&effect["relation"])?)
            .context("unknown relation")?;
        let rule = &single["rules"][text(&effect["rule"])?];
        effect["supportContext"] = json!({"kind":"individual","relations":[id]});
        effect["slotDependencies"] = rule["slotDependencies"].clone();
        effect["stipulationDependencies"] = rule["stipulationDependencies"].clone();
        evidence.annotate(effect)
    };
    for key in ["boundEffects", "boundValidities"] {
        for effect in out[key].as_array_mut().context("bound conclusions")? {
            mark(effect)?;
        }
    }
    for pair in out["conflicts"].as_array_mut().context("conflicts")? {
        for effect in pair.as_array_mut().context("conflict pair")? {
            mark(effect)?;
        }
    }
    out["interpretation"] = json!({"mode":mode.name(),"relations":relations});
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn legal_answers_remain_caller_assertions_and_cannot_be_proposed() -> Result<()> {
        let id = housing_lease::Method::ResidenceScorecard.slot();
        let answer =
            json!({"kind":"assessment","value":false,"basis":"scope","reason":"distinct acts"});
        let mut case = json!({"slotInputs":{id:answer},
            "facts":{"workplaceOrSchoolProximity":true,"landlordConcreteResidencePlan":true}});
        prepare(&case, false)?;
        let mut baseline = json!({"legalSlotIds":[id],"rules":{"r":{"slotDependencies":[id]}}});
        let mut caller = Evidence::default();
        let report = caller.apply(&mut case, &baseline, Mode::Exploratory)?;
        assert_eq!(report["suppliedSlots"][0]["assessment"], answer);
        assert!(caller.caller.contains(id));
        let mut path = json!({"slotDependencies":[id],"stipulationDependencies":[]});
        caller.annotate(&mut path)?;
        assert!(path["effectiveAuthorityCeiling"].is_null());

        case["timeline"] = json!({"disclosed":{id:"2026-05-01"}});
        baseline["admittedObservations"] = json!([]);
        let report = Evidence::default().apply(&mut case, &baseline, Mode::Exploratory)?;
        for field in ["suppliedSlots", "callerAssertions", "proposals"] {
            assert_eq!(report[field], json!([]));
        }
        assert_eq!(case["slotInputs"], json!({}));
        Ok(())
    }

    #[test]
    fn proposal_inherits_latest_used_factor_onset() -> Result<()> {
        let mut case = json!({
            "facts":{"workplaceOrSchoolProximity":true, "landlordConcreteResidencePlan":true},
            "timeline":{"evidenceFrom":{"workplaceOrSchoolProximity":"2026-03-01",
                "landlordConcreteResidencePlan":"2026-01-01"}}
        });
        let slot = housing_lease::Method::ResidenceScorecard.slot();
        let baseline = json!({"rules":{"r":{"slotDependencies":[slot]}},
            "admittedObservations":["workplaceOrSchoolProximity","landlordConcreteResidencePlan"]});
        Evidence::default().apply(&mut case, &baseline, Mode::Exploratory)?;
        assert_eq!(case["timeline"]["evidenceFrom"][slot], "2026-03-01");
        Ok(())
    }

    #[test]
    fn support_is_resolved_by_relation_and_rule_across_amounts() -> Result<()> {
        let case = json!({"relations":[
            {"id":"A","facts":{}},
            {"id":"B","facts":{},"slotInputs":{"s":{"kind":"proved","std":"highProbability"}}}
        ]});
        let strict = json!({
            "groups":[
                {"id":"A","amount":"x","sharedSupport":{"first":[]}},
                {"id":"A","amount":"y","sharedSupport":{"second":[
                    {"relation":"B","slotDependencies":["s"],"stipulationDependencies":[]}
                ]}}
            ],
            "boundEffects":[{"relation":"A","rule":"second"}],
            "boundValidities":[], "conflicts":[]
        });
        let mut query = |_: &V| {
            Ok(json!({"rules":{
                "second":{"slotDependencies":[],"stipulationDependencies":[]}
            }}))
        };
        let out = distribution(case, strict, Mode::Strict, &mut query)?;
        assert_eq!(out["boundEffects"][0]["callerSlotDependent"], true);
        assert_eq!(out["boundEffects"][0]["slotDependencies"], json!(["s"]));
        Ok(())
    }
}
