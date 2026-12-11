/**
 * LexKernel v0.3 Standardized Law-Porting & Projection Sync CLI
 *
 * Commands:
 *   1. Lock SHA-256 verbatim hashes for ALL laws under src/laws/<tier>/<slug>/:
 *      npm run port-law -- --lock-all
 *
 *   2. Lock SHA-256 verbatim hashes for a specific lawPath:
 *      npm run port-law -- --lock-hashes statutes/housing_lease
 *
 *   3. Regenerate & synchronize all Lean 4 & TLA+ codegen artifacts from Normative IR:
 *      npm run port-law -- --sync-projections
 *
 *   4. Scaffold a modular SRP Korean law following the official hierarchy:
 *      npm run port-law -- --tier statutes --id labor_standards --statute-id KR-LAW-LABOR --title "근로기준법" --regime protectiveTeleological
 */

import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import type { InterpretationRegime, NormRank, SourceTextRecord } from "../domain/index.ts";
import { writeGeneratedArtifact } from "../infrastructure/codegen_writer.ts";
import { FsSourceRepository, sha256Verbatim } from "../infrastructure/fs_source_repository.ts";
import { loadAllLawModules } from "../laws/registry.ts";
import type { LegalHierarchyTier } from "../ports/index.ts";
import { collectProjectedArtifacts } from "./runner.ts";

const TIERS: ReadonlyArray<LegalHierarchyTier> = [
  "constitution",
  "statutes",
  "decrees",
  "ministerial_rules",
  "local_ordinances",
];

const TIER_TO_RANK: Readonly<Record<LegalHierarchyTier, NormRank>> = {
  constitution: "constitution",
  statutes: "statute",
  decrees: "presidentialDecree",
  ministerial_rules: "ministerialRule",
  local_ordinances: "localOrdinance",
};

function toPascalCase(slug: string): string {
  return slug
    .split(/[_-]+/)
    .filter(Boolean)
    .map((part) => part[0]!.toUpperCase() + part.slice(1))
    .join("");
}

export function lockVerbatimHashes(
  lawPath: string,
  projectRoot = process.cwd(),
): { updated: number; filePath: string } {
  const filePath = resolve(projectRoot, "src", "laws", lawPath, "source_texts.json");
  if (!existsSync(filePath)) {
    throw new Error(`source_texts.json not found at ${filePath}`);
  }
  const records: Array<Record<string, unknown>> = JSON.parse(readFileSync(filePath, "utf-8"));
  let updated = 0;
  for (const rec of records) {
    const hash = sha256Verbatim(String(rec.verbatimText ?? ""));
    if (rec.verbatimHash !== hash) {
      rec.verbatimHash = hash;
      updated++;
    }
  }
  writeFileSync(filePath, JSON.stringify(records, null, 2) + "\n", "utf-8");
  return { updated, filePath };
}

