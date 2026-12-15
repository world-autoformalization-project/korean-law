//! The only JSON boundary for finite protocols.
use super::{expr::Symbols, Domain, Expr, Model, Scalar, Sort, Transition, Variable};
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};
use std::collections::HashSet;

pub(super) fn fields(v: &V, allowed: &[&str]) -> Result<()> {
    for key in v.as_object().context("protocol record")?.keys() {
        ensure!(
            allowed.contains(&key.as_str()),
            "unknown protocol field {key}"
        );
    }
    Ok(())
}

pub fn identifier(s: &str) -> bool {
    // SANY keywords, names from EXTENDS Integers and generated operators.
    s.starts_with(|c: char| c.is_ascii_alphabetic())
        && s.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')
        && !matches!(
            s,
            "ACTION"
                | "ASSUME"
                | "ASSUMPTION"
                | "AXIOM"
                | "BOOLEAN"
                | "BY"
                | "CASE"
                | "CHOOSE"
                | "CONSTANT"
                | "CONSTANTS"
                | "COROLLARY"
                | "DEF"
                | "DEFINE"
                | "DOMAIN"
                | "ELSE"
                | "ENABLED"
                | "EXCEPT"
                | "EXTENDS"
                | "FALSE"
                | "HAVE"
                | "HIDE"
                | "IF"
                | "IN"
                | "INSTANCE"
                | "LAMBDA"
                | "LEMMA"
                | "LET"
                | "LOCAL"
                | "MODULE"
                | "NEW"
                | "OBVIOUS"
                | "OMITTED"
                | "ONLY"
                | "OTHER"
                | "PICK"
                | "PROOF"
                | "PROPOSITION"
                | "PROVE"
                | "QED"
                | "RECURSIVE"
                | "SF_"
                | "STATE"
                | "STRING"
                | "SUBSET"
                | "SUFFICES"
                | "TAKE"
                | "TEMPORAL"
                | "THEN"
                | "THEOREM"
                | "TRUE"
                | "UNCHANGED"
                | "UNION"
                | "USE"
                | "VARIABLE"
                | "VARIABLES"
                | "WF_"
                | "WITH"
                | "WITNESS"
                | "Int"
                | "Nat"
                | "Integers"
                | "Naturals"
                | "TypeOK"
                | "Init"
                | "Next"
                | "Spec"
                | "vars"
        )
}

fn integer(v: &V) -> Result<i32> {
    i32::try_from(v.as_i64().context("expected integer")?).context("outside TLC integer range")
}

impl<'a> Scalar<'a> {
    pub(super) fn parse(v: &'a V) -> Result<Self> {
        Ok(match v {
            V::Bool(b) => Self::Bool(*b),
            V::String(s) => {
                ensure!(
                    !s.chars()
                        .any(|c| c.is_control() && !matches!(c, '\n' | '\t' | '\r' | '\x0c')),
                    "invalid TLA+ token"
                );
                Self::Token(s)
            }
            V::Number(_) => Self::Int(integer(v)?),
            _ => bail!("invalid scalar {v}"),
        })
    }
}

impl<'a> Variable<'a> {
    fn parse(v: &'a V) -> Result<Self> {
        let initial = Scalar::parse(&v["initial"])?;
        let domain = match text(&v["kind"])? {
            "bool" => {
                fields(v, &["name", "kind", "initial", "comment"])?;
                Domain::Bool
            }
            "intRange" => {
                fields(v, &["name", "kind", "initial", "min", "max", "comment"])?;
                let (lo, hi) = (integer(&v["min"])?, integer(&v["max"])?);
                ensure!(lo <= hi, "invalid bounds");
                Domain::Int(lo, hi)
            }
            "enum" => {
                fields(v, &["name", "kind", "initial", "values", "comment"])?;
                let items = array(&v["values"])?
                    .iter()
                    .map(Scalar::parse)
                    .collect::<Result<Vec<_>>>()?;
                ensure!(
                    items.iter().all(|x| x.sort() == initial.sort()),
                    "mixed enum"
                );
                Domain::Enum(items)
            }
            _ => bail!("unknown domain"),
        };
        ensure!(domain.contains(initial), "invalid initial value");
        Ok(Self {
            name: text(&v["name"])?,
            initial,
            domain,
        })
    }
}

impl<'a> Model<'a> {
    pub fn parse(p: &'a V) -> Result<Self> {
        fields(
            p,
            &[
                "moduleName",
                "description",
                "sourceRuleIds",
                "expectedOutcome",
                "expectedViolatedInvariant",
                "variables",
                "transitions",
                "invariants",
                "terminalCondition",
            ],
        )?;
        let name = text(&p["moduleName"])?;
        let sources = array(&p["sourceRuleIds"])?
            .iter()
            .map(text)
            .collect::<Result<Vec<_>>>()?;
        ensure!(
            identifier(name) && !sources.is_empty() && sources.iter().all(|s| !s.trim().is_empty()),
            "invalid or unbound protocol"
        );
        let mut names = HashSet::new();
        for field in ["variables", "transitions", "invariants"] {
            for item in array(&p[field])? {
                let n = text(&item["name"])?;
                ensure!(
                    identifier(n) && names.insert(n),
                    "invalid or duplicate identifier {n}"
                );
            }
        }
        let variables = array(&p["variables"])?
            .iter()
            .map(Variable::parse)
            .collect::<Result<Vec<_>>>()?;
        ensure!(!variables.is_empty(), "missing state");
        let vars: Symbols = variables
            .iter()
            .enumerate()
            .map(|(i, v)| (v.name, (i, v.initial.sort())))
            .collect();
        let terminal = Expr::checked(&p["terminalCondition"], &vars, Sort::Bool)?;
        let mut transitions = Vec::new();
        for t in array(&p["transitions"])? {
            fields(t, &["name", "guard", "updates", "comment"])?;
            let guard = Expr::checked(&t["guard"], &vars, Sort::Bool)?;
            let mut updates: Vec<_> = variables.iter().map(|_| None).collect();
            for (key, val) in t["updates"].as_object().context("updates")? {
                let &(slot, sort) = vars
                    .get(key.as_str())
                    .with_context(|| format!("unknown update {key}"))?;
                updates[slot] = Some(Expr::checked(val, &vars, sort)?);
            }
            transitions.push(Transition {
                name: text(&t["name"])?,
                guard,
                updates,
            });
        }
        let mut invariants = Vec::new();
        for i in array(&p["invariants"])? {
            fields(i, &["name", "description", "expr"])?;
            invariants.push((
                text(&i["name"])?,
                Expr::checked(&i["expr"], &vars, Sort::Bool)?,
            ));
        }
        ensure!(!invariants.is_empty(), "missing invariant");
        let expected = match text(&p["expectedOutcome"])? {
            "MUST_PASS" if p["expectedViolatedInvariant"].is_null() => None,
            "MUST_VIOLATE_INVARIANT" => {
                let n = text(&p["expectedViolatedInvariant"])?;
                ensure!(invariants.iter().any(|(k, _)| *k == n), "unknown invariant");
                Some(n)
            }
            _ => bail!("unknown outcome or invariant"),
        };
        Ok(Self {
            name,
            sources,
            variables,
            transitions,
            terminal,
            invariants,
            expected,
        })
    }
}
