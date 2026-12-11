/**
 * Domain Temporal Calculator — Korean Civil Code Articles 157–161 Period Computation
 * & 1st-Class Statutory `TemporalEffect` IR.
 *
 * Pure module: ZERO I/O, ZERO local timezone dependency (strict UTC calendar math).
 *
 * Statutory foundations:
 *  - 민법 제157조 (기간의 기산점): 초일 불산입 원칙, 오전 0시 시작 단서(초일 산입)
 *  - 민법 제159조 (기간의 만료점): 기간 말일의 종료(24:00)로 만료
 *  - 민법 제160조 (역에 의한 계산): 제1항 역법 계산, 제2항 해당일 전일 만료, 제3항 최종월 해당일 부재 시 말일 만료
 *  - 민법 제161조 (공휴일 등과 기간의 만료점): 말일이 토요일·공휴일이면 익영업일 만료 (명시적 적용 시에만)
 */

import type { EventTimeline, IsoDate } from "./value_objects.ts";

export interface CalendarDateParts {
  readonly year: number;
  readonly month: number; // 1..12
  readonly day: number;   // 1..31
}

export type HolidayPredicate = (date: IsoDate) => boolean;

export type PeriodUnit = "days" | "months" | "years";

export interface CivilCodePeriodParams {
  readonly startDate: IsoDate;
  readonly amount: number;
  readonly unit: PeriodUnit;
  /** 민법 제157조: true(기본값)=초일 불산입, false=오전 0시 시작 단서(초일 산입) */
  readonly excludeStartDay?: boolean;
  /** 민법 제161조: true일 때만 말일이 토·일·공휴일이면 익영업일로 연장 (기본값 false) */
  readonly adjustHoliday?: boolean;
  /** 순수 공휴일 판별 함수 (기본값: 토요일·일요일 판별) */
  readonly isHoliday?: HolidayPredicate;
}

export interface CivilCodePeriodResult {
  readonly startDate: IsoDate;
  readonly countingStartDate: IsoDate;
  readonly rawExpiryDate: IsoDate;
  readonly expiryDate: IsoDate;
  readonly holidayAdjusted: boolean;
  /** 기간 만료(expiryDate 24:00) 직후 '경과 완료'가 성립하는 최초 일자 (expiryDate + 1일 00:00) */
  readonly elapsedFromDate: IsoDate;
}

export interface BackwardMonthWindow {
  readonly referenceExpiryDate: IsoDate;
  readonly startMonthsBefore: number;
  readonly endMonthsBefore: number;
  readonly windowStart: IsoDate;
  readonly windowEnd: IsoDate;
}

/** 1st-Class Statutory TemporalEffect IR attached to a StatutoryRule */
export type TemporalEffect =
  | {
      readonly kind: "immediate";
      readonly anchorEventKey: string;
      readonly label?: string;
    }
  | {
      /** 예: 주택임대차보호법 제3조 제1항 — max(인도일, 전입신고일) 익일 0시 (제161조 미적용) */
      readonly kind: "nextDayZeroHour";
      readonly anchorEventKeys: ReadonlyArray<string>;
      readonly label?: string;
    }
  | {
      /** 예: 제6조의2 제2항(3개월 경과), 제7조 제2항(1년 경과) */
      readonly kind: "afterPeriod";
      readonly anchorEventKey: string;
      readonly amount: number;
      readonly unit: PeriodUnit;
      readonly excludeStartDay: boolean;
      readonly adjustHoliday?: boolean;
      readonly label?: string;
    }
  | {
      /** 예: 제6조 제1항 / 제6조의3 제1항 — 만료 6개월 전 ~ 2개월 전 역산 윈도우 */
      readonly kind: "withinBackwardWindow";
      readonly referenceEventKey: string;
      readonly startMonthsBefore: number;
      readonly endMonthsBefore: number;
      readonly label?: string;
    }
  | {
      /** 예: 제4조 제1항 / 제6조 제2항 / 제6조의3 제3항 — 2년 존속기간 간주·연장 */
      readonly kind: "durationExtension";
      readonly amount: number;
      readonly unit: "months" | "years";
      readonly label?: string;
    };

