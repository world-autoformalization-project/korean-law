//! Obligation terms and payment-path identity. Lean determines the amount.
use super::{
    judgments::{judgment, position},
    nonblank,
    time::expiry_policy,
    Index,
};
use crate::{array, V};
use anyhow::{ensure, Context, Result};
use std::collections::{BTreeMap, BTreeSet};

pub(super) fn check_payments(rules: &Index) -> Result<()> {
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

pub(super) fn describe(spec: &V) -> Result<String> {
    let mut out = String::new();
    out += &format!(
        "- 추적 의무 {} · 대상 {} · 관할 {}\n",
        position(&spec["duty"])?,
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
            expiry_policy(&accrual["onExpiry"])?,
            match &accrual["violationAfter"] {
                V::Null => "미지정".to_owned(),
                n => format!("{}일", n.as_u64().context("invalid violation delay")?),
            }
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
        out += "- 같은 이행 사건은 한 번만 합산하며 금액이 다르면 가능한 범위를 표시합니다.\n";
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
    Ok(out)
}

#[cfg(test)]
mod tests {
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
}
