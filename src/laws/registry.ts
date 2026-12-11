/**
 * Central Korean Legal System Registry (Open-Closed Principle)
 *
 * Mirrors the Republic of Korea legal hierarchy:
 *   1. constitution/       (헌법)
 *   2. statutes/           (법률 — 민법 일반법 + 특별법)
 *   3. decrees/            (대통령령 — 시행령)
 *   4. ministerial_rules/  (총리령·부령 — 시행규칙)
 *
 * Every law module directory under `src/laws/<tier>/<slug>/` MUST be registered here.
 * `tests/architecture.test.ts` mechanically enforces 100% registry completeness.
 */

import type { LawModule, SourceRepositoryPort } from "../ports/index.ts";
import { createHousingLeaseDecreeModule } from "./decrees/housing_lease_decree/index.ts";
import { createCivilCodeModule } from "./statutes/civil_code/index.ts";
import { createHousingLeaseModule } from "./statutes/housing_lease/index.ts";

export type LawModuleFactory = (repo: SourceRepositoryPort) => LawModule;

export const REGISTERED_LAW_FACTORIES: ReadonlyArray<LawModuleFactory> = Object.freeze([
  createCivilCodeModule,
  createHousingLeaseModule,
  createHousingLeaseDecreeModule,
]);

export function loadAllLawModules(repo: SourceRepositoryPort): ReadonlyArray<LawModule> {
  return Object.freeze(REGISTERED_LAW_FACTORIES.map((factory) => factory(repo)));
}
