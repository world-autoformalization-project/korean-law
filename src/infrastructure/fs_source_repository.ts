/**
 * Infrastructure Adapter: Filesystem & SHA-256 SourceRepositoryPort Implementation.
 * ALL filesystem reading & hashing lives here (Imperative Shell).
 */

import { createHash } from "node:crypto";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import type { SourceTextRecord } from "../domain/index.ts";
import type { SourceRepositoryPort } from "../ports/index.ts";

export function sha256Verbatim(verbatimText: string): string {
  const normalized = verbatimText.replace(/\r\n/g, "\n").trim();
  return createHash("sha256").update(normalized, "utf-8").digest("hex");
}

export class FsSourceRepository implements SourceRepositoryPort {
  private readonly projectRoot: string;

  constructor(projectRoot: string = process.cwd()) {
    this.projectRoot = resolve(projectRoot);
  }

  loadSourceTexts(lawPath: string): ReadonlyArray<SourceTextRecord> {
    const filePath = resolve(this.projectRoot, "src", "laws", lawPath, "source_texts.json");
    if (!existsSync(filePath)) {
      throw new Error(`source_texts.json not found for law '${lawPath}': ${filePath}`);
    }
    const parsed: SourceTextRecord[] = JSON.parse(readFileSync(filePath, "utf-8"));
    return Object.freeze(parsed.map((r) => Object.freeze(r)));
  }

  computeHash(verbatimText: string): string {
    return sha256Verbatim(verbatimText);
  }

  readLeanSource(relativeLeanPath: string): string | null {
    const filePath = resolve(this.projectRoot, "lean", relativeLeanPath);
    if (!existsSync(filePath)) return null;
    return readFileSync(filePath, "utf-8");
  }
}
