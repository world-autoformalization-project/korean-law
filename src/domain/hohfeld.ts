/**
 * Domain Hohfeldian Norm Core — Typed ActionTerm Ontology, 8 Fundamental Legal Conceptions,
 * Exact Hohfeld (1913) Correlative/Opposite Involution Laws & Commutative Jural Square.
 * Pure module: ZERO I/O, ZERO external side effects.
 */

export type ActionPolarity = "do" | "refrain";

export interface ActionTerm {
  readonly actionId: string;
  readonly polarity: ActionPolarity;
  readonly verb?: string;
  readonly object?: string;
  readonly qualifiers?: Readonly<Record<string, string | number | boolean>>;
  readonly label?: string;
}

/**
 * Accepts structured `ActionTerm` (v0.3 standard) or legacy raw string (flagged by Gate 2 Linter).
 */
export type ActionSpec = ActionTerm | string;

export function actionTerm(
  actionId: string,
  polarity: ActionPolarity = "do",
  extra: {
    readonly verb?: string;
    readonly object?: string;
    readonly qualifiers?: Readonly<Record<string, string | number | boolean>>;
    readonly label?: string;
  } = {},
): ActionTerm {
  return Object.freeze({
    actionId,
    polarity,
    ...(extra.verb !== undefined ? { verb: extra.verb } : {}),
    ...(extra.object !== undefined ? { object: extra.object } : {}),
    ...(extra.qualifiers !== undefined ? { qualifiers: Object.freeze({ ...extra.qualifiers }) } : {}),
    ...(extra.label !== undefined ? { label: extra.label } : {}),
  });
}

export function isActionTerm(spec: ActionSpec): spec is ActionTerm {
  return typeof spec === "object" && spec !== null && typeof spec.actionId === "string";
}

export function normalizeActionTerm(spec: ActionSpec): ActionTerm {
  if (isActionTerm(spec)) return spec;
  return Object.freeze({ actionId: spec, polarity: "do" });
}

export function flipActionPolarity(spec: ActionSpec): ActionSpec {
  if (!isActionTerm(spec)) return spec;
  return Object.freeze({
    ...spec,
    polarity: spec.polarity === "do" ? "refrain" : "do",
  });
}

export function canonicalActionKey(spec: ActionSpec, includePolarity: boolean = true): string {
  const norm = normalizeActionTerm(spec);
  const qualEntries = norm.qualifiers
    ? Object.entries(norm.qualifiers)
        .sort(([a], [b]) => a.localeCompare(b))
        .map(([k, v]) => `${k}=${String(v)}`)
        .join(",")
    : "";
  const base = qualEntries ? `${norm.actionId}[${qualEntries}]` : norm.actionId;
  return includePolarity ? `${norm.polarity}:${base}` : base;
}

export function areActionSpecsEquivalent(a: ActionSpec, b: ActionSpec): boolean {
  return canonicalActionKey(a, true) === canonicalActionKey(b, true);
}

export function areActionSpecsOppositePolarity(a: ActionSpec, b: ActionSpec): boolean {
  const na = normalizeActionTerm(a);
  const nb = normalizeActionTerm(b);
  return (
    canonicalActionKey(na, false) === canonicalActionKey(nb, false) &&
    na.polarity !== nb.polarity
  );
}

export function formatActionSpecText(spec: ActionSpec): string {
  if (!isActionTerm(spec)) return spec;
  const polKo = spec.polarity === "do" ? "작위" : "부작위";
  const labelPart = spec.label ? `${spec.label} ` : "";
  return `${labelPart}(${spec.actionId}, ${polKo})`;
}

