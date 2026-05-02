Param(
    [switch]$Kill
)

$ErrorActionPreference = "Stop"

function Write-Info($msg) { Write-Host "[INFO] $msg" }
function Write-WarnText($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Ok($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-ErrText($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

function Get-PortProcesses([int]$Port) {
    $pids = @(Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique)
    $result = @()

    foreach ($processId in ($pids | Where-Object { $_ -ne $null })) {
        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
        $result += [PSCustomObject]@{
            Port        = $Port
            PID         = $processId
            ProcessName = if ($process) { $process.ProcessName } else { "Unknown" }
        }
    }

    return $result
}

$ports = @(9090, 5173, 5174, 5175)
$allMatches = @()

Write-Host "==============================================="
Write-Host " campus-secondhand-platform dev stopper"
Write-Host "==============================================="

foreach ($port in $ports) {
    $matches = @(Get-PortProcesses -Port $port)
    if ($matches.Count -eq 0) {
        Write-Host ("Port {0}: free" -f $port)
        continue
    }

    foreach ($match in $matches) {
        Write-Host ("Port {0}: PID {1} ({2})" -f $match.Port, $match.PID, $match.ProcessName)
    }
    $allMatches += $matches
}

if (-not $Kill) {
    Write-Host ""
    Write-Info "Default mode only shows port usage."
    Write-Info "To stop these processes, run:"
    Write-Host "powershell -ExecutionPolicy Bypass -File scripts/stop-dev.ps1 -Kill"
    exit 0
}

if ($allMatches.Count -eq 0) {
    Write-Ok "No matching dev service processes found."
    exit 0
}

$killedPids = @()
foreach ($processId in ($allMatches | Select-Object -ExpandProperty PID -Unique)) {
    try {
        Stop-Process -Id $processId -Force -ErrorAction Stop
        Write-Ok "Stopped PID: $processId"
        $killedPids += $processId
    }
    catch {
        Write-ErrText "Failed to stop PID ${processId}: $($_.Exception.Message)"
    }
}

if ($killedPids.Count -gt 0) {
    Write-Ok "Done. Stopped PID(s): $($killedPids -join ', ')"
}
