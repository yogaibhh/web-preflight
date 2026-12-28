# Copy the contents of template/ into a project without overwriting existing files.
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name"
#   powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name" -Agent codex,cursor
# -Agent picks which coding agents get their config files. AGENTS.md (the shared
# rules) is always copied. Values: claude, codex, cursor, copilot, gemini, opencode, all.
param(
  [Parameter(Mandatory = $true)][string]$Project,
  [string]$Agent = "all"
)
$ErrorActionPreference = "Stop"
$template = Join-Path $PSScriptRoot "template"
if (-not (Test-Path $Project)) { throw "Project folder not found: $Project" }

# Agent-specific files (relative to template/). Everything else is shared.
$agentFiles = @{
  "claude"   = @("CLAUDE.md", ".claude\", ".mcp.json")
  "copilot"  = @(".mcp.json")
  "cursor"   = @(".cursor\")
  "gemini"   = @(".gemini\")
  "codex"    = @(".codex\")
  "opencode" = @("opencode.json")
}
$all = "claude", "codex", "cursor", "copilot", "gemini", "opencode"
$requested = $Agent -split '[,\s]+' | Where-Object { $_ } | ForEach-Object { $_.ToLower() }
foreach ($a in $requested) {
  if ($a -ne "all" -and $all -notcontains $a) { throw "Unknown agent: $a (use $($all -join ', ') or all)" }
}
$chosen = if ($requested -contains "all") { $all } else { $requested }

function Get-Owner([string]$relative) {
  $rel = $relative -replace '/', '\'
  $owners = @()
  foreach ($name in $agentFiles.Keys) {
    foreach ($p in $agentFiles[$name]) {
      if ($rel -eq $p -or ($p.EndsWith('\') -and $rel.StartsWith($p))) { $owners += $name }
    }
  }
  return $owners
}

$copied = @(); $skipped = @()
Get-ChildItem -Path $template -Recurse -File -Force | ForEach-Object {
  $relative = $_.FullName.Substring($template.Length).TrimStart('\', '/')
  if ($relative -eq ".gitignore.additions") { return }
  $owners = Get-Owner $relative
  if ($owners.Count -gt 0 -and -not ($owners | Where-Object { $chosen -contains $_ })) { return }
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
if ($new) {
  # No newline at the end of the file: add one first. Otherwise the first new line
  # (.env) sticks to the old last line and .env is NOT ignored.
  if (Test-Path $gi) {
    $raw = Get-Content $gi -Raw
    if ($raw -and -not $raw.EndsWith("`n")) { Add-Content $gi "" }
  }
  Add-Content $gi $new
}

Write-Host "Agents: $($chosen -join ', ')" -ForegroundColor Cyan
Write-Host "Copied:" -ForegroundColor Green
$copied | ForEach-Object { Write-Host "  $_" }
if ($skipped) {
  Write-Host "Already there, NOT overwritten (merge by hand):" -ForegroundColor Yellow
  $skipped | ForEach-Object { Write-Host "  $_" }
}
if ($new) { Write-Host "New .gitignore lines: $($new -join ', ')" }
Write-Host "Next: install the skills for your agent, see AGENT-SUPPORT.md in the repo root." -ForegroundColor Cyan