export type HohfeldPosition =
  | { readonly kind: "claim"; readonly holder: string; readonly counterparty: string; readonly action: ActionSpec }
  | { readonly kind: "duty"; readonly bearer: string; readonly beneficiary: string; readonly action: ActionSpec }
  | { readonly kind: "privilege"; readonly holder: string; readonly counterparty: string; readonly action: ActionSpec }
  | { readonly kind: "noRight"; readonly bearer: string; readonly counterparty: string; readonly action: ActionSpec }
  | { readonly kind: "power"; readonly holder: string; readonly subject: string; readonly legalChange: ActionSpec }
  | { readonly kind: "liability"; readonly bearer: string; readonly actor: string; readonly legalChange: ActionSpec }
  | { readonly kind: "immunity"; readonly holder: string; readonly counterparty: string; readonly protectedStatus: ActionSpec }
  | { readonly kind: "disability"; readonly bearer: string; readonly counterparty: string; readonly blockedChange: ActionSpec };

export function getPositionAction(p: HohfeldPosition): ActionSpec {
  switch (p.kind) {
    case "claim":
    case "duty":
    case "privilege":
    case "noRight":
      return p.action;
    case "power":
    case "liability":
      return p.legalChange;
    case "immunity":
      return p.protectedStatus;
    case "disability":
      return p.blockedChange;
  }
}

/** v0.6: Returns a new `HohfeldPosition` with its action/legalChange/protectedStatus/blockedChange replaced. */
export function withReplacedPositionAction(p: HohfeldPosition, action: ActionSpec): HohfeldPosition {
  switch (p.kind) {
    case "claim":
      return Object.freeze({ ...p, action });
    case "duty":
      return Object.freeze({ ...p, action });
    case "privilege":
      return Object.freeze({ ...p, action });
    case "noRight":
      return Object.freeze({ ...p, action });
    case "power":
      return Object.freeze({ ...p, legalChange: action });
    case "liability":
      return Object.freeze({ ...p, legalChange: action });
    case "immunity":
      return Object.freeze({ ...p, protectedStatus: action });
    case "disability":
      return Object.freeze({ ...p, blockedChange: action });
  }
}

/**
 * Returns the actor who benefits from (seeks activation of) a Hohfeldian position.
 * Used by procedural Non Liquet burden resolution to distinguish asserting party vs opponent.
 */
export function getPositionBeneficiary(p: HohfeldPosition): string {
  switch (p.kind) {
    case "claim":
    case "privilege":
    case "power":
    case "immunity":
      return p.holder;
    case "duty":
      return p.beneficiary;
    case "noRight":
    case "disability":
      return p.counterparty;
    case "liability":
      return p.actor;
  }
}

export function getPositionActors(p: HohfeldPosition): {
  readonly primary: string;
  readonly counterparty: string;
} {
  switch (p.kind) {
    case "claim":
      return { primary: p.holder, counterparty: p.counterparty };
    case "duty":
      return { primary: p.bearer, counterparty: p.beneficiary };
    case "privilege":
      return { primary: p.holder, counterparty: p.counterparty };
    case "noRight":
      return { primary: p.bearer, counterparty: p.counterparty };
    case "power":
      return { primary: p.holder, counterparty: p.subject };
    case "liability":
      return { primary: p.bearer, counterparty: p.actor };
    case "immunity":
      return { primary: p.holder, counterparty: p.counterparty };
    case "disability":
      return { primary: p.bearer, counterparty: p.counterparty };
  }
}

/**
 * Hohfeld (1913) Correlative Involution:
 *   Claim(Y, X, a)      <-> Duty(X, Y, a)
 *   Privilege(X, Y, a)  <-> NoRight(Y, X, flipPolarity(a))
 *   Power(H, S, Δ)      <-> Liability(S, H, Δ)
 *   Immunity(H, C, Δ)   <-> Disability(C, H, Δ)
 */
export function hohfeldCorrelative(p: HohfeldPosition): HohfeldPosition {
  switch (p.kind) {
    case "claim":
      return { kind: "duty", bearer: p.counterparty, beneficiary: p.holder, action: p.action };
    case "duty":
      return { kind: "claim", holder: p.beneficiary, counterparty: p.bearer, action: p.action };
    case "privilege":
      return { kind: "noRight", bearer: p.counterparty, counterparty: p.holder, action: flipActionPolarity(p.action) };
    case "noRight":
      return { kind: "privilege", holder: p.counterparty, counterparty: p.bearer, action: flipActionPolarity(p.action) };
    case "power":
      return { kind: "liability", bearer: p.subject, actor: p.holder, legalChange: p.legalChange };
    case "liability":
      return { kind: "power", holder: p.actor, subject: p.bearer, legalChange: p.legalChange };
    case "immunity":
      return { kind: "disability", bearer: p.counterparty, counterparty: p.holder, blockedChange: p.protectedStatus };
    case "disability":
      return { kind: "immunity", holder: p.counterparty, counterparty: p.bearer, protectedStatus: p.blockedChange };
  }
}

