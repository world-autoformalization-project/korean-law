/**
 * Port: CodegenOutputPort (DIP — decouples Pure Application Projectors from filesystem writing/sync verification)
 */

export interface GeneratedArtifact {
  /** Workspace-relative POSIX path, e.g. `lean/LexKernel/Generated/HousingLease.lean` or `tla/generated/HousingLeaseProtocol.tla` */
  readonly relativePath: string;
  readonly kind: "lean4" | "tla_spec" | "tla_cfg";
  readonly content: string;
}

export interface ArtifactSyncResult {
  readonly relativePath: string;
  readonly inSync: boolean;
  readonly exists: boolean;
  readonly reason?: string;
}

export interface CodegenOutputPort {
  writeArtifact(artifact: GeneratedArtifact): void;
  checkArtifactSync(artifact: GeneratedArtifact): ArtifactSyncResult;
}
