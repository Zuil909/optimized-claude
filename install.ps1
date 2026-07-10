# Optimized-Claude installer for Claude Code on Windows.
# Usage: irm https://raw.githubusercontent.com/Zuil909/optimized-claude/main/install.ps1 | iex
$ErrorActionPreference = 'Stop'

$repo      = 'https://github.com/Zuil909/optimized-claude'
$claudeDir = Join-Path $HOME '.claude'
$skills    = Join-Path $claudeDir 'skills'
$tmp       = Join-Path $env:TEMP ('oc_' + [guid]::NewGuid().ToString('N'))

Write-Host 'Installing Optimized-Claude...'
New-Item -ItemType Directory -Force $skills, $tmp | Out-Null

# 1) Fetch the repo (git if available, else zip).
if (Get-Command git -ErrorAction SilentlyContinue) {
    git clone --depth 1 $repo (Join-Path $tmp 'oc') 2>$null | Out-Null
    $src = Join-Path $tmp 'oc'
} else {
    $zip = Join-Path $tmp 'oc.zip'
    Invoke-WebRequest "$repo/archive/refs/heads/main.zip" -OutFile $zip
    Expand-Archive $zip $tmp -Force
    $src = Join-Path $tmp 'optimized-claude-main'
}

# 2) Install the skill (works on every Claude Code surface, including the desktop app).
$dst = Join-Path $skills 'optimized-claude'
if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
Copy-Item -Recurse (Join-Path $src 'plugins/optimized-claude/skills/optimized-claude') $dst
Copy-Item (Join-Path $src 'plugins/optimized-claude/CLAUDE.md') (Join-Path $dst 'CLAUDE.md') -Force -ErrorAction SilentlyContinue
Write-Host "  skill      -> $dst"

# 3) If the Claude Code CLI is present, add the full plugin (auto-doctrine hook + /commands).
if (Get-Command claude -ErrorAction SilentlyContinue) {
    try {
        claude plugin marketplace add Zuil909/optimized-claude 2>$null
        claude plugin install optimized-claude@optimized-claude 2>$null
        Write-Host '  plugin     -> installed via claude CLI'
    } catch { }
}

# 4) Default-on for surfaces without plugin hooks: ensure the doctrine is in ~/.claude/CLAUDE.md (idempotent).
$global = Join-Path $claudeDir 'CLAUDE.md'
$mark   = '<!-- >>> optimized-claude >>> -->'
$has    = (Test-Path $global) -and (Select-String -SimpleMatch $mark -Path $global -Quiet)
if (-not $has) {
    $active = Get-Content (Join-Path $src 'plugins/optimized-claude/ACTIVE.md') -Raw
    Add-Content -Path $global -Value "`n$mark`n$active`n<!-- <<< optimized-claude <<< -->"
    Write-Host "  doctrine   -> added to $global"
} else {
    Write-Host "  doctrine   -> already present (skipped)"
}

Remove-Item -Recurse -Force $tmp
Write-Host ''
Write-Host 'Done. Open a NEW Claude Code chat - optimizations apply automatically.'
Write-Host 'Terminal also gets /optimized-claude:* commands. Disable anytime: $env:OPTIMIZED_CLAUDE_DISABLE=1'
