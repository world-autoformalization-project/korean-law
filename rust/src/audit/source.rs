//! Bind a module's source records to the exact rules, trace paths and table dates.
//! All bytes and values are supplied by the caller.
use super::{date, declarations, nonblank, registry::Rule};
use crate::{array, digest::digest, text, V};
use anyhow::{ensure, Context, Result};
use std::collections::{BTreeMap, BTreeSet};

pub(super) struct Source<'a> {
    pub(super) record: &'a V,
    pub(super) body: &'a str,
    pub(super) id: &'a str,
}

pub(super) struct Trace<'a> {
    pub(super) phrase: &'a str,
    pub(super) path: &'a str,
    pub(super) target: &'a V,
}

impl<'a> Source<'a> {
    fn parse(m: &V, src: &'a V) -> Result<Self> {
        let id = nonblank(&src["id"])?;
        let title = nonblank(&src["statuteTitle"])?;
        let module_title = text(&m["title"])?;
        ensure!(
            module_title == title
                || module_title
                    .strip_prefix(title)
                    .is_some_and(|suffix| suffix.starts_with(" (")),
            "wrong statute title {id}"
        );
        let start = date(&src["effectiveFrom"])?;
        let end = src.get("effectiveTo").context("missing effectiveTo")?;
        ensure!(
            end.is_null() || start < date(end)?,
            "inverted source interval {id}"
        );
        ensure!(
            src.as_object().context("source")?.len() == 9
                && id.len() >= 2
                && id.chars().all(|c| c.is_ascii_uppercase()
                    || c.is_ascii_digit()
                    || matches!(c, '_' | '-'))
                && nonblank(&src["statuteId"])?.len() >= 3,
            "invalid source metadata {id}"
        );
        nonblank(&src["articlePath"])?;
        nonblank(&src["rank"])?;
        let body = text(&src["verbatimText"])?;
        let digest = digest(body);
        ensure!(
            src["verbatimHash"] == digest
                && src["statuteId"] == m["statuteId"]
                && !body.trim().is_empty(),
            "source drift {}",
            src["id"]
        );
        Ok(Self {
            record: src,
            body,
            id,
        })
    }

    pub(super) fn trace<'t>(&self, rule: &Rule<'t>, links: &'t V) -> Result<Vec<Trace<'t>>> {
        let id = rule.id;
        let r = rule.raw;
        let items = array(&links[id]).with_context(|| format!("{id} missing trace"))?;
        ensure!(!items.is_empty(), "empty trace {id}");
        let mut trace = Vec::new();
        for link in items {
            let phrase = text(&link["phrase"])?;
            let path = text(&link["path"])?;
            let target = r.pointer(path).context("invalid trace path")?;
            ensure!(
                !phrase.trim().is_empty()
                    && declarations::traceable(path.split('/').nth(1).context("trace root")?)?
                    && self.body.contains(phrase)
                    && !target.is_null()
                    && target == &link["expected"],
                "review required at {id}{path} for {phrase}"
            );
            trace.push(Trace {
                phrase,
                path,
                target,
            });
        }
        Ok(trace)
    }
}

pub(super) struct Sources<'a> {
    records: BTreeMap<&'a str, Source<'a>>,
    mapped: BTreeSet<&'a str>,
}

impl<'a> Sources<'a> {
    pub(super) fn parse(m: &V, sources: &'a V) -> Result<Self> {
        let mut records = BTreeMap::new();
        for record in array(sources)? {
            let src = Source::parse(m, record)?;
            ensure!(records.insert(src.id, src).is_none(), "duplicate source");
        }
        Ok(Self {
            records,
            mapped: BTreeSet::new(),
        })
    }

    pub(super) fn bind(&mut self, rule: &Rule) -> Result<&Source<'a>> {
        let r = rule.raw;
        let source = self
            .records
            .get(text(&r["source"])?)
            .context("unbound rule")?;
        let src = source.record;
        for (a, b) in [
            ("rank", "rank"),
            ("article", "articlePath"),
            ("from", "effectiveFrom"),
            ("to", "effectiveTo"),
            ("sha256", "verbatimHash"),
        ] {
            ensure!(r[a] == src[b], "{} differs in {a}", r["id"]);
        }
        self.mapped.insert(source.id);
        Ok(source)
    }

    pub(super) fn finish(self, tables: &V) -> Result<()> {
        ensure!(self.mapped.len() == self.records.len(), "unmapped source");
        for table in array(tables)? {
            self.check_table(table)?;
        }
        Ok(())
    }

    fn check_table(&self, t: &V) -> Result<()> {
        let rows = array(&t["rows"])?;
        ensure!(!rows.is_empty(), "empty table");
        for (i, row) in rows.iter().enumerate() {
            let from = text(&row["from"])?;
            let to = row["to"].as_str().unwrap_or("~");
            ensure!(from < to, "inverted table interval");
            for prev in &rows[..i] {
                ensure!(
                    row["keys"] != prev["keys"]
                        || to <= text(&prev["from"])?
                        || from >= prev["to"].as_str().unwrap_or("~"),
                    "overlapping table rows"
                );
            }
            let src = self
                .records
                .get(text(&row["source"])?)
                .context("table source")?
                .record;
            ensure!(
                src["effectiveFrom"] == row["from"] && src["effectiveTo"] == row["to"],
                "table date drift"
            );
        }
        Ok(())
    }
}
