// Convert `modern-web-guidance legacy-scan --json` output into a GitLab Code
// Quality report, so findings show in the merge request widget.
// Usage: node legacy-scan-to-codequality.mjs legacy-scan.json gl-code-quality-modern-web.json
// Exits with code 3 when there are findings (the job turns orange thanks to
// allow_failure), 0 when clean. Other errors still exit with code 1.
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { posix } from "node:path";
import { createHash } from "node:crypto";

const [input, output] = process.argv.slice(2);
if (!input || !output) {
  console.error("Usage: node legacy-scan-to-codequality.mjs <input.json> <output.json>");
  process.exit(1);
}

const result = JSON.parse(readFileSync(input, "utf8"));
const report = [];
// legacy-scan writes paths relative to the scanned folder (e.g. "old/a.css"
// for target "src"). Code Quality needs paths from the repo root.
const target = (result.targets ?? ["."])[0];
const fromRoot = (f) =>
  !f || target === "." || existsSync(f) ? f : posix.normalize(posix.join(target, f));
for (const guide of result.guides ?? []) {
  for (const rule of guide.rules ?? []) {
    for (const finding of rule.findings ?? []) {
      const file = fromRoot(finding.file);
      const fingerprint = createHash("sha256")
        .update(`${rule.ruleId}|${file}|${(finding.lineContent ?? "").trim()}`)
        .digest("hex");
      console.log(`${file}:${finding.line ?? 1}  [${guide.guideId}]  ${finding.message ?? rule.summary}`);
      report.push({
        description: `[${guide.guideId}] ${finding.message ?? rule.summary}`,
        check_name: `modern-web-guidance/${rule.ruleId}`,
        fingerprint,
        severity: "minor",
        location: { path: file, lines: { begin: finding.line ?? 1 } },
      });
    }
  }
}

writeFileSync(output, JSON.stringify(report, null, 2));
console.log(`${report.length} legacy patterns found. Guide per finding: npx modern-web-guidance retrieve <guide-id>`);
process.exit(report.length > 0 ? 3 : 0);
