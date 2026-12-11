/**
 * Application Service: Normative Graph Projection, Delegation & Mutatis Mutandis Acyclicity Check (Gate 6)
 * Pure Application Layer: ZERO I/O.
 */

import type { StatutePackage } from "../domain/index.ts";
import { detectMutatisMutandisCycles } from "./expander.ts";

export interface GraphNode {
  readonly id: string;
  readonly label: string;
  readonly rank: string;
  readonly articlePath: string;
  readonly slotCount: number;
  readonly temporalAnchorKey?: string;
}

export interface GraphEdge {
  readonly from: string;
  readonly to: string;
  readonly kind: "reference" | "override" | "delegatedFrom" | "mutatisMutandis";
  readonly detail?: string;
}

export interface ProjectedStatuteGraph {
  readonly lawSlug: string;
  readonly nodes: ReadonlyArray<GraphNode>;
  readonly edges: ReadonlyArray<GraphEdge>;
  readonly hasDelegationCycle: boolean;
  readonly hasMutatisMutandisCycle: boolean;
}

function detectCycle(
  nodes: ReadonlyArray<GraphNode>,
  edges: ReadonlyArray<GraphEdge>,
  filterKind: GraphEdge["kind"],
): boolean {
  const adj = new Map<string, string[]>();
  for (const n of nodes) adj.set(n.id, []);
  for (const e of edges) {
    if (e.kind === filterKind) adj.get(e.from)?.push(e.to);
  }
  const color = new Map<string, 0 | 1 | 2>();
  const dfs = (u: string): boolean => {
    color.set(u, 1);
    for (const v of adj.get(u) ?? []) {
      const c = color.get(v) ?? 0;
      if (c === 1) return true;
      if (c === 0 && dfs(v)) return true;
    }
    color.set(u, 2);
    return false;
  };
  for (const n of nodes) {
    if ((color.get(n.id) ?? 0) === 0 && dfs(n.id)) return true;
  }
  return false;
}

export function projectStatuteGraph(pkg: StatutePackage): ProjectedStatuteGraph {
  return projectLegalSystemGraph(pkg.lawSlug, [pkg]);
}

/** Projects a unified cross-statute graph across multiple Korean legal hierarchy tiers (헌법·법률·시행령) */
export function projectLegalSystemGraph(
  graphName: string,
  packages: ReadonlyArray<StatutePackage>,
): ProjectedStatuteGraph {
  const allRules = packages.flatMap((p) => p.rules);
  const nodes: GraphNode[] = allRules.map((r) => ({
    id: r.id,
    label: `${r.source.articlePath}: ${r.title}`,
    rank: r.rank,
    articlePath: r.source.articlePath,
    slotCount: r.slots.length,
    ...(r.temporalAnchorKey ? { temporalAnchorKey: r.temporalAnchorKey } : {}),
  }));

  const edges: GraphEdge[] = [];
  for (const r of allRules) {
    for (const ref of r.references) edges.push({ from: r.id, to: ref, kind: "reference" });
    for (const ov of r.overrides) {
      edges.push({ from: r.id, to: ov.targetRuleId, kind: "override", detail: ov.reason });
    }
    if (r.delegatedFrom) edges.push({ from: r.id, to: r.delegatedFrom, kind: "delegatedFrom" });
    if (r.mutatisMutandis) {
      edges.push({ from: r.id, to: r.mutatisMutandis.targetRuleId, kind: "mutatisMutandis" });
    }
  }

  const mmCycles = detectMutatisMutandisCycles(allRules);

  return {
    lawSlug: graphName,
    nodes,
    edges,
    hasDelegationCycle: detectCycle(nodes, edges, "delegatedFrom"),
    hasMutatisMutandisCycle: mmCycles.length > 0,
  };
}

export function renderGraphMarkdown(graph: ProjectedStatuteGraph): string {
  const lines: string[] = [
    `# 규범 의존성·위임·우선순위·준용 그래프 — \`${graph.lawSlug}\``,
    "",
    `- **노드(규범) 수:** ${graph.nodes.length} | **엣지(관계) 수:** ${graph.edges.length} | **위임 순환 여부:** ${graph.hasDelegationCycle ? "⚠️ 순환 감지" : "✅ 순환 없음"} | **준용 순환 여부:** ${graph.hasMutatisMutandisCycle ? "⚠️ 순환 감지" : "✅ 순환 없음"}`,
    "",
    "```mermaid",
    "flowchart LR",
  ];

  for (const n of graph.nodes) {
    const safeId = n.id.replace(/[^a-zA-Z0-9_]/g, "_");
    const safeLabel = `${n.id} (${n.articlePath})`.replace(/"/g, "'");
    lines.push(`  ${safeId}["${safeLabel}"]`);
  }

  for (const e of graph.edges) {
    const fromId = e.from.replace(/[^a-zA-Z0-9_]/g, "_");
    const toId = e.to.replace(/[^a-zA-Z0-9_]/g, "_");
    switch (e.kind) {
      case "override":
        lines.push(`  ${fromId} ==>|"override: ${e.detail}"| ${toId}`);
        break;
      case "delegatedFrom":
        lines.push(`  ${fromId} -.->|"위임근거"| ${toId}`);
        break;
      case "mutatisMutandis":
        lines.push(`  ${fromId} ==>|"준용"| ${toId}`);
        break;
      case "reference":
        lines.push(`  ${fromId} -->|"참조"| ${toId}`);
        break;
    }
  }

  lines.push("```", "");
  return lines.join("\n");
}
