/**
 * Port: SourceRepositoryPort (DIP — decouples Laws & Application from filesystem/crypto)
 */

import type { SourceTextRecord } from "../domain/index.ts";

export interface SourceRepositoryPort {
  /** Loads `src/laws/<lawPath>/source_texts.json` (e.g. `statutes/housing_lease`) */
  loadSourceTexts(lawPath: string): ReadonlyArray<SourceTextRecord>;
  computeHash(verbatimText: string): string;
  readLeanSource(relativeLeanPath: string): string | null;
}
