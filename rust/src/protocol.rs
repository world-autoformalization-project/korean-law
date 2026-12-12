//! Finite transition systems only. Statutory evaluation stays in Lean.
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};
use serde_json::json;
use std::collections::{HashMap, HashSet, VecDeque};

// Check every branch before BFS. Short-circuit evaluation can otherwise hide
// undeclared variables and updates that the projector would silently drop.
#[derive(PartialEq, Eq, Copy, Clone)]
enum Sort {
    Bool,
    Int,
    Token,
}
fn sort(x: &V) -> Result<Sort> {
    if x.is_boolean() {
        Ok(Sort::Bool)
    } else if x.is_i64() {
        Ok(Sort::Int)
    } else if x.is_string() {
        Ok(Sort::Token)
    } else {
        bail!("invalid scalar {x}")
    }
}
fn infer(e: &V, vars: &HashMap<&str, Sort>) -> Result<Sort> {
    let child = |k: &str| infer(&e[k], vars);
    Ok(match text(&e["op"])? {
        "var" => *vars.get(text(&e["name"])?).context("unknown variable")?,
        "const" => sort(&e["value"])?,
        "not" => {
            ensure!(child("arg")? == Sort::Bool, "invalid negation");
            Sort::Bool
        }
        "and" | "or" => {
            for a in array(&e["args"])? {
                ensure!(infer(a, vars)? == Sort::Bool, "invalid connective");
            }
            Sort::Bool
        }
        "if" => {
            let t = child("thenExpr")?;
            ensure!(
                child("cond")? == Sort::Bool && child("elseExpr")? == t,
                "invalid conditional"
            );
            t
        }
        "add" => {
            ensure!(
                child("left")? == Sort::Int && child("right")? == Sort::Int,
                "invalid addition"
            );
            Sort::Int
        }
        "cmp" => {
            let t = child("left")?;
            ensure!(
                t == child("right")?
                    && match text(&e["comparator"])? {
                        "=" | "#" => true,
                        "<" | ">" | "<=" | ">=" => t == Sort::Int,
                        _ => false,
                    },
                "invalid comparison"
            );
            Sort::Bool
        }
        other => bail!("unsupported protocol node {other}"),
    })
}
pub fn identifier(s: &str) -> bool {
    s.starts_with(|c: char| c.is_ascii_alphabetic())
        && s.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')
}
fn validate(p: &V) -> Result<()> {
    ensure!(
        identifier(text(&p["moduleName"])?) && !array(&p["sourceRuleIds"])?.is_empty(),
        "invalid or unbound protocol"
    );
    let mut names = HashSet::from([
        "TypeOK", "Init", "Next", "Spec", "vars", "TRUE", "FALSE", "BOOLEAN",
    ]);
    for field in ["variables", "transitions", "invariants"] {
        for item in array(&p[field])? {
            let name = text(&item["name"])?;
            ensure!(
                identifier(name) && names.insert(name),
                "invalid or duplicate identifier {name}"
            );
        }
    }
    let mut vars = HashMap::new();
    for v in array(&p["variables"])? {
        let t = match text(&v["kind"])? {
            "bool" => Sort::Bool,
            "intRange" => {
                ensure!(number(&v["min"])? <= number(&v["max"])?, "invalid bounds");
                Sort::Int
            }
            "enum" => {
                let items = array(&v["values"])?;
                let t = sort(&v["initial"])?;
                for value in items {
                    ensure!(sort(value)? == t, "mixed enum");
                }
                ensure!(items.contains(&v["initial"]), "invalid enum initial value");
                t
            }
            _ => bail!("unknown domain"),
        };
        ensure!(sort(&v["initial"])? == t, "invalid initial type");
        vars.insert(text(&v["name"])?, t);
    }
    ensure!(
        !vars.is_empty() && infer(&p["terminalCondition"], &vars)? == Sort::Bool,
        "missing state or invalid terminal condition"
    );
    for t in array(&p["transitions"])? {
        ensure!(infer(&t["guard"], &vars)? == Sort::Bool, "invalid guard");
        for (key, e) in t["updates"].as_object().context("updates")? {
            ensure!(
                vars.get(key.as_str()) == Some(&infer(e, &vars)?),
                "unknown or ill-typed update {key}"
            );
        }
    }
    let invariants = array(&p["invariants"])?;
    ensure!(!invariants.is_empty(), "missing invariant");
    for i in invariants {
        ensure!(infer(&i["expr"], &vars)? == Sort::Bool, "invalid invariant");
    }
    let expected = &p["expectedViolatedInvariant"];
    ensure!(
        match text(&p["expectedOutcome"])? {
            "MUST_PASS" => expected.is_null(),
            "MUST_VIOLATE_INVARIANT" => invariants.iter().any(|i| i["name"] == *expected),
            _ => false,
        },
        "unknown outcome or invariant"
    );
    Ok(())
}

