/**
 * Domain Common AFT Partial-Information Semantics (`src/domain/approx.ts`, v0.7 Stage 1 / S1)
 *
 * Pure TypeScript `BigInt` isomorphic mirror of `lean/LexKernel/Semantics/Approx.lean`.
 * Implements the single orthogonal product wrapper `ApproxResult<A>` over `D ⊎ {⊥_err}`
 * across `ApproxBool`, `ApproxInt`, `ApproxDate`, `ApproxSet<T>`, and exact interval
 * pro-rata allocation (`evalProRataInterval`).
 *
 * Pure Domain Layer: ZERO I/O, ZERO outer-layer imports (ArchRule 1).
 */

import type { Truth3 } from "./non_boolean.ts";
import type { IsoDate } from "./value_objects.ts";

/* ============================================================================
 * 1. Unified Orthogonal Product Wrapper `ApproxResult<A>` (`P(D ⊎ {⊥_err})`)
 * ============================================================================ */

export interface ApproxResult<A> {
  /** `null` = empty set of non-error realizations (`∅`), i.e., `definitelyErr` */
  readonly val: A | null;
  /** `true` iff `⊥_err ∈ γ(result)` (`mayErr` or `definitelyErr`) */
  readonly canErr: boolean;
  /** Non-semantic audit trail for error diagnostics (ignored by precision order `⊑_p`) */
  readonly errReasons?: ReadonlyArray<string>;
}

export type ApproxErrorState = "ok" | "mayErr" | "definitelyErr" | "empty";

export function approxStatus<A>(r: ApproxResult<A>): ApproxErrorState {
  if (r.val === null) return r.canErr ? "definitelyErr" : "empty";
  return r.canErr ? "mayErr" : "ok";
}

function mergeReasons(
  a?: ReadonlyArray<string>,
  b?: ReadonlyArray<string>,
  c?: ReadonlyArray<string>,
): ReadonlyArray<string> | undefined {
  const out: string[] = [];
  if (a) out.push(...a);
  if (b) out.push(...b);
  if (c) out.push(...c);
  if (out.length === 0) return undefined;
  return Object.freeze([...new Set(out)].sort());
}

export function approxOk<A>(val: A): ApproxResult<A> {
  return Object.freeze({ val, canErr: false });
}

export function approxMayErr<A>(val: A, reasons?: ReadonlyArray<string>): ApproxResult<A> {
  const merged = mergeReasons(reasons);
  return Object.freeze(merged ? { val, canErr: true, errReasons: merged } : { val, canErr: true });
}

export function approxDefinitelyErr<A = never>(reasons?: ReadonlyArray<string>): ApproxResult<A> {
  const merged = mergeReasons(reasons);
  return Object.freeze(
    merged ? { val: null, canErr: true, errReasons: merged } : { val: null, canErr: true },
  );
}

/** Generic precision order `a ⊑_p b` (`γ(b) ⊆ γ(a)`). */
export function approxResultInfoLe<A>(
  le: (va: A, vb: A) => boolean,
  a: ApproxResult<A>,
  b: ApproxResult<A>,
): boolean {
  if (b.canErr && !a.canErr) return false;
  if (b.val !== null) {
    if (a.val === null) return false;
    return le(a.val, b.val);
  }
  return true;
}

/* ============================================================================
 * 2. Domain 1: `ApproxBool` (Exact `P(Bool ⊎ {⊥_err})` — Subsumes `Truth3` & `CondEval`)
 * ============================================================================ */

export type ApproxBool = Truth3;

export function approxBoolLe(a: ApproxBool, b: ApproxBool): boolean {
  if (a === "unknown") return true;
  return a === b;
}

function hasFalse(v: ApproxBool | null): boolean {
  return v === "false" || v === "unknown";
}

function hasTrue(v: ApproxBool | null): boolean {
  return v === "true" || v === "unknown";
}

export function approxBoolNot(a: ApproxResult<ApproxBool>): ApproxResult<ApproxBool> {
  const val: ApproxBool | null =
    a.val === null ? null : a.val === "true" ? "false" : a.val === "false" ? "true" : "unknown";
  return Object.freeze(
    a.errReasons ? { val, canErr: a.canErr, errReasons: a.errReasons } : { val, canErr: a.canErr },
  );
}

