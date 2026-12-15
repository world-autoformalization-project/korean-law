//! Render the exported executable tree. A human still reviews legal equivalence.
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};
use std::collections::{BTreeMap, BTreeSet};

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

fn show(v: &V) -> String {
    v.as_str()
        .map(str::to_owned)
        .unwrap_or_else(|| v.to_string())
}

fn validity_label(status: &V) -> Result<&str> {
    let value = nonblank(status)?;
    let label = value
        .strip_prefix("LexKernel.LegalValidity.")
        .unwrap_or(value);
    ensure!(
        matches!(label, "valid" | "void")
            || label
                .strip_prefix("pendingVoid")
                .is_some_and(|args| args.starts_with(char::is_whitespace)
                    && args.trim().starts_with('"')
                    && args.ends_with('"')),
        "invalid act validity"
    );
    Ok(label)
}

fn judgment(node: &V) -> Result<String> {
    let args = array(&node["args"])?;
    Ok(match (text(&node["op"])?, args.as_slice()) {
        ("position", [p]) => {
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
                        label +=
                            &format!(" · 사건 {} · 대상 {}", nonblank(case)?, nonblank(object)?);
                    }
                    label += "]";
                }
            }
            label
        }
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
pub(crate) fn conclusions(rule: &V) -> Result<Vec<String>> {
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
            validity = Some(validity_label(&node["args"][1])?);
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
            Some(validity_label(projected)?) == validity
        },
        "inconsistent validity projection {id}"
    );
    Ok(labels)
}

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

fn render(v: &V) -> Result<String> {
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
        "lookup" => format!("표 {}의 {} (지역 {}, 기준일 {})", s(0), s(1), s(2), s(3)),
        x => bail!("unsupported IR node: {x}"),
    })
}
fn day_point(point: &V) -> Result<&str> {
    if point == "asOf" {
        return Ok("평가일");
    }
    if let Some(v) = point.get("fixed") {
        return date(&v["date"]);
    }
    nonblank(&point["event"]["key"])
}

fn temporal(t: &V) -> Result<String> {
    if let Some(v) = t.get("dayLE") {
        let a = day_point(&v["earlier"])?;
        let b = day_point(&v["later"])?;
        let n = v["days"].as_u64().context("day offset")?;
        return Ok(if n == 0 {
            format!("{a} ≤ {b}")
        } else {
            format!("{a} + {n}일 ≤ {b}")
        });
    }
    if let Some(v) = t.get("nextDay") {
        let keys = array(&v["keys"])?
            .iter()
            .map(nonblank)
            .collect::<Result<Vec<_>>>()?;
        ensure!(!keys.is_empty(), "empty next-day events");
        let reference = if v["byEvent"].is_null() {
            "평가일"
        } else {
            nonblank(&v["byEvent"])?
        };
        let start = if keys.len() == 1 {
            keys[0].to_owned()
        } else {
            format!("{} 중 가장 늦은 날", keys.join(", "))
        };
        return Ok(format!(
            "기준일({reference})이 {start}의 익일 0시 이후(해당 시각 포함)"
        ));
    }
    if let Some(v) = t.get("onOrBefore") {
        return Ok(format!(
            "{}이(가) {} 당일 또는 그 이전",
            nonblank(&v["earlier"])?,
            nonblank(&v["later"])?
        ));
    }
    if let Some(v) = t.get("elapsed") {
        return Ok(format!(
            "{}부터 {}개월 경과 (초일 불산입)",
            show(&v["event"]),
            v["months"]
        ));
    }
    if let Some(v) = t.get("duration") {
        return Ok(format!("존속기간 {}개월", v["months"]));
    }
    if let Some(v) = t.get("window") {
        return Ok(format!(
            "{} 기준 {}~{}개월 전 구간에 {} 발생(평가일까지)",
            show(&v["expiry"]),
            v["startMonths"],
            v["endMonths"],
            nonblank(&v["event"])?
        ));
    }
    bail!("unknown temporal effect")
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

fn multiple_provisions(article: &str) -> bool {
    let mut previous_is_digit = false;
    let mut counts = [0; 2];
    for c in article.chars() {
        if previous_is_digit && matches!(c, '조' | '항') {
            counts[usize::from(c == '항')] += 1;
        }
        previous_is_digit = c.is_ascii_digit();
    }
    article.contains('·') || counts.iter().any(|n| *n > 1)
}

// Audit the complete serialized edge. A correlative reverses the roles
// but preserves the action, qualifiers, and scopes, including their order.
fn claims_judgment(claims: &[V], key: &V) -> bool {
    if claims.contains(key) {
        return true;
    }
    if key["op"] != "position" {
        return false;
    }
    let mut reversed = key.clone();
    let p = &mut reversed["args"][0];
    let kind = match p["kind"].as_str() {
        Some("claim") => "duty",
        Some("duty") => "claim",
        Some("power") => "liability",
        Some("liability") => "power",
        Some("immunity") => "disability",
        Some("disability") => "immunity",
        Some(k @ ("privilege" | "noRight")) => {
            let opposite = if k == "privilege" {
                "noRight"
            } else {
                "privilege"
            };
            p["polarity"] = match p["polarity"].as_str() {
                Some("do") => "refrain",
                Some("refrain") => "do",
                _ => return false,
            }
            .into();
            opposite
        }
        _ => return false,
    };
    p["kind"] = kind.into();
    let actor = p["actor"].take();
    p["actor"] = p["counterparty"].take();
    p["counterparty"] = actor;
    claims.contains(&reversed)
}

fn check_nodes(node: &V, rules: &Index, tables: &Index) -> Result<()> {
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
                    array(args)?.len() == 2 && claims_judgment(claims, &args[1]),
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
                check_nodes(v, rules, tables)?;
            }
        }
        V::Array(xs) => {
            for v in xs {
                check_nodes(v, rules, tables)?;
            }
        }
        _ => {}
    }
    Ok(())
}

