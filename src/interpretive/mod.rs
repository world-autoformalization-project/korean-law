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

/// Only a failure-of-proof report can name a reported burden bearer.
/// Both the public explanation and the submitted slot use the same payload.
enum ProofProposal {
    Proved,
    Disproved,
    Unproven(&'static str),
}

impl ProofProposal {
    fn into_report(self) -> V {
        let kind = match self {
            Self::Proved => "proved",
            Self::Disproved => "disproved",
            Self::Unproven(_) => "unproven",
        };
        let mut report = json!({"kind":kind,"std":"highProbability"});
        if let Self::Unproven(bearer) = self {
            report["burdenBearer"] = json!(bearer);
        }
        report
    }
}

struct Proposal {
    method: housing_lease::Method,
    factor_authority: Authority,
    factors: V,
    evaluated: Vec<V>,
    reference: &'static str,
    warning: &'static str,
    evidence: ProofProposal,
}

const AGGREGATION: Authority = Authority::ExperimentalHeuristic;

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
        // Lean selects actual proof reads, including historical dependencies.
        // A missing allowlist cannot authorize a proposal in any mode.
        let available = array(&baseline["proofSlotIds"])?
            .iter()
            .map(text)
            .collect::<Result<BTreeSet<_>>>()?;
        let suggestions = housing_lease::proposals(&case["facts"], &available);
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
        // An optional method cannot veto a legal assessment. Only an
        // actionable request to apply that method needs valid factors.
        let mut invalid = vec![];
        for issue in suggestions.invalid {
            let candidates: Vec<_> = issue.candidates.iter().map(|m| m.slot()).collect();
            let blocked = candidates.iter().all(|id| slots.contains_key(*id));
            ensure!(
                blocked || !mode.admits(AGGREGATION),
                "expected {} factor {}",
                issue.expected,
                issue.name
            );
            invalid.push(json!({"name":issue.name, "expected":issue.expected,
                "candidateSlots":candidates, "callerSpecified":blocked}));
        }
        let mut decisions = vec![];
        let mut downgraded = vec![];
        for p in suggestions.ready {
            let id = p.method.slot();
            let report = p.evidence.into_report();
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
                slots.insert(id.into(), report.clone());
                "applied"
            } else {
                downgraded.push(id);
                "withheldByMode"
            };
            decisions.push(json!({"id":id,"status":status,"method":p.method.name(),"aggregationMethod":p.method.name(),
                "sourceTier":SourceTier::PluginInternal.name(),"factorAuthority":p.factor_authority.name(),
                "aggregationAuthority":AGGREGATION.name(),"effectiveAuthority":authority.name(),
                "reference":p.reference,"factors":p.factors,"evaluatedFactors":p.evaluated,
                "heuristicWarning":p.warning,"evidence":report}));
        }
        for (id, date) in origins {
            case["timeline"]["evidenceFrom"][id] = date;
        }
        let mut report = json!({"mode":mode.name(),"callerAssertions":self.caller,"suppliedSlots":supplied,
            "proposalAuthority":AGGREGATION.name(),"sourceTier":SourceTier::PluginInternal.name(),
            "proposals":decisions,"applied":self.applied,"downgradedSlotIds":downgraded});
        if !invalid.is_empty() {
            report["invalidFactors"] = V::Array(invalid);
        }
        Ok(report)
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

/// Private record data read by the adapter. The same list controls both
/// baseline comparison and final publication.
const ADAPTER_FIELDS: [&str; 4] = [
    "admittedObservations",
    "jointSlots",
    "proofSlotIds",
    "relationSupport",
];

/// Compare whole Lean projections before adding any Rust annotations.
/// A transition's shared state can change without a change to this rule's
/// support. Neither membership nor the reason for a change is inferred here.
fn preserve_projections(out: &mut V, strict: &V) -> Result<()> {
    let before = strict.as_object().context("strict kernel response")?;
    let after = out.as_object_mut().context("kernel response")?;
    let mut changes = Vec::new();
    for key in before
        .keys()
        .chain(after.keys().filter(|k| !before.contains_key(*k)))
    {
        // Rules and judgments keep the per-entry strictBaseline contract.
        if matches!(key.as_str(), "rules" | "judgments")
            || ADAPTER_FIELDS.contains(&key.as_str())
            || before.get(key) == after.get(key)
        {
            continue;
        }
        let mut chars = key.chars();
        let first = chars.next().context("empty kernel projection name")?;
        let label = format!("strict{}{}", first.to_ascii_uppercase(), chars.as_str());
        changes.push((key.clone(), label));
    }
    for (key, label) in changes {
        ensure!(
            !after.contains_key(&label),
            "duplicate strict projection {label}"
        );
        after.insert(label, before.get(&key).cloned().unwrap_or(V::Null));
    }
    Ok(())
}