export interface TemporalEffectOutcome {
  readonly kind: TemporalEffect["kind"];
  readonly effectiveDate?: IsoDate;
  readonly periodResult?: CivilCodePeriodResult;
  readonly window?: BackwardMonthWindow;
  readonly label?: string;
}

export function isLeapYear(year: number): boolean {
  return (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0;
}

export function daysInMonth(year: number, month: number): number {
  switch (month) {
    case 1:
    case 3:
    case 5:
    case 7:
    case 8:
    case 10:
    case 12:
      return 31;
    case 4:
    case 6:
    case 9:
    case 11:
      return 30;
    case 2:
      return isLeapYear(year) ? 29 : 28;
    default:
      throw new RangeError(`Invalid calendar month: ${month}`);
  }
}

export function parseIsoDate(date: IsoDate): CalendarDateParts {
  const parts = date.split("-");
  if (parts.length !== 3) {
    throw new RangeError(`Invalid IsoDate format: ${date}`);
  }
  const year = Number(parts[0]);
  const month = Number(parts[1]);
  const day = Number(parts[2]);
  if (
    !Number.isInteger(year) ||
    !Number.isInteger(month) ||
    !Number.isInteger(day) ||
    month < 1 ||
    month > 12 ||
    day < 1 ||
    day > daysInMonth(year, month)
  ) {
    throw new RangeError(`Invalid calendar date: ${date}`);
  }
  return { year, month, day };
}

export function formatIsoDate(parts: CalendarDateParts): IsoDate {
  const y = String(parts.year).padStart(4, "0");
  const m = String(parts.month).padStart(2, "0");
  const d = String(parts.day).padStart(2, "0");
  return `${y}-${m}-${d}` as IsoDate;
}

export function addCalendarDays(date: IsoDate, days: number): IsoDate {
  const { year, month, day } = parseIsoDate(date);
  const dt = new Date(Date.UTC(year, month - 1, day + days));
  return formatIsoDate({
    year: dt.getUTCFullYear(),
    month: dt.getUTCMonth() + 1,
    day: dt.getUTCDate(),
  });
}

/** Shifts (year, month) by deltaMonths (positive or negative) */
function shiftYearMonth(year: number, month: number, deltaMonths: number): { year: number; month: number } {
  const total = (year * 12 + (month - 1)) + deltaMonths;
  const newYear = Math.floor(total / 12);
  const newMonth = ((total % 12) + 12) % 12 + 1;
  return { year: newYear, month: newMonth };
}

/** 0 = Sunday, 1 = Monday, ..., 6 = Saturday (UTC calendar) */
export function dayOfWeekUtc(date: IsoDate): number {
  const { year, month, day } = parseIsoDate(date);
  return new Date(Date.UTC(year, month - 1, day)).getUTCDay();
}

export function isWeekend(date: IsoDate): boolean {
  const dow = dayOfWeekUtc(date);
  return dow === 0 || dow === 6;
}

export function createHolidayPredicate(
  holidays?: ReadonlySet<IsoDate> | ReadonlyArray<IsoDate>,
): HolidayPredicate {
  if (!holidays) return isWeekend;
  const set = holidays instanceof Set ? holidays : new Set(holidays);
  return (date: IsoDate) => isWeekend(date) || set.has(date);
}

/**
 * 민법 제157조, 제159조, 제160조 제1~3항, 제161조에 따른 정확한 기간 만료일 계산.
 */
export function calculateCivilCodePeriodEnd(params: CivilCodePeriodParams): CivilCodePeriodResult {
  const excludeStartDay = params.excludeStartDay ?? true;
  const adjustHoliday = params.adjustHoliday ?? false;
  const holidayCheck = params.isHoliday ?? isWeekend;

  if (!Number.isInteger(params.amount) || params.amount <= 0) {
    throw new RangeError(`Period amount must be a positive integer, got: ${params.amount}`);
  }

  // 민법 제157조: 초일 불산입 원칙 (단, 오전 0시 시작 단서 시 초일 산입)
  const countingStartDate = excludeStartDay
    ? addCalendarDays(params.startDate, 1)
    : params.startDate;

  let rawExpiryDate: IsoDate;

  if (params.unit === "days") {
    rawExpiryDate = addCalendarDays(countingStartDate, params.amount - 1);
  } else {
    const startParts = parseIsoDate(countingStartDate);
    const totalMonths = params.unit === "years" ? params.amount * 12 : params.amount;

    if (startParts.day === 1) {
      // 민법 제160조 제1항: 월의 처음(1일)부터 기산하는 경우 최종월 말일로 만료
      const target = shiftYearMonth(startParts.year, startParts.month, totalMonths - 1);
      rawExpiryDate = formatIsoDate({
        year: target.year,
        month: target.month,
        day: daysInMonth(target.year, target.month),
      });
    } else {
      // 민법 제160조 제2항 & 제3항
      const target = shiftYearMonth(startParts.year, startParts.month, totalMonths);
      const targetDim = daysInMonth(target.year, target.month);
      if (startParts.day <= targetDim) {
        // 제160조 제2항: 최후의 월에서 기산일에 해당한 날의 전일로 만료
        const corresponding = formatIsoDate({
          year: target.year,
          month: target.month,
          day: startParts.day,
        });
        rawExpiryDate = addCalendarDays(corresponding, -1);
      } else {
        // 제160조 제3항: 최종의 월에 해당일이 없는 때에는 그 월의 말일로 만료
        rawExpiryDate = formatIsoDate({
          year: target.year,
          month: target.month,
          day: targetDim,
        });
      }
    }
  }

  let expiryDate = rawExpiryDate;
  let holidayAdjusted = false;

  // 민법 제161조: 기간의 말일이 토요일 또는 공휴일에 해당한 때에는 그 익일로 만료
  if (adjustHoliday) {
    while (holidayCheck(expiryDate)) {
      expiryDate = addCalendarDays(expiryDate, 1);
      holidayAdjusted = true;
    }
  }

  const elapsedFromDate = addCalendarDays(expiryDate, 1);

  return Object.freeze({
    startDate: params.startDate,
    countingStartDate,
    rawExpiryDate,
    expiryDate,
    holidayAdjusted,
    elapsedFromDate,
  });
}

/**
 * 민법 제157~161조 기준 `asOf` 시점에 기간이 만료(경과 완료)되었는지 판정.
 * 기간은 `expiryDate`의 24:00에 만료하므로, 일 단위 ISO 날짜 기준 `asOf >= elapsedFromDate` (즉 `asOf > expiryDate`)일 때 경과 완료.
 * `inclusiveOfExpiryDay`가 true이면 만료일 당일(`asOf >= expiryDate`)부터 true를 반환합니다.
 */
export function isPeriodElapsedCivilCode(
  params: CivilCodePeriodParams & {
    readonly asOf: IsoDate;
    readonly inclusiveOfExpiryDay?: boolean;
  },
): boolean {
  const res = calculateCivilCodePeriodEnd(params);
  return params.inclusiveOfExpiryDay
    ? params.asOf >= res.expiryDate
    : params.asOf >= res.elapsedFromDate;
}

/**
 * 주택임대차보호법 제3조 제1항: 인도일과 전입신고일 중 늦은 날의 '그 다음 날 0시' 계산.
 * 민법 제161조(공휴일 연장)는 절대 적용하지 않는다.
 */
export function computeNextDayZeroHour(prerequisiteDates: ReadonlyArray<IsoDate>): IsoDate {
  if (prerequisiteDates.length === 0) {
    throw new RangeError("computeNextDayZeroHour requires at least one prerequisite date.");
  }
  let latest = prerequisiteDates[0]!;
  for (let i = 1; i < prerequisiteDates.length; i++) {
    if (prerequisiteDates[i]! > latest) {
      latest = prerequisiteDates[i]!;
    }
  }
  return addCalendarDays(latest, 1);
}

export function isNextDayZeroHourReached(
  prerequisiteDates: ReadonlyArray<IsoDate>,
  asOf: IsoDate,
): boolean {
  if (prerequisiteDates.length === 0) return false;
  return asOf >= computeNextDayZeroHour(prerequisiteDates);
}

/**
 * 역법 월 역산 (민법 제160조 역산 원리):
 * 기준일에서 `months`개월 이전 날짜를 계산하며, 목표 월에 해당 일이 없으면 그 월의 말일로 절사(예: 8월 31일 - 6개월 = 2월 28일/29일).
 */
export function subtractCalendarMonths(date: IsoDate, months: number): IsoDate {
  if (!Number.isInteger(months) || months < 0) {
    throw new RangeError(`months must be a non-negative integer, got: ${months}`);
  }
  const { year, month, day } = parseIsoDate(date);
  const target = shiftYearMonth(year, month, -months);
  const clampedDay = Math.min(day, daysInMonth(target.year, target.month));
  return formatIsoDate({ year: target.year, month: target.month, day: clampedDay });
}

/**
 * 주택임대차보호법 제6조 제1항 / 제6조의3 제1항:
 * 임대차기간 만료일(24:00 종료) 기준 `startMonthsBefore`개월 전부터 `endMonthsBefore`개월 전까지 역산 윈도우 계산.
 *  - windowStart = addCalendarDays(subtractCalendarMonths(E, startMonthsBefore), 1) (정확히 startMonthsBefore개월 전 00:00)
 *  - windowEnd   = subtractCalendarMonths(E, endMonthsBefore) (정확히 endMonthsBefore개월 전 24:00 마감일)
 * 민법 제161조(공휴일 연장)는 역산 기한에 적용하지 않는다.
 */
export function computeBackwardMonthWindow(
  referenceExpiryDate: IsoDate,
  startMonthsBefore: number,
  endMonthsBefore: number,
): BackwardMonthWindow {
  if (startMonthsBefore < endMonthsBefore) {
    throw new RangeError(
      `startMonthsBefore (${startMonthsBefore}) must be >= endMonthsBefore (${endMonthsBefore})`,
    );
  }
  return Object.freeze({
    referenceExpiryDate,
    startMonthsBefore,
    endMonthsBefore,
    windowStart: addCalendarDays(subtractCalendarMonths(referenceExpiryDate, startMonthsBefore), 1),
    windowEnd: subtractCalendarMonths(referenceExpiryDate, endMonthsBefore),
  });
}

export function isWithinBackwardMonthWindow(
  eventDate: IsoDate,
  referenceExpiryDate: IsoDate,
  startMonthsBefore: number,
  endMonthsBefore: number,
): boolean {
  const win = computeBackwardMonthWindow(referenceExpiryDate, startMonthsBefore, endMonthsBefore);
  return eventDate >= win.windowStart && eventDate <= win.windowEnd;
}

/** Evaluates a rule's `TemporalEffect` IR against an `EventTimeline` */
export function evaluateTemporalEffect(
  effect: TemporalEffect,
  timeline: EventTimeline,
  isHoliday?: HolidayPredicate,
): TemporalEffectOutcome | null {
  switch (effect.kind) {
    case "immediate": {
      const dt = timeline.events[effect.anchorEventKey];
      if (!dt) return null;
      return { kind: "immediate", effectiveDate: dt, label: effect.label };
    }
    case "nextDayZeroHour": {
      const dates: IsoDate[] = [];
      for (const k of effect.anchorEventKeys) {
        const dt = timeline.events[k];
        if (!dt) return null;
        dates.push(dt);
      }
      if (dates.length === 0) return null;
      return {
        kind: "nextDayZeroHour",
        effectiveDate: computeNextDayZeroHour(dates),
        label: effect.label,
      };
    }
    case "afterPeriod": {
      const start = timeline.events[effect.anchorEventKey];
      if (!start) return null;
      const periodResult = calculateCivilCodePeriodEnd({
        startDate: start,
        amount: effect.amount,
        unit: effect.unit,
        excludeStartDay: effect.excludeStartDay,
        adjustHoliday: effect.adjustHoliday ?? false,
        isHoliday,
      });
      return {
        kind: "afterPeriod",
        effectiveDate: periodResult.elapsedFromDate,
        periodResult,
        label: effect.label,
      };
    }
    case "withinBackwardWindow": {
      const ref = timeline.events[effect.referenceEventKey];
      if (!ref) return null;
      const window = computeBackwardMonthWindow(
        ref,
        effect.startMonthsBefore,
        effect.endMonthsBefore,
      );
      return {
        kind: "withinBackwardWindow",
        window,
        label: effect.label,
      };
    }
    case "durationExtension":
      return { kind: "durationExtension", label: effect.label };
  }
}
