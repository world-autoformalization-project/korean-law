//! Labels for the four exported judgment forms and checks of compatibility fields.
use super::nonblank;
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};

fn position_label(kind: &str) -> Result<&str> {
    Ok(match kind {
        "claim" => "청구권",
        "duty" => "의무",
        "noRight" => "무권리",
        "privilege" => "자유",
        "power" => "권능",
        "liability" => "피변경 지위",
        "immunity" => "면책",
        "disability" => "무권능",
        _ => bail!("unknown jural position"),
    })
}

fn validity_label(status: &V) -> Result<&str> {
    let label = nonblank(status)?;
    if !matches!(label, "valid" | "void") {
        let encoded = label
            .strip_prefix("pendingVoid ")
            .context("invalid act validity")?;
        ensure!(
            encoded.starts_with('"') && encoded.ends_with('"'),
            "expected one cure condition"
        );
        let cure = serde_json::from_str::<String>(encoded).context("invalid cure condition")?;
        ensure!(!cure.trim().is_empty(), "empty cure condition");
    }
    Ok(label)
}

pub(super) fn position(p: &V) -> Result<String> {
    let polarity = match text(&p["polarity"])? {
        "do" => "작위",
        "refrain" => "부작위",
        _ => bail!("unknown action polarity"),
    };
    let qualifiers = array(&p["qualifiers"])?
        .iter()
        .map(|pair| {
            let [key, value] = array(pair)?.as_slice() else {
                bail!("bad qualifier")
            };
            Ok(format!("{}={}", nonblank(key)?, text(value)?))
        })
        .collect::<Result<Vec<_>>>()?;
    let mut label = format!(
        "지위 {} · {} → {} · {polarity} {}",
        position_label(text(&p["kind"])?)?,
        nonblank(&p["actor"])?,
        nonblank(&p["counterparty"])?,
        nonblank(&p["action"])?
    );
    if !qualifiers.is_empty() {
        label += &format!(" ({})", qualifiers.join(", "));
    }
    if let Some(scopes) = p.get("scopes") {
        for scope in array(scopes)? {
            let variable = scope["parameter"]
                .as_bool()
                .context("invalid scope parameter")?;
            label += &format!(
                " [직위 {} · {} {}",
                nonblank(&scope["office"])?,
                if variable { "대상 변수" } else { "대상" },
                nonblank(&scope["context"])?
            );
            if !scope["instance"].is_null() {
                let [case, object] = array(&scope["instance"])?.as_slice() else {
                    bail!("bad scope binding")
                };
                ensure!(variable, "concrete scope rebound");
                label += &format!(" · 사건 {} · 대상 {}", nonblank(case)?, nonblank(object)?);
            }
            label += "]";
        }
    }
    Ok(label)
}

pub(super) fn judgment(node: &V) -> Result<String> {
    let args = array(&node["args"])?;
    Ok(match (text(&node["op"])?, args.as_slice()) {
        ("position", [p]) => position(p)?,
        ("institution", [predicate, terms]) => {
            let terms = array(terms)?.iter().map(text).collect::<Result<Vec<_>>>()?;
            format!("제도적 사실 {}({})", nonblank(predicate)?, terms.join(", "))
        }
        ("finding", [act, question, target, affirmed]) => {
            let label = match text(question)? {
                "opposability" => "대항력",
                "enforceability" => "집행 가능성",
                "operativeness" => "효력 발생",
                "invalidatingGround" => "무효 사유",
                "lawfulness" => "적법성",
                "reviewability" => "심사 가능성",
                _ => bail!("unknown act question"),
            };
            let answer = match affirmed.as_bool().context("invalid finding polarity")? {
                true => "긍정",
                false => "부정",
            };
            format!(
                "행위 {} · {label}({}) · {answer}",
                nonblank(act)?,
                nonblank(target)?
            )
        }
        ("validity", [act, status]) => format!(
            "법률행위 효력 {} · {}",
            nonblank(act)?,
            validity_label(status)?
        ),
        _ => bail!("invalid judgment {node}"),
    })
}

