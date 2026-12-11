/**
 * Application Service: Deterministic Korean Back-Translator (Gate 5)
 * v0.3: Renders ActionTerm, ValueExpr, BiTemporalTable, TemporalEffect, temporalAnchorKey,
 * `cmpExpr`, `temporal` conditions, and `derivedFrom` (Mutatis Mutandis expanded rules).
 *
 * Pure Application Layer: ZERO I/O.
 */

import {
  conclusionSpecToKey,
  formatActionSpecText,
  formatJudgmentKeyKo,
  formatValueExprKo,
  type BiTemporalTable,
  type ConditionExpr,
  type HohfeldPosition,
  type LegalValidity,
  type StatutePackage,
  type StatutoryRule,
  type TemporalConditionCheck,
  type TemporalEffect,
} from "../domain/index.ts";
import { expandMutatisMutandis } from "./expander.ts";

const RANK_KO: Readonly<Record<StatutoryRule["rank"], string>> = Object.freeze({
  constitution: "헌법",
  statute: "법률",
  presidentialDecree: "대통령령(시행령)",
  ministerialRule: "총리령·부령",
  localOrdinance: "자치법규(조례)",
  contract: "사적 약정(계약)",
});

const NORM_CATEGORY_KO: Readonly<Record<NonNullable<StatutoryRule["normCategory"]>, string>> = Object.freeze({
  conduct: "행위규범(Conduct)",
  constitutive: "구성규범(Constitutive)",
  competence: "권한·권능규범(Competence)",
  evidentiary: "입증·추정규범(Evidentiary)",
});

const REGIME_KO: Readonly<Record<StatutoryRule["regime"], string>> = Object.freeze({
  criminalStrict: "형사 엄격해석 (불리 유추 금지)",
  taxStrict: "조세 엄격해석",
  civilFlexible: "민사 유연해석 (흠결 보충 허용)",
  protectiveTeleological: "사회·약자보호 특별법",
});

function formatTemporalCheckKo(check: TemporalConditionCheck): string {
  switch (check.kind) {
    case "nextDayZeroHourReached":
      return `익일 0시 도래(${check.requiredEventKeys.join(", ")} → ${check.asOfEventKey ?? "asOf"})`;
    case "periodElapsed": {
      const unitKo = check.unit === "days" ? "일" : check.unit === "months" ? "개월" : "년";
      const startRule = check.excludeStartDay === false ? "초일 산입" : "초일 불산입";
      const holRule = check.adjustHoliday ? ", 제161조 공휴일 연장" : "";
      return `기간 경과(${check.fromEventKey} + ${check.amount}${unitKo}, ${startRule}${holRule})`;
    }
    case "withinBackwardMonthWindow":
      return `만료 역산 윈도우(${check.referenceExpiryEventKey} 기준 ${check.startMonthsBefore}~${check.endMonthsBefore}개월 전, 점검시점=${check.eventKey ?? "asOf"})`;
    case "dateBefore":
      return `${check.leftEventKey} < ${check.rightEventKey}`;
    case "dateOnOrBefore":
      return `${check.leftEventKey} <= ${check.rightEventKey}`;
    case "dateAfter":
      return `${check.leftEventKey} > ${check.rightEventKey}`;
    case "dateOnOrAfter":
      return `${check.leftEventKey} >= ${check.rightEventKey}`;
  }
}

