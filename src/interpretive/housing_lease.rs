//! Only these locally compiled methods can nominate a slot. No runtime overlays.
use super::{Authority, ProofProposal, Proposal, SourceTier};
use crate::V;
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

pub(super) struct InvalidFactor {
    pub name: &'static str,
    pub expected: &'static str,
    pub candidates: Vec<Method>,
}

#[derive(Default)]
pub(super) struct Suggestions {
    pub ready: Vec<Proposal>,
    pub invalid: Vec<InvalidFactor>,
}

pub(super) fn proposals(f: &V, available: &BTreeSet<&str>) -> Suggestions {
    let mut out = Suggestions::default();
    if available.contains(Method::ResidenceScorecard.slot()) {
        residence(f, &mut out);
    }
    if available.contains(Method::RentIncrease.slot())
        || available.contains(Method::RentReduction.slot())
    {
        rent(f, available, &mut out);
    }
    out
}

fn residence(f: &V, out: &mut Suggestions) {
    let names = [
        "landlordConcreteResidencePlan",
        "workplaceOrSchoolProximity",
        "familyCareOrHealthNeed",
        "listedPropertyForSaleOrNewLease",
        "priorFalseRefusalHistory",
    ];

    let mut factors = vec![];
    let mut invalid = vec![];
    let mut authority = Authority::JudicialHolding;
    for (i, key) in names.iter().enumerate() {
        let Some(value) = f.get(*key) else { continue };
        if !value.is_boolean() {
            invalid.push(InvalidFactor {
                name: key,
                expected: "boolean",
                candidates: vec![Method::ResidenceScorecard],
            });
            continue;
        }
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
    if factors.is_empty() || !invalid.is_empty() {
        out.invalid.extend(invalid);
        return;
    }
    let [plan, work, family, listing, history] = names.map(|k| f[k] == true);
    let evidence = if listing || history {
        ProofProposal::Disproved
    } else if plan && (work || family) {
        ProofProposal::Proved
    } else {
        ProofProposal::Unproven("landlord")
    };
    out.ready.push(Proposal {
            method:Method::ResidenceScorecard, factor_authority:authority,
            factors:json!(names.map(|k|json!([k,f[k]]))), evaluated:factors,
            reference:"2022다279795 · 요소 참고, 집계는 실험적 가정",
            warning:"모순 정황에 우선순위를 두고 거주 계획과 직장·통학 또는 가족 사정을 함께 요구하는 집계 방식은 실험적 가정입니다.",
            evidence,
        });
}

/// Lean has already admitted the numeric record as an integer. Read the
/// original decimal spelling exactly, including an exponent that absorbed
/// the fractional digits. Narrow only the optional percentage, never other
/// statutory inputs. Neither exponent-sized buffers nor floats are needed.
fn percentage(value: &V) -> Option<i64> {
    let n = value.as_number()?;
    let Some((coefficient, exponent)) = n.as_str().split_once(['e', 'E']) else {
        return n.as_i64();
    };
    let shift = usize::try_from(exponent.parse::<i128>().ok()?).ok()?;
    let places = coefficient
        .split_once('.')
        .map_or(0, |(_, digits)| digits.len());
    let remaining = shift.checked_sub(places)?;
    let mantissa: i64 = coefficient.replace('.', "").parse().ok()?;
    if mantissa == 0 {
        return Some(0);
    }
    mantissa.checked_mul(10_i64.checked_pow(remaining.try_into().ok()?)?)
}

fn rent(f: &V, available: &BTreeSet<&str>, out: &mut Suggestions) {
    let metrics = [("cpiOrTaxChangePct", 3), ("marketRentDivergencePct", 5)];
    let mut invalid = vec![];
    let mut factors = vec![];
    let mut passes = false;
    let mut positive = false;
    let mut negative = false;
    for (key, threshold) in metrics {
        let Some(value) = f.get(key) else { continue };
        let Some(n) = percentage(value) else {
            invalid.push(key);
            continue;
        };
        positive |= n > 0;
        negative |= n < 0;
        passes |= n.unsigned_abs() >= threshold;
        factors.push(json!({"name":key,"value":n,"absoluteThreshold":threshold,
                "sourceTier":SourceTier::PluginInternal.name(),"factorAuthority":Authority::ModelingAssumption.name()}));
    }
    // A known sign rules out the opposite direction. Do not nominate
    // either party on zero alone, conflicting signs or a partial record.
    let possible: Vec<_> = [
        (Method::RentIncrease, "landlord", !negative),
        (Method::RentReduction, "tenant", !positive),
    ]
    .into_iter()
    .filter(|(method, _, consistent)| *consistent && available.contains(method.slot()))
    .collect();
    if possible.is_empty() {
        return;
    }
    if !invalid.is_empty() {
        out.invalid
            .extend(invalid.into_iter().map(|name| InvalidFactor {
                name,
                expected: "signed 64-bit integer",
                candidates: possible.iter().map(|p| p.0).collect(),
            }));
        return;
    }
    if !positive && !negative {
        return;
    }
    let [(method, bearer, _)] = possible[..] else {
        return;
    };
    out.ready.push(Proposal {
            method, factor_authority:Authority::ModelingAssumption,
            factors:json!(metrics.map(|(k,_)| &f[k])), evaluated:factors,
            reference:"주택임대차보호법 제7조 제1항",
            warning:"양수는 증액, 음수는 감액으로 보고 물가·조세 변동 3%와 시세 괴리 5%를 쓰는 실험적 가정입니다.",
            evidence:if passes{ProofProposal::Proved}else{ProofProposal::Unproven(bearer)},
        });
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn percentages_keep_the_exact_admitted_integer() {
        let read = |s: &str| percentage(&crate::strict_json::parse(s).unwrap());
        for (raw, expected) in [
            ("-3e0", -3),
            ("-3E-0", -3),
            ("-3.0e1", -30),
            ("0.05E+2", 5),
            ("-0e1000", 0),
            ("0.0001e4", 1),
            ("900719925474099.3e1", 9007199254740993),
            ("-9.223372036854775808e18", i64::MIN),
            ("922337203685477580.7E1", i64::MAX),
            ("1E18", 1_000_000_000_000_000_000),
        ] {
            assert_eq!(read(raw), Some(expected), "{raw}");
        }
        for raw in [
            "1.0",
            "1e-2",
            "-300e-2",
            "0.01e1",
            "true",
            "null",
            r#""3""#,
            "9223372036854775808",
            "-9223372036854775809e0",
            "9.223372036854775808e18",
            "1e19",
            "1e999999999",
            "1e184467440737095516160",
            "1e-999999999",
        ] {
            assert_eq!(read(raw), None, "{raw}");
        }
    }
}
