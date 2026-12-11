/**
 * Domain Entity & Legal Relation Binding — Multi-Party, Multi-Property Instantiation (v0.5 P1).
 *
 * Keeps Plane 1 statutory norms role-abstract (`"tenant"`, `"landlord"`, `"thirdParty"`, `"court"`)
 * while allowing concrete legal cases with multiple tenants, leases, creditors, and properties
 * to instantiate Hohfeldian positions onto concrete `LegalEntity` IDs without breaking role-based
 * burden-of-proof semantics.
 *
 * Pure Domain Layer: ZERO I/O, ZERO external side effects.
 */

import type { HohfeldPosition } from "./hohfeld.ts";

export type EntityId = string;
export type RoleName = string;

export type EntityKind =
  | "naturalPerson"
  | "juridicalPerson"
  | "stateOrgan"
  | "court"
  | "property"
  | "contract"
  | "other";

export interface LegalEntity {
  readonly entityId: EntityId;
  readonly kind: EntityKind;
  readonly name: string;
  readonly attributes?: Readonly<Record<string, string | number | boolean>>;
}

export interface RelationBinding {
  readonly relationId: string;
  /** Maps abstract statutory actor roles (e.g., `"tenant"`, `"landlord"`) to concrete `EntityId`s */
  readonly roleBindings: Readonly<Record<RoleName, EntityId>>;
  /** Maps abstract object roles (e.g., `"house"`, `"deposit"`, `"contract"`) to concrete `EntityId`s */
  readonly objectBindings?: Readonly<Record<string, EntityId>>;
}

export function bindActorName(abstractRole: string, binding: RelationBinding): string {
  return binding.roleBindings[abstractRole] ?? abstractRole;
}

/**
 * Instantiates an abstract-role `HohfeldPosition` into a concrete entity-bound `HohfeldPosition`
 * using `binding.roleBindings`. Any unbound actor role falls back to its abstract role name.
 */
export function bindHohfeldPosition(
  pos: HohfeldPosition,
  binding: RelationBinding,
): HohfeldPosition {
  const b = (role: string): string => bindActorName(role, binding);
  switch (pos.kind) {
    case "claim":
      return Object.freeze({
        kind: "claim",
        holder: b(pos.holder),
        counterparty: b(pos.counterparty),
        action: pos.action,
      });
    case "duty":
      return Object.freeze({
        kind: "duty",
        bearer: b(pos.bearer),
        beneficiary: b(pos.beneficiary),
        action: pos.action,
      });
    case "privilege":
      return Object.freeze({
        kind: "privilege",
        holder: b(pos.holder),
        counterparty: b(pos.counterparty),
        action: pos.action,
      });
    case "noRight":
      return Object.freeze({
        kind: "noRight",
        bearer: b(pos.bearer),
        counterparty: b(pos.counterparty),
        action: pos.action,
      });
    case "power":
      return Object.freeze({
        kind: "power",
        holder: b(pos.holder),
        subject: b(pos.subject),
        legalChange: pos.legalChange,
      });
    case "liability":
      return Object.freeze({
        kind: "liability",
        bearer: b(pos.bearer),
        actor: b(pos.actor),
        legalChange: pos.legalChange,
      });
    case "immunity":
      return Object.freeze({
        kind: "immunity",
        holder: b(pos.holder),
        counterparty: b(pos.counterparty),
        protectedStatus: pos.protectedStatus,
      });
    case "disability":
      return Object.freeze({
        kind: "disability",
        bearer: b(pos.bearer),
        counterparty: b(pos.counterparty),
        blockedChange: pos.blockedChange,
      });
  }
}
