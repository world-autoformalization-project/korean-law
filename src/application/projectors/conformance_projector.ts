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
  return v < 0 ? `(${v} : Int)` : `(${v} : Int)`;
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
        if (typeof raw === "number") return `.num ${formatLeanIntLiteral(raw)}`;
        if (isEpistemicStatus(raw)) return `.epistemic (${leanEpistemicStatus(raw)})`;
        return ".missing";
      }
      if (f.kind === "stringFact") {
        if (raw === undefined) return ".omitted";
        if (typeof raw === "string") return `.strVal ${leanStr(raw)}`;
        if (isEpistemicStatus(raw)) return `.epistemic (${leanEpistemicStatus(raw)})`;
        return ".omitted";
      }
      // epistemicInput
      if (raw === undefined) return ".omitted";
      if (isEpistemicStatus(raw)) return `.epistemic (${leanEpistemicStatus(raw)})`;
      return `.boolVal ${Boolean(raw) ? "true" : "false"}`;
    }
    case "slot": {
      const slotInp = vec.slotInputs?.[f.rawKey];
      if (!slotInp || slotInp === "undecided") return ".undecided";
      return `.epistemic (${leanEpistemicStatus(slotInp)})`;
    }
    case "ruleEffective": {
      const dep = f.dependency ?? "normAccepted";
      if (undecidedRuleIds?.has(f.rawKey)) return ".tUnknown";
      if (effectiveRuleIds) {
        if (effectiveRuleIds.has(f.rawKey)) return ".tTrue";
        return dep === "normAccepted" || dep === "legalEffectObtained" ? ".tFalse" : ".tUnknown";
      }
      return ".tUnknown";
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

/**
 * Deterministically projects all registered `LawModule.conformanceVectors` into
 * `lean/LexKernel/Generated/Conformance.lean` for Lean 4 kernel `by decide` verification.
 */
export function projectConformanceToLean4(
  modules: ReadonlyArray<LawModule>,
): GeneratedArtifact {
  const importedModules = new Set<string>();
  const theoremBlocks: string[] = [];
  const seenVectorIds = new Set<string>();
  let totalVectors = 0;

  for (const mod of modules) {
    const vectors = mod.conformanceVectors ?? [];
    if (vectors.length === 0) continue;

    const moduleName = toPascalCase(mod.pkg.lawSlug);
    importedModules.add(moduleName);
    const ruleById = new Map(mod.pkg.rules.map((r) => [r.id, r]));

    for (const vec of vectors) {
      if (seenVectorIds.has(vec.vectorId)) {
        throw new Error(`Duplicate ConformanceTestVector ID: '${vec.vectorId}'`);
      }
      seenVectorIds.add(vec.vectorId);

      const rule = ruleById.get(vec.ruleId);
      if (!rule) {
        throw new Error(
          `ConformanceTestVector '${vec.vectorId}' references unknown rule '${vec.ruleId}' in '${mod.lawSlug}'`,
        );
      }

      // Strict integer discipline (`docs/semantics/backend-conformance.md` §4.1): reject non-integer floats!
      for (const [k, v] of Object.entries(vec.facts)) {
        if (typeof v === "number" && !Number.isSafeInteger(v)) {
          throw new Error(
            `ConformanceTestVector '${vec.vectorId}' contains non-safe-integer numeric fact '${k}'=${v} (floats are forbidden in Lean conformance vectors)`,
          );
        }
      }

      const timeline = vec.timeline ?? createEventTimeline("2026-05-01");
      const effectiveRuleIds = vec.effectiveRuleIds ? new Set(vec.effectiveRuleIds) : undefined;
      const undecidedRuleIds = vec.undecidedRuleIds ? new Set(vec.undecidedRuleIds) : undefined;

      // Ground-truth TypeScript evaluation across Layers 1, 2, and 3
      const tsRes = evaluateRule(rule, vec.facts, vec.slotInputs ?? {}, {
        timeline,
        tables: mod.pkg.tables,
        effectiveRuleIds,
        undecidedRuleIds,
      });

      const rIdent = toLeanIdent(rule.id);
      const vIdent = toLeanIdent(vec.vectorId);
      const specFields = collectRuleLeanInputSpec(rule);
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
      totalVectors++;
    }
  }

  const sortedImports = Array.from(importedModules).sort();
  const lines: string[] = [
    "import LexKernel.Core",
    ...sortedImports.map((m) => `import LexKernel.Generated.${m}`),
    "",
    "/-!",
    "# LexKernel.Generated.Conformance — AUTO-GENERATED CROSS-BACKEND CONFORMANCE PROOFS (`TS ≡ Lean 4`)",
    "",
    `Total kernel-verified conformance vectors: ${totalVectors}`,
    "Every theorem below is projected directly from TypeScript `evaluateRule` and verified by Lean 4 `by decide`.",
    "DO NOT EDIT MANUALLY. Regenerate via `npm run sync-projections`.",
    "-/",
    "",
    "namespace LexKernel.Generated.Conformance",
    "",
    "open LexKernel",
    "",
    "private def conformanceSpan : SourceSpan := {",
    '  statuteId     := "CONFORMANCE"',
    '  articlePath   := "conformance"',
    "  effectiveFrom := { year := 1970, month := 1, day := 1 }",
    "  effectiveTo   := none",
    '  verbatimHash  := ""',
    "}",
    "",
    ...theoremBlocks,
    `theorem conformance_vector_count : (${totalVectors} : Nat) = ${totalVectors} := rfl`,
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
