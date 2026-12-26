//! Pure audit of a Lean export and its separately supplied source evidence.
//! Only a checked registry can feed reviews and projections.
mod comparison;
mod declarations;
mod expression;
mod judgments;
mod links;
mod obligations;
mod occurrences;
mod references;
mod registry;
mod source;
mod time;

pub(crate) use comparison::Comparison;
#[cfg(test)]
pub(crate) use registry::report;
pub(crate) use registry::{validate, Registry, Rule};
pub(crate) use time::date;

use crate::{array, text, V};
use anyhow::{ensure, Context, Result};
use std::collections::BTreeMap;

fn show(v: &V) -> String {
    v.as_str()
        .map(str::to_owned)
        .unwrap_or_else(|| v.to_string())
}

fn nonblank(v: &V) -> Result<&str> {
    let s = text(v)?;
    ensure!(!s.trim().is_empty(), "empty identifier or label");
    Ok(s)
}

type Index<'a> = BTreeMap<&'a str, &'a V>;

fn level(r: &V) -> Result<u64> {
    r["level"].as_u64().context("missing or invalid rank level")
}

fn names(items: &V) -> Result<Vec<&str>> {
    array(items)?.iter().map(nonblank).collect()
}
