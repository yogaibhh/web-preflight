# Copy the contents of template/ into a project without overwriting existing files.
# Usage:  powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name"
param(
  [Parameter(Mandatory = $true)][string]$Project
)
$ErrorActionPreference = "Stop"
$template = Join-Path $PSScriptRoot "template"
if (-not (Test-Path $Project)) { throw "Project folder not found: $Project" }

$copied = @(); $skipped = @()
Get-ChildItem -Path $template -Recurse -File -Force | ForEach-Object {
  $relative = $_.FullName.Substring($template.Length).TrimStart('\', '/')
  if ($relative -eq ".gitignore.additions") { return }
  $target = Join-Path $Project $relative
  if (Test-Path $target) {
    $skipped += $relative
  } else {
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Copy-Item $_.FullName $target
    $copied += $relative
  }
}

# Add .gitignore lines that are not there yet
$gi = Join-Path $Project ".gitignore"
$existing = @(); if (Test-Path $gi) { $existing = Get-Content $gi }
$new = Get-Content (Join-Path $template ".gitignore.additions") |
  Where-Object { $_ -and -not $_.StartsWith("#") -and ($existing -notcontains $_) }
if ($new) { Add-Content $gi $new }

Write-Host "Copied:" -ForegroundColor Green
$copied | ForEach-Object { Write-Host "  $_" }
if ($skipped) {
  Write-Host "Already there, NOT overwritten (merge by hand):" -ForegroundColor Yellow
  $skipped | ForEach-Object { Write-Host "  $_" }
}
if ($new) { Write-Host "New .gitignore lines: $($new -join ', ')" }
