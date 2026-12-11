/**
 * Application Service: Cross-Backend Executable Conformance Projector (`TS ≡ Lean 4`)
 *
 * Executes TypeScript `evaluateRule` across every registered `LawModule.conformanceVectors`
 * and deterministically emits `lean/LexKernel/Generated/Conformance.lean`, where the Lean 4
 * kernel proves via `by decide` that `evalEpistemic_<R>`, `evalAdjudicative_<R>`, and
 * `evalBurdenActive_<R>` match TypeScript bit-for-bit on every vector.
 *
 * Pure Application Layer: ZERO I/O, ZERO concrete law imports (ArchRules 3 & 9).
 */

import {
  createEventTimeline,
  evalConditionExpr3Val,
  isCanonicalInputPresent,
  isEpistemicStatus,
  parseIsoDate,
  resolveAnchorDate,
  type EpistemicStatus,
  type IsoDate,
  type Truth3,
} from "../../domain/index.ts";
import type { GeneratedArtifact, LawModule } from "../../ports/index.ts";
import { evaluateRule } from "../evaluator.ts";
import {
  buildCrossDomainLicensingBundle,
  projectCoreProgramConformanceBlocks,
  type CoreProgramConformanceBundle,
} from "./core_program_projector.ts";
import {
  collectRuleLeanInputSpec,
  toLeanIdent,
  toPascalCase,
  type RuleLeanInputField,
} from "./lean_projector.ts";