export function formatTemporalEffectKo(te: TemporalEffect): string {
  switch (te.kind) {
    case "immediate":
      return `즉시 효력(${te.anchorEventKey})${te.label ? ` — ${te.label}` : ""}`;
    case "nextDayZeroHour":
      return `익일 0시 효력(max(${te.anchorEventKeys.join(", ")}) + 1일, 제161조 미적용)${te.label ? ` — ${te.label}` : ""}`;
    case "afterPeriod": {
      const unitKo = te.unit === "days" ? "일" : te.unit === "months" ? "개월" : "년";
      return `기간 경과 효력(${te.anchorEventKey} + ${te.amount}${unitKo}, ${te.excludeStartDay ? "제157조 초일 불산입" : "제157조 단서 초일 산입"}${te.adjustHoliday ? ", 제161조 공휴일 연장" : ""})${te.label ? ` — ${te.label}` : ""}`;
    }
    case "withinBackwardWindow":
      return `만료 역산 윈도우(${te.referenceEventKey} 기준 ${te.startMonthsBefore}개월 전 ~ ${te.endMonthsBefore}개월 전)${te.label ? ` — ${te.label}` : ""}`;
    case "durationExtension": {
      const unitKo = te.unit === "months" ? "개월" : "년";
      return `존속기간 연장/간주(${te.amount}${unitKo})${te.label ? ` — ${te.label}` : ""}`;
    }
  }
}

export function formatConditionKo(expr: ConditionExpr): string {
  switch (expr.op) {
    case "fact":
      return expr.requiredProofStandard
        ? `[사실(${expr.requiredProofStandard}): ${expr.label}]`
        : `[사실: ${expr.label}]`;
    case "slot":
      return `[빈 슬롯(${expr.slotId}): ${expr.label}]`;
    case "ruleEffective": {
      const depTag =
        expr.dependency && expr.dependency !== "normAccepted" ? `:${expr.dependency}` : "";
      return `[선행 규범 발동(\`${expr.ruleId}\`${depTag}): ${expr.label}]`;
    }
    case "judgment":
      return `[선행 법적 명제(${formatJudgmentKeyKo(expr.key)}): ${expr.label}]`;
    case "cmp":
      return `[수치/조건: ${expr.label} (${expr.key} ${expr.comparator} ${String(expr.value)})]`;
    case "cmpExpr":
      return `[수식 비교: ${expr.label} (${formatValueExprKo(expr.left)} ${expr.comparator} ${formatValueExprKo(expr.right)})]`;
    case "temporal":
      return `[기간/시점: ${expr.label} — ${formatTemporalCheckKo(expr.check)}]`;
    case "not":
      return `(NOT ${formatConditionKo(expr.arg)})`;
    case "and":
      return expr.args.map(formatConditionKo).join(" AND ");
    case "or":
      return `(${expr.args.map(formatConditionKo).join(" OR ")})`;
    case "guardedFallback":
      return `[배타적 정밀 우선(${expr.canonicalKeys.join(", ")} 존재 시 폴백 차단): ${formatConditionKo(expr.primary)} | 부재 시 폴백: ${formatConditionKo(expr.fallback)}]`;
  }
}

export function formatHohfeldKo(p: HohfeldPosition): string {
  switch (p.kind) {
    case "claim":
      return `청구권(Claim): ${p.holder} → ${p.counterparty} [${formatActionSpecText(p.action)}]`;
    case "duty":
      return `의무(Duty): ${p.bearer} → ${p.beneficiary} [${formatActionSpecText(p.action)}]`;
    case "privilege":
      return `자유(Privilege): ${p.holder} / ${p.counterparty} [${formatActionSpecText(p.action)}]`;
    case "noRight":
      return `무권리(NoRight): ${p.bearer} / ${p.counterparty} [${formatActionSpecText(p.action)}]`;
    case "power":
      return `권능/형성권(Power): ${p.holder} → ${p.subject} [${formatActionSpecText(p.legalChange)}]`;
    case "liability":
      return `책임(Liability): ${p.bearer} ← ${p.actor} [${formatActionSpecText(p.legalChange)}]`;
    case "immunity":
      return `면제(Immunity): ${p.holder} vs ${p.counterparty} [${formatActionSpecText(p.protectedStatus)}]`;
    case "disability":
      return `무능력(Disability): ${p.bearer} vs ${p.counterparty} [${formatActionSpecText(p.blockedChange)}]`;
  }
}

