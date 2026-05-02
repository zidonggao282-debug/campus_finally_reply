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
$pomPath = Join-Path $projectRoot "pom.xml"
$appYamlPath = Join-Path $projectRoot "src\main\resources\application.yaml"

Write-Host "==============================================="
Write-Host " campus-secondhand-platform backend starter"
Write-Host "==============================================="
Write-Info "Project root: $projectRoot"

if (-not (Test-Path -LiteralPath $pomPath -PathType Leaf)) {
    Write-ErrText "Missing file: pom.xml"
    exit 1
}

if (-not (Test-Path -LiteralPath $appYamlPath -PathType Leaf)) {
    Write-ErrText "Missing file: src/main/resources/application.yaml"
    exit 1
}

if (-not (Get-Command mvn -ErrorAction SilentlyContinue)) {
    Write-ErrText "Command not found: mvn"
    Write-WarnText "Please install Maven and ensure 'mvn' is available in PATH."
    exit 1
}

Write-Info "Default backend port: 9090"
$backendPids = Get-PortPids -Port 9090
if ($backendPids.Count -gt 0) {
    Write-WarnText "Current 9090 is already in use."
    Write-WarnText "PID(s): $($backendPids -join ', ')"
    Write-WarnText "You can run scripts/stop-dev.ps1 first."
    Write-WarnText "Or manually stop the existing backend process."
    exit 1
}

Set-Location -LiteralPath $projectRoot
Write-Ok "Starting backend with: mvn spring-boot:run"
mvn spring-boot:run