fn boolean(x: &V) -> Result<bool> {
    x.as_bool().context("expected boolean")
}
fn number(x: &V) -> Result<i64> {
    x.as_i64().context("expected integer")
}

fn eval(e: &V, state: &V) -> Result<V> {
    let child = |k: &str| eval(&e[k], state);
    Ok(match text(&e["op"])? {
        "const" => e["value"].clone(),
        "var" => state
            .get(text(&e["name"])?)
            .context("unknown state variable")?
            .clone(),
        "if" => child(if boolean(&child("cond")?)? {
            "thenExpr"
        } else {
            "elseExpr"
        })?,
        "not" => json!(!boolean(&child("arg")?)?),
        "and" | "or" => {
            let and = e["op"] == "and";
            let mut result = and;
            for a in array(&e["args"])? {
                if boolean(&eval(a, state)?)? != and {
                    result = !and;
                    break;
                }
            }
            json!(result)
        }
        "add" => json!(number(&child("left")?)?
            .checked_add(number(&child("right")?)?)
            .context("overflow")?),
        "cmp" => {
            let (a, b) = (child("left")?, child("right")?);
            json!(match text(&e["comparator"])? {
                "=" => a == b,
                "#" => a != b,
                "<" => number(&a)? < number(&b)?,
                ">" => number(&a)? > number(&b)?,
                "<=" => number(&a)? <= number(&b)?,
                ">=" => number(&a)? >= number(&b)?,
                _ => bail!("bad comparison"),
            })
        }
        other => bail!("unsupported transition expression {other}"),
    })
}

pub fn bfs(p: &V) -> Result<V> {
    validate(p)?;
    let mut initial = json!({});
    for v in array(&p["variables"])? {
        initial[text(&v["name"])?] = v["initial"].clone();
    }
    let mut seen = HashSet::new();
    let mut queue = VecDeque::from([(initial, Vec::<String>::new())]);
    let mut first = None;
    while let Some((state, path)) = queue.pop_front() {
        if !seen.insert(state.to_string()) {
            continue;
        }
        for v in array(&p["variables"])? {
            let x = &state[text(&v["name"])?];
            ensure!(
                match text(&v["kind"])? {
                    "bool" => x.is_boolean(),
                    "enum" => array(&v["values"])?.contains(x),
                    "intRange" => (number(&v["min"])?..=number(&v["max"])?).contains(&number(x)?),
                    _ => false,
                },
                "TypeOK failed {state}"
            );
        }
        for i in array(&p["invariants"])? {
            if !boolean(&eval(&i["expr"], &state)?)? {
                ensure!(
                    p["expectedViolatedInvariant"] == i["name"],
                    "unexpected violation {path:?}"
                );
                first.get_or_insert_with(|| path.clone());
            }
        }
        let mut enabled = boolean(&eval(&p["terminalCondition"], &state)?)?;
        for t in array(&p["transitions"])? {
            if !boolean(&eval(&t["guard"], &state)?)? {
                continue;
            }
            enabled = true;
            let mut next = state.clone();
            for (key, val) in t["updates"].as_object().context("updates")? {
                ensure!(state.get(key).is_some(), "unknown variable {key}");
                next[key] = eval(val, &state)?;
            }
            let mut trace = path.clone();
            trace.push(text(&t["name"])?.into());
            queue.push_back((next, trace));
        }
        ensure!(enabled, "deadlock {path:?}");
    }
    ensure!(
        first.is_some() == (p["expectedOutcome"] == "MUST_VIOLATE_INVARIANT"),
        "unexpected protocol outcome"
    );
    Ok(json!({"name":p["moduleName"],"states":seen.len(),"counterexample":first}))
}

