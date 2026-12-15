//! Finite transition systems only. Statutory evaluation stays in Lean.
//! JSON is decoded once. A checked model owns the variable order, domains,
//! simultaneous updates and expected failure used by both consumers.
mod expr;
mod parse;
#[cfg(test)]
mod tests;

use crate::V;
use anyhow::{bail, ensure, Result};
use expr::Expr;
use serde_json::json;
use std::collections::{HashSet, VecDeque};

use parse::fields;
pub use parse::identifier;

#[derive(PartialEq, Eq, Copy, Clone)]
enum Sort {
    Bool,
    Int,
    Token,
}

#[derive(Debug, Hash, PartialEq, Eq, Clone, Copy)]
enum Scalar<'a> {
    Bool(bool),
    Int(i32),
    Token(&'a str),
}

impl Scalar<'_> {
    fn sort(self) -> Sort {
        match self {
            Self::Bool(_) => Sort::Bool,
            Self::Int(_) => Sort::Int,
            Self::Token(_) => Sort::Token,
        }
    }
    fn number(self) -> Result<i32> {
        match self {
            Self::Int(x) => Ok(x),
            _ => bail!("expected integer"),
        }
    }
    fn tla(self) -> String {
        match self {
            Self::Bool(true) => "TRUE".into(),
            Self::Bool(false) => "FALSE".into(),
            // TLC parses minus separately. Its positive magnitude must fit too.
            Self::Int(i32::MIN) => "(-2147483647 - 1)".into(),
            Self::Int(x) => x.to_string(),
            Self::Token(s) => json!(s).to_string(),
        }
    }
}

enum Domain<'a> {
    Bool,
    Int(i32, i32),
    Enum(Vec<Scalar<'a>>),
}
impl Domain<'_> {
    fn contains(&self, x: Scalar) -> bool {
        match (self, x) {
            (Self::Bool, Scalar::Bool(_)) => true,
            (Self::Int(lo, hi), Scalar::Int(n)) => (*lo..=*hi).contains(&n),
            (Self::Enum(values), v) => values.contains(&v),
            _ => false,
        }
    }
    fn tla(&self) -> String {
        match self {
            Self::Bool => "BOOLEAN".into(),
            Self::Int(lo, hi) => format!("{}..{}", Scalar::Int(*lo).tla(), Scalar::Int(*hi).tla()),
            Self::Enum(items) => format!(
                "{{{}}}",
                items.iter().map(|v| v.tla()).collect::<Vec<_>>().join(", ")
            ),
        }
    }
}

struct Variable<'a> {
    name: &'a str,
    initial: Scalar<'a>,
    domain: Domain<'a>,
}
struct Transition<'a> {
    name: &'a str,
    guard: Expr<'a>,
    updates: Vec<Option<Expr<'a>>>,
}
pub struct Model<'a> {
    name: &'a str,
    sources: Vec<&'a str>,
    variables: Vec<Variable<'a>>,
    terminal: Expr<'a>,
    transitions: Vec<Transition<'a>>,
    invariants: Vec<(&'a str, Expr<'a>)>,
    expected: Option<&'a str>,
}

impl Model<'_> {
    pub fn name(&self) -> &str {
        self.name
    }
    pub fn sources(&self) -> &[&str] {
        &self.sources
    }

    pub fn bfs(&self) -> Result<V> {
        let initial: Vec<_> = self.variables.iter().map(|v| v.initial).collect();
        let mut seen = HashSet::from([initial.clone()]);
        let mut queue = VecDeque::from([(initial, Vec::new())]);
        let mut first = None;
        while let Some((state, path)) = queue.pop_front() {
            for (v, x) in self.variables.iter().zip(&state) {
                ensure!(
                    v.domain.contains(*x),
                    "TypeOK failed for {} at {path:?}",
                    v.name
                );
            }
            for (name, condition) in &self.invariants {
                if !condition.holds(&state)? {
                    ensure!(
                        self.expected == Some(*name),
                        "unexpected violation {name} at {path:?}"
                    );
                    first.get_or_insert_with(|| path.clone());
                }
            }
            // terminalCondition enables a stuttering step, and does not
            // disable any enabled transition.
            let mut enabled = self.terminal.holds(&state)?;
            for t in &self.transitions {
                if !t.guard.holds(&state)? {
                    continue;
                }
                enabled = true;
                let mut next = state.clone();
                for (slot, update) in next.iter_mut().zip(&t.updates) {
                    if let Some(e) = update {
                        *slot = e.eval(&state)?;
                    }
                }
                if seen.insert(next.clone()) {
                    let mut trace = path.clone();
                    trace.push(t.name);
                    queue.push_back((next, trace));
                }
            }
            ensure!(enabled, "deadlock {path:?}");
        }
        ensure!(
            first.is_some() == self.expected.is_some(),
            "unexpected protocol outcome"
        );
        Ok(json!({
            "name":self.name, "states":seen.len(), "counterexample":first,
            "sourceRuleIds":self.sources,
            "expectedOutcome":if self.expected.is_some() {"MUST_VIOLATE_INVARIANT"} else {"MUST_PASS"},
            "expectedViolatedInvariant":self.expected
        }))
    }

    pub fn project(&self) -> (String, String) {
        let names = self
            .variables
            .iter()
            .map(|v| v.name)
            .collect::<Vec<_>>()
            .join(", ");
        let mut out=format!("---- MODULE {} ----\nEXTENDS Integers\nVARIABLES {names}\nvars == <<{names}>>\nTypeOK ==\n",self.name);
        for v in &self.variables {
            out += &format!("    /\\ {} \\in {}\n", v.name, v.domain.tla());
        }
        out += "Init ==\n";
        for v in &self.variables {
            out += &format!("    /\\ {} = {}\n", v.name, v.initial.tla());
        }
        let mut next = String::from("Next ==\n");
        for t in &self.transitions {
            let n = t.name;
            next += &format!("    \\/ {n}\n");
            out += &format!("\n{n} ==\n    /\\ {}\n", t.guard.tla());
            for (v, update) in self.variables.iter().zip(&t.updates) {
                let k = v.name;
                if let Some(e) = update {
                    out += &format!("    /\\ {k}' = {}\n", e.tla());
                } else {
                    out += &format!("    /\\ UNCHANGED {k}\n");
                }
            }
        }
        out += &format!(
            "\n{next}    \\/ ({} /\\ UNCHANGED vars)\nSpec == Init /\\ [][Next]_vars\n",
            self.terminal.tla()
        );
        let mut cfg = String::from("SPECIFICATION Spec\nINVARIANT TypeOK\n");
        for (name, expr) in &self.invariants {
            out += &format!("{name} == {}\n", expr.tla());
            cfg += &format!("INVARIANT {name}\n");
        }
        (out + "====\n", cfg)
    }
}