pub(crate) fn condition_dependencies(rule: &V) -> BTreeSet<(&str, &str)> {
    fn visit<'a>(node: &'a V, found: &mut BTreeSet<(&'a str, &'a str)>) {
        if let Some(op @ ("normValid" | "supportedBy")) = node["op"].as_str() {
            if let Some(target) = node["args"][0].as_str() {
                found.insert((op, target));
            }
        }
        if let Some(args) = node["args"].as_array() {
            for child in args {
                visit(child, found);
            }
        }
    }
    let mut found = BTreeSet::new();
    visit(&rule["pre"], &mut found);
    visit(&rule["exc"], &mut found);
    found
}

// Check the grouping identity, leaving the arithmetic and path support to Lean.
fn check_payments(rules: &Index) -> Result<()> {
    let mut owners = BTreeMap::new();
    for (&id, rule) in rules {
        let spec = &rule["obligation"];
        let Some(amount) = spec.get("amountKey") else {
            continue;
        };
        let key = nonblank(amount)?;
        let paths = array(&spec["performances"])?;
        ensure!(
            !paths.is_empty() && !rule["outputs"][key].is_null(),
            "missing principal or payment paths for {id}"
        );
        let mut seen = BTreeSet::new();
        for path in paths {
            let producer = nonblank(&path["rule"])?;
            let act = rules.get(producer).context("unknown payment producer")?;
            let event = nonblank(&path["event"])?;
            ensure!(
                event != "asOf" && act["exerciseAt"] == event && !act["outputs"][key].is_null(),
                "unbound payment event or amount for {producer}"
            );
            judgment(&path["key"])?;
            ensure!(
                seen.insert((producer, path["key"].to_string())),
                "duplicate payment path for {producer}"
            );
            if let Some(owner) = owners.insert(event, id) {
                ensure!(owner == id, "payment {event} reused by {owner} and {id}");
            }
        }
    }
    Ok(())
}

