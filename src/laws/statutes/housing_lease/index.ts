import { createSourceSpan, type InputConstraint, type SourceSpan, type StatutePackage } from "../../../domain/index.ts";
import type { LawModule, SourceRepositoryPort } from "../../../ports/index.ts";
import {
  housingLeaseConformanceVectors,
  housingLeaseCoreProgramVectors,
} from "./conformance.ts";
import { housingLeaseDeclarativeProtocols, housingLeaseProtocols } from "./protocols.ts";
import { buildHousingLeaseRules } from "./rules/index.ts";
import { housingLeaseScenarios } from "./scenarios.ts";

export function createHousingLeaseModule(repo: SourceRepositoryPort): LawModule {
  const lawPath = "statutes/housing_lease" as const;
  const sourceTexts = repo.loadSourceTexts(lawPath);
  const byId = new Map(sourceTexts.map((r) => [r.id, r]));
  const span = (id: string): SourceSpan => {
    const rec = byId.get(id);
    if (!rec) throw new Error(`Missing source record ${id} in ${lawPath}`);
    return createSourceSpan(rec);
  };

  const pkg: StatutePackage = Object.freeze({
    lawSlug: "housing_lease",
    statuteId: "KR-LAW-HOUSING-LEASE",
    title: "주택임대차보호법",
    regime: "protectiveTeleological",
    sourceTexts,
    rules: buildHousingLeaseRules(span),
    inputConstraints: Object.freeze<ReadonlyArray<InputConstraint>>([
      {
        kind: "redundantRatioCheck",
        constraintId: "HL-IC-RENT-RATIO-CONSISTENCY",
        baseKey: "currentRentWon",
        targetKey: "requestedRentWon",
        ratioPctKey: "requestedIncreaseRatioPct",
        tolerancePct: 0.5,
        label: "제7조 차임·보증금 정규 원화액과 요청 증액률(%) 간 정합성",
      },
      {
        kind: "nonNegativeNumeric",
        constraintId: "HL-IC-NON-NEGATIVE-VALUES",
        keys: [
          "currentRentWon",
          "requestedRentWon",
          "localOrdinanceCapBps",
          "overdueRentMonths",
          "renewalUsedCount",
        ],
        label: "주택임대차보호법 비음수 수치 요건",
      },
      {
        kind: "canonicalVsCoarseGroup",
        constraintId: "HL-IC-ART7-DATE-VS-MONTHS",
        canonicalKeys: ["lastRentAgreementOrIncreaseDate"],
        coarseKeys: ["monthsSinceLastIncrease"],
        severity: "warning",
        label: "제7조 직전 증액일과 근사 경과월수 혼용 감지",
      },
      {
        kind: "canonicalVsCoarseGroup",
        constraintId: "HL-IC-ART6_3-DATE-VS-MONTHS",
        canonicalKeys: ["leaseExpiryDate", "renewalDemandDate"],
        coarseKeys: ["monthsBeforeExpiry"],
        severity: "warning",
        label: "제6조의3 역법 만료·요구일과 근사 잔여월수 혼용 감지",
      },
    ]),
  });

  return Object.freeze({
    lawPath,
    tier: "statutes",
    lawSlug: "housing_lease",
    pkg,
    protocols: housingLeaseProtocols,
    declarativeProtocols: housingLeaseDeclarativeProtocols,
    semanticScenarios: housingLeaseScenarios,
    leanHashBindings: Object.freeze([
      {
        leanFile: "LexKernel/HousingLease.lean",
        sourceRecordId: "HL-ART-6_3-1-2",
      },
    ]),
    conformanceVectors: housingLeaseConformanceVectors,
    coreProgramConformanceVectors: housingLeaseCoreProgramVectors,
  });
}
