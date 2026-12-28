# Hasil uji paket (27 Des 2026, di sandbox cloud)

Pipeline dijalankan dengan **gitlab-ci-local 4.79.1** (meniru GitLab Runner
pakai Docker) dengan image yang sama persis dengan di CI:
`zricethezav/gitleaks:v8.30.1`, `semgrep/semgrep:1.190.0`, `aquasec/trivy:0.77.0`.
Semua data sintetis, token dibuat acak (lihat `buat-contoh.sh`).

## Proyek contoh yang sengaja rawan

| Jebakan | Job | Hasil |
|---|---|---|
| Token GitLab palsu di commit lama, sudah dihapus di commit berikutnya | rahasia, branch utama | Ketemu dari riwayat, nilai disensor di log, job **gagal** |
| Kunci Stripe palsu di commit baru di MR | rahasia, mode MR | Hanya commit MR yang di-scan (1 commit), ketemu, job **gagal** |
| Push ke branch tanpa MR | rahasia, mode push | Hanya commit baru yang di-scan, ketemu, job **gagal** |
| MR tanpa rahasia | rahasia, mode MR | **Lolos** (tidak ada salah tangkap di lockfile dan file paket) |
| SQL dirangkai string, `subprocess(shell=True)`, Flask `debug=True`, `eval()` | kode | 13 temuan, job **oranye** (peringatan) |
| MR yang menambah `document.write(location.hash)` | kode, mode MR | Hanya temuan baru yang dilaporkan (1), temuan lama tidak |
| axios 0.21.1, lodash 4.17.15, flask 0.12.2, requests 2.19.1, PyYAML 5.3 | dependensi | 21 celah HIGH/CRITICAL, job **oranye** |
| Dockerfile tanpa `USER` non-root | dependensi | DS-0002 (HIGH) ketemu |

Laporan yang dihasilkan valid: junit gitleaks (nilai rahasia tidak ikut
tertulis), SAST GitLab schema 15.0.4 dari semgrep, Code Quality 22 entri dari trivy.

## Proyek bersih (React 19 tanpa celah)

Ketiga job **hijau**, pipeline lolos. Satu catatan: aturan
`jsx-not-internationalized` (React tanpa i18n) sempat muncul; sudah dicoba
dibuang lewat `SEMGREP_EXTRA_ARGS` dan berhasil.

## Bug yang ketemu dan sudah diperbaiki

Image semgrep mengira kode selalu ada di `/src`, jadi job langsung error
"without a code volume" di GitLab. Diperbaiki dengan
`SEMGREP_SRC_DIRECTORY: "$CI_PROJECT_DIR"`.

## Yang BELUM diuji

- **GitLab Runner asli.** Yang dipakai peniru (gitlab-ci-local). Tampilan
  widget MR (Tests, Code Quality) belum dilihat langsung.
- **Ruleset semgrep dari registry** (`p/javascript p/typescript p/react
  p/python`). semgrep.dev diblokir dari sandbox, jadi uji pakai aturan dari
  repo resmi `semgrep/semgrep-rules` folder javascript, typescript/react,
  python. Isinya mirip tapi tidak persis sama dengan ruleset registry.
- Satu jebakan **tidak** tertangkap: `dangerouslySetInnerHTML` yang diisi dari
  parameter URL. Aturan React semgrep cuma melacak data dari props fungsi.
  Jadi semgrep bukan jaminan, review tetap perlu.
- **Pemasangan skill di Claude Code Windows** (plugin, context-mode).
  Yang dicek: perintah dari README resmi, `.mcp.json` Playwright jalan dan
  punya tool `browser_resize` dan `browser_console_messages` yang dipakai
  di CLAUDE.md. Belum dibuka di browser sungguhan.
- `pasang-paket.ps1` diuji di PowerShell 7 (Linux). Belum di Windows
  PowerShell 5.1.

## Cara ulang uji sendiri

```bash
bash uji/buat-contoh.sh /tmp/contoh-app
cd /tmp/contoh-app
npx gitlab-ci-local                      # butuh Docker; jalan sebagai branch main
```