type Kernel<'a> = dyn FnMut(&V) -> Result<V> + 'a;

pub fn evaluate(case: V, mode: Mode, query: &mut Kernel) -> Result<V> {
    let mut result = run(case, mode, query)?;
    publish(&mut result)?;
    Ok(result)
}

fn publish(result: &mut V) -> Result<()> {
    let fields = result.as_object_mut().context("kernel response")?;
    for key in ADAPTER_FIELDS {
        fields.remove(key);
    }
    // Descend only into complete evaluation responses. Filtering every
    // object would corrupt legitimate rule IDs and user-supplied names.
    for field in ["dispute", "strictBaseline"] {
        if let Some(nested) = fields.get_mut(field) {
            publish(nested)?;
        }
    }
    Ok(())
}

fn run(case: V, mode: Mode, query: &mut Kernel) -> Result<V> {
    // A dossier has separate records and a separate dispute. Never pool
    // evidence or propose a slot across their independently grounded scopes.
    if case.get("normReviews").is_some() {
        ensure!(mode == Mode::Strict, "normReviews requires strict mode");
        return query(&case);
    }
    ensure!(
        mode == Mode::Strict || case.get("slotAnalysis").is_none(),
        "slotAnalysis requires strict mode"
    );
    let strict = query(&case)?;
    if let Some(error) = strict.get("error") {
        return Ok(json!({"error":error}));
    }
    if mode != Mode::Exploratory {
        return project(case, &strict, mode, query);
    }
    // An optional proposal can fail while constructing evidence, replaying
    // the case or checking the response. Keep the original successful run.
    let error = match project(case.clone(), &strict, mode, query) {
        Ok(result) => match result.get("error") {
            None => return Ok(result),
            Some(message) => message.clone(),
        },
        Err(reason) => V::String(reason.to_string()),
    };
    // Reuse the public strict projection so no private kernel fields, partial
    // proposals or exploratory annotations escape through the error branch.
    let baseline = project(case, &strict, Mode::Strict, &mut |_| {
        anyhow::bail!("unexpected replay during strict projection")
    })?;
    let mut failed = json!({"error":error});
    failed["strictBaseline"] = baseline;
    Ok(failed)
}