export function formatValidityKo(v: LegalValidity | null): string {
  if (!v) return "별도 효력 변경 없음 (타 법령상 효력 불간섭)";
  switch (v.kind) {
    case "valid":
      return "확정 유효(Valid)";
    case "notInvalidated":
      return `해당 규범에 의한 무효 아님(NotInvalidated by ${v.byRuleId}${v.note ? ` — ${v.note}` : ""})`;
    case "void":
      return `당연 무효(Void — ${v.reason})`;
    case "voidable":
      return `취소 가능(Voidable — 취소권자: ${v.holder})`;
    case "pendingVoid":
      return `유동적 무효(PendingVoid — 치유조건: ${v.cureCondition})`;
    case "relativeValid":
      return `상대적 효력(RelativeValid — 당사자간=${v.interPartesValid}, 제3자대항=${v.opposableToThirdParty})`;
    case "unenforceable":
      return `강제이행 불가(${v.reason})`;
  }
}

function renderBiTemporalTableMarkdown(table: BiTemporalTable): string {
  const lines: string[] = [
    `### Bi-Temporal 기준표: \`${table.tableId}\` — ${table.title}`,
    `- **기준 시점 키(\`temporalAnchorKey\`):** \`${table.temporalAnchorKey}\``,
    "",
    "| 시행 기간 | 매칭 키 | 기준 수치 | 원문 ID |",
    "| :--- | :--- | :--- | :--- |",
  ];
  for (const row of table.rows) {
    const period = `${row.effectiveFrom} ~ ${row.effectiveTo ?? "현행"}`;
    const mk = Object.entries(row.matchKey)
      .map(([k, v]) => `${k}=${String(v)}`)
      .join(", ");
    const vals = Object.entries(row.values)
      .map(([k, v]) => `${k}=${v.toLocaleString("en-US")}`)
      .join(", ");
    lines.push(`| ${period} | ${mk} | ${vals} | \`${row.sourceRecordId}\` |`);
  }
  lines.push("");
  return lines.join("\n");
}

