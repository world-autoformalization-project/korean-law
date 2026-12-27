//! Static declarations in the Lean export. No case is evaluated here.
use super::{
    judgments::{judgment, position},
    level, nonblank,
    occurrences::Occurrences,
    time,
};
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};
use serde_json::json;

/// Metadata and computed indices are visible in the report. Only declared
/// semantic content can serve as the target of a source phrase.
pub(super) fn traceable(key: &str) -> Result<bool> {
    Ok(match key {
        "id" | "title" | "source" | "article" | "sha256" | "from" | "to" | "level"
        | "canonical" | "opposite" | "conflicts" | "judgmentLinks" | "validityUses"
        | "adaptationContext" => false,
        "pre"
        | "exc"
        | "closedHistory"
        | "transition"
        | "terminatesState"
        | "transitionExpiry"
        | "exerciseAt"
        | "establishedAt"
        | "effectiveUntil"
        | "supersedes"
        | "permanentSupersession"
        | "obligation"
        | "scopedEffect"
        | "roster"
        | "grouping"
        | "adaptedGrantEvent"
        | "effect"
        | "temporal"
        | "outputs"
        | "mutatis"
        | "derivedFrom"
        | "validity"
        | "delegation"
        | "authorizes"
        | "overrides"
        | "conclusions"
        | "rebuts"
        | "anchor"
        | "fiction"
        | "presumption"
        | "mandatory"
        | "protectedParty"
        | "enumeration"
        | "proponent"
        | "regime"
        | "category"
        | "commitments"
        | "norms"
        | "requiredClauses"
        | "normPremises"
        | "adaptedNorms"
        | "rank"
        | "coupled"
        | "references" => true,
        _ => bail!("unclassified rule field {key}"),
    })
}

fn names(v: &V) -> Result<String> {
    Ok(super::names(v)?.join(", "))
}

pub(super) fn table_row(row: &V) -> Result<String> {
    let mut keys = Vec::new();
    for pair in array(&row["keys"])? {
        let [key, value] = array(pair)?.as_slice() else {
            bail!("invalid selector")
        };
        keys.push(format!("{}={}", nonblank(key)?, nonblank(value)?));
    }
    let mut amounts = Vec::new();
    for (column, amount) in row["values"].as_object().context("table columns")? {
        ensure!(amount.is_number(), "invalid amount");
        amounts.push(format!("{column}={amount}원"));
    }
    ensure!(!amounts.is_empty(), "missing table values");
    Ok(format!(
        "- 원문 {} · {} · 선택 조건 {} · {}\n",
        nonblank(&row["source"])?,
        time::interval(row)?,
        if keys.is_empty() {
            "없음".to_owned()
        } else {
            keys.join(", ")
        },
        amounts.join(", ")
    ))
}

fn constraint(c: &V) -> Result<String> {
    let fields = c.as_object().context("input constraint")?;
    ensure!(fields.len() == 1, "ambiguous input constraint");
    let (kind, v) = fields.iter().next().context("empty input constraint")?;
    Ok(match kind.as_str() {
        "assessmentContext" => format!(
            "법률 판단 {}의 전제 사실 {}",
            nonblank(&v["assessment"])?,
            nonblank(&v["issue"])?
        ),
        "retired" => format!(
            "폐기 입력 {} · 대체 입력 {}",
            nonblank(&v["key"])?,
            names(&v["replacements"])?
        ),
        "tableKey" => format!(
            "표 {}의 선택 키 {}",
            nonblank(&v["table"])?,
            nonblank(&v["key"])?
        ),
        "nonnegative" => format!("{} · 음수 금지 {}", nonblank(&v["id"])?, names(&v["keys"])?),
        "redundant" => format!(
            "{} · 상세 입력 [{}]과 요약 입력 [{}]의 중복 경고",
            nonblank(&v["id"])?,
            names(&v["canonical"])?,
            names(&v["coarse"])?
        ),
        "ratio" => format!(
            "{} · {}에서 {}까지 증감률 {}의 오차 허용 범위 {}bp",
            nonblank(&v["id"])?,
            nonblank(&v["base"])?,
            nonblank(&v["target"])?,
            nonblank(&v["pct"])?,
            v["toleranceBps"].as_u64().context("ratio tolerance")?
        ),
        _ => bail!("unknown input constraint {kind}"),
    })
}

