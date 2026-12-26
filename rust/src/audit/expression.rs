//! Expression display and binding checks on the full exported tree,
//! including conditions nested in quantitative outputs.
use super::{judgments::judgment, links::Views, nonblank, show, time::temporal, Index};
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};

fn guard_basis(node: &V) -> Result<String> {
    let observations = array(&node["args"][0])?
        .iter()
        .map(nonblank)
        .collect::<Result<Vec<_>>>()?;
    let judgments = array(&node["stipulationKeys"])?
        .iter()
        .map(judgment)
        .collect::<Result<Vec<_>>>()?;
    let mut clauses = Vec::new();
    if !observations.is_empty() {
        clauses.push(format!(
            "관찰({}) 중 하나라도 기록에 있음",
            observations.join(", ")
        ));
    }
    if !judgments.is_empty() {
        clauses.push(format!(
            "판단({}) 중 하나라도 값에 합의함",
            judgments.join(", ")
        ));
    }
    Ok(if clauses.is_empty() {
        "선택 근거 없음".into()
    } else {
        clauses.join(" 또는 ")
    })
}

pub(super) fn render(v: &V) -> Result<String> {
    if v.is_null() {
        return Ok("없음".into());
    }
    let a = &v["args"];
    let e = |i: usize| render(&a[i]);
    let s = |i: usize| show(&a[i]);
    Ok(match text(&v["op"])? {
        "fact" => {
            let mut details = vec![s(0)];
            for (i, name) in [(2, "증명도"), (3, "부담"), (4, "역할"), (5, "부담 배정")]
            {
                if !a[i].is_null() {
                    details.push(format!("{name} {}", s(i)));
                }
            }
            format!("{} ({})", s(1), details.join(" · "))
        }
        "legalAssessment" => {
            ensure!(
                array(a)?.len() == 2 && v.as_object().is_some_and(|obj| obj.len() == 2),
                "invalid legal assessment shape"
            );
            format!(
                "법률 판단 {} ({} · 근거와 이유 필요)",
                nonblank(&a[1])?,
                nonblank(&a[0])?
            )
        }
        "slot" => format!("미결 판단 {} ({} · {} · 부담 {})", s(1), s(0), s(3), s(2)),
        "position" | "institution" | "validity" | "finding" => judgment(v)?,
        "judgment" => judgment(&a[0])?,
        "supportedBy" => format!(
            "{}의 지지 경로로 성립한 판단 ({})",
            nonblank(&a[0])?,
            judgment(&a[1])?
        ),
        "normValid" => format!("규범 {}의 효력", nonblank(&a[0])?),
        "clause" => format!("{} [{}]", e(1)?, s(0)),
        "not" => format!("부정({})", e(0)?),
        "and" => format!("({} 그리고 {})", e(0)?, e(1)?),
        "or" => format!("({} 또는 {})", e(0)?, e(1)?),
        "guarded" => format!(
            "주 분기 선택 조건 [{}]에 해당하면 [{}], 그 밖에는 [{}]",
            guard_basis(v)?,
            e(1)?,
            e(2)?
        ),
        "cmp" => format!(
            "{} {} {}",
            e(1)?,
            match text(&a[0])? {
                "gt" => ">",
                "lt" => "<",
                "ge" => "≥",
                "le" => "≤",
                "eq" => "=",
                "ne" => "≠",
                _ => bail!("bad comparator"),
            },
            e(2)?
        ),
        "absent" => format!("{} 부재 확인", s(0)),
        "temporal" => temporal(&a[0])?,
        "input" | "const" => format!("{}({})", s(0), s(1)),
        "add" => format!("({} + {})", e(0)?, e(1)?),
        "max" => format!("최댓값({}, {})", e(0)?, e(1)?),
        "min" => format!("최솟값({}, {})", e(0)?, e(1)?),
        "scale" => format!("{} × {}", e(0)?, s(1)),
        "divFloor" => format!("⌊{} / {}⌋", e(0)?, s(1)),
        "percentToBps" => format!("{} × 100bp", e(0)?),
        "applyRate" => format!("⌊{} × {} / 10000⌋", e(0)?, e(1)?),
        "ifAbsent" => format!(
            "{} 부재 확인 시 {}, 존재 시 {}, 미입력 시 두 값의 구간",
            s(0),
            e(1)?,
            e(2)?
        ),
        "count" => format!("명단 {}의 {} 소속 인원", s(0), a[1]),
        "lookup" => format!("표 {}의 {} (선택 키 {}, 기준일 {})", s(0), s(1), s(2), s(3)),
        x => bail!("unsupported IR node: {x}"),
    })
}