export function backtranslateRuleKo(rule: StatutoryRule): string {
  const lines: string[] = [];
  const catText = rule.normCategory ? ` | ${NORM_CATEGORY_KO[rule.normCategory]}` : "";
  lines.push(`- **위계 / 해석 모드:** ${RANK_KO[rule.rank]} / ${REGIME_KO[rule.regime]}${catText}`);
  lines.push(
    `- **시행 기간 / 기준 시점 키:** ${rule.source.effectiveFrom} ~ ${rule.source.effectiveTo ?? "현행"} (기준 키: \`${rule.temporalAnchorKey ?? "asOf"}\`)`,
  );
  if (rule.delegatedFrom) {
    lines.push(`- **위임 근거:** \`${rule.delegatedFrom}\``);
  }
  if (rule.derivedFrom) {
    const subs = rule.derivedFrom.appliedSubstitutions.map((s) => `${s.from}→${s.to}`).join(", ") || "없음";
    const excl = rule.derivedFrom.excludedClauses.join(", ") || "없음";
    lines.push(
      `- **준용 파생 출처:** \`${rule.derivedFrom.invokingRuleId}\` → \`${rule.derivedFrom.targetRuleId}\` (치환: ${subs} / 제외: ${excl})`,
    );
  }
  if (rule.overrides.length > 0) {
    lines.push(
      `- **우선순위(Override):** ${rule.overrides
        .map((o) => {
          const extras: string[] = [o.reason];
          if (o.kind) extras.push(o.kind);
          if (o.invalidationScope) extras.push(`scope=${o.invalidationScope}`);
          if (o.modification?.note) extras.push(`"${o.modification.note}"`);
          return `\`${o.targetRuleId}\` (${extras.join(":")})`;
        })
        .join(", ")}`,
    );
  }
  if (rule.proponentParty) {
    lines.push(`- **절차상 주장 당사자(Proponent):** \`${rule.proponentParty}\``);
  }
  if (rule.parameters && Object.keys(rule.parameters).length > 0) {
    const pRendered = Object.entries(rule.parameters)
      .map(([k, expr]) => `\`${k}\` = ${formatValueExprKo(expr)}`)
      .join("; ");
    lines.push(`- **선언 파라미터(Parameters):** ${pRendered}`);
  }
  if (rule.mutatisMutandis) {
    const subs = rule.mutatisMutandis.termSubstitutions.map((s) => `${s.from}→${s.to}`).join(", ") || "없음";
    const excl = rule.mutatisMutandis.excludedClauses.join(", ") || "없음";
    lines.push(
      `- **준용(Mutatis Mutandis):** \`${rule.mutatisMutandis.targetRuleId}\` (치환: ${subs}; 제외: ${excl})`,
    );
  }
  if (rule.listNature) {
    lines.push(
      `- **열거 성격:** ${rule.listNature === "exhaustive" ? "한정열거 (반대해석 허용)" : "예시열거 (반대해석 금지)"}`,
    );
  }
  if (rule.temporalEffect) {
    lines.push(`- **시간 효력(TemporalEffect):** ${formatTemporalEffectKo(rule.temporalEffect)}`);
  }
  lines.push(`- **구성요건(전제):** ${formatConditionKo(rule.preconditions)}`);
  if (rule.exceptions) {
    lines.push(`- **단서/예외(배제):** ${formatConditionKo(rule.exceptions)}`);
  }
  if (rule.epistemicDevice) {
    lines.push(`- **법정 입증·간주 장치:** [${rule.epistemicDevice.kind}] ${rule.epistemicDevice.statement}`);
  }
  lines.push(`- **법적 효과(호펠드):** ${formatHohfeldKo(rule.effect)}`);
  if (rule.conclusions && rule.conclusions.length > 0) {
    lines.push(
      `- **도출 법적 명제(Judgments):** ${rule.conclusions.map((c) => formatJudgmentKeyKo(conclusionSpecToKey(c))).join(", ")}`,
    );
  }
  if (rule.rebuts && rule.rebuts.length > 0) {
    lines.push(
      `- **반박 대상 명제(Rebuts):** ${rule.rebuts.map((k) => formatJudgmentKeyKo(k)).join(", ")}`,
    );
  }
  lines.push(`- **효력 격자:** ${formatValidityKo(rule.validityEffect)}`);
  if (rule.quantitativeOutputs && Object.keys(rule.quantitativeOutputs).length > 0) {
    const rendered = Object.entries(rule.quantitativeOutputs)
      .map(([k, spec]) => `\`${k}\`(${spec.label}, ${spec.unit}) = ${formatValueExprKo(spec.expr)}`)
      .join("; ");
    lines.push(`- **정량 산정 수식(ValueExpr):** ${rendered}`);
  }
  if (rule.slots.length > 0) {
    lines.push(
      `- **Plane 2 빈 슬롯(${rule.slots.length}개):** ${rule.slots.map((s) => `\`${s.slotId}\`(${s.slotKind.kind}, "${s.label}")`).join("; ")}`,
    );
  }
  if (rule.interpretiveCommitments && rule.interpretiveCommitments.length > 0) {
    const rendered = rule.interpretiveCommitments
      .map((c) => `\`${c.id}\`[${c.status}] "${c.statutoryPhrase}" → ${c.formalizationChoice} (${c.rationale})`)
      .join("; ");
    lines.push(`- **명시적 기저 해석 커밋먼트(${rule.interpretiveCommitments.length}개):** ${rendered}`);
  }
  return lines.join("\n");
}