function escapeLeanString(s: string): string {
  return s
    .replace(/\\/g, "\\\\")
    .replace(/"/g, '\\"')
    .replace(/\r/g, "")
    .replace(/\n/g, "\\n");
}

function leanStr(s: string): string {
  return `"${escapeLeanString(s)}"`;
}

function leanDate(d: IsoDate): string {
  const { year, month, day } = parseIsoDate(d);
  return `{ year := ${year}, month := ${month}, day := ${day} }`;
}

function leanTruth3(t: Truth3): string {
  switch (t) {
    case "true":
      return ".tTrue";
    case "false":
      return ".tFalse";
    case "unknown":
      return ".tUnknown";
  }
}

function leanEpistemicStatus(s: EpistemicStatus): string {
  switch (s.kind) {
    case "proved":
      return `.proved .${s.std}`;
    case "disproved":
      return `.disproved .${s.std}`;
    case "legalFiction":
      return ".legalFiction conformanceSpan";
    case "presumed":
      return `.presumed ${leanStr(s.rebuttalBearer)} conformanceSpan`;
    case "unproven":
      return `.unproven ${leanStr(s.burdenBearer)} .${s.std}`;
  }
}

function formatLeanIntLiteral(v: number): string {
  return `(${v} : Int)`;
}

function serializeFieldValue(
  f: RuleLeanInputField,
  vec: NonNullable<LawModule["conformanceVectors"]>[number],
  mod: LawModule,
  rule: LawModule["pkg"]["rules"][number],
  timeline: ReturnType<typeof createEventTimeline>,
  effectiveRuleIds: ReadonlySet<string> | undefined,
  undecidedRuleIds: ReadonlySet<string> | undefined,
): string {
  switch (f.sourceKind) {
    case "fact": {
      const raw = vec.facts[f.rawKey];
      if (f.kind === "nullableInt") {
        if (raw === undefined) return ".missing";
        if (raw === null) return ".nullVal";
        if (typeof raw === "number") {
          if (!Number.isSafeInteger(raw)) {
            throw new Error(
              `ConformanceTestVector '${vec.vectorId}' has non-safe-integer numeric fact '${f.rawKey}'=${raw}`,
            );
          }
          return `.num ${formatLeanIntLiteral(raw)}`;
        }
        if (isEpistemicStatus(raw)) return `.epistemic (${leanEpistemicStatus(raw)})`;
        throw new Error(
          `ConformanceTestVector '${vec.vectorId}' fact '${f.rawKey}' expects numeric/null/EpistemicStatus (Lean NullableInt), received ${typeof raw} (${JSON.stringify(raw)})`,
        );
      }
      if (f.kind === "stringFact") {
        if (raw === undefined) return ".omitted";
        if (typeof raw === "string") return `.strVal ${leanStr(raw)}`;
        if (isEpistemicStatus(raw)) return `.epistemic (${leanEpistemicStatus(raw)})`;
        throw new Error(
          `ConformanceTestVector '${vec.vectorId}' fact '${f.rawKey}' expects string/EpistemicStatus (Lean StringFactInput), received ${typeof raw} (${JSON.stringify(raw)})`,
        );
      }
      // epistemicInput
      if (raw === undefined) return ".omitted";
      if (typeof raw === "boolean") return `.boolVal ${raw ? "true" : "false"}`;
      if (isEpistemicStatus(raw)) return `.epistemic (${leanEpistemicStatus(raw)})`;
      throw new Error(
        `ConformanceTestVector '${vec.vectorId}' fact '${f.rawKey}' expects boolean/EpistemicStatus (Lean EpistemicInput), received ${typeof raw} (${JSON.stringify(raw)})`,
      );
    }
    case "slot": {
      const slotInp = vec.slotInputs?.[f.rawKey];
      if (!slotInp || slotInp === "undecided") return ".undecided";
      return `.epistemic (${leanEpistemicStatus(slotInp)})`;
    }
    case "ruleEffective": {
      // Single Source of Truth: delegate directly to domain `evalConditionExpr3Val` (`defaultRuleEffectiveResolver`)
      const t3 = evalConditionExpr3Val(
        { op: "ruleEffective", ruleId: f.rawKey, dependency: f.dependency, label: "" },
        vec.facts,
        {},
        { timeline, effectiveRuleIds, undecidedRuleIds },
      );
      return leanTruth3(t3);
    }
    case "judgment": {
      const t3: Truth3 = vec.judgmentTruths?.[f.rawKey] ?? "unknown";
      return leanTruth3(t3);
    }
    case "temporal": {
      if (!f.temporalCheck) return "none";
      const t3 = evalConditionExpr3Val(
        { op: "temporal", check: f.temporalCheck, label: "" },
        vec.facts,
        {},
        { timeline },
      );
      return t3 === "true" ? "some true" : t3 === "false" ? "some false" : "none";
    }
    case "hasEvent":
      return isCanonicalInputPresent(f.rawKey, vec.facts, timeline) ? "true" : "false";
    case "anchorDate": {
      const table = (mod.pkg.tables ?? []).find((t) => t.tableId === f.tableId);
      const anchorKey = f.temporalAnchorKey ?? table?.temporalAnchorKey ?? rule.temporalAnchorKey ?? "asOf";
      const resolved = resolveAnchorDate(timeline, anchorKey);
      return leanDate(resolved);
    }
    case "param":
      return ".missing";
  }
}

export interface ProjectConformanceOptions {
  /** Include the non-lease cross-domain Administrative Licensing `CoreProgram` conformance bundle (default: true) */
  readonly includeCrossDomainFixture?: boolean;
  /** Additional external `CoreProgram` conformance bundles to verify via Lean 4 `by decide` */
  readonly extraCoreBundles?: ReadonlyArray<CoreProgramConformanceBundle>;
}

/**
 * Deterministically projects all registered `LawModule.conformanceVectors` AND multi-rule
 * `LawModule.coreProgramConformanceVectors` (plus the non-lease cross-domain fixture) into
 * `lean/LexKernel/Generated/Conformance.lean` for Lean 4 kernel `by decide` verification.
 */
export function projectConformanceToLean4(
  modules: ReadonlyArray<LawModule>,
  options: ProjectConformanceOptions = {},
): GeneratedArtifact {
  const includeCrossDomainFixture = options.includeCrossDomainFixture ?? true;
  const importedModules = new Set<string>();
  const theoremBlocks: string[] = [];
  const emittedVectorIds: string[] = [];
  const seenVectorIdents = new Map<string, string>();
  let totalVectors = 0;

  for (const mod of modules) {
    const vectors = mod.conformanceVectors ?? [];
    if (vectors.length === 0) continue;

    const moduleName = toPascalCase(mod.pkg.lawSlug);
    importedModules.add(moduleName);
    const ruleById = new Map(mod.pkg.rules.map((r) => [r.id, r]));

    for (const vec of vectors) {
      const vIdent = toLeanIdent(vec.vectorId);
      const existingId = seenVectorIdents.get(vIdent);
      if (existingId !== undefined) {
        throw new Error(
          `Duplicate/colliding ConformanceTestVector identifier: '${vec.vectorId}' collides with '${existingId}' (Lean ident '${vIdent}')`,
        );
      }
      seenVectorIdents.set(vIdent, vec.vectorId);

      const rule = ruleById.get(vec.ruleId);
      if (!rule) {
        throw new Error(
          `ConformanceTestVector '${vec.vectorId}' references unknown rule '${vec.ruleId}' in '${mod.lawSlug}'`,
        );
      }

      // Reject unknown slotIds in vec.slotInputs (prevent silent typos hiding broken vectors)
      if (vec.slotInputs) {
        const declaredSlots = new Set(rule.slots.map((s) => s.slotId));
        for (const slotId of Object.keys(vec.slotInputs)) {
          if (!declaredSlots.has(slotId)) {
            throw new Error(
              `ConformanceTestVector '${vec.vectorId}' references undeclared slot '${slotId}' on rule '${rule.id}'`,
            );
          }
        }
      }

      // Strict integer discipline (`docs/semantics/backend-conformance.md` §4.1): reject non-integer floats!
      for (const [k, v] of Object.entries(vec.facts)) {
        if (typeof v === "number" && !Number.isSafeInteger(v)) {
          throw new Error(
            `ConformanceTestVector '${vec.vectorId}' contains non-safe-integer numeric fact '${k}'=${v} (floats are forbidden in Lean conformance vectors)`,
          );
        }
      }

      // Match `evaluateRule` default timeline (`"1970-01-01"`) when omitted
      const timeline = vec.timeline ?? createEventTimeline("1970-01-01");
      const effectiveRuleIds = vec.effectiveRuleIds ? new Set(vec.effectiveRuleIds) : undefined;
      const undecidedRuleIds = vec.undecidedRuleIds ? new Set(vec.undecidedRuleIds) : undefined;
      const judgmentTruths = vec.judgmentTruths
        ? new Map<string, Truth3>(Object.entries(vec.judgmentTruths))
        : undefined;

      // Ground-truth TypeScript evaluation across Layers 1, 2, and 3
      const tsRes = evaluateRule(rule, vec.facts, vec.slotInputs ?? {}, {
        timeline,
        tables: mod.pkg.tables,
        effectiveRuleIds,
        undecidedRuleIds,
        judgmentTruths,
      });

      // Verify explicit semantic oracle BEFORE emitting Lean theorems (prevents tautological TS-bug mirroring)
      if (vec.expected) {
        if (
          vec.expected.epistemicTruth !== undefined &&
          tsRes.epistemicTruth !== vec.expected.epistemicTruth
        ) {
          throw new Error(
            `ConformanceTestVector '${vec.vectorId}' oracle mismatch on epistemicTruth: expected=${vec.expected.epistemicTruth}, actual=${tsRes.epistemicTruth}`,
          );
        }
        if (
          vec.expected.adjudicativeTruth !== undefined &&
          tsRes.adjudicativeTruth !== vec.expected.adjudicativeTruth
        ) {
          throw new Error(
            `ConformanceTestVector '${vec.vectorId}' oracle mismatch on adjudicativeTruth: expected=${vec.expected.adjudicativeTruth}, actual=${tsRes.adjudicativeTruth}`,
          );
        }
        if (
          vec.expected.burdenResolvedActive !== undefined &&
          tsRes.burdenResolvedActive !== vec.expected.burdenResolvedActive
        ) {
          throw new Error(
            `ConformanceTestVector '${vec.vectorId}' oracle mismatch on burdenResolvedActive: expected=${vec.expected.burdenResolvedActive}, actual=${tsRes.burdenResolvedActive}`,
          );
        }
      }

      const rIdent = toLeanIdent(rule.id);
      const specFields = collectRuleLeanInputSpec(rule, mod.pkg.tables);
      const fieldAssignments = specFields.map((f) => {
        const val = serializeFieldValue(f, vec, mod, rule, timeline, effectiveRuleIds, undecidedRuleIds);
        return `  ${f.fieldName} := ${val}`;
      });

      const inputDefName = `vec_${vIdent}`;
      const nsPrefix = `LexKernel.Generated.${moduleName}`;
      theoremBlocks.push(
        `/-- ${vec.vectorId} (${rule.id}): ${vec.description} -/`,
        `def ${inputDefName} : ${nsPrefix}.Input_${rIdent} := {`,
        ...fieldAssignments,
        "}",
        "",
        `theorem conformance_${vIdent} :`,
        `    ${nsPrefix}.evalEpistemic_${rIdent} ${inputDefName} = ${leanTruth3(tsRes.epistemicTruth)} ∧`,
        `    ${nsPrefix}.evalAdjudicative_${rIdent} ${inputDefName} = ${leanTruth3(tsRes.adjudicativeTruth)} ∧`,
        `    ${nsPrefix}.evalBurdenActive_${rIdent} ${inputDefName} = ${tsRes.burdenResolvedActive ? "true" : "false"} := by`,
        "  decide",
        "",
      );
      emittedVectorIds.push(vec.vectorId);
      totalVectors++;
    }
  }

  const allPackages = modules.map((m) => m.pkg);
  const coreBundles: CoreProgramConformanceBundle[] = [];
  const registeredCoreVectors = modules.flatMap((m) => m.coreProgramConformanceVectors ?? []);
  if (registeredCoreVectors.length > 0) {
    coreBundles.push({
      bundleId: "registered_korean_laws",
      description: "Multi-Rule Registered Korean Statutes (`evaluatePackageDetailed` ≡ `refEvalProgram`)",
      packages: allPackages,
      vectors: registeredCoreVectors,
    });
  }
  if (includeCrossDomainFixture) {
    coreBundles.push(buildCrossDomainLicensingBundle());
  }
  if (options.extraCoreBundles) {
    coreBundles.push(...options.extraCoreBundles);
  }
  const coreProjection = projectCoreProgramConformanceBlocks(coreBundles, seenVectorIdents);
  const totalCoreVectors = coreProjection.vectorIds.length;

  const sortedImports = Array.from(importedModules).sort();
  const vectorIdListLiteral = emittedVectorIds.map(leanStr).join(", ");
  const coreVectorIdListLiteral = coreProjection.vectorIds.map(leanStr).join(", ");
  const lines: string[] = [
    "import LexKernel.Core",
    "import LexKernel.Semantics.Approx",
    "import LexKernel.Semantics.JudgmentIR",
    "import LexKernel.Semantics.RefEvaluator",
    ...sortedImports.map((m) => `import LexKernel.Generated.${m}`),
    "",
    "/-!",
    "# LexKernel.Generated.Conformance — AUTO-GENERATED CROSS-BACKEND CONFORMANCE PROOFS (`TS ≡ Lean 4`)",
    "",
    `Total kernel-verified single-rule conformance vectors: ${totalVectors}`,
    `Total kernel-verified multi-rule CoreProgram WFS conformance vectors: ${totalCoreVectors}`,
    "Every theorem below is projected directly from TypeScript (`evaluateRule` & `evaluatePackageDetailed`) and verified by Lean 4 `by decide`.",
    "DO NOT EDIT MANUALLY. Regenerate via `npm run sync-projections`.",
    "-/",
    "",
    "namespace LexKernel.Generated.Conformance",
    "",
    "open LexKernel",
    "open LexKernel.Semantics",
    "",
    "private def conformanceSpan : SourceSpan := {",
    '  statuteId     := "CONFORMANCE"',
    '  articlePath   := "conformance"',
    "  effectiveFrom := { year := 1970, month := 1, day := 1 }",
    "  effectiveTo   := none",
    '  verbatimHash  := ""',
    "}",
    "",
    "/-! ## Part 1. Single-Rule 4-Layer Conformance Vectors (`evaluateRule` ≡ `eval*_<R>`) -/",
    "",
    ...theoremBlocks,
    `def allConformanceVectorIds : List String := [${vectorIdListLiteral}]`,
    "",
    `theorem conformance_vector_count : allConformanceVectorIds.length = ${totalVectors} := rfl`,
    "",
    "/-! ## Part 2. Multi-Rule `CoreProgram` + AFT Judgment-WFS Conformance (`evaluatePackageDetailed` ≡ `refEvalProgram`) -/",
    "",
    ...coreProjection.blocks,
    `def allCoreConformanceVectorIds : List String := [${coreVectorIdListLiteral}]`,
    "",
    `theorem core_conformance_vector_count : allCoreConformanceVectorIds.length = ${totalCoreVectors} := rfl`,
    "",
    "end LexKernel.Generated.Conformance",
    "",
  ];

  return {
    relativePath: "lean/LexKernel/Generated/Conformance.lean",
    kind: "lean4",
    content: lines.join("\n"),
  };
}
