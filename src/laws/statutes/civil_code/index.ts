import { createSourceSpan, type SourceSpan, type StatutePackage } from "../../../domain/index.ts";
import type { LawModule, SourceRepositoryPort } from "../../../ports/index.ts";
import { civilCodeConformanceVectors } from "./conformance.ts";
import { civilCodeProtocols } from "./protocols.ts";
import { buildCivilCodeRules } from "./rules/index.ts";
import { civilCodeScenarios } from "./scenarios.ts";

export function createCivilCodeModule(repo: SourceRepositoryPort): LawModule {
  const lawPath = "statutes/civil_code" as const;
  const sourceTexts = repo.loadSourceTexts(lawPath);
  const byId = new Map(sourceTexts.map((r) => [r.id, r]));
  const span = (id: string): SourceSpan => {
    const rec = byId.get(id);
    if (!rec) throw new Error(`Missing source record ${id} in ${lawPath}`);
    return createSourceSpan(rec);
  };

  const pkg: StatutePackage = Object.freeze({
    lawSlug: "civil_code",
    statuteId: "KR-LAW-CIVIL-CODE",
    title: "민법 (제3편 채권 제2장 제7절 임대차)",
    regime: "civilFlexible",
    sourceTexts,
    rules: buildCivilCodeRules(span),
  });

  return Object.freeze({
    lawPath,
    tier: "statutes",
    lawSlug: "civil_code",
    pkg,
    protocols: civilCodeProtocols,
    semanticScenarios: civilCodeScenarios,
    leanHashBindings: [],
    conformanceVectors: civilCodeConformanceVectors,
  });
}
