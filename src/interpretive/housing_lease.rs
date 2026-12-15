//! Only these locally compiled methods can nominate a slot. No runtime overlays.
use super::{Authority, Proposal, SourceTier};
use crate::V;
use anyhow::{ensure, Result};
use serde_json::json;
use std::collections::BTreeSet;

#[derive(Clone, Copy)]
pub(super) enum Method {
    ResidenceScorecard,
    RentIncrease,
    RentReduction,
}

impl Method {
    pub(super) fn slot(self) -> &'static str {
        match self {
            Self::ResidenceScorecard => "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE",
            Self::RentIncrease => "HL-SLOT-7-1-INCREASE-FACTS",
            Self::RentReduction => "HL-SLOT-7-1-REDUCTION-FACTS",
        }
    }

    pub(super) fn name(self) -> &'static str {
        match self {
            Self::ResidenceScorecard => "countScorecard",
            Self::RentIncrease | Self::RentReduction => "deterministicThreshold",
        }
    }
}

pub(super) fn proposals(f: &V, available: &BTreeSet<&str>) -> Result<Vec<Proposal>> {
    let mut out = vec![];
    let names = [
        "landlordConcreteResidencePlan",
        "workplaceOrSchoolProximity",
        "familyCareOrHealthNeed",
        "listedPropertyForSaleOrNewLease",
        "priorFalseRefusalHistory",
    ];
    if available.contains(Method::ResidenceScorecard.slot())
        && names.iter().any(|k| f.get(k).is_some())
    {
        let mut factors = vec![];
        let mut authority = Authority::JudicialHolding;
        for (i, key) in names.iter().enumerate() {
            let Some(value) = f.get(*key) else { continue };
            ensure!(value.is_boolean(), "expected boolean factor {key}");
            let (tier, basis, reference) = if i == 4 {
                (
                    SourceTier::PluginInternal,
                    Authority::ModelingAssumption,
                    "과거 허위 거절 전력에 대한 모델링 가정",
                )
            } else {
                (
                    SourceTier::SupremeCourtPanel,
                    Authority::JudicialHolding,
                    "2022다279795",
                )
            };
            if value == true {
                authority = authority.min(basis);
            }
            factors.push(
                json!({"name":key,"value":value,"polarity":if i<3 {"pro"} else {"con"},
                "sourceTier":tier.name(),"factorAuthority":basis.name(),"reference":reference}),
            );
        }
        let [plan, work, family, listing, history] = names.map(|k| f[k] == true);
        let kind = if listing || history {
            "disproved"
        } else if plan && (work || family) {
            "proved"
        } else {
            "unproven"
        };
        out.push(Proposal {
            method:Method::ResidenceScorecard, factor_authority:authority,
            factors:json!(names.map(|k|json!([k,f[k]]))), evaluated:factors,
            reference:"2022다279795 · 요소 참고, 집계는 실험적 가정",
            warning:"모순 정황에 우선순위를 두고 거주 계획과 직장·통학 또는 가족 사정을 함께 요구하는 집계 방식은 실험적 가정입니다.",
            evidence:json!({"kind":kind,"std":"highProbability","burdenBearer":"landlord"}),
        });
    }
    let metrics = [("cpiOrTaxChangePct", 3), ("marketRentDivergencePct", 5)];
    if (available.contains(Method::RentIncrease.slot())
        || available.contains(Method::RentReduction.slot()))
        && metrics.iter().any(|(k, _)| f.get(*k).is_some())
    {
        let mut factors = vec![];
        let mut passes = false;
        let mut positive = false;
        let mut negative = false;
        for (key, threshold) in metrics {
            let Some(value) = f.get(key) else { continue };
            let Some(n) = value.as_i64() else {
                anyhow::bail!("expected signed 64-bit integer factor {key}")
            };
            positive |= n > 0;
            negative |= n < 0;
            passes |= n.unsigned_abs() >= threshold;
            factors.push(json!({"name":key,"value":n,"absoluteThreshold":threshold,
                "sourceTier":SourceTier::PluginInternal.name(),"factorAuthority":Authority::ModelingAssumption.name()}));
        }
        // Each signed factor must agree on direction. Neither zero alone
        // nor opposing movements nominate an assessment for either party.
        let (method, bearer) = match (positive, negative) {
            (true, false) => (Method::RentIncrease, "landlord"),
            (false, true) => (Method::RentReduction, "tenant"),
            _ => return Ok(out),
        };
        if !available.contains(method.slot()) {
            return Ok(out);
        }
        out.push(Proposal {
            method, factor_authority:Authority::ModelingAssumption,
            factors:json!(metrics.map(|(k,_)| &f[k])), evaluated:factors,
            reference:"주택임대차보호법 제7조 제1항",
            warning:"양수는 증액, 음수는 감액으로 보고 물가·조세 변동 3%와 시세 괴리 5%를 쓰는 실험적 가정입니다.",
            evidence:json!({"kind":if passes{"proved"}else{"unproven"},"std":"highProbability","burdenBearer":bearer}),
        });
    }
    Ok(out)
}