export function lockAllLawHashes(projectRoot = process.cwd()): Array<{ lawPath: string; updated: number }> {
  const results: Array<{ lawPath: string; updated: number }> = [];
  for (const tier of TIERS) {
    const tierDir = resolve(projectRoot, "src", "laws", tier);
    if (!existsSync(tierDir)) continue;
    for (const entry of readdirSync(tierDir, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const lawPath = `${tier}/${entry.name}`;
      const jsonPath = resolve(tierDir, entry.name, "source_texts.json");
      if (existsSync(jsonPath)) {
        const res = lockVerbatimHashes(lawPath, projectRoot);
        results.push({ lawPath, updated: res.updated });
      }
    }
  }
  return results;
}

export function syncAllProjections(projectRoot = process.cwd()): ReadonlyArray<string> {
  const root = resolve(projectRoot);
  const repo = new FsSourceRepository(root);
  const modules = loadAllLawModules(repo);
  const artifacts = collectProjectedArtifacts(modules);
  const written: string[] = [];
  for (const artifact of artifacts) {
    writeGeneratedArtifact(root, artifact);
    written.push(artifact.relativePath);
  }
  return written;
}

export function scaffoldNewLaw(params: {
  readonly tier: LegalHierarchyTier;
  readonly lawSlug: string;
  readonly statuteId: string;
  readonly title: string;
  readonly regime: InterpretationRegime;
  readonly projectRoot?: string;
}): ReadonlyArray<string> {
  const root = params.projectRoot ?? process.cwd();
  const lawPath = `${params.tier}/${params.lawSlug}`;
  const lawDir = resolve(root, "src", "laws", params.tier, params.lawSlug);
  const rulesDir = resolve(lawDir, "rules");
  const pascal = toPascalCase(params.lawSlug);
  const rank = TIER_TO_RANK[params.tier];

  mkdirSync(rulesDir, { recursive: true });
  mkdirSync(resolve(root, "lean", "LexKernel"), { recursive: true });
  mkdirSync(resolve(root, "tla"), { recursive: true });

  const sampleText = `${params.title} 제1조 원문을 국가법령정보센터에서 입력한 뒤 npm run port-law -- --lock-all 을 실행하세요.`;
  const sampleRecord: SourceTextRecord[] = [
    {
      id: `${params.lawSlug.toUpperCase()}-ART-1`,
      statuteId: params.statuteId,
      statuteTitle: params.title,
      articlePath: "제1조",
      rank,
      effectiveFrom: "2026-01-01",
      effectiveTo: null,
      verbatimText: sampleText,
      verbatimHash: sha256Verbatim(sampleText),
    },
  ];

  const createdFiles: string[] = [];

  const write = (filePath: string, content: string): void => {
    writeFileSync(filePath, content, "utf-8");
    createdFiles.push(filePath);
  };

  write(resolve(lawDir, "source_texts.json"), JSON.stringify(sampleRecord, null, 2) + "\n");
  write(
    resolve(lawDir, "slots.ts"),
    `import type { StatutorySlot } from "../../../domain/index.ts";

export const ${params.lawSlug.toUpperCase()}_SLOTS: Readonly<Record<string, StatutorySlot>> = Object.freeze({});
`,
  );
  write(
    resolve(rulesDir, "art01_general.ts"),
    `import { actionTerm, type SourceSpan, type StatutoryRule } from "../../../../domain/index.ts";

export function buildArt01GeneralRules(
  _span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  void actionTerm;
  return Object.freeze([
    // TODO: AGENTS.md 및 docs/LAW_PORTING_PROCEDURE.md에 따라 순수 1차 성문법 규칙(ActionTerm, ValueExpr, TemporalEffect)을 인코딩하세요.
  ]);
}
`,
  );
  write(
    resolve(rulesDir, "index.ts"),
    `import type { SourceSpan, StatutoryRule } from "../../../../domain/index.ts";
import { buildArt01GeneralRules } from "./art01_general.ts";

export function build${pascal}Rules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([...buildArt01GeneralRules(span)]);
}
`,
  );
  write(
    resolve(lawDir, "protocols.ts"),
    `import type { ProtocolModel, TemporalProtocolIR } from "../../../domain/index.ts";

export const ${params.lawSlug}DeclarativeProtocols: ReadonlyArray<TemporalProtocolIR> = Object.freeze([]);
export const ${params.lawSlug}Protocols: ReadonlyArray<ProtocolModel<any>> = Object.freeze([]);
`,
  );
  write(
    resolve(lawDir, "scenarios.ts"),
    `import type { SemanticVerificationScenario } from "../../../ports/index.ts";

export const ${params.lawSlug}Scenarios: ReadonlyArray<SemanticVerificationScenario> = Object.freeze([]);
`,
  );
  write(
    resolve(lawDir, "index.ts"),
    `import { createSourceSpan, type SourceSpan, type StatutePackage } from "../../../domain/index.ts";
import type { LawModule, SourceRepositoryPort } from "../../../ports/index.ts";
import { ${params.lawSlug}DeclarativeProtocols, ${params.lawSlug}Protocols } from "./protocols.ts";
import { build${pascal}Rules } from "./rules/index.ts";
import { ${params.lawSlug}Scenarios } from "./scenarios.ts";

export function create${pascal}Module(repo: SourceRepositoryPort): LawModule {
  const lawPath = "${lawPath}" as const;
  const sourceTexts = repo.loadSourceTexts(lawPath);
  const byId = new Map(sourceTexts.map((r) => [r.id, r]));
  const span = (id: string): SourceSpan => {
    const rec = byId.get(id);
    if (!rec) throw new Error(\`Missing source record \${id} in \${lawPath}\`);
    return createSourceSpan(rec);
  };

  const pkg: StatutePackage = Object.freeze({
    lawSlug: "${params.lawSlug}",
    statuteId: "${params.statuteId}",
    title: "${params.title}",
    regime: "${params.regime}",
    sourceTexts,
    rules: build${pascal}Rules(span),
  });

  return Object.freeze({
    lawPath,
    tier: "${params.tier}",
    lawSlug: "${params.lawSlug}",
    pkg,
    protocols: ${params.lawSlug}Protocols,
    declarativeProtocols: ${params.lawSlug}DeclarativeProtocols,
    semanticScenarios: ${params.lawSlug}Scenarios,
    leanHashBindings: [],
  });
}
`,
  );
  write(
    resolve(root, "lean", "LexKernel", `${pascal}.lean`),
    `import LexKernel.Core

namespace LexKernel.${pascal}
open LexKernel

-- TODO: ${params.title} Plane 1 핵심 타입 및 불변식 정리를 작성하세요.

end LexKernel.${pascal}
`,
  );
  write(
    resolve(root, "tla", `${pascal}Protocol.tla`),
    `------------------------ MODULE ${pascal}Protocol ------------------------
EXTENDS Integers
VARIABLES step
Init == step = 0
Next == (step < 1 /\\ step' = step + 1) \\/ (step = 1 /\\ UNCHANGED step)
Spec == Init /\\ [][Next]_<<step>>
Safety == step \\in 0..1
=============================================================================
`,
  );
  write(resolve(root, "tla", `${pascal}Protocol.cfg`), `SPECIFICATION Spec\nINVARIANT Safety\n`);

  return createdFiles;
}

function getArg(flag: string): string | undefined {
  const idx = process.argv.indexOf(flag);
  if (idx === -1 || idx + 1 >= process.argv.length) return undefined;
  return process.argv[idx + 1];
}

const isMain =
  process.argv[1] &&
  resolve(process.argv[1]) ===
    resolve(new URL(import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, "$1"));

if (isMain) {
  if (process.argv.includes("--lock-all")) {
    const res = lockAllLawHashes();
    for (const r of res) {
      console.log(`Locked ${r.lawPath}: ${r.updated} hashes updated`);
    }
  } else if (process.argv.includes("--sync-projections")) {
    const written = syncAllProjections();
    console.log(`Synchronized ${written.length} projected Lean 4 / TLA+ artifacts:`);
    for (const p of written) {
      console.log(`  - ${p}`);
    }
  } else if (getArg("--lock-hashes")) {
    const target = getArg("--lock-hashes")!;
    const res = lockVerbatimHashes(target);
    console.log(`Locked SHA-256 verbatim hashes for '${target}': ${res.updated} updated (${res.filePath})`);
  } else {
    const tier = (getArg("--tier") ?? "statutes") as LegalHierarchyTier;
    const lawSlug = getArg("--id");
    const statuteId = getArg("--statute-id");
    const title = getArg("--title");
    const regime = (getArg("--regime") ?? "civilFlexible") as InterpretationRegime;
    if (!lawSlug || !statuteId || !title || !TIERS.includes(tier)) {
      console.error(
        'Usage:\n  npm run port-law -- --lock-all\n  npm run port-law -- --lock-hashes <tier>/<slug>\n  npm run port-law -- --sync-projections\n  npm run port-law -- --tier <constitution|statutes|decrees|ministerial_rules> --id <slug> --statute-id <ID> --title "<법령명>" --regime <regime>',
      );
      process.exit(1);
    }
    const files = scaffoldNewLaw({ tier, lawSlug, statuteId, title, regime });
    console.log(`Scaffolded modular law '${tier}/${lawSlug}':\n` + files.map((f) => `  - ${f}`).join("\n"));
    console.log(`\nNEXT STEP: Register create${toPascalCase(lawSlug)}Module in src/laws/registry.ts, then run npm run test:arch`);
  }
}
