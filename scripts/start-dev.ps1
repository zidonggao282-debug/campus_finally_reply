Param()

$ErrorActionPreference = "Stop"

function Write-Info($msg) { Write-Host "[INFO] $msg" }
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

$projectRoot = Get-ProjectRoot
$backendScript = Join-Path $projectRoot "scripts\start-backend.ps1"
$frontendScript = Join-Path $projectRoot "scripts\start-frontend.ps1"

Write-Host "==============================================="
Write-Host " campus-secondhand-platform dev starter"
Write-Host "==============================================="
Write-Info "Project root: $projectRoot"

if (-not (Test-Path -LiteralPath $backendScript -PathType Leaf)) {
    Write-ErrText "Missing file: scripts/start-backend.ps1"
    exit 1
}

if (-not (Test-Path -LiteralPath $frontendScript -PathType Leaf)) {
    Write-ErrText "Missing file: scripts/start-frontend.ps1"
    exit 1
}

Start-Process powershell -WorkingDirectory $projectRoot -ArgumentList @(
    "-NoExit",
    "-ExecutionPolicy", "Bypass",
    "-File", $backendScript
)

Start-Process powershell -WorkingDirectory $projectRoot -ArgumentList @(
    "-NoExit",
    "-ExecutionPolicy", "Bypass",
    "-File", $frontendScript
)

Write-Ok "Startup windows created."
Write-Host ""
Write-Host "后端地址："
Write-Host "http://127.0.0.1:9090"
Write-Host ""
Write-Host "前端地址："
Write-Host "http://127.0.0.1:5173"
Write-Host ""
Write-Host "常用检查接口："
Write-Host "http://127.0.0.1:9090/type/front"
Write-Host "http://127.0.0.1:9090/goods/selectFrontPage?pageNum=1&pageSize=5"