// The exported key is already canonical. Lean checks correlative positions
// and the scope of every assignment before the dated selection.
fn check_norms(rules: &Index) -> Result<()> {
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
                ensure!(
                    claims_judgment(claims, key),
                    "undeclared norm conclusion {id}"
                );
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

pub fn validate(ir: &V) -> Result<()> {
    ensure!(ir["schema"] == "lexkernel/1", "IR version");
    let mut rules = BTreeMap::new();
    let mut paths = BTreeSet::new();
    let mut tables = BTreeMap::new();
    let mut derived = BTreeSet::new();
    ensure!(!array(&ir["modules"])?.is_empty(), "empty registry");
    for m in array(&ir["modules"])? {
        nonblank(&m["title"])?;
        nonblank(&m["statuteId"])?;
        for table in array(&m["tables"])? {
            ensure!(
                tables.insert(nonblank(&table["id"])?, table).is_none()
                    && !array(&table["rows"])?.is_empty(),
                "duplicate or empty table"
            );
        }
        let path = text(&m["path"])?;
        ensure!(
            paths.insert(path) && !array(&m["rules"])?.is_empty(),
            "empty or duplicate module"
        );
        let (tier, slug) = path.split_once('/').context("law path")?;
        ensure!(
            slug.split('_').all(|s| !s.is_empty())
                && slug
                    .chars()
                    .all(|c| c.is_ascii_lowercase() || c == '_' || c.is_ascii_digit()),
            "bad slug"
        );
        let (rank, level) = match tier {
            "statutes" => ("statute", 5),
            "decrees" => ("presidentialDecree", 4),
            "constitution" => ("constitution", 6),
            "ministerial_rules" => ("ministerialRule", 3),
            _ => bail!("tier"),
        };
        for r in array(&m["rules"])? {
            let id = nonblank(&r["id"])?;
            nonblank(&r["anchor"])?;
            nonblank(&r["title"])?;
            conclusions(r)?;
            ensure!(rules.insert(id, r).is_none(), "duplicate {id}");
            ensure!(
                r["rank"] == rank && r["level"] == level,
                "wrong tier or level {id}"
            );
            if !r["mutatis"].is_null() {
                ensure!(
                    derived.insert(nonblank(&r["mutatis"]["derivedRuleId"])?),
                    "duplicate derivation {id}"
                );
            }
            let article = nonblank(&r["article"])?;
            ensure!(
                !multiple_provisions(article) || !text(&r["coupled"])?.trim().is_empty(),
                "atomicity {id}"
            );
            array(&r["overrides"])?;
        }
        // The enacted office title is not a reference to a court decision.
        let all = m.to_string().replace("대법원장", " ");
        for forbidden in [
            "대법원",
            "전원합의체",
            "헌재",
            "판례",
            "다수설",
            "소수설",
            "통설",
            "학설",
        ] {
            ensure!(!all.contains(forbidden), "interpretive leakage in {path}");
        }
        ensure!(
            !all.split(|c: char| !c.is_ascii_digit() && !('가'..='힣').contains(&c))
                .any(case_number),
            "case citation {path}"
        );
    }
    check_nodes(&ir["modules"], &rules, &tables)?;
    check_payments(&rules)?;
    check_norms(&rules)?;
    for m in array(&ir["modules"])? {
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
            let amount = nonblank(&cap["amountKey"])?;
            let limit = nonblank(&cap["capKey"])?;
            ensure!(
                rules
                    .values()
                    .any(|r| !r["outputs"][amount].is_null() && !r["outputs"][limit].is_null()),
                "unbound aggregate cap outputs"
            );
        }
    }
    for (&id, r) in &rules {
        if !r["derivedFrom"].is_null() && !derived.contains(id) {
            let base = rules
                .get(text(&r["derivedFrom"])?)
                .context("unbound revision base")?;
            let refs = array(&r["references"])?;
            ensure!(
                base["id"] != r["id"]
                    && base["source"] == r["source"]
                    && refs.contains(&base["id"])
                    && condition_dependencies(r)
                        .iter()
                        .any(|(op, k)| *op == "supportedBy" && refs.iter().any(|v| v == *k)),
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
        for k in array(&r["references"])? {
            ensure!(rules.contains_key(text(k)?), "broken reference {id} {k}")
        }
        for e in array(&r["overrides"])? {
            let t = rules.get(text(&e["target"])?).context("override target")?;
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
            ensure!(r["id"] != t["id"], "self override");
            if e["reason"] == "lexSuperior" {
                ensure!(level(r)? > level(t)?, "not superior {id}");
            }
            if e["kind"] == "invalidate" {
                ensure!(level(r)? >= level(t)?, "invalid rank {id}")
            }
        }
        if !r["delegation"].is_null()
            || matches!(text(&r["rank"])?, "presidentialDecree" | "ministerialRule")
        {
            let d = &r["delegation"];
            let p = rules
                .get(text(&d["parentId"])?)
                .context("missing delegation")?;
            ensure!(
                level(p)? > level(r)?
                    && array(&p["authorizes"])?.contains(&d["subject"])
                    && !text(&d["scope"])?.trim().is_empty()
                    && !text(&d["subject"])?.trim().is_empty(),
                "invalid delegation {id}"
            );
        }
        for k in array(&r["conflicts"])? {
            let other = rules.get(text(k)?).context("missing conflict target")?;
            ensure!(
                array(&other["conflicts"])?.contains(&r["id"]),
                "asymmetric conflict {id}"
            );
            ensure!(
                [(*r, *other), (*other, *r)]
                    .iter()
                    .any(|(a, b)| a["overrides"]
                        .as_array()
                        .unwrap()
                        .iter()
                        .any(|e| e["target"] == b["id"])),
                "unresolved conflict {id}"
            );
        }
    }
    Ok(())
}

fn case_number(token: &str) -> bool {
    let tail = token.trim_start_matches(|c: char| c.is_ascii_digit());
    let digits = token.len() - tail.len();
    let part = tail.trim_end_matches(|c: char| c.is_ascii_digit());
    matches!(digits, 2 | 4)
        && part.len() < tail.len()
        && matches!(
            part,
            "다" | "카" | "두" | "도" | "헌바" | "헌마" | "헌라" | "마" | "가합"
        )
}

pub(crate) fn date(v: &V) -> Result<&str> {
    let s = text(v)?;
    ensure!(
        s.len() == 10
            && s.is_ascii()
            && s.bytes().enumerate().all(|(i, c)| if i == 4 || i == 7 {
                c == b'-'
            } else {
                c.is_ascii_digit()
            }),
        "bad ISO date {s}"
    );
    let year: u32 = s[..4].parse()?;
    let month: u32 = s[5..7].parse()?;
    let day: u32 = s[8..].parse()?;
    let max = match month {
        2 if year.is_multiple_of(4) && (!year.is_multiple_of(100) || year.is_multiple_of(400)) => {
            29
        }
        2 => 28,
        4 | 6 | 9 | 11 => 30,
        1..=12 => 31,
        _ => 0,
    };
    ensure!(
        year > 0 && (1..=max).contains(&day),
        "bad calendar date {s}"
    );
    Ok(s)
}

/// Verified comparison material is retained by rule identity. Presentation
/// headings and the reviewer's decision never delimit the source of a review.
pub struct RuleComparison<'a> {
    pub id: &'a str,
    pub rule: &'a V,
    pub source: V,
    body: String,
    trace: Vec<String>,
}

impl RuleComparison<'_> {
    pub fn render(&self, label: Option<&str>) -> String {
        let mut rendered = self.body.clone();
        for line in &self.trace {
            rendered += &format!("{line} · {}\n", label.unwrap_or("검토 대기"));
        }
        rendered
    }
}

