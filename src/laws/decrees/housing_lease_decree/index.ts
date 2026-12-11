import {
  createSourceSpan,
  type GlobalConstraintSpec,
  type SourceSpan,
  type StatutePackage,
} from "../../../domain/index.ts";
import type { LawModule, SourceRepositoryPort } from "../../../ports/index.ts";
import { SUPER_PRIORITY_BI_TEMPORAL_TABLE } from "./brackets.ts";
import { housingLeaseDecreeConformanceVectors } from "./conformance.ts";
import { housingLeaseDecreeProtocols } from "./protocols.ts";
import { buildHousingLeaseDecreeRules } from "./rules/index.ts";
import { housingLeaseDecreeScenarios } from "./scenarios.ts";

export function createHousingLeaseDecreeModule(repo: SourceRepositoryPort): LawModule {
  const lawPath = "decrees/housing_lease_decree" as const;
  const sourceTexts = repo.loadSourceTexts(lawPath);
  const byId = new Map(sourceTexts.map((r) => [r.id, r]));
  const span = (id: string): SourceSpan => {
    const rec = byId.get(id);
    if (!rec) throw new Error(`Missing source record ${id} in ${lawPath}`);
    return createSourceSpan(rec);
  };

  const pkg: StatutePackage = Object.freeze({
    lawSlug: "housing_lease_decree",
    statuteId: "KR-DECREE-HOUSING-LEASE",
    title: "주택임대차보호법 시행령 (제10조·제11조)",
    regime: "protectiveTeleological",
    sourceTexts,
    rules: buildHousingLeaseDecreeRules(span),
    tables: Object.freeze([SUPER_PRIORITY_BI_TEMPORAL_TABLE]),
    globalConstraints: Object.freeze<ReadonlyArray<GlobalConstraintSpec>>([
      {
        kind: "proRataAggregateCap",
        constraintId: "HL-DEC-10-2-HALF-HOUSE-CAP",
        label: "주택임대차보호법 시행령 제10조 제2항 복수 소액임차인 주택가액 1/2 합산 상한 비례배분",
        sourceRecordId: "HL-DEC-10-11-2023",
        scopeObjectRole: "house",
        targetRuleIds: Object.freeze(["RULE-HL-DEC-10-11-2021", "RULE-HL-DEC-10-11-2023"]),
        amountOutputKey: "protectedAmountWon",
        capOutputKey: "halfHouseValueCapWon",
        capAggregation: "requireEqual",
        rounding: "floor",
      },
    ]),
  });

  return Object.freeze({
    lawPath,
    tier: "decrees",
    lawSlug: "housing_lease_decree",
    pkg,
    protocols: housingLeaseDecreeProtocols,
    semanticScenarios: housingLeaseDecreeScenarios,
    leanHashBindings: [],
    conformanceVectors: housingLeaseDecreeConformanceVectors,
  });
}
