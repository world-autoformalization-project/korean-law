/**
 * Mechanical Architecture Fitness Tests (ArchUnit for LexKernel)
 *
 * Enforces Hexagonal/DDD boundaries, Plane 1/2 Firewall, Korean Legal Hierarchy alignment,
 * SRP modular layout, and Registry completeness so agents CANNOT accidentally break architecture.
 */

import assert from "node:assert/strict";
import { existsSync, readdirSync, readFileSync } from "node:fs";
import { join, relative, resolve } from "node:path";
import test from "node:test";
import type { NormRank } from "../src/domain/index.ts";
import { FsSourceRepository } from "../src/infrastructure/fs_source_repository.ts";
import { loadAllLawModules } from "../src/laws/registry.ts";
import type { LegalHierarchyTier } from "../src/ports/index.ts";

const ROOT = resolve(process.cwd());
const SRC = resolve(ROOT, "src");

function collectTsFiles(dir: string): string[] {
  if (!existsSync(dir)) return [];
  const results: string[] = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) results.push(...collectTsFiles(full));
    else if (entry.isFile() && entry.name.endsWith(".ts")) results.push(full);
  }
  return results;
}

function extractImportSpecifiers(filePath: string): string[] {
  const text = readFileSync(filePath, "utf-8");
  const specs: string[] = [];
  const re = /(?:import|export)\s+(?:type\s+)?(?:[\s\S]*?\s+from\s+)?["']([^"']+)["']/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(text)) !== null) {
    specs.push(m[1]!);
  }
  return specs;
}