pub(super) fn check_nodes(node: &V, rules: &Index, tables: &Index, views: &Views) -> Result<()> {
    match node {
        V::Object(obj) => {
            let args = &node["args"];
            if matches!(node["op"].as_str(), Some("legalAssessment")) {
                render(node)?;
            }
            if node["op"] == "normValid" {
                ensure!(
                    array(args)?.len() == 1 && rules.contains_key(text(&args[0])?),
                    "unbound normValid"
                );
            }
            if node["op"] == "supportedBy" {
                let producer = rules
                    .get(nonblank(&args[0])?)
                    .context("unbound supportedBy")?;
                judgment(&args[1])?;
                let claims = array(&producer["conclusions"])?;
                ensure!(
                    array(args)?.len() == 2 && views.claims(claims, &args[1]),
                    "unsupported judgment for {}",
                    args[0]
                );
            }
            if node["op"] == "lookup" {
                let table = tables
                    .get(text(&args[0])?)
                    .context("unknown lookup table")?;
                let col = nonblank(&args[1])?;
                nonblank(&args[2])?;
                nonblank(&args[3])?;
                for row in array(&table["rows"])? {
                    ensure!(
                        row["values"][col].is_number()
                            && array(&row["keys"])?.len() == 1
                            && row["keys"][0][0] == args[2],
                        "unbound table column or key"
                    );
                }
            }
            for v in obj.values() {
                check_nodes(v, rules, tables, views)?;
            }
        }
        V::Array(xs) => {
            for v in xs {
                check_nodes(v, rules, tables, views)?;
            }
        }
        _ => {}
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn guard_reports_only_declared_selection_keys() {
        let q = json!({"op":"institution","args":["needed",["P"]]});
        let mut node = json!({"op":"guarded","args":[[],null,null],"stipulationKeys":[q]});
        let text = render(&node).unwrap();
        assert!(text.contains("needed") && text.contains("합의"));
        assert!(!text.contains("관찰(") && !text.contains("[]"));
        node["args"][0] = json!(["receipt"]);
        assert!(guard_basis(&node).unwrap().contains(" 또는 "));
        node["stipulationKeys"] = json!([]);
        assert!(!guard_basis(&node).unwrap().contains("합의"));
        node["args"][0] = json!([]);
        assert_eq!(guard_basis(&node).unwrap(), "선택 근거 없음");
        node["stipulationKeys"] = V::Null;
        assert!(render(&node).is_err());
    }

    #[test]
    fn legal_assessment_has_no_proof_policy() {
        let question = json!({"op":"legalAssessment","args":["priority","특별규정 적용"]});
        assert_eq!(
            render(&question).unwrap(),
            "법률 판단 특별규정 적용 (priority · 근거와 이유 필요)"
        );
        for args in [
            json!(["priority", ""]),
            json!(["priority", "question", "party"]),
        ] {
            let altered = json!({"op":"legalAssessment","args":args});
            assert!(
                check_nodes(&altered, &Index::new(), &Index::new(), &Views::default()).is_err()
            );
        }
        let mut altered = question;
        altered["burdenBearer"] = json!("party");
        assert!(check_nodes(&altered, &Index::new(), &Index::new(), &Views::default()).is_err());
    }
}
