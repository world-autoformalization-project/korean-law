/**
 * Infrastructure Adapter: Filesystem Codegen Artifact Writer & Zero-Drift Verifier.
 * Implements `CodegenOutputPort` (Imperative Shell).
 */

import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import type {
  ArtifactSyncResult,
  CodegenOutputPort,
  GeneratedArtifact,
} from "../ports/index.ts";

function normalizeNewlines(s: string): string {
  return s.replace(/\r\n/g, "\n");
}

export function writeGeneratedArtifact(projectRoot: string, artifact: GeneratedArtifact): string {
  const fullPath = resolve(projectRoot, artifact.relativePath);
  mkdirSync(dirname(fullPath), { recursive: true });
  writeFileSync(fullPath, normalizeNewlines(artifact.content), "utf-8");
  return fullPath;
}

export function checkGeneratedArtifactSync(
  projectRoot: string,
  artifact: GeneratedArtifact,
): ArtifactSyncResult {
  const fullPath = resolve(projectRoot, artifact.relativePath);
  if (!existsSync(fullPath)) {
    return {
      relativePath: artifact.relativePath,
      inSync: false,
      exists: false,
      reason: `생성 산출물 파일이 존재하지 않습니다: ${artifact.relativePath}`,
    };
  }
  const actual = normalizeNewlines(readFileSync(fullPath, "utf-8"));
  const expected = normalizeNewlines(artifact.content);
  if (actual !== expected) {
    return {
      relativePath: artifact.relativePath,
      inSync: false,
      exists: true,
      reason: `IR 투영 산출물 드리프트 감지: ${artifact.relativePath}의 내용이 최신 Normative IR 투영 결과와 다릅니다.`,
    };
  }
  return {
    relativePath: artifact.relativePath,
    inSync: true,
    exists: true,
  };
}

export class FsCodegenOutputAdapter implements CodegenOutputPort {
  private readonly projectRoot: string;

  constructor(projectRoot: string = process.cwd()) {
    this.projectRoot = resolve(projectRoot);
  }

  writeArtifact(artifact: GeneratedArtifact): void {
    writeGeneratedArtifact(this.projectRoot, artifact);
  }

  checkArtifactSync(artifact: GeneratedArtifact): ArtifactSyncResult {
    return checkGeneratedArtifactSync(this.projectRoot, artifact);
  }
}