// The compatibility fields project the first position and validity. They are
// never independent conclusions, even when the primary judgment is institutional.
pub(super) fn conclusions(rule: &V) -> Result<Vec<String>> {
    let id = nonblank(&rule["id"])?;
    let nodes = array(&rule["conclusions"])?;
    ensure!(!nodes.is_empty(), "empty conclusions {id}");
    let mut labels = Vec::new();
    let mut effect = &V::Null;
    let mut validity = None;
    for (index, node) in nodes.iter().enumerate() {
        ensure!(!nodes[..index].contains(node), "duplicate conclusion {id}");
        labels.push(judgment(node).with_context(|| format!("bad conclusion {id}"))?);
        if node["op"] == "position" && effect.is_null() {
            effect = &node["args"][0];
        }
        if node["op"] == "validity" && validity.is_none() {
            // judgment already checked this status and its optional cure condition.
            validity = node["args"][1].as_str();
        }
    }
    ensure!(
        rule.get("effect") == Some(effect),
        "inconsistent position projection {id}"
    );
    let projected = rule
        .get("validity")
        .context("missing validity projection")?;
    ensure!(
        if projected.is_null() {
            validity.is_none()
        } else {
            validity.is_some_and(|v| {
                projected
                    .as_str()
                    .and_then(|p| p.strip_prefix("LexKernel.LegalValidity."))
                    == Some(v)
            })
        },
        "inconsistent validity projection {id}"
    );
    Ok(labels)
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn scoped_power_retains_office_and_instance() {
        let mut j = json!({"op":"position","args":[{"kind":"power","actor":"a","counterparty":"b",
            "polarity":"do","action":"publish","qualifiers":[],"scopes":[
                {"office":"speaker","context":"bill","parameter":true,"instance":["A","3"]}]}]});
        assert!(judgment(&j)
            .unwrap()
            .contains("직위 speaker · 대상 변수 bill · 사건 A · 대상 3"));
        j["args"][0]["scopes"][0]["parameter"] = json!(false);
        assert!(judgment(&j).is_err());
    }

    #[test]
    fn projection_follows_first_position_even_after_institution() {
        let mut rule = json!({"id":"example","effect":null,"validity":null,
            "conclusions":[{"op":"institution","args":["issued",["office"]]}]});
        assert_eq!(conclusions(&rule).unwrap().len(), 1);
        let first = json!({"kind":"claim","actor":"a","counterparty":"b","polarity":"do","action":"publish","qualifiers":[]});
        let second = json!({"kind":"power","actor":"b","counterparty":"c","polarity":"refrain","action":"withdraw","qualifiers":[]});
        rule["effect"] = first.clone();
        assert!(conclusions(&rule).is_err());
        for p in [&first, &second] {
            rule["conclusions"]
                .as_array_mut()
                .unwrap()
                .push(json!({"op":"position","args":[p]}));
        }
        let labels = conclusions(&rule).unwrap();
        assert_eq!(labels.len(), 3);
        assert!(labels[1].contains("작위 publish") && labels[2].contains("부작위 withdraw"));
        rule["effect"] = second;
        assert!(conclusions(&rule).is_err());
        rule["effect"] = first;
        rule["conclusions"][2]["args"][0]["polarity"] = json!("unknown");
        assert!(conclusions(&rule).is_err());
    }

    #[test]
    fn findings_preserve_target_and_polarity_separately_from_validity() {
        let mut rule = json!({"id":"example","effect":null,"validity":null,
            "conclusions":[{"op":"finding","args":["lease","opposability","buyer",false]}]});
        assert_eq!(
            conclusions(&rule).unwrap(),
            ["행위 lease · 대항력(buyer) · 부정"]
        );
        let condition = "보완 \"A\"\n기한";
        let tag = format!("pendingVoid {}", json!(condition));
        let conditional = json!({"id":"two","effect":null,
            "conclusions":[
                {"op":"validity","args":["first",tag]},
                {"op":"validity","args":["second","void"]}
            ],"validity":format!("LexKernel.LegalValidity.{tag}")});
        assert_eq!(conclusions(&conditional).unwrap().len(), 2);
        for bad in [
            r#"pendingVoid """#,
            r#"pendingVoid "  ""#,
            r#"pendingVoid "cure" "another""#,
            r#"pendingVoid  "cure""#,
            r#"pendingVoid "\q""#,
            "LexKernel.LegalValidity.valid",
        ] {
            let mut wrong = conditional.clone();
            wrong["conclusions"][0]["args"][1] = json!(bad);
            wrong["validity"] = json!(format!("LexKernel.LegalValidity.{bad}"));
            assert!(conclusions(&wrong).is_err(), "{bad}");
        }
        let mut wrong = conditional;
        wrong["validity"] = json!(tag);
        assert!(conclusions(&wrong).is_err());
        assert!(validity_label(&json!("opposability")).is_err());
        rule["validity"] = json!("LexKernel.LegalValidity.valid");
        assert!(conclusions(&rule).is_err());
        rule["conclusions"]
            .as_array_mut()
            .unwrap()
            .push(json!({"op":"validity","args":["lease","valid"]}));
        assert_eq!(conclusions(&rule).unwrap().len(), 2);
        rule["conclusions"][0]["args"][3] = json!("false");
        assert!(conclusions(&rule).is_err());
        rule["conclusions"][0]["args"][3] = json!(true);
        rule["validity"] = json!("LexKernel.LegalValidity.void");
        assert!(conclusions(&rule).is_err());
        rule["validity"] = V::Null;
        rule["conclusions"] = json!([]);
        assert!(conclusions(&rule).is_err());
    }
}
