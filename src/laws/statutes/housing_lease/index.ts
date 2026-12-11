import { createSourceSpan, type SourceSpan, type StatutePackage } from "../../../domain/index.ts";
import type { LawModule, SourceRepositoryPort } from "../../../ports/index.ts";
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
  });
}