/** Exact AFT Kleene strict-false conjunction (`false && ⊥_err = false`, `true && ⊥_err = ⊥_err`). */
export function approxBoolAnd(
  a: ApproxResult<ApproxBool>,
  b: ApproxResult<ApproxBool>,
): ApproxResult<ApproxBool> {
  const fA = hasFalse(a.val);
  const fB = hasFalse(b.val);
  const tA = hasTrue(a.val);
  const tB = hasTrue(b.val);
  const canBeTrue = tA && tB;
  const canBeFalse = fA || fB;
  const val: ApproxBool | null =
    canBeTrue && canBeFalse ? "unknown" : canBeTrue ? "true" : canBeFalse ? "false" : null;
  const errFromA = a.canErr && (tB || b.canErr);
  const errFromB = b.canErr && (tA || a.canErr);
  const canErr = errFromA || errFromB;
  const errReasons = canErr
    ? mergeReasons(errFromA ? a.errReasons : undefined, errFromB ? b.errReasons : undefined)
    : undefined;
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

/** Exact AFT Kleene strict-true disjunction (`true || ⊥_err = true`, `false || ⊥_err = ⊥_err`). */
export function approxBoolOr(
  a: ApproxResult<ApproxBool>,
  b: ApproxResult<ApproxBool>,
): ApproxResult<ApproxBool> {
  const fA = hasFalse(a.val);
  const fB = hasFalse(b.val);
  const tA = hasTrue(a.val);
  const tB = hasTrue(b.val);
  const canBeTrue = tA || tB;
  const canBeFalse = fA && fB;
  const val: ApproxBool | null =
    canBeTrue && canBeFalse ? "unknown" : canBeTrue ? "true" : canBeFalse ? "false" : null;
  const errFromA = a.canErr && (fB || b.canErr);
  const errFromB = b.canErr && (fA || a.canErr);
  const canErr = errFromA || errFromB;
  const errReasons = canErr
    ? mergeReasons(errFromA ? a.errReasons : undefined, errFromB ? b.errReasons : undefined)
    : undefined;
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

export function approxBoolIsDefTrue(a: ApproxResult<ApproxBool>): boolean {
  return a.val === "true" && !a.canErr;
}

export function approxBoolCanBeTrue(a: ApproxResult<ApproxBool>): boolean {
  return a.val === "true" || a.val === "unknown";
}

export function approxBoolIsDefFalse(a: ApproxResult<ApproxBool>): boolean {
  return a.val === "false" && !a.canErr;
}

export function approxBoolCanBeFalse(a: ApproxResult<ApproxBool>): boolean {
  return a.val === "false" || a.val === "unknown";
}

/* ============================================================================
 * 3. Domain 2: `ApproxInt` (`BigInt` Extended Integer Interval `[lo, hi]`)
 * ============================================================================ */

export interface ApproxInt {
  /** `null` represents `-∞` */
  readonly lo: bigint | null;
  /** `null` represents `+∞` */
  readonly hi: bigint | null;
}

export const APPROX_INT_TOP: ApproxInt = Object.freeze({ lo: null, hi: null });

export function approxIntExact(v: bigint | number): ApproxInt {
  const bi = typeof v === "bigint" ? v : BigInt(assertSafeInt(v, "approxIntExact"));
  return Object.freeze({ lo: bi, hi: bi });
}

export function approxIntInterval(lo: bigint | null, hi: bigint | null): ApproxInt {
  if (lo !== null && hi !== null && lo > hi) {
    throw new Error(`Invalid ApproxInt interval: lo (${lo}) > hi (${hi})`);
  }
  return Object.freeze({ lo, hi });
}

function assertSafeInt(v: number, ctx: string): number {
  if (!Number.isSafeInteger(v)) {
    throw new Error(`ApproxInt requires exact safe integer (${ctx} received ${String(v)})`);
  }
  return v;
}

export function approxIntIsExact(i: ApproxInt): boolean {
  return i.lo !== null && i.hi !== null && i.lo === i.hi;
}

export function approxIntLeBound(a: ApproxInt, b: ApproxInt): boolean {
  const loOk = a.lo === null || (b.lo !== null && a.lo <= b.lo);
  const hiOk = a.hi === null || (b.hi !== null && b.hi <= a.hi);
  return loOk && hiOk;
}

function bigMin(a: bigint, b: bigint): bigint {
  return a <= b ? a : b;
}

function bigMax(a: bigint, b: bigint): bigint {
  return a >= b ? a : b;
}

function bigMin4(a: bigint, b: bigint, c: bigint, d: bigint): bigint {
  return bigMin(bigMin(a, b), bigMin(c, d));
}

function bigMax4(a: bigint, b: bigint, c: bigint, d: bigint): bigint {
  return bigMax(bigMax(a, b), bigMax(c, d));
}

/** Exact mathematical floor division toward `-∞`, mirroring Lean 4 `Int.fdiv` bit-for-bit. */
export function fdivBigInt(a: bigint, b: bigint): bigint {
  if (b === 0n) {
    throw new Error("fdivBigInt: division by zero");
  }
  const q = a / b;
  const r = a % b;
  // JS `/` truncates toward 0; adjust by -1 when remainder is non-zero and signs differ
  if (r !== 0n && (r < 0n) !== (b < 0n)) {
    return q - 1n;
  }
  return q;
}

export function joinApproxInt(a: ApproxInt | null, b: ApproxInt | null): ApproxInt | null {
  if (a === null) return b;
  if (b === null) return a;
  const lo = a.lo !== null && b.lo !== null ? bigMin(a.lo, b.lo) : null;
  const hi = a.hi !== null && b.hi !== null ? bigMax(a.hi, b.hi) : null;
  return Object.freeze({ lo, hi });
}

export function intersectApproxInt(a: ApproxInt, b: ApproxInt): ApproxInt | null {
  const lo = a.lo === null ? b.lo : b.lo === null ? a.lo : bigMax(a.lo, b.lo);
  const hi = a.hi === null ? b.hi : b.hi === null ? a.hi : bigMin(a.hi, b.hi);
  if (lo !== null && hi !== null && lo > hi) return null;
  return Object.freeze({ lo, hi });
}

export function approxIntNegInterval(a: ApproxInt): ApproxInt {
  return Object.freeze({
    lo: a.hi === null ? null : -a.hi,
    hi: a.lo === null ? null : -a.lo,
  });
}

export function approxIntAdd(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  const canErr = a.canErr || b.canErr;
  const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
  if (a.val === null || b.val === null) {
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  const lo = a.val.lo !== null && b.val.lo !== null ? a.val.lo + b.val.lo : null;
  const hi = a.val.hi !== null && b.val.hi !== null ? a.val.hi + b.val.hi : null;
  const val = Object.freeze({ lo, hi });
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

export function approxIntSub(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  const negB: ApproxResult<ApproxInt> = Object.freeze({
    val: b.val === null ? null : approxIntNegInterval(b.val),
    canErr: b.canErr,
    ...(b.errReasons ? { errReasons: b.errReasons } : {}),
  });
  return approxIntAdd(a, negB);
}

export function approxIntMin(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  const canErr = a.canErr || b.canErr;
  const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
  if (a.val === null || b.val === null) {
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  const lo = a.val.lo !== null && b.val.lo !== null ? bigMin(a.val.lo, b.val.lo) : null;
  const hi =
    a.val.hi !== null && b.val.hi !== null
      ? bigMin(a.val.hi, b.val.hi)
      : a.val.hi !== null
        ? a.val.hi
        : b.val.hi;
  const val = Object.freeze({ lo, hi });
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

export function approxIntMax(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  const canErr = a.canErr || b.canErr;
  const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
  if (a.val === null || b.val === null) {
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  const lo =
    a.val.lo !== null && b.val.lo !== null
      ? bigMax(a.val.lo, b.val.lo)
      : a.val.lo !== null
        ? a.val.lo
        : b.val.lo;
  const hi = a.val.hi !== null && b.val.hi !== null ? bigMax(a.val.hi, b.val.hi) : null;
  const val = Object.freeze({ lo, hi });
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

function isExactZero(i: ApproxInt): boolean {
  return i.lo === 0n && i.hi === 0n;
}

export function approxIntMul(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  const canErr = a.canErr || b.canErr;
  const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
  if (a.val === null || b.val === null) {
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  let val: ApproxInt;
  if (isExactZero(a.val) || isExactZero(b.val)) {
    val = approxIntExact(0n);
  } else if (a.val.lo !== null && a.val.hi !== null && b.val.lo !== null && b.val.hi !== null) {
    const p1 = a.val.lo * b.val.lo;
    const p2 = a.val.lo * b.val.hi;
    const p3 = a.val.hi * b.val.lo;
    const p4 = a.val.hi * b.val.hi;
    val = Object.freeze({ lo: bigMin4(p1, p2, p3, p4), hi: bigMax4(p1, p2, p3, p4) });
  } else {
    val = APPROX_INT_TOP;
  }
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

function fdivRangeNoZero(al: bigint, ah: bigint, bl: bigint, bh: bigint): ApproxInt {
  const q1 = fdivBigInt(al, bl);
  const q2 = fdivBigInt(al, bh);
  const q3 = fdivBigInt(ah, bl);
  const q4 = fdivBigInt(ah, bh);
  return Object.freeze({ lo: bigMin4(q1, q2, q3, q4), hi: bigMax4(q1, q2, q3, q4) });
}

/**
 * Exact γ-sound & precision-monotone floor division (`Int.fdiv`) mirroring `Approx.lean` `aiFdiv`:
 * - `[0, 0]` denominator → `definitelyErr`
 * - `0`-straddling denominator (e.g., `[-1, 1]`) → splits around `0` and yields `mayErr`!
 */
export function approxIntFdiv(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  if (a.val === null || b.val === null) {
    const canErr = a.canErr || b.canErr;
    const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  const x = a.val;
  const y = b.val;
  if (isExactZero(y)) {
    return approxDefinitelyErr(mergeReasons(a.errReasons, b.errReasons, ["DIVISION_BY_ZERO"]));
  }
  if (y.lo !== null && y.hi !== null) {
    if (y.hi < 0n || y.lo > 0n) {
      const canErr = a.canErr || b.canErr;
      const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
      const val =
        x.lo !== null && x.hi !== null ? fdivRangeNoZero(x.lo, x.hi, y.lo, y.hi) : APPROX_INT_TOP;
      return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
    }
    // `y.lo <= 0n <= y.hi` and not `[0, 0]`: split around 0 and mark `canErr = true`
    const errReasons = mergeReasons(a.errReasons, b.errReasons, ["POSSIBLE_DIVISION_BY_ZERO"]);
    if (x.lo !== null && x.hi !== null) {
      const negPart = y.lo < 0n ? fdivRangeNoZero(x.lo, x.hi, y.lo, -1n) : null;
      const posPart = y.hi > 0n ? fdivRangeNoZero(x.lo, x.hi, 1n, y.hi) : null;
      return Object.freeze({ val: joinApproxInt(negPart, posPart), canErr: true, errReasons });
    }
    return Object.freeze({ val: APPROX_INT_TOP, canErr: true, errReasons });
  }
  if (y.lo !== null && y.hi === null) {
    if (y.lo > 0n) {
      const canErr = a.canErr || b.canErr;
      const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
      return Object.freeze(errReasons ? { val: APPROX_INT_TOP, canErr, errReasons } : { val: APPROX_INT_TOP, canErr });
    }
    return approxMayErr(APPROX_INT_TOP, mergeReasons(a.errReasons, b.errReasons, ["POSSIBLE_DIVISION_BY_ZERO"]));
  }
  if (y.lo === null && y.hi !== null) {
    if (y.hi < 0n) {
      const canErr = a.canErr || b.canErr;
      const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
      return Object.freeze(errReasons ? { val: APPROX_INT_TOP, canErr, errReasons } : { val: APPROX_INT_TOP, canErr });
    }
    return approxMayErr(APPROX_INT_TOP, mergeReasons(a.errReasons, b.errReasons, ["POSSIBLE_DIVISION_BY_ZERO"]));
  }
  return approxMayErr(APPROX_INT_TOP, mergeReasons(a.errReasons, b.errReasons, ["POSSIBLE_DIVISION_BY_ZERO"]));
}

export function approxIntLe(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxBool> {
  const canErr = a.canErr || b.canErr;
  const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
  if (a.val === null || b.val === null) {
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  const defTrue = a.val.hi !== null && b.val.lo !== null && a.val.hi <= b.val.lo;
  const defFalse = a.val.lo !== null && b.val.hi !== null && b.val.hi < a.val.lo;
  const val: ApproxBool = defTrue ? "true" : defFalse ? "false" : "unknown";
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

export function approxIntLt(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxBool> {
  return approxBoolNot(approxIntLe(b, a));
}

export function approxIntGe(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxBool> {
  return approxIntLe(b, a);
}

export function approxIntGt(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxBool> {
  return approxBoolNot(approxIntLe(a, b));
}

export function approxIntEq(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxBool> {
  const canErr = a.canErr || b.canErr;
  const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
  if (a.val === null || b.val === null) {
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  const defTrue =
    approxIntIsExact(a.val) && approxIntIsExact(b.val) && a.val.lo === b.val.lo;
  const defFalse = intersectApproxInt(a.val, b.val) === null;
  const val: ApproxBool = defTrue ? "true" : defFalse ? "false" : "unknown";
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

export function approxIntNe(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxBool> {
  return approxBoolNot(approxIntEq(a, b));
}

/** Exact AFT conditional `if(cond, t, e)` mirroring `Approx.lean` `aiIf`. */
export function approxIntIf(
  cond: ApproxResult<ApproxBool>,
  t: ApproxResult<ApproxInt>,
  e: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  if (cond.val === null) {
    return Object.freeze(
      cond.errReasons
        ? { val: null, canErr: cond.canErr, errReasons: cond.errReasons }
        : { val: null, canErr: cond.canErr },
    );
  }
  if (cond.val === "true") {
    const canErr = cond.canErr || t.canErr;
    const errReasons = canErr ? mergeReasons(cond.errReasons, t.errReasons) : undefined;
    return Object.freeze(errReasons ? { val: t.val, canErr, errReasons } : { val: t.val, canErr });
  }
  if (cond.val === "false") {
    const canErr = cond.canErr || e.canErr;
    const errReasons = canErr ? mergeReasons(cond.errReasons, e.errReasons) : undefined;
    return Object.freeze(errReasons ? { val: e.val, canErr, errReasons } : { val: e.val, canErr });
  }
  const canErr = cond.canErr || t.canErr || e.canErr;
  const errReasons = canErr ? mergeReasons(cond.errReasons, t.errReasons, e.errReasons) : undefined;
  const val = joinApproxInt(t.val, e.val);
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

/* ============================================================================
 * 4. Domain 3 & 4: `ApproxDate` and `ApproxSet<T>` (Closed / Open World)
 * ============================================================================ */

export interface ApproxDate {
  readonly earliest: IsoDate | null;
  readonly latest: IsoDate | null;
}

export const APPROX_DATE_TOP: ApproxDate = Object.freeze({ earliest: null, latest: null });

export function approxDateExact(d: IsoDate): ApproxDate {
  return Object.freeze({ earliest: d, latest: d });
}

export function approxDateInterval(earliest: IsoDate | null, latest: IsoDate | null): ApproxDate {
  if (earliest !== null && latest !== null && earliest > latest) {
    throw new Error(`Invalid ApproxDate interval: earliest (${earliest}) > latest (${latest})`);
  }
  return Object.freeze({ earliest, latest });
}

export function approxDateLeBound(a: ApproxDate, b: ApproxDate): boolean {
  const earlyOk = a.earliest === null || (b.earliest !== null && a.earliest <= b.earliest);
  const lateOk = a.latest === null || (b.latest !== null && b.latest <= a.latest);
  return earlyOk && lateOk;
}

export function approxDateLe(
  a: ApproxResult<ApproxDate>,
  b: ApproxResult<ApproxDate>,
): ApproxResult<ApproxBool> {
  const canErr = a.canErr || b.canErr;
  const errReasons = canErr ? mergeReasons(a.errReasons, b.errReasons) : undefined;
  if (a.val === null || b.val === null) {
    return Object.freeze(errReasons ? { val: null, canErr, errReasons } : { val: null, canErr });
  }
  const defTrue = a.val.latest !== null && b.val.earliest !== null && a.val.latest <= b.val.earliest;
  const defFalse = a.val.earliest !== null && b.val.latest !== null && b.val.latest < a.val.earliest;
  const val: ApproxBool = defTrue ? "true" : defFalse ? "false" : "unknown";
  return Object.freeze(errReasons ? { val, canErr, errReasons } : { val, canErr });
}

/** Finite set approximation: `must ⊆ may` when `may !== null`, or Open World when `may === null`. */
export interface ApproxSet<T> {
  readonly must: ReadonlySet<T>;
  /** `null` = Open World (unbounded unknown external members may exist) */
  readonly may: ReadonlySet<T> | null;
}

export function approxSetClosed<T>(must: Iterable<T>, may: Iterable<T>): ApproxSet<T> {
  const mustSet = new Set(must);
  const maySet = new Set(may);
  for (const x of mustSet) {
    if (!maySet.has(x)) {
      throw new Error(`Invalid ApproxSet: must element '${String(x)}' is not in may`);
    }
  }
  return Object.freeze({ must: mustSet, may: maySet });
}

export function approxSetOpen<T>(must: Iterable<T>): ApproxSet<T> {
  return Object.freeze({ must: new Set(must), may: null });
}

export function approxSetInfoLe<T>(a: ApproxSet<T>, b: ApproxSet<T>): boolean {
  // γ(b) ⊆ γ(a) iff a.must ⊆ b.must ∧ (a.may = null ∨ (b.may ≠ null ∧ b.may ⊆ a.may))
  for (const x of a.must) {
    if (!b.must.has(x)) return false;
  }
  if (a.may === null) return true;
  if (b.may === null) return false;
  for (const x of b.may) {
    if (!a.may.has(x)) return false;
  }
  return true;
}

/* ============================================================================
 * 5. Exact Sound & Tight Interval Pro-Rata Allocation (Mirrors `Approx.lean` §5)
 * ============================================================================ */

export function proRataBigInt(claim: bigint, sOther: bigint, cap: bigint): bigint {
  if (claim < 0n || sOther < 0n || cap < 0n) {
    throw new Error("proRataBigInt requires non-negative arguments");
  }
  if (claim === 0n || cap === 0n) return 0n;
  const denom = claim + sOther;
  const share = (claim * cap) / denom; // exact floor since claim * cap >= 0n and denom > 0n
  return share < claim ? share : claim;
}

export function proRataExtBigInt(
  claim: bigint | null,
  sOther: bigint | null,
  cap: bigint | null,
): bigint | null {
  if (claim === 0n || cap === 0n || sOther === null) return 0n;
  if (cap === null) return claim; // finite sOther, unbounded cap => uncapped claim (or null if claim unbounded)
  if (claim === null) return cap; // unbounded claim, finite sOther & cap => approaches cap
  return proRataBigInt(claim, sOther, cap);
}

export interface ProRataParticipantInput {
  readonly id: string;
  readonly membership: "must" | "may";
  readonly claim: ApproxResult<ApproxInt>;
}

export interface ProRataParticipantBound {
  readonly id: string;
  readonly membership: "must" | "may";
  readonly allocation: ApproxResult<ApproxInt>;
}

export interface ProRataIntervalResult {
  readonly cap: ApproxResult<ApproxInt>;
  readonly bounds: ReadonlyArray<ProRataParticipantBound>;
  readonly openWorld: boolean;
  /** Exact sum of `must` participant lower bounds (`≤ cap.lo` by `must_allocLo_sum_le_capLo`) */
  readonly mustAllocLoSum: bigint | null;
}

/**
 * Intersects participant-reported caps under `requireEqual` policy:
 * - Disjoint intervals → `definitelyErr("CAP_DISAGREEMENT")`
 * - Overlapping non-singleton intervals → `mayErr(intersection, "POSSIBLE_CAP_DISAGREEMENT")`
 * - Identical singleton intervals → `ok(exact)`
 */
export function intersectRequireEqualCaps(
  caps: ReadonlyArray<ApproxResult<ApproxInt>>,
): ApproxResult<ApproxInt> {
  if (caps.length === 0) return approxDefinitelyErr(["EMPTY_CAP_LIST"]);
  let acc: ApproxInt | null = caps[0]!.val;
  let canErr = caps[0]!.canErr;
  const reasons: string[] = [...(caps[0]!.errReasons ?? [])];

  for (let i = 1; i < caps.length; i++) {
    const cur = caps[i]!;
    if (cur.canErr) {
      canErr = true;
      if (cur.errReasons) reasons.push(...cur.errReasons);
    }
    if (acc === null || cur.val === null) {
      acc = null;
      continue;
    }
    const inter = intersectApproxInt(acc, cur.val);
    if (inter === null) {
      acc = null;
      canErr = true;
      reasons.push("CAP_DISAGREEMENT");
    } else {
      // Non-singleton or differing intervals admit realizations where reported caps differ
      if (!approxIntIsExact(acc) || !approxIntIsExact(cur.val)) {
        canErr = true;
        reasons.push("POSSIBLE_CAP_DISAGREEMENT");
      }
      acc = inter;
    }
  }

  const dedup = reasons.length > 0 ? Object.freeze([...new Set(reasons)].sort()) : undefined;
  return Object.freeze(dedup ? { val: acc, canErr, errReasons: dedup } : { val: acc, canErr });
}

/**
 * Exact AFT Interval Pro-Rata Allocation over `(must, may, openWorld)` participants,
 * interval claims `[lo_i, hi_i]`, and interval cap `[capLo, capHi]`.
 *
 * Mirrors `lean/LexKernel/Semantics/Approx.lean` §5 (`evalParticipantProRataBound_gamma_sound`,
 * `proRataNat_realized_sum_le_cap`, `must_allocLo_sum_le_capLo_with_may`).
 */
export function evalProRataInterval(
  participants: ReadonlyArray<ProRataParticipantInput>,
  cap: ApproxResult<ApproxInt>,
  openWorld: boolean = false,
  capRequiredWhenEmpty: boolean = true,
): ProRataIntervalResult {
  // Check cap validity & non-negativity
  const globalReasons: string[] = [...(cap.errReasons ?? [])];
  let globalMayErr = cap.canErr;
  let capDefinitelyBad = cap.val === null;

  if (cap.val !== null) {
    if (cap.val.hi !== null && cap.val.hi < 0n) {
      capDefinitelyBad = true;
      globalMayErr = true;
      globalReasons.push("NEGATIVE_CAP");
    } else if (cap.val.lo === null || cap.val.lo < 0n) {
      globalMayErr = true;
      globalReasons.push("POSSIBLE_NEGATIVE_CAP");
    }
  }

  // Clamp non-negative realization view for interval bounds while tracking any error possibility
  const capLoEff: bigint | null =
    cap.val === null ? null : cap.val.lo === null || cap.val.lo < 0n ? 0n : cap.val.lo;
  const capHiEff: bigint | null =
    cap.val === null ? null : cap.val.hi !== null && cap.val.hi < 0n ? null : cap.val.hi;

  let mustDefinitelyBad = capDefinitelyBad;
  const parsed = participants.map((p) => {
    let loEff: bigint | null = null;
    let hiEff: bigint | null = null;
    let pDefErr = p.claim.val === null;
    let pMayErr = p.claim.canErr;
    const pReasons: string[] = [...(p.claim.errReasons ?? [])];

    if (p.claim.val !== null) {
      if (p.claim.val.hi !== null && p.claim.val.hi < 0n) {
        pDefErr = true;
        pMayErr = true;
        pReasons.push(`NEGATIVE_CLAIM:${p.id}`);
      } else {
        if (p.claim.val.lo === null || p.claim.val.lo < 0n) {
          pMayErr = true;
          pReasons.push(`POSSIBLE_NEGATIVE_CLAIM:${p.id}`);
          loEff = 0n;
        } else {
          loEff = p.claim.val.lo;
        }
        hiEff = p.claim.val.hi;
      }
    }

    if (p.membership === "must" && pDefErr) {
      mustDefinitelyBad = true;
    }
    if (pMayErr || pDefErr) {
      globalMayErr = true;
      globalReasons.push(...pReasons);
    }

    return { p, loEff, hiEff, pDefErr, pMayErr, pReasons };
  });

  if (mustDefinitelyBad || capLoEff === null) {
    const hasAnyMust = participants.some((p) => p.membership === "must");
    if (!hasAnyMust && !capRequiredWhenEmpty) {
      // `may`-only participants whose cap is derived from `may` realizations:
      // in the empty realization P = ∅, every `may` participant receives 0 (not definitelyErr!).
      const zeroMayErr = approxMayErr(approxIntExact(0n), globalReasons);
      return Object.freeze({
        cap,
        bounds: Object.freeze(
          participants.map((p) =>
            Object.freeze({ id: p.id, membership: p.membership, allocation: zeroMayErr }),
          ),
        ),
        openWorld,
        mustAllocLoSum: 0n,
      });
    }
    const errRes = approxDefinitelyErr<ApproxInt>(globalReasons);
    return Object.freeze({
      cap,
      bounds: Object.freeze(
        participants.map((p) =>
          Object.freeze({ id: p.id, membership: p.membership, allocation: errRes }),
        ),
      ),
      openWorld,
      mustAllocLoSum: null,
    });
  }

  // Precompute total `must` lower sum and total `all` upper sum (`null` = +∞)
  let totalMustLo = 0n;
  let totalAllHi: bigint | null = openWorld ? null : 0n;
  let unboundedHiCount = openWorld ? 1 : 0;

  for (const item of parsed) {
    if (item.p.membership === "must") {
      totalMustLo += item.loEff!;
    }
    if (!item.pDefErr) {
      if (item.hiEff === null) {
        unboundedHiCount++;
        totalAllHi = null;
      } else if (totalAllHi !== null) {
        totalAllHi += item.hiEff;
      }
    }
  }

  // Compute exact finite sum of all finite `hiEff` so if ONLY participant `i` has `hiEff === null`,
  // `sOtherMax` for `i` can still be finite when `openWorld === false`!
  let sumFiniteHi = 0n;
  for (const item of parsed) {
    if (!item.pDefErr && item.hiEff !== null) {
      sumFiniteHi += item.hiEff;
    }
  }

  let mustAllocLoSum = 0n;
  const bounds: ProRataParticipantBound[] = [];

  for (const item of parsed) {
    const { p, loEff, hiEff, pDefErr } = item;
    if (pDefErr) {
      // `may`-only participant with definitelyErr claim: when absent gets 0, when present errors!
      const errOnlyReasons = mergeReasons(globalReasons, item.pReasons);
      bounds.push(
        Object.freeze({
          id: p.id,
          membership: p.membership,
          allocation: approxMayErr(approxIntExact(0n), errOnlyReasons),
        }),
      );
      continue;
    }

    const sOtherMin = p.membership === "must" ? totalMustLo - loEff! : totalMustLo;
    const otherUnboundedCount = unboundedHiCount - (hiEff === null ? 1 : 0);
    const sOtherMax: bigint | null =
      otherUnboundedCount > 0 ? null : sumFiniteHi - (hiEff ?? 0n);

    const allocLo: bigint =
      p.membership === "must"
        ? sOtherMax === null
          ? 0n
          : proRataBigInt(loEff!, sOtherMax, capLoEff)
        : 0n;
    const allocHi: bigint | null = proRataExtBigInt(hiEff, sOtherMin, capHiEff);

    if (p.membership === "must") {
      mustAllocLoSum += allocLo;
    }

    const interval = approxIntInterval(allocLo, allocHi);
    const allocRes: ApproxResult<ApproxInt> = globalMayErr
      ? approxMayErr(interval, globalReasons)
      : approxOk(interval);

    bounds.push(
      Object.freeze({
        id: p.id,
        membership: p.membership,
        allocation: allocRes,
      }),
    );
  }

  return Object.freeze({
    cap,
    bounds: Object.freeze(bounds),
    openWorld,
    mustAllocLoSum,
  });
}
