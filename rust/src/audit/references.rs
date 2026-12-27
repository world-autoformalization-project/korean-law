//! Cross-module references in declarations, rule derivations and conflicts.
//! The Lean export already encodes the permitted attacks and candidate grounds.
use super::{declarations, judgments::judgment, links::Views, nonblank, registry::Rule, Index};
use crate::{array, text, V};
use anyhow::{ensure, Context, Result};
use std::collections::{BTreeMap, BTreeSet};

// Keep each marker bound to one precondition in the exported text.
// Lean checks positive occurrence and agreement between producers.
fn marker_count(node: &V, marker: &str) -> usize {
    usize::from(node["op"] == "clause" && node["args"][0] == marker)
        + node["args"].as_array().map_or(0, |args| {
            args.iter().map(|arg| marker_count(arg, marker)).sum()
        })
}

pub(super) fn check_required_clauses(rule: &V, views: &Views) -> Result<()> {
    let Some(items) = rule.get("requiredClauses") else {
        return Ok(());
    };
    let mut seen = Vec::new();
    let conclusions = array(&rule["conclusions"])?;
    for item in array(items)? {
        let key = &item["key"];
        let marker = nonblank(&item["clause"])?;
        judgment(key)?;
        ensure!(
            views.claims(conclusions, key) && !views.claims(&seen, key),
            "unbound or repeated required clause"
        );
        seen.push(key.clone());
        ensure!(
            marker_count(&rule["pre"], marker) == 1 && marker_count(&rule["exc"], marker) == 0,
            "unbound or ambiguous marker"
        );
    }
    Ok(())
}

// The exported key is already canonical. Lean checks correlative positions
// and the scope of every assignment before the dated selection.
pub(super) fn check_norms(rules: &Index, views: &Views) -> Result<()> {
    let mut grounds = BTreeMap::new();
    for rule in rules.values() {
        if let Some(items) = rule.get("norms") {
            let mut seen = BTreeSet::new();
            for n in array(items)? {
                let id = nonblank(&n["id"])?;
                let key = &n["key"];
                judgment(key)?;
                ensure!(seen.insert(id), "duplicate norm {id}");
                let claims = array(&rule["conclusions"])?;
                ensure!(views.claims(claims, key), "undeclared norm conclusion {id}");
                let signature = (key, &rule["rank"], &rule["anchor"], &rule["category"]);
                ensure!(
                    *grounds.entry(id).or_insert(signature) == signature,
                    "inconsistent norm grounds {id}"
                );
            }
        }
    }
    for rule in rules.values() {
        if let Some(items) = rule.get("normPremises") {
            let mut seen = BTreeSet::new();
            for n in array(items)? {
                let id = nonblank(&n["id"])?;
                ensure!(
                    seen.insert(id) && grounds.get(id).is_some_and(|g| g.0 == &n["key"]),
                    "invalid norm premise {id}"
                );
            }
        }
        if let Some(items) = rule.get("adaptedNorms") {
            let id = nonblank(&rule["mutatis"]["derivedRuleId"])?;
            let derived = rules.get(id).context("missing adapted norm producer")?;
            ensure!(&derived["norms"] == items, "wrong adapted norm {id}");
        }
    }
    Ok(())
}

pub(super) fn check_inputs(m: &V, rules: &Index, tables: &Index) -> Result<()> {
    for check in array(&m["inputs"])? {
        if let Some(k) = check.get("tableKey") {
            let table = tables
                .get(text(&k["table"])?)
                .context("missing input table")?;
            nonblank(&k["key"])?;
            ensure!(
                array(&table["rows"])?.iter().all(|row| row["keys"]
                    .as_array()
                    .is_some_and(|keys| keys.iter().any(|pair| pair[0] == k["key"]))),
                "missing table key"
            );
        }
    }
    for mutex in array(&m["mutexes"])? {
        for k in array(&mutex["ruleIds"])? {
            ensure!(rules.contains_key(text(k)?), "broken mutex rule {k}");
        }
    }
    for cap in array(&m["aggregateCaps"])? {
        let basis = cap
            .get("entitlementId")
            .context("missing entitlement key")?;
        if !basis.is_null() {
            ensure!(
                rules.contains_key(nonblank(basis)?),
                "unbound aggregate entitlement"
            );
        }
        let amount = nonblank(&cap["amountKey"])?;
        let limit = nonblank(&cap["capKey"])?;
        ensure!(
            rules
                .values()
                .any(|r| !r["outputs"][amount].is_null() && !r["outputs"][limit].is_null()),
            "unbound aggregate cap outputs"
        );
    }
    Ok(())
}