test("ArchRule 1: src/domain/** is 100% pure (zero I/O, zero outer layers)", () => {
  const files = collectTsFiles(join(SRC, "domain"));
  assert.ok(files.length >= 9);
  const forbidden = [/^node:/, /\/application\//, /\/infrastructure\//, /\/laws\//, /\/harness\//, /\/interpretive\//, /\/ports\//];
  for (const f of files) {
    for (const spec of extractImportSpecifiers(f)) {
      for (const pat of forbidden) {
        assert.equal(
          pat.test(spec),
          false,
          `Domain purity violation in ${relative(ROOT, f)}: forbidden import "${spec}"`,
        );
      }
    }
  }
});

test("ArchRule 2: src/ports/** depends ONLY on domain/ or ports/ (zero I/O, zero implementations)", () => {
  const files = collectTsFiles(join(SRC, "ports"));
  assert.ok(files.length >= 5);
  for (const f of files) {
    for (const spec of extractImportSpecifiers(f)) {
      const allowed = spec.startsWith("../domain/") || spec.startsWith("./");
      assert.equal(
        allowed,
        true,
        `Port boundary violation in ${relative(ROOT, f)}: forbidden import "${spec}"`,
      );
    }
  }
});

test("ArchRule 3: src/application/** (including projectors/**) is pure (zero node:fs/child_process, zero infrastructure/laws/harness/interpretive)", () => {
  const files = collectTsFiles(join(SRC, "application"));
  assert.ok(files.length >= 9);
  const forbidden = [/^node:fs/, /^node:child_process/, /\/infrastructure\//, /\/laws\//, /\/harness\//, /\/interpretive\//];
  for (const f of files) {
    for (const spec of extractImportSpecifiers(f)) {
      for (const pat of forbidden) {
        assert.equal(
          pat.test(spec),
          false,
          `Application purity violation in ${relative(ROOT, f)}: forbidden import "${spec}"`,
        );
      }
    }
  }
});

test("ArchRule 9: src/application/projectors/** exists and emits zero-I/O deterministic Lean 4 & TLA+ codegen", () => {
  const projectorFiles = collectTsFiles(join(SRC, "application", "projectors"));
  assert.ok(projectorFiles.some((f) => f.endsWith("lean_projector.ts")));
  assert.ok(projectorFiles.some((f) => f.endsWith("tla_projector.ts")));
  for (const f of projectorFiles) {
    for (const spec of extractImportSpecifiers(f)) {
      assert.equal(/^node:/.test(spec), false, `Projector I/O violation in ${relative(ROOT, f)}: "${spec}"`);
      assert.equal(spec.includes("/infrastructure/"), false, `Projector infra violation in ${relative(ROOT, f)}: "${spec}"`);
    }
  }
});

test("ArchRule 4: src/laws/** performs ZERO direct I/O (DIP — must use SourceRepositoryPort)", () => {
  const files = collectTsFiles(join(SRC, "laws"));
  for (const f of files) {
    for (const spec of extractImportSpecifiers(f)) {
      assert.equal(
        /^node:(fs|child_process)/.test(spec),
        false,
        `DIP violation in ${relative(ROOT, f)}: direct I/O import "${spec}" is forbidden in src/laws/**`,
      );
    }
  }
});

test("ArchRule 5: Plane 1 -> Plane 2 Firewall (domain, ports, application, laws NEVER import interpretive/)", () => {
  for (const layer of ["domain", "ports", "application", "laws"]) {
    for (const f of collectTsFiles(join(SRC, layer))) {
      for (const spec of extractImportSpecifiers(f)) {
        assert.equal(
          spec.includes("/interpretive/"),
          false,
          `Plane 1/2 firewall breach in ${relative(ROOT, f)}: cannot import "${spec}"`,
        );
      }
    }
  }
});

test("ArchRule 6: src/harness/** is Law-Agnostic (OCP — imports ONLY ../laws/registry.ts, never concrete laws)", () => {
  const files = collectTsFiles(join(SRC, "harness"));
  for (const f of files) {
    for (const spec of extractImportSpecifiers(f)) {
      if (spec.includes("/laws/")) {
        assert.equal(
          spec.endsWith("/laws/registry.ts"),
          true,
          `OCP violation in ${relative(ROOT, f)}: harness imported concrete law "${spec}" instead of ../laws/registry.ts`,
        );
      }
    }
  }
});

test("ArchRule 7 & 8: Every law directory matches Korean legal hierarchy, SRP layout, and is registered in registry.ts", () => {
  const repo = new FsSourceRepository(ROOT);
  const loadedModules = loadAllLawModules(repo);
  const loadedPaths = new Set(loadedModules.map((m) => m.lawPath));

  const tierToRank: Record<LegalHierarchyTier, NormRank> = {
    constitution: "constitution",
    statutes: "statute",
    decrees: "presidentialDecree",
    ministerial_rules: "ministerialRule",
    local_ordinances: "localOrdinance",
  };
  const requiredFiles = [
    "source_texts.json",
    "slots.ts",
    "rules/index.ts",
    "protocols.ts",
    "scenarios.ts",
    "index.ts",
  ];

  const discoveredPaths: string[] = [];
  for (const tier of Object.keys(tierToRank) as LegalHierarchyTier[]) {
    const tierDir = join(SRC, "laws", tier);
    if (!existsSync(tierDir)) continue;
    for (const entry of readdirSync(tierDir, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const lawPath = `${tier}/${entry.name}`;
      discoveredPaths.push(lawPath);

      // Must be registered in src/laws/registry.ts
      assert.equal(
        loadedPaths.has(lawPath as `${LegalHierarchyTier}/${string}`),
        true,
        `Unregistered law folder "${lawPath}": register it in src/laws/registry.ts!`,
      );

      // Must follow SRP modular layout
      for (const reqFile of requiredFiles) {
        assert.equal(
          existsSync(join(tierDir, entry.name, reqFile)),
          true,
          `SRP layout violation in "${lawPath}": missing required file "${reqFile}"`,
        );
      }
    }
  }

  assert.equal(discoveredPaths.length, loadedModules.length);

  // Korean legal hierarchy folder MUST match every rule's NormRank
  for (const mod of loadedModules) {
    const expectedRank = tierToRank[mod.tier];
    for (const rule of mod.pkg.rules) {
      assert.equal(
        rule.rank,
        expectedRank,
        `Korean legal hierarchy mismatch in ${mod.lawPath}: rule ${rule.id} has rank="${rule.rank}", expected "${expectedRank}"`,
      );
    }
  }
});

test("ArchRule 10: Distributed module READMEs, governance docs, pre-commit hooks, and Keep a Changelog hygiene", () => {
  const requiredDocsAndHooks = [
    "README.md",
    "README.en.md",
    "AGENTS.md",
    "CONTRIBUTING.md",
    "CHANGELOG.md",
    "docs/DOCUMENTATION_GUIDELINES.md",
    "docs/LAW_PORTING_PROCEDURE.md",
    ".githooks/pre-commit",
    ".githooks/commit-msg",
    ".pre-commit-config.yaml",
    "src/domain/README.md",
    "src/ports/README.md",
    "src/application/README.md",
    "src/infrastructure/README.md",
    "src/laws/README.md",
    "src/interpretive/README.md",
    "src/harness/README.md",
    "lean/README.md",
    "tla/README.md",
  ];

  for (const rel of requiredDocsAndHooks) {
    assert.equal(
      existsSync(join(ROOT, rel)),
      true,
      `Documentation/Governance hygiene violation: missing required file "${rel}" (see docs/DOCUMENTATION_GUIDELINES.md)`,
    );
  }

  const changelog = readFileSync(join(ROOT, "CHANGELOG.md"), "utf-8");
  assert.equal(
    changelog.includes("## [Unreleased]"),
    true,
    'CHANGELOG.md must contain a "## [Unreleased]" section (Keep a Changelog 1.1.0)',
  );
});
