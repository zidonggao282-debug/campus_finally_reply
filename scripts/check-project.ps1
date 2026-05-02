Param(
    [string]$ProjectRoot = "."
)

$ErrorActionPreference = "Stop"

function Write-Info($msg) { Write-Host "[INFO] $msg" }
function Write-WarnText($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Ok($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }

Set-Location -LiteralPath $ProjectRoot

Write-Host "==============================================="
Write-Host " campus-secondhand-platform local check"
Write-Host "==============================================="

$requiredFiles = @(
    "pom.xml",
    "README.md",
    "src/main/resources/application.yaml",
    "sql/pro_secondhand.sql",
    "sql/migrations/second_hand_trading_source.sql",
    "sql/migrations/import_supplement_goods.sql",
    "vue/package.json",
    "vue/vite.config.js",
    "scripts/copy-supplement-images.ps1",
    "scripts/copy-supplement-images.sh"
)

Write-Info "Checking required files..."
$missing = @()
foreach ($file in $requiredFiles) {
    if (Test-Path -LiteralPath $file) {
        Write-Ok "Found: $file"
    } else {
        Write-WarnText "Missing: $file"
        $missing += $file
    }
}

Write-Info "Checking command availability..."
$commands = @("java", "mvn", "node", "npm", "mysql")
foreach ($cmd in $commands) {
    if (Get-Command $cmd -ErrorAction SilentlyContinue) {
        Write-Ok "Available: $cmd"
    } else {
        Write-WarnText "Not found: $cmd"
    }
}

Write-Info "Suggested startup order:"
Write-Host '1) Create database'
Write-Host '   mysql -uroot -p -e "CREATE DATABASE IF NOT EXISTS pro_secondhand DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"'
Write-Host '2) Import baseline schema'
Write-Host '   mysql -uroot -p pro_secondhand < sql/pro_secondhand.sql'
Write-Host '3) Copy supplement images'
Write-Host '   powershell -ExecutionPolicy Bypass -File scripts/copy-supplement-images.ps1'
Write-Host '4) Optional supplement goods import'
Write-Host '   mysql -uroot -p pro_secondhand < sql/migrations/import_supplement_goods.sql'
Write-Host '5) Start backend'
Write-Host '   mvn spring-boot:run'
Write-Host '6) Start frontend'
Write-Host '   Set-Location vue'
Write-Host '   npm install'
Write-Host '   npm run dev'

if ($missing.Count -eq 0) {
    Write-Ok "Check completed: required files are present."
    exit 0
}

Write-WarnText "Check completed: missing files found, fix before startup."
exit 1