fn check_derivation(rule: &Rule, rules: &Index, adapted: bool) -> Result<()> {
    let r = rule.raw;
    let id = rule.id;
    ensure!(
        r.get("adaptationContext").is_some() == adapted,
        "missing or orphan adaptation context {id}"
    );
    if !r["derivedFrom"].is_null() && !adapted {
        let base = rules
            .get(text(&r["derivedFrom"])?)
            .context("unbound revision base")?;
        let refs = array(&r["references"])?;
        ensure!(
            base["id"] != r["id"]
                && base["source"] == r["source"]
                && refs.contains(&base["id"])
                && rule
                    .uses
                    .named_support()
                    .any(|target| refs.iter().any(|v| v == target)),
            "orphan revision {id}"
        );
    }
    if !r["mutatis"].is_null() {
        let spec = &r["mutatis"];
        let target = rules
            .get(text(&spec["targetRuleId"])?)
            .context("mutatis target")?;
        let child = rules
            .get(text(&spec["derivedRuleId"])?)
            .context("mutatis child")?;
        declarations::check_adaptation(r, target, child)?;
        ensure!(
            target["mutatis"].is_null()
                && target["derivedFrom"].is_null()
                && child["derivedFrom"] == target["id"]
                && child["source"] == r["source"]
                && array(&target["overrides"])?.len() == array(&child["overrides"])?.len()
                && (if array(&target["overrides"])?.is_empty() {
                    spec["newOverrideTarget"].is_null()
                } else {
                    rules.contains_key(nonblank(&spec["newOverrideTarget"])?)
                })
                && array(&child["overrides"])?
                    .iter()
                    .all(|e| e["target"] == spec["newOverrideTarget"]),
            "invalid derivation {id}"
        );
    }
    Ok(())
}

fn check_delegation(id: &str, r: &V, rules: &Index) -> Result<()> {
    if !r["delegation"].is_null()
        || matches!(text(&r["rank"])?, "presidentialDecree" | "ministerialRule")
    {
        let d = &r["delegation"];
        let p = rules
            .get(text(&d["parentId"])?)
            .context("missing delegation")?;
        ensure!(
            array(&p["authorizes"])?.contains(&d["subject"])
                && !text(&d["scope"])?.trim().is_empty()
                && !text(&d["subject"])?.trim().is_empty(),
            "invalid delegation {id}"
        );
    }
    Ok(())
}

fn check_conflicts(id: &str, r: &V, rules: &Index) -> Result<()> {
    for k in array(&r["conflicts"])? {
        let other = rules.get(text(k)?).context("missing conflict target")?;
        ensure!(
            array(&other["conflicts"])?.contains(&r["id"]),
            "asymmetric conflict {id}"
        );
        let overrides = |a: &V, b: &V| -> Result<bool> {
            Ok(array(&a["overrides"])?
                .iter()
                .any(|e| e["target"] == b["id"]))
        };
        ensure!(
            overrides(r, other)? || overrides(other, r)?,
            "unresolved conflict {id}"
        );
    }
    Ok(())
}

pub(super) fn check_rule(rule: &Rule, rules: &Index, adapted: bool) -> Result<()> {
    let id = rule.id;
    let r = rule.raw;
    check_derivation(rule, rules, adapted)?;
    for k in array(&r["references"])? {
        ensure!(rules.contains_key(text(k)?), "broken reference {id} {k}")
    }
    for e in array(&r["overrides"])? {
        // Lean checks Edge.permitted before exporting this registry.
        // Check the reference and the encoded tags at the JSON boundary.
        rules.get(text(&e["target"])?).context("override target")?;
        ensure!(
            matches!(text(&e["kind"])?, "invalidate" | "exclude")
                && matches!(
                    text(&e["reason"])?,
                    "lexSuperior"
                        | "lexSpecialis"
                        | "lexPosterior"
                        | "mandatoryProvision"
                        | "notwithstandingClause"
                ),
            "invalid override {id}"
        );
    }
    check_delegation(id, r, rules)?;
    check_conflicts(id, r, rules)
}

