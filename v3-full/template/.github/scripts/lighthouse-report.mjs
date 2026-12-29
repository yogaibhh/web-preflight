// Turns Lighthouse's JSON into a short list of what to fix.
//   node lighthouse-report.mjs <lighthouse.json>
// LIGHTHOUSE_MIN holds the lowest scores you accept, for example "accessibility=100".
// Exit code: 0 is good, 10 is below a minimum, 2 is no usable result.
import { readFileSync } from "node:fs";

const minimum = Object.fromEntries(
  (process.env.LIGHTHOUSE_MIN || "performance=50 accessibility=100 best-practices=90")
    .trim().split(/\s+/).map((pair) => pair.split("=")).map(([name, score]) => [name, Number(score)]),
);

const result = JSON.parse(readFileSync(process.argv[2], "utf8"));
const categories = Object.values(result.categories ?? {});
if (result.runtimeError || !categories.length || categories.some((c) => c.score === null)) {
  console.log(`Lighthouse could not judge the page: ${result.runtimeError?.message ?? "a score is missing"}`);
  process.exit(2);
}

let below = false;
console.log(`${result.finalDisplayedUrl} as a phone, Lighthouse ${result.lighthouseVersion}`);
for (const category of categories) {
  const score = Math.round(category.score * 100);
  const low = score < (minimum[category.id] ?? 0);
  below ||= low;
  console.log(`${category.id.padEnd(16)}${String(score).padStart(3)}${low ? `  below ${minimum[category.id]}` : ""}`);
  if (!low) continue;
  const failed = category.auditRefs
    .map((ref) => ({ weight: ref.weight, ...result.audits[ref.id] }))
    .filter((audit) => audit.weight > 0 && audit.score !== null && audit.score < 0.9)
    .sort((a, b) => b.weight * (1 - b.score) - a.weight * (1 - a.score));
  for (const audit of failed) {
    const items = audit.details?.items ?? [];
    const where = items.map((item) => item.node?.snippet).filter(Boolean);
    console.log(`  ${audit.title}${audit.displayValue ? ` (${audit.displayValue})` : ""}`);
    for (const snippet of where.slice(0, 3)) console.log(`    ${snippet.replace(/\s+/g, " ").slice(0, 160)}`);
    if (where.length > 3) console.log(`    and ${where.length - 3} more`);
  }
}
process.exit(below ? 10 : 0);
