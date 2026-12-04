# ----------------------------------
# IT Infrastructure Monitoring Tool
# ----------------------------------

$ProjectRoot = Split-Path $PSScriptRoot -Parent

$ConfigPath = Join-Path $ProjectRoot "config/settings.json"

$LogDirectory = Join-Path $ProjectRoot "logs"

$ReportDirectory = Join-Path $ProjectRoot "reports"

$DataDirectory = Join-Path $ProjectRoot "data"

# Create required directories

foreach ($directory in @(
    $LogDirectory,
    $ReportDirectory,
    $DataDirectory
)) {

    New-Item -ItemType Directory `
        -Path $directory -Force | Out-Null
}

# Load configuration

$Config = Get-Content $ConfigPath -Raw |
    ConvertFrom-Json

# Import modules

$ModulePath = Join-Path $PSScriptRoot "Modules"

Get-ChildItem "$ModulePath/*.ps1" |
    ForEach-Object {
        . $_.FullName
    }

# Define log file

$LogPath = Join-Path $LogDirectory "monitoring-alerts.log"

Write-Host ""
Write-Host "========================================"
Write-Host " IT INFRASTRUCTURE MONITORING SYSTEM"
Write-Host "========================================"
Write-Host ""

# Collect system metrics

Write-Host "Collecting CPU metrics..."

$CPU = Get-CPUMetrics

Write-Host "Collecting memory metrics..."

$Memory = Get-MemoryMetrics

Write-Host "Collecting disk metrics..."

$Disks = @(Get-DiskMetrics)

Write-Host "Checking Windows services..."

$Services = @(
    Get-ServiceMetrics -ServiceNames $Config.Services
)

Write-Host "Checking server uptime..."

$Uptime = Get-UptimeMetrics

Write-Host "Checking network connectivity..."

$Network = @(
    Get-NetworkMetrics -Targets $Config.Network.Targets
)

# Evaluate infrastructure health

Write-Host "Evaluating system health..."

$Issues = @(
    Get-InfrastructureIssues `
        -CPU $CPU `
        -Memory $Memory `
        -Disks $Disks `
        -Services $Services `
        -Network $Network `
        -Config $Config
)

# Generate alerts

Send-MonitoringAlerts `
    -Issues $Issues `
    -LogPath $LogPath

# Save historical metrics

$Snapshot = [PSCustomObject]@{

    Timestamp = Get-Date -Format "o"

    ComputerName = $env:COMPUTERNAME

    CPU = $CPU

    Memory = $Memory

    Disks = $Disks

    Services = $Services

    Uptime = $Uptime

    Network = $Network

    Issues = $Issues
}

$HistoryPath = Join-Path $DataDirectory "monitoring-history.jsonl"

$Snapshot |
    ConvertTo-Json -Depth 8 -Compress |
    Add-Content -Path $HistoryPath -Encoding utf8

# Generate HTML report

New-InfrastructureReport `
    -CPU $CPU `
    -Memory $Memory `
    -Disks $Disks `
    -Services $Services `
    -Uptime $Uptime `
    -Network $Network `
    -Issues $Issues `
    -ReportDirectory $ReportDirectory

Write-Host ""
Write-Host "Monitoring completed!" -ForegroundColor Green