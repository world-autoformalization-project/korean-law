//! Check the public identities emitted by Lean, then let every adapter read
//! the same declared occurrences. Pairing a claim with a duty, including
//! the correct action polarity, belongs to Judgment.views in the kernel.
use super::{judgment, nonblank, Index};
use crate::{array, text, V};
use anyhow::{ensure, Context, Result};
use std::collections::{BTreeMap, BTreeSet, HashMap};

#[derive(Default)]
pub(super) struct Views<'a>(HashMap<&'a V, &'a V>);

impl<'a> Views<'a> {
    pub(super) fn parse(rows: &'a V) -> Result<Self> {
        let mut index = HashMap::new();
        for row in array(rows)? {
            let pair = array(row)?;
            ensure!(pair.len() == 2, "invalid position class");
            for k in pair {
                judgment(k)?;
                ensure!(
                    k["op"] == "position" && index.insert(k, &pair[0]).is_none(),
                    "ambiguous position class"
                );
            }
        }
        Ok(Self(index))
    }

    fn key<'b>(&'b self, value: &'b V) -> Option<&'b V> {
        if value["op"] == "position" {
            self.0.get(value).copied()
        } else {
            Some(value)
        }
    }

    pub(super) fn claims(&self, claims: &[V], query: &V) -> bool {
        self.key(query)
            .is_some_and(|k| claims.iter().any(|c| self.key(c) == Some(k)))
    }

    pub(super) fn check(&self, rules: &Index, modules: &[V]) -> Result<()> {
        let mut producers: BTreeMap<String, BTreeSet<&str>> = BTreeMap::new();
        let mut allowed = BTreeSet::new();
        for m in modules {
            for k in array(&m["stipulable"])? {
                allowed.insert(
                    self.key(k)
                        .context("unknown stipulable position")?
                        .to_string(),
                );
            }
        }
        for (id, r) in rules {
            for c in array(&r["conclusions"])? {
                let key = self.key(c).context("position outside declared classes")?;
                producers.entry(key.to_string()).or_default().insert(id);
            }
        }
        ensure!(
            self.0
                .values()
                .all(|k| producers.contains_key(&k.to_string())),
            "orphan position class"
        );
        for (id, r) in rules {
            let mut sites = Sites::default();
            sites.visit(&r["pre"], "/pre".into(), false);
            sites.visit(&r["exc"], "/exc".into(), true);
            for (i, key) in array(&r["rebuts"])?.iter().enumerate() {
                sites
                    .reads
                    .insert(format!("/rebuts/{i}"), ("rebuts", key, true));
            }
            let declared: Vec<_> = list(r, "validityUses")?
                .iter()
                .map(text)
                .collect::<Result<_>>()?;
            ensure!(
                declared.len() == sites.validity.len()
                    && declared.into_iter().collect::<BTreeSet<_>>() == sites.validity,
                "mismatched validity uses at {id}"
            );
            for link in list(r, "judgmentLinks")? {
                let path = nonblank(&link["site"])?;
                let (kind, raw, negative) = sites
                    .reads
                    .remove(path)
                    .with_context(|| format!("unbound or duplicate judgment site {id}{path}"))?;
                let key = self.key(raw).context("unbound position use")?;
                let token = key.to_string();
                let private = kind == "supportedBy";
                ensure!(
                    link["kind"] == kind
                        && &link["key"] == key
                        && link["negative"] == negative
                        && link["stipulable"] == (!private && allowed.contains(&token)),
                    "judgment occurrence drift at {id}{path}"
                );
                let candidates = array(&link["producers"])?;
                if private {
                    ensure!(
                        candidates.len() == 1
                            && candidates[0] == r.pointer(path).context("site")?["args"][0],
                        "wrong named producer at {id}{path}"
                    );
                } else {
                    let given = candidates
                        .iter()
                        .map(text)
                        .collect::<Result<BTreeSet<_>>>()?;
                    let expected = producers.get(&token);
                    ensure!(
                        given.len() == candidates.len()
                            && expected.map_or_else(|| given.is_empty(), |s| s == &given),
                        "producer drift at {id}{path}"
                    );
                }
            }
            ensure!(
                sites.reads.is_empty(),
                "omitted judgment occurrence at {id}"
            );
        }
        Ok(())
    }
}

fn list<'a>(r: &'a V, name: &str) -> Result<&'a [V]> {
    match r.get(name) {
        Some(v) => Ok(array(v)?),
        None => Ok(&[]),
    }
}

/// Independent cross-check of sites in the exported AST. This walker
/// validates the data. It never supplies edges to the graph.
#[derive(Default)]
struct Sites<'a> {
    reads: BTreeMap<String, (&'static str, &'a V, bool)>,
    validity: BTreeSet<&'a str>,
}

impl<'a> Sites<'a> {
    fn visit(&mut self, node: &'a V, path: String, negative: bool) {
        match node["op"].as_str() {
            Some("supportedBy") => {
                self.reads
                    .insert(path, ("supportedBy", &node["args"][1], negative));
            }
            Some("judgment") => {
                self.reads
                    .insert(path, ("readsJudgment", &node["args"][0], negative));
            }
            Some("normValid") => {
                if let Some(id) = node["args"][0].as_str() {
                    self.validity.insert(id);
                }
            }
            _ => {
                if let Some(args) = node["args"].as_array() {
                    for (i, arg) in args
                        .iter()
                        .enumerate()
                        .filter(|(_, a)| a.get("op").is_some())
                    {
                        self.visit(
                            arg,
                            format!("{path}/args/{i}"),
                            negative ^ (node["op"] == "not"),
                        );
                    }
                }
            }
        }
    }
}

pub(crate) fn condition_dependencies(rule: &V) -> Result<BTreeSet<(&str, &str)>> {
    let mut edges = BTreeSet::new();
    for target in list(rule, "validityUses")? {
        edges.insert(("normValid", text(target)?));
    }
    for link in list(rule, "judgmentLinks")? {
        if link["kind"] == "supportedBy" {
            let [target] = array(&link["producers"])?.as_slice() else {
                anyhow::bail!("missing named producer")
            };
            edges.insert(("supportedBy", text(target)?));
        }
    }
    Ok(edges)
}