#[cfg(test)]
mod tests {
    use super::super::{
        expression::{check_nodes, render},
        occurrences::Occurrences,
    };
    use super::*;
    use serde_json::json;
    #[test]
    fn position_edges_bind_both_parties_and_the_complete_action() {
        let key = json!({"op":"position","args":[{"kind":"claim","actor":"a","counterparty":"b",
            "action":"return","polarity":"do","qualifiers":[["asset","one"]]}]});
        let mut other = key.clone();
        other["args"][0]["kind"] = json!("duty");
        other["args"][0]["actor"] = json!("b");
        other["args"][0]["counterparty"] = json!("a");
        let mut privilege = key.clone();
        privilege["args"][0]["kind"] = json!("privilege");
        let mut no_right = other.clone();
        no_right["args"][0]["kind"] = json!("noRight");
        no_right["args"][0]["polarity"] = json!("refrain");
        let pairs = json!([[key, other], [privilege, no_right]]);
        let views = Views::parse(&pairs).unwrap();
        let valid = |key: &V, c: &V| {
            let r = json!({"conclusions":[c],"norms":[{"id":"n","key":key}]});
            let rules = Index::from([("producer", &r)]);
            let edge = json!({"op":"supportedBy","args":["producer",key]});
            let norm = check_norms(&rules, &views).is_ok();
            assert_eq!(
                norm,
                check_nodes(&edge, &rules, &Index::new(), &views).is_ok()
            );
            norm
        };
        assert!(valid(&key, &other));
        for field in [
            "actor",
            "counterparty",
            "action",
            "polarity",
            "kind",
            "qualifiers",
            "scopes",
        ] {
            let mut wrong = other.clone();
            wrong["args"][0][field] = json!("different");
            assert!(!valid(&key, &wrong));
        }
        other["args"][0]["kind"] = json!("noRight");
        assert!(!valid(&privilege, &other));
        other["args"][0]["polarity"] = json!("refrain");
        assert!(valid(&privilege, &other));
    }

    #[test]
    fn required_clause_binds_the_specific_conclusion_and_one_marker() {
        let key = json!({"op":"institution","args":["proved",["act"]]});
        let pre = json!({"op":"clause","args":["proof",{"op":"slot","args":["s","facts","A","beyondReasonableDoubt"]}]});
        let mut r = json!({"conclusions":[key],"pre":pre,
            "requiredClauses":[{"key":key,"clause":"proof"}]});
        let check = |r: &V| check_required_clauses(r, &Views::default());
        assert!(check(&r).is_ok());
        r["exc"] = pre;
        assert!(check(&r).is_err());
        r["exc"] = V::Null;
        r["requiredClauses"][0]["clause"] = json!("missing");
        assert!(check(&r).is_err());
        r["requiredClauses"][0]["clause"] = json!("proof");
        r["requiredClauses"][0]["key"]["args"][1][0] = json!("other");
        assert!(check(&r).is_err());
    }

    #[test]
    fn norm_assignments_bind_a_conclusion_and_preserve_rank() {
        let key = json!({"op":"institution","args":["issued",["office"]]});
        let n = json!({"id":"issuance","key":key});
        let a = json!({"norms":[n],"conclusions":[key],"rank":"statute"});
        let mut b = json!({"normPremises":[n]});
        let check = |b: &V| check_norms(&Index::from([("a", &a), ("b", b)]), &Views::default());
        assert!(check(&b).is_ok());
        b["normPremises"][0]["key"]["args"][1][0] = json!("other");
        assert!(check(&b).is_err());
        let mut other = a.clone();
        other["rank"] = json!("constitution");
        assert!(check(&other).is_err());
        other = a.clone();
        other["conclusions"] = json!([]);
        assert!(check(&other).is_err());
    }

    #[test]
    fn support_edges_preserve_the_producer_and_event_reference() {
        let claim = json!({"op":"institution","args":["issued",["office"]]});
        let producer = json!({"conclusions":[claim]});
        let rules = Index::from([("source", &producer)]);
        let mut rule = json!({"pre":{"op":"and","args":[{"op":"normValid","args":["source"]},
            {"op":"supportedBy","args":["source",claim]}]}});
        check_nodes(&rule, &rules, &Index::new(), &Views::default()).unwrap();
        rule["validityUses"] = json!(["source"]);
        rule["judgmentLinks"] = json!([{"kind":"supportedBy","producers":["source"],"key":claim,"site":"/pre/args/1","negative":false,"stipulable":false}]);
        assert_eq!(Occurrences::parse(&rule).unwrap().edges().len(), 2);
        assert!(render(&rule["pre"]).unwrap().contains("issued"));
        rule["pre"]["args"][1]["args"][1]["args"][0] = json!("revoked");
        assert!(check_nodes(&rule, &rules, &Index::new(), &Views::default()).is_err());
    }
}
