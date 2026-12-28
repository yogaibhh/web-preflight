# Runner Renovate (lapisan 3)

Renovate membuka merge request sendiri setiap ada versi baru library atau
image Docker, lengkap dengan changelog. CI di MR itu (test + gitleaks +
semgrep + trivy) memastikan update tidak merusak apa pun. Kamu tinggal review
dan merge.

## Pasang (sekali)

1. Buat proyek GitLab baru yang private, misal `grup/renovate-runner`.
2. Salin `.gitlab-ci.yml` di folder ini ke proyek itu.
3. Buat **Group Access Token** (atau Project Access Token di tiap repo
   aplikasi) dengan role Developer dan scope `api`, `read_user`,
   `write_repository`. Simpan sebagai variabel `RENOVATE_TOKEN`
   (Masked + Protected) di proyek runner.
4. Buat token GitHub tanpa scope apa pun, simpan sebagai
   `RENOVATE_GITHUB_COM_TOKEN`. Ini hanya untuk membaca changelog.
5. Isi `RENOVATE_EXTRA_FLAGS` dengan daftar repo yang dirawat, dipisah spasi.
6. Build > Pipeline schedules > New schedule: `0 * * * *`, zona Asia/Jakarta.
7. Di tiap repo aplikasi, pastikan ada `renovate.json` (sudah ada di template).

Jalur ini mengikuti README resmi gitlab.com/renovate-bot/renovate-runner.

## Lisensi

Renovate berlisensi AGPL-3.0. Dipakai sebagai alat seperti di sini aman.
Yang perlu hati-hati hanya kalau kode Renovate disalin ke dalam produkmu.

## Untuk GitLab kantor (self-hosted)

`include: remote` butuh runner yang bisa mengakses gitlab.com dan ghcr.io.
Kalau tidak bisa, minta DevOps mirror image Renovate ke registry internal dan
salin isi template ke file lokal. Token bot ke repo kantor harus seizin DevOps.
