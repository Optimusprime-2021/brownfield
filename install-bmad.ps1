# ==============================================================================
# BMAD Setup Script — Windows (PowerShell)
# Installs Node.js, VS Code, then BMAD with selectable tool + modules.
# Opens VS Code at the install directory when complete.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\install-bmad.ps1
#   powershell -ExecutionPolicy Bypass -File .\install-bmad.ps1 `
#       -InstallDir "C:\projects\bmad" `
#       -Tool       github-copilot `
#       -Modules    bmm,bmb
#
# -Tool options      : claude-code | github-copilot | cursor | cline | none
# -Modules options   : comma-separated list of:
#     core (always auto-included, no need to specify)
#     bmm  — BMad Method Agile-AI (DEFAULT — always included)
#     bmb  — BMad Builder (Agent builder)
#     cis  — Creative Intelligence Suite
#     gds  — Game Dev Studio
#     tea  — Test Architect (Enterprise)
#     wds  — Whiteport Design Studio (UX)
# ==============================================================================

param (
    [string]$InstallDir = "$HOME\bmad-workspace",

    [ValidateSet("claude-code","github-copilot","cursor","cline","none")]
    [string]$Tool = "claude-code",

    # bmm is always included; add extras here e.g. "bmm,bmb"
    [string]$Modules = "bmm"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ── Helpers ───────────────────────────────────────────────────────────────────

function Write-Step { param($msg) Write-Host "`n▶  $msg" -ForegroundColor Cyan }
function Write-OK   { param($msg) Write-Host "   ✔ $msg" -ForegroundColor Green }
function Write-Warn { param($msg) Write-Host "   ⚠ $msg" -ForegroundColor Yellow }
function Write-Fail { param($msg) Write-Host "   ✖ $msg" -ForegroundColor Red; exit 1 }

function Refresh-Path {
    $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH","Machine") + ";" +
                [System.Environment]::GetEnvironmentVariable("PATH","User")
}
function Command-Exists { param($cmd)
    return $null -ne (Get-Command $cmd -ErrorAction SilentlyContinue)
}

# ── Banner ────────────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "══════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  BMAD Install — Windows" -ForegroundColor Cyan
Write-Host "  Tool    : $Tool" -ForegroundColor White
Write-Host "  Modules : core (locked) + $Modules" -ForegroundColor White
Write-Host "  Dir     : $InstallDir" -ForegroundColor White
Write-Host "══════════════════════════════════════════════════" -ForegroundColor Cyan

# ── Winget ────────────────────────────────────────────────────────────────────

Write-Step "Checking prerequisites"
if (-not (Command-Exists winget)) {
    Write-Fail "winget not found. Install 'App Installer' from the Microsoft Store then re-run."
}
Write-OK "winget available"

# ── Node.js ───────────────────────────────────────────────────────────────────

Write-Step "Checking Node.js"
if (Command-Exists node) {
    Write-OK "Node.js already installed ($(node --version))"
} else {
    Write-Warn "Not found — installing Node.js LTS via winget..."
    winget install --id OpenJS.NodeJS.LTS `
        --accept-package-agreements --accept-source-agreements --silent
    if ($LASTEXITCODE -ne 0) { Write-Fail "Node.js installation failed." }
    Refresh-Path
    if (-not (Command-Exists node)) {
        Write-Fail "'node' still not on PATH. Close this shell, re-open and re-run the script."
    }
    Write-OK "Node.js installed ($(node --version))"
}

# ── VS Code ───────────────────────────────────────────────────────────────────

Write-Step "Checking VS Code"

$vscodePaths = @(
    "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe",
    "$env:ProgramFiles\Microsoft VS Code\Code.exe"
)
$codeExe = $null

if (Command-Exists code) {
    $codeExe = "code"
    Write-OK "VS Code already installed"
} else {
    foreach ($p in $vscodePaths) { if (Test-Path $p) { $codeExe = $p; break } }
}

if (-not $codeExe) {
    Write-Warn "Not found — installing VS Code via winget..."
    winget install --id Microsoft.VisualStudioCode `
        --accept-package-agreements --accept-source-agreements --silent
    if ($LASTEXITCODE -ne 0) { Write-Fail "VS Code installation failed." }
    Refresh-Path
    if (Command-Exists code) { $codeExe = "code" }
    else { foreach ($p in $vscodePaths) { if (Test-Path $p) { $codeExe = $p; break } } }
    Write-OK "VS Code installed"
}

# ── Workspace directory ───────────────────────────────────────────────────────

Write-Step "Preparing workspace at $InstallDir"
if (-not (Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir | Out-Null
    Write-OK "Created $InstallDir"
} else {
    Write-OK "Directory already exists"
}

# ── Normalise modules ─────────────────────────────────────────────────────────
# Ensure bmm is always present; deduplicate; remove 'core' (auto-included by CLI)

$moduleList = ($Modules -split "," | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ -ne "core" -and $_ -ne "" })
if ($moduleList -notcontains "bmm") { $moduleList = @("bmm") + $moduleList }
$moduleArg = $moduleList -join ","

# ── BMAD install ──────────────────────────────────────────────────────────────

Write-Step "Installing BMAD"
Write-Host "   Tool    : $Tool"              -ForegroundColor DarkGray
Write-Host "   Modules : core (auto) + $moduleArg" -ForegroundColor DarkGray
Write-Host "   Dir     : $InstallDir"        -ForegroundColor DarkGray

$env:CI = "true"

if ($Tool -eq "none") {
    npx --yes bmad-method@latest install `
        --modules   $moduleArg `
        --directory "$InstallDir" `
        --tools     none `
        --yes
} else {
    npx --yes bmad-method@latest install `
        --modules   $moduleArg `
        --directory "$InstallDir" `
        --tools     $Tool `
        --yes
}

if ($LASTEXITCODE -ne 0) {
    Write-Warn "BMAD exited with code $LASTEXITCODE — check output above."
} else {
    Write-OK "BMAD installed"
}

# ── Open VS Code ──────────────────────────────────────────────────────────────

Write-Step "Opening VS Code at $InstallDir"
if ($codeExe) {
    try {
        Start-Process $codeExe -ArgumentList "`"$InstallDir`""
        Write-OK "VS Code launched"
    } catch {
        Write-Warn "Could not auto-launch VS Code. Run: code `"$InstallDir`""
    }
} else {
    Write-Warn "Open VS Code manually and navigate to: $InstallDir"
}

# ── Summary ───────────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "══════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  ✔  BMAD setup complete!"                          -ForegroundColor Green
Write-Host "     Workspace : $InstallDir"                       -ForegroundColor White
Write-Host "     Node      : $(node --version)"                 -ForegroundColor White
Write-Host "     Tool      : $Tool"                             -ForegroundColor White
Write-Host "     Modules   : core + $moduleArg"                 -ForegroundColor White
Write-Host ""
Write-Host "  Available modules for -Modules parameter:"        -ForegroundColor DarkGray
Write-Host "    bmm  BMad Method Agile-AI (default)"            -ForegroundColor DarkGray
Write-Host "    bmb  BMad Builder"                              -ForegroundColor DarkGray
Write-Host "    cis  Creative Intelligence Suite"               -ForegroundColor DarkGray
Write-Host "    gds  Game Dev Studio"                           -ForegroundColor DarkGray
Write-Host "    tea  Test Architect Enterprise"                  -ForegroundColor DarkGray
Write-Host "    wds  Whiteport Design Studio (UX)"              -ForegroundColor DarkGray
Write-Host "══════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
