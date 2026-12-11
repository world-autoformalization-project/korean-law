/**
 * Infrastructure Adapter: Audit, Graph & Codegen Artifact Writer.
 */

import { mkdirSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import type { ProjectedStatuteGraph } from "../application/projection.ts";

export {
  FsCodegenOutputAdapter,
  checkGeneratedArtifactSync,
  writeGeneratedArtifact,
} from "./codegen_writer.ts";

export function writeLawAuditReports(params: {
  projectRoot: string;
  lawSlug: string;
  backtranslationMd: string;
  graphMd: string;
  graph: ProjectedStatuteGraph;
}): void {
  const lawReportDir = resolve(params.projectRoot, "reports", params.lawSlug);
  mkdirSync(lawReportDir, { recursive: true });
  writeFileSync(resolve(lawReportDir, "backtranslation_audit.md"), params.backtranslationMd, "utf-8");
  writeFileSync(resolve(lawReportDir, "statute_graph.md"), params.graphMd, "utf-8");
  writeFileSync(
    resolve(lawReportDir, "statute_graph.json"),
    JSON.stringify(params.graph, null, 2) + "\n",
    "utf-8",
  );
}

export function writeHarnessSummaryReport(projectRoot: string, report: unknown): void {
  const reportsDir = resolve(projectRoot, "reports");
  mkdirSync(reportsDir, { recursive: true });
  writeFileSync(
    resolve(reportsDir, "harness_report.json"),
    JSON.stringify(report, null, 2) + "\n",
    "utf-8",
  );
}