pub(super) fn module(m: &V) -> Result<String> {
    for key in m.as_object().context("module")?.keys() {
        ensure!(
            matches!(
                key.as_str(),
                "path"
                    | "title"
                    | "statuteId"
                    | "rules"
                    | "tables"
                    | "inputs"
                    | "stipulable"
                    | "aggregateCaps"
                    | "mutexes"
            ),
            "unclassified module field {key}"
        );
    }
    let mut out = format!(
        "\n법령 {} · 모듈 {}\n",
        nonblank(&m["statuteId"])?,
        nonblank(&m["path"])?
    );
    for input in array(&m["inputs"])? {
        out += &format!("- 입력 조건 {}\n", constraint(input)?);
    }
    for key in array(&m["stipulable"])? {
        out += &format!("- 외부 전제로 허용하는 판단 {}\n", judgment(key)?);
    }
    for cap in array(&m["aggregateCaps"])? {
        out += &format!(
            "- 공동 배분 범위 {} · 금액 {} · 한도 {}\n",
            nonblank(&cap["scopeRole"])?,
            nonblank(&cap["amountKey"])?,
            nonblank(&cap["capKey"])?
        );
        if !cap["entitlementId"].is_null() {
            out += &format!(
                "- {}의 배분 권리 근거 {}\n",
                nonblank(&cap["amountKey"])?,
                nonblank(&cap["entitlementId"])?
            );
        }
    }
    for mutex in array(&m["mutexes"])? {
        out += &format!(
            "- 동시 적용 한도 {}개 · 대상 {}\n",
            mutex["limit"].as_u64().context("mutex limit")?,
            names(&mutex["ruleIds"])?
        );
    }
    Ok(out)
}

fn label(rule: &V, field: &str) -> Result<&'static str> {
    let v = text(&rule[field])?;
    Ok(match (field, v) {
        ("rank", "constitution") => "헌법",
        ("rank", "statute") => "법률",
        ("rank", "presidentialDecree") => "대통령령",
        ("rank", "ministerialRule") => "부령",
        ("rank", "localOrdinance") => "조례",
        ("rank", "contract") => "계약",
        ("category", "conduct") => "행위 규범",
        ("category", "constitutive") => "구성 규범",
        ("category", "competence") => "권한 규범",
        ("category", "evidentiary") => "증거 규범",
        ("regime", "literalOnly") => "문언 한정",
        ("regime", "criminalStrict") => "형사 엄격해석",
        ("regime", "taxStrict") => "조세 엄격해석",
        ("regime", "civilFlexible") => "민사 탄력 해석",
        ("regime", "protectiveTeleological") => "보호 목적 해석",
        ("enumeration", "exhaustive") => "한정열거",
        ("enumeration", "illustrative") => "예시열거",
        _ => bail!("unknown {field} label {v}"),
    })
}

/// Compare the provenance supplied by Lean with the two independent rules.
/// The kernel determines which interpretations the combined path permits.
pub(super) fn check_adaptation(invoking: &V, model: &V, child: &V) -> Result<()> {
    let origin = |r: &V| {
        json!({"id":r["id"],"source":r["source"],"anchor":r["anchor"],
            "regime":r["regime"],"enumeration":r["enumeration"]})
    };
    let mut original = origin(model);
    original["commitments"] = model["commitments"].clone();
    let expected = json!({
        "invoking":origin(invoking),
        "model":original,
        "replacedClause":invoking["mutatis"]["replaceClause"]
    });
    ensure!(
        child["adaptationContext"] == expected
            && child["commitments"] == invoking["commitments"]
            && child["anchor"] == invoking["anchor"],
        "inconsistent adaptation context"
    );
    Ok(())
}

fn commitments(r: &V, title: &str) -> Result<String> {
    let mut out = String::new();
    for c in array(&r["commitments"])? {
        out += &format!(
            "- {title} [{}] {} → {} ({})\n",
            super::show(&c["status"]),
            super::show(&c["phrase"]),
            super::show(&c["choice"]),
            super::show(&c["rationale"])
        );
    }
    Ok(out)
}