fn project(mut case: V, strict: &V, mode: Mode, query: &mut Kernel) -> Result<V> {
    if case.get("relations").is_some() {
        return distribution(case, strict, mode, query);
    }
    let mut evidence = Evidence::default();
    // Grounded slots use Lean's qualified names and record-time visibility.
    // No proposal may operate on unqualified evidence pooled across rows.
    if case.get("joint").is_some() {
        case = json!({"slotInputs":strict["jointSlots"],"facts":{}});
    }
    let provenance = evidence.apply(&mut case, strict, mode)?;
    let mut out = if evidence.applied.is_empty() {
        strict.clone()
    } else {
        query(&case)?
    };
    if out.get("error").is_some() {
        return Ok(out);
    }
    if !evidence.applied.is_empty() {
        preserve_projections(&mut out, strict)?;
        let rules = strict["rules"].as_object().context("strict rules")?;
        let current = out["rules"].as_object().context("rules")?;
        ensure!(rules.keys().eq(current.keys()), "rule key drift");
        ensure!(
            array(&strict["judgments"])?.len() == array(&out["judgments"])?.len(),
            "judgment key drift"
        );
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
    out["interpretation"] = provenance;
    Ok(out)
}

// Membership, selected paths and dependencies belong to the original Lean
// evaluation. Resolve each slot against its own member before combining it.
fn annotate_bound(effect: &mut V, by_id: &BTreeMap<String, Evidence>) -> Result<()> {
    let support = &effect["support"];
    let rows = array(&support["records"])?;
    let kind = text(&support["kind"])?;
    ensure!(
        !rows.is_empty()
            && rows[0]["relation"] == effect["relation"]
            && (kind == "group" || (kind == "individual" && rows.len() == 1)),
        "invalid bound support"
    );
    let mut combined = Evidence::default();
    let mut slots = BTreeSet::new();
    let mut stipulations = vec![];
    for row in rows {
        let source = by_id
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
    effect["supportContext"] = json!({"kind":kind,"relations":members});
    effect["slotDependencies"] = json!(slots);
    effect["stipulationDependencies"] = json!(stipulations);
    combined.annotate(effect)
}

fn distribution(mut case: V, strict: &V, mode: Mode, query: &mut Kernel) -> Result<V> {
    let mut relations = vec![];
    let mut by_id = BTreeMap::new();
    let mut changed = false;
    let rows = case["relations"].as_array_mut().context("relations")?;
    let records = array(&strict["relationSupport"])?;
    ensure!(records.len() == rows.len(), "missing relation records");
    for (row, record) in rows.iter_mut().zip(records) {
        let id = text(&row["id"])?.to_owned();
        ensure!(record["id"] == id, "misplaced relation support");
        let mut evidence = Evidence::default();
        let provenance = evidence.apply(row, record, mode)?;
        changed |= !evidence.applied.is_empty();
        relations.push(json!({"id":row["id"],"interpretation":provenance}));
        by_id.insert(id, evidence);
    }
    let mut out = if changed {
        query(&case)?
    } else {
        strict.clone()
    };
    if out.get("error").is_some() {
        return Ok(out);
    }
    if changed {
        preserve_projections(&mut out, strict)?;
    }
    for key in ["boundEffects", "boundFindings", "boundValidities"] {
        for effect in out[key].as_array_mut().context("bound conclusions")? {
            annotate_bound(effect, &by_id)?;
        }
    }
    for pair in out["conflicts"].as_array_mut().context("conflicts")? {
        for effect in pair.as_array_mut().context("conflict pair")? {
            annotate_bound(effect, &by_id)?;
        }
    }
    out["interpretation"] = json!({"mode":mode.name(),"relations":relations});
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn publication_filters_only_evaluation_boundaries() -> Result<()> {
        let mut report = json!({"normReviews":[{"id":"proofSlotIds"}],
            "dispute":{"rules":{"jointSlots":{"primarySupport":"true"}},
                       "legalSlotIds":["relationSupport"]}});
        for key in ADAPTER_FIELDS {
            report[key] = json!(["private"]);
            report["dispute"][key] = json!(["private"]);
        }
        let output = evaluate(json!({"normReviews":[]}), Mode::Strict, &mut |_| {
            Ok(report.clone())
        })?;
        for key in ADAPTER_FIELDS {
            assert!(output.get(key).is_none() && output["dispute"].get(key).is_none());
        }
        assert_eq!(output["normReviews"], report["normReviews"]);
        assert_eq!(output["dispute"]["rules"], report["dispute"]["rules"]);
        assert_eq!(
            output["dispute"]["legalSlotIds"],
            report["dispute"]["legalSlotIds"]
        );
        Ok(())
    }

    #[test]
    fn failed_exploration_never_replays_or_exposes_the_original_kernel_response() -> Result<()> {
        let slot = housing_lease::Method::ResidenceScorecard.slot();
        let case = json!({"facts":{"landlordConcreteResidencePlan":true}});
        let strict = json!({"proofSlotIds":[slot],"admittedObservations":["private"],
            "jointSlots":{"private":1},"rules":{},"judgments":[],"transitions":[{"state":"false"}]});
        let expected = evaluate(case.clone(), Mode::Strict, &mut |_| Ok(strict.clone()))?;
        for field in ["proofSlotIds", "admittedObservations", "jointSlots"] {
            assert!(expected.get(field).is_none());
        }
        for problem in ["kernel", "transport", "drift"] {
            let mut calls = 0;
            let out = evaluate(case.clone(), Mode::Exploratory, &mut |_| {
                calls += 1;
                if calls == 1 {
                    return Ok(strict.clone());
                }
                match problem {
                    "kernel" => Ok(json!({"error":"rejected","proofSlotIds":[slot]})),
                    "transport" => anyhow::bail!("no response"),
                    _ => Ok(json!({"rules":{"new":{}},"judgments":[]})),
                }
            })?;
            assert_eq!(calls, 2);
            assert!(out["error"].is_string());
            assert_eq!(out["strictBaseline"], expected);
            assert_eq!(out.as_object().unwrap().len(), 2);
        }
        let invalid = evaluate(case, Mode::Exploratory, &mut |_| {
            Ok(json!({"error":"invalid record","proofSlotIds":[slot]}))
        })?;
        assert_eq!(invalid, json!({"error":"invalid record"}));
        Ok(())
    }

    #[test]
    fn compare_raw_projections_without_losing_removed_or_optional_results() -> Result<()> {
        let strict = json!({
            "rules":{"rule": 1}, "judgments":[1], "proofSlotIds":["private"],
            "jointSlots":{}, "relationSupport":[{}], "admittedObservations":["private"],
            "transitions":[{"state":"unknown"}],
            "obligations":[{"layers":{"pleadingClosure":{"created":"true"}}}],
            "normativeConflicts":[{"sameScope":"true"}],
            "norms":[{"supported":"true"}], "sensitivity":null, "supportGaps":[1]
        });
        let mut out = json!({
            "rules":{}, "judgments":[], "transitions":[{"state":"unknown"}],
            "obligations":[{"layers":{"pleadingClosure":{"created":"false"}}}],
            "normativeConflicts":[], "sensitivity":{"current":"false"},
            "supportGaps":[1], "coverageGaps":[2]
        });
        preserve_projections(&mut out, &strict)?;
        assert_eq!(
            out["strictObligations"][0]["layers"]["pleadingClosure"]["created"],
            "true"
        );
        assert_eq!(out["strictNormativeConflicts"][0]["sameScope"], "true");
        assert_eq!(out["strictNorms"][0]["supported"], "true");
        assert_eq!(out.get("strictSensitivity"), Some(&V::Null));
        assert_eq!(out.get("strictCoverageGaps"), Some(&V::Null));
        assert_eq!(
            out.as_object()
                .unwrap()
                .keys()
                .filter(|k| k.starts_with("strict"))
                .count(),
            5
        );
        Ok(())
    }

    #[test]
    fn legal_answers_remain_caller_assertions_and_cannot_be_proposed() -> Result<()> {
        let id = housing_lease::Method::ResidenceScorecard.slot();
        let answer =
            json!({"kind":"assessment","value":false,"basis":"scope","reason":"distinct acts"});
        let mut case = json!({"slotInputs":{id:answer},
            "facts":{"workplaceOrSchoolProximity":true,"landlordConcreteResidencePlan":true}});
        let mut baseline = json!({"proofSlotIds":[],"legalSlotIds":[id]});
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
        let baseline = json!({"proofSlotIds":[slot],
            "admittedObservations":["workplaceOrSchoolProximity","landlordConcreteResidencePlan"]});
        Evidence::default().apply(&mut case, &baseline, Mode::Exploratory)?;
        assert_eq!(case["timeline"]["evidenceFrom"][slot], "2026-03-01");
        Ok(())
    }

    #[test]
    fn bound_support_uses_lean_membership_without_replaying_individual_rows() -> Result<()> {
        let case = json!({"relations":[
            {"id":"A","facts":{}},
            {"id":"B","facts":{},"slotInputs":{"s":{"kind":"proved","std":"highProbability"}}}
        ]});
        let record = |id: &str, slots: Vec<&str>| json!({"relation":id,"slotDependencies":slots,"stipulationDependencies":[]});
        let effect = |rule: &str, a: Vec<&str>, b: Vec<&str>| {
            json!({"relation":"A","rule":rule,"support":{"kind":"group",
                "records":[record("A",a),record("B",b)]}})
        };
        let first = effect("first", vec!["s"], vec![]);
        let second = effect("second", vec![], vec!["s"]);
        let strict = json!({
            "relationSupport":[{"id":"A","proofSlotIds":[]},{"id":"B","proofSlotIds":["s"]}],
            "boundEffects":[second], "boundFindings":[first],
            "boundValidities":[], "conflicts":[[first,second]]
        });
        let mut query = |_: &V| panic!("strict distribution cannot query another case");
        let out = distribution(case, &strict, Mode::Strict, &mut query)?;
        assert_eq!(out["boundEffects"][0]["callerSlotDependent"], true);
        assert_eq!(out["boundEffects"][0]["slotDependencies"], json!(["s"]));
        assert_eq!(out["boundFindings"][0]["callerSlotDependent"], false);
        assert_eq!(out["conflicts"][0][0], out["boundFindings"][0]);
        assert_eq!(out["conflicts"][0][1], out["boundEffects"][0]);
        Ok(())
    }

    #[test]
    fn exploration_resubmits_only_the_complete_distribution_and_preserves_removed_findings(
    ) -> Result<()> {
        let slot = housing_lease::Method::ResidenceScorecard.slot();
        let case = json!({"relations":[
            {"id":"A","facts":{"landlordConcreteResidencePlan":true}},
            {"id":"B","facts":{"landlordConcreteResidencePlan":true}}
        ]});
        let strict = json!({
            "relationSupport":[{"id":"A","proofSlotIds":[slot]},{"id":"B","proofSlotIds":[]}],
            "boundEffects":[], "boundFindings":[{"relation":"A","rule":"first"}],
            "boundValidities":[], "conflicts":[]
        });
        let mut calls = 0;
        let mut query = |request: &V| {
            calls += 1;
            assert_eq!(
                request["relations"][0]["slotInputs"][slot]["kind"],
                "unproven"
            );
            assert_eq!(request["relations"][1]["slotInputs"], json!({}));
            Ok(json!({"boundEffects":[],"boundFindings":[],"boundValidities":[],"conflicts":[]}))
        };
        let out = distribution(case, &strict, Mode::Exploratory, &mut query)?;
        assert_eq!(calls, 1);
        assert_eq!(out["strictBoundFindings"][0]["rule"], "first");
        Ok(())
    }
}
