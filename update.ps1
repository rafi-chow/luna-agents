# Luna updater: overwrites Luna files in %USERPROFILE%\.pi\agent, keeps everything else.
# Usage (PowerShell): irm https://raw.githubusercontent.com/rafi-chow/luna-agents/main/update.ps1 | iex
$ErrorActionPreference = 'Stop'
$base = 'https://raw.githubusercontent.com/rafi-chow/luna-agents/main'
$dest = Join-Path $env:USERPROFILE '.pi\agent'
$files = @(
  'AGENTS.md',
  'agents/planner.md','agents/reviewer.md','agents/scout.md','agents/worker.md',
  'prompts/analyze.md','prompts/verify.md',
  'skills/THIRD-PARTY.md',
  'skills/code-simplification/SKILL.md',
  'skills/doubt-driven-development/SKILL.md',
  'skills/doubt-driven-development/references/shared/orchestration-patterns.md',
  'skills/security-and-hardening/SKILL.md',
  'skills/security-and-hardening/references/hardening-patterns.md',
  'skills/security-and-hardening/references/shared/security-checklist.md',
  'skills/source-driven-development/SKILL.md',
  'skills/systematic-debugging/SKILL.md',
  'skills/systematic-debugging/condition-based-waiting-example.ts',
  'skills/systematic-debugging/condition-based-waiting.md',
  'skills/systematic-debugging/defense-in-depth.md',
  'skills/systematic-debugging/root-cause-tracing.md',
  'skills/verification-before-completion/SKILL.md'
)
# Backup current Luna files (only ones we overwrite) with timestamp
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = Join-Path $dest "luna-backup-$stamp"
foreach ($f in $files) {
  $target = Join-Path $dest ($f -replace '/', '\')
  if (Test-Path $target) {
    $b = Join-Path $backup ($f -replace '/', '\')
    New-Item -ItemType Directory -Force -Path (Split-Path $b) | Out-Null
    Copy-Item $target $b -Force
  }
}
foreach ($f in $files) {
  $target = Join-Path $dest ($f -replace '/', '\')
  New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
  Invoke-WebRequest -Uri "$base/$f" -OutFile $target -UseBasicParsing
  Write-Host "updated $f"
}
# Remove stale custom researcher so builtin dispatches
$stale = Join-Path $dest 'agents\researcher.md'
if (Test-Path $stale) { Remove-Item $stale -Force; Write-Host 'removed stale agents/researcher.md' }
Write-Host "Done. Backup: $backup"
Write-Host 'settings.json untouched. Other files untouched.'