export function generateBacktranslationAuditMarkdown(
  pkg: StatutePackage,
  externalRules: ReadonlyArray<StatutoryRule> = [],
): string {
  const sourceById = new Map(pkg.sourceTexts.map((s) => [s.id, s]));
  const expansion = expandMutatisMutandis(pkg, externalRules);

  const sections: string[] = [
    `# 원문 대조 역번역 감사 리포트 — ${pkg.title}`,
    "",
    `> **목적 (Gate 5 Validation):** Plane 1 Normative IR을 결정론적으로 한글 역번역하여 공포된 성문법 원문과 1:1 대조합니다.`,
    "",
    `- **법령 슬러그:** \`${pkg.lawSlug}\``,
    `- **원자 규칙 수:** ${pkg.rules.length}개 | **준용 전개 파생 규칙 수:** ${expansion.derivedRules.length}개 | **Bi-Temporal 표:** ${(pkg.tables ?? []).length}개 | **전역 제약조건:** ${(pkg.globalConstraints ?? []).length}개 | **원문 조항 레코드 수:** ${pkg.sourceTexts.length}개`,
    "",
    "---",
    "",
  ];

  if (pkg.tables && pkg.tables.length > 0) {
    sections.push("## Bi-Temporal 정량 기준표 (StatutePackage.tables)", "");
    for (const t of pkg.tables) {
      sections.push(renderBiTemporalTableMarkdown(t));
    }
    sections.push("---", "");
  }

  if (pkg.globalConstraints && pkg.globalConstraints.length > 0) {
    sections.push("## 교차 법률관계 전역 제약조건 (StatutePackage.globalConstraints)", "");
    for (const gc of pkg.globalConstraints) {
      if (gc.kind === "proRataAggregateCap") {
        const capDesc =
          gc.capOutputKey !== undefined
            ? `산출키 \`${gc.capOutputKey}\``
            : gc.capExpr !== undefined
              ? `수식(${formatValueExprKo(gc.capExpr)})`
              : gc.capConstant !== undefined
                ? `상수 ${gc.capConstant.toLocaleString("en-US")}`
                : "미지정";
        sections.push(
          `- **\`${gc.constraintId}\` [proRataAggregateCap]** ${gc.label} — 목적물 역할: \`${gc.scopeObjectRole}\`, 대상 규칙: ${gc.targetRuleIds.map((id) => `\`${id}\``).join(", ")}, 배분액 키: \`${gc.amountOutputKey}\`, 공동 상한: ${capDesc} (집계: \`${gc.capAggregation ?? "requireEqual"}\`, 반올림: \`${gc.rounding}\`)${gc.sourceRecordId ? `, 원문 ID: \`${gc.sourceRecordId}\`` : ""}`,
        );
      } else {
        sections.push(
          `- **\`${gc.constraintId}\` [exclusivityMutex]** ${gc.label} — 목적물 역할: \`${gc.scopeObjectRole}\`, 대상 규칙: ${gc.targetRuleIds.map((id) => `\`${id}\``).join(", ")}, 최대 동시 활성 수: ${gc.maxActive}${gc.sourceRecordId ? `, 원문 ID: \`${gc.sourceRecordId}\`` : ""}`,
        );
      }
    }
    sections.push("", "---", "");
  }

  for (const rule of expansion.expandedPackage.rules) {
    const src = sourceById.get(rule.source.sourceRecordId);
    sections.push(`## ${rule.id} — ${rule.title} (${rule.source.articlePath})`);
    sections.push("");
    sections.push("### 1) 성문법 원문 (Source of Truth)");
    sections.push(`> ${src ? src.verbatimText : "⚠️ 원문 누락"}`);
    sections.push(`> *(SHA-256: \`${rule.source.verbatimHash.slice(0, 16)}...\`, ID: \`${rule.source.sourceRecordId}\`)*`);
    sections.push("");
    sections.push("### 2) IR 결정론적 한글 역번역");
    sections.push(backtranslateRuleKo(rule));
    sections.push("");
    sections.push("---");
    sections.push("");
  }

  return sections.join("\n");
}
