# Copy the contents of template/ into a project without overwriting existing files.
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name"
#   powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name" -Agent codex,cursor
#   powershell -ExecutionPolicy Bypass -File .\install-pack.ps1 -Project "C:\work\project-name" -Agent claude -Api -Ai
# -Agent picks which coding agents get their config files. AGENTS.md (the shared
# rules) is always copied. Values: claude, codex, cursor, copilot, gemini, opencode, all.
# -Api  the app calls an API: adds public/config.js, .env.example, and Dockerfile.api
# -Ai   the app has an AI feature: adds the promptfoo files, on GitLab also garak
# -Ci   github or gitlab. Without it: github if the project's origin is on
#       github.com, otherwise gitlab
param(
  [Parameter(Mandatory = $true)][string]$Project,
  [string]$Agent = "all",
  [switch]$Api,
  [switch]$Ai,
  [string]$Ci = ""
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

$hasGitHub = Test-Path (Join-Path $template ".github")
$Ci = $Ci.ToLower()
if ($Ci -and $Ci -notin "github", "gitlab") { throw "Unknown -Ci value: $Ci (use github or gitlab)" }
if ($Ci -eq "github" -and -not $hasGitHub) { throw "This version only has a GitLab pipeline. Use v3-full for GitHub Actions." }
if (-not $Ci) {
  $Ci = "gitlab"
  if ($hasGitHub -and (Get-Command git -ErrorAction SilentlyContinue)) {
    # git writes to stderr when there is no origin. That is fine here, not an error.
    $ErrorActionPreference = "Continue"
    $origin = git -C $Project config --get remote.origin.url 2>$null
    $ErrorActionPreference = "Stop"
    if ($origin -match 'github\.com[:/]') { $Ci = "github" }
  }
}

# Files that only some projects need. A file in two groups needs both.
$optional = @(
  @{ Use = [bool]$Api; Paths = "Dockerfile.api", "public\config.js", ".env.example" }
  @{ Use = [bool]$Ai; Paths = "promptfooconfig.yaml", "prompts\", "security\garak-rest.json" }
  @{ Use = ($Ci -eq "gitlab"); Paths = ".gitlab-ci.yml", ".gitlab\", "ci\", "security\" }
  @{ Use = ($Ci -eq "github"); Paths = , ".github\" }
)

function Test-InPaths([string]$rel, $paths) {
  foreach ($p in $paths) {
    if ($rel -eq $p -or ($p.EndsWith('\') -and $rel.StartsWith($p))) { return $true }
  }
  return $false
}

function Test-Wanted([string]$relative) {
  $rel = $relative -replace '/', '\'
  if ($rel -in ".gitignore.additions", ".gitattributes.additions") { return $false }
  foreach ($group in $optional) {
    if ((Test-InPaths $rel $group.Paths) -and -not $group.Use) { return $false }
  }
  $owners = @($agentFiles.Keys | Where-Object { Test-InPaths $rel $agentFiles[$_] })
  return ($owners.Count -eq 0 -or [bool]($owners | Where-Object { $chosen -contains $_ }))
}

$copied = @(); $skipped = @()
Get-ChildItem -Path $template -Recurse -File -Force | ForEach-Object {
  $relative = $_.FullName.Substring($template.Length).TrimStart('\', '/')
  if (-not (Test-Wanted $relative)) { return }
  $target = Join-Path $Project $relative
  if (Test-Path $target) {
    $skipped += $relative
  } else {
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Copy-Item $_.FullName $target
    $copied += $relative
  }
}

# Add the lines of <name>.additions that are not in the project's file yet.
function Add-MissingLine([string]$name) {
  $source = Join-Path $template "$name.additions"
  if (-not (Test-Path $source)) { return }
  $target = Join-Path $Project $name
  $existing = @(); if (Test-Path $target) { $existing = @(Get-Content $target) }
  # "dist" already covers "dist/".
  $new = @(Get-Content $source | Where-Object {
      $_ -and -not $_.StartsWith("#") -and $existing -notcontains $_ -and $existing -notcontains $_.TrimEnd('/')
    })
  if ($new.Count -eq 0) { return }
  # No newline at the end of the file: add one first. Otherwise the first new line
  # (.env) sticks to the old last line and .env is NOT ignored.
  if (Test-Path $target) {
    $raw = Get-Content $target -Raw
    if ($raw -and -not $raw.EndsWith("`n")) { Add-Content $target "" }
  }
  Add-Content $target $new
  Write-Host "New $name lines: $($new -join ' ')"
}

Write-Host "Agents: $($chosen -join ', ')" -ForegroundColor Cyan
Write-Host "Pipeline: $Ci" -ForegroundColor Cyan
Write-Host "Copied:" -ForegroundColor Green
$copied | ForEach-Object { Write-Host "  $_" }
if ($skipped) {
  Write-Host "Already there, NOT overwritten (merge by hand):" -ForegroundColor Yellow
  $skipped | ForEach-Object { Write-Host "  $_" }
}
Add-MissingLine ".gitignore"
Add-MissingLine ".gitattributes"
if ($hasGitHub) {
  if (-not $Api) { Write-Host "Left out: API files. The app calls an API? Run again with -Api." }
  if (-not $Ai) { Write-Host "Left out: AI test files. The app has an AI feature? Run again with -Ai." }
}
Write-Host "Next: fill in DESIGN.md and the project rules in AGENTS.md, both are only a start." -ForegroundColor Cyan
Write-Host "Then install the skills for your agent, see AGENT-SUPPORT.md in the repo root." -ForegroundColor Cyan
Write-Host "To get later changes of the pack: git pull, then node update.mjs <project-folder>, both in the repo root."