pub struct Comparison<'a> {
    title: &'a str,
    rules: Vec<RuleComparison<'a>>,
    tables: String,
}

impl Comparison<'_> {
    pub fn sections(&self) -> &[RuleComparison<'_>] {
        &self.rules
    }

    pub fn render(&self, labels: &BTreeMap<String, &str>) -> String {
        let summary = if self.rules.iter().any(|r| labels.contains_key(r.id)) {
            "법률적 의미에 대한 검토 상태는 규칙별 대조 항목에 표시합니다."
        } else {
            "법률적 의미 일치는 검토 대기 중입니다."
        };
        let mut out = format!(
            "# {} 원문 대조\n\n기계 검사는 원문 해시와 표현식 연결을 확인합니다. {summary}\n",
            self.title
        );
        for rule in &self.rules {
            out.push('\n');
            out += &rule.render(labels.get(rule.id).copied());
        }
        out + &self.tables
    }
}

pub fn report<'a>(m: &'a V, sources: &V, links: &V) -> Result<Comparison<'a>> {
    let mut seen = BTreeSet::new();
    let mut rules = Vec::new();
    let title = text(&m["title"])?;
    let mut records = BTreeMap::new();
    for src in array(sources)? {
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
        let digest = crate::port::digest(body);
        ensure!(
            src["verbatimHash"] == digest
                && src["statuteId"] == m["statuteId"]
                && !body.trim().is_empty(),
            "source drift {}",
            src["id"]
        );
        ensure!(
            records.insert(text(&src["id"])?, src).is_none(),
            "duplicate source"
        );
    }
    for r in array(&m["rules"])? {
        let src = records.get(text(&r["source"])?).context("unbound rule")?;
        for (a, b) in [
            ("rank", "rank"),
            ("article", "articlePath"),
            ("from", "effectiveFrom"),
            ("to", "effectiveTo"),
            ("sha256", "verbatimHash"),
        ] {
            ensure!(r[a] == src[b], "{} differs in {a}", r["id"]);
        }
        let id = text(&r["id"])?;
        seen.insert(text(&src["id"])?);
        let body = text(&src["verbatimText"])?;
        let mut out = format!(
            "## {id} · {} — {}\n\n> {body}\n\n원문 {} · SHA-256 {}\n\n",
            show(&r["article"]),
            show(&r["title"]),
            show(&src["id"]),
            show(&r["sha256"])
        );
        out += &format!(
            "- 적용 기준 {} · {}부터 {}까지(종료일 제외)\n- 요건 {}\n- 예외 {}\n",
            show(&r["anchor"]),
            show(&r["from"]),
            r["to"].as_str().unwrap_or("미정"),
            render(&r["pre"])?,
            render(&r["exc"])?
        );
        for (field, label) in [
            ("norms", "지지 규범"),
            ("normPremises", "추가 요건으로 지지를 요구하는 규범"),
            ("adaptedNorms", "준용 전개 경로가 지지하는 규범"),
        ] {
            if let Some(items) = r.get(field) {
                for n in array(items)? {
                    out += &format!(
                        "- {label} {} · {}\n",
                        nonblank(&n["id"])?,
                        judgment(&n["key"])?
                    );
                }
            }
        }
        if !r["temporal"].is_null() {
            out += &format!("- 시간 효과 {}\n", temporal(&r["temporal"])?);
        }
        if let Some(k) = r.get("adaptedGrantEvent") {
            out += &format!("- 준용 권능 취득 사건 {}\n", nonblank(k)?);
        }
        if let Some(spec) = r.get("roster") {
            out += &format!(
                "- 명단 {} · 분류 {} · 단일 구성원 분류 {} · 지분 가중치 {}\n",
                nonblank(&spec["id"])?,
                spec["classes"],
                spec["unique"],
                spec["weights"]
            );
        }
        if let Some(g) = r.get("grouping") {
            out += &format!(
                "- 배분 단위 동일 {} 또는 동일 {} · 합산 {} · 공통 사실 {} · 공통 사건 {}\n",
                nonblank(&g["identityRole"])?,
                nonblank(&g["groupRole"])?,
                nonblank(&g["sumKey"])?,
                g["uniformFacts"],
                g["uniformEvents"]
            );
        }
        if let Some(spec) = r.get("scopedEffect") {
            out += &format!(
                "- 주결론의 효력 범위 {} · 대상 {} · 관할 {} · 효력 기산 사건 {} · 발생 사건 {}\n",
                spec["persons"],
                nonblank(&spec["objectId"])?,
                nonblank(&spec["jurisdiction"])?,
                nonblank(&spec["beginsEvent"])?,
                nonblank(&spec["occursEvent"])?
            );
        }
        if let Some(spec) = r.get("obligation") {
            out += &format!(
                "- 추적 의무 {} · 대상 {} · 관할 {}\n",
                judgment(&serde_json::json!({"op":"position","args":[spec["duty"]]}))?,
                nonblank(&spec["objectId"])?,
                nonblank(&spec["jurisdiction"])?,
            );
            if let Some(accrual) = spec.get("accrual") {
                out += &format!(
                    "- 발생 기준 {} + {}일 · 판본 종료 후 {} · 위반 확인 경과일 {}\n",
                    nonblank(&accrual["trigger"]["event"])?,
                    accrual["trigger"]["days"]
                        .as_u64()
                        .context("invalid trigger delay")?,
                    nonblank(&accrual["onExpiry"])?,
                    accrual["violationAfter"]
                );
                if !accrual["alternative"].is_null() {
                    let alt = &accrual["alternative"];
                    out += &format!(
                        "- {}일 내 {} 기록 시 발생 기준 {} + {}일\n",
                        alt["withinDays"],
                        nonblank(&alt["event"])?,
                        nonblank(&alt["trigger"]["event"])?,
                        alt["trigger"]["days"]
                    );
                }
            }
            if let Some(key) = spec.get("amountKey") {
                out += &format!("- 원금과 이행액 출력 {}\n", nonblank(key)?);
                out +=
                    "- 같은 이행 사건은 한 번만 합산하며 금액이 다르면 가능한 범위를 표시합니다.\n";
            }
            let describe = |path: &V, label: &str| -> Result<String> {
                Ok(format!(
                    "- {} 경로 {} · {}\n",
                    label,
                    nonblank(&path["rule"])?,
                    judgment(&path["key"])?,
                ))
            };
            for (field, label) in [("performances", "이행"), ("releases", "별도 소멸")] {
                for path in array(&spec[field])? {
                    out += &describe(path, label)?;
                    if field == "performances" && spec.get("amountKey").is_some() {
                        out += &format!("  - 이행 사건 {}\n", nonblank(&path["event"])?);
                    }
                }
            }
            if let Some(transfers) = spec.get("transfers") {
                for t in array(transfers)? {
                    out += &describe(&t["path"], "이전")?;
                    out += &format!(
                        "- 이전 후 의무자 {} · 상대방 {}\n",
                        nonblank(&t["debtor"])?,
                        nonblank(&t["creditor"])?,
                    );
                }
            }
            if !spec["violation"].is_null() {
                out += &describe(&spec["violation"], "위반")?;
            }
        }
        if let Some(spec) = r.get("transition") {
            out += &format!(
                "- 상태 전이 {}의 권능으로 {} → {} · 대상 {} · 관할 {} · 행위 {} ({}) · {}부터 {}개월 · 관찰 {} · 적법성 {}\n",
                nonblank(&spec["power"])?, nonblank(&spec["actor"])?, nonblank(&spec["recipient"])?,
                nonblank(&spec["objectId"])?, nonblank(&spec["jurisdiction"])?, nonblank(&spec["act"])?,
                nonblank(&spec["exercise"])?, nonblank(&spec["event"])?,
                spec["afterMonths"].as_u64().context("invalid transition delay")?,
                nonblank(&spec["observed"])?, spec["lawful"].as_str().unwrap_or("미지정")
            );
        }
        if let Some(event) = r.get("establishedAt") {
            out += &format!("- 지위 개시 당시 요건 {}\n", nonblank(event)?);
        }
        if let Some(event) = r.get("exerciseAt") {
            out += &format!("- 행사 당시 권능과 요건 {}\n", nonblank(event)?);
        }
        if let Some(end) = r.get("effectiveUntil") {
            out += &format!("- 효력 종료 사건 {} (종료일 제외)\n", nonblank(end)?);
        }
        if r["permanentSupersession"] == true {
            out += "- 대체 효력 발생 후 원래 효과는 종기에도 회복되지 않음\n";
        }
        if let Some(ids) = r.get("supersedes") {
            out += &format!(
                "- 상태 효과 대체 {}\n",
                array(ids)?
                    .iter()
                    .map(nonblank)
                    .collect::<Result<Vec<_>>>()?
                    .join(", ")
            );
        }
        for label in conclusions(r)? {
            out += &format!("- 도출 {label}\n");
        }
        for (k, v) in r["outputs"].as_object().context("outputs")? {
            out += &format!("- 산식 {k} = {}\n", render(v)?);
        }
        for (key, label) in [
            ("fiction", "간주"),
            ("derivedFrom", "원규칙"),
            ("delegation", "위임 근거"),
            ("coupled", "공통 원문 사유"),
        ] {
            if !r[key].is_null() {
                out += &format!(
                    "- {label} {}\n",
                    show(&r[key]).replace("LexKernel.LegalValidity.", "")
                );
            }
        }
        for j in array(&r["rebuts"])? {
            out += &format!("- 반박 {}\n", judgment(j)?);
        }
        for edge in array(&r["overrides"])? {
            out += &format!(
                "- {} {} · {}\n",
                if edge["kind"] == "exclude" {
                    "적용 배제"
                } else {
                    "무효화"
                },
                show(&edge["target"]),
                show(&edge["reason"])
            );
        }
        for c in array(&r["commitments"])? {
            out += &format!(
                "- 해석 선택 [{}] {} → {} ({})\n",
                show(&c["status"]),
                show(&c["phrase"]),
                show(&c["choice"]),
                show(&c["rationale"])
            );
        }
        ensure!(!array(&links[id])?.is_empty(), "empty trace {id}");
        let mut trace = Vec::new();
        for link in array(&links[id]).with_context(|| format!("{id} missing trace"))? {
            let phrase = text(&link["phrase"])?;
            let path = text(&link["path"])?;
            let target = r.pointer(path).context("invalid trace path")?;
            ensure!(
                !phrase.trim().is_empty()
                    && matches!(
                        path.split('/').nth(1),
                        Some(
                            "pre"
                                | "transition"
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
                                | "exc"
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
                                | "mandatory"
                                | "protectedParty"
                                | "enumeration"
                                | "proponent"
                                | "regime"
                                | "category"
                                | "commitments"
                                | "norms"
                                | "normPremises"
                                | "adaptedNorms"
                        )
                    )
                    && body.contains(phrase)
                    && !target.is_null()
                    && target == &link["expected"],
                "review required at {id}{path} for {phrase}"
            );
            trace.push(format!(
                "- 대조 항목 ‘{phrase}’ → `{path}` = `{}`",
                show(target)
            ));
        }
        rules.push(RuleComparison {
            id,
            rule: r,
            source: (*src).clone(),
            body: out,
            trace,
        });
    }
    ensure!(seen.len() == records.len(), "unmapped source");
    let mut out = String::new();
    for t in array(&m["tables"])? {
        out += &format!("\n## 지역별 기준표 {}\n", show(&t["id"]));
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
            let src = records.get(text(&row["source"])?).context("table source")?;
            ensure!(
                src["effectiveFrom"] == row["from"] && src["effectiveTo"] == row["to"],
                "table date drift"
            );
            out += &format!(
                "\n- {} {} {}원",
                show(&row["from"]),
                row["keys"],
                row["values"]
            );
        }
        out.push('\n');
    }
    Ok(Comparison {
        title,
        rules,
        tables: out,
    })
}

