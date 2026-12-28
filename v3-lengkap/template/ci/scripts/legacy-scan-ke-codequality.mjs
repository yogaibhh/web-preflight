// Ubah hasil `modern-web-guidance legacy-scan --json` jadi laporan Code Quality
// GitLab, supaya temuan tampil di widget merge request.
// Pakai: node legacy-scan-ke-codequality.mjs legacy-scan.json gl-code-quality-web-modern.json
// Keluar dengan kode 3 kalau ada temuan (job jadi oranye karena allow_failure),
// 0 kalau bersih. Error lain tetap keluar dengan kode 1.
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { posix } from "node:path";
import { createHash } from "node:crypto";

const [masuk, keluar] = process.argv.slice(2);
if (!masuk || !keluar) {
  console.error("Pakai: node legacy-scan-ke-codequality.mjs <masuk.json> <keluar.json>");
  process.exit(1);
}

const hasil = JSON.parse(readFileSync(masuk, "utf8"));
const laporan = [];
// legacy-scan menulis path relatif ke folder yang dicek (misal "lama/a.css"
// untuk target "src"). Code Quality butuh path dari akar repo.
const target = (hasil.targets ?? ["."])[0];
const dariAkar = (f) =>
  !f || target === "." || existsSync(f) ? f : posix.normalize(posix.join(target, f));
for (const panduan of hasil.guides ?? []) {
  for (const aturan of panduan.rules ?? []) {
    for (const t of aturan.findings ?? []) {
      const file = dariAkar(t.file);
      const sidik = createHash("sha256")
        .update(`${aturan.ruleId}|${file}|${(t.lineContent ?? "").trim()}`)
        .digest("hex");
      console.log(`${file}:${t.line ?? 1}  [${panduan.guideId}]  ${t.message ?? aturan.summary}`);
      laporan.push({
        description: `[${panduan.guideId}] ${t.message ?? aturan.summary}`,
        check_name: `modern-web-guidance/${aturan.ruleId}`,
        fingerprint: sidik,
        severity: "minor",
        location: { path: file, lines: { begin: t.line ?? 1 } },
      });
    }
  }
}

writeFileSync(keluar, JSON.stringify(laporan, null, 2));
console.log(`${laporan.length} pola lama ditemukan. Panduan per temuan: npx modern-web-guidance retrieve <guide-id>`);
process.exit(laporan.length > 0 ? 3 : 0);