fn literal(x: &V) -> String {
    match x.as_bool() {
        Some(true) => "TRUE".into(),
        Some(false) => "FALSE".into(),
        None => x.to_string(),
    }
}
fn expr(e: &V) -> Result<String> {
    let f = |k: &str| expr(&e[k]);
    Ok(match text(&e["op"])? {
        "const" => literal(&e["value"]),
        "var" => text(&e["name"])?.into(),
        "if" => format!(
            "(IF {} THEN {} ELSE {})",
            f("cond")?,
            f("thenExpr")?,
            f("elseExpr")?
        ),
        "not" => format!("(~{})", f("arg")?),
        "and" | "or" => {
            let args = array(&e["args"])?
                .iter()
                .map(expr)
                .collect::<Result<Vec<_>>>()?;
            let and = e["op"] == "and";
            if args.is_empty() {
                literal(&json!(and))
            } else {
                format!("({})", args.join(if and { " /\\ " } else { " \\/ " }))
            }
        }
        "add" | "cmp" => format!(
            "({} {} {})",
            f("left")?,
            if e["op"] == "add" {
                "+"
            } else {
                text(&e["comparator"])?
            },
            f("right")?
        ),
        x => bail!("bad TLA expression {x}"),
    })
}

pub fn project(p: &V) -> Result<(String, String)> {
    validate(p)?;
    let name = text(&p["moduleName"])?;
    let vars = array(&p["variables"])?;
    let names = vars
        .iter()
        .map(|v| text(&v["name"]))
        .collect::<Result<Vec<_>>>()?;
    let mut out = format!(
        "---- MODULE {name} ----\nEXTENDS Integers\nVARIABLES {}\nvars == <<{}>>\nTypeOK ==\n",
        names.join(", "),
        names.join(", ")
    );
    for v in vars {
        let domain = match text(&v["kind"])? {
            "intRange" => format!("{}..{}", v["min"], v["max"]),
            "bool" => "BOOLEAN".into(),
            "enum" => format!(
                "{{{}}}",
                array(&v["values"])?
                    .iter()
                    .map(literal)
                    .collect::<Vec<_>>()
                    .join(", ")
            ),
            _ => bail!("invalid domain"),
        };
        out += &format!("    /\\ {} \\in {domain}\n", text(&v["name"])?);
    }
    out += "Init ==\n";
    for v in vars {
        out += &format!(
            "    /\\ {} = {}\n",
            text(&v["name"])?,
            literal(&v["initial"])
        );
    }
    let mut next = String::from("Next ==\n");
    for t in array(&p["transitions"])? {
        let n = text(&t["name"])?;
        next += &format!("    \\/ {n}\n");
        out += &format!("\n{n} ==\n    /\\ {}\n", expr(&t["guard"])?);
        for k in &names {
            if let Some(val) = t["updates"].get(*k) {
                out += &format!("    /\\ {k}' = {}\n", expr(val)?);
            } else {
                out += &format!("    /\\ UNCHANGED {k}\n");
            }
        }
    }
    out += &format!(
        "\n{next}    \\/ ({} /\\ UNCHANGED vars)\nSpec == Init /\\ [][Next]_vars\n",
        expr(&p["terminalCondition"])?
    );
    let mut cfg = String::from("SPECIFICATION Spec\nINVARIANT TypeOK\n");
    for i in array(&p["invariants"])? {
        let n = text(&i["name"])?;
        out += &format!("{n} == {}\n", expr(&i["expr"])?);
        cfg += &format!("INVARIANT {n}\n");
    }
    Ok((out + "====\n", cfg))
}