pub(super) fn interpretations(r: &V) -> Result<String> {
    let Some(context) = r.get("adaptationContext") else {
        return commitments(r, "해석 선택");
    };
    let origin = |role: &str, title: &str| -> Result<String> {
        let source = &context[role];
        Ok(format!(
            "- {title} {} · 원문 {} · 판본 기준 {} · {} · {}\n",
            nonblank(&source["id"])?,
            nonblank(&source["source"])?,
            nonblank(&source["anchor"])?,
            label(source, "regime")?,
            if source["enumeration"].is_null() {
                "열거 방식 미분류"
            } else {
                label(source, "enumeration")?
            }
        ))
    };
    let mut out = origin("invoking", "준용을 정한 규칙")?;
    out += &commitments(r, "준용 조문의 해석 선택")?;
    out += &origin("model", "준용한 원규칙")?;
    out += &format!(
        "- 원형 요건 {}은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.\n",
        nonblank(&context["replacedClause"])?
    );
    out += &commitments(&context["model"], "원형 해석 참고")?;
    Ok(out)
}

pub(super) fn rule(r: &V) -> Result<String> {
    for key in r.as_object().context("rule")?.keys() {
        traceable(key)?;
    }
    let mut out = format!(
        "- {}(위계 {}) · {} · 강행성 {} · {} · 주장자 {}\n",
        label(r, "rank")?,
        level(r)?,
        label(r, "category")?,
        if r["mandatory"].as_bool().context("mandatory")? {
            "있음"
        } else {
            "없음"
        },
        label(r, "regime")?,
        nonblank(&r["proponent"])?
    );
    if let Some(route) = r.get("presumption") {
        ensure!(
            route == "exception" && r["fiction"].is_null() && r["exc"].is_object(),
            "invalid presumption declaration"
        );
        out += "- 법정 추정의 반증 경로는 이 규칙의 예외 조건입니다.\n";
    }
    if !r["protectedParty"].is_null() {
        out += &format!("- 보호 대상 {}\n", nonblank(&r["protectedParty"])?);
    }
    if !r["enumeration"].is_null() {
        out += &format!("- 열거 방식 {}\n", label(r, "enumeration")?);
    }
    for (key, title) in [("references", "참조"), ("authorizes", "위임 사항")] {
        if !array(&r[key])?.is_empty() {
            out += &format!("- {title} {}\n", names(&r[key])?);
        }
    }
    let delegation = &r["delegation"];
    if !delegation.is_null() {
        out += &format!(
            "- 위임 근거 {} · 사항 {} · 범위 {}\n",
            nonblank(&delegation["parentId"])?,
            nonblank(&delegation["subject"])?,
            nonblank(&delegation["scope"])?
        );
    }
    let m = &r["mutatis"];
    if !m.is_null() {
        out += &format!(
            "- 준용 대상 {} · 대체할 요건 {} · 전개 규칙 {}\n",
            nonblank(&m["targetRuleId"])?,
            nonblank(&m["replaceClause"])?,
            nonblank(&m["derivedRuleId"])?
        );
        if !m["newOverrideTarget"].is_null() {
            out += &format!(
                "- 준용 후 우선 적용의 상대 규칙 {}\n",
                nonblank(&m["newOverrideTarget"])?
            );
        }
    }
    Ok(out)
}

