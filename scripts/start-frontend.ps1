Param()

$ErrorActionPreference = "Stop"

function Write-Info($msg) { Write-Host "[INFO] $msg" }
function Write-WarnText($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Ok($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-ErrText($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

function Get-ProjectRoot {
    if ($PSScriptRoot) {
        $scriptDir = $PSScriptRoot
    }
    elseif ($PSCommandPath) {
        $scriptDir = Split-Path -Parent $PSCommandPath
    }
    else {
        $scriptDir = Join-Path (Get-Location).Path "scripts"
    }
    return (Resolve-Path (Join-Path $scriptDir "..")).Path
}

function Get-PortPids([int]$Port) {
    $connections = @(Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique)
    return @($connections | Where-Object { $_ -ne $null })
}

$projectRoot = Get-ProjectRoot
$frontendRoot = Join-Path $projectRoot "vue"
$packageJsonPath = Join-Path $frontendRoot "package.json"
$nodeModulesPath = Join-Path $frontendRoot "node_modules"

Write-Host "==============================================="
Write-Host " campus-secondhand-platform frontend starter"
Write-Host "==============================================="
Write-Info "Project root: $projectRoot"
Write-Info "Frontend root: $frontendRoot"

if (-not (Test-Path -LiteralPath $packageJsonPath -PathType Leaf)) {
    Write-ErrText "Missing file: vue/package.json"
    exit 1
}

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-ErrText "Command not found: node"
    Write-WarnText "Please install Node.js and ensure 'node' is available in PATH."
    exit 1
}

if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    Write-ErrText "Command not found: npm"
    Write-WarnText "Please install npm and ensure 'npm' is available in PATH."
    exit 1
}

if (-not (Test-Path -LiteralPath $nodeModulesPath -PathType Container)) {
    Write-WarnText "Missing directory: vue/node_modules"
    Write-WarnText "Please run 'npm install' inside the vue directory first."
    exit 1
}

$frontendPids = Get-PortPids -Port 5173
if ($frontendPids.Count -gt 0) {
    Write-WarnText "Current 5173 is already in use."
    Write-WarnText "PID(s): $($frontendPids -join ', ')"
    Write-WarnText "You can run scripts/stop-dev.ps1 first."
    Write-WarnText "Or manually stop the existing frontend process."
    exit 1
}

Set-Location -LiteralPath $frontendRoot
Write-Ok "Starting frontend with: npm run dev -- --host 127.0.0.1 --port 5173"
npm run dev -- --host 127.0.0.1 --port 5173
