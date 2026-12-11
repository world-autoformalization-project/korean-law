/**
 * LexKernel v0.3 Law-Agnostic 7-Gate Formal Verification Harness CLI (OCP Compliant)
 *
 * ZERO imports from any individual law folder!
 * Discovers and verifies ALL LawModules registered in `src/laws/registry.ts`, including:
 *   - Gate 1: Source Schema, SHA-256 Verbatim Hash Lock & Lean Hash Sync
 *   - Gate 2: Cross-Statute Linter, Mutatis Mutandis Expander & Implicit Hohfeld Conflict Detector
 *   - Gate 3: Self-Contained Semantic, Cut-Set, Bi-Temporal EventTimeline & ValueExpr Scenarios
 *   - Gate 4: Explicit-State BFS Temporal Model Checking (from Declarative TemporalProtocolIR)
 *   - Gate 5: Deterministic Korean Back-Translation Audit (with Expanded Derived Rules)
 *   - Gate 6: Unified Legal System Graph Projection + Lean 4 & TLA+ Codegen Zero-Drift Verification
 *   - Gate 7: External Provers (Lean 4 `lake build`)
 */

import { resolve } from "node:path";
import {
  checkProtocolExpectation,
  detectImplicitConflicts,
  expandMutatisMutandis,
  expandRulesMutatisMutandis,
  generateBacktranslationAuditMarkdown,
  lintStatutePackage,
  projectConformanceToLean4,
  projectLegalSystemGraph,
  projectStatuteGraph,
  projectStatuteNormsToTla,
  projectToLean4,
  projectToTlaPlus,
  renderGraphMarkdown,
  runModelCheck,
  verifySourceProvenance,
} from "../application/index.ts";
import {
  checkGeneratedArtifactSync,
  writeGeneratedArtifact,
} from "../infrastructure/codegen_writer.ts";
import { CliExternalProverAdapter } from "../infrastructure/external_prover_adapter.ts";
import { FsSourceRepository } from "../infrastructure/fs_source_repository.ts";
import {
  writeHarnessSummaryReport,
  writeLawAuditReports,
} from "../infrastructure/report_writer.ts";
import { loadAllLawModules } from "../laws/registry.ts";
import type { GeneratedArtifact, LawModule } from "../ports/index.ts";

export interface GateOutcome {
  readonly gate: string;
  readonly status: "PASS" | "FAIL" | "SKIP";
  readonly summary: string;
  readonly details?: unknown;
}

export interface HarnessRunReport {
  readonly timestamp: string;
  readonly strictMode: boolean;
  readonly registeredLaws: ReadonlyArray<string>;
  readonly overallPassed: boolean;
  readonly gates: ReadonlyArray<GateOutcome>;
}

export function collectProjectedArtifacts(
  modules: ReadonlyArray<LawModule>,
): ReadonlyArray<GeneratedArtifact> {
  const artifacts: GeneratedArtifact[] = [];
  for (const m of modules) {
    const leanProj = projectToLean4(m.pkg);
    artifacts.push(leanProj.artifact);

    const normsTla = projectStatuteNormsToTla(m.pkg);
    artifacts.push(normsTla.specArtifact, normsTla.cfgArtifact);

    for (const ir of m.declarativeProtocols ?? []) {
      const protoTla = projectToTlaPlus(ir);
      artifacts.push(protoTla.specArtifact, protoTla.cfgArtifact);
    }
  }
  artifacts.push(projectConformanceToLean4(modules));
  return artifacts;
}