pub(super) fn comparisons(r: &V, uses: &Occurrences) -> Result<String> {
    let mut out = String::new();
    for (key, title) in [
        ("canonical", "대조용 표준 지위"),
        ("opposite", "대조용 대립 지위"),
    ] {
        if !r[key].is_null() && r[key] != r["effect"] {
            out += &format!("- {title} · {}\n", position(&r[key])?);
        }
    }
    if !array(&r["conflicts"])?.is_empty() {
        out += &format!("- 충돌 후보 {}\n", names(&r["conflicts"])?);
    }
    out += &uses.describe();
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn table_rows_show_their_own_source_dates_and_full_amounts() {
        let mut row = json!({
            "source":"record", "from":"2024-02-29", "to":"2026-03-01",
            "keys":[["area","A"]], "values":{"fee":9007199254740993_i64}
        });
        let text = table_row(&row).unwrap();
        for term in [
            "원문 record",
            "2024-02-29부터 2026-03-01까지 (종료일 제외)",
            "area=A",
            "fee=9007199254740993원",
        ] {
            assert!(text.contains(term), "{term}");
        }
        row["to"] = V::Null;
        assert!(table_row(&row).unwrap().contains("종료일 미정"));
        row["keys"] = json!([["area", "A", "extra"]]);
        assert!(table_row(&row).is_err());
    }

    #[test]
    fn a_presumption_points_to_an_existing_rebuttal_and_excludes_fiction() {
        let mut r = json!({
            "rank":"statute", "level":5, "category":"evidentiary", "mandatory":true,
            "proponent":"holder", "regime":"literalOnly", "references":[], "authorizes":[],
            "presumption":"exception"
        });
        assert!(rule(&r).is_err());
        r["exc"] = json!({"op":"fact","args":["contrary"]});
        assert!(rule(&r).unwrap().contains("추정"));
        assert!(traceable("presumption").unwrap());
        r["fiction"] = json!("fiction");
        assert!(rule(&r).is_err());
        r["fiction"] = V::Null;
        r["presumption"] = json!("unspecified");
        assert!(rule(&r).is_err());
    }

    #[test]
    fn rule_context_keeps_adaptations_and_authorization_visible() {
        let mut r = json!({
            "rank":"presidentialDecree", "level":4, "category":"competence", "mandatory":false,
            "proponent":"holder", "regime":"literalOnly", "protectedParty":"tenant",
            "enumeration":"exhaustive", "references":["prior"], "authorizes":["threshold"],
            "mutatis":{"targetRuleId":"target", "derivedRuleId":"derived",
                "replaceClause":"consent", "newOverrideTarget":"exception"}
        });
        let s = rule(&r).unwrap();
        for term in [
            "대통령령",
            "위계 4",
            "권한 규범",
            "강행성 없음",
            "holder",
            "문언 한정",
            "tenant",
            "한정열거",
            "prior",
            "threshold",
            "target",
            "derived",
            "consent",
            "exception",
        ] {
            assert!(s.contains(term), "{term}");
        }
        r["regime"] = json!("conduct");
        assert!(rule(&r).is_err());
        r["regime"] = json!("literalOnly");
        r["newCondition"] = json!(true);
        assert!(rule(&r).is_err());
        assert!(!traceable("title").unwrap());
        assert!(!traceable("judgmentLinks").unwrap());
        assert!(!traceable("validityUses").unwrap());
        assert!(traceable("references").unwrap());
    }

    #[test]
    fn module_scope_and_external_premises_are_visible() {
        let key = json!({"op":"institution","args":["eligible",["owner"]]});
        let mut m = json!({
            "path":"fixture", "statuteId":"sample",
            "stipulable":[key], "mutexes":[{"limit":2,"ruleIds":["first","second","third"]}],
            "aggregateCaps":[{"scopeRole":"pool","amountKey":"principal","capKey":"total","entitlementId":"grant"}],
            "inputs":[
                {"assessmentContext":{"assessment":"question","issue":"raised"}},
                {"retired":{"key":"obsolete","replacements":["replacement"]}},
                {"tableKey":{"table":"brackets","key":"district"}},
                {"nonnegative":{"id":"positive","keys":["amount"]}},
                {"redundant":{"id":"warning","canonical":["detail"],"coarse":["summary"]}},
                {"ratio":{"id":"change","base":"before","target":"after","pct":"increase","toleranceBps":25}}
            ]
        });
        let s = module(&m).unwrap();
        for term in [
            "eligible",
            "owner",
            "한도 2개",
            "first",
            "third",
            "pool",
            "principal",
            "total",
            "grant",
            "question",
            "raised",
            "obsolete",
            "replacement",
            "brackets",
            "district",
            "positive",
            "amount",
            "warning",
            "detail",
            "summary",
            "change",
            "before",
            "after",
            "increase",
            "25bp",
        ] {
            assert!(s.contains(term), "{term}");
        }
        m["newTerm"] = json!([]);
        assert!(module(&m).is_err());
        let links = json!({"conflicts":["competing"], "judgmentLinks":[
            {"site":"/exc","kind":"readsJudgment","negative":true,"producers":["producer"],
             "stipulable":true, "key":key}
        ]});
        let rendered = comparisons(&links, &Occurrences::parse(&links).unwrap()).unwrap();
        for term in [
            "competing",
            "판단 참조 /exc (부정)",
            "producer",
            "eligible",
            "외부 전제 허용",
        ] {
            assert!(rendered.contains(term), "{term}");
        }
    }
}