#[cfg(test)]
mod conclusion_tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn one_payment_event_has_one_owner_and_can_have_multiple_grounds() {
        let payment = json!({"exerciseAt":"wire","outputs":{"due":{}}});
        let claim = json!({"op":"institution","args":["paid",["loan"]]});
        let loan = json!({"outputs":{"due":{}},"obligation":{"amountKey":"due","performances":[
            {"event":"wire","rule":"a","key":claim},
            {"event":"wire","rule":"b","key":claim}
        ]}});
        let check = |debt: &V, b: &V| {
            check_payments(&Index::from([("loan", debt), ("a", &payment), ("b", b)]))
        };
        check(&loan, &payment).unwrap();
        let mut changed = loan.clone();
        changed["obligation"]["performances"][1]["rule"] = json!("a");
        assert!(check(&changed, &payment).is_err());
        assert!(check(&loan, &json!({"exerciseAt":"other","outputs":{"due":{}}})).is_err());
        assert!(check(&loan, &json!({"exerciseAt":"wire","outputs":{}})).is_err());
        let two = Index::from([
            ("loan", &loan),
            ("second", &loan),
            ("a", &payment),
            ("b", &payment),
        ]);
        assert!(check_payments(&two).is_err());
    }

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
        assert!(validity_label(&json!("LexKernel.LegalValidity.pendingVoid \"cure\"")).is_ok());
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
            assert!(check_nodes(&altered, &Index::new(), &Index::new()).is_err());
        }
        let mut altered = question;
        altered["burdenBearer"] = json!("party");
        assert!(check_nodes(&altered, &Index::new(), &Index::new()).is_err());
    }

    #[test]
    fn position_edges_bind_both_parties_and_the_complete_action() {
        let key = json!({"op":"position","args":[{"kind":"claim","actor":"a","counterparty":"b",
            "action":"return","polarity":"do","qualifiers":[["asset","one"]]}]});
        let mut other = key.clone();
        other["args"][0]["kind"] = json!("duty");
        other["args"][0]["actor"] = json!("b");
        other["args"][0]["counterparty"] = json!("a");
        let valid = |key: &V, c: &V| {
            let r = json!({"conclusions":[c],"norms":[{"id":"n","key":key}]});
            let rules = Index::from([("producer", &r)]);
            let edge = json!({"op":"supportedBy","args":["producer",key]});
            let norm = check_norms(&rules).is_ok();
            assert_eq!(norm, check_nodes(&edge, &rules, &Index::new()).is_ok());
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
        let mut privilege = key;
        privilege["args"][0]["kind"] = json!("privilege");
        other["args"][0]["kind"] = json!("noRight");
        assert!(!valid(&privilege, &other));
        other["args"][0]["polarity"] = json!("refrain");
        assert!(valid(&privilege, &other));
    }

    #[test]
    fn norm_assignments_bind_a_conclusion_and_preserve_rank() {
        let key = json!({"op":"institution","args":["issued",["office"]]});
        let n = json!({"id":"issuance","key":key});
        let a = json!({"norms":[n],"conclusions":[key],"rank":"statute"});
        let mut b = json!({"normPremises":[n]});
        let check = |b: &V| check_norms(&Index::from([("a", &a), ("b", b)]));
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
        check_nodes(&rule, &rules, &Index::new()).unwrap();
        assert_eq!(condition_dependencies(&rule).len(), 2);
        assert!(render(&rule["pre"]).unwrap().contains("issued"));
        rule["pre"]["args"][1]["args"][1]["args"][0] = json!("revoked");
        assert!(check_nodes(&rule, &rules, &Index::new()).is_err());
        let point = json!({"dayLE":{"earlier":{"fixed":{"date":"2024-04-25"}},"later":{"event":{"key":"opening"}},"days":0}});
        assert_eq!(temporal(&point).unwrap(), "2024-04-25 ≤ opening");
        let elapsed =
            json!({"dayLE":{"earlier":{"event":{"key":"received"}},"later":"asOf","days":15}});
        assert_eq!(temporal(&elapsed).unwrap(), "received + 15일 ≤ 평가일");
        let t = json!({"nextDay":{"keys":["expiry"],"byEvent":"receipt"}});
        assert!(temporal(&t).unwrap().contains("receipt"));
    }
}
