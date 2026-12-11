/**
 * 주택임대차보호법 시행령 제10조·제11조 Bi-Temporal 소액임차인 기준표 (단위: 원)
 * v0.3: 선언적 `BiTemporalTable` IR로서 `StatutePackage.tables`에 직접 내재화된다.
 */

import type { BiTemporalTable } from "../../../domain/index.ts";

export type Region = "seoul" | "metroOvercrowded" | "metroCityEtc" | "other";

export const SUPER_PRIORITY_TABLE_ID = "HL-DEC-SUPER-PRIORITY" as const;

export const SUPER_PRIORITY_BI_TEMPORAL_TABLE: BiTemporalTable = Object.freeze({
  tableId: SUPER_PRIORITY_TABLE_ID,
  title: "주택임대차보호법 시행령 제10조·제11조 지역별 소액임차인 보증금 및 최우선변제금 기준표",
  temporalAnchorKey: "earliestMortgageDate",
  rows: Object.freeze([
    // 2023-02-21 시행 (현행) — 4개 권역 완비
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2023",
      effectiveFrom: "2023-02-21",
      effectiveTo: null,
      matchKey: Object.freeze({ region: "seoul" }),
      values: Object.freeze({ maxDepositWon: 165_000_000, maxProtectedWon: 55_000_000 }),
    }),
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2023",
      effectiveFrom: "2023-02-21",
      effectiveTo: null,
      matchKey: Object.freeze({ region: "metroOvercrowded" }),
      values: Object.freeze({ maxDepositWon: 145_000_000, maxProtectedWon: 48_000_000 }),
    }),
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2023",
      effectiveFrom: "2023-02-21",
      effectiveTo: null,
      matchKey: Object.freeze({ region: "metroCityEtc" }),
      values: Object.freeze({ maxDepositWon: 85_000_000, maxProtectedWon: 28_000_000 }),
    }),
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2023",
      effectiveFrom: "2023-02-21",
      effectiveTo: null,
      matchKey: Object.freeze({ region: "other" }),
      values: Object.freeze({ maxDepositWon: 75_000_000, maxProtectedWon: 25_000_000 }),
    }),
    // 2021-05-11 ~ 2023-02-20 시행 (선순위 담보물권 설정일 기준 적용) — 4개 권역 완비
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2021",
      effectiveFrom: "2021-05-11",
      effectiveTo: "2023-02-21",
      matchKey: Object.freeze({ region: "seoul" }),
      values: Object.freeze({ maxDepositWon: 150_000_000, maxProtectedWon: 50_000_000 }),
    }),
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2021",
      effectiveFrom: "2021-05-11",
      effectiveTo: "2023-02-21",
      matchKey: Object.freeze({ region: "metroOvercrowded" }),
      values: Object.freeze({ maxDepositWon: 130_000_000, maxProtectedWon: 43_000_000 }),
    }),
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2021",
      effectiveFrom: "2021-05-11",
      effectiveTo: "2023-02-21",
      matchKey: Object.freeze({ region: "metroCityEtc" }),
      values: Object.freeze({ maxDepositWon: 70_000_000, maxProtectedWon: 23_000_000 }),
    }),
    Object.freeze({
      sourceRecordId: "HL-DEC-10-11-2021",
      effectiveFrom: "2021-05-11",
      effectiveTo: "2023-02-21",
      matchKey: Object.freeze({ region: "other" }),
      values: Object.freeze({ maxDepositWon: 60_000_000, maxProtectedWon: 20_000_000 }),
    }),
  ]),
});