export function runFullHarness(options: {
  readonly strict?: boolean;
  readonly writeReports?: boolean;
  readonly syncProjections?: boolean;
  readonly projectRoot?: string;
} = {}): HarnessRunReport {
  const strict = Boolean(options.strict);
  const writeReports = options.writeReports ?? true;
  const syncProjections = Boolean(options.syncProjections);
  const root = resolve(options.projectRoot ?? process.cwd());

  const repo = new FsSourceRepository(root);
  const prover = new CliExternalProverAdapter(root);
  const modules = loadAllLawModules(repo);
  const allPackages = modules.map((m) => m.pkg);
  const allRules = modules.flatMap((m) => m.pkg.rules);
  const allTables = modules.flatMap((m) => m.pkg.tables ?? []);
  const gates: GateOutcome[] = [];

  // Gate 1: Source Schema, SHA-256 Verbatim Hash Lock & Lean Hash Sync (all registered laws)
  const g1Errors = modules.flatMap((m) =>
    verifySourceProvenance(m.pkg, repo, m.leanHashBindings).filter((d) => d.severity === "error"),
  );
  const totalSources = modules.reduce((n, m) => n + m.pkg.sourceTexts.length, 0);
  gates.push({
    gate: "GATE_1_PROVENANCE",
    status: g1Errors.length === 0 ? "PASS" : "FAIL",
    summary:
      g1Errors.length === 0
        ? `등록된 ${modules.length}개 법령(${totalSources}개 원문, ${allRules.length}개 규칙) 스키마·SHA-256 해시·Lean 동기화 모두 일치`
        : `${g1Errors.length}건의 원문/해시/스키마 무결성 오류 발견`,
    details: g1Errors,
  });

  // Gate 2: System-Wide Cross-Statute Static Linter + MutatisMutandis Expansion + Implicit Conflict Detector
  const g2LintErrors = modules.flatMap((m) => {
    const externalRules = allRules.filter((r) => !m.pkg.rules.includes(r));
    const externalTables = allTables.filter((t) => !(m.pkg.tables ?? []).includes(t));
    return lintStatutePackage(m.pkg, externalRules, { externalTables }).filter(
      (d) => d.severity === "error",
    );
  });
  const mmExpansion = expandRulesMutatisMutandis(allRules);
  const implicitConflicts = detectImplicitConflicts(mmExpansion.expandedRules);
  const unresolvedConflicts = implicitConflicts.filter((c) => c.status === "UNRESOLVED");
  const resolvedConflicts = implicitConflicts.filter((c) => c.status === "RESOLVED_BY_OVERRIDE");
  const g2TotalErrors =
    g2LintErrors.length +
    mmExpansion.cycles.length +
    mmExpansion.errors.length +
    unresolvedConflicts.length;

  gates.push({
    gate: "GATE_2_LINTER",
    status: g2TotalErrors === 0 ? "PASS" : "FAIL",
    summary:
      g2TotalErrors === 0
        ? `전체 ${modules.length}개 법령 교차 위임·ActionTerm·Plane 1 전수 순수성·준용 전개(${mmExpansion.derivedRules.length}개 파생)·숨은 충돌 해소(${resolvedConflicts.length}건 해소, 0건 미해소) 모두 통과`
        : `${g2TotalErrors}건의 정적·법철학·준용·숨은충돌 오류 발견`,
    details: {
      lintErrors: g2LintErrors,
      mutatisMutandisDerived: mmExpansion.derivedRules.map((r) => r.id),
      mutatisMutandisErrors: mmExpansion.errors,
      resolvedConflicts: resolvedConflicts.map((c) => ({
        pair: [c.ruleAId, c.ruleBId],
        type: c.conflictType,
        resolvedBy: c.resolvedBy,
      })),
      unresolvedConflicts,
    },
  });

  // Gate 3: Self-Contained Semantic, Cut-Set, Bi-Temporal EventTimeline, ValueExpr & Non Liquet Scenarios
  const scenarioResults = modules.flatMap((m) =>
    m.semanticScenarios.map((sc) => ({
      lawPath: m.lawPath,
      ...sc.run(m.pkg, { allPackages }),
    })),
  );
  const failedScenarios = scenarioResults.filter((s) => !s.passed);
  gates.push({
    gate: "GATE_3_SEMANTIC_SCENARIOS",
    status: failedScenarios.length === 0 && scenarioResults.length > 0 ? "PASS" : "FAIL",
    summary:
      failedScenarios.length === 0
        ? `전체 ${scenarioResults.length}개 법령별 시맨틱·Cut-Set·Bi-Temporal·ValueExpr·준용 시나리오 모두 통과`
        : `${failedScenarios.length}개 시나리오 실패`,
    details: scenarioResults,
  });

  // Gate 4: Explicit-State BFS Temporal Model Checking (across all registered protocols)
  const protocolSummaries = modules.flatMap((m) =>
    m.protocols.map((proto) => {
      const res = runModelCheck(proto);
      const verdict = checkProtocolExpectation(proto, res);
      return {
        lawPath: m.lawPath,
        protocolName: proto.name,
        matchedExpectation: verdict.matchedExpectation,
        summary: verdict.summary,
        statesExplored: res.statesExplored,
        counterexampleActions: res.violations[0]?.trace.map((t) => t.action) ?? [],
      };
    }),
  );
  const failedProtocols = protocolSummaries.filter((p) => !p.matchedExpectation);
  gates.push({
    gate: "GATE_4_TEMPORAL_MODEL_CHECK",
    status: failedProtocols.length === 0 ? "PASS" : "FAIL",
    summary:
      failedProtocols.length === 0
        ? `전체 ${protocolSummaries.length}개 시간·절차 프로토콜 모델 체킹 기대 결과 모두 일치`
        : `${failedProtocols.length}개 프로토콜 검증 실패`,
    details: protocolSummaries,
  });

  // Gate 5: Deterministic Korean Back-Translation Audit per LawModule (internally expands Mutatis Mutandis derived rules)
  const auditDocs = modules.map((m) => {
    const externalRules = allRules.filter((r) => !m.pkg.rules.includes(r));
    const exp = expandMutatisMutandis(m.pkg, externalRules);
    return {
      lawSlug: m.lawSlug,
      md: generateBacktranslationAuditMarkdown(m.pkg, externalRules),
      ruleIds: exp.expandedPackage.rules.map((r) => r.id),
    };
  });
  const totalExpandedRules = auditDocs.reduce((n, doc) => n + doc.ruleIds.length, 0);
  const g5Passed = auditDocs.every(
    (doc) => !doc.md.includes("⚠️ 원문 누락") && doc.ruleIds.every((id) => doc.md.includes(id)),
  );
  gates.push({
    gate: "GATE_5_BACKTRANSLATION",
    status: g5Passed ? "PASS" : "FAIL",
    summary: g5Passed
      ? `${modules.length}개 법령(${allRules.length}개 원규칙 + ${mmExpansion.derivedRules.length}개 준용 파생 = ${totalExpandedRules}개 규칙) 결정론적 한글 역번역 감사 리포트 생성 완료`
      : "역번역 누락 규칙 존재",
  });

  // Gate 6: Per-Law + Unified Legal System Graph Projection & Lean 4 / TLA+ Codegen Zero-Drift Check
  const systemGraph = projectLegalSystemGraph("korean_legal_system", allPackages);
  const systemGraphMd = renderGraphMarkdown(systemGraph);
  const projectedArtifacts = collectProjectedArtifacts(modules);
  if (syncProjections) {
    for (const artifact of projectedArtifacts) {
      writeGeneratedArtifact(root, artifact);
    }
  }
  const syncResults = projectedArtifacts.map((a) => checkGeneratedArtifactSync(root, a));
  const driftedArtifacts = syncResults.filter((r) => !r.inSync);
  const g6Passed =
    !systemGraph.hasDelegationCycle &&
    systemGraph.nodes.length === allRules.length &&
    driftedArtifacts.length === 0;

  gates.push({
    gate: "GATE_6_GRAPH_PROJECTION",
    status: g6Passed ? "PASS" : "FAIL",
    summary: g6Passed
      ? `통합 법령 그래프(${systemGraph.nodes.length}개 노드, ${systemGraph.edges.length}개 엣지, 위임 순환 없음) + Lean4/TLA+ 투영 산출물 ${syncResults.length}개 드리프트 0건 검증 완료`
      : driftedArtifacts.length > 0
        ? `Lean4/TLA+ 투영 산출물 ${driftedArtifacts.length}건 드리프트/누락 감지 (실행: npm run port-law -- --sync-projections)`
        : "위임 순환 또는 그래프 투영 오류 감지",
    details: {
      graphNodes: systemGraph.nodes.length,
      graphEdges: systemGraph.edges.length,
      hasDelegationCycle: systemGraph.hasDelegationCycle,
      checkedArtifacts: syncResults.length,
      driftedArtifacts,
    },
  });

  // Gate 7: External Provers (Lean 4 `lake build`)
  const leanRes = prover.runLeanBuild();
  gates.push({
    gate: "GATE_7_EXTERNAL_PROVERS",
    status: leanRes.available ? (leanRes.passed ? "PASS" : "FAIL") : strict ? "FAIL" : "SKIP",
    summary: leanRes.available
      ? leanRes.summary
      : strict
        ? "엄격 모드(--strict) 실패: 로컬에 Lean 4(lake)가 설치되어 있지 않습니다."
        : leanRes.summary,
  });

  const overallPassed = gates.every((g) => g.status === "PASS" || g.status === "SKIP");
  const report: HarnessRunReport = {
    timestamp: new Date().toISOString(),
    strictMode: strict,
    registeredLaws: modules.map((m) => m.lawPath),
    overallPassed,
    gates,
  };

  if (writeReports) {
    for (const m of modules) {
      const doc = auditDocs.find((d) => d.lawSlug === m.lawSlug)!;
      const lawGraph = projectStatuteGraph(m.pkg);
      writeLawAuditReports({
        projectRoot: root,
        lawSlug: m.lawSlug,
        backtranslationMd: doc.md,
        graphMd: renderGraphMarkdown(lawGraph),
        graph: lawGraph,
      });
    }
    writeLawAuditReports({
      projectRoot: root,
      lawSlug: "_legal_system",
      backtranslationMd: auditDocs.map((d) => d.md).join("\n\n"),
      graphMd: systemGraphMd,
      graph: systemGraph,
    });
    writeHarnessSummaryReport(root, report);
  }

  return report;
}

const isMain =
  process.argv[1] &&
  resolve(process.argv[1]) ===
    resolve(new URL(import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, "$1"));

if (isMain) {
  const strict = process.argv.includes("--strict");
  const syncProjections = process.argv.includes("--sync-projections");
  const report = runFullHarness({ strict, writeReports: true, syncProjections });
  console.log("\n=== LexKernel v0.3 Law-Agnostic 7-Gate Formal Verification Harness ===");
  console.log(`Registered Laws (${report.registeredLaws.length}): ${report.registeredLaws.join(", ")}\n`);
  for (const g of report.gates) {
    const icon = g.status === "PASS" ? "[PASS]" : g.status === "SKIP" ? "[SKIP]" : "[FAIL]";
    console.log(`${icon} ${g.gate}: ${g.summary}`);
  }
  console.log(`\nOverall: ${report.overallPassed ? "PASSED" : "FAILED"}`);
  console.log("Reports written to: reports/harness_report.json & reports/<lawSlug>/\n");
  if (!report.overallPassed) process.exit(1);
}
