# Salin isi template/ ke proyek tanpa menimpa file yang sudah ada.
# Pakai:  powershell -ExecutionPolicy Bypass -File .\pasang-paket.ps1 -Proyek "C:\kerja\nama-proyek"
param(
  [Parameter(Mandatory = $true)][string]$Proyek
)
$ErrorActionPreference = "Stop"
$template = Join-Path $PSScriptRoot "template"
if (-not (Test-Path $Proyek)) { throw "Folder proyek tidak ditemukan: $Proyek" }

$disalin = @(); $dilewati = @()
Get-ChildItem -Path $template -Recurse -File -Force | ForEach-Object {
  $relatif = $_.FullName.Substring($template.Length).TrimStart('\', '/')
  if ($relatif -eq ".gitignore.tambahan") { return }
  $tujuan = Join-Path $Proyek $relatif
  if (Test-Path $tujuan) {
    $dilewati += $relatif
  } else {
    New-Item -ItemType Directory -Force -Path (Split-Path $tujuan) | Out-Null
    Copy-Item $_.FullName $tujuan
    $disalin += $relatif
  }
}

# Tambah baris .gitignore yang belum ada
$gi = Join-Path $Proyek ".gitignore"
$ada = @(); if (Test-Path $gi) { $ada = Get-Content $gi }
$baru = Get-Content (Join-Path $template ".gitignore.tambahan") |
  Where-Object { $_ -and -not $_.StartsWith("#") -and ($ada -notcontains $_) }
if ($baru) { Add-Content $gi $baru }

Write-Host "Disalin:" -ForegroundColor Green
$disalin | ForEach-Object { Write-Host "  $_" }
if ($dilewati) {
  Write-Host "Sudah ada, TIDAK ditimpa (gabungkan manual):" -ForegroundColor Yellow
  $dilewati | ForEach-Object { Write-Host "  $_" }
}
if ($baru) { Write-Host "Baris baru di .gitignore: $($baru -join ', ')" }
