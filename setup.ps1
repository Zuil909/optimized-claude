<#
  Optimized-Claude one-shot setup (Windows / PowerShell).
  REVIEW BEFORE RUNNING. Idempotent: skips anything already present.
  Optional secrets (set beforehand, else those steps are skipped):
      $env:CONTEXT7_API_KEY = "..."      # for the context7 docs MCP
      $env:GITHUB_PAT       = "..."      # for the GitHub MCP (repo[,workflow] scope)
  Usage:  powershell -ExecutionPolicy Bypass -File .\setup.ps1
#>

$ErrorActionPreference = 'Continue'
function Have($name) { return [bool](Get-Command $name -ErrorAction SilentlyContinue) }
function Step($msg)  { Write-Host "==> $msg" -ForegroundColor Cyan }
function Skip($msg)  { Write-Host "--- skip: $msg" -ForegroundColor DarkGray }
function Warn($msg)  { Write-Host "!!! $msg" -ForegroundColor Yellow }

$summary = @()

# --- 0. Prerequisites -------------------------------------------------------
Step "Checking prerequisites"
if (-not (Have git))  { Warn "git not found - install Git for Windows, then re-run."; $summary += "MISSING: git" }
if (-not (Have node)) {
    Step "Installing Node.js LTS (winget) - required for MCP servers and the guard"
    if (Have winget) { winget install -e --id OpenJS.NodeJS.LTS }
    else { Warn "winget missing; install Node.js manually: https://nodejs.org" }
    if (-not (Have node)) { $summary += "TODO(you): Node installed but not on PATH yet - FULLY RESTART Claude Code, then re-run setup" }
}
if (-not (Have claude)) { Warn "claude CLI not found - install/update Claude Code, then re-run."; $summary += "MISSING: claude CLI" }

if (-not (Have gh)) {
    Step "Installing GitHub CLI (winget)"
    if (Have winget) { winget install -e --id GitHub.cli }
    else { Warn "winget missing; install gh manually: https://cli.github.com" }
}
if (Have gh) {
    gh auth status
    if (-not $?) { $summary += "TODO(you): run 'gh auth login'" }
}

if (-not (Have claude)) { Warn "Cannot continue without the claude CLI."; $summary | ForEach-Object { Write-Host $_ }; return }

# --- helpers over the claude CLI -------------------------------------------
$mcpList    = (claude mcp list 2>$null | Out-String)
$pluginList = (claude plugin list 2>$null | Out-String)
$hasPluginCli = $LASTEXITCODE -eq 0 -or $pluginList.Length -gt 0

function AddMcp($name, [scriptblock]$cmd) {
    if ($mcpList -match [regex]::Escape($name)) { Skip "MCP $name already present" }
    else { Step "Adding MCP: $name"; & $cmd }
}

# --- 2.2 MCP servers --------------------------------------------------------
AddMcp 'sequential-thinking' { claude mcp add --scope user sequential-thinking -- npx -y '@modelcontextprotocol/server-sequential-thinking' }

if ($env:CONTEXT7_API_KEY) {
    AddMcp 'context7' { claude mcp add --transport http --scope user context7 https://mcp.context7.com/mcp --header "CONTEXT7_API_KEY: $($env:CONTEXT7_API_KEY)" }
} else { Skip "context7 (set `$env:CONTEXT7_API_KEY to enable)"; $summary += "TODO(you): set CONTEXT7_API_KEY, then add context7 MCP" }

if ($env:GITHUB_PAT) {
    if ($mcpList -match 'github') { Skip "MCP github already present" }
    else {
        Step "Adding MCP: github"
        $json = '{"type":"http","url":"https://api.githubcopilot.com/mcp","headers":{"Authorization":"Bearer ' + $env:GITHUB_PAT + '"}}'
        claude mcp add-json --scope user github $json
    }
} else { Skip "github MCP (using gh CLI instead; set `$env:GITHUB_PAT for the MCP)" }

# --- 2.3 Marketplaces -------------------------------------------------------
if (-not $hasPluginCli) {
    Warn "'claude plugin' not available on this version - add marketplaces via the /plugin TUI instead."
    $summary += "TODO(you): add marketplaces + plugins via the /plugin TUI (see SETUP.md 2.3-2.5)"
} else {
    $markets = @(
        'anthropics/claude-plugins-official',
        'anthropics/skills',
        'wshobson/agents',
        'VoltAgent/awesome-claude-code-subagents',
        'anthropics/claude-plugins-community'
    )
    foreach ($m in $markets) {
        if ($pluginList -match [regex]::Escape($m.Split('/')[1])) { Skip "marketplace $m likely present" }
        else { Step "Adding marketplace: $m"; claude plugin marketplace add $m }
    }

    # --- 2.5 Always-on plugins ---
    $alwaysOn = @(
        'security-guidance@claude-plugins-official',
        'claude-md-management@claude-plugins-official',
        'session-report@claude-plugins-official',
        'hookify@claude-plugins-official',
        'commit-commands@claude-plugins-official',
        'code-review@claude-plugins-official'
    )
    foreach ($p in $alwaysOn) {
        $slug = $p.Split('@')[0]
        if ($pluginList -match [regex]::Escape($slug)) { Skip "plugin $slug already installed" }
        else { Step "Installing plugin: $p"; claude plugin install $p }
    }
}

# --- 2.4 Global skills ------------------------------------------------------
if (Have npm) {
    Step "Installing openskills + all official Agent Skills (global)"
    npm i -g openskills
    if ($?) { openskills install anthropics/skills --global }
} else { Warn "npm missing - skipping openskills"; $summary += "MISSING: npm (skills not installed)" }

# --- Marker + summary -------------------------------------------------------
$marker = Join-Path $HOME '.claude/.optimized-claude-setup'
$hasFailures = ($summary | Where-Object { $_ -like 'MISSING:*' }).Count -gt 0
if (-not $hasFailures) {
    New-Item -ItemType File -Path $marker -Force | Out-Null
    Step "Wrote setup marker: $marker"
} else {
    Warn "Not writing marker - unresolved MISSING prerequisites above."
}

Write-Host "`n=== Summary ===" -ForegroundColor Green
if ($summary.Count -eq 0) { Write-Host "All steps completed." } else { $summary | ForEach-Object { Write-Host " - $_" } }
Write-Host "Verify: claude mcp list ; claude plugin list ; gh auth status"