/**
 * Hohfeld (1913) Opposite Involution:
 *   Claim(Y, X, a)      <-> NoRight(Y, X, a)
 *   Duty(X, Y, do A)    <-> Privilege(X, Y, refrain A)
 *   Power(H, S, Δ)      <-> Disability(H, S, Δ)
 *   Liability(S, H, Δ)  <-> Immunity(S, H, Δ)
 *
 * Commutes with `hohfeldCorrelative`: correlative(opposite(p)) === opposite(correlative(p)).
 */
export function hohfeldOpposite(p: HohfeldPosition): HohfeldPosition {
  switch (p.kind) {
    case "claim":
      return { kind: "noRight", bearer: p.holder, counterparty: p.counterparty, action: p.action };
    case "noRight":
      return { kind: "claim", holder: p.bearer, counterparty: p.counterparty, action: p.action };
    case "duty":
      return { kind: "privilege", holder: p.bearer, counterparty: p.beneficiary, action: flipActionPolarity(p.action) };
    case "privilege":
      return { kind: "duty", bearer: p.holder, beneficiary: p.counterparty, action: flipActionPolarity(p.action) };
    case "power":
      return { kind: "disability", bearer: p.holder, counterparty: p.subject, blockedChange: p.legalChange };
    case "disability":
      return { kind: "power", holder: p.bearer, subject: p.counterparty, legalChange: p.blockedChange };
    case "liability":
      return { kind: "immunity", holder: p.bearer, counterparty: p.actor, protectedStatus: p.legalChange };
    case "immunity":
      return { kind: "liability", bearer: p.holder, actor: p.counterparty, legalChange: p.protectedStatus };
  }
}

export function areHohfeldPositionsEquivalent(a: HohfeldPosition, b: HohfeldPosition): boolean {
  if (a.kind !== b.kind) return false;
  const actA = getPositionActors(a);
  const actB = getPositionActors(b);
  if (actA.primary !== actB.primary || actA.counterparty !== actB.counterparty) return false;
  return areActionSpecsEquivalent(getPositionAction(a), getPositionAction(b));
}

export type HohfeldContradictionKind =
  | "DIRECT_OPPOSITE"
  | "CORRELATIVE_OPPOSITE"
  | "DEONTIC_POLARITY_CONFLICT";

/**
 * Checks whether two Hohfeldian positions are logically contradictory under Hohfeld (1913)
 * and standard deontic logic (commanding both `do A` and `refrain A`).
 */
export function checkHohfeldContradiction(
  a: HohfeldPosition,
  b: HohfeldPosition,
): HohfeldContradictionKind | null {
  if (areHohfeldPositionsEquivalent(b, hohfeldOpposite(a))) {
    return "DIRECT_OPPOSITE";
  }
  if (areHohfeldPositionsEquivalent(b, hohfeldOpposite(hohfeldCorrelative(a)))) {
    return "CORRELATIVE_OPPOSITE";
  }
  // Deontic contradiction: Duty(X, Y, do A) vs Duty(X, Y, refrain A), or via Claim correlative
  const normA = a.kind === "claim" ? hohfeldCorrelative(a) : a;
  const normB = b.kind === "claim" ? hohfeldCorrelative(b) : b;
  if (normA.kind === "duty" && normB.kind === "duty") {
    if (
      normA.bearer === normB.bearer &&
      normA.beneficiary === normB.beneficiary &&
      areActionSpecsOppositePolarity(normA.action, normB.action)
    ) {
      return "DEONTIC_POLARITY_CONFLICT";
    }
  }
  return null;
}
