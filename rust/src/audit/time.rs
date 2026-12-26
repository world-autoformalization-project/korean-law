//! Display source dates, temporal conditions and the declared effects of state changes.
use super::{nonblank, show};
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};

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

pub(super) fn interval(row: &V) -> Result<String> {
    let start = date(&row["from"])?;
    let end = row.get("to").context("missing end date")?;
    Ok(if end.is_null() {
        format!("{start}부터 (종료일 미정)")
    } else {
        format!("{start}부터 {}까지 (종료일 제외)", date(end)?)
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

pub(super) fn temporal(t: &V) -> Result<String> {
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

pub(super) fn declared_flag(rule: &V, key: &str) -> Result<bool> {
    match rule.get(key) {
        None => Ok(false),
        Some(V::Bool(value)) => Ok(*value),
        Some(_) => bail!("expected boolean {key}"),
    }
}

pub(super) fn expiry_policy(value: &V) -> Result<&'static str> {
    match text(value)? {
        "survives" => Ok("존속 (survives)"),
        "terminates" => Ok("종료 (terminates)"),
        "unresolved" => Ok("존속 여부 미정 (unresolved)"),
        _ => bail!("unknown expiry policy"),
    }
}

pub(super) fn state_changes(r: &V) -> Result<String> {
    let mut out = String::new();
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
    if declared_flag(r, "terminatesState")? {
        out += "- 전이 방향은 기존 상태의 종료\n";
    }
    if let Some(policy) = r.get("transitionExpiry") {
        out += &format!(
            "- 판본 종료 후 기존 전이 효과의 처리 {}\n",
            expiry_policy(policy)?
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
    if declared_flag(r, "permanentSupersession")? {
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
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn event_dates_keep_their_reference() {
        let point = json!({"dayLE":{"earlier":{"fixed":{"date":"2024-04-25"}},"later":{"event":{"key":"opening"}},"days":0}});
        assert_eq!(temporal(&point).unwrap(), "2024-04-25 ≤ opening");
        let elapsed =
            json!({"dayLE":{"earlier":{"event":{"key":"received"}},"later":"asOf","days":15}});
        assert_eq!(temporal(&elapsed).unwrap(), "received + 15일 ≤ 평가일");
        let t = json!({"nextDay":{"keys":["expiry"],"byEvent":"receipt"}});
        assert!(temporal(&t).unwrap().contains("receipt"));
    }
}
