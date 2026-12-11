/**
 * Validates CHANGELOG.md against Keep a Changelog 1.1.0 & docs/DOCUMENTATION_GUIDELINES.md.
 */

import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";

const ALLOWED_SECTIONS = new Set([
  "Added",
  "Changed",
  "Deprecated",
  "Removed",
  "Fixed",
  "Security",
]);

const changelogPath = resolve(process.cwd(), "CHANGELOG.md");
if (!existsSync(changelogPath)) {
  console.error("ERROR: CHANGELOG.md not found at repository root.");
  process.exit(1);
}

const content = readFileSync(changelogPath, "utf-8").replace(/\r\n/g, "\n");
const lines = content.split("\n");
const errors = [];

if (!content.startsWith("# Changelog\n")) {
  errors.push('CHANGELOG.md must start with "# Changelog".');
}

const unreleasedIdx = lines.findIndex((l) => l.trim() === "## [Unreleased]");
if (unreleasedIdx === -1) {
  errors.push('CHANGELOG.md must contain a "## [Unreleased]" section.');
}

const versionHeadingRe = /^## \[(Unreleased|\d+\.\d+\.\d+)\](?: - \d{4}-\d{2}-\d{2})?$/;
for (let i = 0; i < lines.length; i++) {
  const line = lines[i];
  if (line.startsWith("## ") && !versionHeadingRe.test(line)) {
    errors.push(`Line ${i + 1}: invalid version heading "${line}". Expected "## [Unreleased]" or "## [X.Y.Z] - YYYY-MM-DD".`);
  }
  if (line.startsWith("### ")) {
    const sec = line.slice(4).trim();
    if (!ALLOWED_SECTIONS.has(sec)) {
      errors.push(`Line ${i + 1}: invalid subsection "### ${sec}". Allowed: ${[...ALLOWED_SECTIONS].join(", ")}.`);
    }
  }
  if (line.startsWith("- ") && line.length > 220) {
    errors.push(`Line ${i + 1}: changelog bullet exceeds 220 chars (${line.length}); keep entries concise (1 line).`);
  }
}

if (errors.length > 0) {
  console.error("CHANGELOG.md validation failed:\n" + errors.map((e) => `  - ${e}`).join("\n"));
  process.exit(1);
}

console.log("CHANGELOG.md validated cleanly (Keep a Changelog 1.1.0).");
